#import "KCProgress.h"

static NSString * const kKey = @"kidstudio_native_v2";

@interface KCProgress ()
@property (nonatomic, strong) NSMutableDictionary *letterUnlockAt; // @"0".."25" -> NSNumber (timeIntervalSince1970)
@end

@implementation KCProgress

+ (instancetype)shared {
    static KCProgress *s;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ s = [[KCProgress alloc] init]; [s load]; });
    return s;
}

- (void)load {
    NSDictionary *o = [[NSUserDefaults standardUserDefaults] dictionaryForKey:kKey];
    self.stars = o[@"stars"] ? [o[@"stars"] integerValue] : 0;
    self.unlockedLetter = o[@"unlockedLetter"] ? [o[@"unlockedLetter"] integerValue] : 0;
    self.unlockedMaze = o[@"unlockedMaze"] ? [o[@"unlockedMaze"] integerValue] : 0;
    self.theme = o[@"theme"] ?: @"dino";
    self.letterUnlockAt = [NSMutableDictionary dictionary];
    NSDictionary *times = o[@"letterUnlockAt"];
    if ([times isKindOfClass:[NSDictionary class]]) {
        [self.letterUnlockAt addEntriesFromDictionary:times];
    }
}

- (void)save {
    NSDictionary *o = @{
        @"stars": @(self.stars),
        @"unlockedLetter": @(self.unlockedLetter),
        @"unlockedMaze": @(self.unlockedMaze),
        @"theme": self.theme ?: @"dino",
        @"letterUnlockAt": [self.letterUnlockAt copy] ?: @{}
    };
    [[NSUserDefaults standardUserDefaults] setObject:o forKey:kKey];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)addStar {
    self.stars += 1;
    [self save];
}

- (NSString *)keyForLetter:(NSInteger)letterIndex {
    return [NSString stringWithFormat:@"%ld", (long)letterIndex];
}

- (void)markLetterTraced:(NSInteger)letterIndex {
    if (letterIndex < 0 || letterIndex > 25) return;
    NSTimeInterval now = [[NSDate date] timeIntervalSince1970];
    self.letterUnlockAt[[self keyForLetter:letterIndex]] = @(now);
    if (letterIndex >= self.unlockedLetter) {
        self.unlockedLetter = MIN(25, letterIndex + 1);
    }
    [self save];
}

- (NSTimeInterval)unlockTimestampForLetter:(NSInteger)letterIndex {
    NSNumber *n = self.letterUnlockAt[[self keyForLetter:letterIndex]];
    return n ? [n doubleValue] : 0;
}

- (NSTimeInterval)secondsRemainingForLetter:(NSInteger)letterIndex {
    NSTimeInterval at = [self unlockTimestampForLetter:letterIndex];
    if (at <= 0) return 0;
    NSTimeInterval elapsed = [[NSDate date] timeIntervalSince1970] - at;
    NSTimeInterval left = kKCUnlockWindowSeconds - elapsed;
    return left > 0 ? left : 0;
}

- (BOOL)isLetterSheetUnlocked:(NSInteger)letterIndex {
    return [self secondsRemainingForLetter:letterIndex] > 0;
}

@end
