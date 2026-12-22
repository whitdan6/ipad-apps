#import "AppDelegate.h"
#import "KCHomeViewController.h"
#import "TimeLimitManager.h"
#import <stdio.h>

static void kc_log(const char *msg) {
    [[NSFileManager defaultManager] createDirectoryAtPath:@"/var/mobile/Library/KidColoring"
                              withIntermediateDirectories:YES attributes:nil error:nil];
    FILE *f = fopen("/var/mobile/Library/KidColoring/main.log", "a");
    if (!f) return;
    fprintf(f, "%s\n", msg);
    fflush(f);
    fclose(f);
}

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    kc_log("didFinishLaunching native-1.2.10");
    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    self.window.backgroundColor = [UIColor colorWithRed:0.11 green:0.23 blue:0.37 alpha:1];
    KCHomeViewController *root = [[KCHomeViewController alloc] init];
    self.window.rootViewController = root;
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
