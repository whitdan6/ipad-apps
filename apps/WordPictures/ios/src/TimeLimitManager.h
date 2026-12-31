#import <Foundation/Foundation.h>

extern NSString * const TimeLimitDidUpdateNotification;
extern NSString * const TimeLimitDidExpireNotification;

@interface TimeLimitManager : NSObject

@property (nonatomic, assign) BOOL isGameInProgress;
@property (nonatomic, assign) NSInteger dailyLimitMinutes; // app cap, 0 = no extra cap
@property (nonatomic, assign) NSInteger sharedDailyLimitMinutes; // 0 = unlimited, default 60
@property (nonatomic, readonly) NSInteger usedSecondsToday;
@property (nonatomic, readonly) NSInteger remainingSecondsToday;
@property (nonatomic, readonly) BOOL isTimeExpired;
@property (nonatomic, readonly) BOOL shouldLockAppNow;
@property (nonatomic, assign) BOOL appTimerEnabled;

+ (instancetype)sharedManager;

- (void)startTicking;
- (void)stopTicking;

- (void)grantBonusMinutes:(NSInteger)minutes;
- (void)resetTodayUsage;
- (NSString *)formattedRemainingTime;

- (BOOL)verifyParentPIN:(NSString *)pin;
- (void)setParentPIN:(NSString *)pin;
- (BOOL)hasCustomParentPIN;

@end
