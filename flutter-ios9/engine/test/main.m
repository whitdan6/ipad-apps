#import <Flutter/Flutter.h>
#import <UIKit/UIKit.h>
#include <stdio.h>
#include <signal.h>
#include <unistd.h>

@interface AppDelegate : FlutterAppDelegate
@end
@implementation AppDelegate
- (BOOL)application:(UIApplication*)app didFinishLaunchingWithOptions:(NSDictionary*)options {
  fprintf(stderr, "app: launched on iOS %s\n", UIDevice.currentDevice.systemVersion.UTF8String);
  self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
  self.window.rootViewController = [[FlutterViewController alloc] init];
  [self.window makeKeyAndVisible];
  fprintf(stderr, "app: FlutterViewController on screen\n");
  return [super application:app didFinishLaunchingWithOptions:options];
}
@end

static void Crash(NSException* e) {
  fprintf(stderr, "app: EXCEPTION %s\n%s\n", e.description.UTF8String, e.callStackSymbols.description.UTF8String);
}
int main(int argc, char** argv) {
  freopen("/tmp/flutter9.log", "w", stderr);
  dup2(fileno(stderr), fileno(stdout));
  setvbuf(stderr, NULL, _IONBF, 0);
  NSSetUncaughtExceptionHandler(Crash);
  @autoreleasepool {
    return UIApplicationMain(argc, argv, nil, @"AppDelegate");
  }
}
