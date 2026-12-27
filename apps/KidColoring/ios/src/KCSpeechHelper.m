#import "KCSpeechHelper.h"
#import "KCPageCatalog.h"
#import <AVFoundation/AVFoundation.h>

// Voice clips are installed on the data partition to spare the system partition.
static NSString * const kVoiceDir = @"/var/mobile/Library/KidColoring/voice";
static const NSTimeInterval kClipGap = 0.25;

@interface KCSpeechHelper () <AVAudioPlayerDelegate>
@property (nonatomic, strong) AVAudioPlayer *player;
@property (nonatomic, strong) NSMutableArray *queue; // NSString clip paths
@end

@implementation KCSpeechHelper

+ (instancetype)shared {
    static KCSpeechHelper *s;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ s = [[KCSpeechHelper alloc] init]; });
    return s;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        self.queue = [NSMutableArray array];
    }
    return self;
}

- (void)enqueueClip:(NSString *)name {
    NSString *path = [kVoiceDir stringByAppendingPathComponent:[name stringByAppendingPathExtension:@"caf"]];
    if ([[NSFileManager defaultManager] fileExistsAtPath:path]) {
        [self.queue addObject:path];
    }
}

- (NSString *)assetForCreature:(NSString *)creatureName letterIndex:(NSInteger)idx {
    if (creatureName.length == 0) return nil;
    for (NSString *theme in @[@"dino", @"fairy", @"equip"]) {
        KCPageInfo *page = [KCPageCatalog pageForTheme:theme letterIndex:idx];
        if ([page.creatureName isEqualToString:creatureName]) return page.assetName;
    }
    for (NSString *theme in @[@"dino", @"fairy", @"equip"]) {
        for (KCPageInfo *page in [KCPageCatalog rewardPagesForTheme:theme]) {
            if ([page.creatureName isEqualToString:creatureName]) return page.assetName;
        }
    }
    return nil;
}

- (void)speakLetter:(NSString *)letter creatureName:(NSString *)creatureName {
    [self stop];
    if (letter.length == 0) return;
    unichar c = [[[letter substringToIndex:1] lowercaseString] characterAtIndex:0];
    if (c < 'a' || c > 'z') return;
    NSString *key = [NSString stringWithFormat:@"%C", c];
    // Queue: "Letter A" → phonetic → creature
    [self enqueueClip:[@"letter-" stringByAppendingString:key]];
    [self enqueueClip:[@"sound-" stringByAppendingString:key]];
    NSString *asset = [self assetForCreature:creatureName letterIndex:(NSInteger)(c - 'a')];
    if (asset) [self enqueueClip:asset];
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
    [self clipFinished:player];
}

- (void)audioPlayerDecodeErrorDidOccur:(AVAudioPlayer *)player error:(NSError *)error {
    [self clipFinished:player];
}

@end
