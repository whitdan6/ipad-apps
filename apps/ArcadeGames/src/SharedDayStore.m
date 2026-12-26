#import "SharedDayStore.h"
#import <fcntl.h>
#import <unistd.h>
#import <sys/file.h>

NSString * const SharedDayStoreDidChangeNotification = @"SharedDayStoreDidChangeNotification";

static NSString * const kStorePath = @"/var/mobile/Library/Preferences/com.whiting.kidtime.plist";
static NSString * const kLockPath  = @"/var/mobile/Library/Preferences/com.whiting.kidtime.lock";
static NSString * const kDarwinName = @"com.whiting.kidtime.changed";

@interface SharedDayStore ()
@property (nonatomic, assign) NSInteger sharedDailyLimitMinutes;
@property (nonatomic, assign) NSInteger sharedUsedSecondsToday;
@property (nonatomic, assign) NSInteger appLimitMinutes;
@property (nonatomic, assign) NSInteger appUsedSecondsToday;
@property (nonatomic, copy) NSString *bundleId;
@property (nonatomic, assign) BOOL observing;
@end

static void SharedDayDarwinCallback(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef userInfo);

@implementation SharedDayStore

+ (instancetype)sharedStore {
    static SharedDayStore *inst = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        inst = [[SharedDayStore alloc] init];
    });
    return inst;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        self.bundleId = [[NSBundle mainBundle] bundleIdentifier] ?: @"unknown";
        self.sharedDailyLimitMinutes = 60;
        [self startObserving];
        [self reload];
    }
    return self;
}

- (NSString *)todayString {
    NSDateFormatter *df = [[NSDateFormatter alloc] init];
    df.dateFormat = @"yyyy-MM-dd";
    return [df stringFromDate:[NSDate date]];
}

- (void)startObserving {
    if (self.observing) return;
    self.observing = YES;
    CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(),
                                    (__bridge const void *)(self),
                                    SharedDayDarwinCallback,
                                    (__bridge CFStringRef)kDarwinName,
                                    NULL,
                                    CFNotificationSuspensionBehaviorDeliverImmediately);
}

static void SharedDayDarwinCallback(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    (void)center; (void)name; (void)object; (void)userInfo;
    SharedDayStore *store = (__bridge SharedDayStore *)observer;
    dispatch_async(dispatch_get_main_queue(), ^{
        [store reload];
        [[NSNotificationCenter defaultCenter] postNotificationName:SharedDayStoreDidChangeNotification object:store];
    });
}

- (int)lockFD {
    [[NSFileManager defaultManager] createDirectoryAtPath:@"/var/mobile/Library/Preferences"
                             withIntermediateDirectories:YES attributes:nil error:nil];
    int fd = open([kLockPath fileSystemRepresentation], O_CREAT | O_RDWR, 0666);
    if (fd >= 0) flock(fd, LOCK_EX);
    return fd;
}

- (void)unlockFD:(int)fd {
    if (fd >= 0) {
        flock(fd, LOCK_UN);
        close(fd);
    }
}

- (NSMutableDictionary *)readStateUnlocked {
    NSDictionary *raw = [NSDictionary dictionaryWithContentsOfFile:kStorePath];
    NSMutableDictionary *state = raw ? [raw mutableCopy] : [NSMutableDictionary dictionary];
    if (![state objectForKey:@"schema"]) [state setObject:@1 forKey:@"schema"];
    if (![state objectForKey:@"dailyLimitMinutes"]) [state setObject:@60 forKey:@"dailyLimitMinutes"];
    if (![state objectForKey:@"apps"]) [state setObject:[NSMutableDictionary dictionary] forKey:@"apps"];
    else if (![[state objectForKey:@"apps"] isKindOfClass:[NSMutableDictionary class]]) {
        [state setObject:[[state objectForKey:@"apps"] mutableCopy] forKey:@"apps"];
    }
    NSString *today = [self todayString];
    NSString *stored = [state objectForKey:@"date"];
    if (![stored isEqualToString:today]) {
        [state setObject:today forKey:@"date"];
        [state setObject:@0 forKey:@"usedSeconds"];
        NSMutableDictionary *apps = [state objectForKey:@"apps"];
        for (NSString *key in [apps allKeys]) {
            NSMutableDictionary *app = [[apps objectForKey:key] mutableCopy] ?: [NSMutableDictionary dictionary];
            [app setObject:@0 forKey:@"usedSeconds"];
            [apps setObject:app forKey:key];
        }
    }
    return state;
}

- (void)writeStateUnlocked:(NSDictionary *)state notify:(BOOL)notify {
    [state writeToFile:kStorePath atomically:YES];
    if (notify) {
        CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(),
                                             (__bridge CFStringRef)kDarwinName,
                                             NULL, NULL, YES);
    }
}

- (void)applyState:(NSDictionary *)state {
    self.sharedDailyLimitMinutes = [[state objectForKey:@"dailyLimitMinutes"] integerValue];
    self.sharedUsedSecondsToday = [[state objectForKey:@"usedSeconds"] integerValue];
    NSDictionary *apps = [state objectForKey:@"apps"];
    NSDictionary *mine = [apps objectForKey:self.bundleId];
    self.appLimitMinutes = [[mine objectForKey:@"capMinutes"] integerValue];
    self.appUsedSecondsToday = [[mine objectForKey:@"usedSeconds"] integerValue];
}

- (NSMutableDictionary *)appDictInState:(NSMutableDictionary *)state {
    NSMutableDictionary *apps = [state objectForKey:@"apps"];
    NSMutableDictionary *mine = [[apps objectForKey:self.bundleId] mutableCopy];
    if (!mine) mine = [NSMutableDictionary dictionary];
    if (![mine objectForKey:@"usedSeconds"]) [mine setObject:@0 forKey:@"usedSeconds"];
    [apps setObject:mine forKey:self.bundleId];
    return mine;
}

- (void)reload {
    int fd = [self lockFD];
    NSMutableDictionary *state = [self readStateUnlocked];
    BOOL created = ![[NSFileManager defaultManager] fileExistsAtPath:kStorePath];
    if (created) [self writeStateUnlocked:state notify:YES];
    [self applyState:state];
    [self unlockFD:fd];
}

- (void)mutate:(void (^)(NSMutableDictionary *state))block notify:(BOOL)notify {
    int fd = [self lockFD];
    NSMutableDictionary *state = [self readStateUnlocked];
    block(state);
    [self writeStateUnlocked:state notify:notify];
    [self applyState:state];
    [self unlockFD:fd];
}

- (void)setSharedDailyLimitMinutes:(NSInteger)minutes {
    if (minutes < 0) minutes = 0;
    if (minutes > 1440) minutes = 1440;
    [self mutate:^(NSMutableDictionary *state) {
        [state setObject:@(minutes) forKey:@"dailyLimitMinutes"];
    } notify:YES];
}

- (void)setAppLimitMinutes:(NSInteger)minutes {
    if (minutes < 0) minutes = 0;
    if (minutes > 1440) minutes = 1440;
    [self mutate:^(NSMutableDictionary *state) {
        NSMutableDictionary *mine = [self appDictInState:state];
        [mine setObject:@(minutes) forKey:@"capMinutes"];
    } notify:YES];
}

- (void)ensureAppCapSeeded:(NSInteger)minutesIfMissing {
    int fd = [self lockFD];
    NSMutableDictionary *state = [self readStateUnlocked];
    NSMutableDictionary *mine = [self appDictInState:state];
    if (![mine objectForKey:@"capMinutes"]) {
        NSInteger seed = minutesIfMissing;
        if (seed < 0) seed = 0;
        [mine setObject:@(seed) forKey:@"capMinutes"];
        [self writeStateUnlocked:state notify:YES];
    }
    [self applyState:state];
    [self unlockFD:fd];
}

- (void)addActiveSecond {
    [self mutate:^(NSMutableDictionary *state) {
        NSInteger sharedLimit = [[state objectForKey:@"dailyLimitMinutes"] integerValue];
        NSInteger sharedUsed = [[state objectForKey:@"usedSeconds"] integerValue];
        NSMutableDictionary *mine = [self appDictInState:state];
        NSInteger appCap = [[mine objectForKey:@"capMinutes"] integerValue];
        NSInteger appUsed = [[mine objectForKey:@"usedSeconds"] integerValue];
        BOOL sharedOpen = (sharedLimit <= 0) || (sharedUsed < sharedLimit * 60);
        BOOL appOpen = (appCap <= 0) || (appUsed < appCap * 60);
        if (!sharedOpen || !appOpen) return;
        if (sharedLimit > 0 || appCap > 0) {
            [state setObject:@(sharedUsed + 1) forKey:@"usedSeconds"];
            [mine setObject:@(appUsed + 1) forKey:@"usedSeconds"];
        }
    } notify:NO];
}

- (void)grantBonusMinutes:(NSInteger)minutes {
    if (minutes < 0) minutes = 0;
    NSInteger delta = minutes * 60;
    [self mutate:^(NSMutableDictionary *state) {
        NSInteger sharedUsed = [[state objectForKey:@"usedSeconds"] integerValue];
        [state setObject:@(MAX(0, sharedUsed - delta)) forKey:@"usedSeconds"];
        NSMutableDictionary *mine = [self appDictInState:state];
        NSInteger appUsed = [[mine objectForKey:@"usedSeconds"] integerValue];
        [mine setObject:@(MAX(0, appUsed - delta)) forKey:@"usedSeconds"];
    } notify:YES];
}

- (void)resetTodayUsage {
    [self mutate:^(NSMutableDictionary *state) {
        [state setObject:[self todayString] forKey:@"date"];
        [state setObject:@0 forKey:@"usedSeconds"];
        NSMutableDictionary *apps = [state objectForKey:@"apps"];
        for (NSString *key in [apps allKeys]) {
            NSMutableDictionary *app = [[apps objectForKey:key] mutableCopy] ?: [NSMutableDictionary dictionary];
            [app setObject:@0 forKey:@"usedSeconds"];
            [apps setObject:app forKey:key];
        }
    } notify:YES];
}

@end
