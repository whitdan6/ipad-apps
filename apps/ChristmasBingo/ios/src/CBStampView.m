#import "CBStampView.h"
#include <math.h>

@implementation CBStampView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor clearColor];
        self.userInteractionEnabled = NO;
        self.opaque = NO;
    }
    return self;
}

- (void)setStampStyle:(CBStampStyle)stampStyle {
    _stampStyle = stampStyle;
    [self setNeedsDisplay];
}

+ (UIColor *)colorForStyle:(CBStampStyle)style {
    switch (style) {
        case CBStampRedStar:      return [UIColor colorWithRed:0.86 green:0.15 blue:0.18 alpha:0.62];
        case CBStampGreenCircle:  return [UIColor colorWithRed:0.12 green:0.58 blue:0.25 alpha:0.58];
        case CBStampGoldStar:     return [UIColor colorWithRed:0.95 green:0.70 blue:0.08 alpha:0.65];
        case CBStampBlueHeart:    return [UIColor colorWithRed:0.14 green:0.45 blue:0.85 alpha:0.60];
        case CBStampPurpleCircle: return [UIColor colorWithRed:0.55 green:0.22 blue:0.75 alpha:0.58];
        default:                  return [UIColor clearColor];
    }
}

+ (NSString *)nameForStyle:(CBStampStyle)style {
    switch (style) {
        case CBStampRedStar:      return @"Red Star";
        case CBStampGreenCircle:  return @"Green";
        case CBStampGoldStar:     return @"Gold Star";
        case CBStampBlueHeart:    return @"Blue Heart";
        case CBStampPurpleCircle: return @"Purple";
        case CBStampEraser:       return @"Erase";
        default:                  return @"";
    }
}

- (void)drawStarInRect:(CGRect)rect ctx:(CGContextRef)ctx {
    CGFloat cx = CGRectGetMidX(rect);
    CGFloat cy = CGRectGetMidY(rect);
    CGFloat outerR = MIN(rect.size.width, rect.size.height) * 0.45;
    CGFloat innerR = outerR * 0.46;
    CGMutablePathRef path = CGPathCreateMutable();
    for (int i = 0; i < 10; i++) {
        CGFloat angle = -M_PI_2 + i * (M_PI / 5.0);
        CGFloat r = (i % 2 == 0) ? outerR : innerR;
        CGFloat x = cx + r * cos(angle);
        CGFloat y = cy + r * sin(angle);
        if (i == 0) CGPathMoveToPoint(path, NULL, x, y);
        else CGPathAddLineToPoint(path, NULL, x, y);
    }
    CGPathCloseSubpath(path);
    CGContextAddPath(ctx, path);
    CGContextFillPath(ctx);
    CGContextAddPath(ctx, path);
    CGContextStrokePath(ctx);
    CGPathRelease(path);
}

- (void)drawHeartInRect:(CGRect)rect ctx:(CGContextRef)ctx {
    CGFloat w = rect.size.width;
    CGFloat h = rect.size.height;
    CGFloat cx = CGRectGetMidX(rect);
    CGFloat topY = rect.origin.y + h * 0.28;
    CGFloat botY = rect.origin.y + h * 0.88;
    CGMutablePathRef path = CGPathCreateMutable();
    CGPathMoveToPoint(path, NULL, cx, botY);
    CGPathAddCurveToPoint(path, NULL, cx - w * 0.48, h * 0.62 + rect.origin.y,
                          cx - w * 0.48, rect.origin.y + h * 0.14,
                          cx, topY);
    CGPathAddCurveToPoint(path, NULL, cx + w * 0.48, rect.origin.y + h * 0.14,
                          cx + w * 0.48, h * 0.62 + rect.origin.y,
                          cx, botY);
    CGPathCloseSubpath(path);
    CGContextAddPath(ctx, path);
    CGContextFillPath(ctx);
    CGContextAddPath(ctx, path);
    CGContextStrokePath(ctx);
    CGPathRelease(path);
}

- (void)drawRect:(CGRect)rect {
    if (_stampStyle == CBStampNone || _stampStyle == CBStampEraser) return;
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    UIColor *fillCol = [CBStampView colorForStyle:_stampStyle];
    UIColor *strokeCol = [fillCol colorWithAlphaComponent:0.88];
    CGContextSetFillColorWithColor(ctx, fillCol.CGColor);
    CGContextSetStrokeColorWithColor(ctx, strokeCol.CGColor);
    CGContextSetLineWidth(ctx, 2.5);

    CGRect inset = CGRectInset(rect, rect.size.width * 0.08, rect.size.height * 0.08);
    if (_stampStyle == CBStampRedStar || _stampStyle == CBStampGoldStar) {
        [self drawStarInRect:inset ctx:ctx];
    } else if (_stampStyle == CBStampBlueHeart) {
        [self drawHeartInRect:inset ctx:ctx];
    } else {
        CGFloat d = MIN(inset.size.width, inset.size.height);
        CGRect circle = CGRectMake(CGRectGetMidX(inset) - d / 2.0, CGRectGetMidY(inset) - d / 2.0, d, d);
        CGContextFillEllipseInRect(ctx, circle);
        CGContextStrokeEllipseInRect(ctx, circle);
    }
}

@end
