#include "SDL.h"

#include <math.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/time.h>
#include <unistd.h>

enum { kMaxEvents = 256, kKeyCount = 512 };

static char g_error[256] = "";
static SDL_Surface *g_screen = NULL;
static SDL_PixelFormat g_screenFormat;
static STFrameCallback g_frameCb = NULL;

static pthread_mutex_t g_lock = PTHREAD_MUTEX_INITIALIZER;
static SDL_Event g_queue[kMaxEvents];
static int g_qHead = 0, g_qTail = 0, g_qCount = 0;
static Uint8 g_keys[kKeyCount];
static int g_mouseX = 0, g_mouseY = 0;
static Uint8 g_mouseButtons = 0;
static int g_unicode = 0;
static int g_paused = 0;
static struct timeval g_start;
static int g_started = 0;

static void set_error(const char *msg) {
    snprintf(g_error, sizeof(g_error), "%s", msg ? msg : "SDL error");
}

static void init_format(SDL_PixelFormat *fmt, int depth, Uint32 r, Uint32 g, Uint32 b, Uint32 a) {
    memset(fmt, 0, sizeof(*fmt));
    fmt->BitsPerPixel = (Uint8)depth;
    fmt->BytesPerPixel = (Uint8)((depth + 7) / 8);
    if (depth == 32 && r == 0 && g == 0 && b == 0 && a == 0) {
        /* Little-endian BGRA, matching CGImage byte order 32Little + alpha first skip. */
        r = 0x00FF0000; g = 0x0000FF00; b = 0x000000FF; a = 0xFF000000;
    }
    fmt->Rmask = r; fmt->Gmask = g; fmt->Bmask = b; fmt->Amask = a;
    fmt->alpha = 255;
    fmt->Rshift = 16; fmt->Gshift = 8; fmt->Bshift = 0; fmt->Ashift = 24;
}

static SDL_Surface *alloc_surface(int w, int h, int depth, Uint32 r, Uint32 g, Uint32 b, Uint32 a, Uint32 flags) {
    if (w <= 0 || h <= 0) { set_error("bad surface size"); return NULL; }
    SDL_Surface *s = (SDL_Surface *)calloc(1, sizeof(SDL_Surface));
    SDL_PixelFormat *fmt = (SDL_PixelFormat *)calloc(1, sizeof(SDL_PixelFormat));
    if (!s || !fmt) { free(s); free(fmt); set_error("out of memory"); return NULL; }
    init_format(fmt, depth, r, g, b, a);
    s->format = fmt;
    s->w = w;
    s->h = h;
    s->pitch = (Uint16)(w * fmt->BytesPerPixel);
    s->pixels = calloc((size_t)s->pitch, (size_t)h);
    s->flags = flags;
    s->clip_rect.x = 0;
    s->clip_rect.y = 0;
    s->clip_rect.w = (Uint16)w;
    s->clip_rect.h = (Uint16)h;
    s->refcount = 1;
    if (!s->pixels) { free(fmt); free(s); set_error("out of memory"); return NULL; }
    return s;
}

static void push_event_locked(const SDL_Event *ev) {
    if (g_qCount >= kMaxEvents) {
        g_qHead = (g_qHead + 1) % kMaxEvents;
        g_qCount--;
    }
    g_queue[g_qTail] = *ev;
    g_qTail = (g_qTail + 1) % kMaxEvents;
    g_qCount++;
}

static Uint32 pixel_at(const SDL_Surface *s, int x, int y) {
    const Uint8 *p = (const Uint8 *)s->pixels + y * s->pitch + x * s->format->BytesPerPixel;
    if (s->format->BytesPerPixel == 4) return *(const Uint32 *)p;
    if (s->format->BytesPerPixel == 2) return *(const Uint16 *)p;
    return *p;
}

static void put_pixel(SDL_Surface *s, int x, int y, Uint32 px) {
    Uint8 *p = (Uint8 *)s->pixels + y * s->pitch + x * s->format->BytesPerPixel;
    if (s->format->BytesPerPixel == 4) *(Uint32 *)p = px;
    else if (s->format->BytesPerPixel == 2) *(Uint16 *)p = (Uint16)px;
    else *p = (Uint8)px;
}

static void unpack(const SDL_PixelFormat *fmt, Uint32 px, Uint8 *r, Uint8 *g, Uint8 *b, Uint8 *a) {
    *r = (Uint8)((px & fmt->Rmask) >> 16);
    *g = (Uint8)((px & fmt->Gmask) >> 8);
    *b = (Uint8)(px & fmt->Bmask);
    *a = fmt->Amask ? (Uint8)((px & fmt->Amask) >> 24) : 255;
}

static Uint32 pack(const SDL_PixelFormat *fmt, Uint8 r, Uint8 g, Uint8 b, Uint8 a) {
    return ((Uint32)r << 16) | ((Uint32)g << 8) | (Uint32)b | (fmt->Amask ? ((Uint32)a << 24) : 0);
}

static void present(SDL_Surface *screen) {
    if (g_frameCb && screen && screen->pixels) {
        g_frameCb(screen->pixels, screen->w, screen->h);
    }
}

int SDL_Init(Uint32 flags) {
    (void)flags;
    if (!g_started) {
        gettimeofday(&g_start, NULL);
        g_started = 1;
    }
    return 0;
}

void SDL_Quit(void) {
    if (g_screen) {
        SDL_FreeSurface(g_screen);
        g_screen = NULL;
    }
}

char *SDL_GetError(void) { return g_error; }

Uint32 SDL_GetTicks(void) {
    struct timeval now;
    gettimeofday(&now, NULL);
    long sec = now.tv_sec - g_start.tv_sec;
    long usec = now.tv_usec - g_start.tv_usec;
    if (!g_started) {
        g_start = now;
        g_started = 1;
        return 0;
    }
    return (Uint32)(sec * 1000 + usec / 1000);
}

void SDL_Delay(Uint32 ms) {
    while (g_paused) usleep(20000);
    if (ms) usleep(ms * 1000);
}

SDL_Surface *SDL_SetVideoMode(int width, int height, int bpp, Uint32 flags) {
    (void)bpp;
    if (g_screen) SDL_FreeSurface(g_screen);
    g_screen = alloc_surface(width, height, 32, 0, 0, 0, 0, flags);
    if (g_screen) g_screenFormat = *g_screen->format;
    return g_screen;
}

SDL_Surface *SDL_GetVideoSurface(void) { return g_screen; }

int SDL_Flip(SDL_Surface *screen) {
    present(screen ? screen : g_screen);
    return 0;
}

void SDL_UpdateRect(SDL_Surface *screen, Sint32 x, Sint32 y, Uint32 w, Uint32 h) {
    (void)x; (void)y; (void)w; (void)h;
    present(screen ? screen : g_screen);
}

void SDL_WM_SetCaption(const char *title, const char *icon) { (void)title; (void)icon; }
void SDL_WM_SetIcon(SDL_Surface *icon, Uint8 *mask) { (void)icon; (void)mask; }
int SDL_ShowCursor(int toggle) { (void)toggle; return 0; }
int SDL_GL_SetAttribute(SDL_GLattr attr, int value) { (void)attr; (void)value; return 0; }
void SDL_GL_SwapBuffers(void) { present(g_screen); }

SDL_Surface *SDL_CreateRGBSurface(Uint32 flags, int width, int height, int depth,
                                  Uint32 Rmask, Uint32 Gmask, Uint32 Bmask, Uint32 Amask) {
    return alloc_surface(width, height, depth, Rmask, Gmask, Bmask, Amask, flags);
}

void SDL_FreeSurface(SDL_Surface *surface) {
    if (!surface) return;
    free(surface->pixels);
    free(surface->format);
    free(surface);
}

int SDL_LockSurface(SDL_Surface *surface) { (void)surface; return 0; }
void SDL_UnlockSurface(SDL_Surface *surface) { (void)surface; }

static SDL_Surface *convert_surface(SDL_Surface *surface, int withAlpha) {
    if (!surface) return NULL;
    Uint32 amask = withAlpha ? 0xFF000000 : 0;
    SDL_Surface *out = alloc_surface(surface->w, surface->h, 32,
                                     0x00FF0000, 0x0000FF00, 0x000000FF, amask, SDL_SWSURFACE);
    if (!out) return NULL;
    for (int y = 0; y < surface->h; y++) {
        for (int x = 0; x < surface->w; x++) {
            Uint8 r, g, b, a;
            unpack(surface->format, pixel_at(surface, x, y), &r, &g, &b, &a);
            if (!withAlpha) a = 255;
            put_pixel(out, x, y, pack(out->format, r, g, b, a));
        }
    }
    out->flags = surface->flags & (SDL_SRCCOLORKEY | SDL_SRCALPHA | SDL_RLEACCEL);
    if (surface->flags & SDL_SRCCOLORKEY) {
        out->format->colorkey = surface->format->colorkey;
    }
    out->format->alpha = surface->format->alpha;
    return out;
}

SDL_Surface *SDL_DisplayFormat(SDL_Surface *surface) { return convert_surface(surface, 0); }
SDL_Surface *SDL_DisplayFormatAlpha(SDL_Surface *surface) { return convert_surface(surface, 1); }

int SDL_SetAlpha(SDL_Surface *surface, Uint32 flag, Uint8 alpha) {
    if (!surface) return -1;
    if (flag & SDL_SRCALPHA) surface->flags |= SDL_SRCALPHA;
    else surface->flags &= ~SDL_SRCALPHA;
    surface->format->alpha = alpha;
    return 0;
}

int SDL_SetColorKey(SDL_Surface *surface, Uint32 flag, Uint32 key) {
    if (!surface) return -1;
    if (flag & SDL_SRCCOLORKEY) {
        surface->flags |= SDL_SRCCOLORKEY;
        surface->format->colorkey = key;
    } else {
        surface->flags &= ~SDL_SRCCOLORKEY;
    }
    return 0;
}

Uint32 SDL_MapRGB(const SDL_PixelFormat *fmt, Uint8 r, Uint8 g, Uint8 b) {
    return pack(fmt, r, g, b, 255);
}

Uint32 SDL_MapRGBA(const SDL_PixelFormat *fmt, Uint8 r, Uint8 g, Uint8 b, Uint8 a) {
    return pack(fmt, r, g, b, a);
}

int SDL_FillRect(SDL_Surface *dst, SDL_Rect *dstrect, Uint32 color) {
    if (!dst) return -1;
    int x0 = 0, y0 = 0, x1 = dst->w, y1 = dst->h;
    if (dstrect) {
        x0 = dstrect->x; y0 = dstrect->y;
        x1 = dstrect->x + dstrect->w; y1 = dstrect->y + dstrect->h;
    }
    if (x0 < 0) x0 = 0;
    if (y0 < 0) y0 = 0;
    if (x1 > dst->w) x1 = dst->w;
    if (y1 > dst->h) y1 = dst->h;
    for (int y = y0; y < y1; y++) {
        for (int x = x0; x < x1; x++) put_pixel(dst, x, y, color);
    }
    return 0;
}

int SDL_BlitSurface(SDL_Surface *src, SDL_Rect *srcrect, SDL_Surface *dst, SDL_Rect *dstrect) {
    if (!src || !dst) return -1;
    int sx = srcrect ? srcrect->x : 0;
    int sy = srcrect ? srcrect->y : 0;
    int sw = srcrect ? srcrect->w : src->w;
    int sh = srcrect ? srcrect->h : src->h;
    int dx = dstrect ? dstrect->x : 0;
    int dy = dstrect ? dstrect->y : 0;

    if (sx < 0) { sw += sx; dx -= sx; sx = 0; }
    if (sy < 0) { sh += sy; dy -= sy; sy = 0; }
    if (sx + sw > src->w) sw = src->w - sx;
    if (sy + sh > src->h) sh = src->h - sy;
    if (dx < 0) { sw += dx; sx -= dx; dx = 0; }
    if (dy < 0) { sh += dy; sy -= dy; dy = 0; }
    if (dx + sw > dst->w) sw = dst->w - dx;
    if (dy + sh > dst->h) sh = dst->h - dy;
    if (sw <= 0 || sh <= 0) return 0;

    int useKey = (src->flags & SDL_SRCCOLORKEY) != 0;
    int useAlpha = (src->flags & SDL_SRCALPHA) != 0;
    Uint8 constAlpha = src->format->alpha;
    Uint32 key = src->format->colorkey;

    for (int y = 0; y < sh; y++) {
        for (int x = 0; x < sw; x++) {
            Uint32 sp = pixel_at(src, sx + x, sy + y);
            if (useKey && (sp & 0x00FFFFFF) == (key & 0x00FFFFFF) && !src->format->Amask) continue;
            if (useKey && sp == key) continue;
            Uint8 sr, sg, sb, sa;
            unpack(src->format, sp, &sr, &sg, &sb, &sa);
            if (!src->format->Amask) sa = 255;
            if (useAlpha) sa = (Uint8)((sa * constAlpha) / 255);
            if (sa == 0) continue;
            if (sa == 255 && !useAlpha) {
                put_pixel(dst, dx + x, dy + y, pack(dst->format, sr, sg, sb, 255));
                continue;
            }
            Uint8 dr, dg, db, da;
            unpack(dst->format, pixel_at(dst, dx + x, dy + y), &dr, &dg, &db, &da);
            Uint8 orr = (Uint8)((sr * sa + dr * (255 - sa)) / 255);
            Uint8 og = (Uint8)((sg * sa + dg * (255 - sa)) / 255);
            Uint8 ob = (Uint8)((sb * sa + db * (255 - sa)) / 255);
            put_pixel(dst, dx + x, dy + y, pack(dst->format, orr, og, ob, 255));
        }
    }
    if (dstrect) {
        dstrect->w = (Uint16)sw;
        dstrect->h = (Uint16)sh;
    }
    return 0;
}

int SDL_SoftStretch(SDL_Surface *src, SDL_Rect *srcrect, SDL_Surface *dst, SDL_Rect *dstrect) {
    if (!src || !dst) return -1;
    int sx = srcrect ? srcrect->x : 0;
    int sy = srcrect ? srcrect->y : 0;
    int sw = srcrect ? (int)srcrect->w : src->w;
    int sh = srcrect ? (int)srcrect->h : src->h;
    int dx = dstrect ? dstrect->x : 0;
    int dy = dstrect ? dstrect->y : 0;
    int dw = dstrect ? (int)dstrect->w : dst->w;
    int dh = dstrect ? (int)dstrect->h : dst->h;
    if (sw <= 0 || sh <= 0 || dw <= 0 || dh <= 0) return -1;
    for (int y = 0; y < dh; y++) {
        int ty = dy + y;
        if (ty < 0 || ty >= dst->h) continue;
        int srcY = sy + (y * sh) / dh;
        if (srcY < 0 || srcY >= src->h) continue;
        for (int x = 0; x < dw; x++) {
            int tx = dx + x;
            if (tx < 0 || tx >= dst->w) continue;
            int srcX = sx + (x * sw) / dw;
            if (srcX < 0 || srcX >= src->w) continue;
            Uint8 r, g, b, a;
            unpack(src->format, pixel_at(src, srcX, srcY), &r, &g, &b, &a);
            put_pixel(dst, tx, ty, pack(dst->format, r, g, b, 255));
        }
    }
    return 0;
}

int SDL_PollEvent(SDL_Event *event) {
    while (g_paused) usleep(20000);
    pthread_mutex_lock(&g_lock);
    if (g_qCount <= 0) {
        pthread_mutex_unlock(&g_lock);
        return 0;
    }
    if (event) *event = g_queue[g_qHead];
    g_qHead = (g_qHead + 1) % kMaxEvents;
    g_qCount--;
    pthread_mutex_unlock(&g_lock);
    return 1;
}

Uint8 *SDL_GetKeyState(int *numkeys) {
    if (numkeys) *numkeys = kKeyCount;
    return g_keys;
}

SDLMod SDL_GetModState(void) {
    SDLMod mod = KMOD_NONE;
    if (g_keys[SDLK_LSHIFT]) mod = (SDLMod)(mod | KMOD_LSHIFT);
    if (g_keys[SDLK_RSHIFT]) mod = (SDLMod)(mod | KMOD_RSHIFT);
    if (g_keys[SDLK_LCTRL]) mod = (SDLMod)(mod | KMOD_LCTRL);
    if (g_keys[SDLK_RCTRL]) mod = (SDLMod)(mod | KMOD_RCTRL);
    if (g_keys[SDLK_LALT]) mod = (SDLMod)(mod | KMOD_LALT);
    if (g_keys[SDLK_RALT]) mod = (SDLMod)(mod | KMOD_RALT);
    return mod;
}

char *SDL_GetKeyName(SDLKey key) {
    static char buf[32];
    switch (key) {
        case SDLK_LEFT: return (char *)"left";
        case SDLK_RIGHT: return (char *)"right";
        case SDLK_UP: return (char *)"up";
        case SDLK_DOWN: return (char *)"down";
        case SDLK_SPACE: return (char *)"space";
        case SDLK_LCTRL: return (char *)"left ctrl";
        case SDLK_ESCAPE: return (char *)"escape";
        case SDLK_RETURN: return (char *)"return";
        default:
            if (key >= 32 && key < 127) { buf[0] = (char)key; buf[1] = 0; return buf; }
            snprintf(buf, sizeof(buf), "key %d", (int)key);
            return buf;
    }
}

Uint8 SDL_GetMouseState(int *x, int *y) {
    if (x) *x = g_mouseX;
    if (y) *y = g_mouseY;
    return g_mouseButtons;
}

int SDL_EnableKeyRepeat(int delay, int interval) { (void)delay; (void)interval; return 0; }
int SDL_EnableUNICODE(int enable) {
    int prev = g_unicode;
    if (enable >= 0) g_unicode = enable;
    return prev;
}

int SDL_NumJoysticks(void) { return 0; }
SDL_Joystick *SDL_JoystickOpen(int device_index) { (void)device_index; return NULL; }
int SDL_JoystickNumAxes(SDL_Joystick *joystick) { (void)joystick; return 0; }
int SDL_JoystickNumButtons(SDL_Joystick *joystick) { (void)joystick; return 0; }

void st_ios_set_frame_callback(STFrameCallback cb) { g_frameCb = cb; }

void st_ios_push_key(int sdlKey, int pressed) {
    if (sdlKey < 0 || sdlKey >= kKeyCount) return;
    pthread_mutex_lock(&g_lock);
    Uint8 was = g_keys[sdlKey];
    g_keys[sdlKey] = pressed ? 1 : 0;
    if ((pressed && !was) || (!pressed && was)) {
        SDL_Event ev;
        memset(&ev, 0, sizeof(ev));
        ev.type = pressed ? SDL_KEYDOWN : SDL_KEYUP;
        ev.key.type = ev.type;
        ev.key.state = pressed ? SDL_PRESSED : SDL_RELEASED;
        ev.key.keysym.sym = (SDLKey)sdlKey;
        ev.key.keysym.unicode = (g_unicode && sdlKey > 0 && sdlKey < 128) ? (Uint16)sdlKey : 0;
        push_event_locked(&ev);
    }
    pthread_mutex_unlock(&g_lock);
}

void st_ios_push_mouse_move(int x, int y) {
    pthread_mutex_lock(&g_lock);
    g_mouseX = x;
    g_mouseY = y;
    SDL_Event ev;
    memset(&ev, 0, sizeof(ev));
    ev.type = SDL_MOUSEMOTION;
    ev.motion.type = SDL_MOUSEMOTION;
    ev.motion.x = (Uint16)x;
    ev.motion.y = (Uint16)y;
    push_event_locked(&ev);
    pthread_mutex_unlock(&g_lock);
}

void st_ios_push_mouse_button(int button, int pressed, int x, int y) {
    pthread_mutex_lock(&g_lock);
    g_mouseX = x;
    g_mouseY = y;
    if (pressed) g_mouseButtons |= SDL_BUTTON(button);
    else g_mouseButtons &= (Uint8)~SDL_BUTTON(button);
    SDL_Event ev;
    memset(&ev, 0, sizeof(ev));
    ev.type = pressed ? SDL_MOUSEBUTTONDOWN : SDL_MOUSEBUTTONUP;
    ev.button.type = ev.type;
    ev.button.button = (Uint8)button;
    ev.button.state = pressed ? SDL_PRESSED : SDL_RELEASED;
    ev.button.x = (Uint16)x;
    ev.button.y = (Uint16)y;
    push_event_locked(&ev);
    pthread_mutex_unlock(&g_lock);
}

void st_ios_set_paused(int paused) { g_paused = paused ? 1 : 0; }

void st_ios_request_quit(void) {
    pthread_mutex_lock(&g_lock);
    SDL_Event ev;
    memset(&ev, 0, sizeof(ev));
    ev.type = SDL_QUIT;
    push_event_locked(&ev);
    pthread_mutex_unlock(&g_lock);
    g_paused = 0;
}
