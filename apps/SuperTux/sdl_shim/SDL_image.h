#ifndef ST_SDL_IMAGE_SHIM_H
#define ST_SDL_IMAGE_SHIM_H

#include "SDL.h"

#ifdef __cplusplus
extern "C" {
#endif

SDL_Surface *IMG_Load(const char *file);

#ifdef __cplusplus
}
#endif

#endif /* ST_SDL_IMAGE_SHIM_H */
