#ifndef AUDIO_H
#define AUDIO_H

#include "bh.h"
#include <vector>
#include <map>

#define MIX_MAX_VOLUME 128

class CAudio {
public:
    CAudio();
    void Open();
    void Close();
    static bool CheckOpen();
    bool IsOpen;
};

struct TSoundImpl;

struct TSound {
    TSoundImpl *impl;
    int loop_count;
    bool active;
    int volume;
    TSound() : impl(NULL), loop_count(0), active(false), volume(128) {}
    void Play(int loop);
};

class CSound {
private:
    vector<TSound> sounds;
    map<string, size_t> SoundIndex;
public:
    bool LoadChunk(const std::string& name, const char *filename);
    void LoadSoundList();
    size_t GetSoundIdx(const string& name) const;

    void SetVolume(size_t soundid, int volume);
    void SetVolume(const string& name, int volume);

    void Play(size_t soundid, int loop);
    void Play(const string& name, int loop);
    void Play(size_t soundid, int loop, int volume);
    void Play(const string& name, int loop, int volume);

    void Halt(size_t soundid);
    void Halt(const string& name);
    void HaltAll();
    void FreeSounds();

    void SetSystemPaused(bool paused);
};

enum ESituation {
    MUS_RACING = 0,
    MUS_WONRACE = 1,
    MUS_LOSTRACE = 2,
    SITUATION_COUNT
};

struct TMusicImpl;

class CMusic {
private:
    vector<TMusicImpl*> musics;
    map<string, size_t> MusicIndex;

    struct Situation { TMusicImpl* situation[SITUATION_COUNT]; };
    vector<Situation> themes;
    map<string, size_t> ThemesIndex;

    int loop_count;
    TMusicImpl* curr_music;
    int curr_volume;
    bool sys_paused;

    bool Play(TMusicImpl* music, int loop, int volume);
public:
    CMusic();

    bool LoadPiece(const string& name, const char *filename);
    void LoadMusicList();
    size_t GetMusicIdx(const string& name) const;
    size_t GetThemeIdx(const string& theme) const;

    void SetVolume(int volume);
    void Update();
    bool Play(size_t musid, int loop);
    bool Play(const string& name, int loop);
    bool Play(size_t musid, int loop, int volume);
    bool Play(const string& name, int loop, int volume);
    bool PlayTheme(size_t theme, ESituation situation);
    void Halt();
    void FreeMusics();

    void SetSystemPaused(bool paused);
};

extern CAudio Audio;
extern CMusic Music;
extern CSound Sound;

extern "C" void tux_audio_set_paused(int paused);

#endif
