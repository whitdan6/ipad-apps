#import "RootViewController.h"
#import "TimeLimitManager.h"
#import "ArcadeParentTimeSettingsViewController.h"

@implementation RootViewController {
    UIWebView *_webView;
    BOOL _loaded;
    UILabel *_timeBadgeLabel;
    UIButton *_parentBtn;
    UIView *_lockOverlay;
    UILabel *_lockIcon;
    UILabel *_lockMsg;
    UIButton *_unlockBtn;
}

- (void)loadView {
    CGSize screen = [UIScreen mainScreen].bounds.size;
    UIView *container = [[UIView alloc] initWithFrame:CGRectMake(0, 0, screen.width, screen.height)];
    container.backgroundColor = [UIColor blackColor];
    container.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;

    CGFloat barH = 36.0;
    UIView *bar = [[UIView alloc] initWithFrame:CGRectMake(0, 0, screen.width, barH)];
    bar.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    bar.backgroundColor = [UIColor colorWithRed:0.04 green:0.06 blue:0.10 alpha:1.0];
    [container addSubview:bar];

    UIView *sep = [[UIView alloc] initWithFrame:CGRectMake(0, barH - 1.0, screen.width, 1.0)];
    sep.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    sep.backgroundColor = [UIColor colorWithRed:0.12 green:0.16 blue:0.23 alpha:1.0];
    [bar addSubview:sep];

    _timeBadgeLabel = [[UILabel alloc] initWithFrame:CGRectMake(10, 5, 112, 26)];
    _timeBadgeLabel.backgroundColor = [UIColor colorWithRed:0.10 green:0.52 blue:0.34 alpha:1.0];
    _timeBadgeLabel.textColor = [UIColor whiteColor];
    _timeBadgeLabel.font = [UIFont boldSystemFontOfSize:13];
    _timeBadgeLabel.textAlignment = NSTextAlignmentCenter;
    _timeBadgeLabel.layer.cornerRadius = 13;
    _timeBadgeLabel.layer.masksToBounds = YES;
    [bar addSubview:_timeBadgeLabel];

    _parentBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    _parentBtn.frame = CGRectMake(screen.width - 102, 5, 92, 26);
    _parentBtn.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    _parentBtn.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.16];
    [_parentBtn setTitle:@"Parent" forState:UIControlStateNormal];
    [_parentBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    _parentBtn.titleLabel.font = [UIFont boldSystemFontOfSize:13];
    _parentBtn.layer.cornerRadius = 13;
    [_parentBtn addTarget:self action:@selector(parentTapped) forControlEvents:UIControlEventTouchUpInside];
    [bar addSubview:_parentBtn];

    UIWebView *web = [[UIWebView alloc] initWithFrame:CGRectMake(0, barH, screen.width, screen.height - barH)];
    web.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    web.delegate = self;
    web.scalesPageToFit = NO;
    web.backgroundColor = [UIColor blackColor];
    web.opaque = YES;
    web.dataDetectorTypes = UIDataDetectorTypeNone;
    web.allowsInlineMediaPlayback = YES;
    web.mediaPlaybackRequiresUserAction = NO;
    web.suppressesIncrementalRendering = YES;
    web.scrollView.scrollEnabled = NO;
    web.scrollView.bounces = NO;
    web.scrollView.delaysContentTouches = NO;
    web.scrollView.canCancelContentTouches = NO;
    _webView = web;
    [container addSubview:web];

    _lockOverlay = [[UIView alloc] initWithFrame:container.bounds];
    _lockOverlay.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    _lockOverlay.backgroundColor = [UIColor colorWithRed:0.04 green:0.05 blue:0.11 alpha:0.97];
    _lockOverlay.hidden = YES;
    [container addSubview:_lockOverlay];

    _lockIcon = [[UILabel alloc] initWithFrame:CGRectZero];
    _lockIcon.text = @"⏰";
    _lockIcon.font = [UIFont systemFontOfSize:72];
    _lockIcon.textAlignment = NSTextAlignmentCenter;
    [_lockOverlay addSubview:_lockIcon];

    _lockMsg = [[UILabel alloc] initWithFrame:CGRectZero];
    _lockMsg.text = @"Great job playing Arcade Games today!\nYour daily time limit is up.";
    _lockMsg.font = [UIFont boldSystemFontOfSize:24];
    _lockMsg.textColor = [UIColor whiteColor];
    _lockMsg.textAlignment = NSTextAlignmentCenter;
    _lockMsg.numberOfLines = 2;
    [_lockOverlay addSubview:_lockMsg];

    _unlockBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    _unlockBtn.backgroundColor = [UIColor colorWithRed:0.20 green:0.60 blue:0.36 alpha:1.0];
    [_unlockBtn setTitle:@"Parent Unlock" forState:UIControlStateNormal];
    [_unlockBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    _unlockBtn.titleLabel.font = [UIFont boldSystemFontOfSize:20];
    _unlockBtn.layer.cornerRadius = 12;
    [_unlockBtn addTarget:self action:@selector(parentTapped) forControlEvents:UIControlEventTouchUpInside];
    [_lockOverlay addSubview:_unlockBtn];

    self.view = container;
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGSize sz = _lockOverlay.bounds.size;
    CGFloat cy = sz.height * 0.5;
    _lockIcon.frame = CGRectMake(0, cy - 150, sz.width, 90);
    _lockMsg.frame = CGRectMake(40, cy - 52, sz.width - 80, 96);
    _unlockBtn.frame = CGRectMake((sz.width - 240) * 0.5, cy + 68, 240, 56);
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(updateTimeUI) name:TimeLimitDidUpdateNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(updateTimeUI) name:TimeLimitDidExpireNotification object:nil];
    [self updateTimeUI];
    [[TimeLimitManager sharedManager] startTicking];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [UIApplication sharedApplication].idleTimerDisabled = YES;
    if (_loaded) {
        return;
    }
    _loaded = YES;
    NSString *path = [[NSBundle mainBundle] pathForResource:@"index" ofType:@"html" inDirectory:@"www"];
    if (!path) {
        return;
    }
    NSURL *url = [NSURL fileURLWithPath:path];
    [_webView loadRequest:[NSURLRequest requestWithURL:url]];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    _webView.delegate = nil;
}

- (void)updateTimeUI {
    TimeLimitManager *tm = [TimeLimitManager sharedManager];
    _timeBadgeLabel.text = [tm formattedRemainingTime];
    if (tm.isTimeExpired) {
        _timeBadgeLabel.backgroundColor = [UIColor colorWithRed:0.82 green:0.25 blue:0.25 alpha:1.0];
    } else if (tm.remainingSecondsToday <= 300) {
        _timeBadgeLabel.backgroundColor = [UIColor colorWithRed:0.88 green:0.55 blue:0.12 alpha:1.0];
    } else {
        _timeBadgeLabel.backgroundColor = [UIColor colorWithRed:0.10 green:0.52 blue:0.34 alpha:1.0];
    }
    BOOL locked = [tm shouldLockAppNow];
    BOOL wasLocked = !_lockOverlay.hidden;
    _lockOverlay.hidden = !locked;
    if (locked) {
        [self.view bringSubviewToFront:_lockOverlay];
    }
    if (locked != wasLocked) {
        NSString *js = locked ? @"window.__arcadeSetSystemMuted && window.__arcadeSetSystemMuted(true);"
                              : @"window.__arcadeSetSystemMuted && window.__arcadeSetSystemMuted(false);";
        [_webView stringByEvaluatingJavaScriptFromString:js];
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
    [ac addAction:[UIAlertAction actionWithTitle:@"Unlock" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        NSString *pin = ac.textFields.firstObject.text ?: @"";
        if ([[TimeLimitManager sharedManager] verifyParentPIN:pin]) {
            ArcadeParentTimeSettingsViewController *pvc = [[ArcadeParentTimeSettingsViewController alloc] init];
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

- (BOOL)prefersStatusBarHidden {
    return YES;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskAll;
}

- (BOOL)shouldAutorotate {
    return YES;
}

- (BOOL)webView:(UIWebView *)webView shouldStartLoadWithRequest:(NSURLRequest *)request navigationType:(UIWebViewNavigationType)navigationType {
    NSString *scheme = request.URL.scheme.lowercaseString;
    if ([scheme isEqualToString:@"file"] || [scheme isEqualToString:@"about"]) {
        return YES;
    }
    return NO;
}

- (void)webViewDidFinishLoad:(UIWebView *)webView {
    NSString *path = webView.request.URL.path ?: @"";
    BOOL inGame = ([path rangeOfString:@"/www/games/"].location != NSNotFound);
    [TimeLimitManager sharedManager].isGameInProgress = inGame;
    [self updateTimeUI];
}

@end
