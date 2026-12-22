#import "LobbyViewController.h"
#import "GameViewController.h"
#import "JNBMultiplayerManager.h"
#import "JNBAssets.h"

@interface LobbyViewController () <JNBMultiplayerDelegate, UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, assign) BOOL asHost;
@property (nonatomic, copy) NSString *gameId;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UILabel *idLabel;
@property (nonatomic, strong) UITableView *table;
@property (nonatomic, strong) UIButton *startButton;
@property (nonatomic, strong) NSMutableArray<MCPeerID *> *foundPeers;
@property (nonatomic, strong) NSMutableArray<NSString *> *foundIds;
@property (nonatomic, strong) NSMutableArray<NSString *> *connectedNames;
@property (nonatomic, strong) NSMutableArray<NSString *> *peerSlotOrder; /* host-assigned join order */
@property (nonatomic, assign) BOOL pushingGame;
@end

@implementation LobbyViewController

- (instancetype)initAsHost:(BOOL)asHost {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _asHost = asHost;
        _foundPeers = [NSMutableArray array];
        _foundIds = [NSMutableArray array];
        _connectedNames = [NSMutableArray array];
        _peerSlotOrder = [NSMutableArray array];
        int gid = (int)(arc4random_uniform(9000) + 1000);
        _gameId = [NSString stringWithFormat:@"%d", gid];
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
    self.view.backgroundColor = [UIColor colorWithRed:0.08 green:0.10 blue:0.16 alpha:1];

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectZero];
    title.text = self.asHost ? @"Host LAN Game" : @"Join LAN Game";
    title.textColor = [UIColor colorWithRed:1.0 green:0.92 blue:0.35 alpha:1];
    title.font = [UIFont boldSystemFontOfSize:32];
    title.textAlignment = NSTextAlignmentCenter;
    title.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:title];

    self.idLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    self.idLabel.textColor = [UIColor colorWithWhite:0.95 alpha:1];
    self.idLabel.font = [UIFont systemFontOfSize:18];
    self.idLabel.textAlignment = NSTextAlignmentCenter;
    self.idLabel.translatesAutoresizingMaskIntoConstraints = NO;
    if (self.asHost) {
        self.idLabel.text = [NSString stringWithFormat:@"Game ID %@ · Multipeer on Wi‑Fi/hotspot", self.gameId];
    } else {
        self.idLabel.text = @"Searching for Jump n Bump hosts…";
    }
    [self.view addSubview:self.idLabel];

    self.statusLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    self.statusLabel.text = @"Waiting…";
    self.statusLabel.textColor = [UIColor colorWithWhite:0.88 alpha:1];
    self.statusLabel.font = [UIFont systemFontOfSize:15];
    self.statusLabel.textAlignment = NSTextAlignmentCenter;
    self.statusLabel.numberOfLines = 2;
    self.statusLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:self.statusLabel];

    self.table = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    self.table.dataSource = self;
    self.table.delegate = self;
    self.table.backgroundColor = [UIColor colorWithWhite:0.14 alpha:1];
    self.table.separatorColor = [UIColor colorWithWhite:0.35 alpha:1];
    self.table.translatesAutoresizingMaskIntoConstraints = NO;
    [self.table registerClass:[UITableViewCell class] forCellReuseIdentifier:@"cell"];
    [self.view addSubview:self.table];

    UIButton *back = [UIButton buttonWithType:UIButtonTypeCustom];
    [back setTitle:@"Back" forState:UIControlStateNormal];
    [back setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    back.backgroundColor = [UIColor colorWithWhite:0.28 alpha:1];
    back.layer.cornerRadius = 8;
    back.translatesAutoresizingMaskIntoConstraints = NO;
    [back addTarget:self action:@selector(goBack) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:back];

    self.startButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.startButton setTitle:self.asHost ? @"Start Match" : @"Waiting for host…" forState:UIControlStateNormal];
    [self.startButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [self.startButton setTitleColor:[UIColor colorWithWhite:1 alpha:0.55] forState:UIControlStateDisabled];
    self.startButton.titleLabel.font = [UIFont boldSystemFontOfSize:20];
    self.startButton.backgroundColor = [UIColor colorWithRed:0.18 green:0.55 blue:0.32 alpha:1];
    self.startButton.layer.cornerRadius = 10;
    self.startButton.translatesAutoresizingMaskIntoConstraints = NO;
    self.startButton.enabled = self.asHost;
    self.startButton.alpha = self.asHost ? 1.0 : 0.5;
    [self.startButton addTarget:self action:@selector(startMatch) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.startButton];

    NSDictionary *views = @{
        @"title": title, @"id": self.idLabel, @"status": self.statusLabel,
        @"table": self.table, @"back": back, @"start": self.startButton
    };
    [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-24-[title]-24-|" options:0 metrics:nil views:views]];
    [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-24-[id]-24-|" options:0 metrics:nil views:views]];
    [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-24-[status]-24-|" options:0 metrics:nil views:views]];
    [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-24-[table]-24-|" options:0 metrics:nil views:views]];
    [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-40-[back(120)]-(>=20)-[start(220)]-40-|" options:NSLayoutFormatAlignAllCenterY metrics:nil views:views]];
    [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-36-[title]-8-[id]-6-[status]-10-[table]-16-[back(44)]-24-|" options:0 metrics:nil views:views]];
    [self.view addConstraint:[NSLayoutConstraint constraintWithItem:self.startButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:back attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    if (self.pushingGame) return;
    JNBMultiplayerManager *mp = [JNBMultiplayerManager sharedManager];
    mp.delegate = self;
    if (self.asHost) {
        [mp startHostingWithGameId:self.gameId];
        self.statusLabel.text = @"Advertising… other iPads: Join LAN";
        [self.connectedNames removeAllObjects];
        [self.connectedNames addObject:[NSString stringWithFormat:@"%@ (you · Dot)", mp.myDisplayName]];
        [self.table reloadData];
    } else {
        [mp startBrowsing];
        self.statusLabel.text = @"Tap a host below to join";
    }
}

- (void)goBack {
    [[JNBMultiplayerManager sharedManager] disconnect];
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)refreshConnectedFromSession {
    JNBMultiplayerManager *mp = [JNBMultiplayerManager sharedManager];
    [self.connectedNames removeAllObjects];
    static NSString *names[] = { @"Dot", @"Jiffy", @"Fizz", @"Mijji" };
    if (self.asHost) {
        [self.connectedNames addObject:[NSString stringWithFormat:@"%@ (you · %@)", mp.myDisplayName, names[0]]];
        NSInteger i = 1;
        for (MCPeerID *p in mp.connectedPeers) {
            NSString *bn = names[MIN(i, 3)];
            [self.connectedNames addObject:[NSString stringWithFormat:@"%@ (%@)", p.displayName, bn]];
            i++;
        }
        self.statusLabel.text = [NSString stringWithFormat:@"%lu player(s) · empty slots become AI (max 4)",
                                 (unsigned long)(mp.connectedPeers.count + 1)];
    } else {
        [self.connectedNames addObject:[NSString stringWithFormat:@"%@ (you)", mp.myDisplayName]];
        for (MCPeerID *p in mp.connectedPeers) {
            [self.connectedNames addObject:[NSString stringWithFormat:@"%@ (host)", p.displayName]];
        }
    }
    [self.table reloadData];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (self.asHost || [JNBMultiplayerManager sharedManager].isConnected) {
        return (NSInteger)self.connectedNames.count;
    }
    return (NSInteger)self.foundPeers.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"cell" forIndexPath:indexPath];
    cell.backgroundColor = [UIColor colorWithWhite:0.18 alpha:1];
    cell.textLabel.textColor = [UIColor colorWithWhite:0.98 alpha:1];
    cell.textLabel.font = [UIFont systemFontOfSize:17];
    UIView *sel = [[UIView alloc] init];
    sel.backgroundColor = [UIColor colorWithRed:0.22 green:0.45 blue:0.75 alpha:1];
    cell.selectedBackgroundView = sel;
    if (self.asHost || [JNBMultiplayerManager sharedManager].isConnected) {
        cell.textLabel.text = self.connectedNames[indexPath.row];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
    } else {
        NSString *gid = self.foundIds[indexPath.row];
        cell.textLabel.text = [NSString stringWithFormat:@"%@ · ID %@", self.foundPeers[indexPath.row].displayName, gid];
        cell.selectionStyle = UITableViewCellSelectionStyleDefault;
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (self.asHost || [JNBMultiplayerManager sharedManager].isConnected) return;
    if (indexPath.row >= (NSInteger)self.foundPeers.count) return;
    MCPeerID *peer = self.foundPeers[indexPath.row];
    self.statusLabel.text = [NSString stringWithFormat:@"Joining %@…", peer.displayName];
    [[JNBMultiplayerManager sharedManager] invitePeer:peer];
}

- (void)startMatch {
    if (!self.asHost) return;
    JNBMultiplayerManager *mp = [JNBMultiplayerManager sharedManager];
    [self.peerSlotOrder removeAllObjects];
    for (MCPeerID *p in mp.connectedPeers) {
        [self.peerSlotOrder addObject:p.displayName];
    }
    NSInteger humans = 1 + (NSInteger)self.peerSlotOrder.count;
    /* START|humans|MAP|mapId|peer0|peer1|… */
    NSMutableString *msg = [NSMutableString stringWithFormat:@"START|%ld|MAP|%@",
                            (long)humans, [JNBAssets selectedMapId]];
    for (NSString *n in self.peerSlotOrder) {
        [msg appendFormat:@"|%@", n];
    }
    [mp sendToAll:msg];
    [self pushGameAsHostHumans:humans];
}

- (void)pushGameAsHostHumans:(NSInteger)humans {
    self.pushingGame = YES;
    [[JNBMultiplayerManager sharedManager] stopDiscovery];
    [[JNBAssets shared] loadMapId:[JNBAssets selectedMapId]];
    GameViewController *g = [[GameViewController alloc] initWithMode:JNBPlayModeLANHost
                                                             mySlot:0
                                                        humanSlots:(int)humans
                                                         winScore:10];
    [self.navigationController pushViewController:g animated:YES];
}

- (void)pushGameAsJoinSlot:(int)slot humans:(int)humans {
    self.pushingGame = YES;
    GameViewController *g = [[GameViewController alloc] initWithMode:JNBPlayModeLANJoin
                                                             mySlot:slot
                                                        humanSlots:humans
                                                         winScore:10];
    [self.navigationController pushViewController:g animated:YES];
}

#pragma mark - JNBMultiplayerDelegate

- (void)jnbDidFindPeer:(MCPeerID *)peerID gameId:(NSString *)gameId {
    NSUInteger idx = [self.foundPeers indexOfObject:peerID];
    if (idx == NSNotFound) {
        [self.foundPeers addObject:peerID];
        [self.foundIds addObject:gameId ?: @""];
    } else {
        self.foundIds[idx] = gameId ?: @"";
    }
    [self.table reloadData];
}

- (void)jnbDidLosePeer:(MCPeerID *)peerID {
    NSUInteger idx = [self.foundPeers indexOfObject:peerID];
    if (idx != NSNotFound) {
        [self.foundPeers removeObjectAtIndex:idx];
        [self.foundIds removeObjectAtIndex:idx];
        [self.table reloadData];
    }
}

- (void)jnbPeerConnected:(NSString *)peerName peerCount:(NSUInteger)count asHost:(BOOL)isHost {
    (void)peerName; (void)count; (void)isHost;
    [self refreshConnectedFromSession];
    if (!self.asHost) {
        self.statusLabel.text = @"Connected — waiting for host to start…";
        self.startButton.enabled = NO;
    }
}

- (void)jnbPeerDisconnected:(NSString *)peerName peerCount:(NSUInteger)count {
    (void)peerName; (void)count;
    [self refreshConnectedFromSession];
}

- (void)jnbDidDisconnect {
    if (!self.pushingGame) {
        self.statusLabel.text = @"Disconnected";
    }
}

- (void)jnbDiscoveryFailed:(NSString *)message {
    self.statusLabel.text = message;
}

- (void)jnbDidReceiveMessage:(NSString *)message fromPeer:(NSString *)peerName {
    (void)peerName;
    if (![message hasPrefix:@"START|"]) return;
    if (self.asHost) return;
    NSArray *parts = [message componentsSeparatedByString:@"|"];
    if (parts.count < 2) return;
    int humans = [parts[1] intValue];
    NSUInteger peerStart = 2;
    if (parts.count >= 4 && [parts[2] isEqualToString:@"MAP"]) {
        [JNBAssets setSelectedMapId:parts[3]];
        [[JNBAssets shared] loadMapId:parts[3]];
        peerStart = 4;
    }
    NSString *me = [JNBMultiplayerManager sharedManager].myDisplayName;
    int slot = 1;
    for (NSUInteger i = peerStart; i < parts.count; i++) {
        if ([parts[i] isEqualToString:me]) {
            slot = (int)(i - peerStart + 1);
            break;
        }
    }
    if (slot < 1) slot = 1;
    if (slot > 3) slot = 3;
    [self pushGameAsJoinSlot:slot humans:humans];
}

@end
