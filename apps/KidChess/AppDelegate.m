#import "AppDelegate.h"
#import "RootViewController.h"
#import "TimeLimitManager.h"

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    self.window.rootViewController = [[RootViewController alloc] init];
    [self.window makeKeyAndVisible];
    return YES;
}

- (void)applicationDidEnterBackground:(UIApplication *)application {
    [[TimeLimitManager sharedManager] stopTicking];
}

- (void)applicationWillEnterForeground:(UIApplication *)application {
    [[TimeLimitManager sharedManager] startTicking];
}

@end
