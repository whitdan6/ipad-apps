#import "KCPageChooserViewController.h"
#import "KCPageCatalog.h"
#import "KCProgress.h"
#import "KCColorViewController.h"
#import "KCTraceViewController.h"
#import "TimeLimitManager.h"

@interface KCPageChooserViewController ()
@property (nonatomic, strong) UIScrollView *scroll;
@property (nonatomic, strong) UILabel *titleLabel;
@end

@implementation KCPageChooserViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.11 green:0.23 blue:0.37 alpha:1];

    UIButton *back = [UIButton buttonWithType:UIButtonTypeSystem];
    [back setTitle:@"⌂ Home" forState:UIControlStateNormal];
    [back setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    back.titleLabel.font = [UIFont boldSystemFontOfSize:20];
    back.frame = CGRectMake(16, 16, 120, 36);
    [back addTarget:self action:@selector(goHome) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:back];

    self.titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 16, self.view.bounds.size.width, 36)];
    self.titleLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.titleLabel.textColor = [UIColor whiteColor];
    self.titleLabel.font = [UIFont boldSystemFontOfSize:22];
    self.titleLabel.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:self.titleLabel];

    self.scroll = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 60, self.view.bounds.size.width, self.view.bounds.size.height - 60)];
    self.scroll.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:self.scroll];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self buildGrid];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [TimeLimitManager sharedManager].isGameInProgress = NO;
    if ([TimeLimitManager sharedManager].shouldLockAppNow) {
        [self dismissViewControllerAnimated:NO completion:nil];
    }
}

- (void)goHome { [self dismissViewControllerAnimated:YES completion:nil]; }

- (void)buildGrid {
    for (UIView *v in [self.scroll.subviews copy]) [v removeFromSuperview];
    NSString *theme = [KCProgress shared].theme;
    NSArray *pages = [KCPageCatalog rewardPagesForTheme:theme];
    if ([theme isEqualToString:@"fairy"]) {
        self.titleLabel.text = @"Unicorn A–Z (trace to unlock · 1h)";
    } else if ([theme isEqualToString:@"equip"]) {
        self.titleLabel.text = @"Tractors A–Z (trace to unlock · 1h)";
    } else {
        self.titleLabel.text = @"Dino A–Z (trace to unlock · 1h)";
    }

    CGFloat W = self.view.bounds.size.width;
    CGFloat pad = 12;
    NSInteger cols = 3;
    CGFloat cellW = (W - pad * (cols + 1)) / (CGFloat)cols;
    CGFloat cellH = cellW * 1.25f;
    NSInteger i = 0;
    for (KCPageInfo *info in pages) {
        NSInteger col = i % cols;
        NSInteger row = i / cols;
        CGFloat x = pad + col * (cellW + pad);
        CGFloat y = pad + row * (cellH + pad);
        BOOL unlocked = [[KCProgress shared] isLetterSheetUnlocked:info.letterIndex];
        NSTimeInterval left = [[KCProgress shared] secondsRemainingForLetter:info.letterIndex];

        UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
        b.frame = CGRectMake(x, y, cellW, cellH);
        b.backgroundColor = [UIColor whiteColor];
        b.layer.cornerRadius = 12;
        b.clipsToBounds = YES;
        b.tag = i;
        b.enabled = YES;
        b.alpha = unlocked ? 1.0 : 0.55;

        UIImage *thumb = nil;
        NSString *path = [[NSBundle mainBundle] pathForResource:info.assetName ofType:@"png"];
        if (path) thumb = [UIImage imageWithContentsOfFile:path];
        UIImageView *iv = [[UIImageView alloc] initWithFrame:CGRectMake(6, 6, cellW - 12, cellH - 48)];
        iv.contentMode = UIViewContentModeScaleAspectFit;
        iv.image = thumb;
        iv.backgroundColor = [UIColor colorWithWhite:0.96 alpha:1];
        [b addSubview:iv];

        UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(4, cellH - 40, cellW - 8, 36)];
        lbl.numberOfLines = 2;
        lbl.textAlignment = NSTextAlignmentCenter;
        lbl.font = [UIFont boldSystemFontOfSize:12];
        if (unlocked) {
            NSInteger mins = (NSInteger)(left / 60.0);
            lbl.text = [NSString stringWithFormat:@"%@\n%ldm left", info.title, (long)MAX(1, mins)];
            lbl.textColor = [UIColor colorWithWhite:0.15 alpha:1];
        } else {
            lbl.text = [NSString stringWithFormat:@"🔒 %@\nTrace %@", info.letter, info.letter];
            lbl.textColor = [UIColor grayColor];
        }
        [b addSubview:lbl];

        [b addTarget:self action:@selector(openPage:) forControlEvents:UIControlEventTouchUpInside];
        [self.scroll addSubview:b];
        i++;
    }
    NSInteger rows = (pages.count + cols - 1) / cols;
    self.scroll.contentSize = CGSizeMake(W, pad + rows * (cellH + pad) + 40);
}

- (void)openPage:(UIButton *)sender {
    NSArray *pages = [KCPageCatalog rewardPagesForTheme:[KCProgress shared].theme];
    if (sender.tag < 0 || sender.tag >= (NSInteger)pages.count) return;
    KCPageInfo *info = pages[sender.tag];
    if (![[KCProgress shared] isLetterSheetUnlocked:info.letterIndex]) {
        KCTraceViewController *trace = [[KCTraceViewController alloc] initWithLetterIndex:info.letterIndex];
        [self presentViewController:trace animated:YES completion:nil];
        return;
    }
    KCColorViewController *vc = [[KCColorViewController alloc] initWithPage:info];
    [self presentViewController:vc animated:YES completion:nil];
}

@end
