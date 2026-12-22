#import "GameViewController.h"
#import "EAGLView.h"
#import "LWMultiplayerManager.h"
#import "TimeLimitManager.h"
#import "liquid_api.h"
#import <mach/mach_time.h>
#import <unistd.h>

enum {
    kGameWidth = 800,
    kGameHeight = 480,
    kMaxPointers = 5,
    kGameSpeedUs = 7000
};

static uint64_t lw_now_us(void) {
    static mach_timebase_info_data_t info;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        mach_timebase_info(&info);
    });
    uint64_t t = mach_absolute_time();
    return (t * info.numer / info.denom) / 1000ULL;
}

@interface GameViewController () <EAGLViewTouchDelegate, LWMultiplayerDelegate>
@property (nonatomic, assign) LWPlayMode playMode;
@property (nonatomic, assign) int myTeam;
@property (nonatomic, assign) int mapId;
@property (nonatomic, assign) int seed;
@property (nonatomic, assign) int dotsPerTeam;
@property (nonatomic, assign) int timeLimit;
@property (nonatomic, copy) NSArray<NSString *> *owners;
@property (nonatomic, strong) EAGLView *glView;
@property (nonatomic, strong) UILabel *overlayLabel;
@property (nonatomic, assign) BOOL running;
@property (nonatomic, assign) BOOL paused;
@property (nonatomic, assign) BOOL gameFinished;
@property (nonatomic, assign) BOOL lostGame;
@property (nonatomic, assign) BOOL frozen;
@property (nonatomic, strong) NSThread *simThread;
@property (nonatomic, assign) int tickSeq;
@property (nonatomic, assign) NSTimeInterval startTime;
@end

@implementation GameViewController {
    short _xs[6][5];
    short _ys[6][5];
    BOOL _humanTeam[6];
    NSMutableDictionary *_remotePos; /* team -> NSString "x0,y0,..." */
    NSLock *_posLock;
}

- (instancetype)initSoloWithTeam:(int)team map:(int)map seed:(int)seed dots:(int)dots timeLimit:(int)timeLimit {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _playMode = LWPlayModeSolo;
        _myTeam = team;
        _mapId = map;
        _seed = seed;
        _dotsPerTeam = dots;
        _timeLimit = timeLimit;
        _owners = @[@"HOST", @"AI", @"AI", @"AI", @"AI", @"AI"];
        NSMutableArray *o = [NSMutableArray arrayWithArray:_owners];
        for (int i = 0; i < 6; i++) o[i] = @"AI";
        o[team] = @"HOST";
        _owners = o;
    }
    return self;
}

- (instancetype)initLANWithMode:(LWPlayMode)mode
                          team:(int)team
                           map:(int)map
                          seed:(int)seed
                          dots:(int)dots
                     timeLimit:(int)timeLimit
                       owners:(NSArray<NSString *> *)owners {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _playMode = mode;
        _myTeam = team;
        _mapId = map;
        _seed = seed;
        _dotsPerTeam = dots;
        _timeLimit = timeLimit;
        _owners = [owners copy] ?: @[];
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
    _posLock = [[NSLock alloc] init];
    _remotePos = [NSMutableDictionary dictionary];

    for (int p = 0; p < 6; p++) {
        _humanTeam[p] = NO;
        for (int i = 0; i < 5; i++) {
            _xs[p][i] = -1;
            _ys[p][i] = -1;
        }
    }
    const int ydis = 50;
    const int xdis = 20;
    _xs[0][0] = xdis;              _ys[0][0] = ydis;
    _xs[1][0] = xdis;              _ys[1][0] = kGameHeight - ydis;
    _xs[2][0] = kGameWidth / 2;    _ys[2][0] = ydis;
    _xs[3][0] = kGameWidth / 2;    _ys[3][0] = kGameHeight - ydis;
    _xs[4][0] = kGameWidth - xdis; _ys[4][0] = ydis;
    _xs[5][0] = kGameWidth - xdis; _ys[5][0] = kGameHeight - ydis;

    for (int i = 0; i < 6 && i < (int)self.owners.count; i++) {
        NSString *o = self.owners[i];
        _humanTeam[i] = ![o isEqualToString:@"AI"];
    }

    self.glView = [[EAGLView alloc] initWithFrame:self.view.bounds];
    self.glView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.glView.touchDelegate = self;
    [self.view addSubview:self.glView];

    UIButton *back = [UIButton buttonWithType:UIButtonTypeCustom];
    [back setTitle:@"Menu" forState:UIControlStateNormal];
    [back setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    back.backgroundColor = [UIColor colorWithWhite:0.22 alpha:0.85];
    back.frame = CGRectMake(12, 12, 72, 36);
    back.layer.cornerRadius = 6;
    back.clipsToBounds = YES;
    [back addTarget:self action:@selector(confirmExit) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:back];

    self.overlayLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 360, 60)];
    self.overlayLabel.center = CGPointMake(CGRectGetMidX(self.view.bounds), CGRectGetMidY(self.view.bounds));
    self.overlayLabel.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleRightMargin |
                                         UIViewAutoresizingFlexibleTopMargin | UIViewAutoresizingFlexibleBottomMargin;
    self.overlayLabel.textAlignment = NSTextAlignmentCenter;
    self.overlayLabel.font = [UIFont boldSystemFontOfSize:28];
    self.overlayLabel.textColor = [UIColor whiteColor];
    self.overlayLabel.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.55];
    self.overlayLabel.hidden = YES;
    [self.view addSubview:self.overlayLabel];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [TimeLimitManager sharedManager].isGameInProgress = YES;
    if (self.simThread) return;

    if (self.playMode != LWPlayModeSolo) {
        [LWMultiplayerManager sharedManager].delegate = self;
    }

    NSString *assetRoot = [[[NSBundle mainBundle] resourcePath] stringByAppendingPathComponent:@"assets"];
    liquid_init([assetRoot fileSystemRepresentation]);
    liquid_create_game(self.myTeam, self.mapId, self.seed, self.dotsPerTeam);

    if (![self.glView setupGL]) {
        [self showOverlay:@"OpenGL failed" color:[UIColor redColor]];
        return;
    }

    self.running = YES;
    self.paused = NO;
    self.gameFinished = NO;
    self.lostGame = NO;
    self.frozen = NO;
    self.tickSeq = 0;
    self.startTime = [NSDate timeIntervalSinceReferenceDate];
    [self.glView startRenderLoop];

    self.simThread = [[NSThread alloc] initWithTarget:self selector:@selector(simLoop) object:nil];
    [self.simThread start];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [TimeLimitManager sharedManager].isGameInProgress = NO;
    [self stopGame];
    if (self.playMode != LWPlayModeSolo) {
        [[LWMultiplayerManager sharedManager] disconnect];
    }
}

- (void)stopGame {
    self.running = NO;
    [self.glView stopRenderLoop];
    while (self.simThread && !self.simThread.isFinished) {
        [NSThread sleepForTimeInterval:0.02];
    }
    self.simThread = nil;
    [self.glView makeCurrent];
    liquid_destroy_game();
    liquid_uninit();
    [self.glView tearDownGL];
}

- (void)regulateSpeed:(uint64_t)previousTimeUs totalDelayUs:(int)totalDelay {
    uint64_t now = lw_now_us();
    int64_t remain = (int64_t)totalDelay - (int64_t)(now - previousTimeUs);
    if (remain > 0) usleep((useconds_t)remain);
}

- (BOOL)isLAN {
    return self.playMode == LWPlayModeLANHost || self.playMode == LWPlayModeLANJoin;
}

- (NSString *)encodeMyPos {
    int me = self.myTeam;
    return [NSString stringWithFormat:@"P|%d|%d,%d,%d,%d,%d,%d,%d,%d,%d,%d",
            me,
            (int)_xs[me][0], (int)_ys[me][0],
            (int)_xs[me][1], (int)_ys[me][1],
            (int)_xs[me][2], (int)_ys[me][2],
            (int)_xs[me][3], (int)_ys[me][3],
            (int)_xs[me][4], (int)_ys[me][4]];
}

- (void)applyPosString:(NSString *)body forTeam:(int)team {
    NSArray *nums = [body componentsSeparatedByString:@","];
    if (nums.count < 10 || team < 0 || team > 5) return;
    for (int i = 0; i < 5; i++) {
        _xs[team][i] = (short)[nums[i * 2] intValue];
        _ys[team][i] = (short)[nums[i * 2 + 1] intValue];
    }
}

- (void)applyAllTeamsToEngine {
    for (int i = 0; i < 6; i++) {
        liquid_set_player_position(i, _xs[i], _ys[i]);
    }
}

- (void)stepEngineBurst {
    for (int i = 0; i < 10; i++) {
        uint64_t prev = lw_now_us();
        liquid_step_dots();
        [self regulateSpeed:prev totalDelayUs:kGameSpeedUs];
    }
}

- (void)updateAIForEmptyTeams {
    for (int p = 0; p < 6; p++) {
        if (_humanTeam[p]) continue;
        int nearestXY = liquid_get_nearest_dot(p, _xs[p][0], _ys[p][0]);
        _xs[p][0] = (short)(nearestXY >> 16);
        _ys[p][0] = (short)(nearestXY & 0xFFFF);
        for (int i = 1; i < 5; i++) {
            _xs[p][i] = -1;
            _ys[p][i] = -1;
        }
    }
}

- (NSString *)buildTickMessage {
    NSMutableString *s = [NSMutableString stringWithFormat:@"T|%d", self.tickSeq];
    for (int t = 0; t < 6; t++) {
        [s appendFormat:@"|%d,%d,%d,%d,%d,%d,%d,%d,%d,%d",
         (int)_xs[t][0], (int)_ys[t][0],
         (int)_xs[t][1], (int)_ys[t][1],
         (int)_xs[t][2], (int)_ys[t][2],
         (int)_xs[t][3], (int)_ys[t][3],
         (int)_xs[t][4], (int)_ys[t][4]];
    }
    return s;
}

- (void)applyTickMessage:(NSString *)message {
    NSArray *parts = [message componentsSeparatedByString:@"|"];
    if (parts.count < 8) return;
    for (int t = 0; t < 6; t++) {
        [self applyPosString:parts[2 + t] forTeam:t];
    }
}

- (void)simLoop {
    int aiStartDelay = 6;

    while (self.running) {
        if (self.paused || self.frozen) {
            [NSThread sleepForTimeInterval:0.1];
            continue;
        }

        if (self.playMode == LWPlayModeSolo) {
            [self applyAllTeamsToEngine];
            [self stepEngineBurst];
            if (aiStartDelay-- < 0) [self updateAIForEmptyTeams];
        } else if (self.playMode == LWPlayModeLANHost) {
            /* Merge remote POS into local arrays */
            [_posLock lock];
            NSDictionary *snap = [_remotePos copy];
            [_posLock unlock];
            [snap enumerateKeysAndObjectsUsingBlock:^(NSNumber *key, NSString *body, BOOL *stop) {
                [self applyPosString:body forTeam:key.intValue];
            }];
            if (aiStartDelay-- < 0) [self updateAIForEmptyTeams];
            self.tickSeq++;
            NSString *tick = [self buildTickMessage];
            [[LWMultiplayerManager sharedManager] sendToAll:tick];
            [self applyAllTeamsToEngine];
            [self stepEngineBurst];
        } else {
            /* LAN join: send my POS; wait for host TICK (applied on main via delegate → flags).
               Joiner steps only when a tick arrives — handled via pendingTick. */
            [[LWMultiplayerManager sharedManager] sendToHost:[self encodeMyPos]];
            NSString *pending = nil;
            [_posLock lock];
            pending = _remotePos[@(-1)];
            if (pending) [_remotePos removeObjectForKey:@(-1)];
            [_posLock unlock];
            if (pending) {
                [self applyTickMessage:pending];
                [self applyAllTeamsToEngine];
                [self stepEngineBurst];
            } else {
                [NSThread sleepForTimeInterval:0.02];
            }
        }

        int timeDiff = (int)([NSDate timeIntervalSinceReferenceDate] - self.startTime);
        if (!self.gameFinished) {
            liquid_set_time_sidebar((float)timeDiff / (float)self.timeLimit);
        }
        [self checkTimeout:timeDiff];
        [self checkForWinner];
        [self checkIfLost];
    }
}

- (NSString *)teamName:(int)p {
    static NSString *names[] = { @"Green", @"Blue", @"Red", @"Cyan", @"Yellow", @"Magenta" };
    if (p < 0 || p > 5) return @"Unknown";
    return names[p];
}

- (UIColor *)teamColor:(int)p {
    /* Brightened for dark overlay backgrounds (esp. Blue was nearly invisible). */
    switch (p) {
        case 0: return [UIColor colorWithRed:0.35 green:1.0 blue:0.45 alpha:1];
        case 1: return [UIColor colorWithRed:0.45 green:0.65 blue:1.0 alpha:1];
        case 2: return [UIColor colorWithRed:1.0 green:0.35 blue:0.35 alpha:1];
        case 3: return [UIColor colorWithRed:0.35 green:1.0 blue:1.0 alpha:1];
        case 4: return [UIColor colorWithRed:1.0 green:0.95 blue:0.35 alpha:1];
        case 5: return [UIColor colorWithRed:1.0 green:0.45 blue:1.0 alpha:1];
        default: return [UIColor whiteColor];
    }
}

- (void)showOverlay:(NSString *)text color:(UIColor *)color {
    dispatch_async(dispatch_get_main_queue(), ^{
        self.overlayLabel.text = text;
        self.overlayLabel.textColor = color;
        self.overlayLabel.hidden = NO;
    });
}

- (void)checkTimeout:(int)timeDiff {
    if (timeDiff < self.timeLimit || self.gameFinished) return;
    self.frozen = YES;
    self.gameFinished = YES;
    int winningTeam = 0;
    for (int i = 0; i < 6; i++) {
        if (liquid_team_score(i) > liquid_team_score(winningTeam))
            winningTeam = i;
    }
    NSString *msg = (winningTeam == self.myTeam)
        ? @"Out of time! You win!"
        : [NSString stringWithFormat:@"Out of time! %@ wins!", [self teamName:winningTeam]];
    [self showOverlay:msg color:[self teamColor:winningTeam]];
}

- (void)checkIfLost {
    if (self.lostGame) return;
    if (liquid_team_score(self.myTeam) == 0) {
        self.lostGame = YES;
        [self showOverlay:@"You Lose" color:[self teamColor:self.myTeam]];
    }
}

- (void)checkForWinner {
    if (self.gameFinished) return;
    int total = 6 * self.dotsPerTeam;
    for (int i = 0; i < 6; i++) {
        if (liquid_team_score(i) == total) {
            self.gameFinished = YES;
            NSString *msg = (i == self.myTeam) ? @"You Win!" : [NSString stringWithFormat:@"%@ Wins", [self teamName:i]];
            [self showOverlay:msg color:[self teamColor:i]];
            break;
        }
    }
}

- (void)eaglViewTouchesChanged:(NSSet *)touches event:(UIEvent *)event {
    (void)touches;
    NSArray *all = [[event touchesForView:self.glView] allObjects];
    int me = self.myTeam;
    int count = (int)all.count;
    CGFloat scale = self.glView.contentScaleFactor;

    for (int i = 0; i < kMaxPointers; i++) {
        if (i < count) {
            UITouch *t = all[i];
            CGPoint pt = [t locationInView:self.glView];
            CGFloat px = pt.x * scale;
            CGFloat py = pt.y * scale;
            CGFloat useW = self.glView.displayWidth > 0 ? self.glView.displayWidth : (self.glView.bounds.size.width * scale);
            CGFloat useH = self.glView.displayHeight > 0 ? self.glView.displayHeight : (self.glView.bounds.size.height * scale);
            _xs[me][i] = (short)((px / useW) * (float)kGameWidth);
            _ys[me][i] = (short)((kGameHeight - 1) - ((py / useH) * (float)kGameHeight));
        } else {
            _xs[me][i] = -1;
            _ys[me][i] = -1;
        }
    }
}

- (void)confirmExit {
    if (self.gameFinished || self.lostGame) {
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
    [[LWMultiplayerManager sharedManager] disconnect];
    UINavigationController *nav = self.navigationController;
    [nav popToRootViewControllerAnimated:YES];
}

#pragma mark - LWMultiplayerDelegate

- (void)lwDidReceiveMessage:(NSString *)message fromPeer:(NSString *)peerName {
    if ([message hasPrefix:@"P|"] && self.playMode == LWPlayModeLANHost) {
        NSArray *parts = [message componentsSeparatedByString:@"|"];
        if (parts.count < 3) return;
        int team = [parts[1] intValue];
        [_posLock lock];
        _remotePos[@(team)] = parts[2];
        [_posLock unlock];
    } else if ([message hasPrefix:@"T|"] && self.playMode == LWPlayModeLANJoin) {
        [_posLock lock];
        _remotePos[@(-1)] = message;
        [_posLock unlock];
    }
}

- (void)lwDidDisconnect {
    if (!self.gameFinished && self.isLAN) {
        [self showOverlay:@"Opponent disconnected" color:[UIColor orangeColor]];
        self.frozen = YES;
    }
}

- (void)lwDiscoveryFailed:(NSString *)message {
    (void)message;
}

@end
