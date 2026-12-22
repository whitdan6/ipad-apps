#import <UIKit/UIKit.h>

@interface EAGLView : UIView
@property (nonatomic, assign, readonly) int displayWidth;
@property (nonatomic, assign, readonly) int displayHeight;
@property (nonatomic, copy) void (^onBeforeFrame)(void);
@property (nonatomic, copy) void (^onAfterFrame)(void);
- (BOOL)setupGL;
- (void)makeCurrent;
- (void)tearDownGL;
- (void)startRenderLoop;
- (void)stopRenderLoop;
- (void)presentBuffer;
@end
