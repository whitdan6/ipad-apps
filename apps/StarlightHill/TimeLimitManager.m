#import "TimeLimitManager.h"

NSString * const TimeLimitDidUpdateNotification = @"SHTimeLimitDidUpdateNotification";
NSString * const TimeLimitDidExpireNotification = @"SHTimeLimitDidExpireNotification";

static NSString * const kLimitMinutesKey = @"sh_tl_daily_limit_minutes";
static NSString * const kUsedSecondsKey  = @"sh_tl_used_seconds_today";
static NSString * const kDateStampKey    = @"sh_tl_date_stamp";
static NSString * const kParentPINKey    = @"sh_tl_parent_pin";

@interface TimeLimitManager ()
@property (nonatomic, strong) NSTimer *timer;
@property (nonatomic, assign) NSInteger usedSecondsToday;
@end

@implementation TimeLimitManager

+ (instancetype)sharedManager {
    static TimeLimitManager *mgr = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        mgr = [[TimeLimitManager alloc] init];
    });
    return mgr;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
        if ([ud objectForKey:kLimitMinutesKey] == nil) {
            [ud setInteger:60 forKey:kLimitMinutesKey];
        }
        _dailyLimitMinutes = [ud integerForKey:kLimitMinutesKey];
        [self ensureTodayStamp];
    }
    return self;
}

- (NSString *)todayString {
    NSDateFormatter *df = [[NSDateFormatter alloc] init];
    df.dateFormat = @"yyyy-MM-dd";
    return [df stringFromDate:[NSDate date]];
}

- (void)ensureTodayStamp {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    NSString *today = [self todayString];
    NSString *saved = [ud stringForKey:kDateStampKey];
    if (![today isEqualToString:saved]) {
        [ud setObject:today forKey:kDateStampKey];
        [ud setInteger:0 forKey:kUsedSecondsKey];
        [ud synchronize];
        self.usedSecondsToday = 0;
    } else {
        self.usedSecondsToday = [ud integerForKey:kUsedSecondsKey];
    }
}

- (void)setDailyLimitMinutes:(NSInteger)dailyLimitMinutes {
    _dailyLimitMinutes = MAX(0, dailyLimitMinutes);
    [[NSUserDefaults standardUserDefaults] setInteger:_dailyLimitMinutes forKey:kLimitMinutesKey];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [[NSNotificationCenter defaultCenter] postNotificationName:TimeLimitDidUpdateNotification object:self];
}

- (NSInteger)remainingSecondsToday {
    if (self.dailyLimitMinutes <= 0) return NSIntegerMax;
    NSInteger limitSec = self.dailyLimitMinutes * 60;
    return MAX(0, limitSec - self.usedSecondsToday);
}

- (BOOL)isTimeExpired {
    if (self.dailyLimitMinutes <= 0) return NO;
    return self.usedSecondsToday >= (self.dailyLimitMinutes * 60);
}

- (BOOL)shouldLockAppNow {
    return self.isTimeExpired && !self.isGameInProgress;
}

- (void)startTicking {
    if (self.timer) return;
    [self ensureTodayStamp];
    self.timer = [NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(tick) userInfo:nil repeats:YES];
}

- (void)stopTicking {
    [self.timer invalidate];
    self.timer = nil;
}

- (void)tick {
    [self ensureTodayStamp];
    BOOL wasExpired = self.isTimeExpired;
    self.usedSecondsToday += 1;
    [[NSUserDefaults standardUserDefaults] setInteger:self.usedSecondsToday forKey:kUsedSecondsKey];
    [[NSNotificationCenter defaultCenter] postNotificationName:TimeLimitDidUpdateNotification object:self];
    if (!wasExpired && self.isTimeExpired) {
        [[NSNotificationCenter defaultCenter] postNotificationName:TimeLimitDidExpireNotification object:self];
    }
}

- (void)grantBonusMinutes:(NSInteger)minutes {
    self.usedSecondsToday = MAX(0, self.usedSecondsToday - minutes * 60);
    [[NSUserDefaults standardUserDefaults] setInteger:self.usedSecondsToday forKey:kUsedSecondsKey];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [[NSNotificationCenter defaultCenter] postNotificationName:TimeLimitDidUpdateNotification object:self];
}

- (void)resetTodayUsage {
    self.usedSecondsToday = 0;
    [[NSUserDefaults standardUserDefaults] setInteger:0 forKey:kUsedSecondsKey];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [[NSNotificationCenter defaultCenter] postNotificationName:TimeLimitDidUpdateNotification object:self];
}

- (NSString *)formattedRemainingTime {
    if (self.dailyLimitMinutes <= 0) return @"Unlimited";
    NSInteger rem = self.remainingSecondsToday;
    return [NSString stringWithFormat:@"%ld:%02ld", (long)(rem / 60), (long)(rem % 60)];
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
