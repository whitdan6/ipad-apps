#import "EAGLView.h"
#import "liquid_api.h"

@interface EAGLView () {
    EAGLContext *_context;
    GLuint _framebuffer;
    GLuint _renderbuffer;
    CADisplayLink *_displayLink;
    BOOL _surfaceReady;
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
        self.contentScaleFactor = [UIScreen mainScreen].scale;
        CAEAGLLayer *layer = (CAEAGLLayer *)self.layer;
        layer.opaque = YES;
        layer.contentsScale = self.contentScaleFactor;
        layer.drawableProperties = @{
            kEAGLDrawablePropertyRetainedBacking: @NO,
            kEAGLDrawablePropertyColorFormat: kEAGLColorFormatRGBA8
        };
    }
    return self;
}

- (void)makeCurrent {
    if (_context) {
        [EAGLContext setCurrentContext:_context];
    }
}

- (BOOL)setupGL {
    [self layoutIfNeeded];
    _context = [[EAGLContext alloc] initWithAPI:kEAGLRenderingAPIOpenGLES1];
    if (!_context || ![EAGLContext setCurrentContext:_context]) {
        return NO;
    }

    glGenFramebuffersOES(1, &_framebuffer);
    glGenRenderbuffersOES(1, &_renderbuffer);
    glBindFramebufferOES(GL_FRAMEBUFFER_OES, _framebuffer);
    glBindRenderbufferOES(GL_RENDERBUFFER_OES, _renderbuffer);
    [_context renderbufferStorage:GL_RENDERBUFFER_OES fromDrawable:(CAEAGLLayer *)self.layer];
    glFramebufferRenderbufferOES(GL_FRAMEBUFFER_OES, GL_COLOR_ATTACHMENT0_OES, GL_RENDERBUFFER_OES, _renderbuffer);

    GLint w = 0, h = 0;
    glGetRenderbufferParameterivOES(GL_RENDERBUFFER_OES, GL_RENDERBUFFER_WIDTH_OES, &w);
    glGetRenderbufferParameterivOES(GL_RENDERBUFFER_OES, GL_RENDERBUFFER_HEIGHT_OES, &h);
    _displayWidth = (int)w;
    _displayHeight = (int)h;

    if (glCheckFramebufferStatusOES(GL_FRAMEBUFFER_OES) != GL_FRAMEBUFFER_COMPLETE_OES) {
        return NO;
    }

    liquid_on_surface_changed(_displayWidth, _displayHeight);
    liquid_on_surface_created();
    _surfaceReady = YES;
    return YES;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    if (!_context) {
        return;
    }
    [EAGLContext setCurrentContext:_context];
    glBindRenderbufferOES(GL_RENDERBUFFER_OES, _renderbuffer);
    [_context renderbufferStorage:GL_RENDERBUFFER_OES fromDrawable:(CAEAGLLayer *)self.layer];
    GLint w = 0, h = 0;
    glGetRenderbufferParameterivOES(GL_RENDERBUFFER_OES, GL_RENDERBUFFER_WIDTH_OES, &w);
    glGetRenderbufferParameterivOES(GL_RENDERBUFFER_OES, GL_RENDERBUFFER_HEIGHT_OES, &h);
    _displayWidth = (int)w;
    _displayHeight = (int)h;
    liquid_on_surface_changed(_displayWidth, _displayHeight);
}

- (void)tearDownGL {
    [self stopRenderLoop];
    if (_framebuffer) {
        glDeleteFramebuffersOES(1, &_framebuffer);
        _framebuffer = 0;
    }
    if (_renderbuffer) {
        glDeleteRenderbuffersOES(1, &_renderbuffer);
        _renderbuffer = 0;
    }
    if ([EAGLContext currentContext] == _context) {
        [EAGLContext setCurrentContext:nil];
    }
    _context = nil;
    _surfaceReady = NO;
}

- (void)startRenderLoop {
    if (_displayLink) {
        return;
    }
    _displayLink = [CADisplayLink displayLinkWithTarget:self selector:@selector(drawFrame)];
    if ([_displayLink respondsToSelector:@selector(setPreferredFramesPerSecond:)]) {
        _displayLink.preferredFramesPerSecond = 30;
    } else {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
        _displayLink.frameInterval = 2;
#pragma clang diagnostic pop
    }
    [_displayLink addToRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];
}

- (void)stopRenderLoop {
    [_displayLink invalidate];
    _displayLink = nil;
}

- (void)drawFrame {
    if (!_surfaceReady || !_context) {
        return;
    }
    [EAGLContext setCurrentContext:_context];
    glBindFramebufferOES(GL_FRAMEBUFFER_OES, _framebuffer);
    liquid_on_draw_frame();
    glBindRenderbufferOES(GL_RENDERBUFFER_OES, _renderbuffer);
    [_context presentRenderbuffer:GL_RENDERBUFFER_OES];
}

- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event {
    [self.touchDelegate eaglViewTouchesChanged:touches event:event];
}
- (void)touchesMoved:(NSSet *)touches withEvent:(UIEvent *)event {
    [self.touchDelegate eaglViewTouchesChanged:touches event:event];
}
- (void)touchesEnded:(NSSet *)touches withEvent:(UIEvent *)event {
    [self.touchDelegate eaglViewTouchesChanged:touches event:event];
}
- (void)touchesCancelled:(NSSet *)touches withEvent:(UIEvent *)event {
    [self.touchDelegate eaglViewTouchesChanged:touches event:event];
}

@end
