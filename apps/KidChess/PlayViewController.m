#import "PlayViewController.h"
#import "ChessEngine.h"
#import "ChessBoardView.h"
#import "CapturedPiecesView.h"
#import "LichessClient.h"
#import "TimeLimitManager.h"
#import "LocalMultiplayerManager.h"

typedef NS_ENUM(NSInteger, PlayMode) {
    PlayModeNone = 0,
    PlayModeOfflineAI,
    PlayModePassAndPlay,
    PlayModeLocalWiFi,
    PlayModeLichessOnline
};

@interface PlayViewController () <ChessBoardViewDelegate, LocalMultiplayerDelegate>
@property (nonatomic, strong) UIView *lobbyView;
@property (nonatomic, strong) UIView *gameView;
@property (nonatomic, strong) ChessBoardView *boardView;
@property (nonatomic, strong) CapturedPiecesView *capturedView;
@property (nonatomic, strong) ChessEngine *engine;

@property (nonatomic, strong) UILabel *opponentLabel;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UILabel *graceBanner;
@property (nonatomic, strong) UILabel *whiteClockLabel;
@property (nonatomic, strong) UILabel *blackClockLabel;
@property (nonatomic, strong) UIButton *resignBtn;
@property (nonatomic, strong) UIButton *lobbyBtn;
@property (nonatomic, strong) UIButton *flipBtn;
@property (nonatomic, strong) UIButton *prevMoveBtn;
@property (nonatomic, strong) UIButton *nextMoveBtn;

// Lobby dynamic cards
@property (nonatomic, strong) UILabel *tokenNoticeLabel;
@property (nonatomic, strong) UIButton *internetBtn;
@property (nonatomic, strong) UIButton *friendBtn;
@property (nonatomic, strong) UIButton *lichessAIBtn;
@property (nonatomic, strong) UIButton *lichessBotBtn;

// Active game state
@property (nonatomic, assign) PlayMode currentMode;
@property (nonatomic, assign) int offlineDepth;
@property (nonatomic, assign) ChessColor playerColor;
@property (nonatomic, copy) NSString *activeGameId;
@property (nonatomic, assign) NSInteger appliedMoveCount;
@property (nonatomic, strong) NSURLSessionDataTask *seekTask;
@property (nonatomic, strong) UIAlertController *seekingAlert;
@property (nonatomic, strong) NSMutableArray<MCPeerID *> *discoveredPeers;
@property (nonatomic, strong) NSMutableDictionary<NSString *, NSString *> *peerGameIds;
@property (nonatomic, strong) UIAlertController *wifiAlert;
@property (nonatomic, copy) NSString *localGameId;
@property (nonatomic, copy) NSString *pendingResumeFEN;
@property (nonatomic, assign) BOOL pendingHostIsWhite;
@property (nonatomic, strong) NSMutableArray<NSString *> *gameMoveUCIs;
@property (nonatomic, copy) NSString *reviewStartFEN;
@property (nonatomic, assign) BOOL inPostGameReview;
@property (nonatomic, assign) NSInteger reviewIndex;
@property (nonatomic, copy) NSString *reviewResultMessage;
@property (nonatomic, assign) NSTimeInterval lastPeerPickerRefresh;
@end

@implementation PlayViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.95 green:0.96 blue:0.98 alpha:1.0];
    self.engine = [[ChessEngine alloc] init];

    [self buildLobbyView];
    [self buildGameView];
    [self showLobby];

    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(timeUpdated:) name:TimeLimitDidUpdateNotification object:nil];
    [self refreshAvailability];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)buildLobbyView {
    self.lobbyView = [[UIView alloc] initWithFrame:self.view.bounds];
    self.lobbyView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:self.lobbyView];

    CGFloat w = 680;
    CGFloat x = (768 - w) * 0.5;
    CGFloat y = 14;

    UILabel *hdr = [[UILabel alloc] initWithFrame:CGRectMake(x, y, w, 30)];
    hdr.text = @"Choose How to Play";
    hdr.font = [UIFont boldSystemFontOfSize:24];
    hdr.textColor = [UIColor colorWithRed:0.12 green:0.16 blue:0.24 alpha:1.0];
    [self.lobbyView addSubview:hdr];
    y += 38;

    // 1. Offline Bots Card
    UIView *offCard = [self cardFrame:CGRectMake(x, y, w, 130)];
    [self.lobbyView addSubview:offCard];
    [offCard addSubview:[self cardTitle:@"Play Offline Bots (No Internet Needed)" y:12 w:w]];
    [offCard addSubview:[self cardSub:@"Great for practice anytime! Pick a friendly bot:" y:38 w:w]];

    UIButton *easy = [self bigButton:@"Sunny (Easy)" color:[UIColor colorWithRed:0.18 green:0.65 blue:0.38 alpha:1.0] frame:CGRectMake(20, 68, 196, 46)];
    [easy addTarget:self action:@selector(playOfflineEasy) forControlEvents:UIControlEventTouchUpInside];
    [offCard addSubview:easy];

    UIButton *med = [self bigButton:@"Sparky (Medium)" color:[UIColor colorWithRed:0.90 green:0.55 blue:0.12 alpha:1.0] frame:CGRectMake(242, 68, 196, 46)];
    [med addTarget:self action:@selector(playOfflineMed) forControlEvents:UIControlEventTouchUpInside];
    [offCard addSubview:med];

    UIButton *hard = [self bigButton:@"Coach (Hard)" color:[UIColor colorWithRed:0.78 green:0.24 blue:0.24 alpha:1.0] frame:CGRectMake(464, 68, 196, 46)];
    [hard addTarget:self action:@selector(playOfflineHard) forControlEvents:UIControlEventTouchUpInside];
    [offCard addSubview:hard];
    y += 144;

    // 2. Local 2-Player (Same iPad & Local Wi-Fi / Hotspot)
    UIView *localCard = [self cardFrame:CGRectMake(x, y, w, 130)];
    [self.lobbyView addSubview:localCard];
    [localCard addSubview:[self cardTitle:@"Play 2-Player Locally (Same iPad or Wi-Fi / Hotspot)" y:12 w:w]];
    [localCard addSubview:[self cardSub:@"Share one iPad or connect two nearby iPads on the same Wi-Fi/hotspot:" y:38 w:w]];

    UIButton *passBtn = [self bigButton:@"Pass & Play (1 iPad)" color:[UIColor colorWithRed:0.12 green:0.56 blue:0.52 alpha:1.0] frame:CGRectMake(20, 68, 196, 46)];
    [passBtn addTarget:self action:@selector(playPassAndPlayTapped) forControlEvents:UIControlEventTouchUpInside];
    [localCard addSubview:passBtn];

    UIButton *hostBtn = [self bigButton:@"Host Wi-Fi Game" color:[UIColor colorWithRed:0.24 green:0.46 blue:0.78 alpha:1.0] frame:CGRectMake(242, 68, 196, 46)];
    [hostBtn addTarget:self action:@selector(hostWiFiTapped) forControlEvents:UIControlEventTouchUpInside];
    [localCard addSubview:hostBtn];

    UIButton *joinBtn = [self bigButton:@"Join Wi-Fi Game" color:[UIColor colorWithRed:0.44 green:0.34 blue:0.76 alpha:1.0] frame:CGRectMake(464, 68, 196, 46)];
    [joinBtn addTarget:self action:@selector(joinWiFiTapped) forControlEvents:UIControlEventTouchUpInside];
    [localCard addSubview:joinBtn];
    y += 144;

    // 3. Lichess AI & Bots Card
    UIView *botCard = [self cardFrame:CGRectMake(x, y, w, 132)];
    [self.lobbyView addSubview:botCard];
    [botCard addSubview:[self cardTitle:@"Lichess Stockfish & Friendly Bots" y:12 w:w]];
    [botCard addSubview:[self cardSub:@"Play Lichess Stockfish (Levels 1-8) or community bots like Maia1." y:38 w:w]];

    self.lichessAIBtn = [self bigButton:@"Lichess AI (1-8)" color:[UIColor colorWithRed:0.20 green:0.48 blue:0.82 alpha:1.0] frame:CGRectMake(20, 68, 305, 48)];
    [self.lichessAIBtn addTarget:self action:@selector(playLichessAITapped) forControlEvents:UIControlEventTouchUpInside];
    [botCard addSubview:self.lichessAIBtn];

    self.lichessBotBtn = [self bigButton:@"Play Maia / Bot" color:[UIColor colorWithRed:0.42 green:0.35 blue:0.78 alpha:1.0] frame:CGRectMake(355, 68, 305, 48)];
    [self.lichessBotBtn addTarget:self action:@selector(playLichessBotTapped) forControlEvents:UIControlEventTouchUpInside];
    [botCard addSubview:self.lichessBotBtn];
    y += 146;

    // 4. Friends & Internet Card
    UIView *netCard = [self cardFrame:CGRectMake(x, y, w, 158)];
    [self.lobbyView addSubview:netCard];
    [netCard addSubview:[self cardTitle:@"Play Friends & People Online (No Chat)" y:12 w:w]];
    [netCard addSubview:[self cardSub:@"Safe chess with zero chat, zero messages, and no external links." y:38 w:w]];

    self.friendBtn = [self bigButton:@"Challenge a Friend" color:[UIColor colorWithRed:0.14 green:0.58 blue:0.65 alpha:1.0] frame:CGRectMake(20, 68, 305, 48)];
    [self.friendBtn addTarget:self action:@selector(challengeFriendTapped) forControlEvents:UIControlEventTouchUpInside];
    [netCard addSubview:self.friendBtn];

    self.internetBtn = [self bigButton:@"Play Someone Online" color:[UIColor colorWithRed:0.16 green:0.34 blue:0.62 alpha:1.0] frame:CGRectMake(355, 68, 305, 48)];
    [self.internetBtn addTarget:self action:@selector(playInternetTapped) forControlEvents:UIControlEventTouchUpInside];
    [netCard addSubview:self.internetBtn];

    self.tokenNoticeLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 124, w - 40, 22)];
    self.tokenNoticeLabel.font = [UIFont systemFontOfSize:13];
    self.tokenNoticeLabel.textColor = [UIColor darkGrayColor];
    [netCard addSubview:self.tokenNoticeLabel];
}

- (void)buildGameView {
    self.gameView = [[UIView alloc] initWithFrame:self.view.bounds];
    self.gameView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:self.gameView];

    self.graceBanner = [[UILabel alloc] initWithFrame:CGRectMake(44, 10, 680, 32)];
    self.graceBanner.backgroundColor = [UIColor colorWithRed:0.96 green:0.65 blue:0.14 alpha:1.0];
    self.graceBanner.textColor = [UIColor whiteColor];
    self.graceBanner.font = [UIFont boldSystemFontOfSize:15];
    self.graceBanner.textAlignment = NSTextAlignmentCenter;
    self.graceBanner.text = @"Time's up after this game - finish strong!";
    self.graceBanner.layer.cornerRadius = 8;
    self.graceBanner.layer.masksToBounds = YES;
    self.graceBanner.hidden = YES;
    [self.gameView addSubview:self.graceBanner];

    self.opponentLabel = [[UILabel alloc] initWithFrame:CGRectMake(44, 50, 380, 30)];
    self.opponentLabel.font = [UIFont boldSystemFontOfSize:20];
    self.opponentLabel.textColor = [UIColor colorWithRed:0.12 green:0.16 blue:0.24 alpha:1.0];
    [self.gameView addSubview:self.opponentLabel];

    self.blackClockLabel = [[UILabel alloc] initWithFrame:CGRectMake(444, 50, 140, 30)];
    self.blackClockLabel.font = [UIFont monospacedDigitSystemFontOfSize:18 weight:UIFontWeightBold];
    self.blackClockLabel.textAlignment = NSTextAlignmentRight;
    self.blackClockLabel.textColor = [UIColor darkGrayColor];
    [self.gameView addSubview:self.blackClockLabel];

    self.boardView = [[ChessBoardView alloc] initWithFrame:CGRectMake(44, 88, 540, 540)];
    self.boardView.delegate = self;
    self.boardView.engine = self.engine;
    [self.gameView addSubview:self.boardView];

    self.capturedView = [[CapturedPiecesView alloc] initWithFrame:CGRectMake(600, 88, 138, 540)];
    self.capturedView.engine = self.engine;
    [self.gameView addSubview:self.capturedView];

    self.statusLabel = [[UILabel alloc] initWithFrame:CGRectMake(44, 638, 380, 30)];
    self.statusLabel.font = [UIFont boldSystemFontOfSize:18];
    self.statusLabel.textColor = [UIColor colorWithRed:0.15 green:0.40 blue:0.72 alpha:1.0];
    [self.gameView addSubview:self.statusLabel];

    self.whiteClockLabel = [[UILabel alloc] initWithFrame:CGRectMake(444, 638, 140, 30)];
    self.whiteClockLabel.font = [UIFont monospacedDigitSystemFontOfSize:18 weight:UIFontWeightBold];
    self.whiteClockLabel.textAlignment = NSTextAlignmentRight;
    self.whiteClockLabel.textColor = [UIColor darkGrayColor];
    [self.gameView addSubview:self.whiteClockLabel];

    self.resignBtn = [self bigButton:@"Resign" color:[UIColor colorWithRed:0.80 green:0.26 blue:0.26 alpha:1.0] frame:CGRectMake(44, 684, 160, 48)];
    [self.resignBtn addTarget:self action:@selector(resignTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.gameView addSubview:self.resignBtn];

    self.prevMoveBtn = [self bigButton:@"◀ Prev" color:[UIColor colorWithRed:0.35 green:0.40 blue:0.48 alpha:1.0] frame:CGRectMake(44, 684, 120, 48)];
    [self.prevMoveBtn addTarget:self action:@selector(prevMoveTapped) forControlEvents:UIControlEventTouchUpInside];
    self.prevMoveBtn.hidden = YES;
    [self.gameView addSubview:self.prevMoveBtn];

    self.nextMoveBtn = [self bigButton:@"Next ▶" color:[UIColor colorWithRed:0.35 green:0.40 blue:0.48 alpha:1.0] frame:CGRectMake(176, 684, 120, 48)];
    [self.nextMoveBtn addTarget:self action:@selector(nextMoveTapped) forControlEvents:UIControlEventTouchUpInside];
    self.nextMoveBtn.hidden = YES;
    [self.gameView addSubview:self.nextMoveBtn];

    self.flipBtn = [self bigButton:@"Flip Board" color:[UIColor colorWithRed:0.35 green:0.40 blue:0.48 alpha:1.0] frame:CGRectMake(224, 684, 160, 48)];
    [self.flipBtn addTarget:self action:@selector(flipTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.gameView addSubview:self.flipBtn];

    self.lobbyBtn = [self bigButton:@"Back to Lobby" color:[UIColor colorWithRed:0.18 green:0.55 blue:0.34 alpha:1.0] frame:CGRectMake(404, 684, 180, 48)];
    [self.lobbyBtn addTarget:self action:@selector(backToLobbyTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.gameView addSubview:self.lobbyBtn];
}

- (UIView *)cardFrame:(CGRect)f {
    UIView *v = [[UIView alloc] initWithFrame:f];
    v.backgroundColor = [UIColor whiteColor];
    v.layer.cornerRadius = 14;
    v.layer.borderColor = [UIColor colorWithWhite:0.86 alpha:1.0].CGColor;
    v.layer.borderWidth = 1.0;
    return v;
}

- (UILabel *)cardTitle:(NSString *)text y:(CGFloat)y w:(CGFloat)w {
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(20, y, w - 40, 26)];
    l.text = text;
    l.font = [UIFont boldSystemFontOfSize:19];
    l.textColor = [UIColor colorWithRed:0.12 green:0.16 blue:0.24 alpha:1.0];
    return l;
}

- (UILabel *)cardSub:(NSString *)text y:(CGFloat)y w:(CGFloat)w {
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(20, y, w - 40, 22)];
    l.text = text;
    l.font = [UIFont systemFontOfSize:14];
    l.textColor = [UIColor darkGrayColor];
    return l;
}

- (UIButton *)bigButton:(NSString *)title color:(UIColor *)color frame:(CGRect)f {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
    b.frame = f;
    b.backgroundColor = color;
    [b setTitle:title forState:UIControlStateNormal];
    [b setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    b.titleLabel.font = [UIFont boldSystemFontOfSize:17];
    b.layer.cornerRadius = 10;
    return b;
}

- (void)refreshAvailability {
    LichessClient *lc = [LichessClient sharedClient];
    BOOL signedIn = [lc isSignedIn];

    self.lichessAIBtn.alpha = signedIn ? 1.0 : 0.45;
    self.lichessBotBtn.alpha = signedIn ? 1.0 : 0.45;
    self.friendBtn.alpha = (signedIn && lc.allowFriendChallenges) ? 1.0 : 0.45;
    self.internetBtn.alpha = (signedIn && lc.allowInternetPlay) ? 1.0 : 0.45;

    if (!signedIn) {
        self.tokenNoticeLabel.text = @"Parent: Sign in with a Lichess API token in Parent Settings to unlock online play & Lichess bots.";
    } else if (!lc.allowInternetPlay && !lc.allowFriendChallenges) {
        self.tokenNoticeLabel.text = @"Online & Friend play are turned off in Parent Settings.";
    } else {
        self.tokenNoticeLabel.text = [NSString stringWithFormat:@"Signed in as @%@ • Chat is always disabled.", lc.signedInUsername];
    }
}

- (void)showLobby {
    self.lobbyView.hidden = NO;
    self.gameView.hidden = YES;
    self.currentMode = PlayModeNone;
    self.inPostGameReview = NO;
    self.reviewResultMessage = nil;
    [self leaveReviewChrome];
    [TimeLimitManager sharedManager].isGameInProgress = NO;
    [[LichessClient sharedClient] stopGameStream];
    [[LocalMultiplayerManager sharedManager] disconnect];
}

- (void)showGameView {
    self.lobbyView.hidden = YES;
    self.gameView.hidden = NO;
    [TimeLimitManager sharedManager].isGameInProgress = YES;
    [self updateGraceBanner];
}

- (void)beginTrackedGameWithStartFEN:(NSString *)fen {
    self.gameMoveUCIs = [NSMutableArray array];
    self.reviewStartFEN = fen.length > 0 ? fen : @"rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1";
    self.inPostGameReview = NO;
    self.reviewIndex = 0;
    self.reviewResultMessage = nil;
    [self leaveReviewChrome];
}

- (NSString *)uciFrom:(int)fromSq to:(int)toSq promotion:(ChessPieceType)promo {
    NSString *f = [ChessEngine algebraicFromSquare:fromSq];
    NSString *t = [ChessEngine algebraicFromSquare:toSq];
    NSString *p = @"";
    if (promo == PieceQueen) p = @"q";
    else if (promo == PieceRook) p = @"r";
    else if (promo == PieceBishop) p = @"b";
    else if (promo == PieceKnight) p = @"n";
    return [NSString stringWithFormat:@"%@%@%@", f, t, p];
}

- (void)recordUCIMove:(NSString *)uci {
    if (uci.length == 0 || self.inPostGameReview) return;
    if (!self.gameMoveUCIs) self.gameMoveUCIs = [NSMutableArray array];
    [self.gameMoveUCIs addObject:uci];
}

- (void)leaveReviewChrome {
    self.prevMoveBtn.hidden = YES;
    self.nextMoveBtn.hidden = YES;
    self.resignBtn.hidden = NO;
    self.flipBtn.frame = CGRectMake(224, 684, 160, 48);
    self.lobbyBtn.frame = CGRectMake(404, 684, 180, 48);
    [self.lobbyBtn setTitle:@"Back to Lobby" forState:UIControlStateNormal];
}

- (void)enterReviewChrome {
    self.resignBtn.hidden = YES;
    self.prevMoveBtn.hidden = NO;
    self.nextMoveBtn.hidden = NO;
    self.flipBtn.frame = CGRectMake(308, 684, 140, 48);
    self.lobbyBtn.frame = CGRectMake(460, 684, 180, 48);
    [self.lobbyBtn setTitle:@"Done" forState:UIControlStateNormal];
}

- (void)enterPostGameReviewWithMessage:(NSString *)message {
    self.inPostGameReview = YES;
    self.reviewResultMessage = message ?: @"Game over";
    self.boardView.interactionEnabledForMoves = NO;
    self.resignBtn.enabled = NO;
    self.resignBtn.alpha = 0.45;
    // Keep grace / time-lock blocked until the kid leaves review (Done → lobby).
    [TimeLimitManager sharedManager].isGameInProgress = YES;
    self.reviewIndex = (NSInteger)self.gameMoveUCIs.count;
    [self enterReviewChrome];
    [self rebuildBoardToReviewIndex];
    [self updateReviewStatusLabel];
    [self updateGraceBanner];
}

- (void)rebuildBoardToReviewIndex {
    if (self.reviewStartFEN.length > 0) {
        [self.engine loadFEN:self.reviewStartFEN];
    } else {
        [self.engine resetToStartingPosition];
    }
    NSInteger limit = MIN(self.reviewIndex, (NSInteger)self.gameMoveUCIs.count);
    for (NSInteger i = 0; i < limit; i++) {
        [self.engine makeUCIMove:self.gameMoveUCIs[i]];
    }
    [self.boardView clearSelection];
    [self.boardView refreshBoard];
    self.capturedView.flipped = self.boardView.flipped;
    [self.capturedView refreshCaptured];
}

- (void)updateReviewStatusLabel {
    NSInteger total = (NSInteger)self.gameMoveUCIs.count;
    if (total == 0) {
        self.statusLabel.text = self.reviewResultMessage;
        self.prevMoveBtn.enabled = NO;
        self.prevMoveBtn.alpha = 0.45;
        self.nextMoveBtn.enabled = NO;
        self.nextMoveBtn.alpha = 0.45;
        return;
    }
    NSString *pos = (self.reviewIndex >= total)
        ? [NSString stringWithFormat:@"Final (%ld/%ld)", (long)total, (long)total]
        : [NSString stringWithFormat:@"Move %ld/%ld", (long)self.reviewIndex, (long)total];
    self.statusLabel.text = [NSString stringWithFormat:@"%@ - %@", self.reviewResultMessage, pos];
    BOOL canPrev = self.reviewIndex > 0;
    BOOL canNext = self.reviewIndex < total;
    self.prevMoveBtn.enabled = canPrev;
    self.prevMoveBtn.alpha = canPrev ? 1.0 : 0.45;
    self.nextMoveBtn.enabled = canNext;
    self.nextMoveBtn.alpha = canNext ? 1.0 : 0.45;
}

- (void)prevMoveTapped {
    if (!self.inPostGameReview || self.reviewIndex <= 0) return;
    self.reviewIndex -= 1;
    [self rebuildBoardToReviewIndex];
    [self updateReviewStatusLabel];
}

- (void)nextMoveTapped {
    if (!self.inPostGameReview || self.reviewIndex >= (NSInteger)self.gameMoveUCIs.count) return;
    self.reviewIndex += 1;
    [self rebuildBoardToReviewIndex];
    [self updateReviewStatusLabel];
}

- (void)timeUpdated:(NSNotification *)note {
    [self updateGraceBanner];
}

- (void)updateGraceBanner {
    TimeLimitManager *tm = [TimeLimitManager sharedManager];
    self.graceBanner.hidden = !(tm.isTimeExpired && tm.isGameInProgress);
}

#pragma mark - Offline Bots

- (void)playOfflineEasy { [self startOfflineGameWithName:@"Sunny (Easy)" depth:1]; }
- (void)playOfflineMed  { [self startOfflineGameWithName:@"Sparky (Medium)" depth:2]; }
- (void)playOfflineHard { [self startOfflineGameWithName:@"Coach (Hard)" depth:3]; }

- (void)startOfflineGameWithName:(NSString *)name depth:(int)depth {
    self.currentMode = PlayModeOfflineAI;
    self.offlineDepth = depth;
    self.playerColor = ChessColorWhite;
    [self.engine resetToStartingPosition];
    [self beginTrackedGameWithStartFEN:[self.engine exportFEN]];
    self.boardView.engine = self.engine;
    self.boardView.flipped = NO;
    self.boardView.allowedSide = ChessColorWhite;
    self.boardView.interactionEnabledForMoves = YES;
    [self.boardView refreshBoard];
    self.capturedView.flipped = self.boardView.flipped;
    [self.capturedView refreshCaptured];

    self.opponentLabel.text = [NSString stringWithFormat:@"Playing vs %@", name];
    self.whiteClockLabel.text = @"";
    self.blackClockLabel.text = @"";
    self.statusLabel.text = @"Your turn (White)";
    self.resignBtn.enabled = YES;
    self.resignBtn.alpha = 1.0;
    [self showGameView];
}

#pragma mark - Lichess AI & Bots

- (void)requireSignInAlert {
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Parent Sign-In Needed"
                                                               message:@"Ask a parent to enter a Lichess API token in Parent Settings (top right lock)."
                                                        preferredStyle:UIAlertControllerStyleAlert];
    [ac addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (void)playLichessAITapped {
    if (![[LichessClient sharedClient] isSignedIn]) { [self requireSignInAlert]; return; }
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Lichess Stockfish AI"
                                                               message:@"Pick a skill level:"
                                                        preferredStyle:UIAlertControllerStyleAlert];
    for (NSInteger lvl = 1; lvl <= 8; lvl++) {
        NSString *label = [NSString stringWithFormat:@"Level %ld %@", (long)lvl, (lvl <= 2 ? @"(Beginner)" : (lvl <= 5 ? @"(Medium)" : @"(Strong)"))];
        [ac addAction:[UIAlertAction actionWithTitle:label style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            [self launchLichessAI:lvl];
        }]];
    }
    [ac addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (void)launchLichessAI:(NSInteger)level {
    [[LichessClient sharedClient] challengeAIWithLevel:level clockLimit:600 clockIncrement:5 color:@"white" completion:^(NSDictionary *gameObj, NSError *error) {
        if (error || !gameObj[@"id"]) {
            [self showAlert:@"Could Not Start AI Game" message:error.localizedDescription ?: @"Unknown error"];
            return;
        }
        [self startOnlineGameWithId:gameObj[@"id"]];
    }];
}

- (void)playLichessBotTapped {
    if (![[LichessClient sharedClient] isSignedIn]) { [self requireSignInAlert]; return; }
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Play a Lichess Bot"
                                                               message:@"Pick a friendly bot or enter a bot username:"
                                                        preferredStyle:UIAlertControllerStyleAlert];
    [ac addAction:[UIAlertAction actionWithTitle:@"maia1 (Friendly Beginner)" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [self sendChallengeTo:@"maia1" minutes:10 inc:5 rated:NO];
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:@"maia5 (Intermediate)" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [self sendChallengeTo:@"maia5" minutes:10 inc:5 rated:NO];
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Enter Bot Username..." style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [self promptUsernameChallenge:@"Challenge Bot" placeholder:@"Bot username (e.g. maia1)"];
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (void)challengeFriendTapped {
    LichessClient *lc = [LichessClient sharedClient];
    if (![lc isSignedIn]) { [self requireSignInAlert]; return; }
    if (!lc.allowFriendChallenges) {
        [self showAlert:@"Disabled" message:@"Friend challenges are disabled in Parent Settings."];
        return;
    }
    [self promptUsernameChallenge:@"Challenge a Friend" placeholder:@"Friend's Lichess username"];
}

- (void)promptUsernameChallenge:(NSString *)title placeholder:(NSString *)ph {
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:title
                                                               message:@"10+5 Rapid • Casual (No Chat)"
                                                        preferredStyle:UIAlertControllerStyleAlert];
    [ac addTextFieldWithConfigurationHandler:^(UITextField *tf) {
        tf.placeholder = ph;
        tf.autocapitalizationType = UITextAutocapitalizationTypeNone;
        tf.autocorrectionType = UITextAutocorrectionTypeNo;
    }];
    [ac addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Send Challenge" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        NSString *u = ac.textFields.firstObject.text;
        if (u.length > 0) [self sendChallengeTo:u minutes:10 inc:5 rated:NO];
    }]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (void)sendChallengeTo:(NSString *)username minutes:(NSInteger)mins inc:(NSInteger)inc rated:(BOOL)rated {
    [[LichessClient sharedClient] challengeUsername:username clockLimit:(mins * 60) clockIncrement:inc rated:rated color:@"random" completion:^(NSDictionary *challengeObj, NSError *error) {
        if (error) {
            [self showAlert:@"Challenge Failed" message:error.localizedDescription];
            return;
        }
        [self showAlert:@"Challenge Sent!" message:[NSString stringWithFormat:@"Waiting for %@ to accept. Your game will start automatically when accepted.", username]];
    }];
}

- (void)playInternetTapped {
    LichessClient *lc = [LichessClient sharedClient];
    if (![lc isSignedIn]) { [self requireSignInAlert]; return; }
    if (!lc.allowInternetPlay) {
        [self showAlert:@"Disabled" message:@"Online internet play is disabled in Parent Settings."];
        return;
    }
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Play Someone Online"
                                                               message:@"Choose a time control (no chat):"
                                                        preferredStyle:UIAlertControllerStyleAlert];
    [ac addAction:[UIAlertAction actionWithTitle:@"10+0 Rapid (Casual)" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [self startSeekMinutes:10 inc:0 rated:NO];
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:@"10+5 Rapid (Casual)" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [self startSeekMinutes:10 inc:5 rated:NO];
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:@"15+10 Rapid (Rated)" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [self startSeekMinutes:15 inc:10 rated:YES];
    }]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (void)startSeekMinutes:(NSInteger)mins inc:(NSInteger)inc rated:(BOOL)rated {
    self.seekingAlert = [UIAlertController alertControllerWithTitle:@"Finding an Opponent..."
                                                              message:[NSString stringWithFormat:@"Looking for a %ld+%ld game on Lichess.", (long)mins, (long)inc]
                                                       preferredStyle:UIAlertControllerStyleAlert];
    __weak typeof(self) weakSelf = self;
    [self.seekingAlert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
        [weakSelf.seekTask cancel];
        weakSelf.seekTask = nil;
    }]];
    [self presentViewController:self.seekingAlert animated:YES completion:nil];

    self.seekTask = [[LichessClient sharedClient] seekOnlineGameMinutes:mins increment:inc rated:rated completion:^(NSError *error) {
        if (weakSelf.seekingAlert) {
            [weakSelf.seekingAlert dismissViewControllerAnimated:YES completion:nil];
            weakSelf.seekingAlert = nil;
        }
        if (error) {
            [weakSelf showAlert:@"Seek Stopped" message:error.localizedDescription];
        }
    }];
}

#pragma mark - Live Online Game Stream

- (void)startOnlineGameWithId:(NSString *)gameId {
    if (self.seekingAlert) {
        [self.seekingAlert dismissViewControllerAnimated:YES completion:nil];
        self.seekingAlert = nil;
    }
    self.currentMode = PlayModeLichessOnline;
    self.activeGameId = gameId;
    self.appliedMoveCount = 0;
    [self.engine resetToStartingPosition];
    [self beginTrackedGameWithStartFEN:[self.engine exportFEN]];
    self.boardView.engine = self.engine;
    self.boardView.interactionEnabledForMoves = NO;
    [self.boardView refreshBoard];
    self.capturedView.flipped = self.boardView.flipped;
    [self.capturedView refreshCaptured];

    self.opponentLabel.text = @"Connecting to game...";
    self.statusLabel.text = @"Loading...";
    self.whiteClockLabel.text = @"";
    self.blackClockLabel.text = @"";
    self.resignBtn.enabled = YES;
    self.resignBtn.alpha = 1.0;
    [self showGameView];

    __weak typeof(self) weakSelf = self;
    [[LichessClient sharedClient] startGameStream:gameId eventHandler:^(NSDictionary *event) {
        [weakSelf handleGameEvent:event];
    } errorHandler:^(NSError *error) {
        weakSelf.statusLabel.text = @"Connection lost";
    }];
}

- (void)handleGameEvent:(NSDictionary *)event {
    NSString *type = event[@"type"];
    if ([type isEqualToString:@"gameFull"]) {
        NSDictionary *white = event[@"white"];
        NSDictionary *black = event[@"black"];
        NSString *me = [[LichessClient sharedClient].signedInUsername lowercaseString];
        NSString *wId = [white[@"id"] lowercaseString] ?: @"";
        BOOL amWhite = [wId isEqualToString:me];
        self.playerColor = amWhite ? ChessColorWhite : ChessColorBlack;
        self.boardView.flipped = !amWhite;
        self.boardView.allowedSide = self.playerColor;

        NSString *oppName = amWhite ? (black[@"name"] ?: @"Opponent") : (white[@"name"] ?: @"Opponent");
        self.opponentLabel.text = [NSString stringWithFormat:@"vs %@", oppName];

        NSString *initialFen = event[@"initialFen"];
        if (initialFen.length > 0 && ![initialFen isEqualToString:@"startpos"]) {
            [self.engine loadFEN:initialFen];
        } else {
            [self.engine resetToStartingPosition];
        }
        [self beginTrackedGameWithStartFEN:[self.engine exportFEN]];
        self.appliedMoveCount = 0;

        NSDictionary *state = event[@"state"];
        if (state) [self applyGameState:state];
    } else if ([type isEqualToString:@"gameState"]) {
        [self applyGameState:event];
    }
}

- (void)applyGameState:(NSDictionary *)state {
    if (self.inPostGameReview) return;

    NSString *movesStr = state[@"moves"] ?: @"";
    NSArray *moves = movesStr.length > 0 ? [movesStr componentsSeparatedByString:@" "] : @[];
    while (self.appliedMoveCount < (NSInteger)moves.count) {
        [self.engine makeUCIMove:moves[self.appliedMoveCount]];
        self.appliedMoveCount++;
    }
    self.gameMoveUCIs = [moves mutableCopy] ?: [NSMutableArray array];
    [self.boardView refreshBoard];
    self.capturedView.flipped = self.boardView.flipped;
    [self.capturedView refreshCaptured];

    if (state[@"wtime"]) self.whiteClockLabel.text = [self formatMs:[state[@"wtime"] integerValue] label:@"W"];
    if (state[@"btime"]) self.blackClockLabel.text = [self formatMs:[state[@"btime"] integerValue] label:@"B"];

    NSString *status = state[@"status"] ?: @"started";
    if ([status isEqualToString:@"started"] || [status isEqualToString:@"created"]) {
        BOOL myTurn = (self.engine.sideToMove == self.playerColor);
        self.boardView.interactionEnabledForMoves = myTurn;
        self.statusLabel.text = myTurn ? @"Your turn!" : @"Opponent is thinking...";
    } else {
        NSString *winner = state[@"winner"];
        NSString *msg = nil;
        if (winner) {
            BOOL iWon = ([winner isEqualToString:@"white"] && self.playerColor == ChessColorWhite) ||
                        ([winner isEqualToString:@"black"] && self.playerColor == ChessColorBlack);
            msg = iWon ? @"You won! Great job!" : [NSString stringWithFormat:@"Game over (%@)", status];
        } else {
            msg = [NSString stringWithFormat:@"Game over (%@)", status];
        }
        [self enterPostGameReviewWithMessage:msg];
    }
}

- (NSString *)formatMs:(NSInteger)ms label:(NSString *)lbl {
    NSInteger sec = MAX(0, ms / 1000);
    return [NSString stringWithFormat:@"%@ %ld:%02ld", lbl, (long)(sec / 60), (long)(sec % 60)];
}

#pragma mark - Pass & Play and Local Wi-Fi / Hotspot

- (void)playPassAndPlayTapped {
    self.currentMode = PlayModePassAndPlay;
    [self.engine resetToStartingPosition];
    [self beginTrackedGameWithStartFEN:[self.engine exportFEN]];
    self.boardView.engine = self.engine;
    self.boardView.flipped = NO;
    self.boardView.allowedSide = 0; // Both sides
    self.boardView.interactionEnabledForMoves = YES;
    [self.boardView refreshBoard];
    self.capturedView.flipped = self.boardView.flipped;
    [self.capturedView refreshCaptured];

    self.opponentLabel.text = @"Pass & Play (2 Players)";
    self.whiteClockLabel.text = @"";
    self.blackClockLabel.text = @"";
    self.statusLabel.text = @"White's turn";
    self.resignBtn.enabled = YES;
    self.resignBtn.alpha = 1.0;
    [self showGameView];
}

- (NSMutableDictionary *)savedWiFiGamesDict {
    NSDictionary *d = [[NSUserDefaults standardUserDefaults] dictionaryForKey:@"kc_saved_wifi_games"];
    return d ? [d mutableCopy] : [NSMutableDictionary dictionary];
}

- (void)saveCurrentLocalWiFiGameWithPeer:(NSString *)peerName {
    if (self.localGameId.length == 0) return;
    NSMutableDictionary *all = [self savedWiFiGamesDict];
    BOOL hostIsWhite = [LocalMultiplayerManager sharedManager].isHost
        ? (self.playerColor == ChessColorWhite)
        : (self.playerColor != ChessColorWhite);
    all[self.localGameId] = @{
        @"gameId": self.localGameId,
        @"fen": [self.engine exportFEN],
        @"hostIsWhite": @(hostIsWhite),
        @"peerName": peerName ?: @"Friend",
        @"updatedAt": @([[NSDate date] timeIntervalSince1970])
    };
    [[NSUserDefaults standardUserDefaults] setObject:all forKey:@"kc_saved_wifi_games"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)removeSavedLocalWiFiGameId:(NSString *)gid {
    if (gid.length == 0) return;
    NSMutableDictionary *all = [self savedWiFiGamesDict];
    [all removeObjectForKey:gid];
    [[NSUserDefaults standardUserDefaults] setObject:all forKey:@"kc_saved_wifi_games"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)hostWiFiTapped {
    NSDictionary *saved = [self savedWiFiGamesDict];
    if (saved.count == 0) {
        [self startHostingNewWiFiGame];
        return;
    }

    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Host Local Wi-Fi Game"
                                                               message:@"Start a new game or resume a saved game:"
                                                        preferredStyle:UIAlertControllerStyleAlert];
    [ac addAction:[UIAlertAction actionWithTitle:@"Start New Game" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [self startHostingNewWiFiGame];
    }]];

    NSArray *sorted = [[saved allValues] sortedArrayUsingComparator:^NSComparisonResult(NSDictionary *a, NSDictionary *b) {
        return [b[@"updatedAt"] compare:a[@"updatedAt"]];
    }];
    NSInteger shown = 0;
    for (NSDictionary *g in sorted) {
        if (shown >= 3) break;
        shown++;
        NSString *gid = g[@"gameId"];
        NSString *peer = g[@"peerName"] ?: @"Friend";
        NSString *title = [NSString stringWithFormat:@"Resume #%@ (vs %@)", gid, peer];
        [ac addAction:[UIAlertAction actionWithTitle:title style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            [self startHostingResumeGame:g];
        }]];
    }
    [ac addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (void)startHostingNewWiFiGame {
    NSString *gid = [NSString stringWithFormat:@"%04u", 1000 + arc4random_uniform(9000)];
    self.localGameId = gid;
    self.pendingResumeFEN = nil;
    self.pendingHostIsWhite = YES;
    [self presentHostingAlertWithGameId:gid isResume:NO];
}

- (void)startHostingResumeGame:(NSDictionary *)g {
    self.localGameId = g[@"gameId"];
    self.pendingResumeFEN = g[@"fen"];
    self.pendingHostIsWhite = [g[@"hostIsWhite"] boolValue];
    [self presentHostingAlertWithGameId:self.localGameId isResume:YES];
}

- (void)presentHostingAlertWithGameId:(NSString *)gid isResume:(BOOL)isResume {
    LocalMultiplayerManager *lm = [LocalMultiplayerManager sharedManager];
    lm.delegate = self;
    [lm startHostingWithGameId:gid];

    NSString *title = isResume
        ? [NSString stringWithFormat:@"Resuming Game #%@", gid]
        : [NSString stringWithFormat:@"Hosting Game #%@", gid];
    NSString *msg = [NSString stringWithFormat:@"On the other iPad, tap 'Join Wi-Fi Game' and pick Game #%@.\n(Works on Wi-Fi or Personal Hotspot!)", gid];

    self.wifiAlert = [UIAlertController alertControllerWithTitle:title
                                                           message:msg
                                                    preferredStyle:UIAlertControllerStyleAlert];
    [self.wifiAlert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
        [lm disconnect];
        self.wifiAlert = nil;
    }]];
    [self presentViewController:self.wifiAlert animated:YES completion:nil];
}

- (void)joinWiFiTapped {
    self.discoveredPeers = [NSMutableArray array];
    self.peerGameIds = [NSMutableDictionary dictionary];
    LocalMultiplayerManager *lm = [LocalMultiplayerManager sharedManager];
    lm.delegate = self;
    [lm startBrowsing];

    [self presentPeerPickerAlert];
}

- (void)presentPeerPickerAlert {
    [self presentPeerPickerAlertForce:YES];
}

- (void)presentPeerPickerAlertForce:(BOOL)force {
    NSTimeInterval now = [[NSDate date] timeIntervalSince1970];
    // Avoid tearing down UIAlertController on every Bonjour flicker - feels like a slow/broken join.
    if (!force && self.wifiAlert && (now - self.lastPeerPickerRefresh) < 0.75) {
        return;
    }
    self.lastPeerPickerRefresh = now;

    if (self.wifiAlert) {
        [self.wifiAlert dismissViewControllerAnimated:NO completion:nil];
        self.wifiAlert = nil;
    }
    LocalMultiplayerManager *lm = [LocalMultiplayerManager sharedManager];
    NSString *msg = self.discoveredPeers.count == 0
        ? @"Looking for a nearby iPad hosting KidChess...\n(Keep both iPads awake on the same Wi-Fi or hotspot.)"
        : @"Tap a game below to join:";
    self.wifiAlert = [UIAlertController alertControllerWithTitle:@"Join Wi-Fi Game"
                                                           message:msg
                                                    preferredStyle:UIAlertControllerStyleAlert];
    for (MCPeerID *peer in self.discoveredPeers) {
        NSString *gid = self.peerGameIds[peer.displayName];
        NSString *label = gid.length > 0
            ? [NSString stringWithFormat:@"%@ - Game #%@", peer.displayName, gid]
            : peer.displayName;
        [self.wifiAlert addAction:[UIAlertAction actionWithTitle:label style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            [lm invitePeer:peer];
            self.statusLabel.text = @"Connecting...";
        }]];
    }
    [self.wifiAlert addAction:[UIAlertAction actionWithTitle:@"Keep Looking" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [lm restartBrowsing];
        self.discoveredPeers = [NSMutableArray array];
        self.peerGameIds = [NSMutableDictionary dictionary];
        self.wifiAlert = nil;
        [self presentPeerPickerAlertForce:YES];
    }]];
    [self.wifiAlert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
        [lm disconnect];
        self.wifiAlert = nil;
    }]];
    [self presentViewController:self.wifiAlert animated:YES completion:nil];
}

- (void)localMultiplayerDidFindPeer:(MCPeerID *)peerID gameId:(NSString *)gameId {
    if (gameId.length > 0) {
        self.peerGameIds[peerID.displayName] = gameId;
    }
    BOOL isNew = ![self.discoveredPeers containsObject:peerID];
    if (isNew) {
        [self.discoveredPeers addObject:peerID];
    }
    // Refresh immediately for the first peer; debounce later updates.
    [self presentPeerPickerAlertForce:isNew || self.discoveredPeers.count == 1];
}

- (void)localMultiplayerDidLosePeer:(MCPeerID *)peerID {
    if ([self.discoveredPeers containsObject:peerID]) {
        [self.discoveredPeers removeObject:peerID];
        [self.peerGameIds removeObjectForKey:peerID.displayName];
        [self presentPeerPickerAlertForce:NO];
    }
}

- (void)localMultiplayerDiscoveryFailed:(NSString *)message {
    if (self.wifiAlert) {
        self.wifiAlert.message = message.length > 0
            ? message
            : @"Wi-Fi discovery hiccup - still retrying. Keep both iPads awake.";
    }
}

- (void)localMultiplayerDidConnectToPeer:(NSString *)peerName asHost:(BOOL)isHost {
    if (self.wifiAlert) {
        [self.wifiAlert dismissViewControllerAnimated:YES completion:nil];
        self.wifiAlert = nil;
    }
    if (!isHost) {
        self.currentMode = PlayModeLocalWiFi;
        self.opponentLabel.text = [NSString stringWithFormat:@"Syncing with %@...", peerName ?: @"Host"];
        self.statusLabel.text = @"Loading board...";
        [self showGameView];
        return;
    }

    self.currentMode = PlayModeLocalWiFi;
    BOOL hostWhite = self.pendingResumeFEN ? self.pendingHostIsWhite : YES;
    if (self.pendingResumeFEN.length > 0) {
        [self.engine loadFEN:self.pendingResumeFEN];
    } else {
        [self.engine resetToStartingPosition];
    }
    self.pendingResumeFEN = nil;
    [self beginTrackedGameWithStartFEN:[self.engine exportFEN]];

    self.playerColor = hostWhite ? ChessColorWhite : ChessColorBlack;
    self.boardView.engine = self.engine;
    self.boardView.flipped = !hostWhite;
    self.boardView.allowedSide = self.playerColor;
    BOOL myTurn = (self.engine.sideToMove == self.playerColor);
    self.boardView.interactionEnabledForMoves = myTurn;
    [self.boardView refreshBoard];
    self.capturedView.flipped = self.boardView.flipped;
    [self.capturedView refreshCaptured];

    [[LocalMultiplayerManager sharedManager] sendSyncGameId:self.localGameId
                                                        fen:[self.engine exportFEN]
                                                hostIsWhite:hostWhite];
    [self saveCurrentLocalWiFiGameWithPeer:peerName];

    self.opponentLabel.text = [NSString stringWithFormat:@"Wi-Fi #%@ vs %@", self.localGameId, peerName ?: @"Friend"];
    self.whiteClockLabel.text = @"";
    self.blackClockLabel.text = @"";
    self.statusLabel.text = myTurn ? @"Your turn!" : @"Opponent's turn...";
    self.resignBtn.enabled = YES;
    self.resignBtn.alpha = 1.0;
    [self showGameView];
}

- (void)localMultiplayerDidReceiveSyncGameId:(NSString *)gameId fen:(NSString *)fen hostIsWhite:(BOOL)hostIsWhite {
    self.currentMode = PlayModeLocalWiFi;
    self.localGameId = gameId;
    if (fen.length > 0) {
        [self.engine loadFEN:fen];
    } else {
        [self.engine resetToStartingPosition];
    }
    [self beginTrackedGameWithStartFEN:[self.engine exportFEN]];
    self.playerColor = hostIsWhite ? ChessColorBlack : ChessColorWhite;
    self.boardView.engine = self.engine;
    self.boardView.flipped = (self.playerColor == ChessColorBlack);
    self.boardView.allowedSide = self.playerColor;
    BOOL myTurn = (self.engine.sideToMove == self.playerColor);
    self.boardView.interactionEnabledForMoves = myTurn;
    [self.boardView refreshBoard];
    self.capturedView.flipped = self.boardView.flipped;
    [self.capturedView refreshCaptured];

    NSString *peer = [LocalMultiplayerManager sharedManager].connectedPeerName ?: @"Host";
    self.opponentLabel.text = [NSString stringWithFormat:@"Wi-Fi #%@ vs %@", gameId, peer];
    self.whiteClockLabel.text = @"";
    self.blackClockLabel.text = @"";
    self.statusLabel.text = myTurn ? @"Your turn!" : @"Opponent's turn...";
    self.resignBtn.enabled = YES;
    self.resignBtn.alpha = 1.0;
    [self showGameView];
}

- (void)localMultiplayerDidReceiveMove:(NSString *)uci {
    if (self.currentMode != PlayModeLocalWiFi || self.inPostGameReview) return;
    if (![self.engine makeUCIMove:uci]) return;
    [self recordUCIMove:uci];
    [self.boardView refreshBoard];
    self.capturedView.flipped = self.boardView.flipped;
    [self.capturedView refreshCaptured];
    if (![self checkOfflineGameOver]) {
        [self saveCurrentLocalWiFiGameWithPeer:[LocalMultiplayerManager sharedManager].connectedPeerName];
        BOOL myTurn = (self.engine.sideToMove == self.playerColor);
        self.boardView.interactionEnabledForMoves = myTurn;
        self.statusLabel.text = myTurn ? @"Your turn!" : @"Opponent's turn...";
    } else {
        [self removeSavedLocalWiFiGameId:self.localGameId];
    }
}

- (void)localMultiplayerPeerDidResign {
    if (self.currentMode != PlayModeLocalWiFi || self.inPostGameReview) return;
    [self removeSavedLocalWiFiGameId:self.localGameId];
    [self enterPostGameReviewWithMessage:@"Opponent resigned! You win!"];
}

- (void)localMultiplayerDidDisconnect {
    if (self.inPostGameReview) return;
    if (self.currentMode == PlayModeLocalWiFi && [TimeLimitManager sharedManager].isGameInProgress) {
        self.boardView.interactionEnabledForMoves = NO;
        [self saveCurrentLocalWiFiGameWithPeer:[LocalMultiplayerManager sharedManager].connectedPeerName];
        if ([LocalMultiplayerManager sharedManager].isHost && self.localGameId.length > 0) {
            self.pendingResumeFEN = [self.engine exportFEN];
            self.pendingHostIsWhite = (self.playerColor == ChessColorWhite);
            [[LocalMultiplayerManager sharedManager] startHostingWithGameId:self.localGameId];
            self.statusLabel.text = [NSString stringWithFormat:@"Disconnected - waiting to resume #%@...", self.localGameId];
        } else {
            self.statusLabel.text = [NSString stringWithFormat:@"Disconnected - rejoin #%@ from Lobby!", self.localGameId ?: @""];
        }
        [TimeLimitManager sharedManager].isGameInProgress = NO;
    }
}

#pragma mark - Board Moves

- (void)chessBoard:(ChessBoardView *)board didRequestMoveFrom:(int)fromSq to:(int)toSq promotion:(ChessPieceType)promo {
    if (self.inPostGameReview) return;

    if (self.currentMode == PlayModeOfflineAI) {
        if (![self.engine makeMoveFrom:fromSq to:toSq promotion:promo]) return;
        [self recordUCIMove:[self uciFrom:fromSq to:toSq promotion:promo]];
        [self.boardView refreshBoard];
        self.capturedView.flipped = self.boardView.flipped;
        [self.capturedView refreshCaptured];
        if ([self checkOfflineGameOver]) return;

        self.boardView.interactionEnabledForMoves = NO;
        self.statusLabel.text = @"Bot is thinking...";
        int depth = self.offlineDepth;
        ChessEngine *snapshot = [self.engine copy];
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            NSString *best = [snapshot bestMoveWithDepth:depth];
            dispatch_async(dispatch_get_main_queue(), ^{
                if (self.currentMode != PlayModeOfflineAI || self.inPostGameReview) return;
                if (best) {
                    [self.engine makeUCIMove:best];
                    [self recordUCIMove:best];
                }
                [self.boardView refreshBoard];
                self.capturedView.flipped = self.boardView.flipped;
                [self.capturedView refreshCaptured];
                if (![self checkOfflineGameOver]) {
                    self.boardView.interactionEnabledForMoves = YES;
                    self.statusLabel.text = @"Your turn (White)";
                }
            });
        });
    } else if (self.currentMode == PlayModePassAndPlay) {
        if (![self.engine makeMoveFrom:fromSq to:toSq promotion:promo]) return;
        [self recordUCIMove:[self uciFrom:fromSq to:toSq promotion:promo]];
        [self.boardView refreshBoard];
        self.capturedView.flipped = self.boardView.flipped;
        [self.capturedView refreshCaptured];
        if (![self checkOfflineGameOver]) {
            self.statusLabel.text = (self.engine.sideToMove == ChessColorWhite) ? @"White's turn" : @"Black's turn";
        }
    } else if (self.currentMode == PlayModeLocalWiFi) {
        if (![self.engine makeMoveFrom:fromSq to:toSq promotion:promo]) return;
        NSString *uci = [self uciFrom:fromSq to:toSq promotion:promo];
        [self recordUCIMove:uci];
        [[LocalMultiplayerManager sharedManager] sendMoveUCI:uci];
        [self.boardView refreshBoard];
        self.capturedView.flipped = self.boardView.flipped;
        [self.capturedView refreshCaptured];
        if (![self checkOfflineGameOver]) {
            [self saveCurrentLocalWiFiGameWithPeer:[LocalMultiplayerManager sharedManager].connectedPeerName];
            self.boardView.interactionEnabledForMoves = NO;
            self.statusLabel.text = @"Opponent's turn...";
        } else {
            [self removeSavedLocalWiFiGameId:self.localGameId];
        }
    } else if (self.currentMode == PlayModeLichessOnline) {
        NSString *uci = [self uciFrom:fromSq to:toSq promotion:promo];

        self.boardView.interactionEnabledForMoves = NO;
        self.statusLabel.text = @"Sending move...";
        [[LichessClient sharedClient] sendMove:uci forGame:self.activeGameId completion:^(NSError *error) {
            if (error) {
                self.boardView.interactionEnabledForMoves = YES;
                self.statusLabel.text = @"Move failed - try again";
            }
        }];
    }
}

- (BOOL)checkOfflineGameOver {
    ChessGameResult res = [self.engine gameResult];
    if (res == ChessGameResultOngoing) return NO;
    NSString *msg = @"Draw!";
    if (res == ChessGameResultCheckmateWhiteWins) msg = @"Checkmate! White wins!";
    else if (res == ChessGameResultCheckmateBlackWins) msg = @"Checkmate! Black wins!";
    else if (res == ChessGameResultStalemate) msg = @"Stalemate - draw!";
    else if (res == ChessGameResultDrawFiftyMove) msg = @"Draw - 50-move rule!";
    else if (res == ChessGameResultDrawInsufficientMaterial) msg = @"Draw - not enough pieces!";
    [self enterPostGameReviewWithMessage:msg];
    return YES;
}

#pragma mark - Buttons

- (void)resignTapped {
    if (self.inPostGameReview) return;
    if (self.currentMode == PlayModeOfflineAI || self.currentMode == PlayModePassAndPlay) {
        NSString *msg = (self.engine.sideToMove == ChessColorWhite) ? @"White resigned." : @"Black resigned.";
        [self enterPostGameReviewWithMessage:msg];
    } else if (self.currentMode == PlayModeLocalWiFi) {
        [[LocalMultiplayerManager sharedManager] sendResign];
        [self removeSavedLocalWiFiGameId:self.localGameId];
        [self enterPostGameReviewWithMessage:@"You resigned."];
    } else if (self.currentMode == PlayModeLichessOnline && self.activeGameId.length > 0) {
        if (self.appliedMoveCount < 2) {
            [[LichessClient sharedClient] abortGame:self.activeGameId completion:nil];
        } else {
            [[LichessClient sharedClient] resignGame:self.activeGameId completion:nil];
        }
    }
}

- (void)flipTapped {
    self.boardView.flipped = !self.boardView.flipped;
    self.capturedView.flipped = self.boardView.flipped;
    [self.capturedView refreshCaptured];
}

- (void)backToLobbyTapped {
    if (self.inPostGameReview) {
        [self showLobby];
        return;
    }
    if ([TimeLimitManager sharedManager].isGameInProgress &&
        (self.currentMode == PlayModeLichessOnline || self.currentMode == PlayModeLocalWiFi)) {
        NSString *msg = (self.currentMode == PlayModeLocalWiFi)
            ? [NSString stringWithFormat:@"Your Wi-Fi game #%@ is saved so you can resume it later from Host Wi-Fi Game.", self.localGameId ?: @""]
            : @"Your online game is still running. Return to lobby?";
        UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Leave Game?"
                                                                   message:msg
                                                            preferredStyle:UIAlertControllerStyleAlert];
        [ac addAction:[UIAlertAction actionWithTitle:@"Stay" style:UIAlertActionStyleCancel handler:nil]];
        [ac addAction:[UIAlertAction actionWithTitle:@"Leave" style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
            if (self.currentMode == PlayModeLocalWiFi) {
                [self saveCurrentLocalWiFiGameWithPeer:[LocalMultiplayerManager sharedManager].connectedPeerName];
            }
            [self showLobby];
        }]];
        [self presentViewController:ac animated:YES completion:nil];
        return;
    }
    [self showLobby];
}

- (void)showAlert:(NSString *)title message:(NSString *)msg {
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:title message:msg preferredStyle:UIAlertControllerStyleAlert];
    [ac addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:ac animated:YES completion:nil];
}

@end
