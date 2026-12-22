// Whiting Games on iOS 9: starts Flutter and registers the plugins the app uses.
#import <AVFoundation/AVFoundation.h>
#import <Flutter/Flutter.h>
#import <UIKit/UIKit.h>
#include <objc/runtime.h>
#include <stdio.h>
#include <unistd.h>

// iOS 9 cannot tell that data is an MP3 when it starts with an ID3 tag, so try
// again with a hint. The soundpool plugin loads its sounds this way.
@implementation AVAudioPlayer (MP3Hint)
// The name must start with "init": that is how ARC knows it returns an owned object.
- (instancetype)initMP3HintWithData:(NSData*)data error:(NSError**)error {
  self = [self initMP3HintWithData:data error:error];
  if (self) return self;
  if (error) *error = nil;
  return [[AVAudioPlayer alloc] initWithData:data fileTypeHint:AVFileTypeMPEGLayer3 error:error];
}
+ (void)load {
  method_exchangeImplementations(class_getInstanceMethod(self, @selector(initWithData:error:)),
                                 class_getInstanceMethod(self, @selector(initMP3HintWithData:error:)));
}
@end

@interface AppDelegate : FlutterAppDelegate
@end
@implementation AppDelegate
- (BOOL)application:(UIApplication*)app didFinishLaunchingWithOptions:(NSDictionary*)options {
  FlutterViewController* controller = [[FlutterViewController alloc] init];
  // Swift plugin classes carry their module name.
  for (NSString* name in @[ @"FPPPackageInfoPlusPlugin", @"url_launcher_ios.URLLauncherPlugin",
                            @"soundpool.SwiftSoundpoolPlugin" ]) {
    Class<FlutterPlugin> plugin = NSClassFromString(name);
    if (!plugin) { fprintf(stderr, "app: plugin %s is missing\n", name.UTF8String); continue; }
    [plugin registerWithRegistrar:[controller registrarForPlugin:name]];
  }
  self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
  self.window.rootViewController = controller;
  [self.window makeKeyAndVisible];
  fprintf(stderr, "app: started on iOS %s\n", UIDevice.currentDevice.systemVersion.UTF8String);
  return [super application:app didFinishLaunchingWithOptions:options];
}
@end

static void Crash(NSException* e) {
  fprintf(stderr, "app: EXCEPTION %s\n%s\n", e.description.UTF8String, e.callStackSymbols.description.UTF8String);
}
int main(int argc, char** argv) {
  // Logs only if this file was created beforehand (and is writable by mobile).
  const char* log = "/tmp/whitinggames.log";
  if (access(log, W_OK) == 0) {
    freopen(log, "w", stderr);
    dup2(fileno(stderr), fileno(stdout));
    setvbuf(stderr, NULL, _IONBF, 0);
  }
  NSSetUncaughtExceptionHandler(Crash);
  @autoreleasepool {
    return UIApplicationMain(argc, argv, nil, @"AppDelegate");
  }
}
