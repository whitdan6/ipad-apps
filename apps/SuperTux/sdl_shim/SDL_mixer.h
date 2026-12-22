#ifndef ST_SDL_MIXER_SHIM_H
#define ST_SDL_MIXER_SHIM_H

#include "SDL.h"

#ifdef __cplusplus
extern "C" {
#endif

#define AUDIO_S16SYS 0x8010
#define AUDIO_S16    AUDIO_S16SYS
#define MIX_DEFAULT_FORMAT AUDIO_S16SYS
#define MIX_DEFAULT_FREQUENCY 22050
#define MIX_DEFAULT_CHANNELS 2

typedef struct Mix_Chunk Mix_Chunk;
typedef struct Mix_Music Mix_Music;

int        Mix_OpenAudio(int frequency, Uint16 format, int channels, int chunksize);
void       Mix_CloseAudio(void);
int        Mix_AllocateChannels(int numchans);
int        Mix_ReserveChannels(int num);
int        Mix_SetPanning(int channel, Uint8 left, Uint8 right);
int        Mix_UnregisterAllEffects(int channel);

Mix_Chunk *Mix_LoadWAV(const char *file);
void       Mix_FreeChunk(Mix_Chunk *chunk);
int        Mix_PlayChannel(int channel, Mix_Chunk *chunk, int loops);

Mix_Music *Mix_LoadMUS(const char *file);
void       Mix_FreeMusic(Mix_Music *music);
int        Mix_PlayMusic(Mix_Music *music, int loops);
int        Mix_HaltMusic(void);
void       st_ios_audio_set_paused(int paused);

#ifdef __cplusplus
}
#endif

#endif /* ST_SDL_MIXER_SHIM_H */
