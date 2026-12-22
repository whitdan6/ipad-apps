#import "AppDelegate.h"
#import "MenuViewController.h"
#import "ParentalBarController.h"
#import "JNBParentTimeSettingsViewController.h"
#import "TimeLimitManager.h"

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    self.window.backgroundColor = [UIColor colorWithRed:0.10 green:0.14 blue:0.22 alpha:1];
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:[[MenuViewController alloc] init]];
    nav.navigationBarHidden = YES;
    ParentalBarController *shell = [[ParentalBarController alloc] initWithContentViewController:nav
                                                                               lockMessage:@"Great job playing Jump n Bump today!\nYour daily time limit is up."
                                                                             settingsClass:[JNBParentTimeSettingsViewController class]];
    self.window.rootViewController = shell;
    [self.window makeKeyAndVisible];
    application.idleTimerDisabled = YES;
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
