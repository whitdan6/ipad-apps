#import "AppDelegate.h"
#import "RootViewController.h"

NSString * const P1SUserTouchNotification = @"P1SUserTouchNotification";

@interface P1STouchWindow : UIWindow
@end

@implementation P1STouchWindow
- (void)sendEvent:(UIEvent *)event {
    if (event.type == UIEventTypeTouches) {
        NSSet *touches = [event allTouches];
        for (UITouch *touch in touches) {
            if (touch.phase == UITouchPhaseBegan) {
                [[NSNotificationCenter defaultCenter] postNotificationName:P1SUserTouchNotification object:nil];
                break;
            }
        }
    }
    [super sendEvent:event];
}
@end

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[P1STouchWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    RootViewController *rootVC = [[RootViewController alloc] init];
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:rootVC];
    nav.navigationBar.barStyle = UIBarStyleBlack;
    nav.navigationBar.translucent = NO;
    nav.navigationBar.barTintColor = [UIColor colorWithRed:0.10 green:0.11 blue:0.13 alpha:1.0];
    nav.navigationBar.tintColor = [UIColor whiteColor];
    self.window.rootViewController = nav;
    [self.window makeKeyAndVisible];
    return YES;
}

@end
