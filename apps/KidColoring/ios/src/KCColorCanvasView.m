#import "KCColorCanvasView.h"
#import <QuartzCore/QuartzCore.h>

@interface KCColorCanvasView ()
@property (nonatomic, assign) CGContextRef bitmap;
@property (nonatomic, assign) unsigned char *pixels;
@property (nonatomic, assign) size_t width;
@property (nonatomic, assign) size_t height;
@property (nonatomic, assign) size_t bytesPerRow;
@property (nonatomic, strong) NSMutableArray *undoStack; // NSData snapshots
@property (nonatomic, assign) CGPoint lastPt;
@property (nonatomic, assign) BOOL drawing;
@property (nonatomic, assign) CGImageRef cachedImage;
@property (nonatomic, assign) BOOL displayPending;
@property (nonatomic, assign) unsigned char brushR, brushG, brushB;
@end

@implementation KCColorCanvasView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor whiteColor];
        self.opaque = YES;
        self.paintColor = [UIColor colorWithRed:0.95 green:0.35 blue:0.35 alpha:1];
        self.tool = KCColorToolFill;
        self.brushRadius = 8.0;
        self.undoStack = [NSMutableArray array];
        self.multipleTouchEnabled = NO;
        self.userInteractionEnabled = YES;
        self.layer.drawsAsynchronously = YES;
        [self cacheBrushColor];
    }
    return self;
}

- (void)dealloc {
    [self freeBitmap];
    if (_cachedImage) { CGImageRelease(_cachedImage); _cachedImage = NULL; }
}

- (void)setPaintColor:(UIColor *)paintColor {
    _paintColor = paintColor;
    [self cacheBrushColor];
}

- (void)cacheBrushColor {
    CGFloat r=0,g=0,b=0,a=0;
    [self.paintColor getRed:&r green:&g blue:&b alpha:&a];
    self.brushR = (unsigned char)(r * 255);
    self.brushG = (unsigned char)(g * 255);
    self.brushB = (unsigned char)(b * 255);
}

- (void)freeBitmap {
    if (_bitmap) {
        CGContextRelease(_bitmap);
        _bitmap = NULL;
    }
    if (_pixels) {
        free(_pixels);
        _pixels = NULL;
    }
}

- (void)createBitmapWidth:(size_t)w height:(size_t)h {
    [self freeBitmap];
    self.width = w;
    self.height = h;
    self.bytesPerRow = w * 4;
    self.pixels = calloc(h, self.bytesPerRow);
    // Device-endian RGBA for faster CPU writes on armv7
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    self.bitmap = CGBitmapContextCreate(self.pixels, w, h, 8, self.bytesPerRow, cs,
                                        kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big);
    CGColorSpaceRelease(cs);
    CGContextSetInterpolationQuality(self.bitmap, kCGInterpolationNone);
}

- (void)loadLineArtNamed:(NSString *)assetName {
    NSString *path = [[NSBundle mainBundle] pathForResource:assetName ofType:@"png"];
    if (!path) path = [NSString stringWithFormat:@"/Applications/KidColoring.app/%@.png", assetName];
    UIImage *img = [UIImage imageWithContentsOfFile:path];
    // Cap resolution for iPad mini 1 / armv7 — 512-wide is plenty when scaled to view
    const size_t maxW = 512;
    if (!img) {
        [self createBitmapWidth:maxW height:(size_t)(maxW * 4 / 3)];
        CGContextSetRGBFillColor(self.bitmap, 1, 1, 1, 1);
        CGContextFillRect(self.bitmap, CGRectMake(0, 0, self.width, self.height));
        [self flushToLayerImmediate];
        return;
    }
    size_t srcW = (size_t)CGImageGetWidth(img.CGImage);
    size_t srcH = (size_t)CGImageGetHeight(img.CGImage);
    size_t w = srcW, h = srcH;
    if (w > maxW) {
        CGFloat scale = (CGFloat)maxW / (CGFloat)w;
        w = maxW;
        h = (size_t)((CGFloat)srcH * scale);
    }
    [self createBitmapWidth:w height:h];
    CGContextSetRGBFillColor(self.bitmap, 1, 1, 1, 1);
    CGContextFillRect(self.bitmap, CGRectMake(0, 0, w, h));
    // No Y-flip on load (row 0 = image top). Layer.contents matches that.
    CGContextDrawImage(self.bitmap, CGRectMake(0, 0, w, h), img.CGImage);
    [self.undoStack removeAllObjects];
    [self flushToLayerImmediate];
}

- (CGPoint)bitmapPointFromTouch:(CGPoint)viewPt {
    if (self.width == 0 || self.height == 0 || self.bounds.size.width < 1) return CGPointZero;
    CGFloat sx = (CGFloat)self.width / self.bounds.size.width;
    CGFloat sy = (CGFloat)self.height / self.bounds.size.height;
    return CGPointMake(viewPt.x * sx, viewPt.y * sy);
}

- (void)pushUndo {
    if (!self.pixels) return;
    // Cap undo memory on 512MB devices: 4 snapshots max
    NSData *snap = [NSData dataWithBytes:self.pixels length:self.bytesPerRow * self.height];
    [self.undoStack addObject:snap];
    while (self.undoStack.count > 4) [self.undoStack removeObjectAtIndex:0];
}

- (BOOL)canUndo { return self.undoStack.count > 0; }

- (void)undo {
    if (self.undoStack.count == 0 || !self.pixels) return;
    NSData *snap = self.undoStack.lastObject;
    [self.undoStack removeLastObject];
    memcpy(self.pixels, snap.bytes, snap.length);
    [self flushToLayerImmediate];
}

- (void)clearColoring {
    if (!self.pixels) return;
    [self pushUndo];
    size_t n = self.width * self.height;
    for (size_t i = 0; i < n; i++) {
        unsigned char *p = self.pixels + i * 4;
        if (p[0] < 40 && p[1] < 40 && p[2] < 40) continue;
        p[0] = p[1] = p[2] = 255; p[3] = 255;
    }
    [self flushToLayerImmediate];
}

#pragma mark - Fast scanline flood fill

- (void)floodFillAtX:(int)x y:(int)y {
    if (!self.pixels || x < 0 || y < 0 || x >= (int)self.width || y >= (int)self.height) return;
    size_t idx = ((size_t)y * self.width + (size_t)x) * 4;
    unsigned char tr = self.pixels[idx], tg = self.pixels[idx+1], tb = self.pixels[idx+2];
    if (tr < 40 && tg < 40 && tb < 40) return;
    unsigned char fr = self.brushR, fg = self.brushG, fb = self.brushB;
    if (tr == fr && tg == fg && tb == fb) return;

    [self pushUndo];
    int w = (int)self.width, h = (int)self.height;
    const int tol = 40;
    // Scanline fill — far fewer allocations / stack thrash than 4-way pixel stack
    int *stackX = malloc(sizeof(int) * (size_t)(h * 2 + 16));
    int *stackY = malloc(sizeof(int) * (size_t)(h * 2 + 16));
    int sp = 0;
    stackX[sp] = x; stackY[sp] = y; sp++;

    while (sp > 0) {
        sp--;
        int cx = stackX[sp], cy = stackY[sp];
        // move left
        while (cx >= 0) {
            size_t pi = ((size_t)cy * (size_t)w + (size_t)cx) * 4;
            unsigned char pr = self.pixels[pi], pg = self.pixels[pi+1], pb = self.pixels[pi+2];
            if (pr < 40 && pg < 40 && pb < 40) break;
            if (abs((int)pr - (int)tr) > tol || abs((int)pg - (int)tg) > tol || abs((int)pb - (int)tb) > tol) break;
            cx--;
        }
        cx++;
        BOOL spanUp = NO, spanDown = NO;
        while (cx < w) {
            size_t pi = ((size_t)cy * (size_t)w + (size_t)cx) * 4;
            unsigned char pr = self.pixels[pi], pg = self.pixels[pi+1], pb = self.pixels[pi+2];
            if (pr < 40 && pg < 40 && pb < 40) break;
            if (abs((int)pr - (int)tr) > tol || abs((int)pg - (int)tg) > tol || abs((int)pb - (int)tb) > tol) break;
            self.pixels[pi] = fr; self.pixels[pi+1] = fg; self.pixels[pi+2] = fb; self.pixels[pi+3] = 255;
            if (cy > 0) {
                size_t up = pi - (size_t)w * 4;
                unsigned char ur = self.pixels[up], ug = self.pixels[up+1], ub = self.pixels[up+2];
                BOOL match = !(ur < 40 && ug < 40 && ub < 40) &&
                    abs((int)ur - (int)tr) <= tol && abs((int)ug - (int)tg) <= tol && abs((int)ub - (int)tb) <= tol;
                if (!spanUp && match) {
                    if (sp < h * 2) { stackX[sp] = cx; stackY[sp] = cy - 1; sp++; }
                    spanUp = YES;
                } else if (spanUp && !match) spanUp = NO;
            }
            if (cy < h - 1) {
                size_t dn = pi + (size_t)w * 4;
                unsigned char dr = self.pixels[dn], dg = self.pixels[dn+1], db = self.pixels[dn+2];
                BOOL match = !(dr < 40 && dg < 40 && db < 40) &&
                    abs((int)dr - (int)tr) <= tol && abs((int)dg - (int)tg) <= tol && abs((int)db - (int)tb) <= tol;
                if (!spanDown && match) {
                    if (sp < h * 2) { stackX[sp] = cx; stackY[sp] = cy + 1; sp++; }
                    spanDown = YES;
                } else if (spanDown && !match) spanDown = NO;
            }
            cx++;
        }
    }
    free(stackX); free(stackY);
    [self flushToLayerImmediate];
}

#pragma mark - Direct pixel brush (no CGContext per stamp)

- (void)brushAt:(CGPoint)pt {
    if (!self.pixels) return;
    int cx = (int)pt.x, cy = (int)pt.y;
    int rad = (int)self.brushRadius;
    int r2 = rad * rad;
    int w = (int)self.width, h = (int)self.height;
    unsigned char fr = self.brushR, fg = self.brushG, fb = self.brushB;
    int y0 = MAX(0, cy - rad), y1 = MIN(h - 1, cy + rad);
    int x0 = MAX(0, cx - rad), x1 = MIN(w - 1, cx + rad);
    for (int y = y0; y <= y1; y++) {
        int dy = y - cy;
        for (int x = x0; x <= x1; x++) {
            int dx = x - cx;
            if (dx * dx + dy * dy > r2) continue;
            size_t pi = ((size_t)y * (size_t)w + (size_t)x) * 4;
            // Don't paint over dark line art
            if (self.pixels[pi] < 40 && self.pixels[pi+1] < 40 && self.pixels[pi+2] < 40) continue;
            self.pixels[pi] = fr; self.pixels[pi+1] = fg; self.pixels[pi+2] = fb; self.pixels[pi+3] = 255;
        }
    }
}

#pragma mark - Display: layer.contents + coalesced updates (no full drawRect thrash)

- (void)flushToLayerImmediate {
    if (!self.bitmap) return;
    if (_cachedImage) { CGImageRelease(_cachedImage); _cachedImage = NULL; }
    _cachedImage = CGBitmapContextCreateImage(self.bitmap);
    // CGImage row0 = top → matches UIKit layer.contents (no Y-flip drawRect needed)
    self.layer.contents = (__bridge id)_cachedImage;
    self.displayPending = NO;
}

- (void)scheduleDisplay {
    if (self.displayPending) return;
    self.displayPending = YES;
    // Coalesce to next runloop turn — ~1 update per event burst, not per stamp
    dispatch_async(dispatch_get_main_queue(), ^{
        if (!self.displayPending) return;
        [self flushToLayerImmediate];
    });
}

- (void)drawRect:(CGRect)rect {
    // Prefer layer.contents path; keep a cheap fallback if contents cleared
    if (self.layer.contents) return;
    if (!self.bitmap) return;
    CGImageRef img = CGBitmapContextCreateImage(self.bitmap);
    if (!img) return;
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGContextDrawImage(ctx, self.bounds, img);
    CGImageRelease(img);
}

- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event {
    UITouch *t = [touches anyObject];
    CGPoint p = [self bitmapPointFromTouch:[t locationInView:self]];
    if (self.tool == KCColorToolFill) {
        [self floodFillAtX:(int)p.x y:(int)p.y];
        return;
    }
    self.drawing = YES;
    [self pushUndo];
    self.lastPt = p;
    [self brushAt:p];
    [self scheduleDisplay];
}

- (void)touchesMoved:(NSSet *)touches withEvent:(UIEvent *)event {
    if (!self.drawing || self.tool != KCColorToolBrush) return;
    UITouch *t = [touches anyObject];
    CGPoint p = [self bitmapPointFromTouch:[t locationInView:self]];
    CGFloat dx = p.x - self.lastPt.x, dy = p.y - self.lastPt.y;
    CGFloat dist = sqrtf(dx * dx + dy * dy);
    // Wider stamp spacing = fewer pixel loops on armv7
    CGFloat step = MAX(1.5f, self.brushRadius * 0.85f);
    int steps = MAX(1, (int)(dist / step));
    for (int i = 1; i <= steps; i++) {
        CGFloat u = (CGFloat)i / (CGFloat)steps;
        [self brushAt:CGPointMake(self.lastPt.x + dx * u, self.lastPt.y + dy * u)];
    }
    self.lastPt = p;
    [self scheduleDisplay];
}

- (void)touchesEnded:(NSSet *)touches withEvent:(UIEvent *)event {
    self.drawing = NO;
    [self flushToLayerImmediate];
}
- (void)touchesCancelled:(NSSet *)touches withEvent:(UIEvent *)event {
    self.drawing = NO;
    [self flushToLayerImmediate];
}

@end
