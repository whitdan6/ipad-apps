#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#include "audio.h"
#include "spx.h"

CAudio Audio;
CMusic Music;
CSound Sound;

static bool g_audio_sys_paused = false;

struct TSoundImpl {
    NSURL *url;
    NSMutableArray<AVAudioPlayer *> *players;
    int nextIdx;
    int poolSize;
    TSoundImpl() : url(nil), players(nil), nextIdx(0), poolSize(1) {}
};

struct TMusicImpl {
    NSURL *url;
    AVAudioPlayer *player;
    TMusicImpl() : url(nil), player(nil) {}
};

static float volToFloat(int vol) {
    if (vol <= 0) return 0.0f;
    if (vol >= MIX_MAX_VOLUME) return 1.0f;
    return (float)vol / (float)MIX_MAX_VOLUME;
}

// ---------------- CAudio ----------------

CAudio::CAudio() : IsOpen(false) {}

void CAudio::Open() {
    @autoreleasepool {
        AVAudioSession *session = [AVAudioSession sharedInstance];
        [session setCategory:AVAudioSessionCategoryAmbient error:nil];
        [session setActive:YES error:nil];
    }
    IsOpen = true;
}

void CAudio::Close() {
    if (IsOpen) {
        Music.FreeMusics();
        Sound.FreeSounds();
        IsOpen = false;
    }
}

bool CAudio::CheckOpen() {
    return Audio.IsOpen;
}

// ---------------- CSound ----------------

void TSound::Play(int loop) {
    if (!impl || !impl->url) return;
    if (loop < 0 && active) return;
    if (g_audio_sys_paused) {
        if (loop < 0) {
            loop_count = loop;
            active = true;
        }
        return;
    }
    @autoreleasepool {
        AVAudioPlayer *p = nil;
        if (loop < 0) {
            if (impl->players.count == 0) {
                p = [[AVAudioPlayer alloc] initWithContentsOfURL:impl->url error:nil];
                if (p) [impl->players addObject:p];
            } else {
                p = impl->players[0];
            }
            if (!p) return;
            p.numberOfLoops = -1;
            p.volume = volToFloat(volume);
            if (!p.isPlaying) {
                [p play];
            }
            loop_count = loop;
            active = true;
        } else {
            if (impl->poolSize < 2) impl->poolSize = 2;
            if ((int)impl->players.count < impl->poolSize) {
                p = [[AVAudioPlayer alloc] initWithContentsOfURL:impl->url error:nil];
                if (p) [impl->players addObject:p];
            } else {
                p = impl->players[impl->nextIdx % impl->players.count];
                impl->nextIdx = (impl->nextIdx + 1) % (int)impl->players.count;
            }
            if (!p) return;
            p.numberOfLoops = loop;
            p.volume = volToFloat(volume);
            p.currentTime = 0;
            [p play];
            loop_count = loop;
        }
    }
}

bool CSound::LoadChunk(const std::string& name, const char *filename) {
    if (!Audio.IsOpen || !filename) return false;
    @autoreleasepool {
        NSString *path = [NSString stringWithUTF8String:filename];
        if (!path || ![[NSFileManager defaultManager] fileExistsAtPath:path]) {
            return false;
        }
        TSoundImpl *impl = new TSoundImpl();
        impl->url = [NSURL fileURLWithPath:path];
        impl->players = [NSMutableArray array];
        impl->poolSize = 1;

        TSound s;
        s.impl = impl;
        s.loop_count = 0;
        s.active = false;
        s.volume = param.sound_volume;
        sounds.push_back(s);
        SoundIndex[name] = sounds.size() - 1;
        return true;
    }
}

void CSound::LoadSoundList() {
    if (!Audio.IsOpen) return;
    CSPList list(200);
    if (list.Load(param.sounds_dir, "sounds.lst")) {
        for (size_t i = 0; i < list.Count(); i++) {
            const string& line = list.Line(i);
            string name = SPStrN(line, "name");
            string soundfile = SPStrN(line, "file");
            string path = MakePathStr(param.sounds_dir, soundfile);
            LoadChunk(name, path.c_str());
        }
    }
}

void CSound::FreeSounds() {
    HaltAll();
    @autoreleasepool {
        for (size_t i = 0; i < sounds.size(); i++) {
            if (sounds[i].impl) {
                [sounds[i].impl->players removeAllObjects];
                sounds[i].impl->players = nil;
                sounds[i].impl->url = nil;
                delete sounds[i].impl;
                sounds[i].impl = NULL;
            }
        }
    }
    sounds.clear();
    SoundIndex.clear();
}

size_t CSound::GetSoundIdx(const string& name) const {
    if (!Audio.IsOpen) return (size_t)-1;
    map<string, size_t>::const_iterator it = SoundIndex.find(name);
    if (it == SoundIndex.end()) return (size_t)-1;
    return it->second;
}

void CSound::SetVolume(size_t soundid, int volume) {
    if (!Audio.IsOpen || soundid >= sounds.size()) return;
    volume = clamp(0, volume, MIX_MAX_VOLUME);
    sounds[soundid].volume = volume;
    if (sounds[soundid].impl) {
        float fv = volToFloat(volume);
        @autoreleasepool {
            for (AVAudioPlayer *p in sounds[soundid].impl->players) {
                p.volume = fv;
            }
        }
    }
}

void CSound::SetVolume(const string& name, int volume) {
    SetVolume(GetSoundIdx(name), volume);
}

void CSound::Play(size_t soundid, int loop) {
    if (!Audio.IsOpen || soundid >= sounds.size()) return;
    sounds[soundid].Play(loop);
}

void CSound::Play(const string& name, int loop) {
    Play(GetSoundIdx(name), loop);
}

void CSound::Play(size_t soundid, int loop, int volume) {
    if (!Audio.IsOpen || soundid >= sounds.size()) return;
    SetVolume(soundid, volume);
    sounds[soundid].Play(loop);
}

void CSound::Play(const string& name, int loop, int volume) {
    Play(GetSoundIdx(name), loop, volume);
}

void CSound::Halt(size_t soundid) {
    if (!Audio.IsOpen || soundid >= sounds.size()) return;
    TSound& s = sounds[soundid];
    if (s.loop_count < 0) {
        if (s.impl) {
            @autoreleasepool {
                for (AVAudioPlayer *p in s.impl->players) {
                    [p stop];
                    p.currentTime = 0;
                }
            }
        }
        s.loop_count = 0;
        s.active = false;
    }
}

void CSound::Halt(const string& name) {
    Halt(GetSoundIdx(name));
}

void CSound::HaltAll() {
    if (!Audio.IsOpen) return;
    @autoreleasepool {
        for (size_t i = 0; i < sounds.size(); i++) {
            if (sounds[i].impl) {
                for (AVAudioPlayer *p in sounds[i].impl->players) {
                    [p stop];
                    p.currentTime = 0;
                }
            }
            sounds[i].loop_count = 0;
            sounds[i].active = false;
        }
    }
}

void CSound::SetSystemPaused(bool paused) {
    if (!Audio.IsOpen) return;
    @autoreleasepool {
        for (size_t i = 0; i < sounds.size(); i++) {
            TSound& s = sounds[i];
            if (!s.impl) continue;
            if (paused) {
                for (AVAudioPlayer *p in s.impl->players) {
                    if (p.isPlaying) [p pause];
                }
            } else if (s.active && s.loop_count < 0) {
                s.active = false;
                s.Play(-1);
            }
        }
    }
}

// ---------------- CMusic ----------------

CMusic::CMusic() : loop_count(0), curr_music(NULL), curr_volume(35), sys_paused(false) {}

bool CMusic::LoadPiece(const string& name, const char *filename) {
    if (!Audio.IsOpen || !filename) return false;
    @autoreleasepool {
        NSString *path = [NSString stringWithUTF8String:filename];
        if (!path) return false;
        NSFileManager *fm = [NSFileManager defaultManager];
        if ([[path.pathExtension lowercaseString] isEqualToString:@"ogg"]) {
            NSString *m4a = [[path stringByDeletingPathExtension] stringByAppendingPathExtension:@"m4a"];
            if ([fm fileExistsAtPath:m4a]) {
                path = m4a;
            }
        }
        if (![fm fileExistsAtPath:path]) {
            return false;
        }
        TMusicImpl *impl = new TMusicImpl();
        impl->url = [NSURL fileURLWithPath:path];
        impl->player = nil; // lazy load when played to keep RAM low
        MusicIndex[name] = musics.size();
        musics.push_back(impl);
        return true;
    }
}

void CMusic::LoadMusicList() {
    if (!Audio.IsOpen) return;
    CSPList list(200);
    if (list.Load(param.music_dir, "music.lst")) {
        for (size_t i = 0; i < list.Count(); i++) {
            const string& line = list.Line(i);
            string name = SPStrN(line, "name");
            string musicfile = SPStrN(line, "file");
            string path = MakePathStr(param.music_dir, musicfile);
            LoadPiece(name, path.c_str());
        }
    }

    list.Clear();
    ThemesIndex.clear();
    if (list.Load(param.music_dir, "racing_themes.lst")) {
        themes.resize(list.Count());
        for (size_t i = 0; i < list.Count(); i++) {
            const string& line = list.Line(i);
            string name = SPStrN(line, "name");
            ThemesIndex[name] = i;
            const char *tags[3] = { "race", "wonrace", "lostrace" };
            const char *defs[3] = { "race_1", "wonrace_1", "lostrace_1" };
            for (int k = 0; k < 3; k++) {
                string item = SPStrN(line, tags[k], defs[k]);
                map<string, size_t>::const_iterator it = MusicIndex.find(item);
                themes[i].situation[k] = (it != MusicIndex.end()) ? musics[it->second] : NULL;
            }
        }
    }
}

void CMusic::FreeMusics() {
    Halt();
    @autoreleasepool {
        for (size_t i = 0; i < musics.size(); i++) {
            if (musics[i]) {
                [musics[i]->player stop];
                musics[i]->player = nil;
                musics[i]->url = nil;
                delete musics[i];
            }
        }
    }
    musics.clear();
    MusicIndex.clear();
    themes.clear();
    ThemesIndex.clear();
    curr_music = NULL;
    loop_count = 0;
}

size_t CMusic::GetMusicIdx(const string& name) const {
    if (!Audio.IsOpen) return (size_t)-1;
    map<string, size_t>::const_iterator it = MusicIndex.find(name);
    if (it == MusicIndex.end()) return (size_t)-1;
    return it->second;
}

size_t CMusic::GetThemeIdx(const string& theme) const {
    if (!Audio.IsOpen) return (size_t)-1;
    map<string, size_t>::const_iterator it = ThemesIndex.find(theme);
    if (it == ThemesIndex.end()) return (size_t)-1;
    return it->second;
}

void CMusic::SetVolume(int volume) {
    curr_volume = clamp(0, volume, MIX_MAX_VOLUME);
    if (curr_music && curr_music->player) {
        curr_music->player.volume = volToFloat(curr_volume);
    }
}

void CMusic::Update() {
    // AVAudioPlayer preserves volume across loops; nothing needed per frame.
}

bool CMusic::Play(TMusicImpl* music, int loop, int volume) {
    if (!music) return false;
    int vol = clamp(0, volume, MIX_MAX_VOLUME);
    if (music != curr_music) {
        Halt();
        curr_music = music;
        loop_count = loop;
        @autoreleasepool {
            if (!curr_music->player && curr_music->url) {
                curr_music->player = [[AVAudioPlayer alloc] initWithContentsOfURL:curr_music->url error:nil];
            }
            if (curr_music->player) {
                curr_music->player.numberOfLoops = (loop < 0) ? -1 : loop;
                curr_music->player.volume = volToFloat(vol);
                curr_music->player.currentTime = 0;
                if (!sys_paused && !g_audio_sys_paused) {
                    [curr_music->player play];
                }
            }
        }
    } else if (curr_music->player) {
        curr_music->player.volume = volToFloat(vol);
    }
    return true;
}

bool CMusic::Play(size_t musid, int loop) {
    if (!Audio.IsOpen || musid >= musics.size()) return false;
    return Play(musics[musid], loop, curr_volume);
}

bool CMusic::Play(const string& name, int loop) {
    return Play(GetMusicIdx(name), loop);
}

bool CMusic::Play(size_t musid, int loop, int volume) {
    if (!Audio.IsOpen || musid >= musics.size()) return false;
    return Play(musics[musid], loop, volume);
}

bool CMusic::Play(const string& name, int loop, int volume) {
    return Play(GetMusicIdx(name), loop, volume);
}

bool CMusic::PlayTheme(size_t theme, ESituation situation) {
    if (theme >= themes.size() || situation >= SITUATION_COUNT) return false;
    return Play(themes[theme].situation[situation], -1, curr_volume);
}

void CMusic::Halt() {
    @autoreleasepool {
        if (curr_music && curr_music->player) {
            [curr_music->player stop];
            curr_music->player = nil; // free decoder buffer when switching tracks
        }
    }
    loop_count = -1;
    curr_music = NULL;
}

void CMusic::SetSystemPaused(bool paused) {
    sys_paused = paused;
    if (!curr_music || !curr_music->player) return;
    @autoreleasepool {
        if (paused) {
            if (curr_music->player.isPlaying) [curr_music->player pause];
        } else {
            if (!curr_music->player.isPlaying) [curr_music->player play];
        }
    }
}

extern "C" void tux_audio_set_paused(int paused) {
    g_audio_sys_paused = (paused != 0);
    Music.SetSystemPaused(g_audio_sys_paused);
    Sound.SetSystemPaused(g_audio_sys_paused);
}
