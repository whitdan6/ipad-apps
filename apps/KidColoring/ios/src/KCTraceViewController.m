#import "KCTraceViewController.h"
#import "KCProgress.h"
#import "KCPageCatalog.h"
#import "KCLetterData.h"
#import "KCSpeechHelper.h"
#import "KCColorViewController.h"
#import "TimeLimitManager.h"
#import <QuartzCore/QuartzCore.h>

/*
 Trace 1.2.1 — restore pre-1.2.0 feel:
 - Progressive coverage along the guided stroke (not whole-screen swipe wins)
 - Clear blue guide + green start / red end
 - Kid-friendly tolerances that tighten with letter index
 - CAPITAL then lowercase; speech; fireworks; auto-open unique sheet

 Root cause of 1.2.0 break: prepareStroke ran in viewDidLoad before
 capitalBox/lowerBox were laid out (CGRectZero) so all guide points
 collapsed; layout redraw never rebuilt guides.
 */

@interface KCTraceViewController ()
@property (nonatomic, strong) UIView *board;
@property (nonatomic, strong) UIView *fxView;
@property (nonatomic, strong) UILabel *hint;
@property (nonatomic, strong) UILabel *capLabel;
@property (nonatomic, strong) UILabel *lowLabel;
@property (nonatomic, strong) UIButton *homeBtn;
@property (nonatomic, strong) UIButton *prevBtn;
@property (nonatomic, strong) UIButton *nextBtn;
@property (nonatomic, assign) NSInteger letterIndex;
@property (nonatomic, assign) NSInteger formIndex;   // 0 capital, 1 lowercase
@property (nonatomic, assign) NSInteger strokeIndex;
@property (nonatomic, strong) NSMutableArray *guidePts; // board coords
@property (nonatomic, strong) NSMutableArray *strokeProgress; // NSNumber 0/1 per guide pt
@property (nonatomic, strong) NSMutableArray *inkPts;
@property (nonatomic, strong) NSMutableArray *doneInk;
@property (nonatomic, assign) BOOL drawing;
@property (nonatomic, assign) CGFloat tolNorm; // fraction of box size
@property (nonatomic, assign) CGRect capitalBox;
@property (nonatomic, assign) CGRect lowerBox;
@property (nonatomic, assign) CGSize lastBoardSize;
@property (nonatomic, assign) BOOL lessonReady;
@property (nonatomic, assign) NSInteger initialLetterIndex;
@property (nonatomic, assign) BOOL hasInitialLetterIndex;
@end

@implementation KCTraceViewController

- (instancetype)initWithLetterIndex:(NSInteger)letterIndex {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _initialLetterIndex = MAX(0, MIN(25, letterIndex));
        _hasInitialLetterIndex = YES;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.11 green:0.23 blue:0.37 alpha:1];
    self.letterIndex = self.hasInitialLetterIndex
        ? self.initialLetterIndex
        : MIN([KCProgress shared].unlockedLetter, 25);
    self.doneInk = [NSMutableArray array];
    self.guidePts = [NSMutableArray array];
    self.strokeProgress = [NSMutableArray array];
    self.inkPts = [NSMutableArray array];

    self.homeBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.homeBtn setTitle:@"⌂ Home" forState:UIControlStateNormal];
    [self.homeBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.homeBtn.titleLabel.font = [UIFont boldSystemFontOfSize:20];
    self.homeBtn.frame = CGRectMake(12, 12, 100, 36);
    [self.homeBtn addTarget:self action:@selector(goHome) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.homeBtn];

    self.hint = [[UILabel alloc] initWithFrame:CGRectMake(110, 12, self.view.bounds.size.width - 124, 36)];
    self.hint.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.hint.textColor = [UIColor whiteColor];
    self.hint.font = [UIFont boldSystemFontOfSize:17];
    self.hint.adjustsFontSizeToFitWidth = YES;
    self.hint.textAlignment = NSTextAlignmentRight;
    [self.view addSubview:self.hint];

    CGFloat W = self.view.bounds.size.width;
    CGFloat H = self.view.bounds.size.height;
    CGFloat top = 56;
    CGFloat sideNav = 52;
    CGFloat boardW = MIN(W - sideNav * 2 - 8, H - top - 24);
    CGFloat boardH = boardW * 0.78f;
    CGFloat boardX = (W - boardW) / 2.0f;

    self.prevBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.prevBtn setTitle:@"←" forState:UIControlStateNormal];
    [self.prevBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.prevBtn.titleLabel.font = [UIFont boldSystemFontOfSize:32];
    self.prevBtn.backgroundColor = [UIColor colorWithWhite:1 alpha:0.18];
    self.prevBtn.layer.cornerRadius = 12;
    self.prevBtn.frame = CGRectMake(4, top + boardH / 2 - 28, sideNav - 4, 56);
    [self.prevBtn addTarget:self action:@selector(prevLetter) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.prevBtn];

    self.nextBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.nextBtn setTitle:@"→" forState:UIControlStateNormal];
    [self.nextBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.nextBtn.titleLabel.font = [UIFont boldSystemFontOfSize:32];
    self.nextBtn.backgroundColor = [UIColor colorWithWhite:1 alpha:0.18];
    self.nextBtn.layer.cornerRadius = 12;
    self.nextBtn.frame = CGRectMake(W - sideNav, top + boardH / 2 - 28, sideNav - 4, 56);
    [self.nextBtn addTarget:self action:@selector(nextLetter) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.nextBtn];

    self.board = [[UIView alloc] initWithFrame:CGRectMake(boardX, top, boardW, boardH)];
    self.board.backgroundColor = [UIColor whiteColor];
    self.board.layer.cornerRadius = 12;
    self.board.clipsToBounds = YES;
    self.board.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleRightMargin |
                                  UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.board.multipleTouchEnabled = NO;
    self.board.userInteractionEnabled = YES;
    [self.view addSubview:self.board];

    // Use touches on board for reliable tracking (gesture alone was flaky with layered dots)
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(onPan:)];
    pan.maximumNumberOfTouches = 1;
    [self.board addGestureRecognizer:pan];

    self.capLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    self.capLabel.textAlignment = NSTextAlignmentCenter;
    self.capLabel.font = [UIFont boldSystemFontOfSize:14];
    self.capLabel.textColor = [UIColor colorWithWhite:0.35 alpha:1];
    [self.board addSubview:self.capLabel];

    self.lowLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    self.lowLabel.textAlignment = NSTextAlignmentCenter;
    self.lowLabel.font = [UIFont boldSystemFontOfSize:14];
    self.lowLabel.textColor = [UIColor colorWithWhite:0.35 alpha:1];
    [self.board addSubview:self.lowLabel];

    self.fxView = [[UIView alloc] initWithFrame:self.view.bounds];
    self.fxView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.fxView.userInteractionEnabled = NO;
    self.fxView.hidden = YES;
    [self.view addSubview:self.fxView];

    self.hint.text = @"Loading letter…";
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [TimeLimitManager sharedManager].isGameInProgress = YES;
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [TimeLimitManager sharedManager].isGameInProgress = NO;
}

- (void)goHome {
    [[KCSpeechHelper shared] stop];
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)showLetterIndex:(NSInteger)letterIndex {
    NSInteger idx = MAX(0, MIN(25, letterIndex));
    if (idx > [KCProgress shared].unlockedLetter) return;
    self.letterIndex = idx;
    self.hasInitialLetterIndex = YES;
    self.initialLetterIndex = idx;
    if (self.lessonReady) [self resetLesson];
}

- (void)prevLetter {
    if (self.letterIndex > 0) { self.letterIndex -= 1; [self resetLesson]; }
}
- (void)nextLetter {
    if (self.letterIndex < [KCProgress shared].unlockedLetter && self.letterIndex < 25) {
        self.letterIndex += 1; [self resetLesson];
    }
}

- (void)layoutTraceChrome {
    CGFloat W = self.view.bounds.size.width;
    CGFloat H = self.view.bounds.size.height;
    if (W < 40 || H < 40) return;
    CGFloat top = 56;
    CGFloat sideNav = 52;
    self.homeBtn.frame = CGRectMake(12, 12, 100, 36);
    self.hint.frame = CGRectMake(110, 12, W - 124, 36);
    CGFloat boardW = MIN(W - sideNav * 2 - 8, H - top - 24);
    CGFloat boardH = boardW * 0.78f;
    CGFloat boardX = (W - boardW) / 2.0f;
    self.prevBtn.frame = CGRectMake(4, top + boardH / 2 - 28, sideNav - 4, 56);
    self.nextBtn.frame = CGRectMake(W - sideNav, top + boardH / 2 - 28, sideNav - 4, 56);
    self.board.frame = CGRectMake(boardX, top, boardW, boardH);
    [self.view bringSubviewToFront:self.prevBtn];
    [self.view bringSubviewToFront:self.nextBtn];
    [self.view bringSubviewToFront:self.homeBtn];
    if (self.fxView) [self.view bringSubviewToFront:self.fxView];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self layoutTraceChrome];
    CGFloat W = self.board.bounds.size.width;
    CGFloat H = self.board.bounds.size.height;
    if (W < 40 || H < 40) return;

    CGFloat mid = W * 0.5f;
    self.capitalBox = CGRectMake(W * 0.04f, H * 0.14f, mid - W * 0.08f, H * 0.78f);
    self.lowerBox = CGRectMake(mid + W * 0.04f, H * 0.14f, mid - W * 0.08f, H * 0.78f);
    self.capLabel.frame = CGRectMake(CGRectGetMinX(self.capitalBox), 4, CGRectGetWidth(self.capitalBox), 22);
    self.lowLabel.frame = CGRectMake(CGRectGetMinX(self.lowerBox), 4, CGRectGetWidth(self.lowerBox), 22);

    BOOL sizeChanged = !CGSizeEqualToSize(self.lastBoardSize, self.board.bounds.size);
    self.lastBoardSize = self.board.bounds.size;

    if (!self.lessonReady) {
        self.lessonReady = YES;
        [self resetLesson];
    } else if (sizeChanged && !self.drawing) {
        // Rebuild guides in new box coords without resetting progress
        [self prepareStrokeKeepInk:YES];
        [self redrawBoard];
    }
}

- (void)resetLesson {
    self.formIndex = 0;
    self.strokeIndex = 0;
    [self.doneInk removeAllObjects];
    KCLetterLesson *lesson = [KCLetterData lessonAtIndex:self.letterIndex];
    self.capLabel.text = [NSString stringWithFormat:@"Capital %@", lesson.letter];
    self.lowLabel.text = [NSString stringWithFormat:@"lowercase %@", [lesson.letter lowercaseString]];
    [self prepareStrokeKeepInk:NO];
    [self redrawBoard];
    NSString *creature = [KCPageCatalog creatureNameForTheme:[KCProgress shared].theme letterIndex:self.letterIndex];
    [[KCSpeechHelper shared] speakLetter:lesson.letter creatureName:creature];
}

- (KCLetterForm *)currentForm {
    KCLetterLesson *lesson = [KCLetterData lessonAtIndex:self.letterIndex];
    return self.formIndex == 0 ? lesson.capital : lesson.lowercase;
}

- (CGRect)boxForForm:(BOOL)capital {
    return capital ? self.capitalBox : self.lowerBox;
}

- (CGPoint)mapNorm:(CGPoint)n inBox:(CGRect)box {
    return CGPointMake(box.origin.x + n.x * box.size.width,
                       box.origin.y + n.y * box.size.height);
}

- (CGPoint)catmull:(CGPoint)p0 p1:(CGPoint)p1 p2:(CGPoint)p2 p3:(CGPoint)p3 t:(CGFloat)t {
    CGFloat t2 = t * t, t3 = t2 * t;
    CGFloat x = 0.5f * ((2 * p1.x) + (-p0.x + p2.x) * t +
                        (2 * p0.x - 5 * p1.x + 4 * p2.x - p3.x) * t2 +
                        (-p0.x + 3 * p1.x - 3 * p2.x + p3.x) * t3);
    CGFloat y = 0.5f * ((2 * p1.y) + (-p0.y + p2.y) * t +
                        (2 * p0.y - 5 * p1.y + 4 * p2.y - p3.y) * t2 +
                        (-p0.y + 3 * p1.y - 3 * p2.y + p3.y) * t3);
    return CGPointMake(x, y);
}

- (NSArray *)resampleStroke:(KCLetterStroke *)stroke inBox:(CGRect)box step:(CGFloat)stepNorm {
    NSArray *raw = stroke.points;
    if (raw.count == 0 || box.size.width < 1 || box.size.height < 1) return @[];
    // Single / double points (dots, short bars): linear map only
    if (raw.count <= 2) {
        NSMutableArray *out = [NSMutableArray array];
        CGPoint prevN = [raw[0] CGPointValue];
        [out addObject:[NSValue valueWithCGPoint:[self mapNorm:prevN inBox:box]]];
        for (NSUInteger i = 1; i < raw.count; i++) {
            CGPoint curN = [raw[i] CGPointValue];
            CGFloat dx = curN.x - prevN.x, dy = curN.y - prevN.y;
            CGFloat dist = sqrtf(dx * dx + dy * dy);
            int n = MAX(1, (int)(dist / stepNorm));
            for (int t = 1; t <= n; t++) {
                CGFloat u = (CGFloat)t / (CGFloat)n;
                CGPoint nn = CGPointMake(prevN.x + dx * u, prevN.y + dy * u);
                [out addObject:[NSValue valueWithCGPoint:[self mapNorm:nn inBox:box]]];
            }
            prevN = curN;
        }
        return out;
    }
    // Catmull–Rom through control points → smooth TRACE curves (not angled polylines)
    NSMutableArray *out = [NSMutableArray array];
    NSInteger n = (NSInteger)raw.count;
    for (NSInteger i = 0; i < n - 1; i++) {
        CGPoint p0 = [raw[MAX(i - 1, 0)] CGPointValue];
        CGPoint p1 = [raw[i] CGPointValue];
        CGPoint p2 = [raw[i + 1] CGPointValue];
        CGPoint p3 = [raw[MIN(i + 2, n - 1)] CGPointValue];
        CGFloat seg = MAX(0.0001f, hypotf(p2.x - p1.x, p2.y - p1.y));
        int steps = MAX(2, (int)(seg / stepNorm));
        NSInteger startT = (i == 0) ? 0 : 1;
        for (int s = startT; s <= steps; s++) {
            CGFloat t = (CGFloat)s / (CGFloat)steps;
            CGPoint nn = [self catmull:p0 p1:p1 p2:p2 p3:p3 t:t];
            [out addObject:[NSValue valueWithCGPoint:[self mapNorm:nn inBox:box]]];
        }
    }
    return out;
}

- (void)prepareStrokeKeepInk:(BOOL)keepInk {
    KCLetterForm *form = [self currentForm];
    if (!form || form.strokes.count == 0) return;
    if (self.strokeIndex >= (NSInteger)form.strokes.count) self.strokeIndex = 0;
    KCLetterStroke *stroke = form.strokes[self.strokeIndex];
    CGRect box = [self boxForForm:form.isCapital];
    if (box.size.width < 10 || box.size.height < 10) return;

    self.guidePts = [[self resampleStroke:stroke inBox:box step:0.03f] mutableCopy];
    self.strokeProgress = [NSMutableArray array];
    for (NSUInteger i = 0; i < self.guidePts.count; i++) [self.strokeProgress addObject:@0];
    if (!keepInk) self.inkPts = [NSMutableArray array];

    // Progressive difficulty like pre-1.2.0
    if (self.letterIndex < 3) self.tolNorm = 0.14f;
    else if (self.letterIndex < 8) self.tolNorm = 0.11f;
    else if (self.letterIndex < 16) self.tolNorm = 0.09f;
    else self.tolNorm = 0.07f;

    self.hint.text = [NSString stringWithFormat:@"%@ %@ · stroke %ld/%lu · green→red",
                      form.isCapital ? @"Capital" : @"lowercase",
                      form.glyph,
                      (long)(self.strokeIndex + 1),
                      (unsigned long)form.strokes.count];
}

- (CGFloat)pixelTol {
    CGRect box = [self boxForForm:[self currentForm].isCapital];
    return self.tolNorm * MAX(box.size.width, box.size.height);
}

- (CGFloat)dist:(CGPoint)a b:(CGPoint)b {
    CGFloat dx = a.x - b.x, dy = a.y - b.y;
    return sqrtf(dx * dx + dy * dy);
}

- (CGFloat)distToGuide:(CGPoint)p {
    CGFloat best = 1e9;
    for (NSUInteger i = 0; i + 1 < self.guidePts.count; i++) {
        CGPoint a = [self.guidePts[i] CGPointValue];
        CGPoint b = [self.guidePts[i + 1] CGPointValue];
        CGFloat dx = b.x - a.x, dy = b.y - a.y;
        CGFloat len2 = dx * dx + dy * dy;
        CGFloat t = len2 < 1e-6 ? 0 : ((p.x - a.x) * dx + (p.y - a.y) * dy) / len2;
        if (t < 0) t = 0; if (t > 1) t = 1;
        CGPoint proj = CGPointMake(a.x + t * dx, a.y + t * dy);
        CGFloat d = [self dist:p b:proj];
        if (d < best) best = d;
    }
    return best;
}

- (void)markCoverage:(CGPoint)p tol:(CGFloat)tol {
    for (NSUInteger i = 0; i < self.guidePts.count; i++) {
        if ([self dist:p b:[self.guidePts[i] CGPointValue]] <= tol) {
            self.strokeProgress[i] = @1;
        }
    }
}

- (CGFloat)coverage {
    if (self.strokeProgress.count == 0) return 0;
    NSInteger hit = 0;
    for (NSNumber *n in self.strokeProgress) if ([n integerValue]) hit++;
    return (CGFloat)hit / (CGFloat)self.strokeProgress.count;
}

- (CGFloat)pathLen:(NSArray *)pts {
    CGFloat s = 0;
    for (NSUInteger i = 1; i < pts.count; i++) {
        s += [self dist:[pts[i - 1] CGPointValue] b:[pts[i] CGPointValue]];
    }
    return s;
}

- (CGFloat)bboxDiag:(NSArray *)pts {
    if (pts.count == 0) return 0;
    CGFloat minX = 1e9, minY = 1e9, maxX = -1e9, maxY = -1e9;
    for (NSValue *v in pts) {
        CGPoint p = [v CGPointValue];
        if (p.x < minX) minX = p.x; if (p.y < minY) minY = p.y;
        if (p.x > maxX) maxX = p.x; if (p.y > maxY) maxY = p.y;
    }
    return sqrtf((maxX - minX) * (maxX - minX) + (maxY - minY) * (maxY - minY));
}

- (void)redrawBoard {
    NSArray *subs = [self.board.subviews copy];
    for (UIView *v in subs) {
        if (v != self.capLabel && v != self.lowLabel) [v removeFromSuperview];
    }
    for (CALayer *layer in [self.board.layer.sublayers copy]) {
        if ([layer isKindOfClass:[CAShapeLayer class]]) [layer removeFromSuperlayer];
    }

    // Divider
    CAShapeLayer *div = [CAShapeLayer layer];
    UIBezierPath *dp = [UIBezierPath bezierPath];
    CGFloat mid = self.board.bounds.size.width * 0.5f;
    [dp moveToPoint:CGPointMake(mid, 30)];
    [dp addLineToPoint:CGPointMake(mid, self.board.bounds.size.height - 10)];
    div.path = dp.CGPath;
    div.strokeColor = [UIColor colorWithWhite:0.85 alpha:1].CGColor;
    div.lineWidth = 2;
    div.lineDashPattern = @[ @6, @4 ];
    [self.board.layer addSublayer:div];

    KCLetterLesson *lesson = [KCLetterData lessonAtIndex:self.letterIndex];
    void (^drawFaint)(KCLetterForm *, CGRect) = ^(KCLetterForm *form, CGRect box) {
        for (KCLetterStroke *st in form.strokes) {
            NSArray *pts = [self resampleStroke:st inBox:box step:0.04f];
            [self strokePath:pts color:[UIColor colorWithRed:0.78 green:0.84 blue:0.90 alpha:1] width:18];
        }
    };
    drawFaint(lesson.capital, self.capitalBox);
    drawFaint(lesson.lowercase, self.lowerBox);

    // Active guide (bright)
    [self strokePath:self.guidePts color:[UIColor colorWithRed:0.49 green:0.71 blue:1.0 alpha:1] width:20];

    // Start / end for active stroke
    if (self.guidePts.count) {
        CGPoint s = [self.guidePts.firstObject CGPointValue];
        CGPoint e = [self.guidePts.lastObject CGPointValue];
        UIView *sg = [[UIView alloc] initWithFrame:CGRectMake(s.x - 14, s.y - 14, 28, 28)];
        sg.backgroundColor = [UIColor colorWithRed:0.16 green:0.62 blue:0.56 alpha:1];
        sg.layer.cornerRadius = 14;
        sg.userInteractionEnabled = NO;
        [self.board addSubview:sg];
        UILabel *num = [[UILabel alloc] initWithFrame:sg.bounds];
        num.text = [NSString stringWithFormat:@"%ld", (long)(self.strokeIndex + 1)];
        num.textAlignment = NSTextAlignmentCenter;
        num.font = [UIFont boldSystemFontOfSize:13];
        num.textColor = [UIColor whiteColor];
        num.userInteractionEnabled = NO;
        [sg addSubview:num];

        UIView *eg = [[UIView alloc] initWithFrame:CGRectMake(e.x - 10, e.y - 10, 20, 20)];
        eg.backgroundColor = [UIColor colorWithRed:0.90 green:0.22 blue:0.27 alpha:1];
        eg.layer.cornerRadius = 10;
        eg.userInteractionEnabled = NO;
        [self.board addSubview:eg];
    }

    for (NSArray *ink in self.doneInk) {
        [self strokePath:ink color:[UIColor colorWithRed:0.11 green:0.21 blue:0.34 alpha:1] width:12];
    }
    if (self.inkPts.count) {
        [self strokePath:self.inkPts color:[UIColor colorWithRed:0.11 green:0.21 blue:0.34 alpha:1] width:12];
    }
}

- (void)strokePath:(NSArray *)pts color:(UIColor *)color width:(CGFloat)width {
    if (pts.count < 2) {
        if (pts.count == 1) {
            CGPoint p = [pts[0] CGPointValue];
            UIView *d = [[UIView alloc] initWithFrame:CGRectMake(p.x - 5, p.y - 5, 10, 10)];
            d.backgroundColor = color;
            d.layer.cornerRadius = 5;
            d.userInteractionEnabled = NO;
            [self.board addSubview:d];
        }
        return;
    }
    UIBezierPath *path = [UIBezierPath bezierPath];
    [path moveToPoint:[pts[0] CGPointValue]];
    for (NSUInteger i = 1; i < pts.count; i++) [path addLineToPoint:[pts[i] CGPointValue]];
    CAShapeLayer *sl = [CAShapeLayer layer];
    sl.path = path.CGPath;
    sl.strokeColor = color.CGColor;
    sl.fillColor = [UIColor clearColor].CGColor;
    sl.lineWidth = width;
    sl.lineCap = kCALineCapRound;
    sl.lineJoin = kCALineJoinRound;
    [self.board.layer addSublayer:sl];
}

- (void)onPan:(UIPanGestureRecognizer *)gr {
    if (!self.lessonReady || self.guidePts.count == 0) return;
    CGPoint viewPt = [gr locationInView:self.board];
    CGFloat tolPx = [self pixelTol];

    if (gr.state == UIGestureRecognizerStateBegan) {
        CGPoint start = [self.guidePts.firstObject CGPointValue];
        if ([self dist:viewPt b:start] > tolPx * 1.9f) {
            self.drawing = NO;
            self.hint.text = @"Start on the green dot";
            return;
        }
        self.drawing = YES;
        for (NSUInteger i = 0; i < self.strokeProgress.count; i++) self.strokeProgress[i] = @0;
        self.inkPts = [NSMutableArray arrayWithObject:[NSValue valueWithCGPoint:viewPt]];
        [self markCoverage:viewPt tol:tolPx];
        [self redrawBoard];
    } else if (gr.state == UIGestureRecognizerStateChanged && self.drawing) {
        [self.inkPts addObject:[NSValue valueWithCGPoint:viewPt]];
        [self markCoverage:viewPt tol:tolPx];
        // Live ink color: on-path dark, off-path pink hint (old feel)
        [self redrawBoard];
        CGFloat canvasDiag = sqrtf(self.board.bounds.size.width * self.board.bounds.size.width +
                                   self.board.bounds.size.height * self.board.bounds.size.height);
        if ([self bboxDiag:self.inkPts] > canvasDiag * 0.88f && [self coverage] < 0.55f) {
            self.drawing = NO;
            self.hint.text = @"Whoa — follow the path, not the whole screen";
            self.inkPts = [NSMutableArray array];
            for (NSUInteger i = 0; i < self.strokeProgress.count; i++) self.strokeProgress[i] = @0;
            [self redrawBoard];
        }
    } else if ((gr.state == UIGestureRecognizerStateEnded || gr.state == UIGestureRecognizerStateCancelled) && self.drawing) {
        self.drawing = NO;
        [self evaluateStroke];
    }
}

- (void)evaluateStroke {
    CGFloat tolPx = [self pixelTol];
    CGFloat cov = [self coverage];
    CGFloat plen = [self pathLen:self.inkPts];
    NSInteger offCount = 0;
    for (NSValue *iv in self.inkPts) {
        if ([self distToGuide:[iv CGPointValue]] > tolPx * 1.45f) offCount++;
    }
    CGFloat offFrac = self.inkPts.count ? (CGFloat)offCount / (CGFloat)self.inkPts.count : 1;
    CGFloat minPath = MAX(40.0f, [self pathLen:self.guidePts] * 0.35f);
    CGFloat needCover = (self.letterIndex < 3) ? 0.55f : (self.letterIndex < 8 ? 0.65f : 0.72f);
    CGFloat maxOff = (self.letterIndex < 3) ? 0.50f : (self.letterIndex < 8 ? 0.38f : 0.28f);
    BOOL isDot = self.guidePts.count <= 4;

    NSString *reason = nil;
    if (!isDot && plen < minPath) reason = @"Trace more of the path";
    else if (!isDot && offFrac > maxOff) reason = @"Stay closer to the path";
    else if (!isDot && cov < needCover) reason = [NSString stringWithFormat:@"Follow more (%d%% / %d%%)", (int)(cov * 100), (int)(needCover * 100)];
    else if (self.inkPts.count && [self dist:[self.inkPts.lastObject CGPointValue] b:[self.guidePts.lastObject CGPointValue]] > tolPx * 2.6f)
        reason = @"Finish at the red end";
    else if (isDot && self.inkPts.count && [self dist:[self.inkPts.lastObject CGPointValue] b:[self.guidePts.lastObject CGPointValue]] > tolPx * 2.2f)
        reason = @"Tap the green dot";

    if (reason) {
        self.hint.text = reason;
        self.inkPts = [NSMutableArray array];
        for (NSUInteger i = 0; i < self.strokeProgress.count; i++) self.strokeProgress[i] = @0;
        [self redrawBoard];
        return;
    }

    [self.doneInk addObject:[self.inkPts copy]];
    KCLetterForm *form = [self currentForm];
    if (self.strokeIndex + 1 < (NSInteger)form.strokes.count) {
        self.strokeIndex += 1;
        [self prepareStrokeKeepInk:NO];
        [self redrawBoard];
        self.hint.text = [NSString stringWithFormat:@"Nice! Next stroke %ld/%lu",
                          (long)(self.strokeIndex + 1), (unsigned long)form.strokes.count];
        [self burstAt:CGPointMake(self.board.center.x, self.board.frame.origin.y + 40) count:10];
        return;
    }
    if (self.formIndex == 0) {
        self.formIndex = 1;
        self.strokeIndex = 0;
        [self prepareStrokeKeepInk:NO];
        [self redrawBoard];
        self.hint.text = [NSString stringWithFormat:@"Capital done! Now lowercase %@", [self currentForm].glyph];
        [self burstAt:CGPointMake(CGRectGetMidX(self.capitalBox) + self.board.frame.origin.x,
                                  self.board.frame.origin.y + 60) count:14];
        return;
    }
    [self finishLetterSuccess];
}

- (void)burstAt:(CGPoint)p count:(NSInteger)count {
    self.fxView.hidden = NO;
    [self.view bringSubviewToFront:self.fxView];
    NSArray *colors = @[
        [UIColor colorWithRed:1 green:0.75 blue:0.2 alpha:1],
        [UIColor colorWithRed:1 green:0.35 blue:0.4 alpha:1],
        [UIColor colorWithRed:0.3 green:0.85 blue:0.5 alpha:1],
        [UIColor colorWithRed:0.4 green:0.7 blue:1 alpha:1],
        [UIColor colorWithRed:0.9 green:0.5 blue:1 alpha:1]
    ];
    for (NSInteger i = 0; i < count; i++) {
        UIView *star = [[UIView alloc] initWithFrame:CGRectMake(p.x - 5, p.y - 5, 10, 10)];
        star.backgroundColor = colors[i % colors.count];
        star.layer.cornerRadius = 2;
        [self.fxView addSubview:star];
        CGFloat angle = (CGFloat)i / (CGFloat)count * (CGFloat)M_PI * 2.0f;
        CGFloat dist = 40 + (i % 5) * 18;
        [UIView animateWithDuration:0.7 delay:0 options:UIViewAnimationOptionCurveEaseOut animations:^{
            star.center = CGPointMake(p.x + cosf(angle) * dist, p.y + sinf(angle) * dist);
            star.alpha = 0;
            star.transform = CGAffineTransformMakeScale(0.3, 0.3);
        } completion:^(BOOL finished) {
            [star removeFromSuperview];
            if (self.fxView.subviews.count == 0) self.fxView.hidden = YES;
        }];
    }
}

- (void)finishLetterSuccess {
    KCProgress *p = [KCProgress shared];
    [p addStar];
    [p markLetterTraced:self.letterIndex];

    KCPageInfo *page = [KCPageCatalog pageForTheme:p.theme letterIndex:self.letterIndex];
    KCLetterLesson *lesson = [KCLetterData lessonAtIndex:self.letterIndex];
    [[KCSpeechHelper shared] speakLetter:lesson.letter creatureName:page.creatureName ?: @""];

    CGPoint mid = CGPointMake(CGRectGetMidX(self.view.bounds), CGRectGetMidY(self.view.bounds) - 40);
    [self burstAt:mid count:28];

    KCColorViewController *color = [[KCColorViewController alloc] initWithPage:page];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.55 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        // Keep Trace under the coloring sheet so → can return here and open the next letter.
        if (self.presentedViewController) return;
        [self presentViewController:color animated:YES completion:nil];
    });
}

@end
