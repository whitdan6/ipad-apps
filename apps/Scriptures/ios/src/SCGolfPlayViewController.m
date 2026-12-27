#import "SCGolfPlayViewController.h"
#import "SCLibrary.h"
#import "SCReaderViewController.h"

@interface SCGolfPlayViewController () <UITableViewDataSource, UITableViewDelegate, UISearchBarDelegate>
@property (nonatomic, assign) NSInteger players;
@property (nonatomic, assign) NSInteger holes;
@property (nonatomic, copy) NSString *scope;
@property (nonatomic, assign) BOOL hints;
@property (nonatomic, strong) NSArray *pool;
@property (nonatomic, strong) NSArray *books;
@property (nonatomic, strong) NSMutableArray *scores;
@property (nonatomic, assign) NSInteger holeIndex;
@property (nonatomic, assign) NSInteger playerIndex;
@property (nonatomic, assign) NSInteger holeStrokes;
@property (nonatomic, strong) NSDictionary *current;
@property (nonatomic, copy) NSString *verseText;
@property (nonatomic, copy) NSString *phase;
@property (nonatomic, copy) NSString *status;
@property (nonatomic, strong) NSArray *choices;
@property (nonatomic, strong) NSArray *filtered;
@property (nonatomic, strong) UILabel *headerLabel;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UITextView *verseView;
@property (nonatomic, strong) UISearchBar *searchBar;
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) UIButton *actionButton;
@end

@implementation SCGolfPlayViewController

- (instancetype)initWithPlayers:(NSInteger)players holes:(NSInteger)holes scope:(NSString *)scope hints:(BOOL)hints {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _players = MAX(1, players);
        _holes = holes == 18 ? 18 : 9;
        _scope = [scope copy] ?: @"all";
        _hints = hints;
        _scores = [NSMutableArray array];
        for (NSInteger i = 0; i < _players; i++) [_scores addObject:[NSMutableArray array]];
        _phase = @"book";
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    self.title = @"Scripture Golf";

    self.headerLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    self.headerLabel.font = [UIFont boldSystemFontOfSize:18];
    self.headerLabel.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:self.headerLabel];

    self.verseView = [[UITextView alloc] initWithFrame:CGRectZero];
    self.verseView.editable = NO;
    self.verseView.font = [UIFont systemFontOfSize:20];
    self.verseView.backgroundColor = [UIColor colorWithWhite:0.96 alpha:1.0];
    [self.view addSubview:self.verseView];

    self.statusLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    self.statusLabel.font = [UIFont systemFontOfSize:17];
    self.statusLabel.textAlignment = NSTextAlignmentCenter;
    self.statusLabel.numberOfLines = 2;
    [self.view addSubview:self.statusLabel];

    self.searchBar = [[UISearchBar alloc] initWithFrame:CGRectZero];
    self.searchBar.delegate = self;
    self.searchBar.placeholder = @"Find a book";
    [self.view addSubview:self.searchBar];

    self.tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    self.tableView.dataSource = self;
    self.tableView.delegate = self;
    self.tableView.rowHeight = 48;
    [self.view addSubview:self.tableView];

    self.actionButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.actionButton.titleLabel.font = [UIFont boldSystemFontOfSize:20];
    [self.actionButton addTarget:self action:@selector(actionTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.actionButton];

    [self loadPool];
    [self startHole];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGRect bounds = self.view.bounds;
    CGFloat width = bounds.size.width;
    CGFloat y = 8;
    self.headerLabel.frame = CGRectMake(12, y, width - 24, 24);
    y += 28;
    self.verseView.frame = CGRectMake(12, y, width - 24, 150);
    y += 156;
    self.statusLabel.frame = CGRectMake(12, y, width - 24, 44);
    y += 46;
    BOOL showSearch = [self.phase isEqualToString:@"book"];
    self.searchBar.hidden = !showSearch;
    self.searchBar.frame = CGRectMake(0, y, width, showSearch ? 44 : 0);
    if (showSearch) y += 44;
    CGFloat buttonHeight = [self.phase isEqualToString:@"done"] || [self.phase isEqualToString:@"scored"] ? 48 : 0;
    self.actionButton.hidden = buttonHeight == 0;
    self.actionButton.frame = CGRectMake(12, bounds.size.height - buttonHeight - 8, width - 24, buttonHeight);
    self.tableView.frame = CGRectMake(0, y, width, bounds.size.height - y - buttonHeight - 8);
}

- (void)loadPool {
    NSString *path = [[[SCLibrary sharedLibrary] contentRoot] stringByAppendingPathComponent:@"golf-index.json"];
    NSData *data = [NSData dataWithContentsOfFile:path];
    NSArray *all = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
    if (![all isKindOfClass:[NSArray class]]) all = @[];
    NSMutableArray *pool = [NSMutableArray array];
    NSMutableArray *books = [NSMutableArray array];
    NSMutableSet *seen = [NSMutableSet set];
    for (NSDictionary *item in all) {
        if (![self.scope isEqualToString:@"all"] && ![item[@"volume"] isEqualToString:self.scope]) continue;
        [pool addObject:item];
        NSString *book = item[@"book"];
        if (book.length && ![seen containsObject:book]) {
            [seen addObject:book];
            [books addObject:book];
        }
    }
    self.pool = pool;
    self.books = books;
}

- (NSString *)plainVerseFromHTML:(NSString *)html verse:(NSInteger)verse {
    NSString *needle = [NSString stringWithFormat:@"id=\"p%ld\"", (long)verse];
    NSRange idRange = [html rangeOfString:needle];
    if (idRange.location == NSNotFound) return @"";
    NSRange start = [html rangeOfString:@">" options:0 range:NSMakeRange(idRange.location, html.length - idRange.location)];
    if (start.location == NSNotFound) return @"";
    NSRange end = [html rangeOfString:@"</p>" options:0 range:NSMakeRange(start.location, html.length - start.location)];
    if (end.location == NSNotFound) return @"";
    NSString *fragment = [html substringWithRange:NSMakeRange(start.location + 1, end.location - start.location - 1)];
    NSRegularExpression *notes = [NSRegularExpression regularExpressionWithPattern:@"<sup class=\"marker\">.*?</sup>" options:0 error:nil];
    fragment = [notes stringByReplacingMatchesInString:fragment options:0 range:NSMakeRange(0, fragment.length) withTemplate:@""];
    NSRegularExpression *tags = [NSRegularExpression regularExpressionWithPattern:@"<[^>]+>" options:0 error:nil];
    NSString *text = [tags stringByReplacingMatchesInString:fragment options:0 range:NSMakeRange(0, fragment.length) withTemplate:@""];
    text = [text stringByReplacingOccurrencesOfString:@"&amp;" withString:@"&"];
    text = [text stringByReplacingOccurrencesOfString:@"&lt;" withString:@"<"];
    text = [text stringByReplacingOccurrencesOfString:@"&gt;" withString:@">"];
    text = [text stringByReplacingOccurrencesOfString:@"&quot;" withString:@"\""];
    text = [text stringByReplacingOccurrencesOfString:@"&#160;" withString:@" "];
    text = [text stringByReplacingOccurrencesOfString:@"&nbsp;" withString:@" "];
    NSRegularExpression *lead = [NSRegularExpression regularExpressionWithPattern:@"^\\s*\\d+\\s*" options:0 error:nil];
    text = [lead stringByReplacingMatchesInString:text options:0 range:NSMakeRange(0, text.length) withTemplate:@""];
    return [text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
}

- (void)startHole {
    if (self.pool.count == 0) {
        self.phase = @"scored";
        self.verseText = @"No verses are available for this set.";
        self.status = @"";
        self.choices = @[];
        [self refresh];
        return;
    }
    NSUInteger pick = arc4random_uniform((uint32_t)self.pool.count);
    self.current = self.pool[pick];
    NSString *path = [[SCLibrary sharedLibrary] pathForFile:self.current[@"file"]];
    NSString *html = [NSString stringWithContentsOfFile:path encoding:NSUTF8StringEncoding error:nil] ?: @"";
    self.verseText = [self plainVerseFromHTML:html verse:[self.current[@"verse"] integerValue]];
    self.playerIndex = 0;
    [self beginTurn];
}

- (void)beginTurn {
    self.holeStrokes = 0;
    self.phase = @"book";
    self.searchBar.text = @"";
    self.status = @"Which book is this verse from?";
    self.choices = self.books;
    self.filtered = self.books;
    [self refresh];
}

- (NSInteger)totalForPlayer:(NSInteger)player {
    NSInteger total = 0;
    for (NSNumber *score in self.scores[player]) total += score.integerValue;
    return total;
}

- (void)refresh {
    if ([self.phase isEqualToString:@"scored"]) {
        self.headerLabel.text = @"Round over";
        NSMutableString *board = [NSMutableString string];
        NSInteger best = NSIntegerMax;
        for (NSInteger i = 0; i < self.players; i++) best = MIN(best, [self totalForPlayer:i]);
        for (NSInteger i = 0; i < self.players; i++) {
            NSInteger total = [self totalForPlayer:i];
            [board appendFormat:@"Player %ld: %ld%@\n", (long)i + 1, (long)total, total == best ? @"  winner" : @""];
        }
        self.verseView.text = board;
        self.statusLabel.text = @"Lowest score wins.";
        [self.actionButton setTitle:@"Play again" forState:UIControlStateNormal];
    } else {
        self.headerLabel.text = [NSString stringWithFormat:@"Hole %ld of %ld   Player %ld   Strokes %ld",
                                 (long)self.holeIndex + 1, (long)self.holes, (long)self.playerIndex + 1, (long)self.holeStrokes];
        self.verseView.text = self.verseText;
        self.statusLabel.text = self.status;
        if ([self.phase isEqualToString:@"done"]) {
            [self.actionButton setTitle:(self.playerIndex + 1 < self.players || self.holeIndex + 1 < self.holes) ? @"Next" : @"See score" forState:UIControlStateNormal];
        }
    }
    [self.tableView reloadData];
    [self.view setNeedsLayout];
}

- (void)finishTurn {
    [self.scores[self.playerIndex] addObject:@(self.holeStrokes)];
    self.phase = @"done";
    self.choices = @[];
    self.filtered = @[];
    NSString *reference = [NSString stringWithFormat:@"%@ %ld:%ld", self.current[@"book"], (long)[self.current[@"chapter"] integerValue], (long)[self.current[@"verse"] integerValue]];
    self.status = [NSString stringWithFormat:@"%@\n%ld strokes", reference, (long)self.holeStrokes];
    [self refresh];
}

- (void)actionTapped {
    if ([self.phase isEqualToString:@"scored"]) {
        [self.navigationController popViewControllerAnimated:YES];
        return;
    }
    if (self.playerIndex + 1 < self.players) {
        self.playerIndex += 1;
        [self beginTurn];
        return;
    }
    self.holeIndex += 1;
    if (self.holeIndex >= self.holes) {
        self.phase = @"scored";
        [self refresh];
        return;
    }
    [self startHole];
}

- (void)chooseBook:(NSString *)book {
    self.holeStrokes += 1;
    if (![book isEqualToString:self.current[@"book"]]) {
        self.status = [NSString stringWithFormat:@"Not %@. Try another book.", book];
        [self refresh];
        return;
    }
    NSInteger chapters = [self.current[@"chapters"] integerValue];
    if (chapters <= 1) {
        [self finishTurn];
        return;
    }
    self.phase = @"chapter";
    NSMutableArray *choices = [NSMutableArray array];
    for (NSInteger i = 1; i <= chapters; i++) [choices addObject:[NSString stringWithFormat:@"%ld", (long)i]];
    self.choices = choices;
    self.filtered = choices;
    self.status = @"Correct book. Which chapter?";
    [self refresh];
}

- (void)chooseChapter:(NSInteger)chapter {
    self.holeStrokes += 1;
    NSInteger answer = [self.current[@"chapter"] integerValue];
    if (chapter == answer) {
        [self finishTurn];
        return;
    }
    if (self.hints) {
        self.status = chapter < answer ? @"Higher. Try another chapter." : @"Lower. Try another chapter.";
    } else {
        self.status = @"Not that chapter. Try again.";
    }
    [self refresh];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if ([self.phase isEqualToString:@"done"]) return 1;
    if ([self.phase isEqualToString:@"scored"]) return 0;
    return self.filtered.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"choice"];
    if (!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"choice"];
    cell.textLabel.font = [UIFont systemFontOfSize:20];
    if ([self.phase isEqualToString:@"done"]) {
        cell.textLabel.text = @"Read this chapter";
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        return cell;
    }
    NSString *choice = self.filtered[indexPath.row];
    cell.textLabel.text = [self.phase isEqualToString:@"chapter"] ? [NSString stringWithFormat:@"Chapter %@", choice] : choice;
    cell.accessoryType = UITableViewCellAccessoryNone;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if ([self.phase isEqualToString:@"done"]) {
        NSDictionary *place = @{
            @"volume": self.current[@"volume"] ?: @"",
            @"title": self.current[@"title"] ?: @"Read",
            @"file": self.current[@"file"] ?: @"",
            @"kind": @"scripture"
        };
        SCReaderViewController *reader = [[SCReaderViewController alloc] initWithPlace:place];
        [self.navigationController pushViewController:reader animated:YES];
        return;
    }
    NSString *choice = self.filtered[indexPath.row];
    if ([self.phase isEqualToString:@"book"]) [self chooseBook:choice];
    else if ([self.phase isEqualToString:@"chapter"]) [self chooseChapter:choice.integerValue];
}

- (void)searchBar:(UISearchBar *)searchBar textDidChange:(NSString *)searchText {
    NSString *query = [[searchText ?: @"" stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]] lowercaseString];
    if (query.length == 0) {
        self.filtered = self.choices;
    } else {
        NSMutableArray *hits = [NSMutableArray array];
        for (NSString *choice in self.choices) {
            if ([[choice lowercaseString] rangeOfString:query].location != NSNotFound) [hits addObject:choice];
        }
        self.filtered = hits;
    }
    [self.tableView reloadData];
}

- (void)searchBarSearchButtonClicked:(UISearchBar *)searchBar {
    [searchBar resignFirstResponder];
}

- (BOOL)shouldAutorotate {
    return YES;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskAll;
}

@end
