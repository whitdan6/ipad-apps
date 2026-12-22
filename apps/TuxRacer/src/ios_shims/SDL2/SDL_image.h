#ifndef IOS_SHIM_SDL2_IMAGE_H
#define IOS_SHIM_SDL2_IMAGE_H
#include "SDL.h"
static inline SDL_Surface *IMG_Load(const char *file) { (void)file; return NULL; }
#endif
