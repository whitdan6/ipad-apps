#import "AppDelegate.h"
#import "RootViewController.h"

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    (void)application;
    (void)launchOptions;
    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    self.window.rootViewController = [[RootViewController alloc] init];
    [self.window makeKeyAndVisible];
    return YES;
}

- (RootViewController *)gameController {
    UIViewController *root = self.window.rootViewController;
    if ([root isKindOfClass:[RootViewController class]]) return (RootViewController *)root;
    return nil;
}

- (void)applicationWillResignActive:(UIApplication *)application {
    (void)application;
    [[self gameController] setAppActive:NO];
}

- (void)applicationDidBecomeActive:(UIApplication *)application {
    (void)application;
    [[self gameController] setAppActive:YES];
}

@end
