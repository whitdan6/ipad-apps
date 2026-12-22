#import "LPMediaViewController.h"
#import "LPPlayerViewController.h"
#import "LPDetailsViewController.h"

static NSString * const LPServerAddress = @"192.168.1.10:32400";
static NSInteger const LPPageSize = 60;

static NSString *LPStringValue(id value) {
    if ([value isKindOfClass:[NSString class]]) {
        return value;
    }

    if ([value isKindOfClass:[NSNumber class]]) {
        return [value stringValue];
    }

    return nil;
}

@interface LPMediaPosterCell : UICollectionViewCell

@property (nonatomic, strong) UIImageView *posterView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *subtitleLabel;
@property (nonatomic, copy) NSString *representedImagePath;

@end

@implementation LPMediaPosterCell

- (id)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];

    if (self) {
        self.backgroundColor = [UIColor colorWithWhite:0.12 alpha:1.0];
        self.layer.cornerRadius = 8.0;
        self.layer.masksToBounds = YES;

        _posterView = [[UIImageView alloc] initWithFrame:CGRectZero];
        _posterView.backgroundColor = [UIColor colorWithWhite:0.20 alpha:1.0];
        _posterView.contentMode = UIViewContentModeScaleAspectFill;
        _posterView.clipsToBounds = YES;
        [self.contentView addSubview:_posterView];

        _titleLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        _titleLabel.textColor = [UIColor whiteColor];
        _titleLabel.font = [UIFont boldSystemFontOfSize:14.0];
        _titleLabel.numberOfLines = 2;
        [self.contentView addSubview:_titleLabel];

        _subtitleLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        _subtitleLabel.textColor = [UIColor colorWithWhite:0.65 alpha:1.0];
        _subtitleLabel.font = [UIFont systemFontOfSize:12.0];
        _subtitleLabel.numberOfLines = 1;
        [self.contentView addSubview:_subtitleLabel];
    }

    return self;
}

- (void)prepareForReuse {
    [super prepareForReuse];

    self.posterView.image = nil;
    self.titleLabel.text = @"";
    self.subtitleLabel.text = @"";
    self.representedImagePath = nil;
}

- (void)layoutSubviews {
    [super layoutSubviews];

    CGFloat width = self.contentView.bounds.size.width;
    CGFloat height = self.contentView.bounds.size.height;

    self.posterView.frame = CGRectMake(0, 0, width, height - 56.0);
    self.titleLabel.frame = CGRectMake(8, height - 52.0, width - 16.0, 33.0);
    self.subtitleLabel.frame = CGRectMake(8, height - 19.0, width - 16.0, 15.0);
}

@end

@interface LPMediaViewController () <UICollectionViewDataSource, UICollectionViewDelegateFlowLayout>

@property (nonatomic, copy) NSString *mediaPath;
@property (nonatomic, copy) NSString *plexToken;
@property (nonatomic, strong) NSMutableArray *items;
@property (nonatomic, strong) UICollectionView *collectionView;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) NSCache *imageCache;
@property (nonatomic, strong) NSOperationQueue *posterQueue;
@property (nonatomic, assign) NSInteger nextStart;
@property (nonatomic, assign) BOOL loadingPage;
@property (nonatomic, assign) BOOL hasMorePages;
@property (nonatomic, assign) BOOL showPlaylists;

@end

@implementation LPMediaViewController

- (id)initWithPath:(NSString *)path
             title:(NSString *)title
             token:(NSString *)token {
    return [self initWithPath:path title:title token:token showPlaylists:NO];
}

- (id)initWithPath:(NSString *)path title:(NSString *)title token:(NSString *)token showPlaylists:(BOOL)showPlaylists {
    self = [super init];

    if (self) {
        self.mediaPath = LPStringValue(path);
        self.plexToken = LPStringValue(token);
        self.title = title ?: @"Plex";
        self.items = [[NSMutableArray alloc] init];
        self.nextStart = 0;
        self.hasMorePages = YES;
        self.showPlaylists = showPlaylists;

        self.imageCache = [[NSCache alloc] init];
        self.imageCache.countLimit = 36;
        self.imageCache.totalCostLimit = 12 * 1024 * 1024;

        self.posterQueue = [[NSOperationQueue alloc] init];
        self.posterQueue.maxConcurrentOperationCount = 2;
    }

    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];

    self.view.backgroundColor = [UIColor colorWithWhite:0.06 alpha:1.0];
    self.navigationController.navigationBar.barStyle = UIBarStyleBlack;
    self.navigationController.navigationBar.translucent = NO;

    self.statusLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    self.statusLabel.backgroundColor = [UIColor colorWithWhite:0.10 alpha:1.0];
    self.statusLabel.textColor = [UIColor colorWithRed:0.0 green:0.75 blue:1.0 alpha:1.0];
    self.statusLabel.font = [UIFont systemFontOfSize:14.0];
    self.statusLabel.textAlignment = NSTextAlignmentCenter;
    self.statusLabel.text = @"Loading media from Plex…";
    [self.view addSubview:self.statusLabel];

    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
    layout.minimumLineSpacing = 16.0;
    layout.minimumInteritemSpacing = 12.0;
    layout.sectionInset = UIEdgeInsetsMake(16.0, 16.0, 28.0, 16.0);

    self.collectionView =
        [[UICollectionView alloc] initWithFrame:CGRectZero
                           collectionViewLayout:layout];
    self.collectionView.backgroundColor = [UIColor clearColor];
    self.collectionView.dataSource = self;
    self.collectionView.delegate = self;
    self.collectionView.alwaysBounceVertical = YES;

    [self.collectionView registerClass:[LPMediaPosterCell class]
            forCellWithReuseIdentifier:@"PosterCell"];

    [self.view addSubview:self.collectionView];

    [self loadFirstPage];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];

    CGFloat top = self.topLayoutGuide.length;
    CGFloat width = self.view.bounds.size.width;
    CGFloat height = self.view.bounds.size.height;

    self.statusLabel.frame = CGRectMake(0, top, width, 42.0);
    self.collectionView.frame = CGRectMake(0, top + 42.0, width, height - top - 42.0);
}

- (NSString *)endpointForPath:(NSString *)path {
    if (path.length == 0) {
        return nil;
    }

    if ([path rangeOfString:@"/"].location == NSNotFound) {
        return [NSString stringWithFormat:@"/library/sections/%@/all", path];
    }

    if ([path hasPrefix:@"/library/sections/"] && ![path hasSuffix:@"/all"]) {
        return [path stringByAppendingString:@"/all"];
    }

    return path;
}

- (NSURL *)plexURLForEndpoint:(NSString *)endpoint {
    if (endpoint.length == 0 || self.plexToken.length == 0) {
        return nil;
    }

    NSString *safeToken =
        [self.plexToken stringByAddingPercentEncodingWithAllowedCharacters:
         [NSCharacterSet URLQueryAllowedCharacterSet]];

    NSString *separator =
        ([endpoint rangeOfString:@"?"].location == NSNotFound) ? @"?" : @"&";

    NSString *urlString =
        [NSString stringWithFormat:@"http://%@%@%@X-Plex-Token=%@",
         LPServerAddress, endpoint, separator, safeToken ?: @""];

    return [NSURL URLWithString:urlString];
}

- (void)loadFirstPage {
    [self.items removeAllObjects];
    self.nextStart = 0;
    self.hasMorePages = YES;
    [self.collectionView reloadData];

    [self loadNextPage];
}

- (void)loadNextPage {
    if (self.loadingPage || !self.hasMorePages) {
        return;
    }

    if (self.plexToken.length == 0) {
        self.statusLabel.text = @"No Plex login found. Return and sign in again.";
        return;
    }

    NSString *baseEndpoint = [self endpointForPath:self.mediaPath];

    if (baseEndpoint.length == 0) {
        self.statusLabel.text = @"This Plex item has no usable path.";
        return;
    }

    self.loadingPage = YES;

    NSString *separator =
        ([baseEndpoint rangeOfString:@"?"].location == NSNotFound) ? @"?" : @"&";

    NSString *endpoint =
        [baseEndpoint stringByAppendingFormat:
         @"%@X-Plex-Container-Start=%ld&X-Plex-Container-Size=%ld",
         separator,
         (long)self.nextStart,
         (long)LPPageSize];

    NSURL *url = [self plexURLForEndpoint:endpoint];

    if (url == nil) {
        self.loadingPage = NO;
        self.statusLabel.text = @"Could not create the Plex request.";
        return;
    }

    if (self.items.count == 0) {
        self.statusLabel.text = @"Loading media from Plex…";
    } else {
        self.statusLabel.text = @"Loading more media…";
    }

    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    request.timeoutInterval = 30.0;
    [request setValue:@"application/json" forHTTPHeaderField:@"Accept"];
    [request setValue:@"LegacyPlex" forHTTPHeaderField:@"X-Plex-Product"];
    [request setValue:@"LegacyPlex-iOS9" forHTTPHeaderField:@"X-Plex-Client-Identifier"];

    [NSURLConnection
     sendAsynchronousRequest:request
     queue:[NSOperationQueue mainQueue]
     completionHandler:
     ^(NSURLResponse *response, NSData *data, NSError *error) {
        self.loadingPage = NO;

        NSHTTPURLResponse *httpResponse =
            [response isKindOfClass:[NSHTTPURLResponse class]]
            ? (NSHTTPURLResponse *)response
            : nil;

        if (error != nil) {
            self.statusLabel.text =
                [NSString stringWithFormat:@"Network error: %@",
                 error.localizedDescription ?: @"unknown error"];
            return;
        }

        if (httpResponse.statusCode < 200 || httpResponse.statusCode >= 300) {
            self.statusLabel.text =
                [NSString stringWithFormat:@"Plex returned HTTP %ld.",
                 (long)httpResponse.statusCode];
            return;
        }

        NSError *jsonError = nil;
        id parsed = [NSJSONSerialization JSONObjectWithData:data options:0 error:&jsonError];

        if (![parsed isKindOfClass:[NSDictionary class]]) {
            self.statusLabel.text =
                [NSString stringWithFormat:@"Could not read Plex data: %@",
                 jsonError.localizedDescription ?: @"unknown error"];
            return;
        }

        NSDictionary *container = ((NSDictionary *)parsed)[@"MediaContainer"];

        if (![container isKindOfClass:[NSDictionary class]]) {
            self.statusLabel.text = @"Plex returned an unexpected response.";
            return;
        }

        NSMutableArray *newItems = [[NSMutableArray alloc] init];
        id metadata = container[@"Metadata"];
        id directories = container[@"Directory"];

        NSArray *sources = @[metadata ?: @[], directories ?: @[]];

        for (id source in sources) {
            if ([source isKindOfClass:[NSArray class]]) {
                for (id item in (NSArray *)source) {
                    if ([item isKindOfClass:[NSDictionary class]]) {
                        [newItems addObject:item];
                    }
                }
            } else if ([source isKindOfClass:[NSDictionary class]]) {
                [newItems addObject:source];
            }
        }

        if (self.nextStart == 0 && self.showPlaylists) {
            [self.items addObject:@{ @"title": @"♫  Playlists", @"key": @"/playlists?playlistType=audio", @"type": @"playlistDirectory" }];
        }
        [self.items addObjectsFromArray:newItems];
        self.nextStart += newItems.count;
        self.hasMorePages = (newItems.count >= LPPageSize);

        [self.collectionView reloadData];

        if (self.items.count == 0) {
            self.statusLabel.text = @"Plex connected, but no media was found.";
        } else if (self.hasMorePages) {
            self.statusLabel.text =
                [NSString stringWithFormat:@"%lu items loaded — scroll for more",
                 (unsigned long)self.items.count];
        } else {
            self.statusLabel.text =
                [NSString stringWithFormat:@"%lu items loaded",
                 (unsigned long)self.items.count];
        }
    }];
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    CGFloat bottom =
        scrollView.contentOffset.y + scrollView.bounds.size.height;

    if (bottom >= scrollView.contentSize.height - 300.0) {
        [self loadNextPage];
    }
}

- (NSInteger)collectionView:(UICollectionView *)collectionView
     numberOfItemsInSection:(NSInteger)section {
    return self.items.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView
                  cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    LPMediaPosterCell *cell =
        [collectionView dequeueReusableCellWithReuseIdentifier:@"PosterCell"
                                                  forIndexPath:indexPath];

    NSDictionary *item = self.items[indexPath.item];

    NSString *title = LPStringValue(item[@"title"]);
    if (title.length == 0) title = LPStringValue(item[@"grandparentTitle"]);
    if (title.length == 0) title = LPStringValue(item[@"parentTitle"]);

    cell.titleLabel.text = title.length > 0 ? title : @"Untitled";

    NSString *subtitle = LPStringValue(item[@"year"]);
    if (subtitle.length == 0) subtitle = LPStringValue(item[@"type"]);
    cell.subtitleLabel.text = subtitle ?: @"";

    NSString *imagePath = LPStringValue(item[@"thumb"]);
    if (imagePath.length == 0) imagePath = LPStringValue(item[@"art"]);

    if (imagePath.length > 0) {
        [self loadPosterAtPath:imagePath intoCell:cell];
    }

    return cell;
}

- (CGSize)collectionView:(UICollectionView *)collectionView
                  layout:(UICollectionViewLayout *)layout
  sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    CGFloat width = floor((collectionView.bounds.size.width - 60.0) / 3.0);
    if (width < 120.0) width = 120.0;
    return CGSizeMake(width, width * 1.52);
}

- (void)loadPosterAtPath:(NSString *)imagePath
                intoCell:(LPMediaPosterCell *)cell {
    cell.representedImagePath = imagePath;

    UIImage *cached = [self.imageCache objectForKey:imagePath];
    if (cached != nil) {
        cell.posterView.image = cached;
        return;
    }

    NSString *safePath =
        [imagePath stringByAddingPercentEncodingWithAllowedCharacters:
         [NSCharacterSet URLQueryAllowedCharacterSet]];

    NSString *endpoint =
        [NSString stringWithFormat:
         @"/photo/:/transcode?width=240&height=360&minSize=1&upscale=1&url=%@",
         safePath ?: @""];

    NSURL *url = [self plexURLForEndpoint:endpoint];
    if (url == nil) return;

    NSURLRequest *request =
        [NSURLRequest requestWithURL:url
                         cachePolicy:NSURLRequestReturnCacheDataElseLoad
                     timeoutInterval:30.0];

    __weak typeof(self) weakSelf = self;

    [NSURLConnection
     sendAsynchronousRequest:request
     queue:self.posterQueue
     completionHandler:
     ^(NSURLResponse *response, NSData *data, NSError *error) {
        if (error != nil || data.length == 0) return;

        UIImage *image = [UIImage imageWithData:data];
        if (image == nil) return;

        dispatch_async(dispatch_get_main_queue(), ^{
            LPMediaViewController *strongSelf = weakSelf;
            if (strongSelf == nil) return;

            NSUInteger cost =
                (NSUInteger)(image.size.width * image.size.height * 4.0);

            [strongSelf.imageCache setObject:image
                                       forKey:imagePath
                                         cost:cost];

            if ([cell.representedImagePath isEqualToString:imagePath]) {
                cell.posterView.image = image;
            }
        });
    }];
}

- (void)collectionView:(UICollectionView *)collectionView
didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary *item = self.items[indexPath.item];
    NSString *key = LPStringValue(item[@"key"]);
    NSString *title = LPStringValue(item[@"title"]) ?: @"Plex";
    if (key.length == 0) return;

    NSString *type = LPStringValue(item[@"type"]);
    if ([type isEqualToString:@"playlistDirectory"]) {
        [self.navigationController pushViewController:[[LPMediaViewController alloc] initWithPath:key title:@"Playlists" token:self.plexToken] animated:YES];
        return;
    }
    if ([type isEqualToString:@"playlist"]) { [self playPlaylistAtKey:key title:title]; return; }
    BOOL isContainer = [type isEqualToString:@"show"] ||
                       [type isEqualToString:@"season"] ||
                       [type isEqualToString:@"artist"] ||
                       [type isEqualToString:@"album"] ||
                       [type isEqualToString:@"collection"] ||
                       [type isEqualToString:@"directory"];

    if (isContainer) {
        NSString *childrenPath = key;
        if (![childrenPath hasSuffix:@"/children"]) {
            childrenPath = [childrenPath stringByAppendingString:@"/children"];
        }
        LPMediaViewController *browser =
            [[LPMediaViewController alloc] initWithPath:childrenPath
                                                   title:title
                                                   token:self.plexToken];
        [self.navigationController pushViewController:browser animated:YES];
        return;
    }

    LPDetailsViewController *details =
        [[LPDetailsViewController alloc] initWithMediaPath:key
                                                     title:title
                                                     token:self.plexToken];
    [self.navigationController pushViewController:details animated:YES];
}

- (void)playPlaylistAtKey:(NSString *)key title:(NSString *)title {
    NSString *itemsPath = [key hasSuffix:@"/items"] ? key : [key stringByAppendingString:@"/items"];
    NSURL *url = [self plexURLForEndpoint:itemsPath];
    if (!url) return;
    self.statusLabel.text = @"Shuffling playlist…";
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url]; [request setValue:@"application/json" forHTTPHeaderField:@"Accept"];
    [NSURLConnection sendAsynchronousRequest:request queue:[NSOperationQueue mainQueue] completionHandler:^(NSURLResponse *response, NSData *data, NSError *error) {
        id json = error ? nil : [NSJSONSerialization JSONObjectWithData:data options:0 error:nil]; NSArray *metadata = [json[@"MediaContainer"][@"Metadata"] isKindOfClass:[NSArray class]] ? json[@"MediaContainer"][@"Metadata"] : nil;
        NSMutableArray *paths = [NSMutableArray array]; for (NSDictionary *item in metadata) { NSString *path = LPStringValue(item[@"key"]); if (path.length) [paths addObject:path]; }
        for (NSUInteger i = paths.count; i > 1; i--) [paths exchangeObjectAtIndex:i - 1 withObjectAtIndex:arc4random_uniform((u_int32_t)i)];
        if (!paths.count) { self.statusLabel.text = error.localizedDescription ?: @"This playlist has no playable tracks."; return; }
        LPPlayerViewController *player = [[LPPlayerViewController alloc] initWithMediaPaths:paths title:[NSString stringWithFormat:@"%@ • Shuffle", title] token:self.plexToken];
        [self.navigationController pushViewController:player animated:YES];
    }];
}

@end
