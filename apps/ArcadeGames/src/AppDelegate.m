#import "AppDelegate.h"
#import "RootViewController.h"
#import "TimeLimitManager.h"

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    self.window.backgroundColor = [UIColor blackColor];
    self.window.rootViewController = [[RootViewController alloc] init];
    [self.window makeKeyAndVisible];
    application.idleTimerDisabled = YES;
    return YES;
}

- (void)applicationDidBecomeActive:(UIApplication *)application {
    application.idleTimerDisabled = YES;
    [[TimeLimitManager sharedManager] startTicking];
}

- (void)applicationWillResignActive:(UIApplication *)application {
    application.idleTimerDisabled = NO;
    [[TimeLimitManager sharedManager] stopTicking];
}

- (void)applicationWillTerminate:(UIApplication *)application {
    [[TimeLimitManager sharedManager] stopTicking];
}

@end
