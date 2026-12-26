#import "KCColorViewController.h"
#import "KCColorCanvasView.h"
#import "KCProgress.h"
#import "KCTraceViewController.h"
#import "TimeLimitManager.h"

@interface KCColorViewController ()
@property (nonatomic, strong) KCPageInfo *page;
@property (nonatomic, strong) KCColorCanvasView *canvas;
@property (nonatomic, strong) UIScrollView *palette;
@property (nonatomic, strong) UIView *bottomBar;
@property (nonatomic, strong) UILabel *titleLbl;
@property (nonatomic, strong) UIButton *homeBtn;
@property (nonatomic, strong) UIButton *prevBtn;
@property (nonatomic, strong) UIButton *nextBtn;
@property (nonatomic, strong) UIButton *fillBtn;
@property (nonatomic, strong) UIButton *brushBtn;
@property (nonatomic, copy) NSArray *colors;
@property (nonatomic, copy) NSArray *themePages;
@property (nonatomic, assign) NSInteger pageIndex;
@end

@implementation KCColorViewController

- (instancetype)initWithPage:(KCPageInfo *)page {
    self = [super init];
    if (self) self.page = page;
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.11 green:0.23 blue:0.37 alpha:1];
    self.colors = @[
        [UIColor colorWithRed:0.93 green:0.26 blue:0.27 alpha:1],
        [UIColor colorWithRed:0.98 green:0.57 blue:0.24 alpha:1],
        [UIColor colorWithRed:0.99 green:0.85 blue:0.21 alpha:1],
        [UIColor colorWithRed:0.30 green:0.79 blue:0.41 alpha:1],
        [UIColor colorWithRed:0.20 green:0.60 blue:0.86 alpha:1],
        [UIColor colorWithRed:0.48 green:0.34 blue:0.76 alpha:1],
        [UIColor colorWithRed:0.95 green:0.55 blue:0.75 alpha:1],
        [UIColor colorWithRed:0.45 green:0.30 blue:0.18 alpha:1],
        [UIColor grayColor],
        [UIColor colorWithWhite:0.95 alpha:1]
    ];

    NSArray *all = [KCPageCatalog rewardPagesForTheme:[KCProgress shared].theme];
    self.themePages = all ?: @[];
    self.pageIndex = 0;
    for (NSInteger i = 0; i < (NSInteger)self.themePages.count; i++) {
        KCPageInfo *p = self.themePages[i];
        if ([p.assetName isEqualToString:self.page.assetName] ||
            (p.letterIndex == self.page.letterIndex && [p.pageId isEqualToString:self.page.pageId])) {
            self.pageIndex = i;
            break;
        }
    }

    CGFloat W = self.view.bounds.size.width;
    CGFloat H = self.view.bounds.size.height;
    CGFloat topH = 48;
    CGFloat bottomH = 118;

    // Top: Home only
    self.homeBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.homeBtn setTitle:@"⌂ Home" forState:UIControlStateNormal];
    [self.homeBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.homeBtn.titleLabel.font = [UIFont boldSystemFontOfSize:20];
    self.homeBtn.frame = CGRectMake(12, 10, 110, 36);
    [self.homeBtn addTarget:self action:@selector(goHome) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.homeBtn];

    self.titleLbl = [[UILabel alloc] initWithFrame:CGRectMake(120, 10, W - 132, 36)];
    self.titleLbl.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.titleLbl.textColor = [UIColor colorWithWhite:1 alpha:0.92];
    self.titleLbl.font = [UIFont boldSystemFontOfSize:17];
    self.titleLbl.textAlignment = NSTextAlignmentRight;
    self.titleLbl.adjustsFontSizeToFitWidth = YES;
    self.titleLbl.text = self.page.title;
    [self.view addSubview:self.titleLbl];

    // Canvas with side ← →
    CGFloat sideNav = 52;
    CGFloat canvasTop = topH + 4;
    CGFloat canvasH = H - canvasTop - bottomH - 8;
    CGFloat canvasW = MIN(W - sideNav * 2 - 8, canvasH * 0.78f);
    CGFloat canvasX = (W - canvasW) / 2.0f;

    self.prevBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    self.prevBtn.frame = CGRectMake(4, canvasTop + canvasH / 2 - 28, sideNav - 4, 56);
    self.prevBtn.backgroundColor = [UIColor colorWithWhite:1 alpha:0.18];
    self.prevBtn.layer.cornerRadius = 12;
    [self.prevBtn setTitle:@"←" forState:UIControlStateNormal];
    [self.prevBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.prevBtn.titleLabel.font = [UIFont boldSystemFontOfSize:32];
    [self.prevBtn addTarget:self action:@selector(prevPage) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.prevBtn];

    self.nextBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    self.nextBtn.frame = CGRectMake(W - sideNav, canvasTop + canvasH / 2 - 28, sideNav - 4, 56);
    self.nextBtn.backgroundColor = [UIColor colorWithWhite:1 alpha:0.18];
    self.nextBtn.layer.cornerRadius = 12;
    [self.nextBtn setTitle:@"→" forState:UIControlStateNormal];
    [self.nextBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.nextBtn.titleLabel.font = [UIFont boldSystemFontOfSize:32];
    [self.nextBtn addTarget:self action:@selector(nextPage) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.nextBtn];

    self.canvas = [[KCColorCanvasView alloc] initWithFrame:CGRectMake(canvasX, canvasTop, canvasW, canvasH)];
    self.canvas.layer.cornerRadius = 8;
    self.canvas.clipsToBounds = YES;
    [self.view addSubview:self.canvas];
    [self.canvas loadLineArtNamed:self.page.assetName];

    // Bottom bar: tools + swatches
    self.bottomBar = [[UIView alloc] initWithFrame:CGRectMake(0, H - bottomH, W, bottomH)];
    self.bottomBar.backgroundColor = [UIColor colorWithWhite:0 alpha:0.22];
    [self.view addSubview:self.bottomBar];

    CGFloat toolY = 8;
    CGFloat toolH = 44;
    NSArray *toolTitles = @[@"🪣", @"🖌", @"↩", @"✕", @"★"];
    SEL toolSels[] = {@selector(setFill), @selector(setBrush), @selector(doUndo), @selector(doClear), @selector(doDone)};
    NSInteger nTools = 5;
    CGFloat toolGap = 8;
    CGFloat toolW = 52;
    CGFloat toolsW = nTools * toolW + (nTools - 1) * toolGap;
    CGFloat toolX = (W - toolsW) / 2.0f;
    for (NSInteger i = 0; i < nTools; i++) {
        UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
        b.frame = CGRectMake(toolX + i * (toolW + toolGap), toolY, toolW, toolH);
        b.backgroundColor = [UIColor colorWithWhite:1 alpha:0.18];
        b.layer.cornerRadius = 12;
        [b setTitle:toolTitles[i] forState:UIControlStateNormal];
        b.titleLabel.font = [UIFont systemFontOfSize:24];
        [b setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [b addTarget:self action:toolSels[i] forControlEvents:UIControlEventTouchUpInside];
        [self.bottomBar addSubview:b];
        if (i == 0) self.fillBtn = b;
        if (i == 1) self.brushBtn = b;
    }
    [self highlightTool:self.fillBtn];

    self.palette = [[UIScrollView alloc] initWithFrame:CGRectMake(0, toolY + toolH + 8, W, 52)];
    self.palette.showsHorizontalScrollIndicator = NO;
    [self.bottomBar addSubview:self.palette];
    CGFloat x = 12;
    for (NSInteger i = 0; i < (NSInteger)self.colors.count; i++) {
        UIButton *sw = [UIButton buttonWithType:UIButtonTypeCustom];
        sw.frame = CGRectMake(x, 4, 44, 44);
        sw.backgroundColor = self.colors[i];
        sw.layer.cornerRadius = 22;
        sw.layer.borderWidth = (i == 0) ? 3 : 1;
        sw.layer.borderColor = [UIColor whiteColor].CGColor;
        sw.tag = i;
        [sw addTarget:self action:@selector(pickColor:) forControlEvents:UIControlEventTouchUpInside];
        [self.palette addSubview:sw];
        x += 52;
    }
    self.palette.contentSize = CGSizeMake(x + 8, 52);
    self.canvas.paintColor = self.colors[0];
    self.canvas.tool = KCColorToolFill;
}

- (void)highlightTool:(UIButton *)active {
    for (UIView *v in self.bottomBar.subviews) {
        if (![v isKindOfClass:[UIButton class]]) continue;
        UIButton *b = (UIButton *)v;
        if (b == self.fillBtn || b == self.brushBtn) {
            b.layer.borderWidth = (b == active) ? 3 : 0;
            b.layer.borderColor = [UIColor whiteColor].CGColor;
            b.backgroundColor = (b == active)
                ? [UIColor colorWithWhite:1 alpha:0.35]
                : [UIColor colorWithWhite:1 alpha:0.18];
        }
    }
}

- (void)pickColor:(UIButton *)sender {
    for (UIView *v in self.palette.subviews) {
        if ([v isKindOfClass:[UIButton class]]) ((UIButton *)v).layer.borderWidth = 1;
    }
    sender.layer.borderWidth = 3;
    self.canvas.paintColor = self.colors[sender.tag];
}

- (void)setFill {
    self.canvas.tool = KCColorToolFill;
    [self highlightTool:self.fillBtn];
}
- (void)setBrush {
    self.canvas.tool = KCColorToolBrush;
    [self highlightTool:self.brushBtn];
}
- (void)doUndo { [self.canvas undo]; }
- (void)doClear { [self.canvas clearColoring]; }

- (BOOL)canOpenPageAt:(NSInteger)idx {
    if (idx < 0 || idx >= (NSInteger)self.themePages.count) return NO;
    KCPageInfo *p = self.themePages[idx];
    return [[KCProgress shared] isLetterSheetUnlocked:p.letterIndex];
}

- (void)showPageAt:(NSInteger)idx {
    if (![self canOpenPageAt:idx]) return;
    self.pageIndex = idx;
    self.page = self.themePages[idx];
    self.titleLbl.text = self.page.title;
    [self.canvas loadLineArtNamed:self.page.assetName];
    self.canvas.tool = KCColorToolFill;
    [self highlightTool:self.fillBtn];
}

- (void)layoutColorChrome {
    CGFloat W = self.view.bounds.size.width;
    CGFloat H = self.view.bounds.size.height;
    if (W < 40 || H < 40) return;
    CGFloat topH = 48;
    CGFloat bottomH = 118;
    CGFloat sideNav = 52;
    self.homeBtn.frame = CGRectMake(12, 10, 110, 36);
    self.titleLbl.frame = CGRectMake(120, 10, W - 132, 36);
    CGFloat canvasTop = topH + 4;
    CGFloat canvasH = H - canvasTop - bottomH - 8;
    CGFloat canvasW = MIN(W - sideNav * 2 - 8, canvasH * 0.78f);
    CGFloat canvasX = (W - canvasW) / 2.0f;
    self.prevBtn.frame = CGRectMake(4, canvasTop + canvasH / 2 - 28, sideNav - 4, 56);
    self.nextBtn.frame = CGRectMake(W - sideNav, canvasTop + canvasH / 2 - 28, sideNav - 4, 56);
    self.canvas.frame = CGRectMake(canvasX, canvasTop, canvasW, canvasH);
    self.bottomBar.frame = CGRectMake(0, H - bottomH, W, bottomH);
    CGFloat toolY = 8;
    CGFloat toolH = 44;
    CGFloat toolGap = 8;
    CGFloat toolW = 52;
    NSInteger nTools = 5;
    CGFloat toolsW = nTools * toolW + (nTools - 1) * toolGap;
    CGFloat toolX = (W - toolsW) / 2.0f;
    NSInteger toolIdx = 0;
    for (UIView *v in self.bottomBar.subviews) {
        if (![v isKindOfClass:[UIButton class]]) continue;
        UIButton *b = (UIButton *)v;
        b.frame = CGRectMake(toolX + toolIdx * (toolW + toolGap), toolY, toolW, toolH);
        toolIdx += 1;
    }
    self.palette.frame = CGRectMake(0, toolY + toolH + 8, W, 52);
    [self.view bringSubviewToFront:self.bottomBar];
    [self.view bringSubviewToFront:self.prevBtn];
    [self.view bringSubviewToFront:self.nextBtn];
    [self.view bringSubviewToFront:self.homeBtn];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self layoutColorChrome];
}

- (void)openTraceForLetter:(NSInteger)letterIndex {
    if (letterIndex < 0 || letterIndex > 25) return;
    if (letterIndex > [KCProgress shared].unlockedLetter) return;
    UIViewController *presenter = self.presentingViewController;
    if ([presenter isKindOfClass:[KCTraceViewController class]]) {
        KCTraceViewController *trace = (KCTraceViewController *)presenter;
        [self dismissViewControllerAnimated:YES completion:^{
            [trace showLetterIndex:letterIndex];
        }];
        return;
    }
    KCTraceViewController *trace = [[KCTraceViewController alloc] initWithLetterIndex:letterIndex];
    [self dismissViewControllerAnimated:YES completion:^{
        [presenter presentViewController:trace animated:YES completion:nil];
    }];
}

- (void)prevPage {
    NSInteger prevLetter = self.page.letterIndex - 1;
    if (prevLetter < 0) return;
    NSInteger prevIdx = self.pageIndex - 1;
    if (prevIdx >= 0 && [self canOpenPageAt:prevIdx]) {
        KCPageInfo *p = self.themePages[prevIdx];
        if (p.letterIndex == prevLetter) { [self showPageAt:prevIdx]; return; }
    }
    [self openTraceForLetter:prevLetter];
}

- (void)nextPage {
    NSInteger nextLetter = self.page.letterIndex + 1;
    if (nextLetter > 25) return;
    NSInteger nextIdx = self.pageIndex + 1;
    if (nextIdx < (NSInteger)self.themePages.count && [self canOpenPageAt:nextIdx]) {
        KCPageInfo *p = self.themePages[nextIdx];
        if (p.letterIndex == nextLetter) { [self showPageAt:nextIdx]; return; }
    }
    [self openTraceForLetter:nextLetter];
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
    UIViewController *p = self.presentingViewController;
    while (p.presentingViewController) p = p.presentingViewController;
    [p dismissViewControllerAnimated:YES completion:nil];
}

- (void)doDone {
    [[KCProgress shared] addStar];
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Nice coloring!"
                                                                message:@"★ Star earned"
                                                         preferredStyle:UIAlertControllerStyleAlert];
    [ac addAction:[UIAlertAction actionWithTitle:@"Next →" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        NSInteger start = self.pageIndex;
        NSInteger letter = self.page.letterIndex;
        [self nextPage];
        if (self.pageIndex == start && self.page.letterIndex == letter && letter >= 25) {
            [self dismissViewControllerAnimated:YES completion:nil];
        }
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Home" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        [self goHome];
    }]];
    [self presentViewController:ac animated:YES completion:nil];
}

@end
