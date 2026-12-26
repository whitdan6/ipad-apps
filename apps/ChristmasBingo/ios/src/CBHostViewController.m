#import "CBHostViewController.h"
#import "CBWebServer.h"
#import "CBMDNSResponder.h"
#import "CBPhotos.h"
#import "TimeLimitManager.h"
#import <CoreImage/CoreImage.h>
#import <MultipeerConnectivity/MultipeerConnectivity.h>

static NSString *const CBServiceType = @"cb-bingo-lan";

@interface CBHostViewController () <MCSessionDelegate, MCNearbyServiceAdvertiserDelegate, CBWebServerDelegate>
@property (nonatomic, assign) CBDeckType deck;
@property (nonatomic, assign) NSInteger roundNumber;
@property (nonatomic, strong) NSMutableArray<NSString *> *drawPile;
@property (nonatomic, strong) NSMutableArray<NSString *> *calledSlugs;

@property (nonatomic, strong) MCPeerID *peerID;
@property (nonatomic, strong) MCSession *session;
@property (nonatomic, strong) MCNearbyServiceAdvertiser *advertiser;
@property (nonatomic, strong) CBWebServer *webServer;
@property (nonatomic, strong) CBMDNSResponder *mdnsResponder;
@property (nonatomic, strong) NSMutableSet<NSString *> *webPlayerNames;
@property (nonatomic, strong) NSMutableDictionary<NSString *, NSDictionary *> *cardAssignments;
@property (nonatomic, strong) NSLock *cardLock;

@property (nonatomic, strong) UISegmentedControl *deckSwitch;
@property (nonatomic, strong) UILabel *urlBanner;
@property (nonatomic, strong) UILabel *urlSubLabel;
@property (nonatomic, strong) UIImageView *qrImageView;
@property (nonatomic, strong) UILabel *playersLabel;
@property (nonatomic, strong) UIImageView *currentImageView;
@property (nonatomic, strong) UILabel *currentNameLabel;
@property (nonatomic, strong) UILabel *countLabel;
@property (nonatomic, strong) UIButton *drawButton;
@property (nonatomic, strong) UIScrollView *historyScroll;
@property (nonatomic, strong) UIView *drawFlash;
@property (nonatomic, strong) UIImageView *drawFlashImage;
@property (nonatomic, strong) UILabel *drawFlashLabel;
@property (nonatomic, assign) NSInteger flashToken;
@end

@implementation CBHostViewController

- (instancetype)initWithDeck:(CBDeckType)deck {
    self = [super init];
    if (self) {
        _deck = deck;
        _roundNumber = 1;
        _calledSlugs = [NSMutableArray array];
        _webPlayerNames = [NSMutableSet set];
        _cardAssignments = [NSMutableDictionary dictionary];
        _cardLock = [[NSLock alloc] init];
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Host Caller";
    self.view.backgroundColor = [UIColor colorWithRed:0.97 green:0.95 blue:0.92 alpha:1.0];
    [CBPhotos clearSessionPhotos];

    UIBarButtonItem *resetItem = [[UIBarButtonItem alloc] initWithTitle:@"New Round" style:UIBarButtonItemStylePlain target:self action:@selector(confirmReset)];
    self.navigationItem.rightBarButtonItem = resetItem;

    CGFloat W = 768.0;

    // Theme toggle bar
    self.deckSwitch = [[UISegmentedControl alloc] initWithItems:@[@"Christmas", @"Birthday", @"Halloween", @"Party"]];
    self.deckSwitch.frame = CGRectMake(16, 12, 456, 40);
    self.deckSwitch.selectedSegmentIndex = (NSInteger)self.deck;
    self.deckSwitch.tintColor = [UIColor colorWithRed:0.16 green:0.36 blue:0.70 alpha:1.0];
    [self.deckSwitch addTarget:self action:@selector(deckSwitched:) forControlEvents:UIControlEventValueChanged];
    [self.view addSubview:self.deckSwitch];

    self.playersLabel = [[UILabel alloc] initWithFrame:CGRectMake(480, 12, W - 496, 40)];
    self.playersLabel.textAlignment = NSTextAlignmentRight;
    self.playersLabel.font = [UIFont boldSystemFontOfSize:15.0];
    self.playersLabel.textColor = [UIColor colorWithRed:0.12 green:0.43 blue:0.22 alpha:1.0];
    self.playersLabel.text = @"Waiting for players...";
    [self.view addSubview:self.playersLabel];

    // Join URL banner + scannable QR code card
    UIView *urlBox = [[UIView alloc] initWithFrame:CGRectMake(24, 62, W - 48, 122)];
    urlBox.backgroundColor = [UIColor colorWithRed:0.12 green:0.43 blue:0.22 alpha:1.0];
    urlBox.layer.cornerRadius = 12.0;
    [self.view addSubview:urlBox];

    self.qrImageView = [[UIImageView alloc] initWithFrame:CGRectMake(14, 11, 100, 100)];
    self.qrImageView.backgroundColor = [UIColor whiteColor];
    self.qrImageView.layer.cornerRadius = 6.0;
    self.qrImageView.layer.masksToBounds = YES;
    self.qrImageView.contentMode = UIViewContentModeScaleAspectFit;
    [urlBox addSubview:self.qrImageView];

    UILabel *scanHint = [[UILabel alloc] initWithFrame:CGRectMake(130, 14, urlBox.bounds.size.width - 146, 22)];
    scanHint.textColor = [UIColor colorWithRed:0.95 green:0.98 blue:0.95 alpha:0.9];
    scanHint.font = [UIFont boldSystemFontOfSize:13.0];
    scanHint.text = @"PHONES & COMPUTERS — SCAN QR OR OPEN:";
    [urlBox addSubview:scanHint];

    self.urlBanner = [[UILabel alloc] initWithFrame:CGRectMake(130, 38, urlBox.bounds.size.width - 146, 40)];
    self.urlBanner.textColor = [UIColor whiteColor];
    self.urlBanner.font = [UIFont boldSystemFontOfSize:28.0];
    self.urlBanner.adjustsFontSizeToFitWidth = YES;
    [urlBox addSubview:self.urlBanner];

    self.urlSubLabel = [[UILabel alloc] initWithFrame:CGRectMake(130, 80, urlBox.bounds.size.width - 146, 28)];
    self.urlSubLabel.textColor = [UIColor colorWithWhite:1.0 alpha:0.92];
    self.urlSubLabel.font = [UIFont systemFontOfSize:15.0];
    self.urlSubLabel.adjustsFontSizeToFitWidth = YES;
    [urlBox addSubview:self.urlSubLabel];

    // Current Drawn Card display
    UIView *stage = [[UIView alloc] initWithFrame:CGRectMake(114, 198, W - 228, 392)];
    stage.backgroundColor = [UIColor whiteColor];
    stage.layer.cornerRadius = 18.0;
    stage.layer.borderWidth = 4.0;
    stage.layer.borderColor = [UIColor blackColor].CGColor;
    [self.view addSubview:stage];

    self.countLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, 10, stage.bounds.size.width - 32, 26)];
    self.countLabel.textAlignment = NSTextAlignmentCenter;
    self.countLabel.font = [UIFont boldSystemFontOfSize:16.0];
    self.countLabel.textColor = [UIColor colorWithWhite:0.35 alpha:1.0];
    [stage addSubview:self.countLabel];

    self.currentImageView = [[UIImageView alloc] initWithFrame:CGRectMake(100, 42, stage.bounds.size.width - 200, 268)];
    self.currentImageView.contentMode = UIViewContentModeScaleAspectFit;
    [stage addSubview:self.currentImageView];

    self.currentNameLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, 320, stage.bounds.size.width - 32, 56)];
    self.currentNameLabel.textAlignment = NSTextAlignmentCenter;
    self.currentNameLabel.font = [UIFont boldSystemFontOfSize:34.0];
    self.currentNameLabel.textColor = [UIColor blackColor];
    self.currentNameLabel.adjustsFontSizeToFitWidth = YES;
    [stage addSubview:self.currentNameLabel];

    // Big Draw Next Card button
    self.drawButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.drawButton.frame = CGRectMake(114, 606, W - 228, 72);
    self.drawButton.backgroundColor = [UIColor colorWithRed:0.72 green:0.13 blue:0.17 alpha:1.0];
    self.drawButton.layer.cornerRadius = 14.0;
    self.drawButton.titleLabel.font = [UIFont boldSystemFontOfSize:27.0];
    [self.drawButton setTitle:@"DRAW NEXT CARD" forState:UIControlStateNormal];
    [self.drawButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [self.drawButton addTarget:self action:@selector(drawNextCard) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.drawButton];

    // Previously Called tray
    UILabel *histLbl = [[UILabel alloc] initWithFrame:CGRectMake(24, 692, W - 48, 26)];
    histLbl.text = @"CALLED CARDS HISTORY";
    histLbl.font = [UIFont boldSystemFontOfSize:15.0];
    histLbl.textColor = [UIColor colorWithWhite:0.3 alpha:1.0];
    [self.view addSubview:histLbl];

    self.historyScroll = [[UIScrollView alloc] initWithFrame:CGRectMake(24, 722, W - 48, 200)];
    self.historyScroll.backgroundColor = [UIColor whiteColor];
    self.historyScroll.layer.cornerRadius = 12.0;
    self.historyScroll.layer.borderWidth = 2.0;
    self.historyScroll.layer.borderColor = [UIColor colorWithWhite:0.75 alpha:1.0].CGColor;
    [self.view addSubview:self.historyScroll];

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

    [self resetRound];
    [self startNetworking];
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

- (UIImage *)qrCodeForString:(NSString *)text size:(CGFloat)size {
    NSData *data = [text dataUsingEncoding:NSUTF8StringEncoding];
    CIFilter *filter = [CIFilter filterWithName:@"CIQRCodeGenerator"];
    if (!filter) return nil;
    [filter setValue:data forKey:@"inputMessage"];
    [filter setValue:@"M" forKey:@"inputCorrectionLevel"];
    CIImage *output = filter.outputImage;
    if (!output) return nil;

    CGRect extent = CGRectIntegral(output.extent);
    CGFloat scale = MIN(size / CGRectGetWidth(extent), size / CGRectGetHeight(extent));
    size_t width = (size_t)(CGRectGetWidth(extent) * scale);
    size_t height = (size_t)(CGRectGetHeight(extent) * scale);

    CGColorSpaceRef cs = CGColorSpaceCreateDeviceGray();
    CGContextRef bitmapRef = CGBitmapContextCreate(NULL, width, height, 8, 0, cs, (CGBitmapInfo)kCGImageAlphaNone);
    CIContext *context = [CIContext contextWithOptions:nil];
    CGImageRef bitmapImage = [context createCGImage:output fromRect:extent];
    CGContextSetInterpolationQuality(bitmapRef, kCGInterpolationNone);
    CGContextScaleCTM(bitmapRef, scale, scale);
    CGContextDrawImage(bitmapRef, extent, bitmapImage);

    CGImageRef scaledImage = CGBitmapContextCreateImage(bitmapRef);
    UIImage *result = [UIImage imageWithCGImage:scaledImage];
    CGImageRelease(scaledImage);
    CGImageRelease(bitmapImage);
    CGContextRelease(bitmapRef);
    CGColorSpaceRelease(cs);
    return result;
}

- (void)dealloc {
    [self stopNetworking];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [TimeLimitManager sharedManager].isGameInProgress = YES;
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [TimeLimitManager sharedManager].isGameInProgress = NO;
    if (self.isMovingFromParentViewController) {
        [self stopNetworking];
    }
}

- (void)startNetworking {
    NSString *name = [UIDevice currentDevice].name;
    self.peerID = [[MCPeerID alloc] initWithDisplayName:(name.length ? name : @"Bingo Host")];
    self.session = [[MCSession alloc] initWithPeer:self.peerID securityIdentity:nil encryptionPreference:MCEncryptionNone];
    self.session.delegate = self;

    [CBPhotos clearSessionPhotos];
    self.advertiser = [[MCNearbyServiceAdvertiser alloc] initWithPeer:self.peerID discoveryInfo:@{@"deck": [CBData deckKey:self.deck]} serviceType:CBServiceType];
    self.advertiser.delegate = self;
    [self.advertiser startAdvertisingPeer];

    self.webServer = [[CBWebServer alloc] initWithPort:8088];
    self.webServer.delegate = self;
    BOOL ok = [self.webServer start];
    NSString *ip = [CBWebServer localIPAddress];

    if (ok && ip) {
        self.mdnsResponder = [[CBMDNSResponder alloc] initWithHostname:@"bingo" ipAddress:ip];
        BOOL mdnsOK = [self.mdnsResponder start];
        NSString *ipURL = [NSString stringWithFormat:@"http://%@:8088", ip];
        self.qrImageView.image = [self qrCodeForString:ipURL size:200.0];
        if (mdnsOK) {
            self.urlBanner.text = @"http://bingo.local:8088";
            self.urlSubLabel.text = [NSString stringWithFormat:@"Or by IP:  %@   •   iPads join automatically", ipURL];
        } else {
            self.urlBanner.text = ipURL;
            self.urlSubLabel.text = @"Same Wi-Fi or Hotspot   •   iPads join automatically";
        }
    } else if (ok) {
        self.urlBanner.text = @"Connect to Wi-Fi or Hotspot";
        self.urlSubLabel.text = @"Web server ready on port 8088 once connected";
    } else {
        self.urlBanner.text = @"iPad Multipeer Active";
        self.urlSubLabel.text = @"Web port 8088 unavailable right now";
    }
    [self updatePlayersLabel];
}

- (void)stopNetworking {
    [self.advertiser stopAdvertisingPeer];
    self.advertiser = nil;
    [self.session disconnect];
    self.session = nil;
    [self.mdnsResponder stop];
    self.mdnsResponder = nil;
    [self.webServer stop];
    self.webServer = nil;
}

- (void)deckSwitched:(UISegmentedControl *)sender {
    NSInteger idx = sender.selectedSegmentIndex;
    if (idx < 0 || idx >= [CBData deckCount]) idx = 0;
    self.deck = (CBDeckType)idx;
    [self resetRound];
}

- (void)confirmReset {
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Start New Round?"
                                                                message:@"This clears all called cards and reshuffles the draw pile for everyone."
                                                         preferredStyle:UIAlertControllerStyleAlert];
    [ac addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [ac addAction:[UIAlertAction actionWithTitle:@"New Round" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *a) {
        [self resetRound];
    }]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (NSString *)fingerprintForSlugs:(NSArray *)slugs {
    return [slugs componentsJoinedByString:@","];
}

- (BOOL)slugsAreTakenLocked:(NSArray *)slugs {
    NSString *want = [self fingerprintForSlugs:slugs];
    for (NSDictionary *asg in self.cardAssignments.allValues) {
        NSArray *have = asg[@"slugs"];
        if ([have isKindOfClass:[NSArray class]] && [[self fingerprintForSlugs:have] isEqualToString:want]) {
            return YES;
        }
    }
    return NO;
}

- (NSArray<NSString *> *)uniqueSlugsLocked {
    NSMutableSet *usedIdx = [NSMutableSet set];
    for (NSDictionary *asg in self.cardAssignments.allValues) {
        NSNumber *card = asg[@"card"];
        if ([card isKindOfClass:[NSNumber class]] && card.integerValue >= 1 && card.integerValue <= [CBData presetCardCount]) {
            [usedIdx addObject:card];
        }
    }
    NSMutableArray *freeIdx = [NSMutableArray array];
    for (NSInteger i = 1; i <= [CBData presetCardCount]; i++) {
        if (![usedIdx containsObject:@(i)]) [freeIdx addObject:@(i)];
    }
    if (freeIdx.count > 0) {
        NSUInteger pick = (NSUInteger)arc4random_uniform((uint32_t)freeIdx.count);
        NSInteger cardNum = [freeIdx[pick] integerValue];
        NSArray *slugs = [CBData presetCard:cardNum - 1 forDeck:self.deck];
        if (![self slugsAreTakenLocked:slugs]) {
            return slugs;
        }
    }
    for (NSInteger attempt = 0; attempt < 40; attempt++) {
        NSArray *slugs = [CBData shuffledCardForDeck:self.deck];
        if (slugs.count >= 24 && ![self slugsAreTakenLocked:slugs]) return slugs;
    }
    return [CBData shuffledCardForDeck:self.deck];
}

- (NSInteger)cardNumberForSlugsLocked:(NSArray *)slugs preferred:(NSInteger)preferred {
    if (preferred >= 1) return preferred;
    for (NSInteger i = 0; i < [CBData presetCardCount]; i++) {
        NSArray *preset = [CBData presetCard:i forDeck:self.deck];
        if ([[self fingerprintForSlugs:preset] isEqualToString:[self fingerprintForSlugs:slugs]]) {
            return i + 1;
        }
    }
    NSInteger maxCard = [CBData presetCardCount];
    for (NSDictionary *asg in self.cardAssignments.allValues) {
        NSInteger n = [asg[@"card"] integerValue];
        if (n > maxCard) maxCard = n;
    }
    return maxCard + 1;
}

- (NSDictionary *)assignCardForKey:(NSString *)key reshuffle:(BOOL)reshuffle {
    if (!key.length) key = @"unknown";
    [self.cardLock lock];
    NSDictionary *existing = self.cardAssignments[key];
    if (existing && !reshuffle) {
        [self.cardLock unlock];
        return existing;
    }
    if (reshuffle) {
        [self.cardAssignments removeObjectForKey:key];
    }
    NSArray *slugs = [self uniqueSlugsLocked];
    NSInteger preferred = 0;
    for (NSInteger i = 0; i < [CBData presetCardCount]; i++) {
        if ([[self fingerprintForSlugs:[CBData presetCard:i forDeck:self.deck]] isEqualToString:[self fingerprintForSlugs:slugs]]) {
            preferred = i + 1;
            break;
        }
    }
    NSInteger cardNum = [self cardNumberForSlugsLocked:slugs preferred:preferred];
    NSDictionary *asg = @{
        @"card": @(cardNum),
        @"slugs": slugs ?: @[],
        @"round": @(self.roundNumber),
        @"deck": [CBData deckKey:self.deck]
    };
    self.cardAssignments[key] = asg;
    [self.cardLock unlock];
    return asg;
}

- (void)redealJoinedPlayers {
    [self.cardLock lock];
    NSArray *keys = [self.cardAssignments.allKeys copy];
    NSMutableDictionary *previous = [NSMutableDictionary dictionary];
    for (NSString *key in keys) {
        NSArray *slugs = self.cardAssignments[key][@"slugs"];
        if ([slugs isKindOfClass:[NSArray class]]) previous[key] = [self fingerprintForSlugs:slugs];
    }
    [self.cardAssignments removeAllObjects];
    [self.cardLock unlock];
    for (NSString *key in keys) {
        NSString *oldPrint = previous[key];
        NSDictionary *asg = [self assignCardForKey:key reshuffle:NO];
        if (oldPrint.length && [[self fingerprintForSlugs:asg[@"slugs"]] isEqualToString:oldPrint]) {
            asg = [self assignCardForKey:key reshuffle:YES];
        }
    }
    [self sendAssignedCardsToPeers];
}

- (NSDictionary *)cardPayloadForAssignment:(NSDictionary *)asg {
    return @{
        @"type": @"card",
        @"card": asg[@"card"] ?: @1,
        @"slugs": asg[@"slugs"] ?: @[],
        @"round": asg[@"round"] ?: @(self.roundNumber),
        @"deck": asg[@"deck"] ?: [CBData deckKey:self.deck]
    };
}

- (void)sendCard:(NSDictionary *)asg toPeer:(MCPeerID *)peer {
    if (!self.session || !peer || !asg) return;
    NSData *data = [NSJSONSerialization dataWithJSONObject:[self cardPayloadForAssignment:asg] options:0 error:nil];
    if (!data) return;
    [self.session sendData:data toPeers:@[peer] withMode:MCSessionSendDataReliable error:nil];
}

- (void)sendAssignedCardsToPeers {
    if (!self.session) return;
    for (MCPeerID *peer in self.session.connectedPeers) {
        NSString *key = [@"ipad:" stringByAppendingString:peer.displayName ?: @"Kid iPad"];
        [self.cardLock lock];
        NSDictionary *asg = self.cardAssignments[key];
        [self.cardLock unlock];
        if (asg) [self sendCard:asg toPeer:peer];
    }
}

- (void)resetRound {
    self.roundNumber++;
    [self.calledSlugs removeAllObjects];
    self.drawPile = [[CBData shuffledDrawPileForDeck:self.deck] mutableCopy];
    NSString *preview = (self.deck == CBDeckChristmas) ? @"baby_jesus" : [CBData slugsForDeck:self.deck].firstObject;
    self.currentImageView.image = [CBData imageForSlug:preview];
    self.currentNameLabel.text = @"Tap Draw to Start!";
    NSUInteger pileCount = [CBData slugsForDeck:self.deck].count;
    self.countLabel.text = [NSString stringWithFormat:@"%@  •  0 / %lu Called", [CBData shortNameForDeck:self.deck], (unsigned long)pileCount];
    [self.drawButton setTitle:@"DRAW NEXT CARD" forState:UIControlStateNormal];
    self.drawButton.enabled = YES;
    self.drawButton.alpha = 1.0;
    [self rebuildHistory];
    [self redealJoinedPlayers];
    [self broadcastState];
}

- (void)drawNextCard {
    if (self.drawPile.count == 0) return;
    NSString *slug = self.drawPile.firstObject;
    [self.drawPile removeObjectAtIndex:0];
    [self.calledSlugs insertObject:slug atIndex:0];

    self.currentImageView.image = [CBData imageForSlug:slug];
    self.currentNameLabel.text = [CBData labelForSlug:slug];
    NSUInteger pileCount = [CBData slugsForDeck:self.deck].count;
    self.countLabel.text = [NSString stringWithFormat:@"%@  •  %lu / %lu Called", [CBData shortNameForDeck:self.deck], (unsigned long)self.calledSlugs.count, (unsigned long)pileCount];

    if (self.drawPile.count == 0) {
        [self.drawButton setTitle:@"ALL CARDS CALLED!" forState:UIControlStateNormal];
        self.drawButton.enabled = NO;
        self.drawButton.alpha = 0.6;
    }

    [self rebuildHistory];
    [self broadcastState];
    [self flashDrawnSlug:slug];
}

- (void)rebuildHistory {
    for (UIView *sub in self.historyScroll.subviews) {
        [sub removeFromSuperview];
    }
    CGFloat x = 14.0;
    CGFloat itemW = 112.0;
    for (NSString *slug in self.calledSlugs) {
        UIView *box = [[UIView alloc] initWithFrame:CGRectMake(x, 12, itemW, 172)];
        box.layer.cornerRadius = 10.0;
        box.layer.borderWidth = 1.5;
        box.layer.borderColor = [UIColor colorWithWhite:0.75 alpha:1.0].CGColor;
        box.backgroundColor = [UIColor whiteColor];

        UIImageView *iv = [[UIImageView alloc] initWithFrame:CGRectMake(6, 6, itemW - 12, 124)];
        iv.contentMode = UIViewContentModeScaleAspectFit;
        iv.image = [CBData imageForSlug:slug];
        [box addSubview:iv];

        UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(4, 134, itemW - 8, 32)];
        lbl.text = [CBData labelForSlug:slug];
        lbl.font = [UIFont boldSystemFontOfSize:11.5];
        lbl.textAlignment = NSTextAlignmentCenter;
        lbl.numberOfLines = 2;
        lbl.adjustsFontSizeToFitWidth = YES;
        [box addSubview:lbl];

        [self.historyScroll addSubview:box];
        x += itemW + 10.0;
    }
    self.historyScroll.contentSize = CGSizeMake(MAX(x + 6, self.historyScroll.bounds.size.width), self.historyScroll.bounds.size.height);
}

- (NSDictionary *)currentStatePayload {
    NSString *lastSlug = self.calledSlugs.firstObject;
    NSString *ip = [CBWebServer localIPAddress] ?: @"";
    NSArray *photos = (self.deck == CBDeckBirthday) ? [CBPhotos localPhotoSlugs] : @[];
    return @{
        @"type": @"state",
        @"deck": [CBData deckKey:self.deck],
        @"round": @(self.roundNumber),
        @"lastSlug": lastSlug ?: @"",
        @"lastLabel": lastSlug ? [CBData labelForSlug:lastSlug] : @"",
        @"calledCount": @(self.calledSlugs.count),
        @"calledSlugs": [self.calledSlugs copy],
        @"pileCount": @([CBData slugsForDeck:self.deck].count),
        @"hostIP": ip,
        @"photoCount": @(photos.count),
        @"photoRev": @([CBPhotos photoRevision]),
        @"photos": photos,
        @"assignments": [self assignmentsSnapshot]
    };
}

- (NSDictionary *)assignmentsSnapshot {
    [self.cardLock lock];
    NSDictionary *snap = [self.cardAssignments copy];
    [self.cardLock unlock];
    return snap ?: @{};
}

- (void)broadcastState {
    if (!self.session || self.session.connectedPeers.count == 0) return;
    NSData *data = [NSJSONSerialization dataWithJSONObject:[self currentStatePayload] options:0 error:nil];
    if (!data) return;
    [self.session sendData:data toPeers:self.session.connectedPeers withMode:MCSessionSendDataReliable error:nil];
}

- (void)updatePlayersLabel {
    NSUInteger ipadCount = self.session.connectedPeers.count;
    NSUInteger webCount = self.webPlayerNames.count;
    self.playersLabel.text = [NSString stringWithFormat:@"%lu iPad%@  •  %lu Web", (unsigned long)ipadCount, (ipadCount == 1 ? @"" : @"s"), (unsigned long)webCount];
}

- (void)showBingoAlertFrom:(NSString *)playerName cardNumber:(NSInteger)cardNumber {
    NSString *msg = (cardNumber > 0)
        ? [NSString stringWithFormat:@"%@ called BINGO on Card #%ld!", playerName, (long)cardNumber]
        : [NSString stringWithFormat:@"%@ called BINGO!", playerName];
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"BINGO!" message:msg preferredStyle:UIAlertControllerStyleAlert];
    [ac addAction:[UIAlertAction actionWithTitle:@"Awesome!" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:ac animated:YES completion:nil];
}

#pragma mark - CBWebServerDelegate

- (NSDictionary *)webServerCurrentState {
    return [self currentStatePayload];
}

- (NSDictionary *)webServerAssignPlayer:(NSString *)playerName clientId:(NSString *)clientId {
    NSString *safeId = clientId.length ? clientId : (playerName.length ? playerName : @"web");
    NSString *key = [@"web:" stringByAppendingString:safeId];
    NSDictionary *asg = [self assignCardForKey:key reshuffle:NO];
    NSString *name = playerName.length ? playerName : @"Web Player";
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.webPlayerNames addObject:name];
        [self updatePlayersLabel];
    });
    return [self cardPayloadForAssignment:asg];
}

- (void)webServerPlayerCalledBingo:(NSString *)playerName cardNumber:(NSInteger)cardNumber {
    [self.webPlayerNames addObject:playerName];
    [self updatePlayersLabel];
    [self showBingoAlertFrom:playerName cardNumber:cardNumber];
}

#pragma mark - MCNearbyServiceAdvertiserDelegate

- (void)advertiser:(MCNearbyServiceAdvertiser *)advertiser didReceiveInvitationFromPeer:(MCPeerID *)peerID withContext:(NSData *)context invitationHandler:(void (^)(BOOL, MCSession *))invitationHandler {
    invitationHandler(YES, self.session);
}

#pragma mark - MCSessionDelegate

- (void)session:(MCSession *)session peer:(MCPeerID *)peerID didChangeState:(MCSessionState)state {
    dispatch_async(dispatch_get_main_queue(), ^{
        [self updatePlayersLabel];
        if (state == MCSessionStateConnected) {
            NSString *key = [@"ipad:" stringByAppendingString:peerID.displayName ?: @"Kid iPad"];
            NSDictionary *asg = [self assignCardForKey:key reshuffle:NO];
            [self sendCard:asg toPeer:peerID];
            [self broadcastState];
        } else if (state == MCSessionStateNotConnected) {
            NSString *key = [@"ipad:" stringByAppendingString:peerID.displayName ?: @"Kid iPad"];
            [self.cardLock lock];
            [self.cardAssignments removeObjectForKey:key];
            [self.cardLock unlock];
        }
    });
}

- (void)session:(MCSession *)session didReceiveData:(NSData *)data fromPeer:(MCPeerID *)peerID {
    NSDictionary *msg = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
    if (![msg isKindOfClass:[NSDictionary class]]) return;
    if ([msg[@"type"] isEqualToString:@"join"]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSString *key = [@"ipad:" stringByAppendingString:peerID.displayName ?: @"Kid iPad"];
            NSDictionary *asg = [self assignCardForKey:key reshuffle:NO];
            [self sendCard:asg toPeer:peerID];
            [self updatePlayersLabel];
        });
        return;
    }
    if ([msg[@"type"] isEqualToString:@"bingo"]) {
        NSString *name = msg[@"name"] ?: peerID.displayName;
        NSInteger cardNum = [msg[@"card"] integerValue];
        dispatch_async(dispatch_get_main_queue(), ^{
            [self showBingoAlertFrom:name cardNumber:cardNum];
        });
    }
}

- (void)session:(MCSession *)session didReceiveStream:(NSInputStream *)stream withName:(NSString *)streamName fromPeer:(MCPeerID *)peerID {}
- (void)session:(MCSession *)session didStartReceivingResourceWithName:(NSString *)resourceName fromPeer:(MCPeerID *)peerID withProgress:(NSProgress *)progress {}
- (void)session:(MCSession *)session didFinishReceivingResourceWithName:(NSString *)resourceName fromPeer:(MCPeerID *)peerID atURL:(NSURL *)localURL withError:(NSError *)error {}

@end
