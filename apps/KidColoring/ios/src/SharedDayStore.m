#import "SharedDayStore.h"
#import <fcntl.h>
#import <unistd.h>
#import <sys/file.h>

NSString * const SharedDayStoreDidChangeNotification = @"SharedDayStoreDidChangeNotification";

static NSString * const kStorePath = @"/var/mobile/Library/Preferences/com.whiting.kidtime.plist";
static NSString * const kLockPath  = @"/var/mobile/Library/Preferences/com.whiting.kidtime.lock";
static NSString * const kDarwinName = @"com.whiting.kidtime.changed";

@interface SharedDayStore () {
    NSInteger _sharedDailyLimitMinutes;
    NSInteger _sharedUsedSecondsToday;
    NSInteger _appLimitMinutes;
    NSInteger _appUsedSecondsToday;
    BOOL _appTimerEnabled;
    int _storeLockFD;
    int _storeLockDepth;
    NSString *_parentPIN;
}
@property (nonatomic, assign) NSInteger sharedDailyLimitMinutes;
@property (nonatomic, assign) NSInteger sharedUsedSecondsToday;
@property (nonatomic, assign) NSInteger appLimitMinutes;
@property (nonatomic, assign) NSInteger appUsedSecondsToday;
@property (nonatomic, assign) BOOL appTimerEnabled;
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
        _sharedDailyLimitMinutes = 60;
        _appTimerEnabled = YES;
        _storeLockFD = -1;
        _storeLockDepth = 0;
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
    // Same process may re-enter while the outer call still holds the file lock.
    // A second flock on a new descriptor waits forever on iOS, which froze launch.
    if (_storeLockDepth > 0) {
        _storeLockDepth++;
        return _storeLockFD;
    }
    [[NSFileManager defaultManager] createDirectoryAtPath:@"/var/mobile/Library/Preferences"
                             withIntermediateDirectories:YES attributes:nil error:nil];
    int fd = open([kLockPath fileSystemRepresentation], O_CREAT | O_RDWR, 0666);
    if (fd >= 0) flock(fd, LOCK_EX);
    _storeLockFD = fd;
    _storeLockDepth = (fd >= 0) ? 1 : 0;
    return fd;
}

- (void)unlockFD:(int)fd {
    if (_storeLockDepth > 1) {
        _storeLockDepth--;
        return;
    }
    if (fd >= 0) {
        flock(fd, LOCK_UN);
        close(fd);
    }
    _storeLockFD = -1;
    _storeLockDepth = 0;
}

- (NSMutableDictionary *)mutableDictionaryFrom:(id)raw {
    NSMutableDictionary *copy = [NSMutableDictionary dictionary];
    if ([raw isKindOfClass:[NSDictionary class]]) {
        [copy addEntriesFromDictionary:raw];
    }
    return copy;
}

- (NSMutableDictionary *)readStateUnlocked {
    // On iOS 9, a plist dictionary can answer YES to NSMutableDictionary and
    // still throw if anything tries to change it. Always rebuild real mutable copies.
    NSDictionary *raw = [NSDictionary dictionaryWithContentsOfFile:kStorePath];
    NSMutableDictionary *state = [self mutableDictionaryFrom:raw];
    if (![state objectForKey:@"schema"]) [state setObject:@1 forKey:@"schema"];
    if (![state objectForKey:@"dailyLimitMinutes"]) [state setObject:@60 forKey:@"dailyLimitMinutes"];
    NSMutableDictionary *apps = [NSMutableDictionary dictionary];
    id rawApps = [state objectForKey:@"apps"];
    if ([rawApps isKindOfClass:[NSDictionary class]]) {
        for (NSString *key in rawApps) {
            [apps setObject:[self mutableDictionaryFrom:[rawApps objectForKey:key]] forKey:key];
        }
    }
    [state setObject:apps forKey:@"apps"];
    NSString *today = [self todayString];
    NSString *stored = [state objectForKey:@"date"];
    if (![stored isEqualToString:today]) {
        [state setObject:today forKey:@"date"];
        [state setObject:@0 forKey:@"usedSeconds"];
        for (NSString *key in [apps allKeys]) {
            NSMutableDictionary *app = [apps objectForKey:key];
            [app setObject:@0 forKey:@"usedSeconds"];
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
    // Assign the ivars. The property setters are the save methods, and calling
    // them from here re-enters the file lock and never returns.
    _sharedDailyLimitMinutes = [[state objectForKey:@"dailyLimitMinutes"] integerValue];
    _sharedUsedSecondsToday = [[state objectForKey:@"usedSeconds"] integerValue];
    NSDictionary *apps = [state objectForKey:@"apps"];
    NSDictionary *mine = [apps objectForKey:self.bundleId];
    _appLimitMinutes = [[mine objectForKey:@"capMinutes"] integerValue];
    _appUsedSecondsToday = [[mine objectForKey:@"usedSeconds"] integerValue];
    id timerOff = [mine objectForKey:@"timerOff"];
    _appTimerEnabled = ![timerOff respondsToSelector:@selector(boolValue)] || ![timerOff boolValue];
    id pin = [state objectForKey:@"parentPIN"];
    _parentPIN = [pin isKindOfClass:[NSString class]] ? [pin copy] : nil;
}

- (NSMutableDictionary *)appDictInState:(NSMutableDictionary *)state {
    NSMutableDictionary *apps = [self mutableDictionaryFrom:[state objectForKey:@"apps"]];
    [state setObject:apps forKey:@"apps"];
    NSString *key = self.bundleId.length ? self.bundleId : @"unknown";
    NSMutableDictionary *mine = [self mutableDictionaryFrom:[apps objectForKey:key]];
    if (![mine objectForKey:@"usedSeconds"]) [mine setObject:@0 forKey:@"usedSeconds"];
    [apps setObject:mine forKey:key];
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


- (NSString *)parentPIN {
    [self reload];
    return _parentPIN.length ? _parentPIN : @"1234";
}

- (BOOL)hasSharedParentPIN {
    [self reload];
    return _parentPIN.length > 0;
}

- (void)setParentPIN:(NSString *)pin {
    if (pin.length < 4) return;
    [self mutate:^(NSMutableDictionary *state) {
        [state setObject:pin forKey:@"parentPIN"];
    } notify:YES];
}

- (void)adoptParentPINIfMissing:(NSString *)pin {
    if (pin.length == 0) return;
    int fd = [self lockFD];
    NSMutableDictionary *state = [self readStateUnlocked];
    NSString *existing = [state objectForKey:@"parentPIN"];
    if (![existing isKindOfClass:[NSString class]] || existing.length == 0) {
        [state setObject:pin forKey:@"parentPIN"];
        [self writeStateUnlocked:state notify:YES];
    }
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

- (void)setAppTimerEnabled:(BOOL)enabled {
    [self mutate:^(NSMutableDictionary *state) {
        NSMutableDictionary *mine = [self appDictInState:state];
        [mine setObject:@(!enabled) forKey:@"timerOff"];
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
        id timerOff = [mine objectForKey:@"timerOff"];
        if ([timerOff respondsToSelector:@selector(boolValue)] && [timerOff boolValue]) return;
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
