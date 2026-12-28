#import "LPPlayerViewController.h"
#import "LPServerSettings.h"
#import "LPDownloadManager.h"
#import <AVFoundation/AVFoundation.h>

static void *LPPlayerStatusContext = &LPPlayerStatusContext;

@interface LPPlayerViewController ()

@property (nonatomic, copy) NSString *mediaPath;
@property (nonatomic, copy) NSString *plexToken;
@property (nonatomic, copy) NSString *sessionID;
@property (nonatomic, strong) AVPlayerItem *playerItem;
@property (nonatomic, strong) UIActivityIndicatorView *loadingSpinner;
@property (nonatomic, strong) UILabel *loadingLabel;
@property (nonatomic, strong) UIImageView *artworkView;
@property (nonatomic, assign) BOOL observingPlayerItem;
@property (nonatomic, strong) NSArray *mediaPaths;
@property (nonatomic, assign) NSUInteger currentIndex;

@end

@implementation LPPlayerViewController

- (id)initWithMediaPath:(NSString *)mediaPath
                  title:(NSString *)title
                  token:(NSString *)token {
    self = [super init];

    if (self) {
        self.mediaPath = mediaPath;
        self.plexToken = token;
        self.sessionID = [[NSUUID UUID] UUIDString];
        self.title = title ?: @"Now Playing";
    }

    return self;
}

- (id)initWithMediaPaths:(NSArray *)mediaPaths title:(NSString *)title token:(NSString *)token {
    NSString *firstPath = mediaPaths.count ? mediaPaths[0] : nil;
    self = [self initWithMediaPath:firstPath title:title token:token];
    if (self) { self.mediaPaths = mediaPaths; self.currentIndex = 0; }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];

    self.view.backgroundColor = [UIColor blackColor];
    self.showsPlaybackControls = YES;

    self.artworkView = [[UIImageView alloc] initWithFrame:self.contentOverlayView.bounds];
    self.artworkView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.artworkView.contentMode = UIViewContentModeScaleAspectFit;
    self.artworkView.backgroundColor = [UIColor blackColor];
    self.artworkView.hidden = YES;
    [self.contentOverlayView insertSubview:self.artworkView atIndex:0];

    self.loadingSpinner =
        [[UIActivityIndicatorView alloc]
         initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleWhiteLarge];
    self.loadingSpinner.center =
        CGPointMake(self.view.bounds.size.width / 2.0,
                    self.view.bounds.size.height / 2.0 - 20.0);
    self.loadingSpinner.autoresizingMask =
        UIViewAutoresizingFlexibleTopMargin |
        UIViewAutoresizingFlexibleBottomMargin |
        UIViewAutoresizingFlexibleLeftMargin |
        UIViewAutoresizingFlexibleRightMargin;
    [self.view addSubview:self.loadingSpinner];
    [self.loadingSpinner startAnimating];

    self.loadingLabel =
        [[UILabel alloc] initWithFrame:CGRectMake(20, 0,
                                                  self.view.bounds.size.width - 40,
                                                  30)];
    self.loadingLabel.center =
        CGPointMake(self.view.bounds.size.width / 2.0,
                    self.view.bounds.size.height / 2.0 + 28.0);
    self.loadingLabel.autoresizingMask =
        UIViewAutoresizingFlexibleTopMargin |
        UIViewAutoresizingFlexibleBottomMargin |
        UIViewAutoresizingFlexibleWidth;
    self.loadingLabel.textAlignment = NSTextAlignmentCenter;
    self.loadingLabel.textColor = [UIColor whiteColor];
    self.loadingLabel.font = [UIFont systemFontOfSize:15.0];
    self.loadingLabel.text = @"Preparing Plex stream…";
    [self.view addSubview:self.loadingLabel];

    [self loadMetadataAndStartPlayback];
}

- (NSString *)safeQueryValue:(NSString *)value {
    NSMutableCharacterSet *allowed =
        [[NSCharacterSet URLQueryAllowedCharacterSet] mutableCopy];

    [allowed removeCharactersInString:@"&=+?#"];

    return [value stringByAddingPercentEncodingWithAllowedCharacters:allowed];
}

- (NSURL *)metadataURL {
    NSString *safeToken = [self safeQueryValue:self.plexToken];

    NSString *separator =
        ([self.mediaPath rangeOfString:@"?"].location == NSNotFound)
        ? @"?"
        : @"&";

    NSString *urlString =
        [NSString stringWithFormat:
         @"http://%@%@%@X-Plex-Token=%@",
         [LPServerSettings address],
         self.mediaPath,
         separator,
         safeToken ?: @""];

    return [NSURL URLWithString:urlString];
}

- (void)loadMetadataAndStartPlayback {
    NSURL *offlineURL = [[LPDownloadManager sharedManager] localURLForMediaPath:self.mediaPath];
    if (offlineURL != nil) {
        [self startPlayerWithURLString:[offlineURL absoluteString] loadingMessage:@"Playing downloaded file…"];
        return;
    }
    if (self.mediaPath.length == 0 || self.plexToken.length == 0) {
        [self showPlaybackError:@"This item does not have a usable Plex stream."];
        return;
    }

    NSURL *url = [self metadataURL];

    if (url == nil) {
        [self showPlaybackError:@"Could not create the Plex metadata request."];
        return;
    }

    NSMutableURLRequest *request =
        [NSMutableURLRequest requestWithURL:url];
    request.timeoutInterval = 30.0;

    [request setValue:@"application/json" forHTTPHeaderField:@"Accept"];
    [request setValue:@"LegacyPlex" forHTTPHeaderField:@"X-Plex-Product"];
    [request setValue:@"LegacyPlex-iOS9"
   forHTTPHeaderField:@"X-Plex-Client-Identifier"];

    [NSURLConnection
     sendAsynchronousRequest:request
     queue:[NSOperationQueue mainQueue]
     completionHandler:
     ^(NSURLResponse *response, NSData *data, NSError *error) {
        if (error != nil) {
            [self showPlaybackError:error.localizedDescription];
            return;
        }

        NSError *jsonError = nil;

        id parsed =
            [NSJSONSerialization JSONObjectWithData:data
                                             options:0
                                               error:&jsonError];

        if (![parsed isKindOfClass:[NSDictionary class]]) {
            [self showPlaybackError:
             jsonError.localizedDescription ?: @"Plex returned invalid metadata."];
            return;
        }

        NSDictionary *container = ((NSDictionary *)parsed)[@"MediaContainer"];
        id metadataValue = container[@"Metadata"];
        NSDictionary *metadata = nil;

        if ([metadataValue isKindOfClass:[NSArray class]] &&
            [(NSArray *)metadataValue count] > 0) {
            id firstItem = [(NSArray *)metadataValue objectAtIndex:0];

            if ([firstItem isKindOfClass:[NSDictionary class]]) {
                metadata = firstItem;
            }
        } else if ([metadataValue isKindOfClass:[NSDictionary class]]) {
            metadata = metadataValue;
        }

        if (metadata == nil) {
            [self showPlaybackError:@"Plex did not return playable metadata."];
            return;
        }

        NSString *type = metadata[@"type"];

        if ([type isEqualToString:@"track"]) {
            NSString *artPath = metadata[@"thumb"];
            if (![artPath isKindOfClass:[NSString class]] || artPath.length == 0) {
                artPath = metadata[@"parentThumb"];
            }
            [self loadArtworkAtPath:artPath];
            [self startAudioPlayback];
        } else {
            [self startVideoPlayback];
        }
    }];
}

- (void)loadArtworkAtPath:(NSString *)artPath {
    if (![artPath isKindOfClass:[NSString class]] || artPath.length == 0) {
        return;
    }

    NSString *safePath = [self safeQueryValue:artPath];
    NSString *safeToken = [self safeQueryValue:self.plexToken];
    NSString *urlString = [NSString stringWithFormat:
                           @"http://%@/photo/:/transcode?width=768&height=768&minSize=1&upscale=1&url=%@&X-Plex-Token=%@",
                           [LPServerSettings address], safePath ?: @"", safeToken ?: @""];
    NSURL *url = [NSURL URLWithString:urlString];
    if (url == nil) return;

    [NSURLConnection sendAsynchronousRequest:[NSURLRequest requestWithURL:url]
                                       queue:[NSOperationQueue mainQueue]
                           completionHandler:^(NSURLResponse *response, NSData *data, NSError *error) {
        UIImage *image = (error == nil && data.length > 0) ? [UIImage imageWithData:data] : nil;
        if (image != nil) {
            self.artworkView.image = image;
            self.artworkView.hidden = NO;
        }
    }];
}

- (void)startVideoPlayback {
    NSString *safePath = [self safeQueryValue:self.mediaPath];
    NSString *safeToken = [self safeQueryValue:self.plexToken];
    NSString *safeSession = [self safeQueryValue:self.sessionID];

    NSString *capabilities =
        @"protocols=http-live-streaming;"
        @"videoDecoders=h264{profile:high&resolution:1024x576&level:41};"
        @"audioDecoders=aac";

    NSString *profileExtra =
        @"add-transcode-target("
        @"type=videoProfile&"
        @"context=streaming&"
        @"protocol=hls&"
        @"container=mpegts&"
        @"videoCodec=h264&"
        @"audioCodec=aac"
        @")";

    NSString *safeCapabilities = [self safeQueryValue:capabilities];
    NSString *safeProfileExtra = [self safeQueryValue:profileExtra];

    NSString *streamURLString =
        [NSString stringWithFormat:
         @"http://%@/video/:/transcode/universal/start.m3u8"
         @"?path=%@"
         @"&mediaIndex=0"
         @"&partIndex=0"
         @"&protocol=hls"
         @"&hasMDE=1"
         @"&directPlay=0"
         @"&directStream=0"
         @"&videoResolution=1024x576"
         @"&maxVideoBitrate=2000"
         @"&videoQuality=60"
         @"&mediaBufferSize=102400"
         @"&session=%@"
         @"&X-Plex-Token=%@"
         @"&X-Plex-Product=LegacyPlex"
         @"&X-Plex-Platform=iOS"
         @"&X-Plex-Platform-Version=9.3"
         @"&X-Plex-Device=iPad"
         @"&X-Plex-Device-Name=LegacyPlex"
         @"&X-Plex-Client-Identifier=LegacyPlex-iOS9"
         @"&X-Plex-Client-Capabilities=%@"
         @"&X-Plex-Client-Profile-Extra=%@",
         [LPServerSettings address],
         safePath ?: @"",
         safeSession ?: @"",
         safeToken ?: @"",
         safeCapabilities ?: @"",
         safeProfileExtra ?: @""];

    [self startPlayerWithURLString:streamURLString
                    loadingMessage:@"Transcoding video for iPad…"];
}

- (void)startAudioPlayback {
    NSError *audioError = nil;
    [[AVAudioSession sharedInstance] setCategory:AVAudioSessionCategoryPlayback error:&audioError];
    [[AVAudioSession sharedInstance] setActive:YES error:&audioError];
    if (audioError != nil) { [self showPlaybackError:audioError.localizedDescription]; return; }
    NSString *safePath = [self safeQueryValue:self.mediaPath];
    NSString *safeToken = [self safeQueryValue:self.plexToken];
    NSString *safeSession = [self safeQueryValue:self.sessionID];

    NSString *streamURLString =
        [NSString stringWithFormat:
         @"http://%@/music/:/transcode/universal/start.mp3"
         @"?path=%@"
         @"&mediaIndex=0"
         @"&partIndex=0"
         @"&protocol=http"
         @"&directPlay=0"
         @"&directStream=0"
         @"&musicBitrate=192"
         @"&audioBoost=100"
         @"&session=%@"
         @"&X-Plex-Token=%@"
         @"&X-Plex-Product=LegacyPlex"
         @"&X-Plex-Platform=iOS"
         @"&X-Plex-Device=iPad"
         @"&X-Plex-Device-Name=LegacyPlex"
         @"&X-Plex-Client-Identifier=LegacyPlex-iOS9",
         [LPServerSettings address],
         safePath ?: @"",
         safeSession ?: @"",
         safeToken ?: @""];

    [self startPlayerWithURLString:streamURLString
                    loadingMessage:@"Preparing audio stream…"];
}

- (void)startPlayerWithURLString:(NSString *)streamURLString
                  loadingMessage:(NSString *)loadingMessage {
    NSURL *streamURL = [NSURL URLWithString:streamURLString];

    if (streamURL == nil) {
        [self showPlaybackError:@"Could not create the Plex playback URL."];
        return;
    }

    self.loadingLabel.text = loadingMessage;

    self.playerItem = [AVPlayerItem playerItemWithURL:streamURL];

    [self.playerItem addObserver:self
                      forKeyPath:@"status"
                         options:NSKeyValueObservingOptionNew
                         context:LPPlayerStatusContext];
    self.observingPlayerItem = YES;

    [[NSNotificationCenter defaultCenter]
     addObserver:self
     selector:@selector(playerItemFailed:)
     name:AVPlayerItemFailedToPlayToEndTimeNotification
     object:self.playerItem];

    [[NSNotificationCenter defaultCenter]
     addObserver:self
     selector:@selector(playerItemFinished:)
     name:AVPlayerItemDidPlayToEndTimeNotification
     object:self.playerItem];

    self.player = [AVPlayer playerWithPlayerItem:self.playerItem];
    [self.player play];
}

- (void)playerItemFinished:(NSNotification *)notification {
    if (self.mediaPaths.count == 0 || self.currentIndex + 1 >= self.mediaPaths.count) return;
    if (self.observingPlayerItem) { [self.playerItem removeObserver:self forKeyPath:@"status" context:LPPlayerStatusContext]; self.observingPlayerItem = NO; }
    [[NSNotificationCenter defaultCenter] removeObserver:self name:AVPlayerItemFailedToPlayToEndTimeNotification object:self.playerItem];
    [[NSNotificationCenter defaultCenter] removeObserver:self name:AVPlayerItemDidPlayToEndTimeNotification object:self.playerItem];
    self.currentIndex++;
    self.mediaPath = self.mediaPaths[self.currentIndex];
    self.loadingSpinner.hidden = NO; [self.loadingSpinner startAnimating]; self.loadingLabel.hidden = NO; self.loadingLabel.text = [NSString stringWithFormat:@"Playing %lu of %lu…", (unsigned long)(self.currentIndex + 1), (unsigned long)self.mediaPaths.count];
    [self loadMetadataAndStartPlayback];
}

- (void)observeValueForKeyPath:(NSString *)keyPath
                      ofObject:(id)object
                        change:(NSDictionary *)change
                       context:(void *)context {
    if (context != LPPlayerStatusContext) {
        [super observeValueForKeyPath:keyPath
                             ofObject:object
                               change:change
                              context:context];
        return;
    }

    if (object != self.playerItem) {
        return;
    }

    if (self.playerItem.status == AVPlayerItemStatusReadyToPlay) {
        [self.loadingSpinner stopAnimating];
        self.loadingSpinner.hidden = YES;
        self.loadingLabel.hidden = YES;
        return;
    }

    if (self.playerItem.status == AVPlayerItemStatusFailed) {
        [self showPlaybackError:
         self.playerItem.error.localizedDescription ?: @"Plex could not start this stream."];
    }
}

- (void)playerItemFailed:(NSNotification *)notification {
    AVPlayerItem *item = notification.object;

    [self showPlaybackError:
     item.error.localizedDescription ?: @"Plex could not play this stream."];
}

- (void)showPlaybackError:(NSString *)message {
    [self.loadingSpinner stopAnimating];
    self.loadingSpinner.hidden = YES;
    self.loadingLabel.hidden = YES;

    UIAlertView *alert =
        [[UIAlertView alloc] initWithTitle:@"Playback Failed"
                                   message:message ?: @"Unknown playback error."
                                  delegate:nil
                         cancelButtonTitle:@"OK"
                         otherButtonTitles:nil];
    [alert show];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];

    if ([self isMovingFromParentViewController]) {
        [self.player pause];
    }
}

- (void)dealloc {
    if (self.observingPlayerItem) {
        [self.playerItem removeObserver:self
                             forKeyPath:@"status"
                                context:LPPlayerStatusContext];
    }

    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

@end
