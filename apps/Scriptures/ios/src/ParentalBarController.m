#import "ParentalBarController.h"
#import "TimeLimitManager.h"

static const CGFloat kTopBarHeight = 36.0;

@interface ParentalBarController ()
@property (nonatomic, strong) UIViewController *contentController;
@property (nonatomic, copy) NSString *lockMessage;
@property (nonatomic, assign) Class settingsClass;
@property (nonatomic, strong) UIView *topBar;
@property (nonatomic, strong) UILabel *timeBadgeLabel;
@property (nonatomic, strong) UIButton *parentBtn;
@property (nonatomic, strong) UIView *lockOverlay;
@property (nonatomic, strong) UILabel *lockIcon;
@property (nonatomic, strong) UILabel *lockMsg;
@property (nonatomic, strong) UIButton *unlockBtn;
@end

@implementation ParentalBarController

- (instancetype)initWithContentViewController:(UIViewController *)content
                                  lockMessage:(NSString *)lockMessage
                                settingsClass:(Class)settingsClass {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _contentController = content;
        _lockMessage = [lockMessage copy];
        _settingsClass = settingsClass;
    }
    return self;
}

- (void)loadView {
    CGSize screen = [UIScreen mainScreen].bounds.size;
    CGFloat w = MAX(screen.width, screen.height);
    CGFloat h = MIN(screen.width, screen.height);
    if (!UIInterfaceOrientationIsLandscape([UIApplication sharedApplication].statusBarOrientation)) {
        w = MIN(screen.width, screen.height);
        h = MAX(screen.width, screen.height);
    }

    UIView *container = [[UIView alloc] initWithFrame:CGRectMake(0, 0, w, h)];
    container.backgroundColor = [UIColor blackColor];
    container.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;

    self.topBar = [[UIView alloc] initWithFrame:CGRectMake(0, 0, w, kTopBarHeight)];
    self.topBar.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.topBar.backgroundColor = [UIColor colorWithRed:0.04 green:0.06 blue:0.10 alpha:1.0];
    [container addSubview:self.topBar];

    UIView *sep = [[UIView alloc] initWithFrame:CGRectMake(0, kTopBarHeight - 1.0, w, 1.0)];
    sep.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    sep.backgroundColor = [UIColor colorWithRed:0.12 green:0.16 blue:0.23 alpha:1.0];
    [self.topBar addSubview:sep];

    self.timeBadgeLabel = [[UILabel alloc] initWithFrame:CGRectMake(10, 5, 112, 26)];
    self.timeBadgeLabel.backgroundColor = [UIColor colorWithRed:0.10 green:0.52 blue:0.34 alpha:1.0];
    self.timeBadgeLabel.textColor = [UIColor whiteColor];
    self.timeBadgeLabel.font = [UIFont boldSystemFontOfSize:13];
    self.timeBadgeLabel.textAlignment = NSTextAlignmentCenter;
    self.timeBadgeLabel.layer.cornerRadius = 13;
    self.timeBadgeLabel.layer.masksToBounds = YES;
    [self.topBar addSubview:self.timeBadgeLabel];

    self.parentBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    self.parentBtn.frame = CGRectMake(w - 102, 5, 92, 26);
    self.parentBtn.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    self.parentBtn.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.16];
    [self.parentBtn setTitle:@"Parent" forState:UIControlStateNormal];
    [self.parentBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.parentBtn.titleLabel.font = [UIFont boldSystemFontOfSize:13];
    self.parentBtn.layer.cornerRadius = 13;
    [self.parentBtn addTarget:self action:@selector(parentTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.topBar addSubview:self.parentBtn];

    self.lockOverlay = [[UIView alloc] initWithFrame:container.bounds];
    self.lockOverlay.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.lockOverlay.backgroundColor = [UIColor colorWithRed:0.04 green:0.05 blue:0.11 alpha:0.97];
    self.lockOverlay.hidden = YES;
    [container addSubview:self.lockOverlay];

    self.lockIcon = [[UILabel alloc] initWithFrame:CGRectZero];
    self.lockIcon.text = @"⏰";
    self.lockIcon.font = [UIFont systemFontOfSize:72];
    self.lockIcon.textAlignment = NSTextAlignmentCenter;
    [self.lockOverlay addSubview:self.lockIcon];

    self.lockMsg = [[UILabel alloc] initWithFrame:CGRectZero];
    self.lockMsg.text = self.lockMessage;
    self.lockMsg.font = [UIFont boldSystemFontOfSize:24];
    self.lockMsg.textColor = [UIColor whiteColor];
    self.lockMsg.textAlignment = NSTextAlignmentCenter;
    self.lockMsg.numberOfLines = 2;
    [self.lockOverlay addSubview:self.lockMsg];

    self.unlockBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    self.unlockBtn.backgroundColor = [UIColor colorWithRed:0.20 green:0.60 blue:0.36 alpha:1.0];
    [self.unlockBtn setTitle:@"Parent Unlock" forState:UIControlStateNormal];
    [self.unlockBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.unlockBtn.titleLabel.font = [UIFont boldSystemFontOfSize:20];
    self.unlockBtn.layer.cornerRadius = 12;
    [self.unlockBtn addTarget:self action:@selector(parentTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.lockOverlay addSubview:self.unlockBtn];

    self.view = container;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self addChildViewController:self.contentController];
    self.contentController.view.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view insertSubview:self.contentController.view belowSubview:self.lockOverlay];
    [self.contentController didMoveToParentViewController:self];

    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(updateTimeUI) name:TimeLimitDidUpdateNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(updateTimeUI) name:TimeLimitDidExpireNotification object:nil];
    [self updateTimeUI];
    [[TimeLimitManager sharedManager] startTicking];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGSize sz = self.view.bounds.size;
    self.topBar.frame = CGRectMake(0, 0, sz.width, kTopBarHeight);
    self.parentBtn.frame = CGRectMake(sz.width - 102, 5, 92, 26);
    self.contentController.view.frame = CGRectMake(0, kTopBarHeight, sz.width, sz.height - kTopBarHeight);
    self.lockOverlay.frame = self.view.bounds;
    CGFloat cy = sz.height * 0.5;
    self.lockIcon.frame = CGRectMake(0, cy - 150, sz.width, 90);
    self.lockMsg.frame = CGRectMake(40, cy - 52, sz.width - 80, 96);
    self.unlockBtn.frame = CGRectMake((sz.width - 240) * 0.5, cy + 68, 240, 56);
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
    if (locked) {
        [self.view bringSubviewToFront:self.lockOverlay];
    }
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
    __weak typeof(self) weakSelf = self;
    [ac addAction:[UIAlertAction actionWithTitle:@"Unlock" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        NSString *pin = ac.textFields.firstObject.text ?: @"";
        ParentalBarController *strongSelf = weakSelf;
        if (!strongSelf) return;
        if ([[TimeLimitManager sharedManager] verifyParentPIN:pin]) {
            UIViewController *pvc = [[strongSelf.settingsClass alloc] init];
            if ([pvc respondsToSelector:@selector(setOnSettingsChanged:)]) {
                void (^cb)(void) = ^{
                    [weakSelf updateTimeUI];
                };
                [pvc setValue:cb forKey:@"onSettingsChanged"];
            }
            [strongSelf presentViewController:pvc animated:YES completion:nil];
        } else {
            UIAlertController *bad = [UIAlertController alertControllerWithTitle:@"Incorrect PIN" message:nil preferredStyle:UIAlertControllerStyleAlert];
            [bad addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
            [strongSelf presentViewController:bad animated:YES completion:nil];
        }
    }]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (BOOL)prefersStatusBarHidden {
    return YES;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return [self.contentController supportedInterfaceOrientations];
}

- (BOOL)shouldAutorotate {
    return [self.contentController shouldAutorotate];
}

- (UIViewController *)childViewControllerForStatusBarHidden {
    return self.contentController;
}

@end
