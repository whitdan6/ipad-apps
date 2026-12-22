#import "AppDelegate.h"
#import "SHGameViewController.h"
#import "TimeLimitManager.h"

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    self.window.rootViewController = [[SHGameViewController alloc] init];
    [self.window makeKeyAndVisible];
    [[TimeLimitManager sharedManager] startTicking];
    return YES;
}

- (void)applicationWillResignActive:(UIApplication *)application {
    [[TimeLimitManager sharedManager] stopTicking];
}

- (void)applicationDidBecomeActive:(UIApplication *)application {
    [[TimeLimitManager sharedManager] startTicking];
}

@end
