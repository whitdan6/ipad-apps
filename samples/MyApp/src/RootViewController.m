#import "RootViewController.h"
#import <math.h>

@interface SmileyView : UIView
@end

@implementation SmileyView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.opaque = NO;
        self.backgroundColor = [UIColor clearColor];
        self.contentMode = UIViewContentModeRedraw;
    }
    return self;
}

- (void)drawRect:(CGRect)rect {
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    if (!ctx) {
        return;
    }

    CGFloat side = MIN(CGRectGetWidth(self.bounds), CGRectGetHeight(self.bounds));
    CGFloat cx = CGRectGetMidX(self.bounds);
    CGFloat cy = CGRectGetMidY(self.bounds);
    CGFloat strokeWidth = MAX(4.0, side * 0.032);
    CGFloat radius = (side - strokeWidth * 2.0) * 0.5;
    if (radius <= 0.0) {
        return;
    }

    CGRect faceRect = CGRectMake(cx - radius, cy - radius, radius * 2.0, radius * 2.0);

    // Face fill
    CGContextSetFillColorWithColor(ctx, [UIColor colorWithRed:1.0 green:0.84 blue:0.18 alpha:1.0].CGColor);
    CGContextFillEllipseInRect(ctx, faceRect);

    // Subtle rosy cheeks
    CGFloat cheekR = radius * 0.14;
    CGFloat cheekX = radius * 0.52;
    CGFloat cheekY = radius * 0.18;
    CGContextSetFillColorWithColor(ctx, [UIColor colorWithRed:1.0 green:0.55 blue:0.42 alpha:0.35].CGColor);
    CGContextFillEllipseInRect(ctx, CGRectMake(cx - cheekX - cheekR, cy + cheekY - cheekR * 0.7, cheekR * 2.0, cheekR * 1.4));
    CGContextFillEllipseInRect(ctx, CGRectMake(cx + cheekX - cheekR, cy + cheekY - cheekR * 0.7, cheekR * 2.0, cheekR * 1.4));

    // Face outline
    CGContextSetStrokeColorWithColor(ctx, [UIColor colorWithRed:0.85 green:0.60 blue:0.05 alpha:1.0].CGColor);
    CGContextSetLineWidth(ctx, strokeWidth);
    CGContextStrokeEllipseInRect(ctx, faceRect);

    // Eyes
    CGFloat eyeR = radius * 0.105;
    CGFloat eyeX = radius * 0.34;
    CGFloat eyeY = radius * 0.24;
    CGContextSetFillColorWithColor(ctx, [UIColor colorWithRed:0.16 green:0.12 blue:0.08 alpha:1.0].CGColor);
    CGContextFillEllipseInRect(ctx, CGRectMake(cx - eyeX - eyeR, cy - eyeY - eyeR, eyeR * 2.0, eyeR * 2.0));
    CGContextFillEllipseInRect(ctx, CGRectMake(cx + eyeX - eyeR, cy - eyeY - eyeR, eyeR * 2.0, eyeR * 2.0));

    // Eye highlights
    CGFloat hiR = eyeR * 0.30;
    CGContextSetFillColorWithColor(ctx, [UIColor colorWithWhite:1.0 alpha:0.85].CGColor);
    CGContextFillEllipseInRect(ctx, CGRectMake(cx - eyeX - eyeR * 0.45, cy - eyeY - eyeR * 0.55, hiR * 2.0, hiR * 2.0));
    CGContextFillEllipseInRect(ctx, CGRectMake(cx + eyeX - eyeR * 0.45, cy - eyeY - eyeR * 0.55, hiR * 2.0, hiR * 2.0));

    // Smile arc
    CGFloat smileR = radius * 0.54;
    CGFloat startAngle = (CGFloat)(0.20 * M_PI);
    CGFloat endAngle = (CGFloat)(0.80 * M_PI);
    CGContextSetStrokeColorWithColor(ctx, [UIColor colorWithRed:0.16 green:0.12 blue:0.08 alpha:1.0].CGColor);
    CGContextSetLineWidth(ctx, MAX(4.0, radius * 0.11));
    CGContextSetLineCap(ctx, kCGLineCapRound);
    CGContextBeginPath(ctx);
    CGContextAddArc(ctx, cx, cy + radius * 0.02, smileR, startAngle, endAngle, 0);
    CGContextStrokePath(ctx);
}

@end

@interface RootViewController ()
@property (nonatomic, strong) SmileyView *smileyView;
@end

@implementation RootViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"My App";
    self.view.backgroundColor = [UIColor colorWithRed:0.08 green:0.09 blue:0.12 alpha:1.0];

    self.smileyView = [[SmileyView alloc] initWithFrame:CGRectZero];
    [self.view addSubview:self.smileyView];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGRect b = self.view.bounds;
    CGFloat side = MIN(CGRectGetWidth(b), CGRectGetHeight(b)) * 0.58;
    self.smileyView.frame = CGRectMake(floor((CGRectGetWidth(b) - side) * 0.5),
                                       floor((CGRectGetHeight(b) - side) * 0.5),
                                       side,
                                       side);
}

@end
