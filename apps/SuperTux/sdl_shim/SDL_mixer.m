#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#import <AudioToolbox/AudioToolbox.h>
#include "SDL_mixer.h"
#include <stddef.h>

typedef struct jar_xm_context_t jar_xm_context_t;
int jar_xm_create_context_from_file(jar_xm_context_t **ctx, uint32_t rate, const char *filename);
void jar_xm_free_context(jar_xm_context_t *ctx);
void jar_xm_generate_samples(jar_xm_context_t *ctx, float *output, size_t numsamples);
void jar_xm_set_max_loop_count(jar_xm_context_t *ctx, uint8_t loopcnt);

#include <math.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

enum { kRate = 44100, kChannels = 16, kBufFrames = 1024, kBufCount = 3 };

struct Mix_Chunk {
    int16_t *pcm;   /* stereo interleaved */
    int frames;
};

struct Mix_Music {
    char *path;
    int silent;
};

typedef struct {
    Mix_Chunk *chunk;
    int pos;
    int loopsLeft; /* -1 infinite */
    Uint8 left;
    Uint8 right;
    int active;
} Voice;

static AudioQueueRef g_queue = NULL;
static int g_open = 0;
static pthread_mutex_t g_audioLock = PTHREAD_MUTEX_INITIALIZER;
static Voice g_voices[kChannels];
static Mix_Music *g_music = NULL;
static jar_xm_context_t *g_xm = NULL;
static int g_musicLoops = 0;
static int g_musicPlaying = 0;
static float g_musicBuf[kBufFrames * 2];

static uint16_t rd16(const uint8_t *p) { return (uint16_t)(p[0] | (p[1] << 8)); }
static uint32_t rd32(const uint8_t *p) { return (uint32_t)(p[0] | (p[1] << 8) | (p[2] << 16) | (p[3] << 24)); }

static int16_t *load_wav_stereo(const char *file, int *outFrames) {
    NSData *data = [NSData dataWithContentsOfFile:[NSString stringWithUTF8String:file]];
    if (!data || data.length < 44) return NULL;
    const uint8_t *b = (const uint8_t *)data.bytes;
    if (memcmp(b, "RIFF", 4) || memcmp(b + 8, "WAVE", 4)) return NULL;

    int channels = 0, rate = 0, bits = 0, format = 0;
    const uint8_t *pcm = NULL;
    uint32_t pcmBytes = 0;
    uint32_t off = 12;
    while (off + 8 <= data.length) {
        uint32_t sz = rd32(b + off + 4);
        if (memcmp(b + off, "fmt ", 4) == 0 && off + 8 + 16 <= data.length) {
            format = rd16(b + off + 8);
            channels = rd16(b + off + 10);
            rate = (int)rd32(b + off + 12);
            bits = rd16(b + off + 22);
        } else if (memcmp(b + off, "data", 4) == 0) {
            pcm = b + off + 8;
            pcmBytes = sz;
            if (off + 8 + pcmBytes > data.length) pcmBytes = (uint32_t)data.length - off - 8;
        }
        off += 8 + sz + (sz & 1);
    }
    if (format != 1 || !pcm || channels < 1 || channels > 2 || rate <= 0) return NULL;
    if (bits != 8 && bits != 16) return NULL;

    int srcFrames = (int)(pcmBytes / (uint32_t)(channels * (bits / 8)));
    if (srcFrames <= 0) return NULL;
    int dstFrames = (int)((int64_t)srcFrames * kRate / rate);
    if (dstFrames < 1) dstFrames = 1;
    int16_t *out = (int16_t *)malloc((size_t)dstFrames * 2 * sizeof(int16_t));
    if (!out) return NULL;

    for (int i = 0; i < dstFrames; i++) {
        double srcPos = (double)i * (double)rate / (double)kRate;
        int i0 = (int)srcPos;
        int i1 = i0 + 1;
        if (i0 >= srcFrames) i0 = srcFrames - 1;
        if (i1 >= srcFrames) i1 = srcFrames - 1;
        double frac = srcPos - (double)i0;
        int16_t s0l, s0r, s1l, s1r;
        if (bits == 16) {
            const int16_t *s = (const int16_t *)pcm;
            s0l = s[i0 * channels];
            s0r = channels == 2 ? s[i0 * channels + 1] : s0l;
            s1l = s[i1 * channels];
            s1r = channels == 2 ? s[i1 * channels + 1] : s1l;
        } else {
            s0l = (int16_t)(((int)pcm[i0 * channels] - 128) << 8);
            s0r = channels == 2 ? (int16_t)(((int)pcm[i0 * channels + 1] - 128) << 8) : s0l;
            s1l = (int16_t)(((int)pcm[i1 * channels] - 128) << 8);
            s1r = channels == 2 ? (int16_t)(((int)pcm[i1 * channels + 1] - 128) << 8) : s1l;
        }
        out[i * 2] = (int16_t)(s0l + (s1l - s0l) * frac);
        out[i * 2 + 1] = (int16_t)(s0r + (s1r - s0r) * frac);
    }
    *outFrames = dstFrames;
    return out;
}

static void mix_buffer(int16_t *out, int frames) {
    memset(out, 0, (size_t)frames * 2 * sizeof(int16_t));
    pthread_mutex_lock(&g_audioLock);

    if (g_musicPlaying && g_xm) {
        jar_xm_generate_samples(g_xm, g_musicBuf, (size_t)frames);
        for (int i = 0; i < frames * 2; i++) {
            int v = (int)(g_musicBuf[i] * 22000.0f);
            if (v > 32767) v = 32767;
            if (v < -32768) v = -32768;
            out[i] = (int16_t)v;
        }
        if (g_musicLoops == 0) {
            /* SuperTux passes loops=0 for jingles. jar_xm loops forever, so stop
               once the player reports it has wrapped. We approximate by leaving
               looping music alone and stopping jingles after one pass via
               jar_xm loop count if available. */
        }
    }

    for (int c = 0; c < kChannels; c++) {
        Voice *v = &g_voices[c];
        if (!v->active || !v->chunk) continue;
        for (int i = 0; i < frames; i++) {
            if (v->pos >= v->chunk->frames) {
                if (v->loopsLeft == 0) { v->active = 0; break; }
                if (v->loopsLeft > 0) v->loopsLeft--;
                v->pos = 0;
            }
            int l = out[i * 2] + (v->chunk->pcm[v->pos * 2] * v->left) / 255;
            int r = out[i * 2 + 1] + (v->chunk->pcm[v->pos * 2 + 1] * v->right) / 255;
            if (l > 32767) l = 32767;
            if (l < -32768) l = -32768;
            if (r > 32767) r = 32767;
            if (r < -32768) r = -32768;
            out[i * 2] = (int16_t)l;
            out[i * 2 + 1] = (int16_t)r;
            v->pos++;
        }
    }
    pthread_mutex_unlock(&g_audioLock);
}

static void queue_cb(void *user, AudioQueueRef queue, AudioQueueBufferRef buf) {
    (void)user;
    int frames = (int)(buf->mAudioDataBytesCapacity / (2 * sizeof(int16_t)));
    mix_buffer((int16_t *)buf->mAudioData, frames);
    buf->mAudioDataByteSize = buf->mAudioDataBytesCapacity;
    AudioQueueEnqueueBuffer(queue, buf, 0, NULL);
}

int Mix_OpenAudio(int frequency, Uint16 format, int channels, int chunksize) {
    (void)frequency; (void)format; (void)channels; (void)chunksize;
    if (g_open) return 0;

    [[AVAudioSession sharedInstance] setCategory:AVAudioSessionCategoryAmbient error:nil];
    [[AVAudioSession sharedInstance] setActive:YES error:nil];

    AudioStreamBasicDescription desc;
    memset(&desc, 0, sizeof(desc));
    desc.mSampleRate = kRate;
    desc.mFormatID = kAudioFormatLinearPCM;
    desc.mFormatFlags = kLinearPCMFormatFlagIsSignedInteger | kLinearPCMFormatFlagIsPacked;
    desc.mChannelsPerFrame = 2;
    desc.mBitsPerChannel = 16;
    desc.mBytesPerFrame = 4;
    desc.mFramesPerPacket = 1;
    desc.mBytesPerPacket = 4;

    if (AudioQueueNewOutput(&desc, queue_cb, NULL, NULL, NULL, 0, &g_queue) != noErr) return -1;
    for (int i = 0; i < kBufCount; i++) {
        AudioQueueBufferRef buf = NULL;
        AudioQueueAllocateBuffer(g_queue, kBufFrames * 4, &buf);
        buf->mAudioDataByteSize = kBufFrames * 4;
        memset(buf->mAudioData, 0, buf->mAudioDataByteSize);
        AudioQueueEnqueueBuffer(g_queue, buf, 0, NULL);
    }
    for (int i = 0; i < kChannels; i++) {
        g_voices[i].left = 255;
        g_voices[i].right = 255;
    }
    AudioQueueStart(g_queue, NULL);
    g_open = 1;
    return 0;
}

void Mix_CloseAudio(void) {
    if (!g_open) return;
    AudioQueueStop(g_queue, true);
    AudioQueueDispose(g_queue, true);
    g_queue = NULL;
    g_open = 0;
}

int Mix_AllocateChannels(int numchans) { return numchans; }
int Mix_ReserveChannels(int num) { return num; }

int Mix_SetPanning(int channel, Uint8 left, Uint8 right) {
    if (channel < 0 || channel >= kChannels) return 0;
    pthread_mutex_lock(&g_audioLock);
    g_voices[channel].left = left;
    g_voices[channel].right = right;
    pthread_mutex_unlock(&g_audioLock);
    return 1;
}

int Mix_UnregisterAllEffects(int channel) { (void)channel; return 1; }

Mix_Chunk *Mix_LoadWAV(const char *file) {
    int frames = 0;
    int16_t *pcm = load_wav_stereo(file, &frames);
    if (!pcm) return NULL;
    Mix_Chunk *chunk = (Mix_Chunk *)calloc(1, sizeof(Mix_Chunk));
    if (!chunk) { free(pcm); return NULL; }
    chunk->pcm = pcm;
    chunk->frames = frames;
    return chunk;
}

void Mix_FreeChunk(Mix_Chunk *chunk) {
    if (!chunk) return;
    free(chunk->pcm);
    free(chunk);
}

int Mix_PlayChannel(int channel, Mix_Chunk *chunk, int loops) {
    if (!chunk || !g_open) return -1;
    pthread_mutex_lock(&g_audioLock);
    int slot = channel;
    if (slot < 0 || slot >= kChannels) {
        slot = -1;
        for (int i = 2; i < kChannels; i++) {
            if (!g_voices[i].active) { slot = i; break; }
        }
        if (slot < 0) slot = 2;
    }
    g_voices[slot].chunk = chunk;
    g_voices[slot].pos = 0;
    g_voices[slot].loopsLeft = loops;
    g_voices[slot].active = 1;
    pthread_mutex_unlock(&g_audioLock);
    return slot;
}

Mix_Music *Mix_LoadMUS(const char *file) {
    Mix_Music *m = (Mix_Music *)calloc(1, sizeof(Mix_Music));
    if (!m) return NULL;
    m->path = strdup(file ? file : "");
    size_t n = strlen(m->path);
    if (n >= 4 && strcasecmp(m->path + n - 4, ".ogg") == 0) {
        m->silent = 1;
        return m;
    }
    /* Probe the module now so a missing file fails the same way SDL_mixer would. */
    jar_xm_context_t *ctx = NULL;
    if (jar_xm_create_context_from_file(&ctx, kRate, m->path) != 0 || !ctx) {
        free(m->path);
        free(m);
        return NULL;
    }
    jar_xm_free_context(ctx);
    return m;
}

void Mix_FreeMusic(Mix_Music *music) {
    if (!music) return;
    free(music->path);
    free(music);
}

int Mix_PlayMusic(Mix_Music *music, int loops) {
    if (!music || !g_open) return -1;
    pthread_mutex_lock(&g_audioLock);
    if (g_xm) {
        jar_xm_free_context(g_xm);
        g_xm = NULL;
    }
    g_music = music;
    g_musicLoops = loops;
    g_musicPlaying = 0;
    if (!music->silent) {
        if (jar_xm_create_context_from_file(&g_xm, kRate, music->path) == 0 && g_xm) {
            if (loops == 0) jar_xm_set_max_loop_count(g_xm, 1);
            else jar_xm_set_max_loop_count(g_xm, 0);
            g_musicPlaying = 1;
        }
    } else {
        g_musicPlaying = 1;
    }
    pthread_mutex_unlock(&g_audioLock);
    return 0;
}

void st_ios_audio_set_paused(int paused) {
    if (!g_open || !g_queue) return;
    if (paused) AudioQueuePause(g_queue);
    else AudioQueueStart(g_queue, NULL);
}

int Mix_HaltMusic(void) {
    pthread_mutex_lock(&g_audioLock);
    g_musicPlaying = 0;
    if (g_xm) {
        jar_xm_free_context(g_xm);
        g_xm = NULL;
    }
    g_music = NULL;
    pthread_mutex_unlock(&g_audioLock);
    return 0;
}
