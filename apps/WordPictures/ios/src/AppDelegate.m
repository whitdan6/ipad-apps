#import "AppDelegate.h"
#import "WPAppViewController.h"
#import "TimeLimitManager.h"

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    (void)launchOptions;
    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    self.window.backgroundColor = [UIColor colorWithRed:0.96 green:0.93 blue:0.86 alpha:1];
    self.window.rootViewController = [[WPAppViewController alloc] init];
    [self.window makeKeyAndVisible];
    application.idleTimerDisabled = YES;
    return YES;
}

- (void)applicationWillResignActive:(UIApplication *)application {
    (void)application;
    [[TimeLimitManager sharedManager] stopTicking];
}

- (void)applicationDidBecomeActive:(UIApplication *)application {
    (void)application;
    [[TimeLimitManager sharedManager] startTicking];
}

- (void)applicationWillTerminate:(UIApplication *)application {
    (void)application;
    [[TimeLimitManager sharedManager] stopTicking];
}

@end
