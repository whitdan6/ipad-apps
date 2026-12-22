#import "SHGameViewController.h"
#import "SHSceneView.h"
#import "SHMultiplayer.h"
#import "TimeLimitManager.h"
#import "SHAudio.h"

static UIColor *pine(void) { return [UIColor colorWithRed:.09 green:.31 blue:.28 alpha:1]; }
static UIColor *glass(void) { return [UIColor colorWithRed:.07 green:.20 blue:.27 alpha:.78]; }
static UIColor *berry(void) { return [UIColor colorWithRed:.62 green:.18 blue:.26 alpha:1]; }
static UIColor *cream(void) { return [UIColor colorWithRed:1 green:.977 blue:.92 alpha:.97]; }
static UIImage *art(NSString *file) {
    NSString *artDir = [[NSBundle.mainBundle.resourcePath stringByAppendingPathComponent:@"Art"]
        stringByResolvingSymlinksInPath];
    if (![[NSFileManager defaultManager] fileExistsAtPath:artDir])
        artDir = @"/var/StarlightHill/Art";
    return [UIImage imageWithContentsOfFile:[[artDir stringByAppendingPathComponent:file]
                                                stringByAppendingPathExtension:@"png"]];
}
static UILabel *label(UIView *parent, CGRect frame, int size, BOOL heading) {
    UILabel *l = [[UILabel alloc] initWithFrame:frame];
    l.textAlignment = NSTextAlignmentCenter;
    l.font = heading
                 ? ([UIFont fontWithName:@"Palatino-Bold" size:size] ?: [UIFont boldSystemFontOfSize:size])
                 : [UIFont boldSystemFontOfSize:size];
    l.textColor = heading ? pine() : UIColor.whiteColor;
    l.adjustsFontSizeToFitWidth = YES;
    l.minimumScaleFactor = .7;
    [parent addSubview:l];
    return l;
}
static void roundView(UIView *v, CGFloat radius) {
    v.layer.cornerRadius = radius;
    v.layer.borderWidth = 1;
    v.layer.borderColor = [UIColor colorWithRed:.93 green:.79 blue:.51 alpha:.55].CGColor;
    v.clipsToBounds = YES;
}
static void icon(UIButton *b, NSString *name) {
    [b setImage:art([@"icon-" stringByAppendingString:name]) forState:UIControlStateNormal];
}
// Same 200 by 176 viewBox and overlap handling as TrailMap.tsx.
@interface SHMapMarks : UIView
@property(nonatomic, strong) NSDictionary *hud;
@end
@implementation SHMapMarks
static CGPoint onMap(NSDictionary *rider) {
    return CGPointMake(100 - .35 * [rider[@"x"] doubleValue],
                       18 + MIN(2600, MAX(0, [rider[@"d"] doubleValue])) * 138 / 2600.);
}
- (void)drawRect:(CGRect)rect {
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    if (_hud[@"prix"]) {
        CGFloat zoom = self.bounds.size.width / 166;
        CGContextScaleCTM(ctx, zoom, zoom);
        // Each is [x, y, kind]: this rider, a rival, or a rival on another lap.
        NSArray *points = _hud[@"race"][@"markers"];
        for (NSInteger i = (NSInteger)points.count - 1; i >= 0; i--) {
            CGFloat r = i ? 6 : 9;
            CGRect dot =
                CGRectMake([points[i][0] doubleValue] - r, [points[i][1] doubleValue] - r, r * 2, r * 2);
            if (!i) {
                CGContextSetRGBFillColor(ctx, .72, .14, .26, 1);
                CGContextSetRGBStrokeColor(ctx, 1, .99, .94, 1);
            } else if ([points[i][2] intValue] == 2) {
                CGContextSetRGBFillColor(ctx, 1, .976, .9, 1);
                CGContextSetRGBStrokeColor(ctx, .635, .384, .04, 1);
            } else {
                CGContextSetRGBFillColor(ctx, .96, .67, .2, 1);
                CGContextSetRGBStrokeColor(ctx, .09, .22, .33, 1);
            }
            CGContextSetLineWidth(ctx, i ? 3 : 4);
            CGContextFillEllipseInRect(ctx, dot);
            CGContextStrokeEllipseInRect(ctx, dot);
        }
        return;
    }
    CGFloat scale = self.bounds.size.width / 200;
    CGContextScaleCTM(ctx, scale, scale);
    CGPoint occupied[33] = {onMap(_hud)};
    NSUInteger n = 1, partyIndex = 0;
    static const int palette[] = {0x076b68, 0x74439c, 0x2366be, 0xc35408, 0x954574, 0x5c771a};
    CGContextSetRGBStrokeColor(ctx, 1, .97, .91, 1);
    CGContextSetLineWidth(ctx, 3);
    NSString *mountain = [_hud[@"wild"] boolValue] ? @"aurora" : @"resort";
    for (NSDictionary *p in _hud[@"peers"]) {
        int color = palette[partyIndex++ % 6];
        if (![mountain isEqual:p[@"mountain"]])
            continue;
        CGPoint original = onMap(p), dot = original;
        for (int k = 0; k < 24; k++) {
            BOOL overlap = NO;
            for (NSUInteger j = 0; j < n; j++)
                if (hypot(dot.x - occupied[j].x, dot.y - occupied[j].y) < 17) {
                    overlap = YES;
                    break;
                }
            if (!overlap)
                break;
            CGFloat r = 20 + k / 8 * 18;
            dot.x = MAX(9, MIN(191, original.x + r * cos(k * M_PI_4)));
            dot.y = MAX(9, MIN(167, original.y + r * sin(k * M_PI_4)));
        }
        occupied[n++] = dot;
        CGContextSetRGBFillColor(ctx, (color >> 16) / 255., ((color >> 8) & 255) / 255., (color & 255) / 255.,
                                 1);
        CGRect box = CGRectMake(dot.x - 7.5, dot.y - 7.5, 15, 15);
        CGContextFillEllipseInRect(ctx, box);
        CGContextStrokeEllipseInRect(ctx, box);
        if (n == 33)
            break;
    }
    CGContextTranslateCTM(ctx, occupied[0].x, occupied[0].y);
    CGContextRotateCTM(ctx, [_hud[@"yaw"] doubleValue]);
    CGContextSetRGBFillColor(ctx, .7, .12, .24, 1);
    CGContextMoveToPoint(ctx, -11, 5);
    CGContextAddLineToPoint(ctx, 0, 20);
    CGContextAddLineToPoint(ctx, 11, 5);
    CGContextFillPath(ctx);
    CGRect marker = CGRectMake(-10, -10, 20, 20);
    CGContextFillEllipseInRect(ctx, marker);
    CGContextSetLineWidth(ctx, 4);
    CGContextStrokeEllipseInRect(ctx, marker);
}
@end

// A separate UIControl keeps the grab pad tracking when a thumb slides outside.
@interface SHHold : UIControl
@property(nonatomic, weak) SHModels *model;
@property(nonatomic) CGPoint origin;
@end
@implementation SHHold
- (BOOL)beginTrackingWithTouch:(UITouch *)touch withEvent:(UIEvent *)event {
    _origin = [touch locationInView:self];
    [_model action:@"grab" arguments:@[ @YES ]];
    return YES;
}
- (BOOL)continueTrackingWithTouch:(UITouch *)touch withEvent:(UIEvent *)event {
    CGPoint p = [touch locationInView:self];
    [_model action:@"pad" arguments:@[ @(p.x - _origin.x), @(p.y - _origin.y) ]];
    return YES;
}
- (void)endTrackingWithTouch:(UITouch *)touch withEvent:(UIEvent *)event {
    [_model action:@"grab" arguments:@[ @NO ]];
}
- (void)cancelTrackingWithEvent:(UIEvent *)event {
    [_model action:@"grab" arguments:@[ @NO ]];
}
@end

@interface SHGameViewController ()
@property(nonatomic) BOOL pausedGame;
@property(nonatomic, strong) UIView *lockOverlay;
@property(nonatomic, strong) UIButton *timerButton;
@end

@implementation SHGameViewController {
    CADisplayLink *_link;
    SHSceneView *_scene;
    SHModels *_model;
    SHMultiplayer *_mp;
    NSDictionary *_hud;
    NSArray *_rides, *_suits, *_starts, *_trailNames;
    NSInteger _ride, _suit, _start, _mode;
    BOOL _ghost, _daily, _expanded, _saved, _retry, _onlineLast;
    CFTimeInterval _last, _now, _sync;
    UIImageView *_card, *_icons, *_map, *_holdIcon;
    UIView *_picker, *_sheet, *_tools, *_mini, *_results;
    NSDictionary *_entry;
    NSInteger _outfit;
    UIButton *_menu, *_change, *_next;
    UILabel *_trailName, *_score, *_call, *_hint, *_beat, *_wait, *_holdText, *_names[8];
    // What the race picker offers, and what this family chose last. AI racers
    // start switched off, as on the web.
    NSArray *_races;
    NSString *_lastRace, *_item;
    BOOL _ai;
    NSUInteger _table;
    NSDictionary *_standings;
    UIButton *_jump, *_stance, *_brake, *_audio, *_party, *_rope, *_extra, *_action, *_exit, *_cheers;
    SHHold *_hold;
    NSString *_padState;
    int _plates, _mapTick;
    NSUInteger _chart;
    SHMapMarks *_marks;
}
- (BOOL)prefersStatusBarHidden {
    return YES;
}
- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskLandscape;
}
- (UIButton *)pillButtonWithTitle:(NSString *)title bg:(UIColor *)bg frame:(CGRect)rect action:(SEL)selector {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
    b.frame = rect;
    [b setTitle:title forState:UIControlStateNormal];
    b.titleLabel.font = [UIFont boldSystemFontOfSize:14];
    b.titleLabel.adjustsFontSizeToFitWidth = YES;
    b.titleLabel.minimumScaleFactor = .68;
    [b setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [b setTitleColor:cream() forState:UIControlStateHighlighted];
    if (bg) {
        b.backgroundColor = bg;
        roundView(b, MIN(22, rect.size.height / 2));
    }
    [b addTarget:self action:selector forControlEvents:UIControlEventTouchUpInside];
    return b;
}
- (UIButton *)button:(UIView *)parent
                text:(NSString *)text
                rect:(CGRect)frame
               color:(UIColor *)color
                 key:(NSString *)key {
    UIButton *b = [self pillButtonWithTitle:text bg:color frame:frame action:@selector(tap:)];
    b.accessibilityIdentifier = key;
    [parent addSubview:b];
    return b;
}
- (void)viewDidLoad {
    [super viewDidLoad];
    _rides = @[ @"toboggan", @"snowboard", @"skis", @"tube", @"snowmobile", @"penguin" ];
    _suits = @[ @"classic", @"santa", @"duck", @"dino", @"princess", @"bunny" ];
    _starts = @[ @"summit", @"park", @"cruiser", @"pines", @"glacier", @"aurora" ];
    _trailNames = @[
        @"Summit Peak", @"Terrain Park", @"Starlight Cruiser", @"Whispering Pines", @"Glacier Caves",
        @"Aurora"
    ];
    _daily = YES;
    _mp = SHMultiplayer.sharedClient;
    _scene = [[SHSceneView alloc] initWithFrame:CGRectMake(0, 0, 1024, 768)];
    [self.view addSubview:_scene];
    [_scene setupStarlightScene:_mp.playerName];
    _model = _scene.mountain;
    _model.sound = ^(NSString *effect, double value) {
        [SHAudio.sharedAudio effect:effect value:value];
    };
    __weak typeof(self) weak = self;
    _mp.farewell = ^NSDictionary * { return [weak farewell]; };
    _model.nameplate = ^(NSString *name, SCNVector3 p) {
        [weak showName:name at:p];
    };
    for (int i = 0; i < 8; i++) {
        _names[i] = label(self.view, CGRectMake(0, 0, 110, 24), 13, YES);
        _names[i].backgroundColor = cream();
        roundView(_names[i], 11);
        _names[i].hidden = YES;
    }
    NSInteger suit = [NSUserDefaults.standardUserDefaults integerForKey:@"costume"];
    _suit = (suit >= 0 && suit < 6) ? suit : 0;
    [_model action:@"setCostume" arguments:@[ _suits[_suit] ]];
    [self picker];
    [self hudControls];
    [self buildLockOverlay];
    [NSNotificationCenter.defaultCenter addObserver:self
                                           selector:@selector(onTimeLimitUpdate)
                                               name:TimeLimitDidUpdateNotification
                                             object:nil];
    [NSNotificationCenter.defaultCenter addObserver:self
                                           selector:@selector(onTimeLimitUpdate)
                                               name:TimeLimitDidExpireNotification
                                             object:nil];
    [NSNotificationCenter.defaultCenter addObserver:self
                                           selector:@selector(background)
                                               name:UIApplicationWillResignActiveNotification
                                             object:nil];
    _hud = [_model step:0];
    _races = _hud[@"races"];
    if (_hud)
        [self updateHUD];
    [self onTimeLimitUpdate];
    _link = [CADisplayLink displayLinkWithTarget:self selector:@selector(step:)];
    _link.frameInterval = 2;
    [_link addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
    [_mp autoConnectIfPossible];
}
- (BOOL)racingOnline {
    return [_hud[@"phase"] isEqual:@"running"] && [_hud[@"race"][@"online"] boolValue];
}
// The room must hear a Cup rider go. Their seat went with the connection, so
// the race ends here too.
- (NSDictionary *)farewell {
    NSDictionary *cup = _model.leave;
    if (self.racingOnline)
        [_model action:@"reset" arguments:@[ @NO ]];
    return cup;
}
- (void)background {
    if ([_hud[@"phase"] isEqual:@"running"] && !_sheet)
        [self showMenu];
    _last = 0;
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    [_model purge];
}
- (void)showName:(NSString *)name at:(SCNVector3)p {
    if (_plates >= 8)
        return;
    SCNVector3 point = [_scene projectPoint:p];
    if (point.z < 0 || point.z >= 1)
        return;
    UILabel *l = _names[_plates++];
    if (![l.text isEqualToString:name])
        l.text = name;
    if (l.hidden)
        l.hidden = NO;
    l.center = CGPointMake(point.x, point.y);
}
- (void)picker {
    _picker = [[UIView alloc] initWithFrame:_scene.bounds];
    [self.view addSubview:_picker];
    _card = [[UIImageView alloc] initWithFrame:CGRectMake(550, 122, 436, 530)];
    [_picker addSubview:_card];
    _icons = [[UIImageView alloc] initWithFrame:CGRectMake(598, 382, 340, 62)];
    [_picker addSubview:_icons];
    _trailName = label(_picker, CGRectMake(647, 567, 111, 44), 13, NO);
    _trailName.textColor = pine();
    UIView *shortcuts = [[UIView alloc] initWithFrame:CGRectMake(16, 14, 90, 46)];
    shortcuts.backgroundColor = glass();
    roundView(shortcuts, 23);
    [_picker addSubview:shortcuts];
    icon([self button:shortcuts text:nil rect:CGRectMake(1, 1, 44, 44) color:nil key:@"scores"], @"trophy");
    icon([self button:shortcuts text:nil rect:CGRectMake(45, 1, 44, 44) color:nil key:@"guide"], @"book");
    [self button:_picker text:nil rect:CGRectMake(598, 295, 64, 70) color:nil key:@"previous"];
    [self button:_picker text:nil rect:CGRectMake(874, 295, 64, 70) color:nil key:@"next"];
    for (int j = 0; j < 6; j++) {
        UIButton *b = [self button:_picker
                              text:nil
                              rect:CGRectMake(603 + j * 55, 382, 55, 62)
                             color:nil
                               key:@"costume"];
        b.tag = j;
        b.accessibilityLabel = _suits[j];
    }
    [self button:_picker text:nil rect:CGRectMake(599, 458, 338, 55) color:nil key:@"start"];
    [self button:_picker text:nil rect:CGRectMake(599, 520, 187, 44) color:nil key:@"race"];
    [self button:_picker text:nil rect:CGRectMake(794, 520, 144, 44) color:nil key:@"watch"];
    [self button:_picker text:nil rect:CGRectMake(599, 567, 169, 44) color:nil key:@"map"];
    [self button:_picker text:nil rect:CGRectMake(768, 567, 169, 44) color:nil key:@"menu"];
    for (int d = 1; d <= 2; d++) {
        UISwipeGestureRecognizer *swipe = [[UISwipeGestureRecognizer alloc] initWithTarget:self
                                                                                    action:@selector(swipe:)];
        swipe.direction = d;
        [_picker addGestureRecognizer:swipe];
    }
    [self updatePicker];
}
- (void)swipe:(UISwipeGestureRecognizer *)s {
    [self cycle:s.direction == UISwipeGestureRecognizerDirectionLeft ? 1 : -1];
}
- (void)cycle:(int)delta {
    _ride = (_ride + 6 + delta) % 6;
    [_model action:@"choose" arguments:@[ _rides[_ride] ]];
    [self updatePicker];
}
- (void)updatePicker {
    _card.image = art([NSString stringWithFormat:@"card%ld", (long)_ride]);
    _icons.image = art([NSString stringWithFormat:@"suits%ld", (long)_suit]);
    _trailName.text = _trailNames[_start];
}
- (UIButton *)pad:(int)x key:(NSString *)key {
    UIButton *b = [self button:self.view text:nil rect:CGRectMake(x, 678, 68, 68) color:glass() key:key];
    roundView(b, 34);
    b.titleLabel.font = [UIFont boldSystemFontOfSize:11];
    b.imageEdgeInsets = UIEdgeInsetsMake(-14, 0, 0, 0);
    [b removeTarget:self action:@selector(tap:) forControlEvents:UIControlEventTouchUpInside];
    [b addTarget:self action:@selector(tap:) forControlEvents:UIControlEventTouchDown];
    return b;
}
- (void)stylePad:(UIButton *)b title:(NSString *)title image:(NSString *)image {
    icon(b, image);
    [b setTitle:title forState:UIControlStateNormal];
    b.imageEdgeInsets = UIEdgeInsetsMake(
        -14, 0, 0, [title sizeWithAttributes:@{NSFontAttributeName : b.titleLabel.font}].width * -1);
    b.titleEdgeInsets = UIEdgeInsetsMake(26, -22, 0, 0);
}
- (void)stylePill:(UIButton *)b image:(NSString *)image {
    if (image)
        icon(b, image);
    else
        [b setImage:nil forState:UIControlStateNormal];
    b.titleEdgeInsets = UIEdgeInsetsMake(0, image ? 10 : 0, 0, 0);
}
- (void)hudControls {
    _tools = [[UIView alloc] initWithFrame:CGRectMake(918, 14, 90, 46)];
    _tools.backgroundColor = glass();
    roundView(_tools, 23);
    [self.view addSubview:_tools];
    _party = [self button:_tools text:@"1" rect:CGRectMake(1, 1, 44, 44) color:nil key:@"party"];
    _audio = [self button:_tools text:nil rect:CGRectMake(45, 1, 44, 44) color:nil key:@"sound"];
    icon(_audio, @"mute");
    _menu = [self button:_tools text:nil rect:CGRectMake(89, 1, 44, 44) color:nil key:@"menu"];
    icon(_menu, @"menu");
    _score = label(self.view, CGRectMake(16, 17, 238, 40), 15, NO);
    _score.backgroundColor = glass();
    roundView(_score, 20);
    _call = label(self.view, CGRectMake(230, 78, 564, 64), 26, YES);
    _call.textColor = cream();
    _call.shadowColor = pine();
    _call.shadowOffset = CGSizeMake(1, 2);
    _call.numberOfLines = 2;
    _beat = label(self.view, CGRectMake(312, 210, 400, 120), 92, YES);
    _beat.textColor = cream();
    _beat.shadowColor = pine();
    _beat.shadowOffset = CGSizeMake(2, 3);
    _hint = label(self.view, CGRectMake(240, 694, 544, 48), 15, NO);
    _hint.backgroundColor = glass();
    _hint.numberOfLines = 2;
    roundView(_hint, 22);
    _mini = [[UIView alloc] initWithFrame:CGRectMake(922, 68, 86, 77)];
    _mini.backgroundColor = cream();
    roundView(_mini, 18);
    [self.view addSubview:_mini];
    _map = [[UIImageView alloc] initWithImage:art(@"map0")];
    [_mini addSubview:_map];
    _marks = [[SHMapMarks alloc] initWithFrame:CGRectZero];
    _marks.opaque = NO;
    _marks.userInteractionEnabled = NO;
    [_mini addSubview:_marks];
    [_mini addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self
                                                                        action:@selector(expandMap)]];
    _brake = [self pad:16 key:@"brake"];
    [self stylePad:_brake title:@"Brake" image:@"brake"];
    [_brake addTarget:self
                  action:@selector(release:)
        forControlEvents:UIControlEventTouchUpInside | UIControlEventTouchUpOutside |
                         UIControlEventTouchCancel];
    _stance = [self pad:93 key:@"signature"];
    _jump = [self pad:940 key:@"jump"];
    _jump.backgroundColor = pine();
    _hold = [[SHHold alloc] initWithFrame:CGRectMake(863, 678, 68, 68)];
    _hold.model = _model;
    roundView(_hold, 34);
    [self.view addSubview:_hold];
    _holdIcon = [[UIImageView alloc] initWithFrame:CGRectMake(23, 14, 22, 22)];
    [_hold addSubview:_holdIcon];
    _holdText = label(_hold, CGRectMake(4, 37, 60, 20), 11, NO);
    _rope = [self button:self.view text:@"" rect:CGRectMake(858, 617, 148, 46) color:glass() key:@"rope"];
    _change = [self button:self.view
                      text:@"Change race"
                      rect:CGRectMake(520, 606, 200, 52)
                     color:glass()
                       key:@"race"];
    [self stylePill:_change image:@"swap"];
    _extra = [self button:self.view text:@"" rect:CGRectMake(392, 606, 240, 52) color:pine() key:@"extra"];
    _exit = [self button:self.view
                    text:@"Back to Lodge"
                    rect:CGRectMake(16, 15, 154, 46)
                   color:glass()
                     key:@"exit"];
    _action = [self button:self.view
                      text:@""
                      rect:CGRectMake(772, 681, 225, 64)
                     color:berry()
                       key:@"activity"];
    [_action removeTarget:self action:@selector(tap:) forControlEvents:UIControlEventTouchUpInside];
    [_action addTarget:self action:@selector(tap:) forControlEvents:UIControlEventTouchDown];
    [_action addTarget:self
                  action:@selector(release:)
        forControlEvents:UIControlEventTouchUpInside | UIControlEventTouchUpOutside |
                         UIControlEventTouchCancel];
    _cheers = [self button:self.view
                      text:@"Cheers!"
                      rect:CGRectMake(22, 680, 190, 64)
                     color:pine()
                       key:@"cheers"];
}
- (void)expandMap {
    _expanded = !_expanded;
    [self updateHUD];
}
- (void)updateHUD {
    NSDictionary *h = _hud, *prix = h[@"prix"], *f = h[@"fishing"], *l = h[@"lodge"], *tow = h[@"tow"];
    NSString *phase = h[@"phase"], *trip = h[@"travel"];
    NSDictionary *race = prix ? h[@"race"] : nil, *results = race[@"results"];
    BOOL gate = [race[@"gate"] boolValue];
    BOOL picker = [phase isEqual:@"picker"], running = [phase isEqual:@"running"],
         active = running && !trip && ![prix[@"locked"] boolValue] && !results, finish = [phase isEqual:@"finish"],
         viewer = [phase isEqual:@"viewer"], wild = [h[@"wild"] boolValue];
    BOOL base = active && !prix && [h[@"d"] doubleValue] >= 2400;
    _scene.walking = l != nil;
    _picker.hidden = !picker;
    _tools.frame = CGRectMake(running ? 874 : 918, 14, running ? 134 : 90, 46);
    _party.hidden = !running;
    _audio.frame = CGRectMake(running ? 45 : 1, 1, 44, 44);
    _menu.frame = CGRectMake(running ? 89 : 45, 1, 44, 44);
    [_party setTitle:[NSString stringWithFormat:@"• %lu", (unsigned long)[h[@"peers"] count] + 1]
            forState:UIControlStateNormal];
    _jump.hidden = _stance.hidden = _hold.hidden = _brake.hidden = !active;
    _score.hidden = !running || trip != nil || results;
    _score.frame = CGRectMake(16, 17, race[@"badge"] ? 440 : prix ? 360 : 238, 40);
    _mini.hidden = !running || trip || results;
    _change.hidden = !running || !gate || [prix[@"ready"] boolValue];
    // The rider waits at the bottom of the grid, so these sit above.
    CGFloat pill = gate ? 552 : 606;
    _change.frame = CGRectMake(520, pill, 200, 52);
    _extra.frame = _change.hidden ? CGRectMake(392, pill, 240, 52) : CGRectMake(304, pill, 200, 52);
    _call.text = _beat.text = @"";
    _hint.text = @"";
    _action.hidden = !l && !f;
    _cheers.hidden = !l[@"cheersWith"];
    _exit.hidden = !l && !f && !viewer && !finish;
    [_exit setTitle:l || f   ? @"Step Outside"
                    : viewer ? @"Exit Viewer"
                             : @"Change Ride"
           forState:UIControlStateNormal];
    _rope.hidden =
        !active || (![tow[@"canGrab"] boolValue] && !tow[@"towedByName"] && ![tow[@"canDrop"] boolValue]);
    if (!_rope.hidden)
        [_rope setTitle:tow[@"towedByName"]           ? @"Let Go"
                        : [tow[@"canGrab"] boolValue] ? @"Grab Rope"
                        : [tow[@"ropeOut"] boolValue] ? @"Reel"
                                                      : @"Drop Rope"
               forState:UIControlStateNormal];
    NSString *extra = nil;
    if (running && !trip) {
        int mph = (int)round([h[@"speed"] doubleValue] * .621371);
        _score.text = [NSString stringWithFormat:@"%d mph    │    %@ pts   %@ %@   ×%@", mph, h[@"points"],
                                                 _ride == 5 ? @"Fish" : @"★", h[@"pickups"], h[@"combo"]];
        _call.text = [h[@"message"] length] ? h[@"message"] : h[@"action"];
        if ([h[@"rival"] length])
            _hint.text = h[@"rival"];
        if (h[@"gap"])
            _hint.text = [NSString
                stringWithFormat:@"Avalanche  ·  %.0f ft behind", [h[@"gap"] doubleValue] * 3.28084];
        if ([h[@"pending"] integerValue])
            _hint.text =
                [NSString stringWithFormat:@"%@   +%@ pending", h[@"grip"] ?: @"Land it", h[@"pending"]];
        if (_ride == 4)
            _hint.text =
                [NSString stringWithFormat:@"%@   Fuel %.0f%%", _hint.text, [h[@"fuel"] doubleValue]];
        if ([h[@"warmth"] boolValue])
            _hint.text = [@"Cocoa Warmth   " stringByAppendingString:_hint.text];
        BOOL air = [h[@"airborne"] boolValue], stance = [h[@"active"] boolValue];
        NSString *state =
            [NSString stringWithFormat:@"%ld-%d-%d-%d", (long)_ride, air, stance, [h[@"grinding"] boolValue]];
        if (![state isEqual:_padState]) {
            _padState = state;
            NSString *title = air ? (_ride == 1 ? @"Rodeo" : @"Flip") : @[
                @"Drift", stance ? @"Regular" : @"Switch", stance ? @"Forward" : @"Reverse", @"Bounce",
                @"Wheelie", @"Skip"
            ][_ride];
            [self stylePad:_stance
                     title:title
                     image:air ? @"flip"
                               : @[ @"drift", @"swap", @"swap", @"bounce", @"wheel", @"skip" ][_ride]];
            [self stylePad:_jump
                     title:air          ? @"Spin"
                           : _ride == 1 ? @"Ollie"
                                        : @"Jump"
                     image:air ? @"spin" : @"jump"];
            _holdText.text = air ? (_ride == 5 ? @"Flap" : @"Grab") : @[
                @"Tuck", [h[@"grinding"] boolValue] ? @"Press" : @"Butter", @"Push", @"Lean", @"Throttle",
                @"Tuck"
            ][_ride];
            _holdIcon.image = art(air ? @"icon-grab" : @[
                @"icon-tuck", @"icon-lean", @"icon-push", @"icon-lean", @"icon-boost", @"icon-tuck"
            ][_ride]);
            _stance.backgroundColor = stance && !air ? pine() : glass();
        }
        _hold.backgroundColor = [h[@"pressed"] boolValue] ? pine() : glass();
        if (!_mini.hidden) {
            NSUInteger chart =
                [@[ @"summit", @"aurora", @"park", @"cruiser", @"pines", @"glacier", @"village" ]
                    indexOfObject:h[@"run"] ?: @"summit"];
            if (prix)
                chart = ![race[@"track"] isEqual:@"summit"] ? 7 : [race[@"lastLap"] boolValue] ? 9 : 8;
            if (chart == NSNotFound)
                chart = 0;
            BOOL mapChanged = (chart != _chart);
            if (mapChanged) {
                _chart = chart;
                _map.image = art([NSString stringWithFormat:@"map%lu", (unsigned long)chart]);
            }
            CGFloat w = _expanded ? 250 : 76, height = w * (prix ? 188. / 166. : .88);
            _mini.frame = CGRectMake(998 - w, 68, w + 10, height + 10);
            _marks.frame = _map.frame = CGRectMake(5, 5, w, height);
            _marks.hud = h;
            if (mapChanged || ++_mapTick >= 3) {
                _mapTick = 0;
                [_marks setNeedsDisplay];
            }
            if (_expanded) {
                NSString *fork =
                    h[@"fork"] ? [NSString stringWithFormat:@"%@  ·  %.0f ft", h[@"fork"][@"label"],
                                                            [h[@"fork"][@"distance"] doubleValue] * 3.28084]
                               : @"";
                _hint.text = prix ? [NSString stringWithFormat:@"%@   ·   %@", h[@"zone"], race[@"left"]]
                                  : [NSString stringWithFormat:@"%@   %.0f ft    %@", h[@"zone"],
                                                               [h[@"altitude"] doubleValue] * 3.28084, fork];
            }
        }
        if (base)
            extra = wild ? @"Aurora Helipad" : @"Base Village";
        else if ([h[@"nearHole"] boolValue])
            extra = @"Ice Fishing";
        if (prix) {
            NSString *score = [prix[@"locked"] boolValue] ? race[@"title"] : race[@"score"];
            _score.text = race[@"badge"] ? [NSString stringWithFormat:@"%@   •   %@", race[@"badge"], score]
                                         : score;
            _call.text = results ? @"" : race[@"notice"];
            _beat.text = results ? @"" : [prix[@"beat"] description];
            if (gate)
                extra = race[@"ready"];
            else if (!results && race[@"item"])
                extra = @{
                    @"snowball" : @"Throw snowball",
                    @"shield" : @"Starlight Shield",
                    @"turbo" : @"Peppermint Turbo",
                    @"slick" : @"Frost Slick",
                    @"pulse" : @"Blizzard Gust"
                }[race[@"item"]];
        }
    } else if (trip) {
        _call.text = h[@"zone"];
        extra = [trip isEqual:@"lift"] ? @"Skip Lift" : [trip isEqual:@"snowcat"] ? @"Skip" : @"Skip Flight";
        _hint.text =
            [NSString stringWithFormat:@"%.0f%%    %@", 100 * [h[@"progress"] doubleValue],
                                       [trip isEqual:@"lift"] ? @"Tap your rider three times to jump off"
                                                              : @"Enjoy the view"];
    } else if (l) {
        _call.text =
            l[@"cheers"]
                ?: [NSString stringWithFormat:@"Cozy Alpine Lodge    •    %@ inside", l[@"visitors"]];
        _hint.text = [l[@"hearth"] boolValue] ? @"Warm up by the hearth"
                                              : @"Drag to walk   ·   Find the Hot Cocoa bar";
        _action.hidden = ![l[@"bar"] boolValue] && ![l[@"mug"] boolValue];
        [_action setTitle:[l[@"mug"] boolValue] ? @"Sip Cocoa" : @"Get Hot Cocoa"
                 forState:UIControlStateNormal];
    } else if (f) {
        NSString *stage = f[@"stage"];
        NSDictionary *fish = f[@"fish"];
        _call.text = fish ? [NSString stringWithFormat:@"%@ • %@\n%@ lb    %@ in", fish[@"name"],
                                                       fish[@"rarity"], fish[@"lb"], fish[@"inches"]]
                     : [stage isEqual:@"bite"] ? @"Bite!"
                                               : @"Frozen Lake • Ice Fishing";
        _hint.text = [NSString stringWithFormat:@"%.0f ft deep   ·   Tension %.0f%%   ·   Best %@ lb\n%@",
                                                [f[@"depth"] doubleValue] * 3.28084,
                                                [f[@"tension"] doubleValue] * 100, f[@"best"],
                                                [stage isEqual:@"reeling"]
                                                    ? @"Hold to reel. Release to keep tension at 30–76%."
                                                    : stage.capitalizedString];
        [_action setTitle:@{
            @"waiting" : @"Jig",
            @"nibble" : @"Wait for a bite…",
            @"bite" : @"Hook!",
            @"reeling" : @"Reel",
            @"caught" : @"Cast again",
            @"snapped" : @"Line snapped • Retry"
        }[stage]
                              ?: @"Drop Line"
                 forState:UIControlStateNormal];
    } else if (viewer) {
        NSString *who = [h[@"broadcast"][@"shots"] firstObject][@"rider"][@"name"];
        _call.text = who ? [@"Live   •   " stringByAppendingString:who] : @"Waiting for riders to drop in…";
    } else if (finish) {
        if (!_saved) {
            _saved = YES;
            [self saveScore];
            [self showResults];
        }
    }
    if (running && results)
        [self showStandings:results];
    else if (!finish && _results) {
        [_results removeFromSuperview];
        _results = nil;
        _standings = nil;
    }
    _extra.hidden = !extra;
    NSString *item = gate ? @"flag" : extra && prix ? race[@"item"] : nil;
    if (item != _item && ![item isEqual:_item]) {
        _item = item;
        [self stylePill:_extra image:item];
    }
    [_extra setTitle:extra forState:UIControlStateNormal];
    _hint.hidden = !_hint.text.length;
    TimeLimitManager *timer = TimeLimitManager.sharedManager;
    if (![phase isEqual:@"paused"])
        timer.isGameInProgress =
            running && !trip && !base && (!prix || (!gate && !results[@"again"]));
    if (timer.shouldLockAppNow) {
        _lockOverlay.hidden = NO;
        [self.view bringSubviewToFront:_lockOverlay];
    }
}
- (void)step:(CADisplayLink *)link {
    double dt = link.timestamp - _last;
    _last = link.timestamp;
    if (self.pausedGame || !self.lockOverlay.hidden)
        return;
    if (_model.failure) {
        [_link invalidate];
        _link = nil;
        _call.text = [@"Mountain unavailable\n" stringByAppendingString:_model.failure];
        [self.view bringSubviewToFront:_call];
        return;
    }
    _now += 1000 * (dt > 0 && dt < .25 ? dt : 1. / 30);
    _plates = 0;
    if ((_mp.enabled || _onlineLast) && _now >= _sync) {
        _onlineLast = _mp.enabled;
        _sync = _now + 60;
        [_model receive:_mp.roomSnapshot];
        [_mp publish:_model.message];
    }
    NSDictionary *frame = [_model step:_now];
    for (int i = _plates; i < 8; i++)
        _names[i].hidden = YES;
    if (frame) {
        _hud = frame;
        [self updateHUD];
    }
}
- (void)release:(UIButton *)b {
    if (b == _brake)
        [_model action:@"brake" arguments:@[ @NO ]];
    if (b == _action)
        [_model action:@"releaseLine" arguments:@[]];
}
- (void)close {
    [_sheet removeFromSuperview];
    _sheet = nil;
    if (_retry) {
        [_model action:@"pause" arguments:@[]];
        _retry = NO;
    }
}
- (UIView *)sheet:(NSString *)title {
    // Nobody can pause the other riders of an online race.
    if (!_sheet && [_hud[@"phase"] isEqual:@"running"] && !self.racingOnline) {
        [_model action:@"pause" arguments:@[]];
        _retry = YES;
    }
    [_sheet removeFromSuperview];
    _sheet = [[UIView alloc] initWithFrame:_scene.bounds];
    _sheet.backgroundColor = [UIColor colorWithWhite:0 alpha:.3];
    [self.view addSubview:_sheet];
    UIView *panel = [[UIView alloc] initWithFrame:CGRectMake(238, 58, 548, 652)];
    panel.backgroundColor = cream();
    roundView(panel, 30);
    [_sheet addSubview:panel];
    label(panel, CGRectMake(62, 20, 424, 52), 31, YES).text = title;
    [self button:panel text:@"×" rect:CGRectMake(486, 18, 44, 44) color:pine() key:@"close"].titleLabel.font =
        [UIFont systemFontOfSize:26];
    return panel;
}
- (void)showMenu {
    BOOL online = self.racingOnline;
    UIView *p = [self sheet:online ? @"The other riders are still racing" : @"Run setup"];
    if (_retry)
        [(UILabel *)p.subviews.firstObject setText:@"Paused"];
    NSArray *modes = @[ @"Summit Run", @"Endless", @"Avalanche" ];
    for (int i = 0; i < 3; i++) {
        UIButton *b = [self button:p
                              text:modes[i]
                              rect:CGRectMake(26 + i * 168, 89, 160, 46)
                             color:i == _mode ? berry() : pine()
                               key:@"mode"];
        b.tag = i;
    }
    [self button:p
            text:_daily ? @"Daily mountain  ✓" : @"Random weather"
            rect:CGRectMake(26, 146, 244, 48)
           color:pine()
             key:@"daily"];
    [self button:p text:_trailNames[_start] rect:CGRectMake(278, 146, 244, 48) color:pine() key:@"map"];
    NSArray *names = @[
        @"Cozy Alpine Lodge", @"Ice Fishing", @"Race Mountain", @"Family Leaderboard", @"How to ride",
        @"Riding party", _mp.statusText, @"Rider name"
    ];
    NSArray *keys = @[ @"lodge", @"fishing", @"race", @"scores", @"guide", @"party", @"connect", @"name" ];
    for (int i = 0; i < 8; i++)
        [self button:p
                text:names[i]
                rect:CGRectMake(26 + (i % 2) * 252, 218 + (i / 2) * 58, 244, 48)
               color:pine()
                 key:keys[i]];
    label(p, CGRectMake(22, 450, 247, 32), 18, YES).text = _mp.playerName;
    [self button:p
            text:_ghost ? @"Ghost race  ✓" : @"Ghost race"
            rect:CGRectMake(278, 442, 244, 43)
           color:_ghost ? berry() : pine()
             key:@"ghost"];
    [self button:p text:@"Parent timer" rect:CGRectMake(26, 490, 151, 44) color:glass() key:@"timer"];
    self.timerButton = [self button:p
                               text:TimeLimitManager.sharedManager.formattedRemainingTime
                               rect:CGRectMake(185, 490, 108, 44)
                              color:glass()
                                key:@"timer"];
    [self button:p
            text:@"Change ride & costume"
            rect:CGRectMake(301, 490, 221, 44)
           color:glass()
             key:@"picker"];
    [self button:p
            text:@"Outfits & gold stamps"
            rect:CGRectMake(26, 543, 244, 43)
           color:pine()
             key:@"wardrobe"];
    [self button:p
            text:_retry && !_hud[@"prix"] ? @"End run · Post score" : @"Reset to summit"
            rect:CGRectMake(278, 543, 244, 43)
           color:pine()
             key:_retry && !_hud[@"prix"] ? @"finish" : @"summit"];
    [self button:p
            text:_retry || online ? @"Resume" : @"Drop In"
            rect:CGRectMake(26, 594, 496, 46)
           color:berry()
             key:_retry || online ? @"close" : @"start"];
}
// RacePicker.tsx: one race, the other, or both for points.
- (void)racePicker {
    UIView *p = [self sheet:@"Race Mountain"];
    for (NSUInteger i = 0; i < _races.count; i++) {
        NSDictionary *race = _races[i];
        UIButton *b = [self button:p
                              text:nil
                              rect:CGRectMake(30, 96 + 104 * i, 488, 90)
                             color:[race[@"id"] isEqual:_lastRace] ? berry() : pine()
                               key:@"enterRace"];
        b.tag = i;
        b.accessibilityLabel = race[@"title"];
        UIImageView *image =
            [[UIImageView alloc] initWithImage:art(@[ @"icon-trophy", @"icon-flag", @"icon-peak" ][i % 3])];
        image.contentMode = UIViewContentModeScaleAspectFit;
        image.frame = CGRectMake(20, 27, 36, 36);
        [b addSubview:image];
        UILabel *title = label(b, CGRectMake(72, 17, 400, 30), 20, YES);
        title.textColor = cream();
        title.text = race[@"title"];
        UILabel *about = label(b, CGRectMake(72, 48, 400, 24), 15, NO);
        about.text = race[@"about"];
        title.textAlignment = about.textAlignment = NSTextAlignmentLeft;
    }
    UIView *row = [[UIView alloc] initWithFrame:CGRectMake(30, 420, 488, 84)];
    roundView(row, 22);
    [p addSubview:row];
    UILabel *title = label(row, CGRectMake(24, 14, 360, 30), 20, YES),
            *about = label(row, CGRectMake(24, 43, 360, 24), 15, NO);
    title.text = @"AI racers";
    about.textColor = pine();
    about.text = _ai ? @"On · Fill grid with AI drivers" : @"Off · Human racers only";
    title.textAlignment = about.textAlignment = NSTextAlignmentLeft;
    UISwitch *ai = [[UISwitch alloc] initWithFrame:CGRectMake(412, 26, 51, 31)];
    ai.onTintColor = pine();
    ai.on = _ai;
    ai.accessibilityLabel = title.text;
    [ai addTarget:self action:@selector(toggleAI:) forControlEvents:UIControlEventValueChanged];
    [row addSubview:ai];
    UILabel *info = label(p, CGRectMake(30, 516, 488, 44), 15, YES);
    info.numberOfLines = 2;
    info.text = _mp.enabled ? @"Riders in the room line up beside you."
                            : @"Connect to family in the menu to race one another.";
    [self button:p text:@"Not now" rect:CGRectMake(154, 578, 240, 48) color:glass() key:@"close"];
}
- (void)toggleAI:(UISwitch *)ai {
    _ai = ai.on;
    [self racePicker];
}
// CupResults.tsx. The panel is made again only when a table changes, so a
// countdown does not disturb scrolling.
- (void)showStandings:(NSDictionary *)r {
    NSMutableDictionary *lasting = [r mutableCopy];
    [lasting removeObjectsForKeys:@[ @"next", @"voted", @"wait" ]];
    if (![r[@"stage"] ?: @"" isEqual:_standings[@"stage"] ?: @""])
        _table = 0;
    if (![lasting isEqual:_standings] || !_results)
        [self layStandings:lasting next:r[@"next"] != nil];
    _wait.text = r[@"wait"];
    [_next setTitle:r[@"next"] forState:UIControlStateNormal];
    _next.enabled = ![r[@"voted"] boolValue];
    _next.alpha = _next.enabled ? 1 : .6;
}
- (void)layStandings:(NSDictionary *)r next:(BOOL)next {
    _standings = r;
    [_results removeFromSuperview];
    NSArray *tables = r[@"tables"];
    NSDictionary *table = _table < tables.count ? tables[_table] : nil;
    NSArray *rows = table[@"rows"], *heads = table[@"heads"];
    BOOL waiting = [r[@"stage"] isEqual:@"waiting"], again = r[@"again"] != nil;
    // The podium is in the middle of the picture, so the panel stays beside it.
    CGFloat y = 78, body = rows ? MIN(rows.count, 8) * 34 : 0;
    CGFloat height = y + (waiting ? 34 : 0) + (tables.count > 1 ? 50 : 0) + (rows ? 30 + body : 0) +
                     (table[@"note"] ? 42 : 0) + (next || again ? 62 : 0) + 68;
    UIView *p = _results =
        [[UIView alloc] initWithFrame:CGRectMake(604, MAX(72, 390 - height / 2), 404, height)];
    p.backgroundColor = cream();
    roundView(p, 27);
    if (_sheet)
        [self.view insertSubview:p belowSubview:_sheet];
    else
        [self.view addSubview:p];
    BOOL trophy = [r[@"trophy"] boolValue];
    if (trophy) {
        UIImageView *cup = [[UIImageView alloc]
            initWithImage:[art(@"icon-trophy") imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate]];
        cup.contentMode = UIViewContentModeScaleAspectFit;
        cup.tintColor = berry();
        cup.frame = CGRectMake(20, 26, 30, 30);
        [p addSubview:cup];
    }
    UILabel *title = label(p, CGRectMake(trophy ? 58 : 20, 12, trophy ? 326 : 364, 60), 24, YES);
    title.numberOfLines = 2;
    title.text = r[@"title"];
    _wait = nil;
    if (waiting) {
        _wait = label(p, CGRectMake(16, y, 372, 26), 15, YES);
        y += 34;
    }
    if (tables.count > 1) {
        CGFloat w = (372 - 6 * (tables.count - 1)) / tables.count;
        for (NSUInteger i = 0; i < tables.count; i++) {
            UIButton *b = [self button:p
                                  text:tables[i][@"title"]
                                  rect:CGRectMake(16 + i * (w + 6), y, w, 40)
                                 color:i == _table ? berry() : pine()
                                   key:@"table"];
            b.tag = i;
        }
        y += 50;
    }
    if (rows) {
        CGFloat cell = heads.count > 2 ? 52 : 78, left = 364 - cell * heads.count;
        void (^put)(UIView *, CGFloat, NSString *, CGRect, BOOL, NSTextAlignment) =
            ^(UIView *to, CGFloat top, NSString *text, CGRect frame, BOOL head, NSTextAlignment align) {
                UILabel *l = label(to, CGRectOffset(frame, 0, top), head ? 13 : 16, NO);
                l.textColor = pine();
                l.textAlignment = align;
                l.text = text;
            };
        put(p, y, @"Place", CGRectMake(20, 0, 50, 26), YES, NSTextAlignmentLeft);
        put(p, y, @"Rider", CGRectMake(76, 0, 100, 26), YES, NSTextAlignmentLeft);
        for (NSUInteger j = 0; j < heads.count; j++)
            put(p, y, heads[j], CGRectMake(16 + left + cell * j, 0, cell - 6, 26), YES, NSTextAlignmentRight);
        y += 30;
        UIScrollView *list = [[UIScrollView alloc] initWithFrame:CGRectMake(16, y, 372, body)];
        list.contentSize = CGSizeMake(372, 34 * rows.count);
        list.alwaysBounceVertical = NO;
        [p addSubview:list];
        for (NSUInteger i = 0; i < rows.count; i++) {
            NSDictionary *row = rows[i];
            UIView *line = [[UIView alloc] initWithFrame:CGRectMake(0, 34 * i, 372, 32)];
            line.layer.cornerRadius = 10;
            if ([row[@"self"] boolValue])
                line.backgroundColor = [UIColor colorWithRed:.96 green:.78 blue:.42 alpha:.45];
            [list addSubview:line];
            put(line, 0, row[@"place"], CGRectMake(6, 0, 48, 32), NO, NSTextAlignmentLeft);
            put(line, 0, row[@"name"], CGRectMake(60, 0, left - 64, 32), NO, NSTextAlignmentLeft);
            NSArray *cells = row[@"cells"];
            for (NSUInteger j = 0; j < cells.count; j++)
                put(line, 0, cells[j], CGRectMake(left + cell * j, 0, cell - 6, 32), NO, NSTextAlignmentRight);
        }
        y += body;
    }
    if (table[@"note"]) {
        UILabel *note = label(p, CGRectMake(16, y + 2, 372, 38), 13, NO);
        note.textColor = pine();
        note.numberOfLines = 2;
        note.text = table[@"note"];
        y += 42;
    }
    _next = nil;
    if (next || again) {
        UIButton *b = [self button:p
                              text:r[@"again"]
                              rect:CGRectMake(16, y + 8, 372, 50)
                             color:berry()
                               key:again ? @"raceAgain" : @"nextRace"];
        if (!again)
            _next = b;
        y += 62;
    }
    [self button:p text:@"Back to Resort" rect:CGRectMake(16, y + 6, 372, 48) color:pine() key:@"picker"];
}
- (void)wardrobe {
    UIView *p = [self sheet:@"Outfits & gold stamps"];
    NSArray *unlocked = _hud[@"book"][@"unlocked"];
    NSArray *names = @[
        @"Evergreen Classic", @"Crimson Hearth", @"Aurora Knit", @"Golden Starlight", @"Glacier Frost",
        @"Timber Explorer"
    ];
    label(p, CGRectMake(20, 78, 508, 40), 19, YES).text =
        [NSString stringWithFormat:@"%@ of 6 stamps earned", @([_hud[@"book"][@"stamps"] count])];
    for (int i = 0; i < 6; i++) {
        BOOL open = (NSUInteger)i < unlocked.count;
        NSString *title =
            open ? names[i] : [NSString stringWithFormat:@"%@   ·   %d stamps", names[i], i - 1];
        UIButton *b = [self button:p
                              text:title
                              rect:CGRectMake(70, 135 + 60 * i, 408, 50)
                             color:open ? (i == _outfit ? berry() : pine()) : glass()
                               key:@"outfit"];
        b.tag = i;
        b.enabled = open;
        b.alpha = open ? 1 : .53;
    }
    UILabel *info = label(p, CGRectMake(22, 496, 504, 62), 16, YES);
    info.numberOfLines = 2;
    info.text = @"Complete challenges on different days to earn stamps.\nSelect Classic to see the coat, "
                @"scarf and hat colors.";
    [self button:p text:@"Done" rect:CGRectMake(100, 575, 348, 50) color:berry() key:@"close"];
}
- (void)showResults {
    [_results removeFromSuperview];
    UIView *p = _results = [[UIView alloc] initWithFrame:CGRectMake(570, 97, 396, 574)];
    p.backgroundColor = cream();
    roundView(p, 27);
    [self.view addSubview:p];
    label(p, CGRectMake(16, 18, 364, 32), 16, YES).text =
        [NSString stringWithFormat:@"%@    ·    %.0f ft", [_rides[_ride] capitalizedString],
                                   [_hud[@"meters"] doubleValue] * 3.28084];
    label(p, CGRectMake(15, 53, 366, 56), 37, YES).text =
        [NSString stringWithFormat:@"%@ points", _hud[@"points"]];
    UIImageView *postcard = [[UIImageView alloc] initWithFrame:CGRectMake(31, 118, 334, 176)];
    postcard.contentMode = UIViewContentModeScaleAspectFill;
    roundView(postcard, 12);
    if ([_scene respondsToSelector:@selector(snapshot)]) {
        // Only capture on finish so the synchronous readback cannot stall a run.
        UIImage *frame = [_scene snapshot];
        if (frame) {
            UIGraphicsBeginImageContextWithOptions(CGSizeMake(334, 176), YES, 1);
            [frame drawInRect:CGRectMake(0, -37, 334, 250)];
            postcard.image = UIGraphicsGetImageFromCurrentImageContext();
            UIGraphicsEndImageContext();
        }
    }
    if (!postcard.image)
        postcard.image = art(@"map0");
    [p addSubview:postcard];
    label(p, CGRectMake(20, 299, 356, 24), 16, YES).text =
        [NSString stringWithFormat:@"%@ tricks    ·    %.1f ft high    ·    %.1f s", _hud[@"tricks"],
                                   [_hud[@"peak"] doubleValue] * 3.28084, [_hud[@"time"] doubleValue]];
    UILabel *achievements = label(p, CGRectMake(23, 325, 350, 55), 15, YES);
    achievements.numberOfLines = 2;
    achievements.text = _hud[@"award"] ? [@"Unlocked " stringByAppendingString:_hud[@"award"]]
                                       : [_hud[@"badges"] componentsJoinedByString:@"  ·  "];
    if ([_hud[@"replay"] boolValue])
        [self button:p
                text:@"Replay best trick  ·  0.4×"
                rect:CGRectMake(58, 383, 280, 43)
               color:pine()
                 key:@"replay"];
    [self button:p text:@"Drop In Again" rect:CGRectMake(30, 438, 336, 54) color:berry() key:@"start"];
    [self button:p text:@"Change ride" rect:CGRectMake(30, 503, 162, 48) color:pine() key:@"picker"];
    [self button:p text:@"Leaderboard" rect:CGRectMake(204, 503, 162, 48) color:pine() key:@"scores"];
}
- (void)mapSheet {
    UIView *panel = [self sheet:@"Trail map"];
    UIImageView *map = [[UIImageView alloc]
        initWithImage:art(@[ @"map0", @"map2", @"map3", @"map4", @"map5", @"map1" ][_start])];
    map.frame = CGRectMake(74, 76, 400, 352);
    [panel addSubview:map];
    for (int i = 0; i < 6; i++) {
        UIButton *b = [self button:panel
                              text:_trailNames[i]
                              rect:CGRectMake(26 + i % 2 * 252, 450 + i / 2 * 56, 244, 48)
                             color:_start == i ? berry() : pine()
                               key:@"trail"];
        b.tag = i;
    }
}
- (void)guide {
    UIView *panel = [self sheet:@"How to ride"];
    UILabel *l = label(panel, CGRectMake(42, 90, 464, 470), 20, YES);
    l.numberOfLines = 0;
    l.text = @"Drag anywhere to steer. Tap to jump, then tap again to spin. Flick up or down in the air to "
             @"flip. Hold Grab and slide your thumb to change grabs.\n\nHold the right pad to tuck, push or "
             @"throttle. Use the left pad for a signature move. Hold Brake to stop.\n\nTap the map for "
             @"altitude and trail forks. Visit the village for cocoa, fishing and the Summit Express. "
             @"Triple-tap your rider to jump off a chair.\n\nDrop a rope from a snowmobile. A nearby rider "
             @"can grab the handle and let go to launch.\n\nOn Race Mountain, choose one race or both for the Grand "
             @"Prix Cup. Ride through a gift, then tap its button to use it. Lift off the crests of the Hollow "
             @"Summit, and drift the corners for a boost.";
    [self button:panel text:@"Got it" rect:CGRectMake(94, 566, 360, 54) color:berry() key:@"close"];
}
- (void)village {
    UIView *panel = [self sheet:[_hud[@"wild"] boolValue] ? @"Aurora Helipad" : @"Base Village"];
    BOOL wild = [_hud[@"wild"] boolValue];
    NSArray *keys = wild ? @[ @"aurora", @"home" ]
                         : @[ @"lift", @"lodge", @"fishing", @"snowcat", @"aurora", @"scores", @"finish" ];
    NSArray *titles = wild ? @[ @"Heli-Drop to Summit", @"Fly to Starlight Hill" ] : @[
        @"Ride Chairlift", @"Enter Lodge", @"Ice Fishing", @"Snowcat → Race Mountain", @"Heli-Drop",
        @"Family Leaderboard", @"Finish run"
    ];
    for (NSUInteger i = 0; i < keys.count; i++) {
        if (i == 6 && [_hud[@"d"] doubleValue] < 2550)
            continue;
        [self button:panel
                text:titles[i]
                rect:CGRectMake(68, 99 + 70 * i, 412, 54)
               color:i ? pine() : berry()
                 key:keys[i]];
    }
}
- (void)mergeScores:(NSArray *)rows {
    NSUserDefaults *ud = NSUserDefaults.standardUserDefaults;
    NSMutableDictionary *best = [NSMutableDictionary dictionary];
    for (NSDictionary *row in
         [(rows ?: @[]) arrayByAddingObjectsFromArray:[ud arrayForKey:@"bestScores"] ?: @[]]) {
        if (![row isKindOfClass:NSDictionary.class] || ![row[@"name"] isKindOfClass:NSString.class] ||
            ![row[@"score"] isKindOfClass:NSNumber.class])
            continue;
        NSString *key = [row[@"name"] lowercaseString];
        if (!best[key] || [best[key][@"score"] doubleValue] < [row[@"score"] doubleValue])
            best[key] = @{@"name" : row[@"name"], @"score" : row[@"score"]};
    }
    NSArray *rank = [best.allValues
        sortedArrayUsingDescriptors:@[ [NSSortDescriptor sortDescriptorWithKey:@"score" ascending:NO] ]];
    [ud setObject:[rank subarrayWithRange:NSMakeRange(0, MIN(rank.count, 100))] forKey:@"bestScores"];
}
- (void)loadGhost {
    NSDictionary *run = _entry;
    if (run)
        [_mp loadGhost:run
            completion:^(NSDictionary *ghost) {
                if (self->_entry == run && self->_ghost)
                    [self->_model action:@"opponent" arguments:@[ ghost ]];
            }];
}
- (void)saveScore {
    NSMutableDictionary *entry = [(
        _entry
            ?: @{@"name" : _mp.playerName, @"ride" : _rides[_ride], @"run" : @"summit", @"daily" : @(_daily)})
        mutableCopy];
    entry[@"score"] = @(llround([_hud[@"points"] doubleValue]));
    entry[@"tricks"] = _hud[@"tricks"] ?: @0;
    entry[@"time"] = _hud[@"time"] ?: @0;
    entry[@"stamp"] = _hud[@"stamp"];
    if (_mp.enabled) {
        NSDictionary *path = _model.ghostPath;
        if (path)
            [_mp saveGhost:@{@"path" : path[@"path"], @"name" : entry[@"name"], @"ride" : entry[@"ride"]}];
    }
    [self mergeScores:@[ entry ]];
    [_mp leaderboard:entry
          completion:^(NSArray *scores) {
              if (scores)
                  [self mergeScores:scores];
          }];
}
- (void)list:(BOOL)party {
    UIView *panel = [self sheet:party ? @"Riding party" : @"Family Leaderboard"];
    UIScrollView *list = [[UIScrollView alloc] initWithFrame:CGRectMake(24, 84, 500, 482)];
    [panel addSubview:list];
    void (^refresh)(void) = ^{
        for (UIView *v in list.subviews)
            [v removeFromSuperview];
        NSArray *rows =
            party ? self->_hud[@"peers"] : [NSUserDefaults.standardUserDefaults arrayForKey:@"bestScores"];
        int n = 0;
        if (party)
            label(list, CGRectMake(0, 52 * n++, 500, 48), 20, YES).text =
                [NSString stringWithFormat:@"%@ (you)  ·  %@", self->_mp.playerName, self->_mp.statusText];
        for (NSDictionary *r in rows) {
            UILabel *line = label(list, CGRectMake(10, n * 52, 480, 48), 19, YES);
            n++;
            line.text =
                party ? [NSString stringWithFormat:@"%@    %@   •   %@", r[@"name"], r[@"ride"],
                                                   [r[@"lodge"] isKindOfClass:NSDictionary.class]
                                                       ? @"Lodge"
                                                       : r[@"mountain"]]
                      : [NSString stringWithFormat:@"%d.    %@      %@ pts", n, r[@"name"], r[@"score"]];
        }
        if (!n)
            label(list, CGRectMake(0, 80, 500, 60), 20, YES).text = @"Finish a run to post the first score.";
        list.contentSize = CGSizeMake(500, 52 * n);
    };
    refresh();
    if (!party)
        [_mp leaderboard:nil
              completion:^(NSArray *rows) {
                  if (rows) {
                      [self mergeScores:rows];
                      refresh();
                  }
              }];
    [self button:panel
            text:_mp.enabled ? @"Multiplayer settings" : @"Connect to family"
            rect:CGRectMake(84, 576, 380, 48)
           color:pine()
             key:@"connect"];
}
- (void)editName {
    UIAlertController *dialog = [UIAlertController alertControllerWithTitle:@"Rider name"
                                                                    message:nil
                                                             preferredStyle:UIAlertControllerStyleAlert];
    [dialog addTextFieldWithConfigurationHandler:^(UITextField *tf) {
        tf.text = self->_mp.playerName;
    }];
    [dialog
        addAction:[UIAlertAction
                      actionWithTitle:@"Save"
                                style:UIAlertActionStyleDefault
                              handler:^(UIAlertAction *a) {
                                  NSString *name = [dialog.textFields.firstObject.text
                                      stringByTrimmingCharactersInSet:NSCharacterSet
                                                                          .whitespaceAndNewlineCharacterSet];
                                  if (name.length > 0 && name.length <= 60) {
                                      self->_mp.playerName = name;
                                      [self->_mp saveName];
                                      [self->_model action:@"join" arguments:@[ name ]];
                                  }
                                  [self showMenu];
                              }]];
    [dialog addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:dialog animated:YES completion:nil];
}
- (void)tap:(UIButton *)b {
    NSString *key = b.accessibilityIdentifier;
    if ([key isEqual:@"close"]) {
        [self close];
        return;
    }
    if ([key isEqual:@"menu"]) {
        [self showMenu];
        return;
    }
    if ([key isEqual:@"scores"] || [key isEqual:@"party"]) {
        [self list:[key isEqual:@"party"]];
        return;
    }
    if ([key isEqual:@"race"]) {
        [self racePicker];
        return;
    }
    if ([key isEqual:@"table"]) {
        _table = b.tag;
        [self layStandings:_standings next:_next != nil];
        [self updateHUD];
        return;
    }
    if ([key isEqual:@"map"]) {
        [self mapSheet];
        return;
    }
    if ([key isEqual:@"guide"]) {
        [self guide];
        return;
    }
    if ([key isEqual:@"timer"]) {
        [self openParentTimerModal];
        return;
    }
    if ([key isEqual:@"connect"]) {
        [self close];
        [self openMultiplayerModal];
        return;
    }
    if ([key isEqual:@"name"]) {
        [self editName];
        return;
    }
    if ([key isEqual:@"daily"]) {
        _daily = !_daily;
        [self showMenu];
        return;
    }
    if ([key isEqual:@"ghost"]) {
        _ghost = !_ghost;
        if (_retry) {
            [_model action:@"setGhost" arguments:@[ @(_ghost) ]];
            if (_ghost)
                [self loadGhost];
        }
        [self showMenu];
        return;
    }
    if ([key isEqual:@"wardrobe"]) {
        [self wardrobe];
        return;
    }
    if ([key isEqual:@"outfit"]) {
        _outfit = b.tag;
        [_model action:@"outfit" arguments:@[ @(_outfit) ]];
        [self wardrobe];
        return;
    }
    if ([key isEqual:@"summit"]) {
        _start = 0;
        [self updatePicker];
        key = @"start";
    }
    if ([key isEqual:@"mode"]) {
        _mode = b.tag;
        [self showMenu];
        return;
    }
    if ([key isEqual:@"trail"]) {
        _start = b.tag;
        [self updatePicker];
        [self close];
        return;
    }
    if ([key isEqual:@"sound"]) {
        SHAudio *audio = SHAudio.sharedAudio;
        audio.muted = !audio.muted;
        icon(b, audio.muted ? @"mute" : @"sound");
        return;
    }
    if ([key isEqual:@"next"] || [key isEqual:@"previous"]) {
        [self cycle:[key isEqual:@"next"] ? 1 : -1];
        return;
    }
    if ([key isEqual:@"costume"]) {
        _suit = b.tag;
        [_model action:@"setCostume" arguments:@[ _suits[_suit] ]];
        [NSUserDefaults.standardUserDefaults setInteger:_suit forKey:@"costume"];
        [self updatePicker];
        return;
    }
    if ([key isEqual:@"extra"]) {
        if (_hud[@"travel"])
            key = @"skipTravel";
        else if (_hud[@"prix"])
            key = [_hud[@"race"][@"gate"] boolValue] ? @"readyRace" : @"throwBall";
        else if ([_hud[@"d"] doubleValue] >= 2400) {
            [self village];
            return;
        } else
            key = @"fishing";
    }
    [self close];
    if ([key isEqual:@"exit"])
        key = (_hud[@"lodge"] || _hud[@"fishing"]) ? @"stepOutside" : @"picker";
    if ([key isEqual:@"rope"])
        key = [_hud[@"tow"][@"canGrab"] boolValue] || _hud[@"tow"][@"towedByName"] ? @"toggleTowHold"
                                                                                   : @"toggleRope";
    if ([key isEqual:@"activity"])
        key = @"activityAction";
    if ([key isEqual:@"start"]) {
        _saved = NO;
        _entry = @{
            @"name" : _mp.playerName,
            @"ride" : _rides[_ride],
            @"run" : _starts[_start],
            @"daily" : @(_daily)
        };
        [_model action:@"start" arguments:@[ _starts[_start], @(_mode), @(_daily), @(_ghost) ]];
        if (_ghost)
            [self loadGhost];
    } else if ([key isEqual:@"picker"]) {
        _saved = NO;
        _entry = nil;
        [_model action:@"reset" arguments:@[ @NO ]];
    } else if ([key isEqual:@"enterRace"] || [key isEqual:@"raceAgain"]) {
        _saved = NO;
        _entry = nil;
        _lastRace =
            [key isEqual:@"enterRace"] ? _races[b.tag][@"id"] : _standings[@"choice"] ?: @"classic";
        [_model action:@"enterRace" arguments:@[ _lastRace, @(_ai) ]];
    } else if ([key isEqual:@"watch"])
        [_model action:@"watchLive" arguments:@[]];
    else if ([key isEqual:@"brake"])
        [_model action:@"brake" arguments:@[ @YES ]];
    else if ([key isEqual:@"lodge"] || [key isEqual:@"fishing"]) {
        if (!_entry || _hud[@"prix"] || [_hud[@"wild"] boolValue] || _saved) {
            _saved = NO;
            _entry = @{
                @"name" : _mp.playerName,
                @"ride" : _rides[_ride],
                @"run" : @"summit",
                @"daily" : @(_daily)
            };
        }
        [_model action:@"visit" arguments:@[ key ]];
    } else if ([@[ @"lift", @"home", @"aurora", @"snowcat" ] containsObject:key])
        [_model action:@"travel" arguments:@[ key ]];
    else
        [_model action:key arguments:@[]];
}
- (void)buildLockOverlay {
    self.lockOverlay = [[UIView alloc] initWithFrame:self.view.bounds];
    self.lockOverlay.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.lockOverlay.backgroundColor = [UIColor colorWithRed:0.06 green:0.10 blue:0.18 alpha:0.95];
    self.lockOverlay.hidden = YES;

    UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(120, 250, 784, 100)];
    lbl.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    lbl.numberOfLines = 2;
    lbl.textAlignment = NSTextAlignmentCenter;
    lbl.textColor = [UIColor whiteColor];
    lbl.font = [UIFont boldSystemFontOfSize:30];
    lbl.text = @"Time's Up for Today!\nGreat sledding on Starlight Hill.";
    [self.lockOverlay addSubview:lbl];

    UIButton *unlock = [self pillButtonWithTitle:@"Parent Unlock (PIN)"
                                              bg:[UIColor colorWithRed:0.20 green:0.52 blue:0.86 alpha:1.0]
                                           frame:CGRectMake(402, 380, 220, 50)
                                          action:@selector(openParentTimerModal)];
    [self.lockOverlay addSubview:unlock];
    [self.view addSubview:self.lockOverlay];
}

- (void)openMultiplayerModal {
    self.pausedGame = !self.racingOnline;
    SHMultiplayer *mp = [SHMultiplayer sharedClient];
    UIAlertController *ac =
        [UIAlertController alertControllerWithTitle:@"Starlight Hill Multiplayer"
                                            message:@"Join live family riders on christmascanvas.spleckt.com "
                                                    @"(Cloudflare cross-play)."
                                     preferredStyle:UIAlertControllerStyleAlert];
    [ac addTextFieldWithConfigurationHandler:^(UITextField *tf) {
        tf.placeholder = @"Player Name";
        tf.text = mp.playerName;
    }];
    BOOL hasSaved = mp.hasSavedPassword;
    [ac addTextFieldWithConfigurationHandler:^(UITextField *tf) {
        tf.placeholder = hasSaved ? @"Saved in Keychain (leave blank to reuse)" : @"Family Site Password";
        tf.secureTextEntry = YES;
    }];

    [ac addAction:
            [UIAlertAction
                actionWithTitle:@"Connect Live"
                          style:UIAlertActionStyleDefault
                        handler:^(UIAlertAction *a) {
                            NSString *name = ac.textFields[0].text;
                            NSString *pass = ac.textFields[1].text;
                            if (name.length > 60)
                                name = mp.playerName;
                            if (name.length)
                                [self->_model action:@"join" arguments:@[ name ]];
                            [mp connectWithPassword:pass
                                         playerName:name
                                         completion:^(BOOL ok, NSString *msg) {
                                             if (!ok) {
                                                 UIAlertController *err = [UIAlertController
                                                     alertControllerWithTitle:@"Multiplayer"
                                                                      message:msg
                                                               preferredStyle:UIAlertControllerStyleAlert];
                                                 [err addAction:[UIAlertAction
                                                                    actionWithTitle:@"OK"
                                                                              style:UIAlertActionStyleDefault
                                                                            handler:nil]];
                                                 [self presentViewController:err animated:YES completion:nil];
                                             }
                                         }];
                            self.pausedGame = NO;
                        }]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Play Offline (Solo)"
                                           style:UIAlertActionStyleDefault
                                         handler:^(UIAlertAction *a) {
                                             [mp disconnectForSolo];
                                             self.pausedGame = NO;
                                         }]];
    if (hasSaved) {
        [ac addAction:[UIAlertAction actionWithTitle:@"Sign Out (Forget Password)"
                                               style:UIAlertActionStyleDestructive
                                             handler:^(UIAlertAction *a) {
                                                 [mp signOut];
                                                 self.pausedGame = NO;
                                             }]];
    }
    [ac addAction:[UIAlertAction actionWithTitle:@"Cancel"
                                           style:UIAlertActionStyleCancel
                                         handler:^(UIAlertAction *a) {
                                             self.pausedGame = NO;
                                         }]];
    [self presentViewController:ac animated:YES completion:nil];
}

- (void)onTimeLimitUpdate {
    TimeLimitManager *tl = [TimeLimitManager sharedManager];
    [self.timerButton setTitle:[tl formattedRemainingTime] forState:UIControlStateNormal];
    if (tl.shouldLockAppNow) {
        [self.view bringSubviewToFront:self.lockOverlay];
        self.lockOverlay.hidden = NO;
    }
}

- (void)openParentTimerModal {
    self.pausedGame = !self.racingOnline;
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Parent Timer"
                                                                message:@"Enter Parent PIN"
                                                         preferredStyle:UIAlertControllerStyleAlert];
    [ac addTextFieldWithConfigurationHandler:^(UITextField *tf) {
        tf.placeholder = @"PIN";
        tf.secureTextEntry = YES;
        tf.keyboardType = UIKeyboardTypeNumberPad;
    }];
    [ac addAction:[UIAlertAction actionWithTitle:@"+15 Min"
                                           style:UIAlertActionStyleDefault
                                         handler:^(UIAlertAction *a) {
                                             if ([[TimeLimitManager sharedManager]
                                                     verifyParentPIN:ac.textFields[0].text]) {
                                                 [[TimeLimitManager sharedManager] grantBonusMinutes:15];
                                                 self.lockOverlay.hidden = YES;
                                             }
                                             self.pausedGame = NO;
                                         }]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Reset Today"
                                           style:UIAlertActionStyleDefault
                                         handler:^(UIAlertAction *a) {
                                             if ([[TimeLimitManager sharedManager]
                                                     verifyParentPIN:ac.textFields[0].text]) {
                                                 [[TimeLimitManager sharedManager] resetTodayUsage];
                                                 self.lockOverlay.hidden = YES;
                                             }
                                             self.pausedGame = NO;
                                         }]];
    [ac addAction:[UIAlertAction actionWithTitle:@"Cancel"
                                           style:UIAlertActionStyleCancel
                                         handler:^(UIAlertAction *a) {
                                             self.pausedGame = NO;
                                         }]];
    [self presentViewController:ac animated:YES completion:nil];
}

@end
