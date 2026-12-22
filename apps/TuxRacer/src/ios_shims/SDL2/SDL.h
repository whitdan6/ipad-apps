#ifndef IOS_SHIM_SDL2_SDL_H
#define IOS_SHIM_SDL2_SDL_H

#include <stdint.h>
#include <stddef.h>
#include <stdlib.h>

typedef uint8_t  Uint8;
typedef int8_t   Sint8;
typedef uint16_t Uint16;
typedef int16_t  Sint16;
typedef uint32_t Uint32;
typedef int32_t  Sint32;
typedef int32_t  SDL_Keycode;

typedef struct {
    SDL_Keycode sym;
    Uint16 mod;
    Uint32 scancode;
} SDL_Keysym;

typedef struct SDL_Window SDL_Window;
typedef void *SDL_GLContext;
typedef struct SDL_Joystick SDL_Joystick;

typedef struct {
    Uint8 BytesPerPixel;
} SDL_PixelFormat;

typedef struct {
    int w;
    int h;
    int pitch;
    SDL_PixelFormat *format;
    void *pixels;
} SDL_Surface;

typedef union {
    Uint32 type;
} SDL_Event;

#define SDL_INIT_VIDEO       0x00000020u
#define SDL_INIT_AUDIO       0x00000010u
#define SDL_INIT_TIMER       0x00000001u
#define SDL_INIT_JOYSTICK    0x00000200u
#define SDL_INIT_NOPARACHUTE 0x00100000u

#define SDL_RELEASED 0
#define SDL_PRESSED  1
#define SDL_BUTTON_LEFT 1
#define SDL_ENABLE 1

#define KMOD_NONE   0x0000
#define KMOD_LSHIFT 0x0001
#define KMOD_RSHIFT 0x0002
#define KMOD_SHIFT  (KMOD_LSHIFT | KMOD_RSHIFT)

#define AUDIO_S16SYS 0x8010

enum {
    SDLK_BACKSPACE = 8,
    SDLK_TAB       = 9,
    SDLK_RETURN    = 13,
    SDLK_ESCAPE    = 27,
    SDLK_SPACE     = ' ',
    SDLK_PLUS      = '+',
    SDLK_MINUS     = '-',
    SDLK_0 = '0', SDLK_1 = '1', SDLK_2 = '2', SDLK_3 = '3', SDLK_4 = '4',
    SDLK_5 = '5', SDLK_6 = '6', SDLK_7 = '7', SDLK_8 = '8', SDLK_9 = '9',
    SDLK_EQUALS    = '=',
    SDLK_a = 'a', SDLK_b = 'b', SDLK_c = 'c', SDLK_d = 'd', SDLK_e = 'e',
    SDLK_f = 'f', SDLK_g = 'g', SDLK_h = 'h', SDLK_i = 'i', SDLK_j = 'j',
    SDLK_k = 'k', SDLK_l = 'l', SDLK_m = 'm', SDLK_n = 'n', SDLK_o = 'o',
    SDLK_p = 'p', SDLK_q = 'q', SDLK_r = 'r', SDLK_s = 's', SDLK_t = 't',
    SDLK_u = 'u', SDLK_v = 'v', SDLK_w = 'w', SDLK_x = 'x', SDLK_y = 'y',
    SDLK_z = 'z',
    SDLK_DELETE    = 127,

    SDLK_F1 = 0x4000003A,
    SDLK_F2, SDLK_F3, SDLK_F4, SDLK_F5, SDLK_F6, SDLK_F7, SDLK_F8, SDLK_F9, SDLK_F10,
    SDLK_INSERT    = 0x40000049,
    SDLK_HOME,
    SDLK_PAGEUP,
    SDLK_END       = 0x4000004D,
    SDLK_PAGEDOWN,
    SDLK_RIGHT     = 0x4000004F,
    SDLK_LEFT      = 0x40000050,
    SDLK_DOWN      = 0x40000051,
    SDLK_UP        = 0x40000052,
    SDLK_LCTRL     = 0x400000E0,
    SDLK_LSHIFT    = 0x400000E1,
    SDLK_LALT      = 0x400000E2
};

#ifdef __cplusplus
extern "C" {
#endif
Uint32 tux_get_ticks_ms(void);
#ifdef __cplusplus
}
#endif

static inline Uint32 SDL_GetTicks(void) { return tux_get_ticks_ms(); }
static inline void SDL_Delay(Uint32 ms) { (void)ms; }
static inline int SDL_ShowCursor(int toggle) { (void)toggle; return 0; }
static inline const char *SDL_GetError(void) { return ""; }
static inline int SDL_Init(Uint32 flags) { (void)flags; return 0; }
static inline void SDL_Quit(void) {}
static inline int SDL_MUSTLOCK(const SDL_Surface *s) { (void)s; return 0; }
static inline int SDL_LockSurface(SDL_Surface *s) { (void)s; return 0; }
static inline void SDL_UnlockSurface(SDL_Surface *s) { (void)s; }
static inline void SDL_FreeSurface(SDL_Surface *s) { (void)s; }

#endif
