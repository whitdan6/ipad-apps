#import "SCLibrary.h"

@implementation SCLibrary {
    NSDictionary *_catalog;
}

+ (instancetype)sharedLibrary {
    static SCLibrary *inst = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        inst = [[SCLibrary alloc] init];
    });
    return inst;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        NSString *path = [[self contentRoot] stringByAppendingPathComponent:@"catalog.json"];
        NSData *data = [NSData dataWithContentsOfFile:path];
        if (data) {
            _catalog = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
        }
        if (![_catalog isKindOfClass:[NSDictionary class]]) {
            _catalog = @{@"volumes": @[]};
        }
    }
    return self;
}

- (NSString *)contentRoot {
    NSString *shared = @"/var/mobile/Library/Scriptures/content";
    if ([[NSFileManager defaultManager] fileExistsAtPath:[shared stringByAppendingPathComponent:@"catalog.json"]]) {
        return shared;
    }
    return [[[NSBundle mainBundle] bundlePath] stringByAppendingPathComponent:@"content"];
}

- (NSArray *)volumes {
    NSArray *volumes = _catalog[@"volumes"];
    return [volumes isKindOfClass:[NSArray class]] ? volumes : @[];
}

- (NSDictionary *)volumeWithId:(NSString *)volumeId {
    for (NSDictionary *volume in [self volumes]) {
        if ([volume[@"id"] isEqualToString:volumeId]) return volume;
    }
    return nil;
}

- (NSDictionary *)placeForFile:(NSString *)relative {
    if (relative.length == 0) return nil;
    for (NSDictionary *volume in [self volumes]) {
        NSString *kind = volume[@"kind"] ?: @"scripture";
        if ([kind isEqualToString:@"music"]) {
            for (NSDictionary *song in volume[@"songs"]) {
                if ([song[@"file"] isEqualToString:relative]) {
                    return @{
                        @"volume": volume[@"id"] ?: @"",
                        @"title": song[@"title"] ?: @"Read",
                        @"file": relative,
                        @"kind": @"music"
                    };
                }
            }
            continue;
        }
        for (NSDictionary *book in volume[@"books"]) {
            for (NSDictionary *chapter in book[@"chapters"]) {
                if ([chapter[@"file"] isEqualToString:relative]) {
                    return @{
                        @"volume": volume[@"id"] ?: @"",
                        @"title": chapter[@"title"] ?: @"Read",
                        @"file": relative,
                        @"kind": kind
                    };
                }
            }
        }
    }
    return nil;
}

- (NSString *)pathForFile:(NSString *)relative {
    if (relative.length == 0) return nil;
    return [[self contentRoot] stringByAppendingPathComponent:relative];
}

- (NSString *)placeKey:(NSDictionary *)place {
    NSString *file = place[@"file"] ?: @"";
    return file;
}

- (void)rememberPlace:(NSDictionary *)place {
    if (place.count == 0) return;
    [[NSUserDefaults standardUserDefaults] setObject:place forKey:@"sc_last_place"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (NSDictionary *)lastPlace {
    id place = [[NSUserDefaults standardUserDefaults] objectForKey:@"sc_last_place"];
    return [place isKindOfClass:[NSDictionary class]] ? place : nil;
}

- (NSMutableArray *)mutableBookmarks {
    id saved = [[NSUserDefaults standardUserDefaults] objectForKey:@"sc_bookmarks"];
    if ([saved isKindOfClass:[NSArray class]]) return [saved mutableCopy];
    return [NSMutableArray array];
}

- (void)toggleBookmark:(NSDictionary *)place {
    NSMutableArray *items = [self mutableBookmarks];
    NSString *key = [self placeKey:place];
    NSInteger found = NSNotFound;
    for (NSInteger i = 0; i < (NSInteger)items.count; i++) {
        if ([[self placeKey:items[i]] isEqualToString:key]) {
            found = i;
            break;
        }
    }
    if (found == NSNotFound) [items addObject:place];
    else [items removeObjectAtIndex:found];
    [[NSUserDefaults standardUserDefaults] setObject:items forKey:@"sc_bookmarks"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (BOOL)isBookmarked:(NSDictionary *)place {
    NSString *key = [self placeKey:place];
    for (NSDictionary *item in [self bookmarks]) {
        if ([[self placeKey:item] isEqualToString:key]) return YES;
    }
    return NO;
}

- (NSArray *)bookmarks {
    return [self mutableBookmarks];
}

@end
