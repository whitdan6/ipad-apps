#import "TimeLimitManager.h"
#import <UIKit/UIKit.h>

NSString * const TimeLimitDidUpdateNotification = @"TimeLimitDidUpdateNotification";
NSString * const TimeLimitDidExpireNotification = @"TimeLimitDidExpireNotification";

static NSString * const kLimitMinutesKey = @"kc_studio_daily_limit_minutes";
static NSString * const kUsedDateKey     = @"kc_studio_used_date";
static NSString * const kUsedSecondsKey  = @"kc_studio_used_seconds";
static NSString * const kParentPINKey    = @"kc_studio_parent_pin";

@interface TimeLimitManager ()
@property (nonatomic, strong) NSTimer *timer;
@property (nonatomic, assign) NSInteger usedSecondsToday;
@end

@implementation TimeLimitManager

+ (instancetype)sharedManager {
    static TimeLimitManager *inst = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        inst = [[TimeLimitManager alloc] init];
    });
    return inst;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
        if ([ud objectForKey:kLimitMinutesKey] == nil) {
            [ud setInteger:60 forKey:kLimitMinutesKey];
        }
        [self syncDateAndLoadUsage];
    }
    return self;
}

- (NSString *)todayString {
    NSDateFormatter *df = [[NSDateFormatter alloc] init];
    df.dateFormat = @"yyyy-MM-dd";
    return [df stringFromDate:[NSDate date]];
}

- (void)syncDateAndLoadUsage {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    NSString *today = [self todayString];
    NSString *storedDate = [ud stringForKey:kUsedDateKey];
    if (![storedDate isEqualToString:today]) {
        [ud setObject:today forKey:kUsedDateKey];
        [ud setInteger:0 forKey:kUsedSecondsKey];
        [ud synchronize];
        self.usedSecondsToday = 0;
    } else {
        self.usedSecondsToday = [ud integerForKey:kUsedSecondsKey];
    }
}

- (NSInteger)dailyLimitMinutes {
    return [[NSUserDefaults standardUserDefaults] integerForKey:kLimitMinutesKey];
}

- (void)setDailyLimitMinutes:(NSInteger)dailyLimitMinutes {
    [[NSUserDefaults standardUserDefaults] setInteger:dailyLimitMinutes forKey:kLimitMinutesKey];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [[NSNotificationCenter defaultCenter] postNotificationName:TimeLimitDidUpdateNotification object:self];
}

- (NSInteger)remainingSecondsToday {
    NSInteger limitMin = self.dailyLimitMinutes;
    if (limitMin <= 0) return 999999; // Unlimited
    NSInteger rem = (limitMin * 60) - self.usedSecondsToday;
    return MAX(0, rem);
}

- (BOOL)isTimeExpired {
    if (self.dailyLimitMinutes <= 0) return NO;
    return (self.remainingSecondsToday <= 0);
}

- (BOOL)shouldLockAppNow {
    return self.isTimeExpired && !self.isGameInProgress;
}

- (void)startTicking {
    if (self.timer) return;
    self.timer = [NSTimer scheduledTimerWithTimeInterval:1.0
                                                  target:self
                                                selector:@selector(tick:)
                                                userInfo:nil
                                                 repeats:YES];
}

- (void)stopTicking {
    [self.timer invalidate];
    self.timer = nil;
    [self persistUsage];
}

- (void)persistUsage {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [ud setObject:[self todayString] forKey:kUsedDateKey];
    [ud setInteger:self.usedSecondsToday forKey:kUsedSecondsKey];
    [ud synchronize];
}

- (void)tick:(NSTimer *)t {
    if ([UIApplication sharedApplication].applicationState != UIApplicationStateActive) return;

    NSString *today = [self todayString];
    NSString *storedDate = [[NSUserDefaults standardUserDefaults] stringForKey:kUsedDateKey];
    if (![storedDate isEqualToString:today]) {
        [self syncDateAndLoadUsage];
        [[NSNotificationCenter defaultCenter] postNotificationName:TimeLimitDidUpdateNotification object:self];
        return;
    }

    if (self.dailyLimitMinutes <= 0) return;

    BOOL wasExpired = self.isTimeExpired;
    if (!wasExpired) {
        self.usedSecondsToday += 1;
        if (self.usedSecondsToday % 5 == 0 || self.isTimeExpired) {
            [self persistUsage];
        }
    }

    [[NSNotificationCenter defaultCenter] postNotificationName:TimeLimitDidUpdateNotification object:self];
    if (!wasExpired && self.isTimeExpired) {
        [[NSNotificationCenter defaultCenter] postNotificationName:TimeLimitDidExpireNotification object:self];
    }
}

- (void)setIsGameInProgress:(BOOL)isGameInProgress {
    BOOL ended = (_isGameInProgress && !isGameInProgress);
    _isGameInProgress = isGameInProgress;
    if (ended && self.isTimeExpired) {
        [[NSNotificationCenter defaultCenter] postNotificationName:TimeLimitDidExpireNotification object:self];
    }
}

- (void)grantBonusMinutes:(NSInteger)minutes {
    self.usedSecondsToday = MAX(0, self.usedSecondsToday - (minutes * 60));
    [self persistUsage];
    [[NSNotificationCenter defaultCenter] postNotificationName:TimeLimitDidUpdateNotification object:self];
}

- (void)resetTodayUsage {
    self.usedSecondsToday = 0;
    [self persistUsage];
    [[NSNotificationCenter defaultCenter] postNotificationName:TimeLimitDidUpdateNotification object:self];
}

- (NSString *)formattedRemainingTime {
    if (self.dailyLimitMinutes <= 0) return @"Unlimited";
    NSInteger rem = self.remainingSecondsToday;
    if (rem <= 0) return @"0m left";
    NSInteger mins = rem / 60;
    NSInteger secs = rem % 60;
    if (mins >= 1) {
        return [NSString stringWithFormat:@"%ldm left", (long)(mins + (secs > 0 ? 1 : 0))];
    }
    return [NSString stringWithFormat:@"%lds left", (long)secs];
}

- (BOOL)verifyParentPIN:(NSString *)pin {
    NSString *saved = [[NSUserDefaults standardUserDefaults] stringForKey:kParentPINKey];
    if (!saved || saved.length == 0) saved = @"1234";
    return [pin isEqualToString:saved];
}

- (void)setParentPIN:(NSString *)pin {
    [[NSUserDefaults standardUserDefaults] setObject:pin forKey:kParentPINKey];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (BOOL)hasCustomParentPIN {
    NSString *saved = [[NSUserDefaults standardUserDefaults] stringForKey:kParentPINKey];
    return (saved.length > 0);
}

@end
