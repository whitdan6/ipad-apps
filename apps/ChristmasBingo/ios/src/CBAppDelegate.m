#import "CBAppDelegate.h"
#import "CBHomeViewController.h"
#import "ParentalBarController.h"
#import "CBParentTimeSettingsViewController.h"
#import "TimeLimitManager.h"

@implementation CBAppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    self.window.backgroundColor = [UIColor whiteColor];

    CBHomeViewController *home = [[CBHomeViewController alloc] init];
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:home];
    nav.navigationBar.barTintColor = [UIColor colorWithRed:0.16 green:0.36 blue:0.70 alpha:1.0];
    nav.navigationBar.tintColor = [UIColor whiteColor];
    nav.navigationBar.titleTextAttributes = @{
        NSForegroundColorAttributeName: [UIColor whiteColor],
        NSFontAttributeName: [UIFont boldSystemFontOfSize:20.0]
    };
    nav.navigationBar.translucent = NO;

    ParentalBarController *shell = [[ParentalBarController alloc] initWithContentViewController:nav
                                                                               lockMessage:@"Great job playing Bingo today!\nYour daily time limit is up."
                                                                             settingsClass:[CBParentTimeSettingsViewController class]];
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
