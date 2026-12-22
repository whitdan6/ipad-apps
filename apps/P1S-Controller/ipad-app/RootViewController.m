#import "RootViewController.h"
#import "AppDelegate.h"

static NSString * const kBridgeURLKey = @"p1s_bridge_url";
static NSString * const kDefaultBridgeURL = @"http://192.168.1.10:5055";
static NSString * const kAutoDimKey = @"p1s_auto_dim";
// Dim only when printer is not printing AND no touch for this long.
static const NSTimeInterval kIdleDimSeconds = 300.0; // ~5 minutes

@interface RootViewController ()
@property (nonatomic, strong) UIScrollView *scrollView;
@property (nonatomic, strong) NSTimer *pollTimer;
@property (nonatomic, strong) NSTimer *idleCheckTimer;
@property (nonatomic, copy) NSString *currentLightMode;
@property (nonatomic, assign) BOOL cameraAvailable;

// Auto-Dim / Kiosk Sleep Overlay (keeps iPad unlocked)
@property (nonatomic, assign) BOOL autoDimEnabled;
@property (nonatomic, assign) BOOL isScreenDimmed;
@property (nonatomic, assign) CGFloat savedBrightness;
@property (nonatomic, assign) NSTimeInterval lastTouchAt;
@property (nonatomic, copy) NSString *lastGcodeState;
@property (nonatomic, assign) BOOL lastHasAlerts;
@property (nonatomic, assign) BOOL lastWasPrinting;
@property (nonatomic, strong) UIView *sleepOverlay;

@property (nonatomic, strong) UILabel *connLabel;
@property (nonatomic, strong) UILabel *stateBadge;
@property (nonatomic, strong) UIView *alertCard;
@property (nonatomic, strong) UILabel *alertLabel;
@property (nonatomic, strong) UIButton *dismissAlertBtn;

@property (nonatomic, strong) UIView *cameraCard;
@property (nonatomic, strong) UIImageView *cameraView;

@property (nonatomic, strong) UIView *spaghettiCard;
@property (nonatomic, strong) UILabel *spaghettiLabel;
@property (nonatomic, strong) UIButton *spaghettiAutoBtn;

@property (nonatomic, strong) UIView *progressCard;
@property (nonatomic, strong) UILabel *jobLabel;
@property (nonatomic, strong) UIProgressView *progressBar;
@property (nonatomic, strong) UILabel *progressDetailLabel;

@property (nonatomic, strong) UIView *tempCard;
@property (nonatomic, strong) UILabel *nozzleLabel;
@property (nonatomic, strong) UILabel *bedLabel;
@property (nonatomic, strong) UILabel *chamberLabel;

@property (nonatomic, strong) UIView *controlsCard;
@property (nonatomic, strong) UIButton *pauseBtn;
@property (nonatomic, strong) UIButton *resumeBtn;
@property (nonatomic, strong) UIButton *stopBtn;
@property (nonatomic, strong) UIButton *lightBtn;
@property (nonatomic, strong) UIButton *refreshBtn;
@property (nonatomic, strong) UIButton *autoDimBtn;

@property (nonatomic, strong) UIView *speedCard;
@property (nonatomic, strong) UISegmentedControl *speedControl;
@property (nonatomic, strong) UIView *preheatCard;
@property (nonatomic, strong) UIButton *plaBtn;
@property (nonatomic, strong) UIButton *petgBtn;
@property (nonatomic, strong) UIButton *coolBtn;

@property (nonatomic, strong) UIView *amsCard;
@property (nonatomic, strong) UILabel *amsLabel;
@end

@implementation RootViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Bambu P1S";
    self.view.backgroundColor = [UIColor colorWithRed:0.07 green:0.08 blue:0.09 alpha:1.0];
    self.currentLightMode = @"off";

    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    if ([ud objectForKey:kAutoDimKey] == nil) {
        [ud setBool:YES forKey:kAutoDimKey];
    }
    self.autoDimEnabled = [ud boolForKey:kAutoDimKey];
    self.savedBrightness = [UIScreen mainScreen].brightness;
    if (self.savedBrightness < 0.1f) self.savedBrightness = 0.75f;
    self.lastTouchAt = [[NSDate date] timeIntervalSince1970];
    self.lastGcodeState = @"UNKNOWN";
    self.lastHasAlerts = NO;
    self.lastWasPrinting = NO;

    [UIApplication sharedApplication].idleTimerDisabled = YES;

    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc]
        initWithTitle:@"Server"
                style:UIBarButtonItemStylePlain
               target:self
               action:@selector(promptForServerURL)];

    self.scrollView = [[UIScrollView alloc] initWithFrame:self.view.bounds];
    self.scrollView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:self.scrollView];

    [self buildUI];
    [self buildSleepOverlay];

    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(noteUserTouch)
                                                 name:P1SUserTouchNotification
                                               object:nil];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [UIApplication sharedApplication].idleTimerDisabled = YES;
    [self startPolling];
    [self startIdleCheck];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.pollTimer invalidate];
    self.pollTimer = nil;
    [self.idleCheckTimer invalidate];
    self.idleCheckTimer = nil;
    [self wakeScreen];
}

- (NSString *)bridgeURL {
    NSString *saved = [[NSUserDefaults standardUserDefaults] stringForKey:kBridgeURLKey];
    return (saved.length > 0) ? saved : kDefaultBridgeURL;
}

- (UIView *)makeCard {
    UIView *v = [[UIView alloc] initWithFrame:CGRectZero];
    v.backgroundColor = [UIColor colorWithRed:0.12 green:0.14 blue:0.16 alpha:1.0];
    v.layer.cornerRadius = 12.0;
    v.layer.borderWidth = 1.0;
    v.layer.borderColor = [UIColor colorWithRed:0.18 green:0.20 blue:0.25 alpha:1.0].CGColor;
    [self.scrollView addSubview:v];
    return v;
}

- (UILabel *)makeLabelWithSize:(CGFloat)size bold:(BOOL)bold color:(UIColor *)color {
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectZero];
    l.font = bold ? [UIFont boldSystemFontOfSize:size] : [UIFont systemFontOfSize:size];
    l.textColor = color ?: [UIColor whiteColor];
    l.numberOfLines = 0;
    return l;
}

- (UIButton *)makeButtonWithTitle:(NSString *)title color:(UIColor *)color action:(SEL)action {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
    [b setTitle:title forState:UIControlStateNormal];
    [b setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    b.titleLabel.font = [UIFont boldSystemFontOfSize:16.0];
    b.backgroundColor = color;
    b.layer.cornerRadius = 10.0;
    [b addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    return b;
}

- (void)buildSleepOverlay {
    self.sleepOverlay = [[UIView alloc] initWithFrame:[UIScreen mainScreen].bounds];
    self.sleepOverlay.backgroundColor = [UIColor blackColor];
    self.sleepOverlay.hidden = YES;

    UILabel *hint = [[UILabel alloc] initWithFrame:CGRectMake(20, self.sleepOverlay.bounds.size.height - 60, self.sleepOverlay.bounds.size.width - 40, 30)];
    hint.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleTopMargin;
    hint.textAlignment = NSTextAlignmentCenter;
    hint.font = [UIFont systemFontOfSize:13];
    hint.textColor = [UIColor colorWithWhite:0.22 alpha:1.0];
    hint.text = @"Printer Idle - Tap anywhere to wake";
    [self.sleepOverlay addSubview:hint];

    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(sleepOverlayTapped)];
    [self.sleepOverlay addGestureRecognizer:tap];
}

- (void)ensureSleepOverlayAttached {
    UIWindow *win = [UIApplication sharedApplication].keyWindow;
    if (!win) {
        win = self.view.window;
    }
    if (!win) return;
    if (self.sleepOverlay.superview != win) {
        [self.sleepOverlay removeFromSuperview];
        self.sleepOverlay.frame = win.bounds;
        self.sleepOverlay.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [win addSubview:self.sleepOverlay];
    } else {
        self.sleepOverlay.frame = win.bounds;
    }
}

- (void)dimScreen {
    CGFloat cur = [UIScreen mainScreen].brightness;
    if (cur >= 0.08f) {
        self.savedBrightness = cur;
    }
    [UIScreen mainScreen].brightness = 0.0f;
    [self ensureSleepOverlayAttached];
    self.sleepOverlay.hidden = NO;
    self.isScreenDimmed = YES;
}

- (void)wakeScreen {
    if (!self.isScreenDimmed && self.sleepOverlay.hidden) return;
    self.sleepOverlay.hidden = YES;
    [UIScreen mainScreen].brightness = (self.savedBrightness >= 0.1f) ? self.savedBrightness : 0.75f;
    self.isScreenDimmed = NO;
}

- (void)noteUserTouch {
    self.lastTouchAt = [[NSDate date] timeIntervalSince1970];
    if (self.isScreenDimmed) {
        [self wakeScreen];
    }
}

- (void)sleepOverlayTapped {
    [self noteUserTouch];
}

- (BOOL)printerIsActivelyPrinting:(NSString *)gcodeState hasAlerts:(BOOL)hasAlerts {
    // Keep awake for active/paused/preparing jobs, failures, and pending alerts.
    // IDLE / FINISH / UNKNOWN (not printing) may dim after the touch idle timeout.
    if (hasAlerts) return YES;
    if ([gcodeState isEqualToString:@"RUNNING"]) return YES;
    if ([gcodeState isEqualToString:@"PAUSE"]) return YES;
    if ([gcodeState isEqualToString:@"FAILED"]) return YES;
    if ([gcodeState isEqualToString:@"PREPARE"]) return YES;
    return NO;
}

- (void)updateAutoDimForState:(NSString *)gcodeState hasAlerts:(BOOL)hasAlerts {
    if (gcodeState.length > 0) {
        self.lastGcodeState = gcodeState;
    }
    self.lastHasAlerts = hasAlerts;
    [self evaluateIdleDim];
}

- (void)evaluateIdleDim {
    if (!self.autoDimEnabled) {
        [self wakeScreen];
        return;
    }

    NSString *st = self.lastGcodeState ?: @"UNKNOWN";
    BOOL printing = [self printerIsActivelyPrinting:st hasAlerts:self.lastHasAlerts];
    NSTimeInterval now = [[NSDate date] timeIntervalSince1970];

    if (printing) {
        // Printing started (or alert) — wake immediately even if overlay was up.
        if (!self.lastWasPrinting) {
            // Fresh print/alert activity counts as attention; refresh idle clock.
            self.lastTouchAt = now;
        }
        self.lastWasPrinting = YES;
        [self wakeScreen];
        return;
    }

    // Just left an active print/alert → grant a full idle window before dimming.
    if (self.lastWasPrinting) {
        self.lastTouchAt = now;
        self.lastWasPrinting = NO;
    }

    NSTimeInterval sinceTouch = now - self.lastTouchAt;

    // Not printing: dim only after ~5 minutes with no touch.
    if (sinceTouch >= kIdleDimSeconds) {
        [self dimScreen];
    } else if (self.isScreenDimmed) {
        // Still within touch grace (e.g. just woke) — stay awake.
        [self wakeScreen];
    }
}

- (void)startIdleCheck {
    [self.idleCheckTimer invalidate];
    self.idleCheckTimer = [NSTimer scheduledTimerWithTimeInterval:5.0
                                                           target:self
                                                         selector:@selector(evaluateIdleDim)
                                                         userInfo:nil
                                                          repeats:YES];
}

- (void)buildUI {
    UIColor *muted = [UIColor colorWithRed:0.58 green:0.64 blue:0.72 alpha:1.0];

    self.connLabel = [self makeLabelWithSize:14 bold:NO color:muted];
    self.connLabel.text = @"Connecting to bridge...";
    [self.scrollView addSubview:self.connLabel];

    self.stateBadge = [self makeLabelWithSize:13 bold:YES color:[UIColor whiteColor]];
    self.stateBadge.text = @"UNKNOWN";
    self.stateBadge.textAlignment = NSTextAlignmentCenter;
    self.stateBadge.backgroundColor = [UIColor colorWithRed:0.20 green:0.25 blue:0.33 alpha:1.0];
    self.stateBadge.layer.cornerRadius = 12.0;
    self.stateBadge.clipsToBounds = YES;
    [self.scrollView addSubview:self.stateBadge];

    self.alertCard = [self makeCard];
    self.alertCard.backgroundColor = [UIColor colorWithRed:0.27 green:0.04 blue:0.04 alpha:1.0];
    self.alertCard.layer.borderColor = [UIColor colorWithRed:0.86 green:0.15 blue:0.15 alpha:1.0].CGColor;
    self.alertCard.hidden = YES;
    self.alertLabel = [self makeLabelWithSize:14 bold:NO color:[UIColor colorWithRed:1.0 green:0.80 blue:0.80 alpha:1.0]];
    [self.alertCard addSubview:self.alertLabel];
    self.dismissAlertBtn = [self makeButtonWithTitle:@"Dismiss Alerts"
                                               color:[UIColor colorWithRed:0.55 green:0.12 blue:0.12 alpha:1.0]
                                              action:@selector(dismissAlertsTapped)];
    [self.alertCard addSubview:self.dismissAlertBtn];

    self.cameraCard = [self makeCard];
    self.cameraCard.hidden = YES;
    self.cameraView = [[UIImageView alloc] initWithFrame:CGRectZero];
    self.cameraView.contentMode = UIViewContentModeScaleAspectFit;
    self.cameraView.backgroundColor = [UIColor blackColor];
    self.cameraView.layer.cornerRadius = 8.0;
    self.cameraView.clipsToBounds = YES;
    [self.cameraCard addSubview:self.cameraView];

    self.spaghettiCard = [self makeCard];
    self.spaghettiLabel = [self makeLabelWithSize:14 bold:YES color:[UIColor whiteColor]];
    self.spaghettiLabel.text = @"Anti-Spaghetti: OFF";
    [self.spaghettiCard addSubview:self.spaghettiLabel];
    self.spaghettiAutoBtn = [self makeButtonWithTitle:@"Auto-Pause: OFF"
                                                color:[UIColor colorWithRed:0.20 green:0.25 blue:0.33 alpha:1.0]
                                               action:@selector(spaghettiToggleTapped)];
    self.spaghettiAutoBtn.titleLabel.font = [UIFont boldSystemFontOfSize:13.0];
    [self.spaghettiCard addSubview:self.spaghettiAutoBtn];

    self.progressCard = [self makeCard];
    self.jobLabel = [self makeLabelWithSize:15 bold:YES color:[UIColor whiteColor]];
    self.jobLabel.text = @"No active print";
    [self.progressCard addSubview:self.jobLabel];

    self.progressBar = [[UIProgressView alloc] initWithProgressViewStyle:UIProgressViewStyleDefault];
    self.progressBar.progressTintColor = [UIColor colorWithRed:0.13 green:0.77 blue:0.37 alpha:1.0];
    self.progressBar.trackTintColor = [UIColor colorWithRed:0.06 green:0.09 blue:0.16 alpha:1.0];
    [self.progressCard addSubview:self.progressBar];

    self.progressDetailLabel = [self makeLabelWithSize:14 bold:NO color:muted];
    self.progressDetailLabel.text = @"0% - Layer 0 / 0 - 0m left";
    [self.progressCard addSubview:self.progressDetailLabel];

    self.tempCard = [self makeCard];
    self.nozzleLabel = [self makeLabelWithSize:15 bold:YES color:[UIColor whiteColor]];
    self.nozzleLabel.textAlignment = NSTextAlignmentCenter;
    self.nozzleLabel.text = @"Nozzle\n0 / 0";
    [self.tempCard addSubview:self.nozzleLabel];

    self.bedLabel = [self makeLabelWithSize:15 bold:YES color:[UIColor whiteColor]];
    self.bedLabel.textAlignment = NSTextAlignmentCenter;
    self.bedLabel.text = @"Bed\n0 / 0";
    [self.tempCard addSubview:self.bedLabel];

    self.chamberLabel = [self makeLabelWithSize:15 bold:YES color:[UIColor whiteColor]];
    self.chamberLabel.textAlignment = NSTextAlignmentCenter;
    self.chamberLabel.text = @"Chamber\n0";
    [self.tempCard addSubview:self.chamberLabel];

    self.controlsCard = [self makeCard];
    self.pauseBtn = [self makeButtonWithTitle:@"Pause" color:[UIColor colorWithRed:0.85 green:0.47 blue:0.02 alpha:1.0] action:@selector(pauseTapped)];
    self.resumeBtn = [self makeButtonWithTitle:@"Resume" color:[UIColor colorWithRed:0.09 green:0.64 blue:0.29 alpha:1.0] action:@selector(resumeTapped)];
    self.stopBtn = [self makeButtonWithTitle:@"Stop" color:[UIColor colorWithRed:0.86 green:0.15 blue:0.15 alpha:1.0] action:@selector(stopTapped)];
    self.lightBtn = [self makeButtonWithTitle:@"Light: OFF" color:[UIColor colorWithRed:0.20 green:0.25 blue:0.33 alpha:1.0] action:@selector(lightTapped)];
    self.refreshBtn = [self makeButtonWithTitle:@"Refresh" color:[UIColor colorWithRed:0.20 green:0.25 blue:0.33 alpha:1.0] action:@selector(refreshTapped)];
    self.autoDimBtn = [self makeButtonWithTitle:(self.autoDimEnabled ? @"Auto-Dim: ON" : @"Auto-Dim: OFF")
                                          color:(self.autoDimEnabled ? [UIColor colorWithRed:0.15 green:0.39 blue:0.92 alpha:1.0]
                                                                     : [UIColor colorWithRed:0.20 green:0.25 blue:0.33 alpha:1.0])
                                         action:@selector(autoDimToggleTapped)];
    [self.controlsCard addSubview:self.pauseBtn];
    [self.controlsCard addSubview:self.resumeBtn];
    [self.controlsCard addSubview:self.stopBtn];
    [self.controlsCard addSubview:self.lightBtn];
    [self.controlsCard addSubview:self.refreshBtn];
    [self.controlsCard addSubview:self.autoDimBtn];

    self.speedCard = [self makeCard];
    self.speedControl = [[UISegmentedControl alloc] initWithItems:@[@"Silent", @"Standard", @"Sport", @"Ludicrous"]];
    self.speedControl.selectedSegmentIndex = 1;
    self.speedControl.tintColor = [UIColor colorWithRed:0.15 green:0.39 blue:0.92 alpha:1.0];
    [self.speedControl setTitleTextAttributes:@{NSForegroundColorAttributeName: [UIColor whiteColor]} forState:UIControlStateNormal];
    [self.speedControl addTarget:self action:@selector(speedChanged:) forControlEvents:UIControlEventValueChanged];
    [self.speedCard addSubview:self.speedControl];

    self.preheatCard = [self makeCard];
    UIColor *slate = [UIColor colorWithRed:0.20 green:0.25 blue:0.33 alpha:1.0];
    self.plaBtn = [self makeButtonWithTitle:@"PLA (220/65)" color:slate action:@selector(preheatPLATapped)];
    self.petgBtn = [self makeButtonWithTitle:@"PETG (250/75)" color:slate action:@selector(preheatPETGTapped)];
    self.coolBtn = [self makeButtonWithTitle:@"Cooldown (0/0)" color:slate action:@selector(cooldownTapped)];
    [self.preheatCard addSubview:self.plaBtn];
    [self.preheatCard addSubview:self.petgBtn];
    [self.preheatCard addSubview:self.coolBtn];

    self.amsCard = [self makeCard];
    self.amsCard.hidden = YES;
    self.amsLabel = [self makeLabelWithSize:14 bold:NO color:[UIColor whiteColor]];
    [self.amsCard addSubview:self.amsLabel];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGFloat w = self.scrollView.bounds.size.width;
    CGFloat pad = 12.0;
    CGFloat gap = 8.0;
    CGFloat cw = w - pad * 2.0;
    CGFloat y = 8.0;

    self.connLabel.frame = CGRectMake(pad, y + 2, cw - 114, 20);
    self.stateBadge.frame = CGRectMake(w - pad - 106, y, 106, 24);
    y += 28.0 + gap;

    if (!self.alertCard.hidden) {
        CGSize sz = [self.alertLabel sizeThatFits:CGSizeMake(cw - 20, 200)];
        self.alertLabel.frame = CGRectMake(10, 8, cw - 20, sz.height);
        self.dismissAlertBtn.frame = CGRectMake(10, 14 + sz.height, cw - 20, 32);
        self.alertCard.frame = CGRectMake(pad, y, cw, 54 + sz.height);
        y += self.alertCard.frame.size.height + gap;
    }

    if (!self.cameraCard.hidden) {
        CGFloat camW = cw - 20;
        CGFloat camH = MIN(camW * 9.0 / 16.0, 220.0);
        self.cameraView.frame = CGRectMake(10, 8, camW, camH);
        self.cameraCard.frame = CGRectMake(pad, y, cw, camH + 16);
        y += self.cameraCard.frame.size.height + gap;
    }

    self.spaghettiCard.frame = CGRectMake(pad, y, cw, 44);
    self.spaghettiLabel.frame = CGRectMake(10, 4, cw - 154, 36);
    self.spaghettiAutoBtn.frame = CGRectMake(cw - 140, 6, 130, 32);
    y += 44.0 + gap;

    self.progressCard.frame = CGRectMake(pad, y, cw, 74);
    self.jobLabel.frame = CGRectMake(10, 8, cw - 20, 22);
    self.progressBar.frame = CGRectMake(10, 36, cw - 20, 8);
    self.progressDetailLabel.frame = CGRectMake(10, 48, cw - 20, 18);
    y += 74.0 + gap;

    self.tempCard.frame = CGRectMake(pad, y, cw, 56);
    CGFloat col3 = (cw - 20) / 3.0;
    self.nozzleLabel.frame = CGRectMake(10, 6, col3, 44);
    self.bedLabel.frame = CGRectMake(10 + col3, 6, col3, 44);
    self.chamberLabel.frame = CGRectMake(10 + col3 * 2.0, 6, col3, 44);
    y += 56.0 + gap;

    self.controlsCard.frame = CGRectMake(pad, y, cw, 100);
    CGFloat bw3 = (cw - 20 - 16) / 3.0;
    self.pauseBtn.frame = CGRectMake(10, 8, bw3, 38);
    self.resumeBtn.frame = CGRectMake(10 + bw3 + 8, 8, bw3, 38);
    self.stopBtn.frame = CGRectMake(10 + (bw3 + 8) * 2.0, 8, bw3, 38);
    self.lightBtn.frame = CGRectMake(10, 54, bw3, 38);
    self.refreshBtn.frame = CGRectMake(10 + bw3 + 8, 54, bw3, 38);
    self.autoDimBtn.frame = CGRectMake(10 + (bw3 + 8) * 2.0, 54, bw3, 38);
    y += 100.0 + gap;

    self.speedCard.frame = CGRectMake(pad, y, cw, 48);
    self.speedControl.frame = CGRectMake(10, 8, cw - 20, 32);
    y += 48.0 + gap;

    self.preheatCard.frame = CGRectMake(pad, y, cw, 52);
    self.plaBtn.frame = CGRectMake(10, 8, bw3, 36);
    self.petgBtn.frame = CGRectMake(10 + bw3 + 8, 8, bw3, 36);
    self.coolBtn.frame = CGRectMake(10 + (bw3 + 8) * 2.0, 8, bw3, 36);
    y += 52.0 + gap;

    if (!self.amsCard.hidden) {
        CGSize asz = [self.amsLabel sizeThatFits:CGSizeMake(cw - 20, 120)];
        self.amsLabel.frame = CGRectMake(10, 8, cw - 20, asz.height);
        self.amsCard.frame = CGRectMake(pad, y, cw, asz.height + 16);
        y += self.amsCard.frame.size.height + gap;
    }

    self.scrollView.contentSize = CGSizeMake(w, y);
}

- (void)startPolling {
    [self.pollTimer invalidate];
    self.pollTimer = [NSTimer scheduledTimerWithTimeInterval:2.0
                                                      target:self
                                                    selector:@selector(pollStatus)
                                                    userInfo:nil
                                                     repeats:YES];
    [self pollStatus];
}

- (void)pollCameraFrame {
    if (!self.cameraAvailable) return;
    NSString *urlStr = [NSString stringWithFormat:@"%@/api/camera.jpg?t=%.0f", [self bridgeURL], [[NSDate date] timeIntervalSince1970] * 1000.0];
    NSURL *url = [NSURL URLWithString:urlStr];
    if (!url) return;

    [[[NSURLSession sharedSession] dataTaskWithURL:url completionHandler:^(NSData *data, NSURLResponse *resp, NSError *err) {
        if (err || !data) return;
        UIImage *img = [UIImage imageWithData:data];
        if (!img) return;
        dispatch_async(dispatch_get_main_queue(), ^{
            self.cameraView.image = img;
        });
    }] resume];
}

- (void)pollStatus {
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@/api/status", [self bridgeURL]]];
    if (!url) return;

    NSURLSessionDataTask *task = [[NSURLSession sharedSession] dataTaskWithURL:url completionHandler:^(NSData *data, NSURLResponse *resp, NSError *err) {
        if (err || !data) {
            dispatch_async(dispatch_get_main_queue(), ^{
                self.connLabel.text = [NSString stringWithFormat:@"Bridge offline (%@)", [self bridgeURL]];
            });
            return;
        }
        NSDictionary *d = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
        if (![d isKindOfClass:[NSDictionary class]]) return;
        dispatch_async(dispatch_get_main_queue(), ^{
            [self applyStatus:d];
        });
    }];
    [task resume];
}

- (void)applyStatus:(NSDictionary *)d {
    self.title = d[@"printer_name"] ?: @"Bambu P1S";
    BOOL mqttOK = [d[@"mqtt_connected"] boolValue];
    id ageObj = d[@"last_update_sec"];
    NSString *ageStr = (ageObj && ageObj != [NSNull null]) ? [NSString stringWithFormat:@" (%@s ago)", ageObj] : @"";
    self.connLabel.text = [NSString stringWithFormat:@"%@%@", mqttOK ? @"Cloud MQTT Connected" : @"Reconnecting to Cloud...", ageStr];

    self.cameraAvailable = [d[@"camera_available"] boolValue];
    self.cameraCard.hidden = !self.cameraAvailable;
    if (self.cameraAvailable && !self.isScreenDimmed) {
        [self pollCameraFrame];
    }

    NSDictionary *sp = d[@"spaghetti"];
    if ([sp isKindOfClass:[NSDictionary class]]) {
        NSString *spStatus = sp[@"status"] ?: @"OFF";
        NSString *spDetail = sp[@"detail"] ?: @"";
        BOOL autoPause = [sp[@"auto_pause"] boolValue];
        self.spaghettiLabel.text = [NSString stringWithFormat:@"Spaghetti: %@ - %@", spStatus, spDetail];
        if ([spStatus isEqualToString:@"WARNING"] || [spStatus isEqualToString:@"PAUSED"]) {
            self.spaghettiLabel.textColor = [UIColor colorWithRed:1.0 green:0.45 blue:0.45 alpha:1.0];
        } else if ([spStatus isEqualToString:@"MONITORING"]) {
            self.spaghettiLabel.textColor = [UIColor colorWithRed:0.30 green:0.90 blue:0.50 alpha:1.0];
        } else {
            self.spaghettiLabel.textColor = [UIColor colorWithRed:0.75 green:0.80 blue:0.86 alpha:1.0];
        }
        [self.spaghettiAutoBtn setTitle:(autoPause ? @"Auto-Pause: ON" : @"Auto-Pause: OFF") forState:UIControlStateNormal];
        self.spaghettiAutoBtn.backgroundColor = autoPause ? [UIColor colorWithRed:0.15 green:0.39 blue:0.92 alpha:1.0]
                                                          : [UIColor colorWithRed:0.20 green:0.25 blue:0.33 alpha:1.0];
    }

    NSString *st = d[@"gcode_state"] ?: @"UNKNOWN";
    self.stateBadge.text = st;
    if ([st isEqualToString:@"RUNNING"]) {
        self.stateBadge.backgroundColor = [UIColor colorWithRed:0.09 green:0.64 blue:0.29 alpha:1.0];
    } else if ([st isEqualToString:@"PAUSE"]) {
        self.stateBadge.backgroundColor = [UIColor colorWithRed:0.85 green:0.47 blue:0.02 alpha:1.0];
    } else if ([st isEqualToString:@"FAILED"]) {
        self.stateBadge.backgroundColor = [UIColor colorWithRed:0.86 green:0.15 blue:0.15 alpha:1.0];
    } else if ([st isEqualToString:@"FINISH"]) {
        self.stateBadge.backgroundColor = [UIColor colorWithRed:0.15 green:0.39 blue:0.92 alpha:1.0];
    } else {
        self.stateBadge.backgroundColor = [UIColor colorWithRed:0.20 green:0.25 blue:0.33 alpha:1.0];
    }

    NSString *job = d[@"subtask_name"];
    self.jobLabel.text = (job.length > 0) ? job : @"No active print";
    float pct = [d[@"mc_percent"] floatValue];
    self.progressBar.progress = pct / 100.0f;
    NSInteger mins = [d[@"mc_remaining_time"] integerValue];
    NSString *eta = (mins >= 60) ? [NSString stringWithFormat:@"%ldh %ldm", (long)(mins / 60), (long)(mins % 60)]
                                 : [NSString stringWithFormat:@"%ldm", (long)mins];
    self.progressDetailLabel.text = [NSString stringWithFormat:@"%.0f%% - Layer %@ / %@ - %@ left",
                                     pct, d[@"layer_num"] ?: @0, d[@"total_layer_num"] ?: @0, eta];

    self.nozzleLabel.text = [NSString stringWithFormat:@"Nozzle\n%@ / %@", d[@"nozzle_temper"] ?: @0, d[@"nozzle_target_temper"] ?: @0];
    self.bedLabel.text = [NSString stringWithFormat:@"Bed\n%@ / %@", d[@"bed_temper"] ?: @0, d[@"bed_target_temper"] ?: @0];
    self.chamberLabel.text = [NSString stringWithFormat:@"Chamber\n%@", d[@"chamber_temper"] ?: @0];

    self.currentLightMode = d[@"chamber_light"] ?: @"off";
    BOOL lightOn = [self.currentLightMode isEqualToString:@"on"];
    [self.lightBtn setTitle:(lightOn ? @"Light: ON" : @"Light: OFF") forState:UIControlStateNormal];
    self.lightBtn.backgroundColor = lightOn ? [UIColor colorWithRed:0.15 green:0.39 blue:0.92 alpha:1.0]
                                            : [UIColor colorWithRed:0.20 green:0.25 blue:0.33 alpha:1.0];

    NSInteger spd = [d[@"spd_lvl"] integerValue];
    if (spd >= 1 && spd <= 4) {
        self.speedControl.selectedSegmentIndex = spd - 1;
    }

    NSArray *alerts = d[@"alerts"];
    BOOL hasAlerts = ([alerts isKindOfClass:[NSArray class]] && alerts.count > 0);
    if (hasAlerts) {
        NSMutableArray *lines = [NSMutableArray array];
        for (NSDictionary *a in alerts) {
            [lines addObject:[NSString stringWithFormat:@"%@ - %@: %@", a[@"time"] ?: @"", a[@"title"] ?: @"", a[@"message"] ?: @""]];
        }
        self.alertLabel.text = [lines componentsJoinedByString:@"\n"];
        self.alertCard.hidden = NO;
    } else {
        self.alertCard.hidden = YES;
    }

    NSArray *trays = d[@"ams_trays"];
    if ([trays isKindOfClass:[NSArray class]] && trays.count > 0) {
        NSMutableArray *items = [NSMutableArray array];
        for (NSDictionary *t in trays) {
            [items addObject:[NSString stringWithFormat:@"%@: %@", t[@"slot"] ?: @"", t[@"type"] ?: @""]];
        }
        self.amsLabel.text = [NSString stringWithFormat:@"Loaded Filament: %@", [items componentsJoinedByString:@"  |  "]];
        self.amsCard.hidden = NO;
    } else {
        self.amsCard.hidden = YES;
    }

    [self updateAutoDimForState:st hasAlerts:hasAlerts];
    [self.view setNeedsLayout];
}

- (void)sendCommand:(NSDictionary *)payload {
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@/api/command", [self bridgeURL]]];
    if (!url) return;
    NSMutableURLRequest *req = [NSMutableURLRequest requestWithURL:url];
    req.HTTPMethod = @"POST";
    [req setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    req.HTTPBody = [NSJSONSerialization dataWithJSONObject:payload options:0 error:nil];

    [[[NSURLSession sharedSession] dataTaskWithRequest:req completionHandler:^(NSData *data, NSURLResponse *resp, NSError *err) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self pollStatus];
        });
    }] resume];
}

- (void)pauseTapped { [self sendCommand:@{@"command": @"pause"}]; }
- (void)resumeTapped { [self sendCommand:@{@"command": @"resume"}]; }
- (void)refreshTapped { [self sendCommand:@{@"command": @"refresh"}]; }
- (void)spaghettiToggleTapped { [self sendCommand:@{@"command": @"spaghetti_toggle"}]; }

- (void)autoDimToggleTapped {
    self.autoDimEnabled = !self.autoDimEnabled;
    [[NSUserDefaults standardUserDefaults] setBool:self.autoDimEnabled forKey:kAutoDimKey];
    [self.autoDimBtn setTitle:(self.autoDimEnabled ? @"Auto-Dim: ON" : @"Auto-Dim: OFF") forState:UIControlStateNormal];
    self.autoDimBtn.backgroundColor = self.autoDimEnabled ? [UIColor colorWithRed:0.15 green:0.39 blue:0.92 alpha:1.0]
                                                          : [UIColor colorWithRed:0.20 green:0.25 blue:0.33 alpha:1.0];
    if (!self.autoDimEnabled) {
        [self wakeScreen];
    }
}

- (void)stopTapped {
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Stop Print?"
                                                                message:@"This will cancel the active print job."
                                                         preferredStyle:UIAlertControllerStyleAlert];
    [ac addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Stop Print" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *a) {
        [self sendCommand:@{@"command": @"stop"}];
    }]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (void)lightTapped {
    NSString *next = [self.currentLightMode isEqualToString:@"on"] ? @"off" : @"on";
    [self sendCommand:@{@"command": @"light", @"mode": next}];
}

- (void)speedChanged:(UISegmentedControl *)sender {
    NSString *lvl = [NSString stringWithFormat:@"%ld", (long)(sender.selectedSegmentIndex + 1)];
    [self sendCommand:@{@"command": @"speed", @"level": lvl}];
}

- (void)preheatPLATapped {
    [self sendCommand:@{@"command": @"temp", @"target": @"nozzle", @"value": @220}];
    [self sendCommand:@{@"command": @"temp", @"target": @"bed", @"value": @65}];
}

- (void)preheatPETGTapped {
    [self sendCommand:@{@"command": @"temp", @"target": @"nozzle", @"value": @250}];
    [self sendCommand:@{@"command": @"temp", @"target": @"bed", @"value": @75}];
}

- (void)cooldownTapped {
    [self sendCommand:@{@"command": @"temp", @"target": @"nozzle", @"value": @0}];
    [self sendCommand:@{@"command": @"temp", @"target": @"bed", @"value": @0}];
}

- (void)dismissAlertsTapped {
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@/api/alerts/clear", [self bridgeURL]]];
    if (!url) return;
    NSMutableURLRequest *req = [NSMutableURLRequest requestWithURL:url];
    req.HTTPMethod = @"POST";
    [[[NSURLSession sharedSession] dataTaskWithRequest:req completionHandler:^(NSData *d, NSURLResponse *r, NSError *e) {
        dispatch_async(dispatch_get_main_queue(), ^{ [self pollStatus]; });
    }] resume];
}

- (void)promptForServerURL {
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Windows 11 Bridge URL"
                                                                message:@"Enter http://<W11-IP>:5055"
                                                         preferredStyle:UIAlertControllerStyleAlert];
    [ac addTextFieldWithConfigurationHandler:^(UITextField *tf) {
        tf.text = [self bridgeURL];
        tf.keyboardType = UIKeyboardTypeURL;
        tf.autocorrectionType = UITextAutocorrectionTypeNo;
    }];
    [ac addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Save" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        NSString *val = [ac.textFields.firstObject.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if (val.length > 0) {
            if ([val hasSuffix:@"/"]) val = [val substringToIndex:val.length - 1];
            [[NSUserDefaults standardUserDefaults] setObject:val forKey:kBridgeURLKey];
            [self pollStatus];
        }
    }]];
    [self presentViewController:ac animated:YES completion:nil];
}

@end
