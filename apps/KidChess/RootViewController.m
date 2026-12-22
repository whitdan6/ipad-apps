#import "RootViewController.h"
#import "PlayViewController.h"
#import "PuzzleViewController.h"
#import "LearnViewController.h"
#import "ParentSettingsViewController.h"
#import "LichessClient.h"
#import "TimeLimitManager.h"
#import "ChessThemeManager.h"

@interface RootViewController ()
@property (nonatomic, strong) UILabel *userBadgeLabel;
@property (nonatomic, strong) UILabel *timeBadgeLabel;
@property (nonatomic, strong) UIView *contentContainer;
@property (nonatomic, strong) NSArray<UIButton *> *tabButtons;

@property (nonatomic, strong) PlayViewController *playVC;
@property (nonatomic, strong) PuzzleViewController *puzzleVC;
@property (nonatomic, strong) LearnViewController *learnVC;
@property (nonatomic, strong) UIViewController *activeVC;

@property (nonatomic, strong) UIView *lockOverlay;
@end

@implementation RootViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.95 green:0.96 blue:0.98 alpha:1.0];

    CGFloat W = self.view.bounds.size.width;
    CGFloat H = self.view.bounds.size.height;

    // Top Header (76pt including 20pt status bar)
    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, W, 76)];
    header.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    header.backgroundColor = [UIColor colorWithRed:0.14 green:0.28 blue:0.50 alpha:1.0];
    [self.view addSubview:header];

    UILabel *logo = [[UILabel alloc] initWithFrame:CGRectMake(20, 26, 170, 38)];
    logo.text = @"♞ KidChess";
    logo.font = [UIFont boldSystemFontOfSize:26];
    logo.textColor = [UIColor whiteColor];
    [header addSubview:logo];

    self.userBadgeLabel = [[UILabel alloc] initWithFrame:CGRectMake(195, 32, 230, 28)];
    self.userBadgeLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    self.userBadgeLabel.textColor = [UIColor colorWithWhite:0.90 alpha:1.0];
    [header addSubview:self.userBadgeLabel];

    self.timeBadgeLabel = [[UILabel alloc] initWithFrame:CGRectMake(W - 366, 30, 124, 32)];
    self.timeBadgeLabel.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    self.timeBadgeLabel.backgroundColor = [UIColor colorWithRed:0.10 green:0.48 blue:0.32 alpha:1.0];
    self.timeBadgeLabel.textColor = [UIColor whiteColor];
    self.timeBadgeLabel.font = [UIFont boldSystemFontOfSize:14];
    self.timeBadgeLabel.textAlignment = NSTextAlignmentCenter;
    self.timeBadgeLabel.layer.cornerRadius = 16;
    self.timeBadgeLabel.layer.masksToBounds = YES;
    [header addSubview:self.timeBadgeLabel];

    UIButton *themeBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    themeBtn.frame = CGRectMake(W - 232, 30, 104, 32);
    themeBtn.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    themeBtn.backgroundColor = [UIColor colorWithRed:0.55 green:0.34 blue:0.78 alpha:0.90];
    [themeBtn setTitle:@"Themes" forState:UIControlStateNormal];
    [themeBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    themeBtn.titleLabel.font = [UIFont boldSystemFontOfSize:14];
    themeBtn.layer.cornerRadius = 16;
    [themeBtn addTarget:self action:@selector(themesTapped) forControlEvents:UIControlEventTouchUpInside];
    [header addSubview:themeBtn];

    UIButton *parentBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    parentBtn.frame = CGRectMake(W - 118, 30, 100, 32);
    parentBtn.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    parentBtn.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.18];
    [parentBtn setTitle:@"Parent" forState:UIControlStateNormal];
    [parentBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    parentBtn.titleLabel.font = [UIFont boldSystemFontOfSize:14];
    parentBtn.layer.cornerRadius = 16;
    [parentBtn addTarget:self action:@selector(parentTapped) forControlEvents:UIControlEventTouchUpInside];
    [header addSubview:parentBtn];

    // Content Container
    self.contentContainer = [[UIView alloc] initWithFrame:CGRectMake(0, 76, W, H - 76 - 64)];
    self.contentContainer.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:self.contentContainer];

    // Bottom Tab Bar (64pt)
    UIView *tabBar = [[UIView alloc] initWithFrame:CGRectMake(0, H - 64, W, 64)];
    tabBar.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleTopMargin;
    tabBar.backgroundColor = [UIColor whiteColor];
    tabBar.layer.borderColor = [UIColor colorWithWhite:0.84 alpha:1.0].CGColor;
    tabBar.layer.borderWidth = 1.0;
    [self.view addSubview:tabBar];

    NSArray *titles = @[@"♞ Play", @"★ Puzzles", @"✎ Learn"];
    NSMutableArray *btns = [NSMutableArray array];
    CGFloat bw = W / 3.0;
    for (int i = 0; i < 3; i++) {
        UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
        b.frame = CGRectMake(i * bw, 0, bw, 64);
        b.tag = i;
        [b setTitle:titles[i] forState:UIControlStateNormal];
        b.titleLabel.font = [UIFont boldSystemFontOfSize:20];
        [b addTarget:self action:@selector(tabTapped:) forControlEvents:UIControlEventTouchUpInside];
        [tabBar addSubview:b];
        [btns addObject:b];
    }
    self.tabButtons = btns;

    self.playVC = [[PlayViewController alloc] init];
    self.puzzleVC = [[PuzzleViewController alloc] init];
    self.learnVC = [[LearnViewController alloc] init];

    [self buildLockOverlay];

    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(updateTimeUI) name:TimeLimitDidUpdateNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(updateTimeUI) name:TimeLimitDidExpireNotification object:nil];

    [self selectTab:0];
    [self refreshHeaderAndStreams];
    [self updateTimeUI];
    [[TimeLimitManager sharedManager] startTicking];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)buildLockOverlay {
    self.lockOverlay = [[UIView alloc] initWithFrame:self.view.bounds];
    self.lockOverlay.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.lockOverlay.backgroundColor = [UIColor colorWithRed:0.12 green:0.20 blue:0.35 alpha:0.96];
    self.lockOverlay.hidden = YES;
    [self.view addSubview:self.lockOverlay];

    UILabel *icon = [[UILabel alloc] initWithFrame:CGRectMake(0, 260, self.view.bounds.size.width, 90)];
    icon.text = @"⏰";
    icon.font = [UIFont systemFontOfSize:72];
    icon.textAlignment = NSTextAlignmentCenter;
    [self.lockOverlay addSubview:icon];

    UILabel *msg = [[UILabel alloc] initWithFrame:CGRectMake(80, 360, self.view.bounds.size.width - 160, 100)];
    msg.text = @"Great job playing chess today!\nYour daily time limit is up.";
    msg.font = [UIFont boldSystemFontOfSize:28];
    msg.textColor = [UIColor whiteColor];
    msg.textAlignment = NSTextAlignmentCenter;
    msg.numberOfLines = 2;
    [self.lockOverlay addSubview:msg];

    UIButton *unlockBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    unlockBtn.frame = CGRectMake((self.view.bounds.size.width - 240) * 0.5, 490, 240, 56);
    unlockBtn.backgroundColor = [UIColor colorWithRed:0.20 green:0.60 blue:0.36 alpha:1.0];
    [unlockBtn setTitle:@"Parent Unlock" forState:UIControlStateNormal];
    [unlockBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    unlockBtn.titleLabel.font = [UIFont boldSystemFontOfSize:20];
    unlockBtn.layer.cornerRadius = 12;
    [unlockBtn addTarget:self action:@selector(parentTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.lockOverlay addSubview:unlockBtn];
}

- (void)tabTapped:(UIButton *)sender {
    [self selectTab:sender.tag];
}

- (void)selectTab:(NSInteger)idx {
    UIViewController *target = self.playVC;
    if (idx == 1) target = self.puzzleVC;
    else if (idx == 2) target = self.learnVC;

    if (self.activeVC == target) return;

    if (self.activeVC) {
        [self.activeVC willMoveToParentViewController:nil];
        [self.activeVC.view removeFromSuperview];
        [self.activeVC removeFromParentViewController];
    }

    [self addChildViewController:target];
    target.view.frame = self.contentContainer.bounds;
    target.view.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.contentContainer addSubview:target.view];
    [target didMoveToParentViewController:self];
    self.activeVC = target;

    for (NSInteger i = 0; i < (NSInteger)self.tabButtons.count; i++) {
        UIButton *b = self.tabButtons[i];
        BOOL sel = (i == idx);
        [b setTitleColor:(sel ? [UIColor colorWithRed:0.14 green:0.32 blue:0.62 alpha:1.0] : [UIColor grayColor]) forState:UIControlStateNormal];
        b.backgroundColor = sel ? [UIColor colorWithRed:0.92 green:0.95 blue:1.0 alpha:1.0] : [UIColor whiteColor];
    }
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
    self.lockOverlay.hidden = ![tm shouldLockAppNow];
}

- (void)refreshHeaderAndStreams {
    LichessClient *lc = [LichessClient sharedClient];
    if ([lc isSignedIn]) {
        self.userBadgeLabel.text = [NSString stringWithFormat:@"@%@", lc.signedInUsername];
        __weak typeof(self) weakSelf = self;
        [lc startEventStreamWithEventHandler:^(NSDictionary *event) {
            [weakSelf handleLichessEvent:event];
        }];
    } else {
        self.userBadgeLabel.text = @"Guest Mode";
        [lc stopEventStream];
    }
    [self.playVC refreshAvailability];
}

- (void)handleLichessEvent:(NSDictionary *)event {
    NSString *type = event[@"type"];
    if ([type isEqualToString:@"gameStart"]) {
        NSDictionary *game = event[@"game"];
        NSString *gameId = game[@"id"];
        if (gameId.length > 0) {
            [self selectTab:0];
            [self.playVC startOnlineGameWithId:gameId];
        }
    } else if ([type isEqualToString:@"challenge"]) {
        LichessClient *lc = [LichessClient sharedClient];
        if (!lc.allowFriendChallenges) return;
        NSDictionary *ch = event[@"challenge"];
        NSString *chId = ch[@"id"];
        NSString *fromUser = ch[@"challenger"][@"name"] ?: @"Someone";
        if ([fromUser.lowercaseString isEqualToString:lc.signedInUsername.lowercaseString]) return;

        UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Chess Challenge!"
                                                                   message:[NSString stringWithFormat:@"%@ wants to play a game with you.", fromUser]
                                                            preferredStyle:UIAlertControllerStyleAlert];
        [ac addAction:[UIAlertAction actionWithTitle:@"Decline" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
            [lc declineChallenge:chId completion:nil];
        }]];
        [ac addAction:[UIAlertAction actionWithTitle:@"Accept" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            [lc acceptChallenge:chId completion:nil];
        }]];
        [self presentViewController:ac animated:YES completion:nil];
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
            ParentSettingsViewController *pvc = [[ParentSettingsViewController alloc] init];
            __weak typeof(self) weakSelf = self;
            pvc.onSettingsChanged = ^{
                [weakSelf refreshHeaderAndStreams];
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

- (void)themesTapped {
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Customize Chess Style"
                                                               message:@"Mix & match piece icons and board colors!"
                                                        preferredStyle:UIAlertControllerStyleAlert];
    [ac addAction:[UIAlertAction actionWithTitle:@"Piece Icons (Wizard, Space, Classic...)" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [self pickPieceStyle];
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Board Colors (Wood, Hogwarts, Green...)" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [self pickBoardStyle];
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (void)pickPieceStyle {
    ChessThemeManager *tm = [ChessThemeManager sharedManager];
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Choose Piece Icons"
                                                               message:nil
                                                        preferredStyle:UIAlertControllerStyleAlert];
    ChessPieceStyle styles[4] = {
        ChessPieceStyleClassic,
        ChessPieceStyleHarryPotter,
        ChessPieceStyleSpace,
        ChessPieceStyleKingdom
    };
    for (int i = 0; i < 4; i++) {
        ChessPieceStyle s = styles[i];
        NSString *name = [tm nameForPieceStyle:s];
        if (tm.currentPieceStyle == s) name = [NSString stringWithFormat:@"✓ %@", name];
        [ac addAction:[UIAlertAction actionWithTitle:name style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            tm.currentPieceStyle = s;
        }]];
    }
    [ac addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (void)pickBoardStyle {
    ChessThemeManager *tm = [ChessThemeManager sharedManager];
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Choose Board Colors"
                                                               message:nil
                                                        preferredStyle:UIAlertControllerStyleAlert];
    ChessBoardStyle styles[6] = {
        ChessBoardStyleWood,
        ChessBoardStyleHogwarts,
        ChessBoardStyleTournamentGreen,
        ChessBoardStyleOceanBlue,
        ChessBoardStyleMidnight,
        ChessBoardStyleCoral
    };
    for (int i = 0; i < 6; i++) {
        ChessBoardStyle s = styles[i];
        NSString *name = [tm nameForBoardStyle:s];
        if (tm.currentBoardStyle == s) name = [NSString stringWithFormat:@"✓ %@", name];
        [ac addAction:[UIAlertAction actionWithTitle:name style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            tm.currentBoardStyle = s;
        }]];
    }
    [ac addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (UIStatusBarStyle)preferredStatusBarStyle {
    return UIStatusBarStyleLightContent;
}

@end
