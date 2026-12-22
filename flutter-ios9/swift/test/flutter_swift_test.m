#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/message.h>
@interface FlutterFMLTaskRunner : NSObject @end
@implementation FlutterFMLTaskRunner
- (void)postTask:(void (^)(void))b { dispatch_async(dispatch_get_main_queue(), b); }
- (BOOL)runsTasksOnCurrentThread { return [NSThread isMainThread]; }
@end
static int traces;
@interface FlutterTracing : NSObject @end
@implementation FlutterTracing
+ (void)tracePlatformVsyncWithStartTime:(CFTimeInterval)s targetTime:(CFTimeInterval)t { traces++; }
+ (void)beginSection:(NSString *)n {} + (void)endSection:(NSString *)n {}
+ (void)traceBegin:(NSString *)n {} + (void)traceEnd:(NSString *)n {}
@end
@interface FlutterEngine : NSObject @end
@implementation FlutterEngine
- (instancetype)initWithName:(NSString *)n project:(id)p allowHeadlessExecution:(BOOL)a restorationEnabled:(BOOL)r { puts("stub engine created"); return [super init]; }
- (BOOL)run { puts("stub engine run"); return YES; }
@end
@interface FlutterDartProject : NSObject @end
@implementation FlutterDartProject @end
@interface FlutterConnectionCollection : NSObject
- (int64_t)acquireConnectionForChannel:(NSString *)c; - (NSString *)cleanupConnectionWithID:(int64_t)i; @end
@interface FlutterDisplayLinkManager : NSObject + (double)displayRefreshRate; + (BOOL)maxRefreshRateEnabledOnIPhone; @end
@interface FlutterAccessibilityFeatures : NSObject - (int32_t)flags; - (NSArray *)observedNotificationNames; @end
@interface FlutterLaunchEngine : NSObject - (id)acquireEngine; - (id)takeEngine; @end
@interface FlutterLogger : NSObject + (void)logDirect:(NSString *)m; @end
@interface FlutterVSyncClient : NSObject
- (instancetype)initWithTaskRunner:(id)t isVariableRefreshRateEnabled:(BOOL)v maxRefreshRate:(double)m callback:(void (^)(double, double))cb;
- (void)await; - (void)invalidate; - (double)refreshRate; @property BOOL allowPauseAfterVsync; @end
int main(void) { @autoreleasepool {
 FlutterConnectionCollection *c = [FlutterConnectionCollection new]; int64_t i = [c acquireConnectionForChannel:@"flutter/test"];
 printf("connection %lld -> %s\n", i, [c cleanupConnectionWithID:i].UTF8String);
 printf("refresh %.0f  variable %d\n", [FlutterDisplayLinkManager displayRefreshRate], [FlutterDisplayLinkManager maxRefreshRateEnabledOnIPhone]);
 FlutterAccessibilityFeatures *a = [FlutterAccessibilityFeatures new]; printf("a11y flags %d, %lu notifications\n", a.flags, (unsigned long)a.observedNotificationNames.count);
 FlutterLaunchEngine *l = [FlutterLaunchEngine new]; id e = l.acquireEngine; printf("launch engine same=%d taken=%d gone=%d\n", e == l.acquireEngine, e == l.takeEngine, l.takeEngine == nil);
 [FlutterLogger logDirect:@"logger ok"];
 __block int n = 0; __block double first = 0, last = 0;
 __block FlutterVSyncClient *v = nil;
 v = [[FlutterVSyncClient alloc] initWithTaskRunner:[FlutterFMLTaskRunner new] isVariableRefreshRateEnabled:NO maxRefreshRate:60 callback:^(double s, double t) { if (!n++) first = s; last = s; [v await]; }];
 [v await];
 [[NSRunLoop mainRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:3]];
 printf("vsync: %d frames, %.1f fps, reported %.0f Hz, traces %d\n", n, n > 1 ? (n - 1) / (last - first) : 0, v.refreshRate, traces);
 [v invalidate]; puts("done");
} return 0; }
