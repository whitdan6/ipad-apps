#import <Foundation/Foundation.h>

extern NSString * const SharedDayStoreDidChangeNotification;

@interface SharedDayStore : NSObject

+ (instancetype)sharedStore;

- (NSString *)todayString;
- (void)reload;

@property (nonatomic, readonly) NSInteger sharedDailyLimitMinutes; // 0 = unlimited
@property (nonatomic, readonly) NSInteger sharedUsedSecondsToday;
@property (nonatomic, readonly) NSInteger appLimitMinutes; // 0 = no extra cap
@property (nonatomic, readonly) NSInteger appUsedSecondsToday;
@property (nonatomic, readonly) BOOL appTimerEnabled; // NO = this app ignores the timer

- (void)setSharedDailyLimitMinutes:(NSInteger)minutes;
- (void)setAppLimitMinutes:(NSInteger)minutes;
- (void)setAppTimerEnabled:(BOOL)enabled;
- (void)addActiveSecond;
- (void)grantBonusMinutes:(NSInteger)minutes;
- (void)resetTodayUsage;
- (void)ensureAppCapSeeded:(NSInteger)minutesIfMissing;
- (NSString *)parentPIN;
- (BOOL)hasSharedParentPIN;
- (void)setParentPIN:(NSString *)pin;
- (void)adoptParentPINIfMissing:(NSString *)pin;

@end
