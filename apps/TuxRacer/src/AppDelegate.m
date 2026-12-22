#import "AppDelegate.h"
#import "RootViewController.h"
#import "TimeLimitManager.h"
#include "tux_bridge.h"

@implementation AppDelegate {
    RootViewController *_rootVC;
}

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    self.window.backgroundColor = [UIColor blackColor];
    _rootVC = [[RootViewController alloc] init];
    self.window.rootViewController = _rootVC;
    [self.window makeKeyAndVisible];
    application.idleTimerDisabled = YES;
    return YES;
}

- (void)applicationDidBecomeActive:(UIApplication *)application {
    application.idleTimerDisabled = YES;
    [[TimeLimitManager sharedManager] startTicking];
    [_rootVC setAppActive:YES];
}

- (void)applicationWillResignActive:(UIApplication *)application {
    application.idleTimerDisabled = NO;
    [[TimeLimitManager sharedManager] stopTicking];
    tux_save_state();
    [_rootVC setAppActive:NO];
}

- (void)applicationWillTerminate:(UIApplication *)application {
    [[TimeLimitManager sharedManager] stopTicking];
    tux_save_state();
}

@end
