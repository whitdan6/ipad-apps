#import <SceneKit/SceneKit.h>
#import <JavaScriptCore/JavaScriptCore.h>

// Shared between SCNView on armv7 and the macOS offscreen renderer.
@interface SHModels : NSObject
@property(nonatomic, readonly) SCNScene *scene;
@property(nonatomic, readonly) SCNNode *camera;
@property(nonatomic, readonly) NSUInteger residentBytes;
@property(nonatomic, copy) void (^sound)(NSString *, double);
@property(nonatomic, copy) void (^nameplate)(NSString *, SCNVector3);
@property(nonatomic, readonly) NSString *failure;
- (instancetype)initWithArt:(NSString *)directory name:(NSString *)name;
- (NSDictionary *)step:(double)milliseconds;
- (void)action:(NSString *)method arguments:(NSArray *)args;
- (void)receive:(NSDictionary *)room;
// What to tell the room: {packet, cup, hello, hold}. See send() in bridge.ts.
- (NSDictionary *)message;
// The Cup's farewell, for the room to hear before this rider goes.
- (NSDictionary *)leave;
- (NSDictionary *)ghostPath;
- (void)purge;
@end
