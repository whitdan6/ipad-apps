#import "SCReaderViewController.h"
#import "SCLibrary.h"

@interface SCReaderViewController () <UIWebViewDelegate>
@property (nonatomic, strong) NSDictionary *place;
@property (nonatomic, strong) UIWebView *webView;
@property (nonatomic, strong) NSArray *siblings;
@property (nonatomic, assign) NSInteger siblingIndex;
@property (nonatomic, assign) NSInteger fontSize;
@end

@implementation SCReaderViewController

- (instancetype)initWithPlace:(NSDictionary *)place {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _place = place;
        _fontSize = 20;
        _siblingIndex = NSNotFound;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    self.title = self.place[@"title"] ?: @"Read";

    self.webView = [[UIWebView alloc] initWithFrame:self.view.bounds];
    self.webView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.webView.delegate = self;
    self.webView.scalesPageToFit = YES;
    self.webView.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:self.webView];

    UIBarButtonItem *smaller = [[UIBarButtonItem alloc] initWithTitle:@"A-" style:UIBarButtonItemStylePlain target:self action:@selector(smallerFont)];
    UIBarButtonItem *larger = [[UIBarButtonItem alloc] initWithTitle:@"A+" style:UIBarButtonItemStylePlain target:self action:@selector(largerFont)];
    UIBarButtonItem *mark = [[UIBarButtonItem alloc] initWithTitle:@"Save" style:UIBarButtonItemStylePlain target:self action:@selector(toggleSave)];
    self.navigationItem.rightBarButtonItems = @[mark, larger, smaller];

    [self buildSiblings];
    [self showToolbar];
    [self loadCurrent];
}

- (void)buildSiblings {
    NSString *volumeId = self.place[@"volume"];
    NSDictionary *volume = [[SCLibrary sharedLibrary] volumeWithId:volumeId];
    NSMutableArray *items = [NSMutableArray array];
    if ([volume[@"kind"] isEqualToString:@"music"]) {
        for (NSDictionary *song in volume[@"songs"]) {
            [items addObject:@{
                @"volume": volumeId ?: @"",
                @"title": song[@"title"] ?: @"",
                @"file": song[@"file"] ?: @"",
                @"kind": @"music"
            }];
        }
    } else {
        for (NSDictionary *book in volume[@"books"]) {
            for (NSDictionary *chapter in book[@"chapters"]) {
                [items addObject:@{
                    @"volume": volumeId ?: @"",
                    @"title": chapter[@"title"] ?: @"",
                    @"file": chapter[@"file"] ?: @"",
                    @"kind": @"scripture"
                }];
            }
        }
    }
    self.siblings = items;
    NSString *file = self.place[@"file"];
    for (NSInteger i = 0; i < (NSInteger)items.count; i++) {
        if ([items[i][@"file"] isEqualToString:file]) {
            self.siblingIndex = i;
            break;
        }
    }
}

- (void)showToolbar {
    self.navigationController.toolbarHidden = NO;
    UIBarButtonItem *prev = [[UIBarButtonItem alloc] initWithTitle:@"Previous" style:UIBarButtonItemStylePlain target:self action:@selector(goPrevious)];
    UIBarButtonItem *flex = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:nil action:nil];
    UIBarButtonItem *next = [[UIBarButtonItem alloc] initWithTitle:@"Next" style:UIBarButtonItemStylePlain target:self action:@selector(goNext)];
    self.toolbarItems = @[prev, flex, next];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    self.navigationController.toolbarHidden = YES;
}

- (void)loadCurrent {
    NSString *path = [[SCLibrary sharedLibrary] pathForFile:self.place[@"file"]];
    if (path.length == 0 || ![[NSFileManager defaultManager] fileExistsAtPath:path]) {
        self.title = @"Missing";
        return;
    }
    self.title = self.place[@"title"] ?: @"Read";
    NSURL *url = [NSURL fileURLWithPath:path];
    [self.webView loadRequest:[NSURLRequest requestWithURL:url]];
    [[SCLibrary sharedLibrary] rememberPlace:self.place];
    [self refreshSaveTitle];
}

- (void)refreshSaveTitle {
    BOOL saved = [[SCLibrary sharedLibrary] isBookmarked:self.place];
    UIBarButtonItem *mark = self.navigationItem.rightBarButtonItems.firstObject;
    mark.title = saved ? @"Saved" : @"Save";
}

- (void)toggleSave {
    [[SCLibrary sharedLibrary] toggleBookmark:self.place];
    [self refreshSaveTitle];
}

- (void)applyFont {
    if ([self.place[@"kind"] isEqualToString:@"music"]) return;
    NSString *js = [NSString stringWithFormat:@"document.body.style.fontSize='%ldpx';", (long)self.fontSize];
    [self.webView stringByEvaluatingJavaScriptFromString:js];
}

- (void)smallerFont {
    if (self.fontSize > 14) self.fontSize -= 2;
    [self applyFont];
}

- (void)largerFont {
    if (self.fontSize < 34) self.fontSize += 2;
    [self applyFont];
}

- (void)goPrevious {
    if (self.siblingIndex == NSNotFound || self.siblingIndex <= 0) return;
    self.siblingIndex -= 1;
    self.place = self.siblings[self.siblingIndex];
    [self loadCurrent];
}

- (void)goNext {
    if (self.siblingIndex == NSNotFound || self.siblingIndex + 1 >= (NSInteger)self.siblings.count) return;
    self.siblingIndex += 1;
    self.place = self.siblings[self.siblingIndex];
    [self loadCurrent];
}

- (void)webViewDidFinishLoad:(UIWebView *)webView {
    [self applyFont];
}

- (BOOL)webView:(UIWebView *)webView shouldStartLoadWithRequest:(NSURLRequest *)request navigationType:(UIWebViewNavigationType)navigationType {
    if (navigationType != UIWebViewNavigationTypeLinkClicked) return YES;
    NSURL *url = request.URL;
    if (!url.isFileURL) return NO;
    NSString *path = url.path;
    NSString *root = [[SCLibrary sharedLibrary] contentRoot];
    if (![path hasPrefix:root]) return NO;
    NSString *relative = [path substringFromIndex:root.length];
    if ([relative hasPrefix:@"/"]) relative = [relative substringFromIndex:1];
    if ([relative hasSuffix:@".xhtml"] || [relative hasSuffix:@".html"]) {
        NSString *title = [[relative lastPathComponent] stringByDeletingPathExtension];
        for (NSDictionary *item in self.siblings) {
            if ([item[@"file"] isEqualToString:relative]) {
                title = item[@"title"];
                break;
            }
        }
        NSDictionary *found = [[SCLibrary sharedLibrary] placeForFile:relative];
        self.place = found ?: @{
            @"volume": self.place[@"volume"] ?: @"",
            @"title": title ?: @"Read",
            @"file": relative,
            @"kind": self.place[@"kind"] ?: @"scripture"
        };
        [self buildSiblings];
        [self loadCurrent];
        return NO;
    }
    return YES;
}

- (BOOL)shouldAutorotate {
    return YES;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskAll;
}

@end
