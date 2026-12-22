#import <Foundation/Foundation.h>

extern NSString * const TimeLimitDidUpdateNotification;
extern NSString * const TimeLimitDidExpireNotification;

@interface TimeLimitManager : NSObject

@property (nonatomic, assign) NSInteger dailyLimitMinutes; // 0 = unlimited, default 60
@property (nonatomic, readonly) NSInteger usedSecondsToday;
@property (nonatomic, readonly) NSInteger remainingSecondsToday;
@property (nonatomic, readonly) BOOL isTimeExpired;
@property (nonatomic, readonly) BOOL shouldLockAppNow; // YES as soon as the daily limit is used up

+ (instancetype)sharedManager;

- (void)startTicking;
- (void)stopTicking;

- (void)grantBonusMinutes:(NSInteger)minutes;
- (void)resetTodayUsage;
- (NSString *)formattedRemainingTime;

// Parent PIN (default "1234")
- (BOOL)verifyParentPIN:(NSString *)pin;
- (void)setParentPIN:(NSString *)pin;
- (BOOL)hasCustomParentPIN;

@end
