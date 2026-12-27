#import "SCAppDelegate.h"
#import "SCHomeViewController.h"
#import "ParentalBarController.h"
#import "SCParentTimeSettingsViewController.h"
#import "TimeLimitManager.h"

@implementation SCAppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    self.window.backgroundColor = [UIColor whiteColor];

    SCHomeViewController *home = [[SCHomeViewController alloc] init];
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:home];
    nav.navigationBar.barTintColor = [UIColor colorWithRed:0.16 green:0.36 blue:0.70 alpha:1.0];
    nav.navigationBar.tintColor = [UIColor whiteColor];
    nav.navigationBar.titleTextAttributes = @{
        NSForegroundColorAttributeName: [UIColor whiteColor],
        NSFontAttributeName: [UIFont boldSystemFontOfSize:20.0]
    };
    nav.navigationBar.translucent = NO;

    ParentalBarController *shell = [[ParentalBarController alloc] initWithContentViewController:nav
                                                                               lockMessage:@"Time is up for today.\nAsk a parent if you need more time."
                                                                             settingsClass:[SCParentTimeSettingsViewController class]];
    self.window.rootViewController = shell;
    [self.window makeKeyAndVisible];
    return YES;
}

- (void)applicationWillResignActive:(UIApplication *)application {
    [[TimeLimitManager sharedManager] stopTicking];
}

- (void)applicationDidBecomeActive:(UIApplication *)application {
    [[TimeLimitManager sharedManager] startTicking];
}

- (void)applicationWillTerminate:(UIApplication *)application {
    [[TimeLimitManager sharedManager] stopTicking];
}

@end
