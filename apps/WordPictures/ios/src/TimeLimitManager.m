#import "TimeLimitManager.h"
#import "SharedDayStore.h"
#import <UIKit/UIKit.h>

#ifndef TL_UPDATE_NOTE
#define TL_UPDATE_NOTE @"TimeLimitDidUpdateNotification"
#endif
#ifndef TL_EXPIRE_NOTE
#define TL_EXPIRE_NOTE @"TimeLimitDidExpireNotification"
#endif

NSString * const TimeLimitDidUpdateNotification = TL_UPDATE_NOTE;
NSString * const TimeLimitDidExpireNotification = TL_EXPIRE_NOTE;

@interface TimeLimitManager ()
@property (nonatomic, strong) NSTimer *timer;
@property (nonatomic, copy) NSString *pinKey;
@property (nonatomic, assign) NSInteger persistCounter;
@property (nonatomic, assign) BOOL timeUpAlertShown;
@property (nonatomic, assign) BOOL parentSettingsOpen;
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

- (NSDictionary *)legacyKeys {
    NSString *bid = [[NSBundle mainBundle] bundleIdentifier] ?: @"";
    if ([bid isEqualToString:@"com.browens.games"]) return @{@"limit": @"games_daily_limit_minutes", @"pin": @"games_parent_pin"};
    if ([bid isEqualToString:@"com.dwhiting.whitinggames"]) return @{@"limit": @"wg_daily_limit_minutes", @"pin": @"wg_parent_pin"};
    if ([bid isEqualToString:@"com.whiting.kidchess"]) return @{@"limit": @"kc_daily_limit_minutes", @"pin": @"kc_parent_pin"};
    if ([bid isEqualToString:@"com.whiting.jumpnbump"]) return @{@"limit": @"jnb_daily_limit_minutes", @"pin": @"jnb_parent_pin"};
    if ([bid isEqualToString:@"com.whiting.liquidwars"]) return @{@"limit": @"lw_daily_limit_minutes", @"pin": @"lw_parent_pin"};
    if ([bid isEqualToString:@"com.whiting.yotoplayer"]) return @{@"limit": @"yoto_daily_limit_minutes", @"pin": @"yoto_parent_pin"};
    if ([bid isEqualToString:@"com.whiting.supertux"]) return @{@"limit": @"supertux_daily_limit_minutes", @"pin": @"supertux_parent_pin"};
    if ([bid isEqualToString:@"com.whiting.arcadegames"]) return @{@"limit": @"arcade_daily_limit_minutes", @"pin": @"arcade_parent_pin"};
    if ([bid isEqualToString:@"com.whiting.tuxracer"]) return @{@"limit": @"tuxracer_daily_limit_minutes", @"pin": @"tuxracer_parent_pin"};
    if ([bid isEqualToString:@"com.whiting.kidcoloring"]) return @{@"limit": @"kc_studio_daily_limit_minutes", @"pin": @"kc_studio_parent_pin"};
    if ([bid isEqualToString:@"com.whiting.christmasbingo"]) return @{@"limit": @"bingo_daily_limit_minutes", @"pin": @"bingo_parent_pin"};
    return @{@"limit": @"daily_limit_minutes", @"pin": @"parent_pin"};
}

- (instancetype)init {
    self = [super init];
    if (self) {
        NSDictionary *keys = [self legacyKeys];
        self.pinKey = keys[@"pin"];
        NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
        NSInteger seed = 0;
        if ([ud objectForKey:keys[@"limit"]] != nil) {
            seed = [ud integerForKey:keys[@"limit"]];
        }
        [[SharedDayStore sharedStore] ensureAppCapSeeded:seed];
        NSString *legacyPIN = [ud stringForKey:self.pinKey];
        if (legacyPIN.length > 0) {
            [[SharedDayStore sharedStore] adoptParentPINIfMissing:legacyPIN];
        }
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(sharedStoreChanged) name:SharedDayStoreDidChangeNotification object:nil];
    }
    return self;
}

- (void)sharedStoreChanged {
    [[NSNotificationCenter defaultCenter] postNotificationName:TimeLimitDidUpdateNotification object:self];
    if (self.isTimeExpired) {
        [[NSNotificationCenter defaultCenter] postNotificationName:TimeLimitDidExpireNotification object:self];
    }
    [self showTimeUpAlertIfNeeded];
}

- (NSInteger)dailyLimitMinutes {
    return [SharedDayStore sharedStore].appLimitMinutes;
}

- (void)setDailyLimitMinutes:(NSInteger)dailyLimitMinutes {
    [[SharedDayStore sharedStore] setAppLimitMinutes:dailyLimitMinutes];
    [[NSUserDefaults standardUserDefaults] setInteger:dailyLimitMinutes forKey:[self legacyKeys][@"limit"]];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [[NSNotificationCenter defaultCenter] postNotificationName:TimeLimitDidUpdateNotification object:self];
}

- (NSInteger)sharedDailyLimitMinutes {
    return [SharedDayStore sharedStore].sharedDailyLimitMinutes;
}

- (void)setSharedDailyLimitMinutes:(NSInteger)sharedDailyLimitMinutes {
    [[SharedDayStore sharedStore] setSharedDailyLimitMinutes:sharedDailyLimitMinutes];
    [[NSNotificationCenter defaultCenter] postNotificationName:TimeLimitDidUpdateNotification object:self];
}

- (NSInteger)usedSecondsToday {
    [[SharedDayStore sharedStore] reload];
    return [SharedDayStore sharedStore].appUsedSecondsToday;
}

- (NSInteger)remainingSecondsToday {
    SharedDayStore *st = [SharedDayStore sharedStore];
    [st reload];
    if (!st.appTimerEnabled) return 999999;
    NSInteger sharedRem = 999999;
    NSInteger appRem = 999999;
    if (st.sharedDailyLimitMinutes > 0) {
        sharedRem = MAX(0, st.sharedDailyLimitMinutes * 60 - st.sharedUsedSecondsToday);
    }
    if (st.appLimitMinutes > 0) {
        appRem = MAX(0, st.appLimitMinutes * 60 - st.appUsedSecondsToday);
    }
    return MIN(sharedRem, appRem);
}

- (BOOL)isTimeExpired {
    SharedDayStore *st = [SharedDayStore sharedStore];
    [st reload];
    if (!st.appTimerEnabled) return NO;
    BOOL sharedOut = (st.sharedDailyLimitMinutes > 0) && (st.sharedUsedSecondsToday >= st.sharedDailyLimitMinutes * 60);
    BOOL appOut = (st.appLimitMinutes > 0) && (st.appUsedSecondsToday >= st.appLimitMinutes * 60);
    return sharedOut || appOut;
}


- (BOOL)appTimerEnabled {
    [[SharedDayStore sharedStore] reload];
    return [SharedDayStore sharedStore].appTimerEnabled;
}

- (void)setAppTimerEnabled:(BOOL)appTimerEnabled {
    [[SharedDayStore sharedStore] setAppTimerEnabled:appTimerEnabled];
    [[NSNotificationCenter defaultCenter] postNotificationName:TimeLimitDidUpdateNotification object:self];
}

- (BOOL)shouldLockAppNow {
    return self.isTimeExpired;
}

- (Class)parentSettingsClass {
    NSString *bid = [[NSBundle mainBundle] bundleIdentifier] ?: @"";
    if ([bid isEqualToString:@"com.browens.games"]) return NSClassFromString(@"GamesParentTimeSettingsViewController");
    if ([bid isEqualToString:@"com.dwhiting.whitinggames"]) return NSClassFromString(@"WGParentTimeSettingsViewController");
    if ([bid isEqualToString:@"com.whiting.kidchess"]) return NSClassFromString(@"ParentSettingsViewController");
    if ([bid isEqualToString:@"com.whiting.jumpnbump"]) return NSClassFromString(@"JNBParentTimeSettingsViewController");
    if ([bid isEqualToString:@"com.whiting.liquidwars"]) return NSClassFromString(@"LWParentTimeSettingsViewController");
    if ([bid isEqualToString:@"com.whiting.yotoplayer"]) return NSClassFromString(@"YPParentSettingsViewController");
    if ([bid isEqualToString:@"com.whiting.supertux"]) return NSClassFromString(@"STParentTimeSettingsViewController");
    if ([bid isEqualToString:@"com.whiting.arcadegames"]) return NSClassFromString(@"ArcadeParentTimeSettingsViewController");
    if ([bid isEqualToString:@"com.whiting.tuxracer"]) return NSClassFromString(@"TuxParentTimeSettingsViewController");
    if ([bid isEqualToString:@"com.whiting.kidcoloring"]) return NSClassFromString(@"KCParentTimeSettingsViewController");
    if ([bid isEqualToString:@"com.whiting.christmasbingo"]) return NSClassFromString(@"CBParentTimeSettingsViewController");
    if ([bid isEqualToString:@"com.whiting.scriptures"]) return NSClassFromString(@"SCParentTimeSettingsViewController");
    if ([bid isEqualToString:@"com.whiting.mathmatrix"]) return NSClassFromString(@"MMParentTimeSettingsViewController");
    if ([bid isEqualToString:@"com.whiting.wordpictures"]) return NSClassFromString(@"WPParentTimeSettingsViewController");
    return Nil;
}

- (UIViewController *)topViewController {
    UIWindow *window = [UIApplication sharedApplication].keyWindow;
    UIViewController *vc = window.rootViewController;
    while (vc.presentedViewController) {
        vc = vc.presentedViewController;
    }
    return vc;
}

- (BOOL)isParentSettingsController:(UIViewController *)vc {
    if (!vc) return NO;
    if ([vc isKindOfClass:[UINavigationController class]]) {
        return [self isParentSettingsController:[(UINavigationController *)vc topViewController]];
    }
    NSString *name = NSStringFromClass([vc class]);
    return [name rangeOfString:@"Parent"].location != NSNotFound;
}

- (void)openParentSettingsFrom:(UIViewController *)host {
    Class cls = [self parentSettingsClass];
    if (!cls || !host) {
        self.timeUpAlertShown = NO;
        [self showTimeUpAlertIfNeeded];
        return;
    }
    UIViewController *pvc = [[cls alloc] init];
    __weak TimeLimitManager *weakSelf = self;
    if ([pvc respondsToSelector:@selector(setOnSettingsChanged:)]) {
        void (^cb)(void) = ^{
            [[NSNotificationCenter defaultCenter] postNotificationName:TimeLimitDidUpdateNotification object:weakSelf];
        };
        [pvc setValue:cb forKey:@"onSettingsChanged"];
    }
    self.parentSettingsOpen = YES;
    UIViewController *present = pvc;
    if ([cls isSubclassOfClass:NSClassFromString(@"YPParentSettingsViewController")] || [NSStringFromClass(cls) isEqualToString:@"YPParentSettingsViewController"]) {
        UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:pvc];
        pvc.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(closeParentSettings)];
        present = nav;
    }
    [host presentViewController:present animated:YES completion:nil];
}

- (void)closeParentSettings {
    UIViewController *top = [self topViewController];
    UIViewController *host = top.presentingViewController ?: top;
    [host dismissViewControllerAnimated:YES completion:^{
        self.parentSettingsOpen = NO;
        self.timeUpAlertShown = NO;
        [self showTimeUpAlertIfNeeded];
    }];
}

- (void)showTimeUpAlertIfNeeded {
    if (!self.isTimeExpired) {
        self.timeUpAlertShown = NO;
        self.parentSettingsOpen = NO;
        return;
    }
    if (self.parentSettingsOpen) {
        UIViewController *openTop = [self topViewController];
        if ([self isParentSettingsController:openTop] || [openTop isKindOfClass:[UIAlertController class]]) return;
        self.parentSettingsOpen = NO;
    }
    UIViewController *top = [self topViewController];
    if ([top isKindOfClass:[UIAlertController class]]) return;
    if ([self isParentSettingsController:top]) {
        self.parentSettingsOpen = YES;
        return;
    }
    if (self.timeUpAlertShown && top.presentedViewController == nil && [top isKindOfClass:[UIAlertController class]]) return;
    self.timeUpAlertShown = YES;
    dispatch_async(dispatch_get_main_queue(), ^{
        if (!self.isTimeExpired || self.parentSettingsOpen) {
            self.timeUpAlertShown = NO;
            return;
        }
        UIViewController *vc = [self topViewController];
        if (!vc || [vc isKindOfClass:[UIAlertController class]] || [self isParentSettingsController:vc]) {
            if (![vc isKindOfClass:[UIAlertController class]]) self.timeUpAlertShown = NO;
            return;
        }
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Time is up"
                                                                       message:@"Time is up for the day. Enter the parent PIN to add time."
                                                                preferredStyle:UIAlertControllerStyleAlert];
        [alert addTextFieldWithConfigurationHandler:^(UITextField *tf) {
            tf.keyboardType = UIKeyboardTypeNumberPad;
            tf.secureTextEntry = YES;
            tf.placeholder = @"Parent PIN";
        }];
        [alert addAction:[UIAlertAction actionWithTitle:@"Unlock" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            (void)action;
            NSString *pin = alert.textFields.firstObject.text ?: @"";
            if ([self verifyParentPIN:pin]) {
                self.timeUpAlertShown = NO;
                dispatch_async(dispatch_get_main_queue(), ^{
                    UIViewController *host = [self topViewController];
                    if ([host isKindOfClass:[UIAlertController class]]) host = host.presentingViewController;
                    [self openParentSettingsFrom:host];
                });
            } else {
                self.timeUpAlertShown = NO;
                dispatch_async(dispatch_get_main_queue(), ^{
                    UIAlertController *bad = [UIAlertController alertControllerWithTitle:@"Incorrect PIN" message:@"Ask a parent to add time." preferredStyle:UIAlertControllerStyleAlert];
                    [bad addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:^(UIAlertAction *badAction) {
                        (void)badAction;
                        [self showTimeUpAlertIfNeeded];
                    }]];
                    UIViewController *host = [self topViewController];
                    if ([host isKindOfClass:[UIAlertController class]]) host = host.presentingViewController;
                    [host presentViewController:bad animated:YES completion:nil];
                });
            }
        }]];
        [vc presentViewController:alert animated:YES completion:nil];
    });
}

- (void)startTicking {
    [[SharedDayStore sharedStore] reload];
    [self showTimeUpAlertIfNeeded];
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
    [[SharedDayStore sharedStore] reload];
}

- (void)tick:(NSTimer *)t {
    (void)t;
    if ([UIApplication sharedApplication].applicationState != UIApplicationStateActive) return;

    SharedDayStore *st = [SharedDayStore sharedStore];
    [st reload];
    BOOL wasExpired = self.isTimeExpired;
    if (!wasExpired) {
        [st addActiveSecond];
    }

    [[NSNotificationCenter defaultCenter] postNotificationName:TimeLimitDidUpdateNotification object:self];
    if (!wasExpired && self.isTimeExpired) {
        [[NSNotificationCenter defaultCenter] postNotificationName:TimeLimitDidExpireNotification object:self];
    }
    [self showTimeUpAlertIfNeeded];
}

- (void)setIsGameInProgress:(BOOL)isGameInProgress {
    BOOL ended = (_isGameInProgress && !isGameInProgress);
    _isGameInProgress = isGameInProgress;
    if (ended && self.isTimeExpired) {
        [[NSNotificationCenter defaultCenter] postNotificationName:TimeLimitDidExpireNotification object:self];
    }
}

- (void)grantBonusMinutes:(NSInteger)minutes {
    [[SharedDayStore sharedStore] grantBonusMinutes:minutes];
    [[NSNotificationCenter defaultCenter] postNotificationName:TimeLimitDidUpdateNotification object:self];
}

- (void)resetTodayUsage {
    [[SharedDayStore sharedStore] resetTodayUsage];
    [[NSNotificationCenter defaultCenter] postNotificationName:TimeLimitDidUpdateNotification object:self];
}

- (NSString *)formattedRemainingTime {
    SharedDayStore *st = [SharedDayStore sharedStore];
    if (!st.appTimerEnabled) return @"Unlimited";
    if (st.sharedDailyLimitMinutes <= 0 && st.appLimitMinutes <= 0) return @"Unlimited";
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
    return [pin isEqualToString:[[SharedDayStore sharedStore] parentPIN]];
}

- (void)setParentPIN:(NSString *)pin {
    [[SharedDayStore sharedStore] setParentPIN:pin];
    [[NSUserDefaults standardUserDefaults] setObject:pin forKey:self.pinKey];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (BOOL)hasCustomParentPIN {
    if ([[SharedDayStore sharedStore] hasSharedParentPIN]) return YES;
    NSString *saved = [[NSUserDefaults standardUserDefaults] stringForKey:self.pinKey];
    return (saved.length > 0);
}

@end
