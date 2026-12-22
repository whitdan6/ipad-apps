#import "RootViewController.h"
#import "EAGLView.h"
#import "TimeLimitManager.h"
#import "TuxParentTimeSettingsViewController.h"
#import <CoreMotion/CoreMotion.h>
#include "tux_bridge.h"

// Matches src/ios_shims/SDL2/SDL.h
static const unsigned int kKeySpace = ' ';
static const unsigned int kKeyRight = 0x4000004F;
static const unsigned int kKeyLeft  = 0x40000050;
static const unsigned int kKeyDown  = 0x40000051;
static const unsigned int kKeyUp    = 0x40000052;

static NSString * const kControlModeKey = @"tuxracer_use_tilt";

// Passes touches outside subviews through to EAGLView
@interface TuxPassthroughView : UIView
@end
@implementation TuxPassthroughView
- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *hit = [super hitTest:point withEvent:event];
    return (hit == self) ? nil : hit;
}
@end

// Drag-friendly left/right steering pad
@interface TuxSteerPad : UIView
@property (nonatomic, copy) void (^onSteerChanged)(int dir); // -1, 0, +1
@end
@implementation TuxSteerPad {
    UILabel *_leftLbl;
    UILabel *_rightLbl;
    UITouch *_trackTouch;
    int _currentDir;
}
- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.multipleTouchEnabled = NO;
        self.backgroundColor = [UIColor clearColor];
        _leftLbl = [self makeHalf:@"◀"];
        _rightLbl = [self makeHalf:@"▶"];
        [self addSubview:_leftLbl];
        [self addSubview:_rightLbl];
    }
    return self;
}
- (UILabel *)makeHalf:(NSString *)glyph {
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectZero];
    l.text = glyph;
    l.textAlignment = NSTextAlignmentCenter;
    l.font = [UIFont boldSystemFontOfSize:34];
    l.textColor = [UIColor colorWithWhite:1.0 alpha:0.92];
    l.backgroundColor = [UIColor colorWithRed:0.06 green:0.12 blue:0.22 alpha:0.52];
    l.layer.cornerRadius = 16;
    l.layer.masksToBounds = YES;
    l.layer.borderWidth = 2.0;
    l.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.35].CGColor;
    return l;
}
- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat gap = 12.0;
    CGFloat w = (self.bounds.size.width - gap) * 0.5;
    CGFloat h = self.bounds.size.height;
    _leftLbl.frame = CGRectMake(0, 0, w, h);
    _rightLbl.frame = CGRectMake(w + gap, 0, w, h);
}
- (void)setDir:(int)dir {
    if (dir == _currentDir) return;
    _currentDir = dir;
    UIColor *idle = [UIColor colorWithRed:0.06 green:0.12 blue:0.22 alpha:0.52];
    UIColor *active = [UIColor colorWithRed:0.18 green:0.54 blue:0.88 alpha:0.82];
    _leftLbl.backgroundColor = (dir < 0) ? active : idle;
    _rightLbl.backgroundColor = (dir > 0) ? active : idle;
    if (self.onSteerChanged) self.onSteerChanged(dir);
}
- (void)reset {
    _trackTouch = nil;
    [self setDir:0];
}
- (void)updateFromTouch:(UITouch *)t {
    CGPoint p = [t locationInView:self];
    CGFloat mid = self.bounds.size.width * 0.5;
    [self setDir:(p.x < mid) ? -1 : 1];
}
- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event {
    if (!_trackTouch) {
        _trackTouch = [touches anyObject];
        [self updateFromTouch:_trackTouch];
    }
}
- (void)touchesMoved:(NSSet *)touches withEvent:(UIEvent *)event {
    if (_trackTouch && [touches containsObject:_trackTouch]) {
        [self updateFromTouch:_trackTouch];
    }
}
- (void)touchesEnded:(NSSet *)touches withEvent:(UIEvent *)event {
    if (_trackTouch && [touches containsObject:_trackTouch]) {
        [self reset];
    }
}
- (void)touchesCancelled:(NSSet *)touches withEvent:(UIEvent *)event {
    if (_trackTouch && [touches containsObject:_trackTouch]) {
        [self reset];
    }
}
@end

// Holdable translucent action button
@interface TuxHoldButton : UIView
@property (nonatomic, copy) void (^onPressedChanged)(BOOL pressed);
@end
@implementation TuxHoldButton {
    UILabel *_label;
    UIColor *_idleColor;
    UIColor *_activeColor;
    UITouch *_trackTouch;
    BOOL _pressed;
}
- (instancetype)initWithTitle:(NSString *)title idle:(UIColor *)idle active:(UIColor *)active {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        _idleColor = idle;
        _activeColor = active;
        self.backgroundColor = idle;
        self.layer.cornerRadius = 16;
        self.layer.borderWidth = 2.0;
        self.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.35].CGColor;
        _label = [[UILabel alloc] initWithFrame:CGRectZero];
        _label.text = title;
        _label.textAlignment = NSTextAlignmentCenter;
        _label.font = [UIFont boldSystemFontOfSize:18];
        _label.textColor = [UIColor colorWithWhite:1.0 alpha:0.95];
        [self addSubview:_label];
    }
    return self;
}
- (void)layoutSubviews {
    [super layoutSubviews];
    _label.frame = self.bounds;
}
- (void)setPressed:(BOOL)p {
    if (p == _pressed) return;
    _pressed = p;
    self.backgroundColor = p ? _activeColor : _idleColor;
    if (self.onPressedChanged) self.onPressedChanged(p);
}
- (void)reset {
    _trackTouch = nil;
    [self setPressed:NO];
}
- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event {
    if (!_trackTouch) {
        _trackTouch = [touches anyObject];
        [self setPressed:YES];
    }
}
- (void)touchesEnded:(NSSet *)touches withEvent:(UIEvent *)event {
    if (_trackTouch && [touches containsObject:_trackTouch]) {
        [self reset];
    }
}
- (void)touchesCancelled:(NSSet *)touches withEvent:(UIEvent *)event {
    if (_trackTouch && [touches containsObject:_trackTouch]) {
        [self reset];
    }
}
@end

@implementation RootViewController {
    UIView *_topBar;
    UILabel *_timeBadgeLabel;
    UIButton *_controlsBtn;
    UIButton *_pauseBtn;
    UIButton *_parentBtn;

    EAGLView *_glView;

    TuxPassthroughView *_touchOverlay;
    TuxSteerPad *_steerPad;
    TuxHoldButton *_fastBtn;
    TuxHoldButton *_brakeBtn;
    TuxHoldButton *_jumpBtn;

    UIView *_lockOverlay;
    UILabel *_lockIcon;
    UILabel *_lockMsg;
    UIButton *_unlockBtn;

    CMMotionManager *_motionManager;
    BOOL _useTilt;
    BOOL _glStarted;
    BOOL _appActive;
    BOOL _parentModalOpen;
    BOOL _lastRacing;
    BOOL _lastPaused;
    int _lastSteerDir;
}

static const CGFloat kTopBarHeight = 36.0;

- (void)loadView {
    CGSize screen = [UIScreen mainScreen].bounds.size;
    CGFloat w = MAX(screen.width, screen.height);
    CGFloat h = MIN(screen.width, screen.height);

    UIView *container = [[UIView alloc] initWithFrame:CGRectMake(0, 0, w, h)];
    container.backgroundColor = [UIColor blackColor];
    container.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;

    // Top 36pt parental-control bar
    _topBar = [[UIView alloc] initWithFrame:CGRectMake(0, 0, w, kTopBarHeight)];
    _topBar.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    _topBar.backgroundColor = [UIColor colorWithRed:0.04 green:0.06 blue:0.10 alpha:1.0];
    [container addSubview:_topBar];

    UIView *sep = [[UIView alloc] initWithFrame:CGRectMake(0, kTopBarHeight - 1.0, w, 1.0)];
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

    _useTilt = [[NSUserDefaults standardUserDefaults] boolForKey:kControlModeKey];

    _controlsBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    _controlsBtn.frame = CGRectMake(132, 5, 136, 26);
    _controlsBtn.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.16];
    [_controlsBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    _controlsBtn.titleLabel.font = [UIFont boldSystemFontOfSize:13];
    _controlsBtn.layer.cornerRadius = 13;
    [_controlsBtn addTarget:self action:@selector(toggleControlsTapped) forControlEvents:UIControlEventTouchUpInside];
    [_topBar addSubview:_controlsBtn];

    _pauseBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    _pauseBtn.frame = CGRectMake(w - 196, 5, 84, 26);
    _pauseBtn.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    _pauseBtn.backgroundColor = [UIColor colorWithRed:0.18 green:0.46 blue:0.78 alpha:0.85];
    [_pauseBtn setTitle:@"Pause" forState:UIControlStateNormal];
    [_pauseBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    _pauseBtn.titleLabel.font = [UIFont boldSystemFontOfSize:13];
    _pauseBtn.layer.cornerRadius = 13;
    _pauseBtn.hidden = YES;
    [_pauseBtn addTarget:self action:@selector(pauseTapped) forControlEvents:UIControlEventTouchUpInside];
    [_topBar addSubview:_pauseBtn];

    _parentBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    _parentBtn.frame = CGRectMake(w - 102, 5, 92, 26);
    _parentBtn.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    _parentBtn.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.16];
    [_parentBtn setTitle:@"Parent" forState:UIControlStateNormal];
    [_parentBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    _parentBtn.titleLabel.font = [UIFont boldSystemFontOfSize:13];
    _parentBtn.layer.cornerRadius = 13;
    [_parentBtn addTarget:self action:@selector(parentTapped) forControlEvents:UIControlEventTouchUpInside];
    [_topBar addSubview:_parentBtn];

    // OpenGL ES 1.1 game view
    _glView = [[EAGLView alloc] initWithFrame:CGRectMake(0, kTopBarHeight, w, h - kTopBarHeight)];
    _glView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [container addSubview:_glView];

    // Racing touch controls overlay (passes non-button touches through to EAGLView)
    _touchOverlay = [[TuxPassthroughView alloc] initWithFrame:_glView.frame];
    _touchOverlay.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    _touchOverlay.backgroundColor = [UIColor clearColor];
    _touchOverlay.multipleTouchEnabled = YES;
    _touchOverlay.hidden = YES;
    [container addSubview:_touchOverlay];

    __weak typeof(self) weakSelf = self;
    _steerPad = [[TuxSteerPad alloc] initWithFrame:CGRectZero];
    _steerPad.onSteerChanged = ^(int dir) {
        [weakSelf handleSteerDir:dir];
    };
    [_touchOverlay addSubview:_steerPad];

    _fastBtn = [[TuxHoldButton alloc] initWithTitle:@"FAST"
                                               idle:[UIColor colorWithRed:0.10 green:0.46 blue:0.28 alpha:0.56]
                                             active:[UIColor colorWithRed:0.16 green:0.72 blue:0.42 alpha:0.86]];
    _fastBtn.onPressedChanged = ^(BOOL pressed) {
        tux_key(kKeyUp, pressed ? 1 : 0);
    };
    [_touchOverlay addSubview:_fastBtn];

    _brakeBtn = [[TuxHoldButton alloc] initWithTitle:@"BRAKE"
                                                idle:[UIColor colorWithRed:0.62 green:0.18 blue:0.18 alpha:0.56]
                                              active:[UIColor colorWithRed:0.88 green:0.26 blue:0.26 alpha:0.86]];
    _brakeBtn.onPressedChanged = ^(BOOL pressed) {
        tux_key(kKeyDown, pressed ? 1 : 0);
    };
    [_touchOverlay addSubview:_brakeBtn];

    _jumpBtn = [[TuxHoldButton alloc] initWithTitle:@"JUMP"
                                               idle:[UIColor colorWithRed:0.14 green:0.38 blue:0.72 alpha:0.60]
                                             active:[UIColor colorWithRed:0.24 green:0.62 blue:0.96 alpha:0.88]];
    _jumpBtn.onPressedChanged = ^(BOOL pressed) {
        tux_key(kKeySpace, pressed ? 1 : 0);
    };
    [_touchOverlay addSubview:_jumpBtn];

    // Parental lock overlay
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
    _lockMsg.text = @"Great job playing Tux Racer today!\nYour daily time limit is up.";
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
    CGSize sz = self.view.bounds.size;
    _topBar.frame = CGRectMake(0, 0, sz.width, kTopBarHeight);
    _glView.frame = CGRectMake(0, kTopBarHeight, sz.width, sz.height - kTopBarHeight);
    _touchOverlay.frame = _glView.frame;

    CGSize osz = _touchOverlay.bounds.size;
    CGFloat padMargin = 22.0;
    _steerPad.frame = CGRectMake(padMargin, osz.height - 98.0 - padMargin, 224.0, 98.0);

    CGFloat btnW = 104.0;
    CGFloat btnH = 66.0;
    CGFloat gap = 12.0;
    CGFloat rightX = osz.width - padMargin - (btnW * 2.0 + gap);
    _brakeBtn.frame = CGRectMake(rightX, osz.height - btnH - padMargin, btnW, btnH);
    _fastBtn.frame = CGRectMake(rightX + btnW + gap, osz.height - btnH - padMargin, btnW, btnH);
    _jumpBtn.frame = CGRectMake(rightX, osz.height - btnH * 2.0 - gap - padMargin, btnW * 2.0 + gap, btnH);

    CGFloat cy = sz.height * 0.5;
    _lockIcon.frame = CGRectMake(0, cy - 150, sz.width, 90);
    _lockMsg.frame = CGRectMake(40, cy - 52, sz.width - 80, 96);
    _unlockBtn.frame = CGRectMake((sz.width - 240) * 0.5, cy + 68, 240, 56);
}

- (void)viewDidLoad {
    [super viewDidLoad];
    _motionManager = [[CMMotionManager alloc] init];
    _motionManager.accelerometerUpdateInterval = 1.0 / 50.0;
    _appActive = YES;

    __weak typeof(self) weakSelf = self;
    _glView.onBeforeFrame = ^{
        [weakSelf pollTiltIfNeeded];
    };
    _glView.onAfterFrame = ^{
        [weakSelf syncGameState];
    };

    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(updateTimeUI) name:TimeLimitDidUpdateNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(updateTimeUI) name:TimeLimitDidExpireNotification object:nil];

    [self updateControlsUI];
    [self updateTimeUI];
    [[TimeLimitManager sharedManager] startTicking];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [UIApplication sharedApplication].idleTimerDisabled = YES;
    if (!_glStarted) {
        _glStarted = [_glView setupGL];
    }
    [self updateRunState];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [_motionManager stopAccelerometerUpdates];
    [_glView tearDownGL];
}

- (void)setAppActive:(BOOL)active {
    _appActive = active;
    if (!active) {
        [self clearHeldInputs];
        if (tux_is_racing()) {
            tux_pause_if_racing();
        }
    }
    [self updateRunState];
}

- (void)updateRunState {
    BOOL locked = [[TimeLimitManager sharedManager] shouldLockAppNow];
    BOOL shouldRun = _glStarted && _appActive && !_parentModalOpen && !locked;
    if (shouldRun) {
        [_glView startRenderLoop];
        tux_audio_set_paused(0);
        if (_useTilt && _lastRacing && _motionManager.accelerometerAvailable && !_motionManager.accelerometerActive) {
            [_motionManager startAccelerometerUpdates];
        }
    } else {
        [_glView stopRenderLoop];
        tux_audio_set_paused(1);
        if (_motionManager.accelerometerActive) {
            [_motionManager stopAccelerometerUpdates];
        }
    }
}

- (void)handleSteerDir:(int)dir {
    if (dir == _lastSteerDir) return;
    if (_lastSteerDir < 0) tux_key(kKeyLeft, 0);
    if (_lastSteerDir > 0) tux_key(kKeyRight, 0);
    _lastSteerDir = dir;
    if (dir < 0) tux_key(kKeyLeft, 1);
    if (dir > 0) tux_key(kKeyRight, 1);
}

- (void)clearHeldInputs {
    [_steerPad reset];
    [_fastBtn reset];
    [_brakeBtn reset];
    [_jumpBtn reset];
    [self handleSteerDir:0];
    tux_key(kKeyUp, 0);
    tux_key(kKeyDown, 0);
    tux_key(kKeySpace, 0);
    tux_set_steer_axis(0.0f);
    tux_set_throttle_axis(0.0f);
}

- (void)pollTiltIfNeeded {
    if (!_useTilt || !_lastRacing) return;
    CMAccelerometerData *data = _motionManager.accelerometerData;
    if (!data) return;
    double ax = data.acceleration.x;
    double ay = data.acceleration.y;
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    UIInterfaceOrientation ori = [UIApplication sharedApplication].statusBarOrientation;
#pragma clang diagnostic pop
    double steer = 0.0;
    double pitch = 0.0;
    if (ori == UIInterfaceOrientationLandscapeLeft) {
        steer = ay;
        pitch = -ax;
    } else {
        steer = -ay;
        pitch = ax;
    }
    float sx = (float)(steer * 2.2);
    if (sx < -1.0f) sx = -1.0f;
    if (sx > 1.0f) sx = 1.0f;
    // Neutral holding angle ~40 deg (pitch ~ -0.65); tilt forward -> paddle (-1), back -> brake (+1)
    float sy = (float)((pitch + 0.65) * 2.4);
    if (sy < -1.0f) sy = -1.0f;
    if (sy > 1.0f) sy = 1.0f;
    tux_set_steer_axis(sx);
    tux_set_throttle_axis(sy);
}

- (void)syncGameState {
    BOOL racing = (tux_is_racing() != 0);
    BOOL paused = (tux_is_paused() != 0);
    if (racing != _lastRacing || paused != _lastPaused) {
        _lastRacing = racing;
        _lastPaused = paused;
        [TimeLimitManager sharedManager].isGameInProgress = racing;
        _pauseBtn.hidden = !(racing && !paused);
        _touchOverlay.hidden = !(racing && !paused);
        if (!racing || paused) {
            [self clearHeldInputs];
            if (_motionManager.accelerometerActive) {
                [_motionManager stopAccelerometerUpdates];
            }
        } else if (_useTilt && _motionManager.accelerometerAvailable && !_motionManager.accelerometerActive) {
            [_motionManager startAccelerometerUpdates];
        }
        [self updateControlsUI];
        [self updateTimeUI];
    }
}

- (void)updateControlsUI {
    [_controlsBtn setTitle:(_useTilt ? @"Controls: Tilt" : @"Controls: Touch") forState:UIControlStateNormal];
    _steerPad.hidden = _useTilt;
    _fastBtn.hidden = _useTilt;
    _brakeBtn.hidden = _useTilt;
    _jumpBtn.hidden = NO; // JUMP button is useful in both Touch and Tilt modes
}

- (void)toggleControlsTapped {
    _useTilt = !_useTilt;
    [[NSUserDefaults standardUserDefaults] setBool:_useTilt forKey:kControlModeKey];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [self clearHeldInputs];
    [self updateControlsUI];
    if (_useTilt && _lastRacing && _motionManager.accelerometerAvailable) {
        [_motionManager startAccelerometerUpdates];
    } else if (_motionManager.accelerometerActive) {
        [_motionManager stopAccelerometerUpdates];
    }
}

- (void)pauseTapped {
    [self clearHeldInputs];
    tux_pause_if_racing();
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
        [self clearHeldInputs];
        [self.view bringSubviewToFront:_lockOverlay];
    }
    if (locked != wasLocked) {
        [self updateRunState];
    }
}

- (void)parentTapped {
    _parentModalOpen = YES;
    [self clearHeldInputs];
    if (tux_is_racing()) {
        tux_pause_if_racing();
    }
    [self updateRunState];

    NSString *hint = [[TimeLimitManager sharedManager] hasCustomParentPIN] ? @"Enter Parent PIN:" : @"Enter Parent PIN (default: 1234):";
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Parent Access"
                                                               message:hint
                                                        preferredStyle:UIAlertControllerStyleAlert];
    [ac addTextFieldWithConfigurationHandler:^(UITextField *tf) {
        tf.keyboardType = UIKeyboardTypeNumberPad;
        tf.secureTextEntry = YES;
        tf.placeholder = @"PIN";
    }];
    __weak typeof(self) weakSelf = self;
    [ac addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
        __strong typeof(self) s = weakSelf;
        if (!s) return;
        s->_parentModalOpen = NO;
        [s updateRunState];
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Unlock" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        __strong typeof(self) s = weakSelf;
        if (!s) return;
        NSString *pin = ac.textFields.firstObject.text ?: @"";
        if ([[TimeLimitManager sharedManager] verifyParentPIN:pin]) {
            TuxParentTimeSettingsViewController *pvc = [[TuxParentTimeSettingsViewController alloc] init];
            pvc.onSettingsChanged = ^{
                [weakSelf updateTimeUI];
            };
            pvc.onDismissed = ^{
                __strong typeof(self) s2 = weakSelf;
                if (!s2) return;
                s2->_parentModalOpen = NO;
                [s2 updateTimeUI];
                [s2 updateRunState];
            };
            [s presentViewController:pvc animated:YES completion:nil];
        } else {
            UIAlertController *bad = [UIAlertController alertControllerWithTitle:@"Incorrect PIN" message:nil preferredStyle:UIAlertControllerStyleAlert];
            [bad addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull a) {
                __strong typeof(self) s2 = weakSelf;
                if (!s2) return;
                s2->_parentModalOpen = NO;
                [s2 updateRunState];
            }]];
            [s presentViewController:bad animated:YES completion:nil];
        }
    }]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (BOOL)prefersStatusBarHidden {
    return YES;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskLandscape;
}

- (BOOL)shouldAutorotate {
    return YES;
}

@end
