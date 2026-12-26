#import "CBPlayerViewController.h"
#import "CBStampView.h"
#import "CBPhotos.h"
#import "TimeLimitManager.h"
#import <MultipeerConnectivity/MultipeerConnectivity.h>

static NSString *const CBServiceType = @"cb-bingo-lan";

@interface CBPlayerViewController () <MCSessionDelegate, MCNearbyServiceBrowserDelegate>
@property (nonatomic, assign) CBDeckType deck;
@property (nonatomic, assign) NSInteger cardIndex;
@property (nonatomic, assign) BOOL isShuffled;
@property (nonatomic, strong) NSArray<NSString *> *boardSlugs;
@property (nonatomic, strong) NSMutableDictionary<NSNumber *, NSNumber *> *stamps;
@property (nonatomic, strong) NSMutableSet<NSString *> *calledSlugs;
@property (nonatomic, assign) BOOL followHostCalls;
@property (nonatomic, assign) CBStampStyle selectedStamp;
@property (nonatomic, assign) NSInteger lastRound;
@property (nonatomic, assign) NSInteger lastPhotoRev;
@property (nonatomic, copy) NSString *hostIP;

@property (nonatomic, strong) MCPeerID *peerID;
@property (nonatomic, strong) MCSession *session;
@property (nonatomic, strong) MCNearbyServiceBrowser *browser;

@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UILabel *cardTitleLabel;
@property (nonatomic, strong) UILabel *lastCalledLabel;
@property (nonatomic, strong) UIButton *bingoButton;
@property (nonatomic, strong) NSMutableArray<UIButton *> *cellButtons;
@property (nonatomic, strong) NSMutableArray<UIImageView *> *cellImageViews;
@property (nonatomic, strong) NSMutableArray<UILabel *> *cellLabels;
@property (nonatomic, strong) NSMutableArray<CBStampView *> *cellStamps;
@property (nonatomic, strong) NSMutableArray<UIButton *> *stampButtons;
@property (nonatomic, strong) UIView *drawFlash;
@property (nonatomic, strong) UIImageView *drawFlashImage;
@property (nonatomic, strong) UILabel *drawFlashLabel;
@property (nonatomic, assign) NSInteger lastCalledCount;
@property (nonatomic, assign) NSInteger flashToken;
@property (nonatomic, assign) BOOL cardLocked;
@property (nonatomic, strong) UIButton *prevButton;
@property (nonatomic, strong) UIButton *nextButton;
@property (nonatomic, strong) UIButton *shuffleButton;
@property (nonatomic, strong) UIButton *deckButton;
@end

@implementation CBPlayerViewController

- (instancetype)initWithDeck:(CBDeckType)deck {
    self = [super init];
    if (self) {
        _deck = deck;
        _cardIndex = 0;
        _selectedStamp = CBStampRedStar;
        _stamps = [NSMutableDictionary dictionary];
        _calledSlugs = [NSMutableSet set];
        _cellButtons = [NSMutableArray array];
        _cellImageViews = [NSMutableArray array];
        _cellLabels = [NSMutableArray array];
        _cellStamps = [NSMutableArray array];
        _stampButtons = [NSMutableArray array];
        _lastCalledCount = -1;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = [CBData shortNameForDeck:self.deck];
    self.view.backgroundColor = [UIColor colorWithRed:0.97 green:0.95 blue:0.92 alpha:1.0];

    UIBarButtonItem *clearItem = [[UIBarButtonItem alloc] initWithTitle:@"Clear" style:UIBarButtonItemStylePlain target:self action:@selector(clearStamps)];
    self.navigationItem.rightBarButtonItem = clearItem;

    CGFloat W = 768.0;

    // Top control strip: Host status + Card switcher + Shuffle
    self.statusLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 8, 250, 32)];
    self.statusLabel.font = [UIFont boldSystemFontOfSize:13.0];
    self.statusLabel.textColor = [UIColor colorWithWhite:0.35 alpha:1.0];
    self.statusLabel.text = @"Searching for Host...";
    [self.view addSubview:self.statusLabel];

    UIButton *prevBtn = [self makeSmallButton:@"◀" frame:CGRectMake(280, 6, 46, 36) color:[UIColor colorWithWhite:0.2 alpha:1.0]];
    [prevBtn addTarget:self action:@selector(prevCard) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:prevBtn];
    self.prevButton = prevBtn;

    self.cardTitleLabel = [[UILabel alloc] initWithFrame:CGRectMake(332, 6, 128, 36)];
    self.cardTitleLabel.textAlignment = NSTextAlignmentCenter;
    self.cardTitleLabel.font = [UIFont boldSystemFontOfSize:18.0];
    self.cardTitleLabel.textColor = [UIColor blackColor];
    [self.view addSubview:self.cardTitleLabel];

    UIButton *nextBtn = [self makeSmallButton:@"▶" frame:CGRectMake(466, 6, 46, 36) color:[UIColor colorWithWhite:0.2 alpha:1.0]];
    [nextBtn addTarget:self action:@selector(nextCard) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:nextBtn];
    self.nextButton = nextBtn;

    UIButton *shufBtn = [self makeSmallButton:@"Shuffle" frame:CGRectMake(526, 6, 98, 36) color:[UIColor colorWithRed:0.12 green:0.43 blue:0.22 alpha:1.0]];
    [shufBtn addTarget:self action:@selector(shuffleCard) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:shufBtn];
    self.shuffleButton = shufBtn;

    UIButton *deckBtn = [self makeSmallButton:@"Deck" frame:CGRectMake(636, 6, 108, 36) color:[UIColor colorWithRed:0.72 green:0.13 blue:0.17 alpha:1.0]];
    [deckBtn addTarget:self action:@selector(toggleDeck) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:deckBtn];
    self.deckButton = deckBtn;

    // Last-called banner
    self.lastCalledLabel = [[UILabel alloc] initWithFrame:CGRectMake(24, 50, W - 48, 34)];
    self.lastCalledLabel.backgroundColor = [UIColor whiteColor];
    self.lastCalledLabel.layer.cornerRadius = 8.0;
    self.lastCalledLabel.layer.masksToBounds = YES;
    self.lastCalledLabel.layer.borderWidth = 2.0;
    self.lastCalledLabel.layer.borderColor = [UIColor colorWithRed:0.12 green:0.43 blue:0.22 alpha:1.0].CGColor;
    self.lastCalledLabel.textAlignment = NSTextAlignmentCenter;
    self.lastCalledLabel.font = [UIFont boldSystemFontOfSize:16.0];
    self.lastCalledLabel.textColor = [UIColor colorWithRed:0.12 green:0.43 blue:0.22 alpha:1.0];
    self.lastCalledLabel.text = @"Waiting for host to draw a card (or play on your own!)";
    [self.view addSubview:self.lastCalledLabel];

    // B-I-N-G-O Board
    CGFloat boardX = 24.0;
    CGFloat boardY = 92.0;
    CGFloat boardW = W - 48.0; // 720
    CGFloat cellW = boardW / 5.0; // 144
    CGFloat headerH = 44.0;
    CGFloat cellH = 142.0;

    UIView *boardContainer = [[UIView alloc] initWithFrame:CGRectMake(boardX, boardY, boardW, headerH + cellH * 5)];
    boardContainer.backgroundColor = [UIColor whiteColor];
    boardContainer.layer.borderWidth = 3.0;
    boardContainer.layer.borderColor = [UIColor blackColor].CGColor;
    [self.view addSubview:boardContainer];

    NSArray *letters = @[@"B", @"I", @"N", @"G", @"O"];
    for (int c = 0; c < 5; c++) {
        UILabel *hl = [[UILabel alloc] initWithFrame:CGRectMake(c * cellW, 0, cellW, headerH)];
        hl.text = letters[c];
        hl.textAlignment = NSTextAlignmentCenter;
        hl.font = [UIFont boldSystemFontOfSize:26.0];
        hl.textColor = [UIColor whiteColor];
        hl.backgroundColor = [UIColor blackColor];
        hl.layer.borderWidth = 1.0;
        hl.layer.borderColor = [UIColor whiteColor].CGColor;
        [boardContainer addSubview:hl];
    }

    for (int pos = 0; pos < 25; pos++) {
        int r = pos / 5;
        int c = pos % 5;
        UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
        btn.frame = CGRectMake(c * cellW, headerH + r * cellH, cellW, cellH);
        btn.backgroundColor = [UIColor whiteColor];
        btn.layer.borderWidth = 1.25;
        btn.layer.borderColor = [UIColor blackColor].CGColor;
        btn.tag = pos;
        [btn addTarget:self action:@selector(cellTapped:) forControlEvents:UIControlEventTouchUpInside];
        [boardContainer addSubview:btn];

        UIImageView *iv = [[UIImageView alloc] initWithFrame:CGRectMake(14, 6, cellW - 28, cellH - 34)];
        iv.contentMode = UIViewContentModeScaleAspectFit;
        iv.userInteractionEnabled = NO;
        [btn addSubview:iv];

        UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(4, cellH - 26, cellW - 8, 22)];
        lbl.textAlignment = NSTextAlignmentCenter;
        lbl.font = [UIFont boldSystemFontOfSize:13.0];
        lbl.textColor = [UIColor blackColor];
        lbl.adjustsFontSizeToFitWidth = YES;
        lbl.userInteractionEnabled = NO;
        [btn addSubview:lbl];

        CBStampView *sv = [[CBStampView alloc] initWithFrame:btn.bounds];
        [btn addSubview:sv];

        [self.cellButtons addObject:btn];
        [self.cellImageViews addObject:iv];
        [self.cellLabels addObject:lbl];
        [self.cellStamps addObject:sv];

        if (pos == 12) {
            lbl.text = @"FREE SPACE";
            lbl.font = [UIFont boldSystemFontOfSize:14.0];
            iv.image = [self freeStarImage];
        }
    }

    // Stamp Picker Row at bottom
    CGFloat barY = 858.0;
    NSArray *styles = @[@(CBStampRedStar), @(CBStampGreenCircle), @(CBStampGoldStar), @(CBStampBlueHeart), @(CBStampPurpleCircle), @(CBStampEraser)];
    NSArray *glyphs = @[@"★", @"●", @"★", @"♥", @"●", @"✕"];
    NSArray *colors = @[
        [UIColor colorWithRed:0.86 green:0.15 blue:0.18 alpha:1.0],
        [UIColor colorWithRed:0.12 green:0.58 blue:0.25 alpha:1.0],
        [UIColor colorWithRed:0.90 green:0.65 blue:0.05 alpha:1.0],
        [UIColor colorWithRed:0.14 green:0.45 blue:0.85 alpha:1.0],
        [UIColor colorWithRed:0.55 green:0.22 blue:0.75 alpha:1.0],
        [UIColor colorWithWhite:0.35 alpha:1.0]
    ];

    CGFloat sw = 68.0;
    CGFloat sgap = 12.0;
    CGFloat sx = 24.0;
    for (NSUInteger i = 0; i < styles.count; i++) {
        UIButton *sb = [UIButton buttonWithType:UIButtonTypeCustom];
        sb.frame = CGRectMake(sx + i * (sw + sgap), barY, sw, 68.0);
        sb.backgroundColor = [UIColor whiteColor];
        sb.layer.cornerRadius = 14.0;
        sb.layer.borderWidth = 3.0;
        sb.tag = [styles[i] integerValue];
        [sb setTitle:glyphs[i] forState:UIControlStateNormal];
        [sb setTitleColor:colors[i] forState:UIControlStateNormal];
        sb.titleLabel.font = [UIFont boldSystemFontOfSize:34.0];
        [sb addTarget:self action:@selector(stampPicked:) forControlEvents:UIControlEventTouchUpInside];
        [self.view addSubview:sb];
        [self.stampButtons addObject:sb];
    }

    // Call BINGO button on bottom right
    self.bingoButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.bingoButton.frame = CGRectMake(516, barY, 228, 68);
    self.bingoButton.backgroundColor = [UIColor colorWithWhite:0.65 alpha:1.0];
    self.bingoButton.layer.cornerRadius = 14.0;
    self.bingoButton.titleLabel.font = [UIFont boldSystemFontOfSize:22.0];
    [self.bingoButton setTitle:@"CALL BINGO!" forState:UIControlStateNormal];
    [self.bingoButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [self.bingoButton addTarget:self action:@selector(callBingoTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.bingoButton];

    self.drawFlash = [[UIView alloc] initWithFrame:self.view.bounds];
    self.drawFlash.backgroundColor = [UIColor colorWithWhite:0.05 alpha:0.62];
    self.drawFlash.hidden = YES;
    self.drawFlash.userInteractionEnabled = NO;
    self.drawFlash.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:self.drawFlash];

    UIView *card = [[UIView alloc] initWithFrame:CGRectMake(84, 210, W - 168, 500)];
    card.backgroundColor = [UIColor whiteColor];
    card.layer.cornerRadius = 20.0;
    card.layer.borderWidth = 5.0;
    card.layer.borderColor = [UIColor blackColor].CGColor;
    [self.drawFlash addSubview:card];

    self.drawFlashImage = [[UIImageView alloc] initWithFrame:CGRectMake(40, 36, card.bounds.size.width - 80, 360)];
    self.drawFlashImage.contentMode = UIViewContentModeScaleAspectFit;
    [card addSubview:self.drawFlashImage];

    self.drawFlashLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, 410, card.bounds.size.width - 32, 64)];
    self.drawFlashLabel.textAlignment = NSTextAlignmentCenter;
    self.drawFlashLabel.font = [UIFont boldSystemFontOfSize:34.0];
    self.drawFlashLabel.textColor = [UIColor blackColor];
    self.drawFlashLabel.adjustsFontSizeToFitWidth = YES;
    [card addSubview:self.drawFlashLabel];

    [self updateStampButtons];
    [self loadPresetCard:0];
    [self startMultipeer];
}

- (void)flashDrawnSlug:(NSString *)slug {
    if (!slug.length) return;
    self.flashToken++;
    NSInteger token = self.flashToken;
    self.drawFlashImage.image = [CBData imageForSlug:slug];
    self.drawFlashLabel.text = [CBData labelForSlug:slug];
    self.drawFlash.alpha = 1.0;
    self.drawFlash.hidden = NO;
    [self.view bringSubviewToFront:self.drawFlash];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        if (token != self.flashToken) return;
        [UIView animateWithDuration:0.25 animations:^{
            self.drawFlash.alpha = 0.0;
        } completion:^(BOOL finished) {
            if (token == self.flashToken) {
                self.drawFlash.hidden = YES;
                self.drawFlash.alpha = 1.0;
            }
        }];
    });
}

- (UIImage *)freeStarImage {
    CGSize sz = CGSizeMake(120, 120);
    UIGraphicsBeginImageContextWithOptions(sz, NO, 2.0);
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGContextSetStrokeColorWithColor(ctx, [UIColor blackColor].CGColor);
    CGContextSetLineWidth(ctx, 5.0);
    CGContextSetLineJoin(ctx, kCGLineJoinRound);
    CGMutablePathRef p = CGPathCreateMutable();
    for (int i = 0; i < 10; i++) {
        CGFloat ang = -M_PI_2 + i * (M_PI / 5.0);
        CGFloat r = (i % 2 == 0) ? 50.0 : 22.0;
        CGFloat x = 60.0 + r * cos(ang);
        CGFloat y = 60.0 + r * sin(ang);
        if (i == 0) CGPathMoveToPoint(p, NULL, x, y);
        else CGPathAddLineToPoint(p, NULL, x, y);
    }
    CGPathCloseSubpath(p);
    CGContextAddPath(ctx, p);
    CGContextStrokePath(ctx);
    CGPathRelease(p);
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return img;
}

- (UIButton *)makeSmallButton:(NSString *)title frame:(CGRect)frame color:(UIColor *)color {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
    b.frame = frame;
    b.backgroundColor = color;
    b.layer.cornerRadius = 8.0;
    [b setTitle:title forState:UIControlStateNormal];
    [b setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    b.titleLabel.font = [UIFont boldSystemFontOfSize:15.0];
    return b;
}

- (void)dealloc {
    [self.browser stopBrowsingForPeers];
    [self.session disconnect];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [TimeLimitManager sharedManager].isGameInProgress = YES;
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [TimeLimitManager sharedManager].isGameInProgress = NO;
    if (self.isMovingFromParentViewController) {
        [self.browser stopBrowsingForPeers];
        [self.session disconnect];
        [CBPhotos clearSessionPhotos];
    }
}

- (void)startMultipeer {
    NSString *name = [UIDevice currentDevice].name;
    self.peerID = [[MCPeerID alloc] initWithDisplayName:(name.length ? name : @"Kid iPad")];
    self.session = [[MCSession alloc] initWithPeer:self.peerID securityIdentity:nil encryptionPreference:MCEncryptionNone];
    self.session.delegate = self;

    self.browser = [[MCNearbyServiceBrowser alloc] initWithPeer:self.peerID serviceType:CBServiceType];
    self.browser.delegate = self;
    [self.browser startBrowsingForPeers];
}

- (void)downloadHostPhotos:(NSInteger)photoCount {
    NSString *ip = self.hostIP;
    if (!ip.length) ip = @"bingo.local";
    NSInteger count = photoCount;
    if (count > [CBPhotos maxPhotoCount]) count = [CBPhotos maxPhotoCount];
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        [CBPhotos clearSessionPhotos];
        for (NSInteger i = 1; i <= count; i++) {
            NSString *slug = [NSString stringWithFormat:@"kid_photo_%ld", (long)i];
            NSString *urlStr = [NSString stringWithFormat:@"http://%@:8088/img/%@", ip, slug];
            NSURL *url = [NSURL URLWithString:urlStr];
            NSData *data = url ? [NSData dataWithContentsOfURL:url] : nil;
            if (!data.length && [ip isEqualToString:@"bingo.local"] == NO) {
                NSURL *fallback = [NSURL URLWithString:[NSString stringWithFormat:@"http://bingo.local:8088/img/%@", slug]];
                data = [NSData dataWithContentsOfURL:fallback];
            }
            if (data.length) {
                [CBPhotos saveSessionPhotoData:data slug:slug];
            }
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            if (self.deck == CBDeckBirthday) {
                if (!self.cardLocked) {
                    if (self.isShuffled) {
                        self.boardSlugs = [CBData shuffledCardForDeck:self.deck];
                    } else {
                        self.boardSlugs = [CBData presetCard:self.cardIndex forDeck:self.deck];
                    }
                }
                [self refreshBoard];
            }
        });
    });
}

- (void)setCardControlsLocked:(BOOL)locked {
    self.cardLocked = locked;
    self.prevButton.enabled = !locked;
    self.nextButton.enabled = !locked;
    self.shuffleButton.enabled = !locked;
    self.deckButton.enabled = !locked;
    self.prevButton.alpha = locked ? 0.45 : 1.0;
    self.nextButton.alpha = locked ? 0.45 : 1.0;
    self.shuffleButton.alpha = locked ? 0.45 : 1.0;
    self.deckButton.alpha = locked ? 0.45 : 1.0;
}

- (void)applyAssignedCard:(NSDictionary *)asg clearMarks:(BOOL)clearMarks {
    NSArray *slugs = asg[@"slugs"];
    if (![slugs isKindOfClass:[NSArray class]] || slugs.count < 24) return;
    NSInteger cardNum = [asg[@"card"] integerValue];
    if (cardNum < 1) cardNum = 1;
    NSString *deckKey = asg[@"deck"];
    if ([deckKey isKindOfClass:[NSString class]] && deckKey.length) {
        self.deck = [CBData deckFromKey:deckKey];
        self.title = [CBData shortNameForDeck:self.deck];
    }
    BOOL same = (self.cardLocked && self.cardIndex == (cardNum - 1) && [self.boardSlugs isEqualToArray:slugs]);
    self.cardIndex = cardNum - 1;
    self.isShuffled = NO;
    self.boardSlugs = [slugs subarrayWithRange:NSMakeRange(0, 24)];
    self.cardTitleLabel.text = [NSString stringWithFormat:@"Card #%ld", (long)cardNum];
    [self setCardControlsLocked:YES];
    if (clearMarks || !same) {
        [self.stamps removeAllObjects];
    }
    [self refreshBoard];
}

- (void)sendJoinToHost {
    if (self.session.connectedPeers.count == 0) return;
    NSDictionary *payload = @{
        @"type": @"join",
        @"name": self.peerID.displayName ?: @"Kid iPad"
    };
    NSData *data = [NSJSONSerialization dataWithJSONObject:payload options:0 error:nil];
    if (data) {
        [self.session sendData:data toPeers:self.session.connectedPeers withMode:MCSessionSendDataReliable error:nil];
    }
}

- (void)loadPresetCard:(NSInteger)idx {
    if (self.cardLocked) return;
    self.cardIndex = (idx + [CBData presetCardCount]) % [CBData presetCardCount];
    self.isShuffled = NO;
    self.boardSlugs = [CBData presetCard:self.cardIndex forDeck:self.deck];
    self.cardTitleLabel.text = [NSString stringWithFormat:@"Card #%ld", (long)(self.cardIndex + 1)];
    [self.stamps removeAllObjects];
    [self refreshBoard];
}

- (void)prevCard { if (!self.cardLocked) [self loadPresetCard:self.cardIndex - 1]; }
- (void)nextCard { if (!self.cardLocked) [self loadPresetCard:self.cardIndex + 1]; }

- (void)shuffleCard {
    if (self.cardLocked) return;
    self.isShuffled = YES;
    self.boardSlugs = [CBData shuffledCardForDeck:self.deck];
    self.cardTitleLabel.text = @"Shuffled!";
    [self.stamps removeAllObjects];
    [self refreshBoard];
}

- (void)toggleDeck {
    if (self.cardLocked) return;
    self.deck = [CBData nextDeck:self.deck];
    self.title = [CBData shortNameForDeck:self.deck];
    [self loadPresetCard:self.cardIndex];
}

- (void)clearStamps {
    [self.stamps removeAllObjects];
    [self refreshBoard];
}

- (void)stampPicked:(UIButton *)sender {
    self.selectedStamp = (CBStampStyle)sender.tag;
    [self updateStampButtons];
}

- (void)updateStampButtons {
    for (UIButton *b in self.stampButtons) {
        BOOL sel = (b.tag == self.selectedStamp);
        b.layer.borderColor = sel ? [UIColor blackColor].CGColor : [UIColor colorWithWhite:0.80 alpha:1.0].CGColor;
        b.backgroundColor = sel ? [UIColor colorWithRed:1.0 green:0.96 blue:0.80 alpha:1.0] : [UIColor whiteColor];
    }
}

- (NSString *)slugForPosition:(NSInteger)pos {
    if (pos == 12 || pos < 0 || pos > 24) return nil;
    NSInteger bIdx = (pos < 12) ? pos : (pos - 1);
    if (bIdx < 0 || bIdx >= (NSInteger)self.boardSlugs.count) return nil;
    return self.boardSlugs[bIdx];
}

- (BOOL)canMarkPosition:(NSInteger)pos {
    if (pos == 12) return YES;
    if (!self.followHostCalls) return YES;
    NSString *slug = [self slugForPosition:pos];
    return slug.length && [self.calledSlugs containsObject:slug];
}

- (void)cellTapped:(UIButton *)sender {
    NSInteger pos = sender.tag;
    NSNumber *key = @(pos);
    BOOL erasing = (self.selectedStamp == CBStampEraser) || ([self.stamps[key] integerValue] == self.selectedStamp);
    if (!erasing && ![self canMarkPosition:pos]) {
        self.lastCalledLabel.text = @"Wait until that picture is called.";
        return;
    }
    if (self.selectedStamp == CBStampEraser) {
        [self.stamps removeObjectForKey:key];
    } else if ([self.stamps[key] integerValue] == self.selectedStamp) {
        [self.stamps removeObjectForKey:key];
    } else {
        self.stamps[key] = @(self.selectedStamp);
    }
    [self refreshBoard];
}

- (BOOL)playerHasRealBingo {
    if (self.followHostCalls) {
        return [CBData cardHasBingo:self.boardSlugs calledSlugs:self.calledSlugs];
    }
    NSSet *stampedKeys = [NSSet setWithArray:self.stamps.allKeys];
    return [CBData winningLineForStampedSet:stampedKeys] != nil;
}

- (void)refreshBoard {
    NSInteger bIdx = 0;
    for (int pos = 0; pos < 25; pos++) {
        UIButton *btn = self.cellButtons[pos];
        btn.backgroundColor = [UIColor whiteColor];

        if (pos == 12) {
            self.cellStamps[pos].stampStyle = (CBStampStyle)[self.stamps[@(pos)] integerValue];
            continue;
        }
        NSString *slug = self.boardSlugs[bIdx++];
        self.cellImageViews[pos].image = [CBData imageForSlug:slug];
        self.cellLabels[pos].text = [CBData labelForSlug:slug];
        self.cellStamps[pos].stampStyle = (CBStampStyle)[self.stamps[@(pos)] integerValue];
        BOOL called = [self canMarkPosition:pos];
        btn.alpha = (self.followHostCalls && !called) ? 0.55 : 1.0;
    }

    self.bingoButton.backgroundColor = [UIColor colorWithRed:0.16 green:0.36 blue:0.70 alpha:1.0];
    [self.bingoButton setTitle:@"CALL BINGO!" forState:UIControlStateNormal];
}

- (void)callBingoTapped {
    if (![self playerHasRealBingo]) {
        UIAlertController *nope = [UIAlertController alertControllerWithTitle:@"Not yet"
                                                                      message:@"Sorry, that is not a Bingo yet."
                                                               preferredStyle:UIAlertControllerStyleAlert];
        [nope addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:nope animated:YES completion:nil];
        return;
    }
    if (self.session.connectedPeers.count > 0) {
        NSDictionary *payload = @{
            @"type": @"bingo",
            @"name": self.peerID.displayName ?: @"Player",
            @"card": @(self.cardIndex + 1)
        };
        NSData *data = [NSJSONSerialization dataWithJSONObject:payload options:0 error:nil];
        if (data) {
            [self.session sendData:data toPeers:self.session.connectedPeers withMode:MCSessionSendDataReliable error:nil];
        }
    }
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Bingo claim sent"
                                                                message:@"You called Bingo. The caller will check it."
                                                         preferredStyle:UIAlertControllerStyleAlert];
    [ac addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:ac animated:YES completion:nil];
}

#pragma mark - MCNearbyServiceBrowserDelegate

- (void)browser:(MCNearbyServiceBrowser *)browser foundPeer:(MCPeerID *)peerID withDiscoveryInfo:(NSDictionary<NSString *,NSString *> *)info {
    [browser invitePeer:peerID toSession:self.session withContext:nil timeout:15];
}

- (void)browser:(MCNearbyServiceBrowser *)browser lostPeer:(MCPeerID *)peerID {}

#pragma mark - MCSessionDelegate

- (void)session:(MCSession *)session peer:(MCPeerID *)peerID didChangeState:(MCSessionState)state {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (state == MCSessionStateConnected) {
            self.statusLabel.text = [NSString stringWithFormat:@"Host: %@", peerID.displayName];
            self.statusLabel.textColor = [UIColor colorWithRed:0.12 green:0.43 blue:0.22 alpha:1.0];
            [self sendJoinToHost];
        } else if (session.connectedPeers.count == 0) {
            self.statusLabel.text = @"Searching for Host...";
            self.statusLabel.textColor = [UIColor colorWithWhite:0.35 alpha:1.0];
            self.followHostCalls = NO;
            [self setCardControlsLocked:NO];
        }
    });
}

- (void)session:(MCSession *)session didReceiveData:(NSData *)data fromPeer:(MCPeerID *)peerID {
    NSDictionary *msg = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
    if (![msg isKindOfClass:[NSDictionary class]]) return;
    if ([msg[@"type"] isEqualToString:@"card"]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self applyAssignedCard:msg clearMarks:YES];
        });
        return;
    }
    if (![msg[@"type"] isEqualToString:@"state"]) return;

    dispatch_async(dispatch_get_main_queue(), ^{
        NSString *deckKey = msg[@"deck"];
        CBDeckType hostDeck = [CBData deckFromKey:deckKey];
        if (hostDeck != self.deck) {
            self.deck = hostDeck;
            self.title = [CBData shortNameForDeck:self.deck];
        }
        NSInteger round = [msg[@"round"] integerValue];
        BOOL newRound = (self.lastRound > 0 && round != self.lastRound);
        if (newRound) {
            [self.stamps removeAllObjects];
            [self.calledSlugs removeAllObjects];
            self.lastCalledCount = 0;
            self.drawFlash.hidden = YES;
        }
        self.lastRound = round;
        self.followHostCalls = YES;
        NSDictionary *assignments = msg[@"assignments"];
        NSString *myKey = [@"ipad:" stringByAppendingString:self.peerID.displayName ?: @"Kid iPad"];
        NSDictionary *mine = [assignments isKindOfClass:[NSDictionary class]] ? assignments[myKey] : nil;
        if ([mine isKindOfClass:[NSDictionary class]]) {
            [self applyAssignedCard:mine clearMarks:newRound];
        }
        NSArray *called = msg[@"calledSlugs"];
        [self.calledSlugs removeAllObjects];
        if ([called isKindOfClass:[NSArray class]]) {
            for (NSString *slug in called) {
                if ([slug isKindOfClass:[NSString class]] && slug.length) {
                    [self.calledSlugs addObject:slug];
                }
            }
        }

        NSString *lastLabel = msg[@"lastLabel"];
        NSString *lastSlug = msg[@"lastSlug"];
        NSInteger count = [msg[@"calledCount"] integerValue];
        NSInteger pile = [msg[@"pileCount"] integerValue];
        if (pile <= 0) pile = (NSInteger)[CBData slugsForDeck:self.deck].count;
        if (lastLabel.length > 0) {
            self.lastCalledLabel.text = [NSString stringWithFormat:@"Last Called: %@  (%ld / %ld)", lastLabel, (long)count, (long)pile];
        } else {
            self.lastCalledLabel.text = @"New Round! Waiting for Host to draw...";
        }
        if (self.lastCalledCount >= 0 && count > self.lastCalledCount && [lastSlug isKindOfClass:[NSString class]] && lastSlug.length) {
            [self flashDrawnSlug:lastSlug];
        }
        self.lastCalledCount = count;

        NSString *hostIP = msg[@"hostIP"];
        if ([hostIP isKindOfClass:[NSString class]] && hostIP.length) self.hostIP = hostIP;
        NSInteger photoRev = [msg[@"photoRev"] integerValue];
        NSInteger photoCount = [msg[@"photoCount"] integerValue];
        if (self.deck == CBDeckBirthday && photoCount > 0 && photoRev != self.lastPhotoRev) {
            self.lastPhotoRev = photoRev;
            [self downloadHostPhotos:photoCount];
        }
        [self refreshBoard];
    });
}

- (void)session:(MCSession *)session didReceiveStream:(NSInputStream *)stream withName:(NSString *)streamName fromPeer:(MCPeerID *)peerID {}
- (void)session:(MCSession *)session didStartReceivingResourceWithName:(NSString *)resourceName fromPeer:(MCPeerID *)peerID withProgress:(NSProgress *)progress {}
- (void)session:(MCSession *)session didFinishReceivingResourceWithName:(NSString *)resourceName fromPeer:(MCPeerID *)peerID atURL:(NSURL *)localURL withError:(NSError *)error {}

@end
