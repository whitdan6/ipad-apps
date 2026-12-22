#import "EAGLView.h"
#import <QuartzCore/QuartzCore.h>
#import <OpenGLES/EAGL.h>
#import <OpenGLES/ES1/gl.h>
#import <OpenGLES/ES1/glext.h>
#include "tux_bridge.h"

static __weak EAGLView *gActiveEAGLView = nil;
static char gDataDirBuf[1024] = {0};
static char gConfigDirBuf[1024] = {0};

const char *tux_get_data_dir(void) {
    if (gDataDirBuf[0] == '\0') {
        @autoreleasepool {
            NSString *p = [[NSBundle mainBundle] pathForResource:@"data" ofType:nil];
            if (p) {
                strlcpy(gDataDirBuf, [p fileSystemRepresentation], sizeof(gDataDirBuf));
            }
        }
    }
    return gDataDirBuf;
}

const char *tux_get_config_dir(void) {
    if (gConfigDirBuf[0] == '\0') {
        @autoreleasepool {
            NSString *docs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
            NSString *p = docs ? [docs stringByAppendingPathComponent:@"TuxRacer"] : @"/var/mobile/Documents/TuxRacer";
            [[NSFileManager defaultManager] createDirectoryAtPath:p withIntermediateDirectories:YES attributes:nil error:nil];
            strlcpy(gConfigDirBuf, [p fileSystemRepresentation], sizeof(gConfigDirBuf));
        }
    }
    return gConfigDirBuf;
}

void tux_present_buffer(void) {
    EAGLView *v = gActiveEAGLView;
    if (v) {
        [v presentBuffer];
    }
}

@interface EAGLView () {
    EAGLContext *_context;
    GLuint _framebuffer;
    GLuint _colorRenderbuffer;
    GLuint _depthStencilRenderbuffer;
    CADisplayLink *_displayLink;
    BOOL _surfaceReady;
    BOOL _engineReady;
    UITouch *_activeTouch;
}
@end

@implementation EAGLView

+ (Class)layerClass {
    return [CAEAGLLayer class];
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.multipleTouchEnabled = YES;
        self.opaque = YES;
        self.contentScaleFactor = 1.0;
        CAEAGLLayer *layer = (CAEAGLLayer *)self.layer;
        layer.opaque = YES;
        layer.contentsScale = 1.0;
        layer.drawableProperties = @{
            kEAGLDrawablePropertyRetainedBacking: @NO,
            kEAGLDrawablePropertyColorFormat: kEAGLColorFormatRGBA8
        };
    }
    return self;
}

- (void)makeCurrent {
    if (_context && [EAGLContext currentContext] != _context) {
        [EAGLContext setCurrentContext:_context];
    }
}

- (BOOL)allocateBuffers {
    glBindFramebufferOES(GL_FRAMEBUFFER_OES, _framebuffer);
    glBindRenderbufferOES(GL_RENDERBUFFER_OES, _colorRenderbuffer);
    if (![_context renderbufferStorage:GL_RENDERBUFFER_OES fromDrawable:(CAEAGLLayer *)self.layer]) {
        return NO;
    }
    glFramebufferRenderbufferOES(GL_FRAMEBUFFER_OES, GL_COLOR_ATTACHMENT0_OES, GL_RENDERBUFFER_OES, _colorRenderbuffer);

    GLint w = 0, h = 0;
    glGetRenderbufferParameterivOES(GL_RENDERBUFFER_OES, GL_RENDERBUFFER_WIDTH_OES, &w);
    glGetRenderbufferParameterivOES(GL_RENDERBUFFER_OES, GL_RENDERBUFFER_HEIGHT_OES, &h);
    if (w <= 0 || h <= 0) return NO;
    _displayWidth = (int)w;
    _displayHeight = (int)h;

    if (!_depthStencilRenderbuffer) {
        glGenRenderbuffersOES(1, &_depthStencilRenderbuffer);
    }
    glBindRenderbufferOES(GL_RENDERBUFFER_OES, _depthStencilRenderbuffer);
    glRenderbufferStorageOES(GL_RENDERBUFFER_OES, GL_DEPTH24_STENCIL8_OES, w, h);
    glFramebufferRenderbufferOES(GL_FRAMEBUFFER_OES, GL_DEPTH_ATTACHMENT_OES, GL_RENDERBUFFER_OES, _depthStencilRenderbuffer);
    glFramebufferRenderbufferOES(GL_FRAMEBUFFER_OES, GL_STENCIL_ATTACHMENT_OES, GL_RENDERBUFFER_OES, _depthStencilRenderbuffer);

    GLenum status = glCheckFramebufferStatusOES(GL_FRAMEBUFFER_OES);
    if (status != GL_FRAMEBUFFER_COMPLETE_OES) {
        // Fallback to 16-bit depth without stencil
        glFramebufferRenderbufferOES(GL_FRAMEBUFFER_OES, GL_STENCIL_ATTACHMENT_OES, GL_RENDERBUFFER_OES, 0);
        glRenderbufferStorageOES(GL_RENDERBUFFER_OES, GL_DEPTH_COMPONENT16_OES, w, h);
        glFramebufferRenderbufferOES(GL_FRAMEBUFFER_OES, GL_DEPTH_ATTACHMENT_OES, GL_RENDERBUFFER_OES, _depthStencilRenderbuffer);
        status = glCheckFramebufferStatusOES(GL_FRAMEBUFFER_OES);
    }
    return (status == GL_FRAMEBUFFER_COMPLETE_OES);
}

- (BOOL)setupGL {
    if (_surfaceReady) return YES;
    [self layoutIfNeeded];
    _context = [[EAGLContext alloc] initWithAPI:kEAGLRenderingAPIOpenGLES1];
    if (!_context || ![EAGLContext setCurrentContext:_context]) {
        return NO;
    }
    glGenFramebuffersOES(1, &_framebuffer);
    glGenRenderbuffersOES(1, &_colorRenderbuffer);
    if (![self allocateBuffers]) {
        [self tearDownGL];
        return NO;
    }
    gActiveEAGLView = self;
    _surfaceReady = YES;
    if (!_engineReady) {
        tux_init(_displayWidth, _displayHeight);
        _engineReady = YES;
    }
    return YES;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    if (!_surfaceReady || !_context) return;
    int newW = (int)self.bounds.size.width;
    int newH = (int)self.bounds.size.height;
    if (newW <= 0 || newH <= 0) return;
    if (newW == _displayWidth && newH == _displayHeight) return;
    [self makeCurrent];
    if ([self allocateBuffers]) {
        tux_resize(_displayWidth, _displayHeight);
    }
}

- (void)tearDownGL {
    [self stopRenderLoop];
    if (_context) {
        [self makeCurrent];
        if (_engineReady) {
            tux_shutdown();
            _engineReady = NO;
        }
    }
    if (_depthStencilRenderbuffer) {
        glDeleteRenderbuffersOES(1, &_depthStencilRenderbuffer);
        _depthStencilRenderbuffer = 0;
    }
    if (_colorRenderbuffer) {
        glDeleteRenderbuffersOES(1, &_colorRenderbuffer);
        _colorRenderbuffer = 0;
    }
    if (_framebuffer) {
        glDeleteFramebuffersOES(1, &_framebuffer);
        _framebuffer = 0;
    }
    if ([EAGLContext currentContext] == _context) {
        [EAGLContext setCurrentContext:nil];
    }
    if (gActiveEAGLView == self) gActiveEAGLView = nil;
    _context = nil;
    _surfaceReady = NO;
}

- (void)startRenderLoop {
    if (_displayLink || !_surfaceReady) return;
    _displayLink = [CADisplayLink displayLinkWithTarget:self selector:@selector(drawFrame)];
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    _displayLink.frameInterval = 2; // 30 fps on iOS 9.3.5
#pragma clang diagnostic pop
    [_displayLink addToRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];
}

- (void)stopRenderLoop {
    [_displayLink invalidate];
    _displayLink = nil;
}

- (void)presentBuffer {
    if (!_surfaceReady || !_context) return;
    const GLenum discards[] = { GL_DEPTH_ATTACHMENT_OES, GL_STENCIL_ATTACHMENT_OES };
    glDiscardFramebufferEXT(GL_FRAMEBUFFER_OES, 2, discards);
    glBindRenderbufferOES(GL_RENDERBUFFER_OES, _colorRenderbuffer);
    [_context presentRenderbuffer:GL_RENDERBUFFER_OES];
    glBindFramebufferOES(GL_FRAMEBUFFER_OES, _framebuffer);
}

- (void)drawFrame {
    if (!_surfaceReady || !_context || !_engineReady) return;
    [self makeCurrent];
    glBindFramebufferOES(GL_FRAMEBUFFER_OES, _framebuffer);
    if (self.onBeforeFrame) self.onBeforeFrame();
    tux_step_frame();
    if (self.onAfterFrame) self.onAfterFrame();
}

- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event {
    if (!_engineReady) return;
    if (!_activeTouch) {
        _activeTouch = [touches anyObject];
        CGPoint p = [_activeTouch locationInView:self];
        tux_mouse(1, (int)p.x, (int)p.y);
    }
}

- (void)touchesMoved:(NSSet *)touches withEvent:(UIEvent *)event {
    if (!_engineReady || !_activeTouch) return;
    if ([touches containsObject:_activeTouch]) {
        CGPoint p = [_activeTouch locationInView:self];
        tux_motion((int)p.x, (int)p.y);
    }
}

- (void)touchesEnded:(NSSet *)touches withEvent:(UIEvent *)event {
    if (!_engineReady || !_activeTouch) return;
    if ([touches containsObject:_activeTouch]) {
        CGPoint p = [_activeTouch locationInView:self];
        tux_mouse(0, (int)p.x, (int)p.y);
        _activeTouch = nil;
    }
}

- (void)touchesCancelled:(NSSet *)touches withEvent:(UIEvent *)event {
    if (!_engineReady || !_activeTouch) return;
    if ([touches containsObject:_activeTouch]) {
        CGPoint p = [_activeTouch locationInView:self];
        tux_mouse(0, (int)p.x, (int)p.y);
        _activeTouch = nil;
    }
}

@end
