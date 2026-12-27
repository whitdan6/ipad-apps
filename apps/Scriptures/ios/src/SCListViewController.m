#import "SCListViewController.h"
#import "SCReaderViewController.h"
#import "SCLibrary.h"

@interface SCListViewController () <UISearchBarDelegate>
@property (nonatomic, strong) NSDictionary *volume;
@property (nonatomic, strong) NSDictionary *book;
@property (nonatomic, copy) NSString *volumeId;
@property (nonatomic, assign) BOOL bookmarksMode;
@property (nonatomic, strong) NSArray *rows;
@property (nonatomic, strong) NSArray *filtered;
@property (nonatomic, strong) UISearchBar *searchBar;
@end

@implementation SCListViewController

- (instancetype)initWithVolume:(NSDictionary *)volume {
    self = [super initWithStyle:UITableViewStylePlain];
    if (self) {
        _volume = volume;
        _volumeId = volume[@"id"];
    }
    return self;
}

- (instancetype)initWithBook:(NSDictionary *)book volumeId:(NSString *)volumeId {
    self = [super initWithStyle:UITableViewStylePlain];
    if (self) {
        _book = book;
        _volumeId = [volumeId copy];
    }
    return self;
}

- (instancetype)initWithBookmarks:(BOOL)bookmarks {
    self = [super initWithStyle:UITableViewStylePlain];
    if (self) {
        _bookmarksMode = bookmarks;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    if (self.bookmarksMode) self.title = @"Saved";
    else if (self.book) self.title = self.book[@"title"];
    else self.title = self.volume[@"title"];

    self.searchBar = [[UISearchBar alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 44)];
    self.searchBar.delegate = self;
    self.searchBar.placeholder = @"Search";
    self.tableView.tableHeaderView = self.searchBar;
    self.tableView.rowHeight = 52;
    [self reloadRows];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    if (self.bookmarksMode) [self reloadRows];
}

- (void)reloadRows {
    NSMutableArray *rows = [NSMutableArray array];
    if (self.bookmarksMode) {
        for (NSDictionary *place in [[SCLibrary sharedLibrary] bookmarks]) {
            [rows addObject:place];
        }
    } else if (self.book) {
        for (NSDictionary *chapter in self.book[@"chapters"]) {
            [rows addObject:@{
                @"title": chapter[@"title"] ?: @"",
                @"file": chapter[@"file"] ?: @"",
                @"volume": self.volumeId ?: @"",
                @"kind": @"scripture"
            }];
        }
    } else if ([self.volume[@"kind"] isEqualToString:@"music"]) {
        for (NSDictionary *song in self.volume[@"songs"]) {
            [rows addObject:@{
                @"title": song[@"title"] ?: @"",
                @"file": song[@"file"] ?: @"",
                @"volume": self.volumeId ?: @"",
                @"kind": @"music"
            }];
        }
    } else {
        for (NSDictionary *book in self.volume[@"books"]) {
            [rows addObject:book];
        }
    }
    self.rows = rows;
    [self applyFilter:self.searchBar.text];
}

- (NSArray *)entryRows {
    NSMutableArray *rows = [NSMutableArray array];
    for (NSDictionary *book in self.volume[@"books"]) {
        for (NSDictionary *chapter in book[@"chapters"]) {
            [rows addObject:@{
                @"title": chapter[@"title"] ?: @"",
                @"file": chapter[@"file"] ?: @"",
                @"volume": self.volumeId ?: @"",
                @"kind": self.volume[@"kind"] ?: @"scripture"
            }];
        }
    }
    return rows;
}

- (void)applyFilter:(NSString *)text {
    NSString *query = [[text ?: @"" stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]] lowercaseString];
    NSArray *source = self.rows;
    if (query.length > 0 && !self.book && !self.bookmarksMode && ![self.volume[@"kind"] isEqualToString:@"music"]) {
        source = [self entryRows];
    }
    if (query.length == 0) {
        self.filtered = source;
    } else {
        NSMutableArray *hits = [NSMutableArray array];
        for (NSDictionary *row in source) {
            NSString *title = [row[@"title"] lowercaseString] ?: @"";
            if ([title rangeOfString:query].location != NSNotFound) [hits addObject:row];
        }
        self.filtered = hits;
    }
    [self.tableView reloadData];
}

- (void)searchBar:(UISearchBar *)searchBar textDidChange:(NSString *)searchText {
    [self applyFilter:searchText];
}

- (void)searchBarSearchButtonClicked:(UISearchBar *)searchBar {
    [searchBar resignFirstResponder];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.filtered.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"row"];
    if (!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"row"];
    NSDictionary *row = self.filtered[indexPath.row];
    cell.textLabel.text = row[@"title"];
    cell.textLabel.font = [UIFont systemFontOfSize:20];
    cell.textLabel.numberOfLines = 2;
    BOOL opensBook = (!self.book && !self.bookmarksMode && ![self.volume[@"kind"] isEqualToString:@"music"] && row[@"file"] == nil);
    cell.accessoryType = opensBook ? UITableViewCellAccessoryDisclosureIndicator : UITableViewCellAccessoryNone;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    NSDictionary *row = self.filtered[indexPath.row];
    if (!self.book && !self.bookmarksMode && ![self.volume[@"kind"] isEqualToString:@"music"] && row[@"file"] == nil) {
        SCListViewController *next = [[SCListViewController alloc] initWithBook:row volumeId:self.volumeId];
        [self.navigationController pushViewController:next animated:YES];
        return;
    }
    SCReaderViewController *reader = [[SCReaderViewController alloc] initWithPlace:row];
    [self.navigationController pushViewController:reader animated:YES];
}

- (BOOL)shouldAutorotate {
    return YES;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskAll;
}

@end
