#import "LPSearchViewController.h"
#import "LPMediaViewController.h"
#import "LPPlayerViewController.h"

static NSString * const LPSearchServer = @"192.168.1.10:32400";

static NSString *LPSearchText(id value) {
    return [value isKindOfClass:[NSString class]] ? value : nil;
}

@interface LPSearchCell : UICollectionViewCell
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *typeLabel;
@end

@implementation LPSearchCell
- (id)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor colorWithWhite:0.12 alpha:1.0];
        self.layer.cornerRadius = 8.0;
        self.titleLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        self.titleLabel.textColor = [UIColor whiteColor];
        self.titleLabel.font = [UIFont boldSystemFontOfSize:16.0];
        self.titleLabel.numberOfLines = 3;
        [self.contentView addSubview:self.titleLabel];
        self.typeLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        self.typeLabel.textColor = [UIColor colorWithRed:0.0 green:0.75 blue:1.0 alpha:1.0];
        self.typeLabel.font = [UIFont systemFontOfSize:12.0];
        [self.contentView addSubview:self.typeLabel];
    }
    return self;
}
- (void)layoutSubviews {
    [super layoutSubviews];
    self.titleLabel.frame = CGRectMake(12, 12, self.bounds.size.width - 24, self.bounds.size.height - 42);
    self.typeLabel.frame = CGRectMake(12, self.bounds.size.height - 26, self.bounds.size.width - 24, 16);
}
@end

@interface LPSearchViewController () <UISearchBarDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout>
@property (nonatomic, copy) NSString *plexToken;
@property (nonatomic, strong) UISearchBar *searchBar;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UICollectionView *collectionView;
@property (nonatomic, strong) NSArray *results;
@end

@implementation LPSearchViewController

- (id)initWithToken:(NSString *)token {
    self = [super init];
    if (self) {
        self.plexToken = token;
        self.results = @[];
        self.title = @"Search Plex";
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithWhite:0.06 alpha:1.0];
    self.searchBar = [[UISearchBar alloc] initWithFrame:CGRectZero];
    self.searchBar.placeholder = @"Movies, shows, artists, albums…";
    self.searchBar.delegate = self;
    self.searchBar.barStyle = UIBarStyleBlack;
    [self.view addSubview:self.searchBar];
    self.statusLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    self.statusLabel.text = @"Enter at least two letters to search Plex.";
    self.statusLabel.textColor = [UIColor colorWithRed:0.0 green:0.75 blue:1.0 alpha:1.0];
    self.statusLabel.textAlignment = NSTextAlignmentCenter;
    self.statusLabel.font = [UIFont systemFontOfSize:14.0];
    [self.view addSubview:self.statusLabel];
    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
    layout.minimumLineSpacing = 12.0;
    layout.minimumInteritemSpacing = 12.0;
    layout.sectionInset = UIEdgeInsetsMake(14, 14, 24, 14);
    self.collectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
    self.collectionView.backgroundColor = [UIColor clearColor];
    self.collectionView.dataSource = self;
    self.collectionView.delegate = self;
    [self.collectionView registerClass:[LPSearchCell class] forCellWithReuseIdentifier:@"SearchCell"];
    [self.view addSubview:self.collectionView];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGFloat top = self.topLayoutGuide.length;
    CGFloat width = self.view.bounds.size.width;
    CGFloat height = self.view.bounds.size.height;
    self.searchBar.frame = CGRectMake(0, top, width, 44);
    self.statusLabel.frame = CGRectMake(0, top + 44, width, 34);
    self.collectionView.frame = CGRectMake(0, top + 78, width, height - top - 78);
}

- (void)searchBarSearchButtonClicked:(UISearchBar *)searchBar {
    [searchBar resignFirstResponder];
    [self searchForText:searchBar.text];
}

- (void)searchForText:(NSString *)text {
    if (text.length < 2) {
        self.statusLabel.text = @"Enter at least two letters to search Plex.";
        return;
    }
    NSString *safeQuery = [text stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
    NSString *safeToken = [self.plexToken stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
    NSString *urlString = [NSString stringWithFormat:@"http://%@/hubs/search?query=%@&X-Plex-Token=%@", LPSearchServer, safeQuery ?: @"", safeToken ?: @""];
    NSURL *url = [NSURL URLWithString:urlString];
    if (url == nil) return;
    self.statusLabel.text = @"Searching Plex…";
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setValue:@"application/json" forHTTPHeaderField:@"Accept"];
    [NSURLConnection sendAsynchronousRequest:request queue:[NSOperationQueue mainQueue] completionHandler:^(NSURLResponse *response, NSData *data, NSError *error) {
        if (error != nil) { self.statusLabel.text = error.localizedDescription; return; }
        id parsed = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
        NSDictionary *container = [parsed isKindOfClass:[NSDictionary class]] ? parsed[@"MediaContainer"] : nil;
        NSArray *hubs = [container[@"Hub"] isKindOfClass:[NSArray class]] ? container[@"Hub"] : @[];
        NSMutableArray *items = [[NSMutableArray alloc] init];
        NSMutableSet *seen = [[NSMutableSet alloc] init];
        for (NSDictionary *hub in hubs) {
            id metadata = hub[@"Metadata"];
            NSArray *entries = [metadata isKindOfClass:[NSArray class]] ? metadata : ([metadata isKindOfClass:[NSDictionary class]] ? @[metadata] : @[]);
            for (NSDictionary *entry in entries) {
                NSString *key = LPSearchText(entry[@"key"]);
                if (key.length > 0 && ![seen containsObject:key]) { [seen addObject:key]; [items addObject:entry]; }
            }
        }
        self.results = items;
        [self.collectionView reloadData];
        self.statusLabel.text = items.count ? [NSString stringWithFormat:@"%lu results", (unsigned long)items.count] : @"No Plex results found.";
    }];
}

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section { return self.results.count; }
- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    LPSearchCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"SearchCell" forIndexPath:indexPath];
    NSDictionary *item = self.results[indexPath.item];
    cell.titleLabel.text = LPSearchText(item[@"title"]) ?: @"Untitled";
    cell.typeLabel.text = [[LPSearchText(item[@"type"]) ?: @"media" uppercaseString] copy];
    return cell;
}
- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)layout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    CGFloat width = floor((collectionView.bounds.size.width - 54.0) / 3.0);
    return CGSizeMake(MAX(140.0, width), 128.0);
}
- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary *item = self.results[indexPath.item];
    NSString *key = LPSearchText(item[@"key"]);
    NSString *type = LPSearchText(item[@"type"]);
    NSString *title = LPSearchText(item[@"title"]) ?: @"Plex";
    if (key.length == 0) return;
    BOOL browsable = [type isEqualToString:@"artist"] || [type isEqualToString:@"album"] || [type isEqualToString:@"show"] || [type isEqualToString:@"season"] || [type isEqualToString:@"collection"] || [type isEqualToString:@"playlist"];
    if (browsable) {
        LPMediaViewController *media = [[LPMediaViewController alloc] initWithPath:key title:title token:self.plexToken];
        [self.navigationController pushViewController:media animated:YES];
    } else {
        LPPlayerViewController *player = [[LPPlayerViewController alloc] initWithMediaPath:key title:title token:self.plexToken];
        [self.navigationController pushViewController:player animated:YES];
    }
}
@end
