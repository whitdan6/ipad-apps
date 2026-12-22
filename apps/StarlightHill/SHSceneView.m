#import "SHSceneView.h"

@implementation SHSceneView {
    CGPoint _walkOrigin;
    __weak UITouch *_walkTouch;
}
- (void)setupStarlightScene:(NSString *)name {
    self.antialiasingMode = SCNAntialiasingModeNone;
    self.autoenablesDefaultLighting = NO;
    // setRendersContinuously: is absent from the mini's 9.3.5 SceneKit.
    if ([self respondsToSelector:@selector(setRendersContinuously:)])
        self.rendersContinuously = YES;
    if ([self respondsToSelector:@selector(setPreferredFramesPerSecond:)])
        self.preferredFramesPerSecond = 30;
    self.multipleTouchEnabled = YES;
    self.backgroundColor = [UIColor colorWithRed:.14 green:.19 blue:.32 alpha:1];
    /* Art is installed on the data partition (/var/StarlightHill/Art) with a symlink
       inside the app bundle, because the system partition is nearly full. Follow the
       symlink, and fall back to the data-partition path directly. */
    NSFileManager *fm = [NSFileManager defaultManager];
    NSString *artDir = [NSBundle.mainBundle.resourcePath stringByAppendingPathComponent:@"Art"];
    artDir = [artDir stringByResolvingSymlinksInPath];
    if (![fm fileExistsAtPath:[artDir stringByAppendingPathComponent:@"Mountain.idx"]])
        artDir = @"/var/StarlightHill/Art";
    _mountain = [[SHModels alloc] initWithArt:artDir name:name];
    self.scene = _mountain.scene;
    self.pointOfView = _mountain.camera;
}
- (void)input:(NSSet *)touches event:(NSString *)event {
    for (UITouch *touch in touches) {
        CGPoint p = [touch locationInView:self];
        if (self.walking) {
            if (!_walkTouch && [event isEqualToString:@"down"]) {
                _walkTouch = touch;
                _walkOrigin = p;
            }
            if (touch != _walkTouch)
                continue;
            if ([event isEqualToString:@"up"] || [event isEqualToString:@"cancel"]) {
                _walkTouch = nil;
                [_mountain action:@"walk" arguments:@[ @0, @0 ]];
            } else
                [_mountain action:@"walk"
                        arguments:@[ @((p.x - _walkOrigin.x) / 52), @((p.y - _walkOrigin.y) / 52) ]];
        } else {
            [_mountain action:@"pointer" arguments:@[ event, @(touch.hash), @(p.x), @(p.y) ]];
        }
    }
}
- (void)touchesBegan:(NSSet *)s withEvent:(UIEvent *)event {
    [self input:s event:@"down"];
}
- (void)touchesMoved:(NSSet *)s withEvent:(UIEvent *)event {
    [self input:s event:@"move"];
}
- (void)touchesEnded:(NSSet *)s withEvent:(UIEvent *)event {
    [self input:s event:@"up"];
}
- (void)touchesCancelled:(NSSet *)s withEvent:(UIEvent *)event {
    [self input:s event:@"cancel"];
}
@end
