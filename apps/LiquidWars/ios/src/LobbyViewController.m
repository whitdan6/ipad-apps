#import "LobbyViewController.h"
#import "GameViewController.h"
#import "LWMultiplayerManager.h"

static const int kTeamSizes[] = { 100, 200, 400, 800, 1000, 1500, 2000 };
static const int kTimeouts[] = { 30, 60, 120, 180, 300, 600 };

@interface LobbyViewController () <LWMultiplayerDelegate, UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, assign) BOOL asHost;
@property (nonatomic, assign) NSInteger teamIndex;
@property (nonatomic, assign) NSInteger mapIndex;
@property (nonatomic, assign) NSInteger timeoutIndex;
@property (nonatomic, assign) NSInteger sizeIndex;
@property (nonatomic, copy) NSString *gameId;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UILabel *idLabel;
@property (nonatomic, strong) UITableView *table;
@property (nonatomic, strong) UIButton *startButton;
@property (nonatomic, strong) NSMutableArray<MCPeerID *> *foundPeers;
@property (nonatomic, strong) NSMutableArray<NSString *> *foundIds;
@property (nonatomic, strong) NSMutableArray<NSString *> *connectedNames;
@end

@implementation LobbyViewController

- (instancetype)initAsHost:(BOOL)asHost
                 teamIndex:(NSInteger)team
                  mapIndex:(NSInteger)map
             timeoutIndex:(NSInteger)timeout
                 sizeIndex:(NSInteger)size {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _asHost = asHost;
        _teamIndex = team;
        _mapIndex = map;
        _timeoutIndex = timeout;
        _sizeIndex = size;
        _foundPeers = [NSMutableArray array];
        _foundIds = [NSMutableArray array];
        _connectedNames = [NSMutableArray array];
        int gid = (int)(arc4random_uniform(9000) + 1000);
        _gameId = [NSString stringWithFormat:@"%d", gid];
    }
    return self;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskLandscape;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.07 green:0.12 blue:0.18 alpha:1];

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectZero];
    title.text = self.asHost ? @"Host LAN Game" : @"Join LAN Game";
    title.textColor = [UIColor colorWithRed:0.35 green:0.95 blue:0.75 alpha:1];
    title.font = [UIFont boldSystemFontOfSize:32];
    title.textAlignment = NSTextAlignmentCenter;
    title.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:title];

    self.idLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    self.idLabel.textColor = [UIColor colorWithWhite:0.9 alpha:1];
    self.idLabel.font = [UIFont systemFontOfSize:18];
    self.idLabel.textAlignment = NSTextAlignmentCenter;
    self.idLabel.translatesAutoresizingMaskIntoConstraints = NO;
    if (self.asHost) {
        self.idLabel.text = [NSString stringWithFormat:@"Game ID %@ · Multipeer on Wi‑Fi/hotspot", self.gameId];
    } else {
        self.idLabel.text = @"Searching for hosts on Wi‑Fi / Personal Hotspot…";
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
    self.table.backgroundColor = [UIColor colorWithWhite:0.12 alpha:1];
    self.table.separatorColor = [UIColor colorWithWhite:0.35 alpha:1];
    self.table.indicatorStyle = UIScrollViewIndicatorStyleWhite;
    self.table.translatesAutoresizingMaskIntoConstraints = NO;
    [self.table registerClass:[UITableViewCell class] forCellReuseIdentifier:@"cell"];
    [self.view addSubview:self.table];

    UIButton *back = [UIButton buttonWithType:UIButtonTypeCustom];
    [back setTitle:@"Back" forState:UIControlStateNormal];
    [back setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    back.backgroundColor = [UIColor colorWithWhite:0.32 alpha:1];
    back.layer.cornerRadius = 8;
    back.clipsToBounds = YES;
    back.translatesAutoresizingMaskIntoConstraints = NO;
    [back addTarget:self action:@selector(goBack) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:back];

    self.startButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.startButton setTitle:self.asHost ? @"Start Match" : @"Waiting for host…" forState:UIControlStateNormal];
    [self.startButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [self.startButton setTitleColor:[UIColor colorWithWhite:0.85 alpha:1] forState:UIControlStateDisabled];
    self.startButton.titleLabel.font = [UIFont boldSystemFontOfSize:20];
    self.startButton.backgroundColor = self.asHost
        ? [UIColor colorWithRed:0.12 green:0.55 blue:0.40 alpha:1]
        : [UIColor colorWithWhite:0.28 alpha:1];
    self.startButton.layer.cornerRadius = 10;
    self.startButton.clipsToBounds = YES;
    self.startButton.translatesAutoresizingMaskIntoConstraints = NO;
    self.startButton.enabled = self.asHost;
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
    LWMultiplayerManager *mp = [LWMultiplayerManager sharedManager];
    mp.delegate = self;
    if (self.asHost) {
        [mp startHostingWithGameId:self.gameId];
        self.statusLabel.text = @"Advertising… other iPads: Join LAN Game";
        [self.connectedNames removeAllObjects];
        [self.connectedNames addObject:[NSString stringWithFormat:@"%@ (you · host)", mp.myDisplayName]];
        [self.table reloadData];
    } else {
        [mp startBrowsing];
        self.statusLabel.text = @"Tap a host below to join";
    }
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    /* Keep session if pushing into game; disconnect only on back. */
}

- (void)goBack {
    [[LWMultiplayerManager sharedManager] disconnect];
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)refreshConnectedFromSession {
    LWMultiplayerManager *mp = [LWMultiplayerManager sharedManager];
    [self.connectedNames removeAllObjects];
    if (self.asHost) {
        [self.connectedNames addObject:[NSString stringWithFormat:@"%@ (you · host)", mp.myDisplayName]];
        for (MCPeerID *p in mp.connectedPeers) {
            [self.connectedNames addObject:p.displayName];
        }
        self.statusLabel.text = [NSString stringWithFormat:@"%lu player(s) connected (max 6 incl. you)",
                                 (unsigned long)(mp.connectedPeers.count + 1)];
    } else {
        [self.connectedNames addObject:[NSString stringWithFormat:@"%@ (you)", mp.myDisplayName]];
        for (MCPeerID *p in mp.connectedPeers) {
            [self.connectedNames addObject:[NSString stringWithFormat:@"%@ (host)", p.displayName]];
        }
    }
    [self.table reloadData];
}

#pragma mark - Table

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (self.asHost || [LWMultiplayerManager sharedManager].isConnected) {
        return (NSInteger)self.connectedNames.count;
    }
    return (NSInteger)self.foundPeers.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"cell" forIndexPath:indexPath];
    cell.backgroundColor = [UIColor colorWithWhite:0.18 alpha:1];
    cell.contentView.backgroundColor = [UIColor colorWithWhite:0.18 alpha:1];
    cell.textLabel.textColor = [UIColor whiteColor];
    cell.textLabel.backgroundColor = [UIColor clearColor];
    cell.detailTextLabel.textColor = [UIColor colorWithWhite:0.85 alpha:1];
    UIView *sel = [[UIView alloc] init];
    sel.backgroundColor = [UIColor colorWithRed:0.18 green:0.45 blue:0.38 alpha:1];
    cell.selectedBackgroundView = sel;
    if (self.asHost || [LWMultiplayerManager sharedManager].isConnected) {
        cell.textLabel.text = self.connectedNames[indexPath.row];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
    } else {
        MCPeerID *peer = self.foundPeers[indexPath.row];
        NSString *gid = self.foundIds[indexPath.row];
        cell.textLabel.text = [NSString stringWithFormat:@"%@ · ID %@", peer.displayName, gid.length ? gid : @"?"];
        cell.selectionStyle = UITableViewCellSelectionStyleDefault;
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (self.asHost || [LWMultiplayerManager sharedManager].isConnected) return;
    if (indexPath.row >= (NSInteger)self.foundPeers.count) return;
    MCPeerID *peer = self.foundPeers[indexPath.row];
    self.statusLabel.text = [NSString stringWithFormat:@"Joining %@…", peer.displayName];
    [[LWMultiplayerManager sharedManager] invitePeer:peer];
}

#pragma mark - Start

- (void)startMatch {
    if (!self.asHost) return;
    LWMultiplayerManager *mp = [LWMultiplayerManager sharedManager];
    [mp stopDiscovery];

    int map = (self.mapIndex == 0) ? -1 : (int)(self.mapIndex - 1);
    int seed = (int)llabs((long long)[[NSDate date] timeIntervalSince1970] * 1000);
    int dots = kTeamSizes[self.sizeIndex];
    int timeLimit = kTimeouts[self.timeoutIndex];
    int hostTeam = (int)self.teamIndex;

    /* Build owner list: host team = HOST, connected peers get next free teams, rest AI */
    NSMutableArray *owners = [NSMutableArray arrayWithCapacity:6];
    for (int i = 0; i < 6; i++) {
        [owners addObject:@"AI"];
    }
    owners[hostTeam] = @"HOST";
    int next = 0;
    for (MCPeerID *p in mp.connectedPeers) {
        while (next < 6 && ![owners[next] isEqualToString:@"AI"]) next++;
        if (next >= 6) break;
        owners[next] = p.displayName;
        next++;
    }

    NSString *startMsg = [NSString stringWithFormat:@"START|%d|%d|%d|%d|%@|%@|%@|%@|%@|%@",
                          map, seed, dots, timeLimit,
                          owners[0], owners[1], owners[2], owners[3], owners[4], owners[5]];
    [mp sendToAll:startMsg];
    [self pushGameWithMap:map seed:seed dots:dots time:timeLimit owners:owners myTeam:hostTeam mode:LWPlayModeLANHost];
}

- (void)pushGameWithMap:(int)map seed:(int)seed dots:(int)dots time:(int)time
                owners:(NSArray *)owners myTeam:(int)myTeam mode:(LWPlayMode)mode {
    GameViewController *game = [[GameViewController alloc] initLANWithMode:mode
                                                                      team:myTeam
                                                                       map:map
                                                                      seed:seed
                                                                      dots:dots
                                                                 timeLimit:time
                                                                   owners:owners];
    [self.navigationController pushViewController:game animated:YES];
}

#pragma mark - LWMultiplayerDelegate

- (void)lwDidFindPeer:(MCPeerID *)peerID gameId:(NSString *)gameId {
    NSUInteger idx = [self.foundPeers indexOfObject:peerID];
    if (idx == NSNotFound) {
        [self.foundPeers addObject:peerID];
        [self.foundIds addObject:gameId ?: @""];
    } else {
        self.foundIds[idx] = gameId ?: @"";
    }
    [self.table reloadData];
}

- (void)lwDidLosePeer:(MCPeerID *)peerID {
    NSUInteger idx = [self.foundPeers indexOfObject:peerID];
    if (idx != NSNotFound) {
        [self.foundPeers removeObjectAtIndex:idx];
        [self.foundIds removeObjectAtIndex:idx];
        [self.table reloadData];
    }
}

- (void)lwPeerConnected:(NSString *)peerName peerCount:(NSUInteger)count asHost:(BOOL)isHost {
    [self refreshConnectedFromSession];
    if (!self.asHost) {
        self.statusLabel.text = [NSString stringWithFormat:@"Connected to %@ — wait for Start", peerName];
        self.idLabel.text = @"Joined · waiting for host to start";
    }
}

- (void)lwPeerDisconnected:(NSString *)peerName peerCount:(NSUInteger)count {
    [self refreshConnectedFromSession];
}

- (void)lwDidDisconnect {
    if (!self.asHost && self.navigationController.topViewController == self) {
        self.statusLabel.text = @"Disconnected — searching again…";
        [[LWMultiplayerManager sharedManager] startBrowsing];
        [self.foundPeers removeAllObjects];
        [self.foundIds removeAllObjects];
        [self.connectedNames removeAllObjects];
        [self.table reloadData];
    }
}

- (void)lwDiscoveryFailed:(NSString *)message {
    self.statusLabel.text = message;
}

- (void)lwDidReceiveMessage:(NSString *)message fromPeer:(NSString *)peerName {
    if ([message hasPrefix:@"START|"] && !self.asHost) {
        NSArray *parts = [message componentsSeparatedByString:@"|"];
        if (parts.count < 11) return;
        int map = [parts[1] intValue];
        int seed = [parts[2] intValue];
        int dots = [parts[3] intValue];
        int time = [parts[4] intValue];
        NSArray *owners = [parts subarrayWithRange:NSMakeRange(5, 6)];
        NSString *me = [LWMultiplayerManager sharedManager].myDisplayName;
        int myTeam = 0;
        for (int i = 0; i < 6; i++) {
            if ([owners[i] isEqualToString:me]) {
                myTeam = i;
                break;
            }
        }
        [self pushGameWithMap:map seed:seed dots:dots time:time owners:owners myTeam:myTeam mode:LWPlayModeLANJoin];
    }
}

@end
