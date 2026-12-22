#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <OpenGLES/EAGL.h>
#import <OpenGLES/ES1/gl.h>
#import <OpenGLES/ES1/glext.h>

@protocol EAGLViewTouchDelegate <NSObject>
- (void)eaglViewTouchesChanged:(NSSet *)touches event:(UIEvent *)event;
@end

@interface EAGLView : UIView
@property (nonatomic, weak) id<EAGLViewTouchDelegate> touchDelegate;
@property (nonatomic, assign, readonly) int displayWidth;
@property (nonatomic, assign, readonly) int displayHeight;
- (BOOL)setupGL;
- (void)makeCurrent;
- (void)tearDownGL;
- (void)startRenderLoop;
- (void)stopRenderLoop;
- (void)drawFrame;
@end
