#import "SHAudio.h"
#import <AVFoundation/AVFoundation.h>
#import <math.h>

@interface SHAudio ()
@property(nonatomic, strong) AVAudioPlayer *jumpPlayer;
@property(nonatomic, strong) AVAudioPlayer *landPlayer;
@property(nonatomic, strong) AVAudioPlayer *collectPlayer;
@property(nonatomic, strong) AVAudioPlayer *trickPlayer;
@property(nonatomic, strong) AVAudioPlayer *music;
@property(nonatomic, strong) AVAudioPlayer *clink;
@property(nonatomic, strong) NSMutableDictionary *cues;
@property(nonatomic, assign) BOOL cuesStarted;
@end

@implementation SHAudio

+ (instancetype)sharedAudio {
    static SHAudio *shared = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        shared = [[SHAudio alloc] init];
    });
    return shared;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        [[AVAudioSession sharedInstance] setCategory:AVAudioSessionCategoryAmbient error:nil];
        [[AVAudioSession sharedInstance] setActive:YES error:nil];
        _muted = YES;
        _clink = [self playerWithChordFreq1:1320 freq2:2284 duration:.36 volume:.24];
        _jumpPlayer = [self playerWithSweepFrom:280.0 to:620.0 duration:0.14 volume:0.35];
        _landPlayer = [self playerWithSweepFrom:160.0 to:75.0 duration:0.10 volume:0.30];
        _collectPlayer = [self playerWithChordFreq1:659.25 freq2:987.77 duration:0.18 volume:0.32];
        _trickPlayer = [self playerWithChordFreq1:523.25 freq2:783.99 duration:0.28 volume:0.36];
    }
    return self;
}

- (NSData *)wavDataFromSamples:(const int16_t *)samples count:(uint32_t)count sampleRate:(uint32_t)rate {
    uint32_t dataBytes = count * 2;
    uint32_t riffSize = 36 + dataBytes;
    uint16_t audioFmt = 1, channels = 1, blockAlign = 2, bitsPerSample = 16;
    uint32_t byteRate = rate * blockAlign;
    uint32_t fmtSize = 16;

    NSMutableData *d = [NSMutableData dataWithCapacity:44 + dataBytes];
    [d appendBytes:"RIFF" length:4];
    [d appendBytes:&riffSize length:4];
    [d appendBytes:"WAVEfmt " length:8];
    [d appendBytes:&fmtSize length:4];
    [d appendBytes:&audioFmt length:2];
    [d appendBytes:&channels length:2];
    [d appendBytes:&rate length:4];
    [d appendBytes:&byteRate length:4];
    [d appendBytes:&blockAlign length:2];
    [d appendBytes:&bitsPerSample length:2];
    [d appendBytes:"data" length:4];
    [d appendBytes:&dataBytes length:4];
    [d appendBytes:samples length:dataBytes];
    return d;
}

- (AVAudioPlayer *)playerWithSweepFrom:(double)f0 to:(double)f1 duration:(double)dur volume:(double)vol {
    uint32_t rate = 22050;
    uint32_t count = (uint32_t)(rate * dur);
    int16_t *buf = (int16_t *)malloc(count * sizeof(int16_t));
    if (!buf)
        return nil;
    double phase = 0.0;
    for (uint32_t i = 0; i < count; i++) {
        double t = (double)i / (double)count;
        double freq = f0 + (f1 - f0) * t;
        phase += 2.0 * M_PI * freq / (double)rate;
        double env = sin(M_PI * t);
        buf[i] = (int16_t)(sin(phase) * env * vol * 32767.0);
    }
    NSData *wav = [self wavDataFromSamples:buf count:count sampleRate:rate];
    free(buf);
    AVAudioPlayer *p = [[AVAudioPlayer alloc] initWithData:wav error:nil];
    [p prepareToPlay];
    return p;
}

- (AVAudioPlayer *)playerWithChordFreq1:(double)f1 freq2:(double)f2 duration:(double)dur volume:(double)vol {
    uint32_t rate = 22050;
    uint32_t count = (uint32_t)(rate * dur);
    int16_t *buf = (int16_t *)malloc(count * sizeof(int16_t));
    if (!buf)
        return nil;
    for (uint32_t i = 0; i < count; i++) {
        double t = (double)i / (double)rate;
        double u = (double)i / (double)count;
        double env = (1.0 - u) * (1.0 - u);
        double s = 0.5 * sin(2.0 * M_PI * f1 * t) + 0.5 * sin(2.0 * M_PI * f2 * t);
        buf[i] = (int16_t)(s * env * vol * 32767.0);
    }
    NSData *wav = [self wavDataFromSamples:buf count:count sampleRate:rate];
    free(buf);
    AVAudioPlayer *p = [[AVAudioPlayer alloc] initWithData:wav error:nil];
    [p prepareToPlay];
    return p;
}

- (void)play:(AVAudioPlayer *)p {
    if (self.muted || !p)
        return;
    p.currentTime = 0;
    [p play];
}

- (void)playJump {
    [self play:self.jumpPlayer];
}
- (void)playLand {
    [self play:self.landPlayer];
}
- (void)playCollect {
    [self play:self.collectPlayer];
}
- (void)playTrick {
    [self play:self.trickPlayer];
}

// Same eight-bar arrangement as audio.ts. Synthesize once, then let the
// audio hardware loop a mono buffer without timers or main-thread scheduling.
static double pitch(int midi) { return 440 * exp2((midi - 69) / 12.0); }
static void voice(float *mix, int start, double hz, double seconds, double level, const float *harmonics,
                  int count) {
    int n = (int)(seconds * 22050);
    for (int i = 0; i < n; i++) {
        double phase = 2 * M_PI * hz * i / 22050.0;
        double env = MIN(1, i / 88.) * exp(-8. * i / n);
        double sample = 0;
        for (int j = 0; j < count; j++)
            sample += harmonics[j] * sin((j + 1) * phase);
        mix[(start + i) % (15 * 22050)] += sample * env * level;
    }
}
- (NSData *)score {
    static const int lead[8][8] = {{79, 0, 83, 86, 83, 0, 79, 74},   {76, 79, 83, 0, 79, 76, 74, 71},
                                   {72, 0, 76, 79, 76, 79, 84, 0},   {81, 78, 74, 78, 81, 0, 78, 74},
                                   {79, 83, 86, 83, 79, 0, 74, 79},  {84, 0, 83, 79, 76, 79, 76, 72},
                                   {81, 84, 81, 76, 72, 76, 81, 84}, {86, 0, 81, 78, 74, 78, 81, 83}};
    static const int harmony[8][4] = {{43, 67, 71, 74}, {40, 64, 67, 71}, {48, 64, 67, 72}, {38, 62, 66, 69},
                                      {43, 67, 71, 74}, {48, 64, 67, 72}, {45, 64, 69, 72}, {38, 60, 66, 69}};
    static const float bell[] = {1, .08, .42, .03, .16, .01, .05}, bass[] = {1, .5, .22, .08},
                       wood[] = {1, .02, .18, .01, .05};
    int count = 15 * 22050;
    float *mix = calloc(count, sizeof(float));
    int16_t *pcm = calloc(count, sizeof(int16_t));
    if (!mix || !pcm) {
        free(mix);
        free(pcm);
        return nil;
    }
    for (int i = 0; i < 64; i++) {
        int bar = i / 8, beat = i % 8, start = i * count / 64, note = lead[bar][beat];
        voice(mix, start, pitch(harmony[bar][0] + (beat % 2 ? (beat == 7 ? 7 : 12) : 0)), .3,
              beat % 2   ? .055
              : beat % 4 ? .085
                         : .11,
              bass, 4);
        if (beat % 2)
            for (int j = 1; j <= 3; j++)
                voice(mix, start, pitch(harmony[bar][j] - 12), .22, .03, wood, 5);
        if (note) {
            voice(mix, start, pitch(note), .95, .055, bell, 7);
            voice(mix, start, pitch(note) * 2.76, .32, .012, bell, 1);
        }
        for (int k = 0; k < 3; k++) {
            int at = start + 397 * k;
            voice(mix, at, 5200 + k * 370, .11, (beat % 2 ? .02 : .012) * (1 - k * .22), bell, 1);
            voice(mix, at, (5200 + k * 370) * 1.47, .07, .006, bell, 1);
        }
    }
    for (int i = 0; i < count; i++)
        pcm[i] = 32767 * fmax(-1, fmin(1, mix[i] * 1.5));
    NSData *wav = [self wavDataFromSamples:pcm count:count sampleRate:22050];
    free(mix);
    free(pcm);
    return wav;
}
// The race cues of audio.ts, note for note. Each row is one voice.
typedef enum { sine, glock, marimba, bassline, brass, engine } Timbre;
typedef struct {
    const char *cue;
    float hz, to, level, seconds, delay;
    Timbre timbre;
} Note;
// The glockenspiel of audio.ts: a bell and its bright overtone.
#define BELL(cue, hz, level, at)                                                                              \
    {cue, hz, hz, level, .95, at, glock}, { cue, hz * 2.76, hz * 2.76, level * .22, .32, at, sine }
#define CHIME(cue, hz, level, at)                                                                             \
    { cue, hz, hz, level, .63, at, glock }
static const Note notes[] = {
    CHIME("summit.fall", 988, .042, 0),
    CHIME("summit.fall", 1480, .042, .096),
    CHIME("summit.fall", 1175, .042, .192),
    CHIME("summit.fall", 1976, .042, .288),
    {"summit.fall", 710, 1680, .044, .34, .15, glock},
    {"summit.catch", 128, 49, .13, .35, 0, bassline},
    CHIME("summit.catch", 784, .042, 0),
    CHIME("summit.catch", 1175, .042, .096),
    CHIME("summit.carry", 1568, .028, 0),
    CHIME("summit.carry", 2349, .028, .096),
    CHIME("summit.setDown", 880, .042, 0),
    CHIME("summit.setDown", 1319, .042, .096),
    {"summit.yeti", 121, 58, .05, .81, 0, brass},
    {"summit.yeti", 125, 58, .05, .81, 0, brass},
    {"summit.yeti", 129, 58, .05, .81, 0, brass},
    {"summit.throw", 180, 720, .029, .42, 0, brass},
    {"summit.throw", 720, 180, .03, .68, .39, brass},
    {"summit.throw", 252, 1008, .029, .42, 0, brass},
    {"summit.throw", 1008, 252, .03, .68, .39, brass},
    {"summit.throw", 317, 1268, .029, .42, 0, brass},
    {"summit.throw", 1268, 317, .03, .68, .39, brass},
    CHIME("summit.plane", 294, .042, 0),
    CHIME("summit.plane", 370, .042, .096),
    CHIME("summit.plane", 440, .042, .192),
    {"summit.hook", 760, 175, .09, .12, 0, marimba},
    {"summit.snap", 760, 175, .09, .12, 0, marimba},
    CHIME("summit.lap", 523, .042, 0),
    CHIME("summit.lap", 659, .042, .096),
    CHIME("summit.lap", 784, .042, .192),
    CHIME("summit.finish", 392, .068, 0),
    CHIME("summit.finish", 494, .068, .096),
    CHIME("summit.finish", 587, .068, .192),
    CHIME("summit.finish", 784, .068, .288),
    CHIME("summit.finish", 988, .068, .384),
    CHIME("summit.finish", 1175, .068, .48),
    {"summit.finish", 196, 196, .044, 1.28, .58, brass},
    {"summit.finish", 247, 247, .044, 1.28, .58, brass},
    {"summit.finish", 294, 294, .044, 1.28, .58, brass},
    {"summit.finish", 392, 392, .044, 1.28, .58, brass},
    {"summit.ramp", 147, 392, .06, .8, 0, brass},
    {"summit.lava", 100, 400, .072, .42, 0, brass},
    CHIME("summit.bells", 784, .026, 0),
    CHIME("summit.bells", 988, .026, .096),
    CHIME("summit.bells", 1175, .026, .192),
    CHIME("summit.glacier", 1568, .024, 0),
    CHIME("summit.glacier", 2352, .024, .096),
    {"summit.court", 294, 293, .075, 2.6, 0, glock},
    {"summit.court", 591, 589, .0373, 2.6, 0, glock},
    {"summit.court", 800, 797, .0276, 2.6, 0, glock},
    {"summit.court", 1205, 1201, .0183, 2.6, 0, glock},
    {"summit.bat", 3600, 1500, .021, .1, 0, glock},
    {"summit.bat", 240, 160, .022, .064, .03, marimba},
    {"summit.bat", 3600, 1500, .021, .1, .096, glock},
    {"summit.bat", 240, 160, .022, .064, .126, marimba},
    CHIME("summit.pop", 659, .025, 0),
    CHIME("summit.pop", 988, .025, .096),
    // A 0.3 s length of propeller, asked for again as it ends.
    {"summit.engine", 81, 75, .067, .32, 0, engine},
    {"summit.engine", 79, 73, .067, .32, .078, engine},
    {"summit.engine", 77, 72, .067, .32, .156, engine},
    {"summit.engine", 79, 73, .067, .32, .234, engine},
    {"summit.bone", 330, 294, .057, .33, 0, marimba},
    {"summit.bone", 247, 220, .045, .31, .17, marimba},
    {"summit.rumble", 110, 55, .087, .66, 0, bassline},
    {"summit.rumble", 110, 55, .087, .66, .27, bassline},
    {"summit.drip", 1175, 880, .019, .41, 0, glock},
    {"summit.wheel", 340, 180, .027, .12, 0, marimba},
    {"summit.wheel", 340, 180, .027, .12, .25, marimba},
    BELL("shield", 784, .044, 0),
    BELL("shield", 1175, .044, .048),
    BELL("shield", 1568, .044, .096),
    BELL("shield", 1976, .044, .144),
    {"slick", 380, 68, .065, .18, 0, sine},
    BELL("slick", 1976, .027, 0),
    BELL("slick", 1319, .027, .031),
    BELL("slick", 2637, .027, .062),
    BELL("slick", 1568, .027, .093),
    BELL("slick", 2349, .027, .124),
    {"turbo", 144, 880, .08, .57, 0, brass},
    {"turbo", 330, 1320, .048, .45, .07, sine},
    {"turbo", 5200, 5122, .02, .11, 0, sine},
    {"pulse", 684, 92, .11, .42, 0, marimba},
    BELL("pulse", 1175, .065, 0),
    {"count", 495, 495, .08, .22, 0, brass},
    BELL("count", 784, .04, 0),
    {"go", 784, 784, .052, .16, 0, brass},
    {"go", 988, 988, .052, .16, 0, brass},
    {"go", 1175, 1175, .052, .16, 0, brass},
    BELL("go", 1568, .085, 0),
    {"snowHit", 157, 42, .21, .31, 0, sine},
    {"snowHit", 402, 245, .064, .23, .1, marimba},
    {"snowHit", 245, 402, .064, .23, .21, marimba},
    {"snowHit", 402, 245, .064, .23, .32, marimba},
    {"snowHit", 245, 402, .064, .23, .43, marimba},
};
enum { noteCount = sizeof notes / sizeof *notes, cueRate = 22050 };

- (NSData *)cue:(const char *)name {
    static const float partials[][7] = {{1},
                                        {1, .08, .42, .03, .16, .01, .05},
                                        {1, .02, .18, .01, .05},
                                        {1, .5, .22, .08},
                                        {1, .55, .32, .18, .09, .04},
                                        {1, .42, .2, .09, .04}};
    double length = 0;
    for (int i = 0; i < noteCount; i++)
        if (!strcmp(notes[i].cue, name))
            length = MAX(length, notes[i].delay + notes[i].seconds);
    int count = length * cueRate;
    float *mix = calloc(count, sizeof(float));
    int16_t *pcm = calloc(count, sizeof(int16_t));
    if (!mix || !pcm) {
        free(mix);
        free(pcm);
        return nil;
    }
    for (int i = 0; i < noteCount; i++) {
        const Note n = notes[i];
        if (strcmp(n.cue, name))
            continue;
        int first = n.delay * cueRate, all = n.seconds * cueRate;
        double phase = 0;
        for (int k = 0; k < all && first + k < count; k++) {
            double u = (double)k / all, hz = n.hz * pow(n.to / n.hz, u), sum = 0;
            phase += 2 * M_PI * hz / cueRate;
            // Leave out a partial that this sample rate can not hold.
            for (int j = 0; j < 7 && (j + 1) * hz < cueRate / 2; j++)
                if (partials[n.timbre][j])
                    sum += partials[n.timbre][j] * sin((j + 1) * phase);
            // The web's gain: a short rise, then an exponential fall to 1e-5.
            double rise = MIN(.009, n.seconds * .4) * cueRate;
            double gain = k < rise ? n.level * k / rise
                                   : n.level * pow(1e-5 / n.level, (k - rise) / (all - rise));
            mix[first + k] += sum * gain;
        }
    }
    for (int i = 0; i < count; i++)
        pcm[i] = 32767 * .9 * tanh(mix[i] * 2.4);
    NSData *wav = [self wavDataFromSamples:pcm count:count sampleRate:cueRate];
    free(mix);
    free(pcm);
    return wav;
}
// About 700 KB in all, made once and off the main thread.
- (void)makeCues {
    if (_cuesStarted)
        return;
    _cuesStarted = YES;
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_LOW, 0), ^{
        NSMutableDictionary *made = [NSMutableDictionary dictionary];
        for (int i = 0; i < noteCount; i++) {
            NSString *name = @(notes[i].cue);
            if (made[name])
                continue;
            NSData *wav = [self cue:notes[i].cue];
            AVAudioPlayer *player = wav ? [[AVAudioPlayer alloc] initWithData:wav error:nil] : nil;
            if (player)
                made[name] = player;
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            self.cues = made;
        });
    });
}
- (void)setMuted:(BOOL)muted {
    _muted = muted;
    if (muted) {
        [_music pause];
        for (AVAudioPlayer *cue in _cues.allValues)
            [cue stop];
        return;
    }
    [self makeCues];
    if (_music) {
        [_music play];
        return;
    }
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_LOW, 0), ^{
        NSData *data = [self score];
        dispatch_async(dispatch_get_main_queue(), ^{
            if (!data || self.music)
                return;
            self.music = [[AVAudioPlayer alloc] initWithData:data error:nil];
            self.music.numberOfLoops = -1;
            if (!self.muted)
                [self.music play];
        });
    });
}
- (void)effect:(NSString *)name value:(double)value {
    if (self.muted)
        return;
    // Some events share a sound, as they do on the web.
    NSString *cue =
        @{@"block" : @"shield", @"veil" : @"slick", @"icicle" : @"slick"}[name] ?: name;
    if (self.cues[cue]) {
        [self play:self.cues[cue]];
        return;
    }
    if ([name isEqual:@"cheers"] || [name isEqual:@"cocoa"] || [name isEqual:@"bell"])
        [self play:self.clink];
    else if ([@[ @"jump", @"boing", @"whoosh", @"boost", @"turbo", @"chirp", @"towRelease", @"jig" ]
                 containsObject:name])
        [self playJump];
    else if ([@[ @"star", @"chime", @"fish", @"count", @"sip", @"towGrab" ] containsObject:name])
        [self playCollect];
    else if ([@[ @"bank", @"combo", @"finish", @"go", @"caught", @"latch", @"bite" ] containsObject:name])
        [self playTrick];
    // The engine also names moments that have no sound, such as each fork.
    else if ([@[
                 @"land", @"bump", @"tumble", @"wood", @"hare", @"fox", @"penguin", @"shave", @"snowHit",
                 @"slick", @"veil", @"icicle", @"shield", @"block", @"pulse", @"ropeDrop", @"ropeReel",
                 @"dropped", @"nibble", @"snapped"
             ] containsObject:name])
        [self playLand];
}
@end
