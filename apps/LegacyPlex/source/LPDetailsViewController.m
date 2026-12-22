#import "LPDetailsViewController.h"
#import "LPPlayerViewController.h"
#import "LPMediaViewController.h"
#import "LPDownloadManager.h"

static NSString * const LPDetailsServer = @"192.168.1.10:32400";

@interface LPDetailsViewController ()
@property (nonatomic, copy) NSString *mediaPath;
@property (nonatomic, copy) NSString *plexToken;
@property (nonatomic, strong) NSDictionary *metadata;
@property (nonatomic, strong) UIScrollView *scroll;
@property (nonatomic, strong) UIImageView *posterView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *factsLabel;
@property (nonatomic, strong) UILabel *summaryLabel;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UIButton *watchButton;
@property (nonatomic, strong) UIButton *downloadButton;
@property (nonatomic, strong) UIButton *seasonButton;
@end

@implementation LPDetailsViewController

- (id)initWithMediaPath:(NSString *)mediaPath title:(NSString *)title token:(NSString *)token {
    self = [super init];
    if (self) { self.mediaPath = mediaPath; self.plexToken = token; self.title = title ?: @"Details"; }
    return self;
}

- (UIButton *)makeButton:(NSString *)title action:(SEL)action {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
    [button setTitle:title forState:UIControlStateNormal];
    [button setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [button setTitleColor:[UIColor colorWithWhite:0.92 alpha:0.9] forState:UIControlStateDisabled];
    button.backgroundColor = [UIColor colorWithRed:0.0 green:0.48 blue:0.80 alpha:1.0];
    button.titleLabel.font = [UIFont boldSystemFontOfSize:17.0];
    button.layer.cornerRadius = 7.0;
    [button addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    [self.scroll addSubview:button];
    return button;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithWhite:0.06 alpha:1.0];
    self.scroll = [[UIScrollView alloc] initWithFrame:self.view.bounds];
    self.scroll.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:self.scroll];
    self.posterView = [[UIImageView alloc] initWithFrame:CGRectZero]; self.posterView.backgroundColor = [UIColor colorWithWhite:0.12 alpha:1.0]; self.posterView.contentMode = UIViewContentModeScaleAspectFit; self.posterView.clipsToBounds = YES; [self.scroll addSubview:self.posterView];
    self.titleLabel = [[UILabel alloc] initWithFrame:CGRectZero]; self.titleLabel.textColor = [UIColor whiteColor]; self.titleLabel.font = [UIFont boldSystemFontOfSize:26.0]; self.titleLabel.numberOfLines = 3; [self.scroll addSubview:self.titleLabel];
    self.factsLabel = [[UILabel alloc] initWithFrame:CGRectZero]; self.factsLabel.textColor = [UIColor colorWithRed:0.0 green:0.75 blue:1.0 alpha:1.0]; self.factsLabel.font = [UIFont systemFontOfSize:15.0]; self.factsLabel.numberOfLines = 2; [self.scroll addSubview:self.factsLabel];
    self.summaryLabel = [[UILabel alloc] initWithFrame:CGRectZero]; self.summaryLabel.textColor = [UIColor colorWithWhite:0.82 alpha:1.0]; self.summaryLabel.font = [UIFont systemFontOfSize:17.0]; self.summaryLabel.numberOfLines = 0; self.summaryLabel.text = @"Loading Plex details…"; [self.scroll addSubview:self.summaryLabel];
    self.statusLabel = [[UILabel alloc] initWithFrame:CGRectZero]; self.statusLabel.textColor = [UIColor colorWithWhite:0.65 alpha:1.0]; self.statusLabel.textAlignment = NSTextAlignmentCenter; self.statusLabel.font = [UIFont systemFontOfSize:14.0]; [self.scroll addSubview:self.statusLabel];
    self.watchButton = [self makeButton:@"Watch" action:@selector(watchMedia)];
    self.downloadButton = [self makeButton:@"Download" action:@selector(downloadItem)];
    self.seasonButton = [self makeButton:@"Download Season" action:@selector(downloadSeason)];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(updateDownloadButton) name:LPDownloadManagerDidChangeNotification object:nil];
    [self loadDetails];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self updateDownloadButton];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGFloat width = self.view.bounds.size.width - 40.0, y = 20.0;
    CGFloat posterHeight = MIN(300.0, width * 0.62);
    self.posterView.frame = CGRectMake(20, y, width, posterHeight); y += posterHeight + 18.0;
    self.titleLabel.frame = CGRectMake(20, y, width, 92); y += 100;
    self.factsLabel.frame = CGRectMake(20, y, width, 44); y += 52;
    CGSize size = [self.summaryLabel sizeThatFits:CGSizeMake(width, CGFLOAT_MAX)]; CGFloat summaryHeight = MAX(70.0, size.height);
    self.summaryLabel.frame = CGRectMake(20, y, width, summaryHeight); y += summaryHeight + 28;
    self.watchButton.frame = CGRectMake(20, y, width, 48); y += self.watchButton.hidden ? 0 : 58;
    self.downloadButton.frame = CGRectMake(20, y, width, 48); y += self.downloadButton.hidden ? 0 : 58;
    self.seasonButton.frame = CGRectMake(20, y, width, 48); y += self.seasonButton.hidden ? 0 : 58;
    self.statusLabel.frame = CGRectMake(20, y, width, 38); self.scroll.contentSize = CGSizeMake(self.view.bounds.size.width, y + 50);
}

- (NSString *)safe:(NSString *)value {
    NSMutableCharacterSet *set = [[NSCharacterSet URLQueryAllowedCharacterSet] mutableCopy]; [set removeCharactersInString:@"&=+?#"]; return [value stringByAddingPercentEncodingWithAllowedCharacters:set];
}

- (NSURL *)urlFor:(NSString *)path {
    NSString *separator = [path rangeOfString:@"?"].location == NSNotFound ? @"?" : @"&";
    return [NSURL URLWithString:[NSString stringWithFormat:@"http://%@%@%@X-Plex-Token=%@", LPDetailsServer, path, separator, [self safe:self.plexToken] ?: @""]];
}

- (void)loadDetails {
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[self urlFor:self.mediaPath]]; [request setValue:@"application/json" forHTTPHeaderField:@"Accept"];
    [NSURLConnection sendAsynchronousRequest:request queue:[NSOperationQueue mainQueue] completionHandler:^(NSURLResponse *response, NSData *data, NSError *error) {
        id json = error ? nil : [NSJSONSerialization JSONObjectWithData:data options:0 error:nil]; NSDictionary *container = [json isKindOfClass:[NSDictionary class]] ? json[@"MediaContainer"] : nil; id values = container[@"Metadata"]; NSDictionary *item = [values isKindOfClass:[NSArray class]] && [values count] ? values[0] : ([values isKindOfClass:[NSDictionary class]] ? values : nil);
        if (!item) { self.summaryLabel.text = error.localizedDescription ?: @"Could not load Plex details."; [self.view setNeedsLayout]; return; }
        self.metadata = item; self.titleLabel.text = [item[@"title"] isKindOfClass:[NSString class]] ? item[@"title"] : self.title;
        NSString *year = [item[@"year"] respondsToSelector:@selector(stringValue)] ? [item[@"year"] stringValue] : @""; NSString *rating = [item[@"contentRating"] isKindOfClass:[NSString class]] ? item[@"contentRating"] : @""; NSString *duration = [item[@"duration"] respondsToSelector:@selector(integerValue)] ? [NSString stringWithFormat:@"%ld min", (long)([item[@"duration"] integerValue] / 60000)] : @"";
        self.factsLabel.text = [@[year, duration, rating] componentsJoinedByString:@"  •  "];
        self.summaryLabel.text = [item[@"summary"] isKindOfClass:[NSString class]] && [item[@"summary"] length] ? item[@"summary"] : @"No plot summary is available for this item.";
        NSString *type = item[@"type"]; BOOL playable = [type isEqualToString:@"movie"] || [type isEqualToString:@"episode"] || [type isEqualToString:@"track"] || [type isEqualToString:@"clip"] || [type isEqualToString:@"video"];
        [self.watchButton setTitle:[type isEqualToString:@"track"] ? @"Listen" : @"Watch" forState:UIControlStateNormal];
        NSString *artPath = [item[@"thumb"] isKindOfClass:[NSString class]] ? item[@"thumb"] : item[@"art"];
        [self loadPosterAtPath:artPath];
        [self updateDownloadButton];
        self.watchButton.hidden = !playable; if (!playable) self.downloadButton.hidden = YES; self.seasonButton.hidden = ![type isEqualToString:@"episode"]; [self.view setNeedsLayout];
    }];
}

- (void)updateDownloadButton {
    if (!self.metadata) return;
    NSDictionary *download = [[LPDownloadManager sharedManager] downloadForMediaPath:self.mediaPath];
    long long freeBytes = [[[NSFileManager defaultManager] attributesOfFileSystemForPath:NSHomeDirectory() error:nil][NSFileSystemFreeSize] longLongValue];
    NSString *state = download[@"state"];
    [UIView performWithoutAnimation:^{
        if ([state isEqualToString:@"downloading"]) {
            NSInteger pct = (NSInteger)llround([download[@"progress"] doubleValue] * 100.0);
            [self.downloadButton setTitle:[NSString stringWithFormat:@"Downloading %ld%%", (long)pct] forState:UIControlStateNormal];
            self.downloadButton.backgroundColor = [UIColor colorWithRed:0.10 green:0.62 blue:0.25 alpha:1.0];
            self.downloadButton.enabled = NO;
        } else if ([state isEqualToString:@"complete"]) {
            [self.downloadButton setTitle:@"Downloaded" forState:UIControlStateNormal];
            self.downloadButton.backgroundColor = [UIColor colorWithRed:0.12 green:0.40 blue:0.20 alpha:1.0];
            self.downloadButton.enabled = NO;
            self.statusLabel.text = @"Saved to Downloads for offline playback.";
        } else if ([state isEqualToString:@"failed"]) {
            [self.downloadButton setTitle:@"Retry Download" forState:UIControlStateNormal];
            self.downloadButton.backgroundColor = [UIColor colorWithRed:0.80 green:0.42 blue:0.05 alpha:1.0];
            self.downloadButton.enabled = YES;
            self.statusLabel.text = download[@"error"] ?: @"Download failed.";
        } else {
            [self.downloadButton setTitle:[NSString stringWithFormat:@"Download (%.1f GB free)", (double)freeBytes / 1073741824.0] forState:UIControlStateNormal];
            self.downloadButton.backgroundColor = [UIColor colorWithRed:0.0 green:0.48 blue:0.80 alpha:1.0];
            self.downloadButton.enabled = YES;
        }
        [self.downloadButton layoutIfNeeded];
    }];
}

- (void)loadPosterAtPath:(NSString *)artPath {
    if (![artPath isKindOfClass:[NSString class]] || artPath.length == 0) return;
    NSString *urlText = [NSString stringWithFormat:@"http://%@/photo/:/transcode?width=900&height=600&minSize=1&upscale=1&url=%@&X-Plex-Token=%@", LPDetailsServer, [self safe:artPath] ?: @"", [self safe:self.plexToken] ?: @""];
    [NSURLConnection sendAsynchronousRequest:[NSURLRequest requestWithURL:[NSURL URLWithString:urlText]] queue:[NSOperationQueue mainQueue] completionHandler:^(NSURLResponse *response, NSData *data, NSError *error) { UIImage *image = !error && data.length ? [UIImage imageWithData:data] : nil; if (image) self.posterView.image = image; }];
}

- (void)watchMedia { [self.navigationController pushViewController:[[LPPlayerViewController alloc] initWithMediaPath:self.mediaPath title:self.titleLabel.text token:self.plexToken] animated:YES]; }
- (void)downloadItem {
    self.downloadButton.enabled = NO;
    self.downloadButton.backgroundColor = [UIColor colorWithRed:0.10 green:0.62 blue:0.25 alpha:1.0];
    [self.downloadButton setTitle:@"Downloading 0%" forState:UIControlStateNormal];
    [[LPDownloadManager sharedManager] downloadMetadata:self.metadata token:self.plexToken completion:^(NSString *message) {
        self.statusLabel.text = message;
        [self updateDownloadButton];
    }];
}
- (void)downloadSeason {
    NSString *seasonPath = self.metadata[@"parentKey"];
    if (![seasonPath isKindOfClass:[NSString class]] || seasonPath.length == 0) { self.statusLabel.text = @"Plex did not provide this episode’s season."; return; }
    self.statusLabel.text = @"Finding season episodes…";
    NSURL *url = [self urlFor:[seasonPath stringByAppendingString:@"/children"]];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url]; [request setValue:@"application/json" forHTTPHeaderField:@"Accept"];
    [NSURLConnection sendAsynchronousRequest:request queue:[NSOperationQueue mainQueue] completionHandler:^(NSURLResponse *response, NSData *data, NSError *error) {
        id json = error ? nil : [NSJSONSerialization JSONObjectWithData:data options:0 error:nil]; NSArray *episodes = [json[@"MediaContainer"][@"Metadata"] isKindOfClass:[NSArray class]] ? json[@"MediaContainer"][@"Metadata"] : nil;
        if (!episodes.count) { self.statusLabel.text = error.localizedDescription ?: @"Plex did not return season episodes."; return; }
        __block NSInteger started = 0;
        for (NSDictionary *episode in episodes) [[LPDownloadManager sharedManager] downloadMetadata:episode token:self.plexToken completion:^(NSString *message) { if ([message hasPrefix:@"Downloading"]) started++; self.statusLabel.text = [NSString stringWithFormat:@"Downloading %ld of %lu season episodes…", (long)started, (unsigned long)episodes.count]; }];
    }];
}

- (void)queueKeys:(NSArray *)keys success:(NSString *)message {
    self.statusLabel.text = @"Preparing download…";
    NSMutableURLRequest *queue = [NSMutableURLRequest requestWithURL:[self urlFor:@"/downloadQueue"]]; queue.HTTPMethod = @"POST"; [queue setValue:@"LegacyPlex-iOS9" forHTTPHeaderField:@"X-Plex-Client-Identifier"]; [queue setValue:@"application/json" forHTTPHeaderField:@"Accept"];
    [NSURLConnection sendAsynchronousRequest:queue queue:[NSOperationQueue mainQueue] completionHandler:^(NSURLResponse *response, NSData *data, NSError *error) {
        id json = error ? nil : [NSJSONSerialization JSONObjectWithData:data options:0 error:nil]; NSArray *queues = [json[@"MediaContainer"][@"DownloadQueue"] isKindOfClass:[NSArray class]] ? json[@"MediaContainer"][@"DownloadQueue"] : nil; NSNumber *queueID = queues.count ? queues[0][@"id"] : nil;
        if (!queueID) { self.statusLabel.text = error.localizedDescription ?: @"Plex could not create a download queue."; return; }
        NSString *path = [NSString stringWithFormat:@"/downloadQueue/%@/add?keys=%@&videoResolution=1024x576&videoBitrate=2000&videoQuality=60", queueID, [self safe:[keys componentsJoinedByString:@","]] ?: @""];
        NSMutableURLRequest *add = [NSMutableURLRequest requestWithURL:[self urlFor:path]]; add.HTTPMethod = @"POST"; [add setValue:@"LegacyPlex-iOS9" forHTTPHeaderField:@"X-Plex-Client-Identifier"]; [add setValue:@"application/json" forHTTPHeaderField:@"Accept"];
        [NSURLConnection sendAsynchronousRequest:add queue:[NSOperationQueue mainQueue] completionHandler:^(NSURLResponse *response, NSData *data, NSError *error) { self.statusLabel.text = error ? (error.localizedDescription ?: @"Plex could not queue this download.") : message; }];
    }];
}
- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }
@end
