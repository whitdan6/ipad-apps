#import "AppDelegate.h"
#import "WGHttpServer.h"
#import "TimeLimitManager.h"
#import "WGParentTimeSettingsViewController.h"

static const CGFloat kTopBarHeight = 36.0;

@interface WGViewController : UIViewController <UIWebViewDelegate>
@end

@implementation WGViewController {
    UIWebView *_web;
    BOOL _loaded;
    UIView *_topBar;
    UILabel *_timeBadgeLabel;
    UIButton *_parentBtn;
    UIView *_lockOverlay;
    UILabel *_lockIcon;
    UILabel *_lockMsg;
    UIButton *_unlockBtn;
}

- (void)loadView {
    CGSize screen = [[UIScreen mainScreen] bounds].size;
    UIView *container = [[UIView alloc] initWithFrame:CGRectMake(0, 0, screen.width, screen.height)];
    container.backgroundColor = [UIColor colorWithRed:0.05 green:0.07 blue:0.11 alpha:1.0];
    container.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;

    _topBar = [[UIView alloc] initWithFrame:CGRectMake(0, 0, screen.width, kTopBarHeight)];
    _topBar.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    _topBar.backgroundColor = [UIColor colorWithRed:0.04 green:0.06 blue:0.10 alpha:1.0];
    [container addSubview:_topBar];

    UIView *sep = [[UIView alloc] initWithFrame:CGRectMake(0, kTopBarHeight - 1.0, screen.width, 1.0)];
    sep.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    sep.backgroundColor = [UIColor colorWithRed:0.12 green:0.16 blue:0.23 alpha:1.0];
    [_topBar addSubview:sep];

    _timeBadgeLabel = [[UILabel alloc] initWithFrame:CGRectMake(10, 5, 112, 26)];
    _timeBadgeLabel.backgroundColor = [UIColor colorWithRed:0.10 green:0.52 blue:0.34 alpha:1.0];
    _timeBadgeLabel.textColor = [UIColor whiteColor];
    _timeBadgeLabel.font = [UIFont boldSystemFontOfSize:13];
    _timeBadgeLabel.textAlignment = NSTextAlignmentCenter;
    _timeBadgeLabel.layer.cornerRadius = 13;
    _timeBadgeLabel.layer.masksToBounds = YES;
    [_topBar addSubview:_timeBadgeLabel];

    _parentBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    _parentBtn.frame = CGRectMake(screen.width - 102, 5, 92, 26);
    _parentBtn.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    _parentBtn.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.16];
    [_parentBtn setTitle:@"Parent" forState:UIControlStateNormal];
    [_parentBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    _parentBtn.titleLabel.font = [UIFont boldSystemFontOfSize:13];
    _parentBtn.layer.cornerRadius = 13;
    [_parentBtn addTarget:self action:@selector(parentTapped) forControlEvents:UIControlEventTouchUpInside];
    [_topBar addSubview:_parentBtn];

    UIWebView *web = [[UIWebView alloc] initWithFrame:CGRectMake(0, kTopBarHeight, screen.width, screen.height - kTopBarHeight)];
    web.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    web.delegate = self;
    web.scalesPageToFit = NO;
    web.backgroundColor = [UIColor colorWithRed:0.05 green:0.07 blue:0.11 alpha:1.0];
    web.opaque = YES;
    web.dataDetectorTypes = UIDataDetectorTypeNone;
    web.scrollView.scrollEnabled = YES;
    web.scrollView.bounces = YES;
    web.scrollView.delaysContentTouches = NO;
    _web = web;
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
    _lockMsg.text = @"Great job playing Whiting Games today!\nYour daily time limit is up.";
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

- (void)syncWebViewport {
    if (!_loaded || !_web) return;
    CGSize sz = _web.bounds.size;
    if (sz.width < 2.0 || sz.height < 2.0) return;
    NSString *js = [NSString stringWithFormat:
                    @"(function(){window.__wgNativeWidth=%d;window.__wgNativeHeight=%d;if(window.__wgApplyViewport)window.__wgApplyViewport();})()",
                    (int)sz.width, (int)sz.height];
    [_web stringByEvaluatingJavaScriptFromString:js];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGSize sz = self.view.bounds.size;
    _topBar.frame = CGRectMake(0, 0, sz.width, kTopBarHeight);
    _parentBtn.frame = CGRectMake(sz.width - 102, 5, 92, 26);
    _web.frame = CGRectMake(0, kTopBarHeight, sz.width, sz.height - kTopBarHeight);
    _lockOverlay.frame = self.view.bounds;
    CGFloat cy = sz.height * 0.5;
    _lockIcon.frame = CGRectMake(0, cy - 150, sz.width, 90);
    _lockMsg.frame = CGRectMake(40, cy - 52, sz.width - 80, 96);
    _unlockBtn.frame = CGRectMake((sz.width - 240) * 0.5, cy + 68, 240, 56);
    [self syncWebViewport];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(updateTimeUI) name:TimeLimitDidUpdateNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(updateTimeUI) name:TimeLimitDidExpireNotification object:nil];
    [self updateTimeUI];
    [[TimeLimitManager sharedManager] startTicking];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [UIApplication sharedApplication].idleTimerDisabled = YES;
    if (_loaded) return;
    _loaded = YES;
    NSURL *localPage = [NSURL URLWithString:@"http://127.0.0.1:8085/?native=1"];
    [_web loadRequest:[NSURLRequest requestWithURL:localPage]];
}

- (void)updateTimeUI {
    if (_loaded) {
        NSString *res = [_web stringByEvaluatingJavaScriptFromString:@"window.__wgGameInProgress ? '1' : '0'"];
        BOOL inProgress = [res isEqualToString:@"1"];
        if ([TimeLimitManager sharedManager].isGameInProgress != inProgress) {
            [TimeLimitManager sharedManager].isGameInProgress = inProgress;
        }
    }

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
    _lockOverlay.hidden = !locked;
    if (locked) [self.view bringSubviewToFront:_lockOverlay];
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
            WGParentTimeSettingsViewController *pvc = [[WGParentTimeSettingsViewController alloc] init];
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

- (BOOL)webView:(UIWebView *)webView shouldStartLoadWithRequest:(NSURLRequest *)request navigationType:(UIWebViewNavigationType)navigationType {
    return YES;
}

- (void)webViewDidFinishLoad:(UIWebView *)webView {
    [self syncWebViewport];
}

- (void)webView:(UIWebView *)webView didFailLoadWithError:(NSError *)error {
    NSString *path = [[NSBundle mainBundle] pathForResource:@"index" ofType:@"html"];
    if (!path) return;
    if ([webView.request.URL isFileURL]) return;
    [webView loadRequest:[NSURLRequest requestWithURL:[NSURL fileURLWithPath:path]]];
}

- (BOOL)prefersStatusBarHidden {
    return YES;
}

- (BOOL)shouldAutorotate {
    return YES;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskAll;
}

- (void)didRotateFromInterfaceOrientation:(UIInterfaceOrientation)fromInterfaceOrientation {
    [super didRotateFromInterfaceOrientation:fromInterfaceOrientation];
    [self.view setNeedsLayout];
    [self.view layoutIfNeeded];
    [self syncWebViewport];
    __weak typeof(self) weakSelf = self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.25 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [weakSelf syncWebViewport];
    });
}

@end

@implementation AppDelegate {
    WGHttpServer *_server;
}

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    _server = [[WGHttpServer alloc] init];
    [_server startOnPort:8085];

    CGRect bounds = [[UIScreen mainScreen] bounds];
    self.window = [[UIWindow alloc] initWithFrame:bounds];
    self.window.backgroundColor = [UIColor colorWithRed:0.05 green:0.07 blue:0.11 alpha:1.0];
    self.window.rootViewController = [[WGViewController alloc] init];
    self.window.rootViewController.view.frame = self.window.bounds;
    [self.window makeKeyAndVisible];
    application.idleTimerDisabled = YES;
    return YES;
}

- (void)applicationWillResignActive:(UIApplication *)application {
    [[TimeLimitManager sharedManager] stopTicking];
}

- (void)applicationDidBecomeActive:(UIApplication *)application {
    [[TimeLimitManager sharedManager] startTicking];
}

- (void)applicationWillTerminate:(UIApplication *)application {
    [[TimeLimitManager sharedManager] stopTicking];
    [_server stop];
}

@end
