#import "GameViewController.h"
#import "GameView.h"
#import "JNBMultiplayerManager.h"
#import "JNBAssets.h"
#import "TimeLimitManager.h"
#import <QuartzCore/QuartzCore.h>

@interface GameViewController () <JNBMultiplayerDelegate>
@property (nonatomic, assign) JNBPlayMode playMode;
@property (nonatomic, assign) int mySlot;
@property (nonatomic, assign) int humanSlots;
@property (nonatomic, assign) int winScore;
@property (nonatomic, strong) GameView *gameView;
@property (nonatomic, strong) CADisplayLink *link;
@property (nonatomic, strong) NSMutableDictionary *remoteInput; /* slot -> "L,R,U" */
@property (nonatomic, strong) NSLock *inputLock;
@property (nonatomic, copy) NSString *pendingTick;
@property (nonatomic, assign) BOOL leaving;
@property (nonatomic, assign) CFTimeInterval lastTick;
@property (nonatomic, assign) CFTimeInterval accum;
@end

@implementation GameViewController

- (instancetype)initWithMode:(JNBPlayMode)mode
                     mySlot:(int)mySlot
                humanSlots:(int)humanSlots
                  winScore:(int)winScore {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _playMode = mode;
        _mySlot = mySlot;
        _humanSlots = MAX(1, MIN(4, humanSlots));
        _winScore = winScore > 0 ? winScore : 10;
        _remoteInput = [NSMutableDictionary dictionary];
        _inputLock = [[NSLock alloc] init];
    }
    return self;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskLandscape;
}

- (BOOL)prefersStatusBarHidden {
    return YES;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor blackColor];
    [[JNBAssets shared] loadMapId:[JNBAssets selectedMapId]];

    self.gameView = [[GameView alloc] initWithFrame:self.view.bounds];
    self.gameView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.gameView.mySlot = self.mySlot;
    self.gameView.humanSlots = self.humanSlots;
    self.gameView.winScore = self.winScore;
    [self.gameView resetMatch];
    [self.view addSubview:self.gameView];

    UIButton *back = [UIButton buttonWithType:UIButtonTypeCustom];
    back.frame = CGRectMake(12, 10, 64, 32);
    back.autoresizingMask = UIViewAutoresizingFlexibleRightMargin | UIViewAutoresizingFlexibleBottomMargin;
    [back setTitle:@"Menu" forState:UIControlStateNormal];
    [back setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [back setTitleColor:[UIColor colorWithWhite:1 alpha:0.7] forState:UIControlStateHighlighted];
    back.backgroundColor = [UIColor colorWithWhite:0 alpha:0.55];
    back.layer.cornerRadius = 8;
    back.titleLabel.font = [UIFont boldSystemFontOfSize:14];
    [back addTarget:self action:@selector(confirmExit) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:back];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [TimeLimitManager sharedManager].isGameInProgress = YES;
    [UIApplication sharedApplication].idleTimerDisabled = YES;
    if (self.playMode != JNBPlayModeSolo) {
        [JNBMultiplayerManager sharedManager].delegate = self;
    }
    if (!self.link) {
        self.lastTick = 0;
        self.accum = 0;
        self.link = [CADisplayLink displayLinkWithTarget:self selector:@selector(tick:)];
        [self.link addToRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];
    }
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [TimeLimitManager sharedManager].isGameInProgress = NO;
    [self.link invalidate];
    self.link = nil;
}

- (void)stepOnce {
    if (self.playMode == JNBPlayModeSolo) {
        [self.gameView applyLocalTouchToSlot:self.mySlot];
        [self.gameView stepSimulation];
        return;
    }

    if (self.playMode == JNBPlayModeLANHost) {
        [self.gameView applyLocalTouchToSlot:self.mySlot];
        [self.inputLock lock];
        NSDictionary *snap = [self.remoteInput copy];
        [self.inputLock unlock];
        [snap enumerateKeysAndObjectsUsingBlock:^(NSNumber *key, NSString *body, BOOL *stop) {
            NSArray *p = [body componentsSeparatedByString:@","];
            if (p.count < 3) return;
            [self.gameView setInputForSlot:key.intValue
                                      left:[p[0] intValue]
                                     right:[p[1] intValue]
                                        up:[p[2] intValue]];
        }];
        [self.gameView stepSimulation];
        NSString *pkt = [self.gameView encodeStatePacket];
        [[JNBMultiplayerManager sharedManager] sendToAll:pkt];
        return;
    }

    [self.gameView applyLocalTouchToSlot:self.mySlot];
    int L = self.gameView.touchLeft ? 1 : 0;
    int R = self.gameView.touchRight ? 1 : 0;
    int U = self.gameView.touchJump ? 1 : 0;
    NSString *inp = [NSString stringWithFormat:@"I|%d|%d,%d,%d", self.mySlot, L, R, U];
    [[JNBMultiplayerManager sharedManager] sendToHost:inp];

    [self.inputLock lock];
    NSString *tick = self.pendingTick;
    self.pendingTick = nil;
    [self.inputLock unlock];
    if (tick) {
        [self.gameView applyStatePacket:tick];
    }
}

- (void)tick:(CADisplayLink *)link {
    if (self.leaving) return;

    /* Original Jump n Bump runs at 60 Hz (intr_sysupdate). Keep physics
       on that clock even if a frame is late, so lag does not slow the game. */
    CFTimeInterval now = link.timestamp;
    if (self.lastTick <= 0) {
        self.lastTick = now;
        [self stepOnce];
        return;
    }
    CFTimeInterval dt = now - self.lastTick;
    self.lastTick = now;
    if (dt < 0) dt = 0;
    if (dt > 0.10) dt = 0.10;
    self.accum += dt;

    const CFTimeInterval step = 1.0 / 60.0;
    int n = 0;
    while (self.accum >= step && n < 3) {
        [self stepOnce];
        self.accum -= step;
        n++;
    }
    if (n == 0 && self.playMode == JNBPlayModeLANJoin) {
        [self stepOnce];
    }
}

- (void)confirmExit {
    if (self.gameView.winner >= 0) {
        [self leaveToMenu];
        return;
    }
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:nil
                                                                   message:@"Back to menu?"
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"No" style:UIAlertActionStyleCancel handler:nil]];
    __weak typeof(self) weakSelf = self;
    [alert addAction:[UIAlertAction actionWithTitle:@"Yes" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *a) {
        [weakSelf leaveToMenu];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)leaveToMenu {
    self.leaving = YES;
    [self.link invalidate];
    self.link = nil;
    [[JNBMultiplayerManager sharedManager] disconnect];
    [self.navigationController popToRootViewControllerAnimated:YES];
}

#pragma mark - JNBMultiplayerDelegate

- (void)jnbDidReceiveMessage:(NSString *)message fromPeer:(NSString *)peerName {
    (void)peerName;
    if ([message hasPrefix:@"I|"] && self.playMode == JNBPlayModeLANHost) {
        NSArray *parts = [message componentsSeparatedByString:@"|"];
        if (parts.count < 3) return;
        int slot = [parts[1] intValue];
        if (slot < 1 || slot > 3) return;
        [self.inputLock lock];
        self.remoteInput[@(slot)] = parts[2];
        [self.inputLock unlock];
    } else if ([message hasPrefix:@"T|"] && self.playMode == JNBPlayModeLANJoin) {
        [self.inputLock lock];
        self.pendingTick = message;
        [self.inputLock unlock];
    }
}

- (void)jnbDidDisconnect {
    if (self.playMode == JNBPlayModeSolo || self.leaving) return;
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Disconnected"
                                                                   message:@"LAN peer left."
                                                            preferredStyle:UIAlertControllerStyleAlert];
    __weak typeof(self) weakSelf = self;
    [alert addAction:[UIAlertAction actionWithTitle:@"Menu" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        [weakSelf leaveToMenu];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)jnbDiscoveryFailed:(NSString *)message {
    (void)message;
}

@end
