#import "WPStore.h"

NSString * const kWPContentRoot = @"/var/mobile/Library/WordPictures";
static NSString * const kLearnedKey = @"wp_learned_ids";

@implementation WPExample
@end

@implementation WPLesson
@end

@interface WPStore ()
@property (nonatomic, strong) NSArray *lessons;
@end

@implementation WPStore

+ (instancetype)shared {
    static WPStore *s;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ s = [[WPStore alloc] init]; });
    return s;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        [self loadLessons];
    }
    return self;
}

- (BOOL)contentReady {
    NSString *path = [kWPContentRoot stringByAppendingPathComponent:@"lessons.json"];
    return [[NSFileManager defaultManager] fileExistsAtPath:path];
}

- (void)loadLessons {
    NSString *path = [kWPContentRoot stringByAppendingPathComponent:@"lessons.json"];
    NSData *data = [NSData dataWithContentsOfFile:path];
    if (!data) {
        self.lessons = @[];
        return;
    }
    id obj = [NSJSONSerialization JSONObjectWithData:data options:0 error:NULL];
    if (![obj isKindOfClass:[NSDictionary class]]) {
        self.lessons = @[];
        return;
    }
    NSArray *raw = [obj objectForKey:@"lessons"];
    NSMutableArray *out = [NSMutableArray array];
    if ([raw isKindOfClass:[NSArray class]]) {
        for (NSDictionary *d in raw) {
            if (![d isKindOfClass:[NSDictionary class]]) continue;
            WPLesson *lesson = [[WPLesson alloc] init];
            lesson.lessonId = [d objectForKey:@"id"];
            lesson.kind = [d objectForKey:@"kind"];
            lesson.part = [d objectForKey:@"part"];
            lesson.meaning = [d objectForKey:@"meaning"];
            lesson.story = [d objectForKey:@"story"];
            lesson.artName = [d objectForKey:@"art"];
            lesson.voice = [d objectForKey:@"voice"];
            lesson.say = [d objectForKey:@"say"];
            NSMutableArray *examples = [NSMutableArray array];
            for (NSDictionary *e in [d objectForKey:@"examples"]) {
                if (![e isKindOfClass:[NSDictionary class]]) continue;
                WPExample *ex = [[WPExample alloc] init];
                ex.word = [e objectForKey:@"word"];
                ex.gloss = [e objectForKey:@"gloss"];
                ex.voice = [e objectForKey:@"voice"];
                ex.hear = [e objectForKey:@"hear"];
                [examples addObject:ex];
            }
            lesson.examples = examples;
            if (lesson.lessonId.length) [out addObject:lesson];
        }
    }
    self.lessons = out;
}

- (NSArray *)allLessons {
    return self.lessons;
}

- (NSArray *)lessonsOfKind:(NSString *)kind {
    if (kind.length == 0) return self.lessons;
    NSMutableArray *out = [NSMutableArray array];
    for (WPLesson *lesson in self.lessons) {
        if ([lesson.kind isEqualToString:kind]) [out addObject:lesson];
    }
    return out;
}

- (WPLesson *)lessonWithId:(NSString *)lessonId {
    for (WPLesson *lesson in self.lessons) {
        if ([lesson.lessonId isEqualToString:lessonId]) return lesson;
    }
    return nil;
}

- (UIImage *)artForLesson:(WPLesson *)lesson {
    if (lesson.artName.length == 0) return nil;
    NSString *path = [[kWPContentRoot stringByAppendingPathComponent:@"art"] stringByAppendingPathComponent:lesson.artName];
    return [UIImage imageWithContentsOfFile:path];
}

- (NSMutableSet *)learnedSet {
    NSArray *saved = [[NSUserDefaults standardUserDefaults] arrayForKey:kLearnedKey];
    return [NSMutableSet setWithArray:saved ?: @[]];
}

- (void)markLearned:(NSString *)lessonId {
    if (lessonId.length == 0) return;
    NSMutableSet *set = [self learnedSet];
    [set addObject:lessonId];
    [[NSUserDefaults standardUserDefaults] setObject:[set allObjects] forKey:kLearnedKey];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (BOOL)isLearned:(NSString *)lessonId {
    return [[self learnedSet] containsObject:lessonId];
}

- (NSInteger)learnedCount {
    return (NSInteger)[self learnedSet].count;
}

@end
