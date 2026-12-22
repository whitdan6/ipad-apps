#import "KCHomeViewController.h"
#import "KCProgress.h"
#import "KCPageCatalog.h"
#import "KCPageChooserViewController.h"
#import "KCMazeViewController.h"
#import "KCTraceViewController.h"
#import "TimeLimitManager.h"
#import "KCParentTimeSettingsViewController.h"

@interface KCHomeViewController ()
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *subLabel;
@property (nonatomic, strong) UILabel *timeBadgeLabel;
@property (nonatomic, strong) UIButton *parentBtn;
@property (nonatomic, strong) UIView *lockOverlay;
@property (nonatomic, strong) UIButton *traceBtn;
@property (nonatomic, strong) UIButton *mazeBtn;
@property (nonatomic, strong) UIButton *colorBtn;
@property (nonatomic, strong) UIButton *dinoThemeBtn;
@property (nonatomic, strong) UIButton *fairyThemeBtn;
@property (nonatomic, strong) UIButton *equipThemeBtn;
@property (nonatomic, assign) BOOL built;
@end

@implementation KCHomeViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.11 green:0.23 blue:0.37 alpha:1];
    [self buildOnce];
    [self refreshLabels];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(updateTimeUI) name:TimeLimitDidUpdateNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(updateTimeUI) name:TimeLimitDidExpireNotification object:nil];
    [self updateTimeUI];
    [[TimeLimitManager sharedManager] startTicking];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self refreshLabels];
    [self updateTimeUI];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [TimeLimitManager sharedManager].isGameInProgress = NO;
    [self updateTimeUI];
}

#pragma mark - Drawn icons (iOS 9-safe — 🦖/🦄 missing or blank on 9.3.5)

- (UIImage *)iconDinoSize:(CGFloat)s {
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(s, s), NO, 0);
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    [[UIColor colorWithRed:0.22 green:0.62 blue:0.38 alpha:1] setFill];
    [[UIColor colorWithWhite:0.12 alpha:1] setStroke];
    CGContextSetLineWidth(ctx, 2.0);
    // body
    UIBezierPath *body = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(s*0.18, s*0.38, s*0.55, s*0.38)];
    [body fill]; [body stroke];
    // head
    UIBezierPath *head = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(s*0.55, s*0.22, s*0.32, s*0.28)];
    [head fill]; [head stroke];
    // tail
    UIBezierPath *tail = [UIBezierPath bezierPath];
    [tail moveToPoint:CGPointMake(s*0.22, s*0.55)];
    [tail addLineToPoint:CGPointMake(s*0.05, s*0.42)];
    [tail addLineToPoint:CGPointMake(s*0.22, s*0.68)];
    [tail closePath]; [tail fill]; [tail stroke];
    // legs
    [[UIColor colorWithRed:0.18 green:0.50 blue:0.30 alpha:1] setFill];
    UIRectFill(CGRectMake(s*0.30, s*0.70, s*0.10, s*0.18));
    UIRectFill(CGRectMake(s*0.48, s*0.70, s*0.10, s*0.18));
    // eye
    [[UIColor whiteColor] setFill];
    UIBezierPath *eye = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(s*0.72, s*0.30, s*0.08, s*0.08)];
    [eye fill];
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return img;
}

- (UIImage *)iconUnicornSize:(CGFloat)s {
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(s, s), NO, 0);
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGContextSetLineWidth(ctx, 2.0);
    [[UIColor colorWithWhite:0.12 alpha:1] setStroke];
    // body
    [[UIColor colorWithRed:0.95 green:0.88 blue:0.98 alpha:1] setFill];
    UIBezierPath *body = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(s*0.18, s*0.40, s*0.52, s*0.36)];
    [body fill]; [body stroke];
    // head
    UIBezierPath *head = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(s*0.55, s*0.22, s*0.28, s*0.26)];
    [head fill]; [head stroke];
    // horn
    [[UIColor colorWithRed:1.0 green:0.82 blue:0.25 alpha:1] setFill];
    UIBezierPath *horn = [UIBezierPath bezierPath];
    [horn moveToPoint:CGPointMake(s*0.70, s*0.24)];
    [horn addLineToPoint:CGPointMake(s*0.78, s*0.04)];
    [horn addLineToPoint:CGPointMake(s*0.82, s*0.26)];
    [horn closePath]; [horn fill]; [horn stroke];
    // mane
    [[UIColor colorWithRed:0.75 green:0.55 blue:0.95 alpha:1] setFill];
    UIBezierPath *mane = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(s*0.48, s*0.18, s*0.18, s*0.30)];
    [mane fill];
    // legs
    [[UIColor colorWithRed:0.90 green:0.82 blue:0.94 alpha:1] setFill];
    UIRectFill(CGRectMake(s*0.28, s*0.70, s*0.09, s*0.18));
    UIRectFill(CGRectMake(s*0.48, s*0.70, s*0.09, s*0.18));
    // eye
    [[UIColor colorWithWhite:0.15 alpha:1] setFill];
    UIBezierPath *eye = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(s*0.70, s*0.30, s*0.06, s*0.06)];
    [eye fill];
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return img;
}

- (UIImage *)iconTractorSize:(CGFloat)s {
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(s, s), NO, 0);
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGContextSetLineWidth(ctx, 2.0);
    [[UIColor colorWithWhite:0.12 alpha:1] setStroke];
    // body
    [[UIColor colorWithRed:0.90 green:0.25 blue:0.20 alpha:1] setFill];
    UIBezierPath *body = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(s*0.22, s*0.32, s*0.50, s*0.30) cornerRadius:4];
    [body fill]; [body stroke];
    // cabin
    [[UIColor colorWithRed:0.55 green:0.80 blue:0.95 alpha:1] setFill];
    UIBezierPath *cab = [UIBezierPath bezierPathWithRect:CGRectMake(s*0.48, s*0.18, s*0.22, s*0.18)];
    [cab fill]; [cab stroke];
    // big rear wheel
    [[UIColor colorWithWhite:0.2 alpha:1] setFill];
    UIBezierPath *w1 = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(s*0.18, s*0.52, s*0.30, s*0.30)];
    [w1 fill]; [w1 stroke];
    [[UIColor colorWithWhite:0.85 alpha:1] setFill];
    UIBezierPath *w1i = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(s*0.26, s*0.60, s*0.14, s*0.14)];
    [w1i fill];
    // front wheel
    [[UIColor colorWithWhite:0.2 alpha:1] setFill];
    UIBezierPath *w2 = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(s*0.58, s*0.58, s*0.20, s*0.20)];
    [w2 fill]; [w2 stroke];
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return img;
}

- (UIButton *)bigButtonTitle:(NSString *)title emoji:(NSString *)emoji color:(UIColor *)color action:(SEL)action {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
    b.backgroundColor = color;
    b.layer.cornerRadius = 18;
    b.clipsToBounds = YES;
    [b addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    UILabel *ico = [[UILabel alloc] initWithFrame:CGRectZero];
    ico.text = emoji;
    ico.textAlignment = NSTextAlignmentCenter;
    ico.font = [UIFont systemFontOfSize:54];
    ico.tag = 1;
    [b addSubview:ico];
    UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectZero];
    lbl.text = title;
    lbl.textAlignment = NSTextAlignmentCenter;
    lbl.font = [UIFont boldSystemFontOfSize:22];
    lbl.textColor = [UIColor colorWithWhite:0.12 alpha:1];
    lbl.tag = 2;
    [b addSubview:lbl];
    return b;
}

- (UIButton *)themeIconButtonImage:(UIImage *)image tag:(NSInteger)tag {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
    b.tag = tag;
    b.layer.cornerRadius = 16;
    b.clipsToBounds = YES;
    b.layer.borderWidth = 3.0;
    b.adjustsImageWhenHighlighted = NO;
    [b setImage:image forState:UIControlStateNormal];
    b.imageView.contentMode = UIViewContentModeScaleAspectFit;
    // Keep image inset so all three icons read clearly
    b.imageEdgeInsets = UIEdgeInsetsMake(6, 10, 6, 10);
    [b addTarget:self action:@selector(pickTheme:) forControlEvents:UIControlEventTouchUpInside];
    return b;
}

- (void)buildOnce {
    if (self.built) return;
    self.built = YES;
    self.titleLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    self.titleLabel.text = @"Kids Studio";
    self.titleLabel.textColor = [UIColor whiteColor];
    self.titleLabel.font = [UIFont boldSystemFontOfSize:36];
    self.titleLabel.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:self.titleLabel];

    self.subLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    self.subLabel.textColor = [UIColor colorWithWhite:1 alpha:0.85];
    self.subLabel.font = [UIFont systemFontOfSize:16];
    self.subLabel.textAlignment = NSTextAlignmentCenter;
    self.subLabel.numberOfLines = 2;
    [self.view addSubview:self.subLabel];

    // Main buttons: use iOS 9-safe emoji only
    self.traceBtn = [self bigButtonTitle:@"Trace" emoji:@"✏️" color:[UIColor colorWithRed:1.0 green:0.85 blue:0.45 alpha:1] action:@selector(goTrace)];
    self.mazeBtn = [self bigButtonTitle:@"Mazes" emoji:@"🐉" color:[UIColor colorWithRed:0.56 green:0.88 blue:0.94 alpha:1] action:@selector(goMaze)];
    self.colorBtn = [self bigButtonTitle:@"Color" emoji:@"🎨" color:[UIColor colorWithRed:0.95 green:0.65 blue:0.80 alpha:1] action:@selector(goColor)];
    [self.view addSubview:self.traceBtn];
    [self.view addSubview:self.mazeBtn];
    [self.view addSubview:self.colorBtn];

    // Theme bar: drawn icons — always visible on iOS 9.3.5 (🦖 blank there)
    CGFloat ico = 72;
    self.dinoThemeBtn = [self themeIconButtonImage:[self iconDinoSize:ico] tag:1];
    self.fairyThemeBtn = [self themeIconButtonImage:[self iconUnicornSize:ico] tag:2];
    self.equipThemeBtn = [self themeIconButtonImage:[self iconTractorSize:ico] tag:3];
    [self.view addSubview:self.dinoThemeBtn];
    [self.view addSubview:self.fairyThemeBtn];
    [self.view addSubview:self.equipThemeBtn];

    // Time limit badge & Parent button
    self.timeBadgeLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    self.timeBadgeLabel.backgroundColor = [UIColor colorWithRed:0.10 green:0.52 blue:0.34 alpha:1.0];
    self.timeBadgeLabel.textColor = [UIColor whiteColor];
    self.timeBadgeLabel.font = [UIFont boldSystemFontOfSize:13];
    self.timeBadgeLabel.textAlignment = NSTextAlignmentCenter;
    self.timeBadgeLabel.layer.cornerRadius = 15;
    self.timeBadgeLabel.layer.masksToBounds = YES;
    [self.view addSubview:self.timeBadgeLabel];

    self.parentBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    self.parentBtn.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.18];
    [self.parentBtn setTitle:@"Parent" forState:UIControlStateNormal];
    [self.parentBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.parentBtn.titleLabel.font = [UIFont boldSystemFontOfSize:13];
    self.parentBtn.layer.cornerRadius = 15;
    [self.parentBtn addTarget:self action:@selector(parentTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.parentBtn];

    [self buildLockOverlay];
}

- (void)buildLockOverlay {
    self.lockOverlay = [[UIView alloc] initWithFrame:self.view.bounds];
    self.lockOverlay.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.lockOverlay.backgroundColor = [UIColor colorWithRed:0.09 green:0.16 blue:0.28 alpha:0.97];
    self.lockOverlay.hidden = YES;
    [self.view addSubview:self.lockOverlay];

    UILabel *icon = [[UILabel alloc] initWithFrame:CGRectMake(0, 220, self.view.bounds.size.width, 90)];
    icon.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    icon.text = @"⏰";
    icon.font = [UIFont systemFontOfSize:72];
    icon.textAlignment = NSTextAlignmentCenter;
    [self.lockOverlay addSubview:icon];

    UILabel *msg = [[UILabel alloc] initWithFrame:CGRectMake(40, 320, self.view.bounds.size.width - 80, 100)];
    msg.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    msg.text = @"Great job creating today!\nYour daily time limit is up.";
    msg.font = [UIFont boldSystemFontOfSize:26];
    msg.textColor = [UIColor whiteColor];
    msg.textAlignment = NSTextAlignmentCenter;
    msg.numberOfLines = 2;
    [self.lockOverlay addSubview:msg];

    UIButton *unlockBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    unlockBtn.frame = CGRectMake((self.view.bounds.size.width - 240) * 0.5, 450, 240, 56);
    unlockBtn.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleRightMargin;
    unlockBtn.backgroundColor = [UIColor colorWithRed:0.20 green:0.60 blue:0.36 alpha:1.0];
    [unlockBtn setTitle:@"Parent Unlock" forState:UIControlStateNormal];
    [unlockBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    unlockBtn.titleLabel.font = [UIFont boldSystemFontOfSize:20];
    unlockBtn.layer.cornerRadius = 12;
    [unlockBtn addTarget:self action:@selector(parentTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.lockOverlay addSubview:unlockBtn];
}

- (void)updateTimeUI {
    TimeLimitManager *tm = [TimeLimitManager sharedManager];
    self.timeBadgeLabel.text = [tm formattedRemainingTime];
    if (tm.isTimeExpired) {
        self.timeBadgeLabel.backgroundColor = [UIColor colorWithRed:0.82 green:0.25 blue:0.25 alpha:1.0];
    } else if (tm.remainingSecondsToday <= 300) {
        self.timeBadgeLabel.backgroundColor = [UIColor colorWithRed:0.88 green:0.55 blue:0.12 alpha:1.0];
    } else {
        self.timeBadgeLabel.backgroundColor = [UIColor colorWithRed:0.10 green:0.52 blue:0.34 alpha:1.0];
    }
    BOOL locked = [tm shouldLockAppNow];
    self.lockOverlay.hidden = !locked;
    if (locked) [self.view bringSubviewToFront:self.lockOverlay];
}

- (void)parentTapped {
    NSString *hint = [[TimeLimitManager sharedManager] hasCustomParentPIN] ? @"Enter Parent PIN:" : @"Enter Parent PIN (default: 1234):";
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Parent Access"
                                                               message:hint
                                                        preferredStyle:UIAlertControllerStyleAlert];
    [ac addTextFieldWithConfigurationHandler:^(UITextField *tf) {
        tf.keyboardType = UIKeyboardTypeNumberPad;
        tf.secureTextEntry = YES;
        tf.placeholder = @"PIN";
    }];
    [ac addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Unlock" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        NSString *pin = ac.textFields.firstObject.text ?: @"";
        if ([[TimeLimitManager sharedManager] verifyParentPIN:pin]) {
            KCParentTimeSettingsViewController *pvc = [[KCParentTimeSettingsViewController alloc] init];
            __weak typeof(self) weakSelf = self;
            pvc.onSettingsChanged = ^{
                [weakSelf updateTimeUI];
            };
            [self presentViewController:pvc animated:YES completion:nil];
        } else {
            UIAlertController *bad = [UIAlertController alertControllerWithTitle:@"Incorrect PIN" message:nil preferredStyle:UIAlertControllerStyleAlert];
            [bad addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
            [self presentViewController:bad animated:YES completion:nil];
        }
    }]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (NSString *)themeKey {
    return [KCProgress shared].theme ?: @"dino";
}

- (void)refreshLabels {
    KCProgress *p = [KCProgress shared];
    NSString *theme = [self themeKey];
    NSInteger open = 0;
    for (NSInteger i = 0; i < 26; i++) if ([p isLetterSheetUnlocked:i]) open++;
    NSString *themeWord = @"Dinos";
    if ([theme isEqualToString:@"fairy"]) themeWord = @"Unicorns";
    else if ([theme isEqualToString:@"equip"]) themeWord = @"Tractors";
    self.subLabel.text = [NSString stringWithFormat:@"★ %ld   %@ · %ld open now\n78 unique A–Z pages · 1h unlock",
                          (long)p.stars, themeWord, (long)open];
    [(UILabel *)[self.traceBtn viewWithTag:1] setText:@"✏️"];
    [(UILabel *)[self.mazeBtn viewWithTag:1] setText:[theme isEqualToString:@"equip"] ? @"🚧" : @"🐉"];
    [(UILabel *)[self.colorBtn viewWithTag:1] setText:@"🎨"];
    [self refreshThemeIcons];
}

- (void)refreshThemeIcons {
    NSString *theme = [self themeKey];
    UIColor *idle = [UIColor colorWithWhite:1 alpha:0.18];
    UIColor *sel = [UIColor colorWithRed:1.0 green:0.85 blue:0.35 alpha:1];
    UIColor *idleBorder = [UIColor colorWithWhite:1 alpha:0.35];
    UIColor *selBorder = [UIColor colorWithRed:1.0 green:0.92 blue:0.55 alpha:1];

    void (^style)(UIButton *, BOOL) = ^(UIButton *b, BOOL on) {
        b.backgroundColor = on ? sel : idle;
        b.layer.borderColor = (on ? selBorder : idleBorder).CGColor;
        // No scale transform — it clipped the first icon on narrow layouts
        b.transform = CGAffineTransformIdentity;
        b.alpha = on ? 1.0 : 0.92;
    };
    style(self.dinoThemeBtn, [theme isEqualToString:@"dino"]);
    style(self.fairyThemeBtn, [theme isEqualToString:@"fairy"]);
    style(self.equipThemeBtn, [theme isEqualToString:@"equip"]);
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGFloat W = self.view.bounds.size.width;
    CGFloat H = self.view.bounds.size.height;
    CGFloat pad = 28;
    self.timeBadgeLabel.frame = CGRectMake(20, 28, 108, 30);
    self.parentBtn.frame = CGRectMake(W - 116, 28, 96, 30);
    self.titleLabel.frame = CGRectMake(pad, 28, W - pad * 2, 40);
    self.subLabel.frame = CGRectMake(pad, 70, W - pad * 2, 44);
    CGFloat themeH = 64;
    CGFloat btnH = MIN(130, (H - 220 - themeH) / 3.2);
    CGFloat btnW = W - pad * 2;
    CGFloat y = 126;
    for (UIButton *b in @[self.traceBtn, self.mazeBtn, self.colorBtn]) {
        b.frame = CGRectMake(pad, y, btnW, btnH);
        UILabel *ico = (UILabel *)[b viewWithTag:1];
        UILabel *lbl = (UILabel *)[b viewWithTag:2];
        ico.frame = CGRectMake(0, 10, btnW, btnH * 0.55);
        lbl.frame = CGRectMake(0, btnH * 0.55, btnW, btnH * 0.35);
        y += btnH + 14;
    }
    CGFloat gap = 12;
    CGFloat iconW = floor((btnW - gap * 2) / 3.0);
    CGFloat themeY = H - themeH - 16;
    // Explicit left→right: dino, unicorn, tractor — all three always on screen
    self.dinoThemeBtn.frame = CGRectMake(pad, themeY, iconW, themeH);
    self.fairyThemeBtn.frame = CGRectMake(pad + iconW + gap, themeY, iconW, themeH);
    self.equipThemeBtn.frame = CGRectMake(pad + (iconW + gap) * 2, themeY, iconW, themeH);
}

- (void)pickTheme:(UIButton *)sender {
    KCProgress *p = [KCProgress shared];
    if (sender.tag == 1) p.theme = @"dino";
    else if (sender.tag == 2) p.theme = @"fairy";
    else p.theme = @"equip";
    [p save];
    [self refreshLabels];
}

- (void)goTrace {
    [self presentViewController:[[KCTraceViewController alloc] init] animated:YES completion:nil];
}
- (void)goMaze {
    [self presentViewController:[[KCMazeViewController alloc] init] animated:YES completion:nil];
}
- (void)goColor {
    [self presentViewController:[[KCPageChooserViewController alloc] init] animated:YES completion:nil];
}

@end
