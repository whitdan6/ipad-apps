#import "LPRootViewController.h"
#import "LPServerSettings.h"
#import "LPServerSettingsViewController.h"
#import "LPMediaViewController.h"
#import "LPSearchViewController.h"
#import "LPDownloadsViewController.h"
#import "LPDownloadManager.h"
#import "LPPlayerViewController.h"
#import "LPOfflineViewController.h"
#import <UIKit/UIKit.h>
#import <Security/Security.h>

static NSString * const LPLibraryCacheKey = @"LegacyPlexLibrariesCacheV1";

static NSString *LPText(id value) {
    if ([value isKindOfClass:[NSString class]]) {
        return value;
    }

    if ([value isKindOfClass:[NSNumber class]]) {
        return [value stringValue];
    }

    return nil;
}

@interface LPLibraryCell : UICollectionViewCell

@property (nonatomic, strong) UIImageView *posterView;
@property (nonatomic, strong) UILabel *iconLabel;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *typeLabel;
@property (nonatomic, copy) NSString *representedImagePath;

@end

@implementation LPLibraryCell

- (id)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];

    if (self) {
        self.backgroundColor = [UIColor colorWithWhite:0.12 alpha:1.0];
        self.layer.cornerRadius = 10.0;
        self.layer.masksToBounds = YES;

        _posterView = [[UIImageView alloc] initWithFrame:CGRectZero];
        _posterView.backgroundColor = [UIColor colorWithWhite:0.19 alpha:1.0];
        _posterView.contentMode = UIViewContentModeScaleAspectFill;
        _posterView.clipsToBounds = YES;
        [self.contentView addSubview:_posterView];

        _iconLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        _iconLabel.textAlignment = NSTextAlignmentCenter;
        _iconLabel.font = [UIFont boldSystemFontOfSize:42.0];
        _iconLabel.textColor = [UIColor colorWithRed:0.0
                                               green:0.75
                                                blue:1.0
                                               alpha:1.0];
        [self.contentView addSubview:_iconLabel];

        _titleLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        _titleLabel.textColor = [UIColor whiteColor];
        _titleLabel.font = [UIFont boldSystemFontOfSize:17.0];
        _titleLabel.numberOfLines = 2;
        [self.contentView addSubview:_titleLabel];

        _typeLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        _typeLabel.textColor = [UIColor colorWithWhite:0.65 alpha:1.0];
        _typeLabel.font = [UIFont systemFontOfSize:13.0];
        [self.contentView addSubview:_typeLabel];
    }

    return self;
}

- (void)prepareForReuse {
    [super prepareForReuse];

    self.posterView.image = nil;
    self.iconLabel.text = @"";
    self.iconLabel.hidden = NO;
    self.titleLabel.text = @"";
    self.typeLabel.text = @"";
    self.representedImagePath = nil;
}

- (void)layoutSubviews {
    [super layoutSubviews];

    CGFloat width = self.contentView.bounds.size.width;
    CGFloat height = self.contentView.bounds.size.height;
    CGFloat posterHeight = height - 66.0;

    self.posterView.frame = CGRectMake(0, 0, width, posterHeight);
    self.iconLabel.frame = CGRectMake(0, 0, width, posterHeight);
    self.titleLabel.frame = CGRectMake(10, posterHeight + 7.0, width - 20.0, 34.0);
    self.typeLabel.frame = CGRectMake(10, height - 21.0, width - 20.0, 15.0);
}

@end

@interface LPRootViewController ()
    <UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIActionSheetDelegate>

@property (nonatomic, strong) UICollectionView *libraryCollectionView;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) NSArray *libraries;
@property (nonatomic, strong) NSCache *imageCache;
@property (nonatomic, strong) NSOperationQueue *posterQueue;
@property (nonatomic, assign) BOOL showingOfflineDownloads;
@property (nonatomic, assign) NSUInteger refreshGeneration;

@end

@implementation LPRootViewController

- (void)viewDidLoad {
    [super viewDidLoad];

    self.title = @"Legacy Plex";
    self.view.backgroundColor = [UIColor colorWithWhite:0.06 alpha:1.0];

    self.navigationController.navigationBar.barStyle = UIBarStyleBlack;
    self.navigationController.navigationBar.translucent = NO;

    self.imageCache = [[NSCache alloc] init];
    self.imageCache.countLimit = 12;
    self.imageCache.totalCostLimit = 8 * 1024 * 1024;

    self.posterQueue = [[NSOperationQueue alloc] init];
    self.posterQueue.maxConcurrentOperationCount = 2;

    UIBarButtonItem *refreshButton =
        [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemRefresh
                                                       target:self
                                                       action:@selector(refreshLibraries)];
    UIBarButtonItem *menuButton = [[UIBarButtonItem alloc] initWithTitle:@"•••" style:UIBarButtonItemStylePlain target:self action:@selector(openMenu)];
    self.navigationItem.rightBarButtonItems = @[refreshButton, menuButton];

    UIBarButtonItem *searchButton =
        [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemSearch
                                                       target:self
                                                       action:@selector(openSearch)];
    UIBarButtonItem *serverButton =
        [[UIBarButtonItem alloc] initWithTitle:@"Server"
                                         style:UIBarButtonItemStylePlain
                                        target:self
                                        action:@selector(openServerSettings)];
    self.navigationItem.leftBarButtonItems = @[searchButton, serverButton];

    self.statusLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    self.statusLabel.backgroundColor = [UIColor colorWithWhite:0.10 alpha:1.0];
    self.statusLabel.textColor = [UIColor colorWithRed:0.0
                                                  green:0.75
                                                   blue:1.0
                                                  alpha:1.0];
    self.statusLabel.font = [UIFont systemFontOfSize:14.0];
    self.statusLabel.textAlignment = NSTextAlignmentCenter;
    self.statusLabel.numberOfLines = 2;
    [self.view addSubview:self.statusLabel];

    UICollectionViewFlowLayout *layout =
        [[UICollectionViewFlowLayout alloc] init];
    layout.minimumLineSpacing = 18.0;
    layout.minimumInteritemSpacing = 14.0;
    layout.sectionInset = UIEdgeInsetsMake(18.0, 18.0, 28.0, 18.0);

    self.libraryCollectionView =
        [[UICollectionView alloc] initWithFrame:CGRectZero
                           collectionViewLayout:layout];
    self.libraryCollectionView.backgroundColor = [UIColor clearColor];
    self.libraryCollectionView.dataSource = self;
    self.libraryCollectionView.delegate = self;
    self.libraryCollectionView.alwaysBounceVertical = YES;

    [self.libraryCollectionView registerClass:[LPLibraryCell class]
                   forCellWithReuseIdentifier:@"LibraryCell"];

    [self.view addSubview:self.libraryCollectionView];

    [self loadCachedLibraries];
    [self refreshLibraries];
}

- (void)openMenu {
    UIActionSheet *menu = [[UIActionSheet alloc] initWithTitle:nil delegate:self cancelButtonTitle:@"Cancel" destructiveButtonTitle:nil otherButtonTitles:@"Downloads", nil];
    [menu showFromBarButtonItem:self.navigationItem.rightBarButtonItems[1] animated:YES];
}

- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (buttonIndex == 0) [self.navigationController pushViewController:[[LPDownloadsViewController alloc] initWithStyle:UITableViewStylePlain] animated:YES];
}

- (void)openServerSettings {
    NSString *previousAddress = [LPServerSettings address];
    LPServerSettingsViewController *settings = [[LPServerSettingsViewController alloc] init];
    __weak typeof(self) weakSelf = self;
    settings.onSave = ^(NSString *address) {
        LPRootViewController *strongSelf = weakSelf;
        if (strongSelf == nil) return;
        if (![address isEqualToString:previousAddress]) {
            NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
            [defaults removeObjectForKey:LPLibraryCacheKey];
            [defaults synchronize];
            [strongSelf.imageCache removeAllObjects];
            strongSelf.showingOfflineDownloads = NO;
            strongSelf.libraries = @[];
            [strongSelf.libraryCollectionView reloadData];
        }
        [strongSelf refreshLibraries];
    };
    [self.navigationController pushViewController:settings animated:YES];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];

    CGFloat top = self.topLayoutGuide.length;
    CGFloat width = self.view.bounds.size.width;
    CGFloat height = self.view.bounds.size.height;

    self.statusLabel.frame = CGRectMake(0, top, width, 44.0);

    self.libraryCollectionView.frame =
        CGRectMake(0, top + 44.0, width, height - top - 44.0);
}

- (NSString *)savedToken {
    NSDictionary *query = @{
        (__bridge id)kSecClass : (__bridge id)kSecClassGenericPassword,
        (__bridge id)kSecAttrService : @"com.dwhiting.legacyplex",
        (__bridge id)kSecAttrAccount : @"LegacyPlexToken",
        (__bridge id)kSecReturnData : @YES
    };

    CFTypeRef result = NULL;

    OSStatus status =
        SecItemCopyMatching((__bridge CFDictionaryRef)query, &result);

    if (status == errSecSuccess && result != NULL) {
        NSData *tokenData = (__bridge_transfer NSData *)result;

        NSString *token =
            [[NSString alloc] initWithData:tokenData
                                   encoding:NSUTF8StringEncoding];

        if (token.length > 0) {
            return token;
        }
    }

    NSString *fallbackToken =
        [[NSUserDefaults standardUserDefaults]
         stringForKey:@"LegacyPlexToken"];

    return fallbackToken;
}

- (void)loadCachedLibraries {
    id cachedValue =
        [[NSUserDefaults standardUserDefaults]
         objectForKey:LPLibraryCacheKey];

    if ([cachedValue isKindOfClass:[NSArray class]]) {
        self.libraries = cachedValue;
        [self.libraryCollectionView reloadData];

        if (self.libraries.count > 0) {
            self.statusLabel.text =
                [NSString stringWithFormat:@"%lu saved libraries",
                 (unsigned long)self.libraries.count];
            return;
        }
    }

    self.libraries = @[];
    self.statusLabel.text = @"Loading Plex libraries…";
}

- (NSURL *)plexURLForEndpoint:(NSString *)endpoint
                        token:(NSString *)token {
    if (endpoint.length == 0 || token.length == 0) {
        return nil;
    }

    NSString *safeToken =
        [token stringByAddingPercentEncodingWithAllowedCharacters:
         [NSCharacterSet URLQueryAllowedCharacterSet]];

    NSString *separator =
        ([endpoint rangeOfString:@"?"].location == NSNotFound) ? @"?" : @"&";

    NSString *urlString =
        [NSString stringWithFormat:@"http://%@%@%@X-Plex-Token=%@",
         [LPServerSettings address],
         endpoint,
         separator,
         safeToken ?: @""];

    return [NSURL URLWithString:urlString];
}

- (void)refreshLibraries {
    NSUInteger generation = ++self.refreshGeneration;
    NSString *token = [self savedToken];

    if (token.length == 0) {
        self.statusLabel.text =
            @"No Plex sign-in found on this iPad.";
        return;
    }

    NSURL *url =
        [self plexURLForEndpoint:@"/library/sections"
                            token:token];

    if (url == nil) {
        self.statusLabel.text = @"Could not create the Plex request.";
        return;
    }

    self.statusLabel.text = @"Refreshing from Plex…";

    NSMutableURLRequest *request =
        [NSMutableURLRequest requestWithURL:url];
    request.timeoutInterval = 5.0;

    [request setValue:@"application/json" forHTTPHeaderField:@"Accept"];
    [request setValue:@"LegacyPlex" forHTTPHeaderField:@"X-Plex-Product"];
    [request setValue:@"LegacyPlex-iOS9"
   forHTTPHeaderField:@"X-Plex-Client-Identifier"];

    [NSURLConnection
     sendAsynchronousRequest:request
     queue:[NSOperationQueue mainQueue]
     completionHandler:
     ^(NSURLResponse *response, NSData *data, NSError *error) {
        if (generation != self.refreshGeneration) return;

        NSHTTPURLResponse *httpResponse =
            [response isKindOfClass:[NSHTTPURLResponse class]]
            ? (NSHTTPURLResponse *)response
            : nil;

        if (error != nil) { [self showOfflineDownloads]; return; }

        if (httpResponse.statusCode < 200 ||
            httpResponse.statusCode >= 300) {
            [self showOfflineDownloads];
            return;
        }

        NSError *jsonError = nil;

        id parsed =
            [NSJSONSerialization JSONObjectWithData:data
                                             options:0
                                               error:&jsonError];

        if (![parsed isKindOfClass:[NSDictionary class]]) {
            self.statusLabel.text =
                [NSString stringWithFormat:@"Could not read Plex data: %@",
                 jsonError.localizedDescription ?: @"unknown error"];
            return;
        }

        NSDictionary *json = (NSDictionary *)parsed;
        id containerValue = json[@"MediaContainer"];

        if (![containerValue isKindOfClass:[NSDictionary class]]) {
            self.statusLabel.text = @"Plex returned an unexpected response.";
            return;
        }

        NSDictionary *container = (NSDictionary *)containerValue;
        id directoryValue = container[@"Directory"];
        NSArray *directories = nil;

        if ([directoryValue isKindOfClass:[NSArray class]]) {
            directories = directoryValue;
        } else if ([directoryValue isKindOfClass:[NSDictionary class]]) {
            directories = @[directoryValue];
        }

        NSMutableArray *results = [[NSMutableArray alloc] init];

        for (id itemValue in directories) {
            if (![itemValue isKindOfClass:[NSDictionary class]]) {
                continue;
            }

            NSDictionary *item = (NSDictionary *)itemValue;

            NSString *title = LPText(item[@"title"]);
            NSString *key = LPText(item[@"key"]);

            if (title.length == 0 || key.length == 0) {
                continue;
            }

            NSString *type = LPText(item[@"type"]) ?: @"library";
            NSString *thumb = LPText(item[@"thumb"]);

            if (thumb.length == 0) {
                thumb = LPText(item[@"art"]);
            }

            NSMutableDictionary *library =
                [@{
                    @"title" : title,
                    @"key" : key,
                    @"type" : type
                } mutableCopy];

            if (thumb.length > 0) {
                library[@"thumb"] = thumb;
            }

            [results addObject:library];
        }

        self.showingOfflineDownloads = NO;
        self.libraries = results;

        [[NSUserDefaults standardUserDefaults]
         setObject:results
         forKey:LPLibraryCacheKey];

        [[NSUserDefaults standardUserDefaults] synchronize];

        [self.libraryCollectionView reloadData];

        if (results.count == 0) {
            self.statusLabel.text = @"Plex connected, but no libraries were found.";
        } else {
            self.statusLabel.text =
                [NSString stringWithFormat:@"%lu libraries updated",
                 (unsigned long)results.count];
        }
    }];
}

- (void)showOfflineDownloads {
    NSMutableArray *offlineItems = [NSMutableArray array];
    NSArray *categories = @[ @"Movies", @"TV Shows", @"Music", @"Audiobooks" ];
    for (NSString *category in categories) [offlineItems addObject:@{ @"title": category, @"key": category, @"type": @"offline", @"offline": @YES }];
    self.showingOfflineDownloads = YES;
    self.libraries = offlineItems;
    [self.libraryCollectionView reloadData];
    self.statusLabel.text =
        [NSString stringWithFormat:@"Offline — downloaded media only\nCould not reach %@. Tap Server to change it.",
         [LPServerSettings address]];
}

- (void)openSearch {
    NSString *token = [self savedToken];
    if (token.length == 0) {
        self.statusLabel.text = @"No Plex sign-in found on this iPad.";
        return;
    }
    LPSearchViewController *search =
        [[LPSearchViewController alloc] initWithToken:token];
    [self.navigationController pushViewController:search animated:YES];
}

- (NSInteger)collectionView:(UICollectionView *)collectionView
     numberOfItemsInSection:(NSInteger)section {
    return self.libraries.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView
                  cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    LPLibraryCell *cell =
        [collectionView dequeueReusableCellWithReuseIdentifier:@"LibraryCell"
                                                  forIndexPath:indexPath];

    id libraryValue = self.libraries[indexPath.item];

    if (![libraryValue isKindOfClass:[NSDictionary class]]) {
        cell.titleLabel.text = @"Unavailable library";
        return cell;
    }

    NSDictionary *library = (NSDictionary *)libraryValue;

    NSString *title = LPText(library[@"title"]) ?: @"Untitled";
    NSString *type = LPText(library[@"type"]) ?: @"library";
    NSString *imagePath = LPText(library[@"thumb"]);

    cell.titleLabel.text = title;
    cell.typeLabel.text = [type uppercaseString];
    cell.iconLabel.text = [self iconForLibraryType:type title:title];

    if (imagePath.length > 0) {
        [self loadPosterAtPath:imagePath intoCell:cell];
    }

    return cell;
}

- (CGSize)collectionView:(UICollectionView *)collectionView
                  layout:(UICollectionViewLayout *)layout
  sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    CGFloat availableWidth = collectionView.bounds.size.width - 78.0;
    CGFloat cardWidth = floor(availableWidth / 3.0);

    if (cardWidth < 150.0) {
        cardWidth = 150.0;
    }

    return CGSizeMake(cardWidth, cardWidth * 1.34);
}

- (NSString *)iconForLibraryType:(NSString *)type title:(NSString *)title {
    if ([[title lowercaseString] rangeOfString:@"audiobook"].location != NSNotFound) {
        return @"📖";
    }
    if ([type isEqualToString:@"movie"]) {
        return @"◆";
    }

    if ([type isEqualToString:@"show"]) {
        return @"TV";
    }

    if ([type isEqualToString:@"artist"]) {
        return @"♫";
    }

    if ([type isEqualToString:@"photo"]) {
        return @"▣";
    }

    return @"•";
}

- (void)loadPosterAtPath:(NSString *)imagePath
                intoCell:(LPLibraryCell *)cell {
    cell.representedImagePath = imagePath;

    UIImage *cachedImage = [self.imageCache objectForKey:imagePath];

    if (cachedImage != nil) {
        cell.posterView.image = cachedImage;
        cell.iconLabel.hidden = YES;
        return;
    }

    NSString *token = [self savedToken];

    if (token.length == 0) {
        return;
    }

    NSString *safeImagePath =
        [imagePath
         stringByAddingPercentEncodingWithAllowedCharacters:
         [NSCharacterSet URLQueryAllowedCharacterSet]];

    NSString *endpoint =
        [NSString stringWithFormat:
         @"/photo/:/transcode?width=320&height=360&minSize=1&upscale=1&url=%@",
         safeImagePath ?: @""];

    NSURL *imageURL =
        [self plexURLForEndpoint:endpoint token:token];

    if (imageURL == nil) {
        return;
    }

    NSURLRequest *request =
        [NSURLRequest requestWithURL:imageURL
                         cachePolicy:NSURLRequestReturnCacheDataElseLoad
                     timeoutInterval:30.0];

    __weak typeof(self) weakSelf = self;
    NSString *posterServer = [LPServerSettings address];

    [NSURLConnection
     sendAsynchronousRequest:request
     queue:self.posterQueue
     completionHandler:
     ^(NSURLResponse *response, NSData *data, NSError *error) {
        if (error != nil || data.length == 0) {
            return;
        }

        UIImage *image = [UIImage imageWithData:data];

        if (image == nil) {
            return;
        }

        dispatch_async(dispatch_get_main_queue(), ^{
            LPRootViewController *strongSelf = weakSelf;

            if (strongSelf == nil || ![posterServer isEqualToString:[LPServerSettings address]]) {
                return;
            }

            NSUInteger imageCost =
                (NSUInteger)(image.size.width * image.size.height * 4.0);

            [strongSelf.imageCache setObject:image
                                       forKey:imagePath
                                         cost:imageCost];

            if ([cell.representedImagePath isEqualToString:imagePath]) {
                cell.posterView.image = image;
                cell.iconLabel.hidden = YES;
            }
        });
    }];
}

- (void)collectionView:(UICollectionView *)collectionView
didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    id libraryValue = self.libraries[indexPath.item];

    if (![libraryValue isKindOfClass:[NSDictionary class]]) {
        return;
    }

    NSDictionary *library = (NSDictionary *)libraryValue;

    NSString *key = LPText(library[@"key"]);
    NSString *title = LPText(library[@"title"]) ?: @"Plex";
    NSString *token = [self savedToken];

    if (self.showingOfflineDownloads || [library[@"offline"] boolValue]) {
        [self.navigationController pushViewController:[[LPOfflineViewController alloc] initWithCategory:title token:token ?: @""] animated:YES];
        [collectionView deselectItemAtIndexPath:indexPath animated:YES];
        return;
    }

    if (key.length == 0 || token.length == 0) {
        self.statusLabel.text = @"This library cannot be opened right now.";
        return;
    }

    NSString *path;

    if ([key hasPrefix:@"/"]) {
        path = key;
    } else {
        path =
            [NSString stringWithFormat:@"/library/sections/%@/all", key];
    }

    BOOL isMusicLibrary = [[LPText(library[@"type"]) lowercaseString] isEqualToString:@"artist"];
    LPMediaViewController *mediaController =
        [[LPMediaViewController alloc] initWithPath:path title:title token:token showPlaylists:isMusicLibrary];

    [self.navigationController pushViewController:mediaController
                                         animated:YES];

    [collectionView deselectItemAtIndexPath:indexPath animated:YES];
}

@end
