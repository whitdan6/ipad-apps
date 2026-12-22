#import "RootViewController.h"
#import "TimeLimitManager.h"
#import "STParentTimeSettingsViewController.h"
#import <QuartzCore/QuartzCore.h>
#include "SDL.h"
#include "SDL_mixer.h"

#include <pthread.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

int supertux_main(int argc, char **argv);

static const CGFloat kTopBarHeight = 36.0;

@interface STHoldButton : UIView
@property (nonatomic, copy) void (^onPressedChanged)(BOOL pressed);
- (instancetype)initWithTitle:(NSString *)title idle:(UIColor *)idle active:(UIColor *)active;
- (void)reset;
@end

@implementation STHoldButton {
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
    (void)event;
    if (!_trackTouch) {
        _trackTouch = [touches anyObject];
        [self setPressed:YES];
    }
}
- (void)touchesEnded:(NSSet *)touches withEvent:(UIEvent *)event {
    (void)event;
    if (_trackTouch && [touches containsObject:_trackTouch]) [self reset];
}
- (void)touchesCancelled:(NSSet *)touches withEvent:(UIEvent *)event {
    (void)event;
    if (_trackTouch && [touches containsObject:_trackTouch]) [self reset];
}
@end

@interface STSteerPad : UIView
@property (nonatomic, copy) void (^onSteerChanged)(int dir);
- (void)reset;
@end

@implementation STSteerPad {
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
    [self setDir:(p.x < self.bounds.size.width * 0.5) ? -1 : 1];
}
- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event {
    (void)event;
    if (!_trackTouch) {
        _trackTouch = [touches anyObject];
        [self updateFromTouch:_trackTouch];
    }
}
- (void)touchesMoved:(NSSet *)touches withEvent:(UIEvent *)event {
    (void)event;
    if (_trackTouch && [touches containsObject:_trackTouch]) [self updateFromTouch:_trackTouch];
}
- (void)touchesEnded:(NSSet *)touches withEvent:(UIEvent *)event {
    (void)event;
    if (_trackTouch && [touches containsObject:_trackTouch]) [self reset];
}
- (void)touchesCancelled:(NSSet *)touches withEvent:(UIEvent *)event {
    (void)event;
    if (_trackTouch && [touches containsObject:_trackTouch]) [self reset];
}
@end

@interface RootViewController ()
@property (nonatomic, strong) CALayer *gameLayer;
@property (nonatomic, strong) UIView *topBar;
@property (nonatomic, strong) UILabel *timeBadgeLabel;
@property (nonatomic, strong) UIButton *pauseBtn;
@property (nonatomic, strong) UIButton *parentBtn;
@property (nonatomic, strong) UIView *lockOverlay;
@property (nonatomic, strong) UILabel *lockIcon;
@property (nonatomic, strong) UILabel *lockMsg;
@property (nonatomic, strong) UIButton *unlockBtn;
@property (nonatomic, strong) STSteerPad *steerPad;
@property (nonatomic, strong) STHoldButton *upBtn;
@property (nonatomic, strong) STHoldButton *downBtn;
@property (nonatomic, strong) STHoldButton *runBtn;
@property (nonatomic, strong) STHoldButton *jumpBtn;
@property (nonatomic, assign) BOOL gameStarted;
@property (nonatomic, assign) BOOL appActive;
@property (nonatomic, assign) BOOL parentModalOpen;
@property (nonatomic, assign) int steerDir;
- (void)updateTimeUI;
- (void)refreshRunState;
- (void)clearHeldInputs;
@end

static RootViewController *g_vc = nil;
static uint8_t *g_frameCopy = NULL;
static size_t g_frameBytes = 0;
static volatile int g_presentQueued = 0;

static void frame_callback(const void *bgraPixels, int width, int height) {
    if (!bgraPixels || width <= 0 || height <= 0) return;
    size_t bytes = (size_t)width * (size_t)height * 4;
    if (!g_frameCopy || g_frameBytes != bytes) {
        free(g_frameCopy);
        g_frameCopy = (uint8_t *)malloc(bytes);
        g_frameBytes = bytes;
    }
    if (!g_frameCopy) return;
    memcpy(g_frameCopy, bgraPixels, bytes);
    if (g_presentQueued) return;
    g_presentQueued = 1;
    int w = width;
    int h = height;
    dispatch_async(dispatch_get_main_queue(), ^{
        RootViewController *vc = g_vc;
        if (vc && g_frameCopy) {
            CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
            CGDataProviderRef provider = CGDataProviderCreateWithData(NULL, g_frameCopy, g_frameBytes, NULL);
            CGImageRef image = CGImageCreate((size_t)w, (size_t)h, 8, 32, (size_t)w * 4, cs,
                                             kCGBitmapByteOrder32Little | kCGImageAlphaNoneSkipFirst,
                                             provider, NULL, false, kCGRenderingIntentDefault);
            vc.gameLayer.contents = (__bridge id)image;
            if (image) CGImageRelease(image);
            CGDataProviderRelease(provider);
            CGColorSpaceRelease(cs);
        }
        g_presentQueued = 0;
    });
}

static void *game_thread(void *arg) {
    (void)arg;
    @autoreleasepool {
        NSString *dataDir = [[[NSBundle mainBundle] resourcePath] stringByAppendingPathComponent:@"data"];
        const char *home = NSHomeDirectory().fileSystemRepresentation;
        setenv("HOME", home, 1);
        chdir(home);

        char arg0[] = "SuperTux";
        char argD[] = "--datadir";
        char *dataPath = strdup(dataDir.fileSystemRepresentation);
        char *argv[] = { arg0, argD, dataPath, NULL };
        supertux_main(3, argv);
        free(dataPath);
    }
    return NULL;
}

@implementation RootViewController

- (BOOL)prefersStatusBarHidden { return YES; }
- (UIInterfaceOrientationMask)supportedInterfaceOrientations { return UIInterfaceOrientationMaskLandscape; }
- (BOOL)shouldAutorotate { return YES; }

- (UIColor *)idlePad { return [UIColor colorWithRed:0.06 green:0.12 blue:0.22 alpha:0.52]; }
- (UIColor *)activePad { return [UIColor colorWithRed:0.18 green:0.54 blue:0.88 alpha:0.82]; }

- (void)viewDidLoad {
    [super viewDidLoad];
    g_vc = self;
    self.view.backgroundColor = [UIColor blackColor];
    self.view.multipleTouchEnabled = YES;
    _appActive = YES;

    self.gameLayer = [CALayer layer];
    self.gameLayer.contentsGravity = kCAGravityResizeAspect;
    self.gameLayer.magnificationFilter = kCAFilterNearest;
    self.gameLayer.minificationFilter = kCAFilterNearest;
    [self.view.layer addSublayer:self.gameLayer];

    self.topBar = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, kTopBarHeight)];
    self.topBar.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.topBar.backgroundColor = [UIColor colorWithRed:0.04 green:0.06 blue:0.10 alpha:1.0];
    [self.view addSubview:self.topBar];

    UIView *sep = [[UIView alloc] initWithFrame:CGRectMake(0, kTopBarHeight - 1.0, self.view.bounds.size.width, 1.0)];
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

    self.pauseBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    self.pauseBtn.frame = CGRectMake(self.view.bounds.size.width - 196, 5, 84, 26);
    self.pauseBtn.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    self.pauseBtn.backgroundColor = [UIColor colorWithRed:0.18 green:0.46 blue:0.78 alpha:0.85];
    [self.pauseBtn setTitle:@"Pause" forState:UIControlStateNormal];
    [self.pauseBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.pauseBtn.titleLabel.font = [UIFont boldSystemFontOfSize:13];
    self.pauseBtn.layer.cornerRadius = 13;
    [self.pauseBtn addTarget:self action:@selector(pauseTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.topBar addSubview:self.pauseBtn];

    self.parentBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    self.parentBtn.frame = CGRectMake(self.view.bounds.size.width - 102, 5, 92, 26);
    self.parentBtn.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    self.parentBtn.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.16];
    [self.parentBtn setTitle:@"Parent" forState:UIControlStateNormal];
    [self.parentBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.parentBtn.titleLabel.font = [UIFont boldSystemFontOfSize:13];
    self.parentBtn.layer.cornerRadius = 13;
    [self.parentBtn addTarget:self action:@selector(parentTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.topBar addSubview:self.parentBtn];

    __weak typeof(self) weakSelf = self;
    self.steerPad = [[STSteerPad alloc] initWithFrame:CGRectZero];
    self.steerPad.onSteerChanged = ^(int dir) {
        RootViewController *s = weakSelf;
        if (!s) return;
        if (s.steerDir < 0) st_ios_push_key(SDLK_LEFT, 0);
        if (s.steerDir > 0) st_ios_push_key(SDLK_RIGHT, 0);
        s.steerDir = dir;
        if (dir < 0) st_ios_push_key(SDLK_LEFT, 1);
        if (dir > 0) st_ios_push_key(SDLK_RIGHT, 1);
    };
    [self.view addSubview:self.steerPad];

    self.upBtn = [[STHoldButton alloc] initWithTitle:@"UP" idle:[self idlePad] active:[self activePad]];
    self.upBtn.onPressedChanged = ^(BOOL pressed) { st_ios_push_key(SDLK_UP, pressed ? 1 : 0); };
    [self.view addSubview:self.upBtn];

    self.downBtn = [[STHoldButton alloc] initWithTitle:@"DOWN"
                                                 idle:[UIColor colorWithRed:0.62 green:0.18 blue:0.18 alpha:0.56]
                                               active:[UIColor colorWithRed:0.88 green:0.26 blue:0.26 alpha:0.86]];
    self.downBtn.onPressedChanged = ^(BOOL pressed) { st_ios_push_key(SDLK_DOWN, pressed ? 1 : 0); };
    [self.view addSubview:self.downBtn];

    self.runBtn = [[STHoldButton alloc] initWithTitle:@"RUN"
                                                 idle:[UIColor colorWithRed:0.10 green:0.46 blue:0.28 alpha:0.56]
                                               active:[UIColor colorWithRed:0.16 green:0.72 blue:0.42 alpha:0.86]];
    self.runBtn.onPressedChanged = ^(BOOL pressed) { st_ios_push_key(SDLK_LCTRL, pressed ? 1 : 0); };
    [self.view addSubview:self.runBtn];

    self.jumpBtn = [[STHoldButton alloc] initWithTitle:@"JUMP"
                                                  idle:[UIColor colorWithRed:0.14 green:0.38 blue:0.72 alpha:0.60]
                                                active:[UIColor colorWithRed:0.24 green:0.62 blue:0.96 alpha:0.88]];
    self.jumpBtn.onPressedChanged = ^(BOOL pressed) { st_ios_push_key(SDLK_SPACE, pressed ? 1 : 0); };
    [self.view addSubview:self.jumpBtn];

    self.lockOverlay = [[UIView alloc] initWithFrame:self.view.bounds];
    self.lockOverlay.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.lockOverlay.backgroundColor = [UIColor colorWithRed:0.04 green:0.05 blue:0.11 alpha:0.97];
    self.lockOverlay.hidden = YES;
    [self.view addSubview:self.lockOverlay];

    self.lockIcon = [[UILabel alloc] initWithFrame:CGRectZero];
    self.lockIcon.text = @"⏰";
    self.lockIcon.font = [UIFont systemFontOfSize:72];
    self.lockIcon.textAlignment = NSTextAlignmentCenter;
    [self.lockOverlay addSubview:self.lockIcon];

    self.lockMsg = [[UILabel alloc] initWithFrame:CGRectZero];
    self.lockMsg.text = @"Great job playing SuperTux today!\nYour daily time limit is up.";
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

    st_ios_set_frame_callback(frame_callback);
    st_ios_set_paused(1);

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
    self.pauseBtn.frame = CGRectMake(sz.width - 196, 5, 84, 26);
    self.parentBtn.frame = CGRectMake(sz.width - 102, 5, 92, 26);
    self.gameLayer.frame = CGRectMake(0, kTopBarHeight, sz.width, sz.height - kTopBarHeight);

    CGFloat padMargin = 22.0;
    CGFloat playBottom = sz.height;
    self.steerPad.frame = CGRectMake(padMargin, playBottom - 98.0 - padMargin, 224.0, 98.0);

    CGFloat btnW = 104.0;
    CGFloat btnH = 66.0;
    CGFloat gap = 12.0;
    self.upBtn.frame = CGRectMake(padMargin + (224.0 - btnW) * 0.5, CGRectGetMinY(self.steerPad.frame) - gap - btnH, btnW, btnH);

    CGFloat rightX = sz.width - padMargin - (btnW * 2.0 + gap);
    self.downBtn.frame = CGRectMake(rightX, playBottom - btnH - padMargin, btnW, btnH);
    self.runBtn.frame = CGRectMake(rightX + btnW + gap, playBottom - btnH - padMargin, btnW, btnH);
    self.jumpBtn.frame = CGRectMake(rightX, playBottom - btnH * 2.0 - gap - padMargin, btnW * 2.0 + gap, btnH);

    CGFloat cy = sz.height * 0.5;
    self.lockIcon.frame = CGRectMake(0, cy - 150, sz.width, 90);
    self.lockMsg.frame = CGRectMake(40, cy - 52, sz.width - 80, 96);
    self.unlockBtn.frame = CGRectMake((sz.width - 240) * 0.5, cy + 68, 240, 56);
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [UIApplication sharedApplication].idleTimerDisabled = YES;
    if (!self.gameStarted) {
        self.gameStarted = YES;
        pthread_t thread;
        pthread_create(&thread, NULL, game_thread, NULL);
        pthread_detach(thread);
    }
    [self refreshRunState];
}

- (void)setAppActive:(BOOL)active {
    // Assign the ivar directly. `self.appActive = active` calls this same
    // setter again, which recurses until the stack overflows on launch.
    _appActive = active;
    if (!active) [self clearHeldInputs];
    [self refreshRunState];
}

- (void)refreshRunState {
    BOOL locked = [[TimeLimitManager sharedManager] shouldLockAppNow];
    BOOL shouldRun = self.gameStarted && self.appActive && !self.parentModalOpen && !locked;
    st_ios_set_paused(shouldRun ? 0 : 1);
    st_ios_audio_set_paused(shouldRun ? 0 : 1);
    self.steerPad.hidden = locked;
    self.upBtn.hidden = locked;
    self.downBtn.hidden = locked;
    self.runBtn.hidden = locked;
    self.jumpBtn.hidden = locked;
}

- (CGRect)gameRect {
    CGRect b = CGRectMake(0, kTopBarHeight, self.view.bounds.size.width, self.view.bounds.size.height - kTopBarHeight);
    CGFloat scale = MIN(b.size.width / 640.0, b.size.height / 480.0);
    CGFloat w = 640.0 * scale;
    CGFloat h = 480.0 * scale;
    return CGRectMake((b.size.width - w) * 0.5, b.origin.y + (b.size.height - h) * 0.5, w, h);
}

- (void)clearHeldInputs {
    [self.steerPad reset];
    [self.upBtn reset];
    [self.downBtn reset];
    [self.runBtn reset];
    [self.jumpBtn reset];
}

- (void)pauseTapped {
    [self clearHeldInputs];
    st_ios_push_key(SDLK_ESCAPE, 1);
    st_ios_push_key(SDLK_ESCAPE, 0);
}

- (BOOL)inputBlocked {
    return self.parentModalOpen || [[TimeLimitManager sharedManager] shouldLockAppNow] || !self.lockOverlay.hidden;
}

- (void)sendMenuTap:(CGPoint)p pressed:(BOOL)pressed {
    CGRect g = [self gameRect];
    CGFloat x = (p.x - g.origin.x) * 640.0 / g.size.width;
    CGFloat y = (p.y - g.origin.y) * 480.0 / g.size.height;
    if (x < 0) x = 0;
    if (y < 0) y = 0;
    if (x > 639) x = 639;
    if (y > 479) y = 479;
    st_ios_push_mouse_move((int)x, (int)y);
    st_ios_push_mouse_button(SDL_BUTTON_LEFT, pressed ? 1 : 0, (int)x, (int)y);
}

- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event {
    (void)event;
    if ([self inputBlocked]) return;
    for (UITouch *touch in touches) {
        CGPoint p = [touch locationInView:self.view];
        if (p.y < kTopBarHeight) continue;
        [self sendMenuTap:p pressed:YES];
    }
}

- (void)touchesMoved:(NSSet *)touches withEvent:(UIEvent *)event {
    (void)event;
    if ([self inputBlocked]) return;
    UITouch *touch = [touches anyObject];
    if (!touch) return;
    CGPoint p = [touch locationInView:self.view];
    CGRect g = [self gameRect];
    CGFloat x = (p.x - g.origin.x) * 640.0 / g.size.width;
    CGFloat y = (p.y - g.origin.y) * 480.0 / g.size.height;
    if (x < 0) x = 0;
    if (y < 0) y = 0;
    if (x > 639) x = 639;
    if (y > 479) y = 479;
    st_ios_push_mouse_move((int)x, (int)y);
}

- (void)touchesEnded:(NSSet *)touches withEvent:(UIEvent *)event {
    (void)event;
    for (UITouch *touch in touches) {
        [self sendMenuTap:[touch locationInView:self.view] pressed:NO];
    }
}

- (void)touchesCancelled:(NSSet *)touches withEvent:(UIEvent *)event {
    (void)touches;
    (void)event;
    st_ios_push_mouse_button(SDL_BUTTON_LEFT, 0, 0, 0);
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
        [self clearHeldInputs];
        [self.view bringSubviewToFront:self.lockOverlay];
    }
    [self refreshRunState];
}

- (void)parentTapped {
    self.parentModalOpen = YES;
    [self clearHeldInputs];
    [self refreshRunState];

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
    [ac addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
        (void)action;
        RootViewController *s = weakSelf;
        if (!s) return;
        s.parentModalOpen = NO;
        [s refreshRunState];
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Unlock" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        (void)action;
        RootViewController *s = weakSelf;
        if (!s) return;
        NSString *pin = ac.textFields.firstObject.text ?: @"";
        if ([[TimeLimitManager sharedManager] verifyParentPIN:pin]) {
            STParentTimeSettingsViewController *pvc = [[STParentTimeSettingsViewController alloc] init];
            pvc.onSettingsChanged = ^{ [weakSelf updateTimeUI]; };
            pvc.onDismissed = ^{
                RootViewController *s2 = weakSelf;
                if (!s2) return;
                s2.parentModalOpen = NO;
                [s2 updateTimeUI];
            };
            [s presentViewController:pvc animated:YES completion:nil];
        } else {
            UIAlertController *bad = [UIAlertController alertControllerWithTitle:@"Incorrect PIN" message:nil preferredStyle:UIAlertControllerStyleAlert];
            [bad addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
                (void)a;
                RootViewController *s2 = weakSelf;
                if (!s2) return;
                s2.parentModalOpen = NO;
                [s2 refreshRunState];
            }]];
            [s presentViewController:bad animated:YES completion:nil];
        }
    }]];
    [self presentViewController:ac animated:YES completion:nil];
}

@end
