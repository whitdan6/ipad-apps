#ifndef ST_SDL_SHIM_H
#define ST_SDL_SHIM_H

#include <stdint.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef uint8_t  Uint8;
typedef int8_t   Sint8;
typedef uint16_t Uint16;
typedef int16_t  Sint16;
typedef uint32_t Uint32;
typedef int32_t  Sint32;

#define SDL_LIL_ENDIAN 1234
#define SDL_BIG_ENDIAN 4321
#define SDL_BYTEORDER  SDL_LIL_ENDIAN

/* Init flags */
#define SDL_INIT_TIMER    0x00000001
#define SDL_INIT_AUDIO    0x00000010
#define SDL_INIT_VIDEO    0x00000020
#define SDL_INIT_JOYSTICK 0x00000200
#define SDL_INIT_NOPARACHUTE 0x00100000

/* Surface / video flags */
#define SDL_SWSURFACE     0x00000000
#define SDL_HWSURFACE     0x00000001
#define SDL_ANYFORMAT     0x10000000
#define SDL_DOUBLEBUF     0x40000000
#define SDL_FULLSCREEN    0x80000000
#define SDL_OPENGL        0x00000002
#define SDL_RESIZABLE     0x00000010
#define SDL_SRCCOLORKEY   0x00001000
#define SDL_RLEACCELOK    0x00002000
#define SDL_RLEACCEL      0x00004000
#define SDL_SRCALPHA      0x00010000

#define SDL_DISABLE 0
#define SDL_ENABLE  1
#define SDL_QUERY   -1

#define SDL_DEFAULT_REPEAT_DELAY    500
#define SDL_DEFAULT_REPEAT_INTERVAL 30

/* GL attributes (unused under -DNOOPENGL, declared for compatibility) */
typedef enum {
    SDL_GL_RED_SIZE,
    SDL_GL_GREEN_SIZE,
    SDL_GL_BLUE_SIZE,
    SDL_GL_ALPHA_SIZE,
    SDL_GL_BUFFER_SIZE,
    SDL_GL_DOUBLEBUFFER,
    SDL_GL_DEPTH_SIZE
} SDL_GLattr;

/* Key symbols (matching SDL 1.2 ASCII/enum ranges) */
typedef enum {
    SDLK_UNKNOWN   = 0,
    SDLK_BACKSPACE = 8,
    SDLK_TAB       = 9,
    SDLK_RETURN    = 13,
    SDLK_ESCAPE    = 27,
    SDLK_SPACE     = 32,
    SDLK_SLASH     = 47,
    SDLK_0         = 48,
    SDLK_9         = 57,
    SDLK_a         = 97,
    SDLK_b         = 98,
    SDLK_f         = 102,
    SDLK_i         = 105,
    SDLK_l         = 108,
    SDLK_p         = 112,
    SDLK_s         = 115,
    SDLK_z         = 122,
    SDLK_DELETE    = 127,
    SDLK_UP        = 273,
    SDLK_DOWN      = 274,
    SDLK_RIGHT     = 275,
    SDLK_LEFT      = 276,
    SDLK_INSERT    = 277,
    SDLK_HOME      = 278,
    SDLK_END       = 279,
    SDLK_PAGEUP    = 280,
    SDLK_PAGEDOWN  = 281,
    SDLK_F1        = 282,
    SDLK_F10       = 291,
    SDLK_RSHIFT    = 303,
    SDLK_LSHIFT    = 304,
    SDLK_RCTRL     = 305,
    SDLK_LCTRL     = 306,
    SDLK_RALT      = 307,
    SDLK_LALT      = 308,
    SDLK_LAST      = 323
} SDLKey;

typedef enum {
    KMOD_NONE   = 0x0000,
    KMOD_LSHIFT = 0x0001,
    KMOD_RSHIFT = 0x0002,
    KMOD_LCTRL  = 0x0040,
    KMOD_RCTRL  = 0x0080,
    KMOD_LALT   = 0x0100,
    KMOD_RALT   = 0x0200,
    KMOD_CTRL   = (KMOD_LCTRL | KMOD_RCTRL),
    KMOD_SHIFT  = (KMOD_LSHIFT | KMOD_RSHIFT),
    KMOD_ALT    = (KMOD_LALT | KMOD_RALT)
} SDLMod;

/* Mouse buttons */
#define SDL_BUTTON(X)    (1 << ((X) - 1))
#define SDL_BUTTON_LEFT  1
#define SDL_BUTTON_MIDDLE 2
#define SDL_BUTTON_RIGHT 3
#define SDL_RELEASED     0
#define SDL_PRESSED      1

/* Joystick hats */
#define SDL_HAT_CENTERED  0x00
#define SDL_HAT_UP        0x01
#define SDL_HAT_RIGHT     0x02
#define SDL_HAT_DOWN      0x04
#define SDL_HAT_LEFT      0x08
#define SDL_HAT_RIGHTUP   (SDL_HAT_RIGHT | SDL_HAT_UP)
#define SDL_HAT_RIGHTDOWN (SDL_HAT_RIGHT | SDL_HAT_DOWN)
#define SDL_HAT_LEFTUP    (SDL_HAT_LEFT  | SDL_HAT_UP)
#define SDL_HAT_LEFTDOWN  (SDL_HAT_LEFT  | SDL_HAT_DOWN)

/* Event types */
typedef enum {
    SDL_NOEVENT = 0,
    SDL_KEYDOWN = 2,
    SDL_KEYUP = 3,
    SDL_MOUSEMOTION = 4,
    SDL_MOUSEBUTTONDOWN = 5,
    SDL_MOUSEBUTTONUP = 6,
    SDL_JOYAXISMOTION = 7,
    SDL_JOYHATMOTION = 9,
    SDL_JOYBUTTONDOWN = 10,
    SDL_JOYBUTTONUP = 11,
    SDL_QUIT = 12
} SDL_EventType;

typedef struct SDL_keysym {
    Uint8  scancode;
    SDLKey sym;
    SDLMod mod;
    Uint16 unicode;
} SDL_keysym;

typedef struct SDL_KeyboardEvent {
    Uint8 type;
    Uint8 which;
    Uint8 state;
    SDL_keysym keysym;
} SDL_KeyboardEvent;

/* NOTE: SuperTux 0.1.3 menu.cpp reads event.motion.x/y inside SDL_MOUSEBUTTONDOWN.
 * Keep exact SDL 1.2 4-byte header before Uint16 x, y in both structs! */
typedef struct SDL_MouseMotionEvent {
    Uint8  type;
    Uint8  which;
    Uint8  state;
    Uint8  _pad;
    Uint16 x, y;
    Sint16 xrel, yrel;
} SDL_MouseMotionEvent;

typedef struct SDL_MouseButtonEvent {
    Uint8  type;
    Uint8  which;
    Uint8  button;
    Uint8  state;
    Uint16 x, y;
} SDL_MouseButtonEvent;

typedef struct SDL_JoyAxisEvent {
    Uint8  type;
    Uint8  which;
    Uint8  axis;
    Sint16 value;
} SDL_JoyAxisEvent;

typedef struct SDL_JoyHatEvent {
    Uint8 type;
    Uint8 which;
    Uint8 hat;
    Uint8 value;
} SDL_JoyHatEvent;

typedef struct SDL_JoyButtonEvent {
    Uint8 type;
    Uint8 which;
    Uint8 button;
    Uint8 state;
} SDL_JoyButtonEvent;

typedef union SDL_Event {
    Uint8 type;
    SDL_KeyboardEvent    key;
    SDL_MouseMotionEvent motion;
    SDL_MouseButtonEvent button;
    SDL_JoyAxisEvent     jaxis;
    SDL_JoyHatEvent      jhat;
    SDL_JoyButtonEvent   jbutton;
} SDL_Event;

typedef struct SDL_Rect {
    Sint16 x, y;
    Uint16 w, h;
} SDL_Rect;

typedef struct SDL_Color {
    Uint8 r, g, b, unused;
} SDL_Color;

typedef struct SDL_PixelFormat {
    void  *palette;
    Uint8  BitsPerPixel;
    Uint8  BytesPerPixel;
    Uint8  Rloss, Gloss, Bloss, Aloss;
    Uint8  Rshift, Gshift, Bshift, Ashift;
    Uint32 Rmask, Gmask, Bmask, Amask;
    Uint32 colorkey;
    Uint8  alpha;
} SDL_PixelFormat;

typedef struct SDL_Surface {
    Uint32           flags;
    SDL_PixelFormat *format;
    int              w, h;
    Uint16           pitch;
    void            *pixels;
    SDL_Rect         clip_rect;
    int              refcount;
} SDL_Surface;

typedef struct SDL_Joystick {
    int index;
} SDL_Joystick;

#define SDL_MUSTLOCK(surface) (0)

/* Core lifecycle */
int   SDL_Init(Uint32 flags);
void  SDL_Quit(void);
char *SDL_GetError(void);

/* Time */
Uint32 SDL_GetTicks(void);
void   SDL_Delay(Uint32 ms);

/* Video */
SDL_Surface *SDL_SetVideoMode(int width, int height, int bpp, Uint32 flags);
SDL_Surface *SDL_GetVideoSurface(void);
int          SDL_Flip(SDL_Surface *screen);
void         SDL_UpdateRect(SDL_Surface *screen, Sint32 x, Sint32 y, Uint32 w, Uint32 h);
void         SDL_WM_SetCaption(const char *title, const char *icon);
void         SDL_WM_SetIcon(SDL_Surface *icon, Uint8 *mask);
int          SDL_ShowCursor(int toggle);
int          SDL_GL_SetAttribute(SDL_GLattr attr, int value);
void         SDL_GL_SwapBuffers(void);

/* Surfaces */
SDL_Surface *SDL_CreateRGBSurface(Uint32 flags, int width, int height, int depth,
                                  Uint32 Rmask, Uint32 Gmask, Uint32 Bmask, Uint32 Amask);
void         SDL_FreeSurface(SDL_Surface *surface);
int          SDL_LockSurface(SDL_Surface *surface);
void         SDL_UnlockSurface(SDL_Surface *surface);
SDL_Surface *SDL_DisplayFormat(SDL_Surface *surface);
SDL_Surface *SDL_DisplayFormatAlpha(SDL_Surface *surface);
int          SDL_SetAlpha(SDL_Surface *surface, Uint32 flag, Uint8 alpha);
int          SDL_SetColorKey(SDL_Surface *surface, Uint32 flag, Uint32 key);
Uint32       SDL_MapRGB(const SDL_PixelFormat *fmt, Uint8 r, Uint8 g, Uint8 b);
Uint32       SDL_MapRGBA(const SDL_PixelFormat *fmt, Uint8 r, Uint8 g, Uint8 b, Uint8 a);
int          SDL_FillRect(SDL_Surface *dst, SDL_Rect *dstrect, Uint32 color);
int          SDL_BlitSurface(SDL_Surface *src, SDL_Rect *srcrect,
                             SDL_Surface *dst, SDL_Rect *dstrect);
int          SDL_SoftStretch(SDL_Surface *src, SDL_Rect *srcrect,
                             SDL_Surface *dst, SDL_Rect *dstrect);

/* Events & Input */
int    SDL_PollEvent(SDL_Event *event);
Uint8 *SDL_GetKeyState(int *numkeys);
SDLMod SDL_GetModState(void);
char  *SDL_GetKeyName(SDLKey key);
Uint8  SDL_GetMouseState(int *x, int *y);
int    SDL_EnableKeyRepeat(int delay, int interval);
int    SDL_EnableUNICODE(int enable);

/* Joystick stubs */
int           SDL_NumJoysticks(void);
SDL_Joystick *SDL_JoystickOpen(int device_index);
int           SDL_JoystickNumAxes(SDL_Joystick *joystick);
int           SDL_JoystickNumButtons(SDL_Joystick *joystick);

/* iOS UIKit bridge */
typedef void (*STFrameCallback)(const void *bgraPixels, int width, int height);
void st_ios_set_frame_callback(STFrameCallback cb);
void st_ios_push_key(int sdlKey, int pressed);
void st_ios_push_mouse_move(int x, int y);
void st_ios_push_mouse_button(int button, int pressed, int x, int y);
void st_ios_set_paused(int paused);
void st_ios_request_quit(void);

#ifdef __cplusplus
}
#endif

#endif /* ST_SDL_SHIM_H */
