#import "WPAppViewController.h"
#import "WPStore.h"
#import "WPSpeech.h"
#import "TimeLimitManager.h"
#import "WPParentTimeSettingsViewController.h"
#include <stdlib.h>
#include <math.h>

static const CGFloat kBarH = 36.0;

typedef NS_ENUM(NSInteger, WPScreen) {
    WPScreenHome = 0,
    WPScreenList,
    WPScreenLesson,
    WPScreenPractice
};

@interface WPAppViewController ()
@property (nonatomic, strong) UIView *topBar;
@property (nonatomic, strong) UILabel *timeBadge;
@property (nonatomic, strong) UIButton *parentBtn;
@property (nonatomic, strong) UIView *lockOverlay;
@property (nonatomic, strong) UIView *stage;
@property (nonatomic, assign) WPScreen screen;
@property (nonatomic, copy) NSString *listKind;
@property (nonatomic, strong) WPLesson *lesson;
@property (nonatomic, strong) NSArray *practiceQueue;
@property (nonatomic, assign) NSInteger practiceIndex;
@property (nonatomic, assign) NSInteger practiceScore;
@property (nonatomic, strong) NSArray *practiceChoices;
@property (nonatomic, copy) NSString *practiceAnswer;
@property (nonatomic, copy) NSString *practicePrompt;
@property (nonatomic, strong) NSArray *practiceClips;
@property (nonatomic, assign) BOOL practiceLocked;
@property (nonatomic, assign) CGSize laidSize;
@property (nonatomic, assign) BOOL silentRebuild;
@end

@implementation WPAppViewController

- (UIColor *)cream { return [UIColor colorWithRed:0.97 green:0.94 blue:0.86 alpha:1]; }
- (UIColor *)ink { return [UIColor colorWithRed:0.18 green:0.20 blue:0.24 alpha:1]; }
- (UIColor *)teal { return [UIColor colorWithRed:0.12 green:0.42 blue:0.44 alpha:1]; }
- (UIColor *)coral { return [UIColor colorWithRed:0.82 green:0.36 blue:0.32 alpha:1]; }

- (void)loadView {
    CGSize screen = [[UIScreen mainScreen] bounds].size;
    UIView *root = [[UIView alloc] initWithFrame:CGRectMake(0, 0, screen.width, screen.height)];
    root.backgroundColor = [self cream];
    root.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;

    self.topBar = [[UIView alloc] initWithFrame:CGRectMake(0, 0, screen.width, kBarH)];
    self.topBar.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.topBar.backgroundColor = [self teal];
    [root addSubview:self.topBar];

    self.timeBadge = [[UILabel alloc] initWithFrame:CGRectMake(10, 5, 120, 26)];
    self.timeBadge.backgroundColor = [UIColor colorWithRed:0.10 green:0.52 blue:0.34 alpha:1];
    self.timeBadge.textColor = [UIColor whiteColor];
    self.timeBadge.font = [UIFont boldSystemFontOfSize:13];
    self.timeBadge.textAlignment = NSTextAlignmentCenter;
    self.timeBadge.layer.cornerRadius = 13;
    self.timeBadge.layer.masksToBounds = YES;
    [self.topBar addSubview:self.timeBadge];

    self.parentBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    self.parentBtn.frame = CGRectMake(screen.width - 102, 5, 92, 26);
    self.parentBtn.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    self.parentBtn.backgroundColor = [UIColor colorWithWhite:1 alpha:0.18];
    [self.parentBtn setTitle:@"Parent" forState:UIControlStateNormal];
    [self.parentBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.parentBtn.titleLabel.font = [UIFont boldSystemFontOfSize:13];
    self.parentBtn.layer.cornerRadius = 13;
    [self.parentBtn addTarget:self action:@selector(parentTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.topBar addSubview:self.parentBtn];

    self.stage = [[UIView alloc] initWithFrame:CGRectMake(0, kBarH, screen.width, screen.height - kBarH)];
    self.stage.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.stage.backgroundColor = [self cream];
    [root addSubview:self.stage];

    self.lockOverlay = [[UIView alloc] initWithFrame:root.bounds];
    self.lockOverlay.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.lockOverlay.backgroundColor = [UIColor colorWithRed:0.10 green:0.16 blue:0.18 alpha:0.96];
    self.lockOverlay.hidden = YES;
    UILabel *lockMsg = [[UILabel alloc] initWithFrame:CGRectZero];
    lockMsg.tag = 77;
    lockMsg.text = @"Time is up for today.\nAsk a parent to add time.";
    lockMsg.numberOfLines = 2;
    lockMsg.textAlignment = NSTextAlignmentCenter;
    lockMsg.textColor = [UIColor whiteColor];
    lockMsg.font = [UIFont boldSystemFontOfSize:24];
    [self.lockOverlay addSubview:lockMsg];
    UIButton *unlock = [UIButton buttonWithType:UIButtonTypeSystem];
    unlock.tag = 78;
    unlock.backgroundColor = [UIColor colorWithRed:0.20 green:0.55 blue:0.38 alpha:1];
    [unlock setTitle:@"Parent Unlock" forState:UIControlStateNormal];
    [unlock setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    unlock.titleLabel.font = [UIFont boldSystemFontOfSize:20];
    unlock.layer.cornerRadius = 12;
    [unlock addTarget:self action:@selector(parentTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.lockOverlay addSubview:unlock];
    [root addSubview:self.lockOverlay];

    self.view = root;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(updateTimeUI) name:TimeLimitDidUpdateNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(updateTimeUI) name:TimeLimitDidExpireNotification object:nil];
    [self showHome];
    [self updateTimeUI];
    [[TimeLimitManager sharedManager] startTicking];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGSize sz = self.view.bounds.size;
    self.topBar.frame = CGRectMake(0, 0, sz.width, kBarH);
    self.parentBtn.frame = CGRectMake(sz.width - 102, 5, 92, 26);
    self.stage.frame = CGRectMake(0, kBarH, sz.width, sz.height - kBarH);
    self.lockOverlay.frame = self.view.bounds;
    UILabel *lockMsg = (UILabel *)[self.lockOverlay viewWithTag:77];
    UIButton *unlock = (UIButton *)[self.lockOverlay viewWithTag:78];
    lockMsg.frame = CGRectMake(30, sz.height * 0.38, sz.width - 60, 80);
    unlock.frame = CGRectMake((sz.width - 240) * 0.5, sz.height * 0.38 + 100, 240, 56);
    if (sz.width < 2 || sz.height < 2) return;
    if (fabs(sz.width - self.laidSize.width) < 0.5 && fabs(sz.height - self.laidSize.height) < 0.5) return;
    self.laidSize = sz;
    self.silentRebuild = YES;
    [self rebuildStage];
    self.silentRebuild = NO;
}

- (BOOL)prefersStatusBarHidden { return YES; }

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskAll;
}

- (void)clearStage {
    if (!self.silentRebuild) [[WPSpeech shared] stop];
    for (UIView *v in [self.stage.subviews copy]) [v removeFromSuperview];
}

- (UIButton *)bigButton:(NSString *)title color:(UIColor *)color frame:(CGRect)frame action:(SEL)action {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
    b.frame = frame;
    b.backgroundColor = color;
    [b setTitle:title forState:UIControlStateNormal];
    [b setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    b.titleLabel.font = [UIFont boldSystemFontOfSize:22];
    b.titleLabel.numberOfLines = 2;
    b.titleLabel.textAlignment = NSTextAlignmentCenter;
    b.layer.cornerRadius = 14;
    [b addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    return b;
}

- (UILabel *)label:(NSString *)text frame:(CGRect)frame size:(CGFloat)size bold:(BOOL)bold {
    UILabel *l = [[UILabel alloc] initWithFrame:frame];
    l.text = text;
    l.textColor = [self ink];
    l.font = bold ? [UIFont boldSystemFontOfSize:size] : [UIFont systemFontOfSize:size];
    l.numberOfLines = 0;
    return l;
}

- (void)rebuildStage {
    if (self.screen == WPScreenHome) [self showHome];
    else if (self.screen == WPScreenList) [self showList];
    else if (self.screen == WPScreenLesson) [self showLesson];
    else [self showPractice];
}

- (void)showHome {
    self.screen = WPScreenHome;
    [self clearStage];
    CGFloat w = self.stage.bounds.size.width;
    CGFloat h = self.stage.bounds.size.height;
    if (![[WPStore shared] contentReady]) {
        UILabel *missing = [self label:@"Word Pictures content is missing.\nReinstall the app." frame:CGRectMake(30, 80, w - 60, 80) size:22 bold:YES];
        missing.textAlignment = NSTextAlignmentCenter;
        [self.stage addSubview:missing];
        return;
    }

    UILabel *title = [self label:@"Word Pictures" frame:CGRectMake(24, 18, w - 48, 40) size:32 bold:YES];
    title.textAlignment = NSTextAlignmentCenter;
    [self.stage addSubview:title];

    UILabel *sub = [self label:@"Learn prefixes, suffixes, and root words with a picture and a short story." frame:CGRectMake(36, 60, w - 72, 52) size:18 bold:NO];
    sub.textAlignment = NSTextAlignmentCenter;
    [self.stage addSubview:sub];

    NSInteger learned = [[WPStore shared] learnedCount];
    NSInteger total = (NSInteger)[[WPStore shared] allLessons].count;
    UILabel *prog = [self label:[NSString stringWithFormat:@"Learned %ld of %ld", (long)learned, (long)total] frame:CGRectMake(24, 112, w - 48, 24) size:16 bold:YES];
    prog.textAlignment = NSTextAlignmentCenter;
    [self.stage addSubview:prog];

    CGFloat bw = MIN(420, w - 48);
    CGFloat x = (w - bw) * 0.5;
    CGFloat y = 150;
    CGFloat bh = MIN(72, (h - y - 90) / 5.0);
    if (bh < 52) bh = 52;
    [self.stage addSubview:[self bigButton:@"Prefixes" color:[self teal] frame:CGRectMake(x, y, bw, bh) action:@selector(openPrefixes)]];
    y += bh + 12;
    [self.stage addSubview:[self bigButton:@"Suffixes" color:[UIColor colorWithRed:0.28 green:0.46 blue:0.70 alpha:1] frame:CGRectMake(x, y, bw, bh) action:@selector(openSuffixes)]];
    y += bh + 12;
    [self.stage addSubview:[self bigButton:@"Root Words" color:[UIColor colorWithRed:0.55 green:0.38 blue:0.22 alpha:1] frame:CGRectMake(x, y, bw, bh) action:@selector(openRoots)]];
    y += bh + 12;
    [self.stage addSubview:[self bigButton:@"Practice Mix" color:[self coral] frame:CGRectMake(x, y, bw, bh) action:@selector(openMix)]];
    y += bh + 12;
    UIButton *hear = [self bigButton:@"Hear Welcome" color:[UIColor colorWithRed:0.40 green:0.40 blue:0.46 alpha:1] frame:CGRectMake(x, y, bw, 44) action:@selector(hearWelcome)];
    hear.titleLabel.font = [UIFont boldSystemFontOfSize:18];
    [self.stage addSubview:hear];
}

- (void)hearWelcome {
    [[WPSpeech shared] playClip:@"ui-welcome"];
}

- (void)openPrefixes {
    self.listKind = @"prefix";
    [[WPSpeech shared] playClip:@"ui-prefixes"];
    [self showList];
}

- (void)openSuffixes {
    self.listKind = @"suffix";
    [[WPSpeech shared] playClip:@"ui-suffixes"];
    [self showList];
}

- (void)openRoots {
    self.listKind = @"root";
    [[WPSpeech shared] playClip:@"ui-roots"];
    [self showList];
}

- (void)openMix {
    self.listKind = nil;
    [self startPracticeWithKind:nil];
}

- (void)showList {
    self.screen = WPScreenList;
    [self clearStage];
    CGFloat w = self.stage.bounds.size.width;
    CGFloat h = self.stage.bounds.size.height;

    NSString *title = @"Word Parts";
    if ([self.listKind isEqualToString:@"prefix"]) title = @"Prefixes";
    else if ([self.listKind isEqualToString:@"suffix"]) title = @"Suffixes";
    else if ([self.listKind isEqualToString:@"root"]) title = @"Root Words";

    UIButton *back = [self bigButton:@"Home" color:[UIColor colorWithWhite:0.35 alpha:1] frame:CGRectMake(12, 10, 90, 36) action:@selector(showHome)];
    back.titleLabel.font = [UIFont boldSystemFontOfSize:16];
    [self.stage addSubview:back];

    UILabel *head = [self label:title frame:CGRectMake(110, 10, w - 230, 36) size:24 bold:YES];
    head.textAlignment = NSTextAlignmentCenter;
    [self.stage addSubview:head];

    UIButton *prac = [self bigButton:@"Practice" color:[self coral] frame:CGRectMake(w - 112, 10, 100, 36) action:@selector(practiceCurrentKind)];
    prac.titleLabel.font = [UIFont boldSystemFontOfSize:16];
    [self.stage addSubview:prac];

    UIScrollView *scroll = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 56, w, h - 56)];
    scroll.alwaysBounceVertical = YES;
    [self.stage addSubview:scroll];

    NSArray *lessons = [[WPStore shared] lessonsOfKind:self.listKind];
    NSInteger cols = (w > 800) ? 3 : 2;
    CGFloat gap = 12;
    CGFloat tileW = (w - gap * (cols + 1)) / cols;
    CGFloat tileH = 78;
    for (NSInteger i = 0; i < (NSInteger)lessons.count; i++) {
        WPLesson *lesson = lessons[i];
        NSInteger col = i % cols;
        NSInteger row = i / cols;
        CGRect frame = CGRectMake(gap + col * (tileW + gap), gap + row * (tileH + gap), tileW, tileH);
        UIButton *tile = [UIButton buttonWithType:UIButtonTypeCustom];
        tile.frame = frame;
        tile.backgroundColor = [[WPStore shared] isLearned:lesson.lessonId] ? [UIColor colorWithRed:0.78 green:0.90 blue:0.78 alpha:1] : [UIColor whiteColor];
        tile.layer.cornerRadius = 12;
        tile.layer.borderColor = [UIColor colorWithWhite:0.75 alpha:1].CGColor;
        tile.layer.borderWidth = 1;
        tile.tag = i;
        [tile addTarget:self action:@selector(tileTapped:) forControlEvents:UIControlEventTouchUpInside];

        UILabel *part = [[UILabel alloc] initWithFrame:CGRectMake(10, 8, tileW - 20, 32)];
        part.text = lesson.part;
        part.font = [UIFont boldSystemFontOfSize:24];
        part.textColor = [self teal];
        part.userInteractionEnabled = NO;
        [tile addSubview:part];

        UILabel *mean = [[UILabel alloc] initWithFrame:CGRectMake(10, 40, tileW - 20, 28)];
        mean.text = lesson.meaning;
        mean.font = [UIFont systemFontOfSize:16];
        mean.textColor = [self ink];
        mean.userInteractionEnabled = NO;
        [tile addSubview:mean];
        [scroll addSubview:tile];
    }
    NSInteger rows = ((NSInteger)lessons.count + cols - 1) / cols;
    scroll.contentSize = CGSizeMake(w, gap + rows * (tileH + gap) + 12);
}

- (void)tileTapped:(UIButton *)sender {
    NSArray *lessons = [[WPStore shared] lessonsOfKind:self.listKind];
    if (sender.tag < 0 || sender.tag >= (NSInteger)lessons.count) return;
    self.lesson = lessons[sender.tag];
    [self showLesson];
}

- (void)practiceCurrentKind {
    [self startPracticeWithKind:self.listKind];
}

- (void)showLesson {
    self.screen = WPScreenLesson;
    [self clearStage];
    WPLesson *lesson = self.lesson;
    if (!lesson) {
        [self showHome];
        return;
    }
    CGFloat w = self.stage.bounds.size.width;
    CGFloat h = self.stage.bounds.size.height;

    UIButton *back = [self bigButton:@"Back" color:[UIColor colorWithWhite:0.35 alpha:1] frame:CGRectMake(12, 10, 90, 36) action:@selector(showList)];
    back.titleLabel.font = [UIFont boldSystemFontOfSize:16];
    [self.stage addSubview:back];

    UILabel *part = [self label:lesson.part frame:CGRectMake(110, 8, w - 220, 40) size:28 bold:YES];
    part.textAlignment = NSTextAlignmentCenter;
    part.textColor = [self teal];
    [self.stage addSubview:part];

    UIScrollView *scroll = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 52, w, h - 52)];
    [self.stage addSubview:scroll];

    CGFloat y = 8;
    UIImage *art = [[WPStore shared] artForLesson:lesson];
    if (art) {
        CGFloat imgW = MIN(520, w - 32);
        CGFloat imgH = imgW * art.size.height / MAX(art.size.width, 1);
        UIImageView *iv = [[UIImageView alloc] initWithFrame:CGRectMake((w - imgW) * 0.5, y, imgW, imgH)];
        iv.image = art;
        iv.contentMode = UIViewContentModeScaleAspectFit;
        iv.layer.cornerRadius = 10;
        iv.clipsToBounds = YES;
        [scroll addSubview:iv];
        y += imgH + 10;
    }

    UILabel *mean = [self label:[NSString stringWithFormat:@"Means: %@", lesson.meaning] frame:CGRectMake(20, y, w - 40, 28) size:22 bold:YES];
    mean.textAlignment = NSTextAlignmentCenter;
    [scroll addSubview:mean];
    y += 34;

    UILabel *story = [self label:lesson.story frame:CGRectMake(24, y, w - 48, 10) size:18 bold:NO];
    CGSize fit = [story sizeThatFits:CGSizeMake(w - 48, 800)];
    story.frame = CGRectMake(24, y, w - 48, fit.height);
    [scroll addSubview:story];
    y += fit.height + 12;

    UIButton *hear = [self bigButton:@"Hear the Story" color:[self teal] frame:CGRectMake(24, y, w - 48, 48) action:@selector(hearLesson)];
    hear.titleLabel.font = [UIFont boldSystemFontOfSize:20];
    [scroll addSubview:hear];
    y += 60;

    UILabel *exHead = [self label:@"Words to try" frame:CGRectMake(24, y, w - 48, 24) size:18 bold:YES];
    [scroll addSubview:exHead];
    y += 28;

    for (NSInteger i = 0; i < (NSInteger)lesson.examples.count; i++) {
        WPExample *ex = lesson.examples[i];
        UIButton *row = [UIButton buttonWithType:UIButtonTypeCustom];
        row.frame = CGRectMake(24, y, w - 48, 52);
        row.backgroundColor = [UIColor whiteColor];
        row.layer.cornerRadius = 10;
        row.tag = i;
        [row addTarget:self action:@selector(exampleTapped:) forControlEvents:UIControlEventTouchUpInside];
        UILabel *wl = [[UILabel alloc] initWithFrame:CGRectMake(12, 4, w - 72, 24)];
        wl.text = ex.word;
        wl.font = [UIFont boldSystemFontOfSize:18];
        wl.textColor = [self ink];
        wl.userInteractionEnabled = NO;
        [row addSubview:wl];
        UILabel *gl = [[UILabel alloc] initWithFrame:CGRectMake(12, 26, w - 72, 22)];
        gl.text = ex.gloss;
        gl.font = [UIFont systemFontOfSize:15];
        gl.textColor = [UIColor colorWithWhite:0.3 alpha:1];
        gl.userInteractionEnabled = NO;
        [row addSubview:gl];
        [scroll addSubview:row];
        y += 60;
    }

    UIButton *practice = [self bigButton:@"Practice This Part" color:[self coral] frame:CGRectMake(24, y, (w - 60) * 0.5, 48) action:@selector(practiceThisLesson)];
    practice.titleLabel.font = [UIFont boldSystemFontOfSize:16];
    [scroll addSubview:practice];
    UIButton *next = [self bigButton:@"Next" color:[self teal] frame:CGRectMake(36 + (w - 60) * 0.5, y, (w - 60) * 0.5, 48) action:@selector(nextLesson)];
    [scroll addSubview:next];
    y += 68;
    scroll.contentSize = CGSizeMake(w, y);

    [[WPStore shared] markLearned:lesson.lessonId];
    if (!self.silentRebuild) [[WPSpeech shared] playClip:lesson.voice];
}

- (void)hearLesson {
    [[WPSpeech shared] playClip:self.lesson.voice];
}

- (void)exampleTapped:(UIButton *)sender {
    if (sender.tag < 0 || sender.tag >= (NSInteger)self.lesson.examples.count) return;
    WPExample *ex = self.lesson.examples[sender.tag];
    [[WPSpeech shared] playClip:ex.voice];
}

- (void)practiceThisLesson {
    self.listKind = self.lesson.kind;
    [self startPracticeWithKind:self.lesson.kind];
}

- (void)nextLesson {
    NSArray *lessons = [[WPStore shared] lessonsOfKind:self.lesson.kind];
    NSInteger idx = [lessons indexOfObject:self.lesson];
    if (idx == NSNotFound) {
        [self showList];
        return;
    }
    idx = (idx + 1) % (NSInteger)lessons.count;
    self.lesson = lessons[idx];
    [self showLesson];
}

- (NSArray *)shuffled:(NSArray *)items {
    NSMutableArray *out = [items mutableCopy];
    for (NSInteger i = (NSInteger)out.count - 1; i > 0; i--) {
        NSInteger j = (NSInteger)arc4random_uniform((uint32_t)(i + 1));
        [out exchangeObjectAtIndex:i withObjectAtIndex:j];
    }
    return out;
}

- (void)startPracticeWithKind:(NSString *)kind {
    NSArray *pool = kind.length ? [[WPStore shared] lessonsOfKind:kind] : [[WPStore shared] allLessons];
    if (pool.count < 3) return;
    NSArray *mixed = [self shuffled:pool];
    NSInteger n = MIN(8, (NSInteger)mixed.count);
    self.practiceQueue = [mixed subarrayWithRange:NSMakeRange(0, n)];
    self.practiceIndex = 0;
    self.practiceScore = 0;
    self.listKind = kind;
    [[WPSpeech shared] playClip:kind.length ? @"ui-practice" : @"ui-mix"];
    [self showPractice];
}

- (NSString *)choiceTextForLesson:(WPLesson *)lesson mode:(NSInteger)mode example:(WPExample *)ex {
    if (mode == 0) return lesson.meaning;
    if (mode == 1) return ex.gloss;
    return lesson.part;
}

- (void)buildQuestion {
    WPLesson *lesson = self.practiceQueue[self.practiceIndex];
    NSInteger mode = self.practiceIndex % 3;
    WPExample *ex = lesson.examples.count ? lesson.examples[self.practiceIndex % lesson.examples.count] : nil;
    NSMutableArray *choices = [NSMutableArray array];
    NSString *answer = [self choiceTextForLesson:lesson mode:mode example:ex];
    [choices addObject:answer];

    NSArray *pool = [[WPStore shared] allLessons];
    NSArray *mixed = [self shuffled:pool];
    for (WPLesson *other in mixed) {
        if ([other.lessonId isEqualToString:lesson.lessonId]) continue;
        WPExample *oex = other.examples.count ? other.examples[0] : nil;
        NSString *text = [self choiceTextForLesson:other mode:mode example:oex];
        if (text.length == 0 || [choices containsObject:text]) continue;
        [choices addObject:text];
        if (choices.count == 3) break;
    }
    self.practiceChoices = [self shuffled:choices];
    self.practiceAnswer = answer;
    self.practiceLocked = NO;

    if (mode == 0) {
        self.practicePrompt = [NSString stringWithFormat:@"What does %@ mean?", lesson.part];
        self.practiceClips = @[@"ui-what-means", lesson.say ?: @""];
    } else if (mode == 1) {
        self.practicePrompt = [NSString stringWithFormat:@"What does %@ mean?", ex.word];
        self.practiceClips = @[@"ui-what-means", ex.hear ?: @""];
    } else {
        self.practicePrompt = [NSString stringWithFormat:@"Which word part is in %@?", ex.word];
        self.practiceClips = @[@"ui-which-part", ex.hear ?: @""];
    }
}

- (void)showPractice {
    self.screen = WPScreenPractice;
    [self clearStage];
    if (self.practiceQueue.count == 0) {
        [self showHome];
        return;
    }
    if (self.practiceIndex >= (NSInteger)self.practiceQueue.count) {
        [self showPracticeDone];
        return;
    }
    if (!self.practiceChoices) [self buildQuestion];

    CGFloat w = self.stage.bounds.size.width;
    UIButton *back = [self bigButton:@"Stop" color:[UIColor colorWithWhite:0.35 alpha:1] frame:CGRectMake(12, 10, 90, 36) action:@selector(stopPractice)];
    back.titleLabel.font = [UIFont boldSystemFontOfSize:16];
    [self.stage addSubview:back];

    UILabel *score = [self label:[NSString stringWithFormat:@"%ld / %ld", (long)self.practiceIndex + 1, (long)self.practiceQueue.count] frame:CGRectMake(110, 10, w - 140, 36) size:20 bold:YES];
    score.textAlignment = NSTextAlignmentRight;
    [self.stage addSubview:score];

    UILabel *prompt = [self label:self.practicePrompt frame:CGRectMake(24, 64, w - 48, 70) size:24 bold:YES];
    prompt.textAlignment = NSTextAlignmentCenter;
    [self.stage addSubview:prompt];

    UIButton *hear = [self bigButton:@"Hear the Question" color:[self teal] frame:CGRectMake(24, 140, w - 48, 46) action:@selector(hearQuestion)];
    hear.titleLabel.font = [UIFont boldSystemFontOfSize:18];
    [self.stage addSubview:hear];

    CGFloat y = 206;
    for (NSInteger i = 0; i < (NSInteger)self.practiceChoices.count; i++) {
        UIButton *b = [self bigButton:self.practiceChoices[i] color:[UIColor colorWithRed:0.28 green:0.46 blue:0.70 alpha:1] frame:CGRectMake(24, y, w - 48, 64) action:@selector(choiceTapped:)];
        b.tag = i;
        b.titleLabel.font = [UIFont boldSystemFontOfSize:20];
        [self.stage addSubview:b];
        y += 76;
    }
}

- (void)hearQuestion {
    [[WPSpeech shared] playClips:self.practiceClips];
}

- (void)choiceTapped:(UIButton *)sender {
    if (self.practiceLocked) return;
    if (sender.tag < 0 || sender.tag >= (NSInteger)self.practiceChoices.count) return;
    self.practiceLocked = YES;
    NSString *picked = self.practiceChoices[sender.tag];
    BOOL right = [picked isEqualToString:self.practiceAnswer];
    if (right) {
        self.practiceScore += 1;
        sender.backgroundColor = [UIColor colorWithRed:0.18 green:0.58 blue:0.34 alpha:1];
        [[WPSpeech shared] playClip:@"ui-right"];
    } else {
        sender.backgroundColor = [self coral];
        [[WPSpeech shared] playClip:@"ui-again"];
    }
    [self performSelector:@selector(advancePractice) withObject:nil afterDelay:1.1];
}

- (void)advancePractice {
    self.practiceIndex += 1;
    self.practiceChoices = nil;
    [self showPractice];
    if (self.practiceIndex < (NSInteger)self.practiceQueue.count) {
        [self hearQuestion];
    }
}

- (void)showPracticeDone {
    [self clearStage];
    CGFloat w = self.stage.bounds.size.width;
    UILabel *done = [self label:[NSString stringWithFormat:@"You got %ld of %ld.", (long)self.practiceScore, (long)self.practiceQueue.count] frame:CGRectMake(24, 80, w - 48, 50) size:28 bold:YES];
    done.textAlignment = NSTextAlignmentCenter;
    [self.stage addSubview:done];
    [[WPSpeech shared] playClip:@"ui-done"];
    CGFloat bw = MIN(360, w - 48);
    CGFloat x = (w - bw) * 0.5;
    [self.stage addSubview:[self bigButton:@"Practice Again" color:[self coral] frame:CGRectMake(x, 170, bw, 56) action:@selector(practiceAgain)]];
    [self.stage addSubview:[self bigButton:@"Home" color:[self teal] frame:CGRectMake(x, 240, bw, 56) action:@selector(showHome)]];
}

- (void)practiceAgain {
    [self startPracticeWithKind:self.listKind];
}

- (void)stopPractice {
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(advancePractice) object:nil];
    self.practiceQueue = nil;
    self.practiceChoices = nil;
    if (self.listKind.length) [self showList];
    else [self showHome];
}

- (void)updateTimeUI {
    TimeLimitManager *tm = [TimeLimitManager sharedManager];
    self.timeBadge.text = [tm formattedRemainingTime];
    if (tm.isTimeExpired) {
        self.timeBadge.backgroundColor = [UIColor colorWithRed:0.82 green:0.25 blue:0.25 alpha:1];
    } else if (tm.remainingSecondsToday <= 300) {
        self.timeBadge.backgroundColor = [UIColor colorWithRed:0.88 green:0.55 blue:0.12 alpha:1];
    } else {
        self.timeBadge.backgroundColor = [UIColor colorWithRed:0.10 green:0.52 blue:0.34 alpha:1];
    }
    BOOL locked = [tm shouldLockAppNow];
    self.lockOverlay.hidden = !locked;
    if (locked) {
        [[WPSpeech shared] stop];
        [self.view bringSubviewToFront:self.lockOverlay];
        [self.view bringSubviewToFront:self.topBar];
    }
}

- (void)parentTapped {
    [[WPSpeech shared] stop];
    NSString *hint = [[TimeLimitManager sharedManager] hasCustomParentPIN] ? @"Enter Parent PIN:" : @"Enter Parent PIN (default: 1234):";
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Parent Access"
                                                               message:hint
                                                        preferredStyle:UIAlertControllerStyleAlert];
    [ac addTextFieldWithConfigurationHandler:^(UITextField *tf) {
        tf.keyboardType = UIKeyboardTypeNumberPad;
        tf.secureTextEntry = YES;
        tf.placeholder = @"PIN";
    }];
    [ac addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    __weak typeof(self) weakSelf = self;
    [ac addAction:[UIAlertAction actionWithTitle:@"Unlock" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        (void)action;
        NSString *pin = ac.textFields.firstObject.text ?: @"";
        if ([[TimeLimitManager sharedManager] verifyParentPIN:pin]) {
            WPParentTimeSettingsViewController *pvc = [[WPParentTimeSettingsViewController alloc] init];
            pvc.onSettingsChanged = ^{
                [weakSelf updateTimeUI];
            };
            [weakSelf presentViewController:pvc animated:YES completion:nil];
        } else {
            UIAlertController *bad = [UIAlertController alertControllerWithTitle:@"Incorrect PIN" message:nil preferredStyle:UIAlertControllerStyleAlert];
            [bad addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
            [weakSelf presentViewController:bad animated:YES completion:nil];
        }
    }]];
    [self presentViewController:ac animated:YES completion:nil];
}

@end
