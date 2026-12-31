#import "WPSpeech.h"
#import "WPStore.h"
#import <AVFoundation/AVFoundation.h>

static const NSTimeInterval kClipGap = 0.22;

@interface WPSpeech () <AVAudioPlayerDelegate>
@property (nonatomic, strong) AVAudioPlayer *player;
@property (nonatomic, strong) NSMutableArray *queue;
@end

@implementation WPSpeech

+ (instancetype)shared {
    static WPSpeech *s;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ s = [[WPSpeech alloc] init]; });
    return s;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        self.queue = [NSMutableArray array];
        [[AVAudioSession sharedInstance] setCategory:AVAudioSessionCategoryPlayback error:NULL];
        [[AVAudioSession sharedInstance] setActive:YES error:NULL];
    }
    return self;
}

- (NSString *)pathForClip:(NSString *)name {
    NSString *file = [name stringByAppendingPathExtension:@"caf"];
    return [[kWPContentRoot stringByAppendingPathComponent:@"voice"] stringByAppendingPathComponent:file];
}

- (void)enqueueClip:(NSString *)name {
    if (name.length == 0) return;
    NSString *path = [self pathForClip:name];
    if ([[NSFileManager defaultManager] fileExistsAtPath:path]) {
        [self.queue addObject:path];
    }
}

- (void)playClip:(NSString *)name {
    [self playClips:name.length ? @[name] : @[]];
}

- (void)playClips:(NSArray *)names {
    [self stop];
    for (NSString *name in names) {
        [self enqueueClip:name];
    }
    [self playNext];
}

- (void)playNext {
    while (self.queue.count > 0) {
        NSString *path = self.queue.firstObject;
        [self.queue removeObjectAtIndex:0];
        AVAudioPlayer *player = [[AVAudioPlayer alloc] initWithContentsOfURL:[NSURL fileURLWithPath:path] error:NULL];
        if (!player) continue;
        player.delegate = self;
        self.player = player;
        [player prepareToPlay];
        if ([player play]) return;
        player.delegate = nil;
        self.player = nil;
    }
}

- (void)stop {
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(playNext) object:nil];
    [self.queue removeAllObjects];
    self.player.delegate = nil;
    [self.player stop];
    self.player = nil;
}

- (void)clipFinished:(AVAudioPlayer *)player {
    if (player != self.player) return;
    self.player.delegate = nil;
    self.player = nil;
    if (self.queue.count > 0) {
        [self performSelector:@selector(playNext) withObject:nil afterDelay:kClipGap];
    }
}

- (void)audioPlayerDidFinishPlaying:(AVAudioPlayer *)player successfully:(BOOL)flag {
    (void)flag;
    [self clipFinished:player];
}

- (void)audioPlayerDecodeErrorDidOccur:(AVAudioPlayer *)player error:(NSError *)error {
    (void)error;
    [self clipFinished:player];
}

@end
