#import "KCSpeechHelper.h"
#import <AVFoundation/AVFoundation.h>

@interface KCSpeechHelper () <AVSpeechSynthesizerDelegate>
@property (nonatomic, strong) AVSpeechSynthesizer *synth;
@property (nonatomic, strong) NSMutableArray *queue; // NSString utterances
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
        self.synth = [[AVSpeechSynthesizer alloc] init];
        self.synth.delegate = self;
        self.queue = [NSMutableArray array];
    }
    return self;
}

- (NSString *)letterSpokenName:(NSString *)letter {
    if (letter.length == 0) return @"";
    // Full letter names for kids
    static NSDictionary *names;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        names = @{
            @"A":@"A", @"B":@"B", @"C":@"C", @"D":@"D", @"E":@"E", @"F":@"F",
            @"G":@"G", @"H":@"H", @"I":@"I", @"J":@"J", @"K":@"K", @"L":@"L",
            @"M":@"M", @"N":@"N", @"O":@"O", @"P":@"P", @"Q":@"Q", @"R":@"R",
            @"S":@"S", @"T":@"T", @"U":@"U", @"V":@"V", @"W":@"W", @"X":@"X",
            @"Y":@"Y", @"Z":@"Z"
        };
    });
    NSString *u = [[letter substringToIndex:1] uppercaseString];
    return names[u] ?: u;
}

- (NSString *)letterPhoneticSound:(NSString *)letter {
    // Kid-friendly phonemes (English)
    static NSDictionary *sounds;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        sounds = @{
            @"A":@"ah", @"B":@"buh", @"C":@"kuh", @"D":@"duh", @"E":@"eh",
            @"F":@"fff", @"G":@"guh", @"H":@"huh", @"I":@"ih", @"J":@"juh",
            @"K":@"kuh", @"L":@"lll", @"M":@"mmm", @"N":@"nnn", @"O":@"oh",
            @"P":@"puh", @"Q":@"kwuh", @"R":@"rrr", @"S":@"sss", @"T":@"tuh",
            @"U":@"uh", @"V":@"vvv", @"W":@"wuh", @"X":@"ks", @"Y":@"yuh", @"Z":@"zzz"
        };
    });
    NSString *u = [[letter substringToIndex:1] uppercaseString];
    return sounds[u] ?: u;
}

- (void)speakLetter:(NSString *)letter creatureName:(NSString *)creatureName {
    [self stop];
    NSString *name = [self letterSpokenName:letter];
    NSString *sound = [self letterPhoneticSound:letter];
    NSString *creature = creatureName.length ? creatureName : @"";
    // Queue: "Letter A" → phonetic → creature
    [self.queue addObject:[NSString stringWithFormat:@"Letter %@", name]];
    [self.queue addObject:sound];
    if (creature.length) [self.queue addObject:creature];
    [self speakNext];
}

- (void)speakNext {
    if (self.queue.count == 0) return;
    if (self.synth.isSpeaking) return;
    NSString *text = self.queue.firstObject;
    [self.queue removeObjectAtIndex:0];
    AVSpeechUtterance *u = [AVSpeechUtterance speechUtteranceWithString:text];
    u.rate = AVSpeechUtteranceDefaultSpeechRate * 0.85f;
    u.pitchMultiplier = 1.15f;
    // Prefer English voice if available on iOS 9
    AVSpeechSynthesisVoice *voice = [AVSpeechSynthesisVoice voiceWithLanguage:@"en-US"];
    if (voice) u.voice = voice;
    [self.synth speakUtterance:u];
}

- (void)stop {
    [self.queue removeAllObjects];
    if (self.synth.isSpeaking) [self.synth stopSpeakingAtBoundary:AVSpeechBoundaryImmediate];
}

- (void)speechSynthesizer:(AVSpeechSynthesizer *)synthesizer didFinishSpeechUtterance:(AVSpeechUtterance *)utterance {
    [self speakNext];
}

@end
