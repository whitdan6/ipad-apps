#import "LPDownloadManager.h"

static NSString * const LPDownloadServer = @"192.168.1.10:32400";
NSString * const LPDownloadManagerDidChangeNotification = @"LPDownloadManagerDidChangeNotification";

@interface LPDownloadManager () <NSURLSessionDownloadDelegate>
@property (nonatomic, strong) NSMutableArray *records;
@property (nonatomic, strong) NSMutableDictionary *taskRecords;
@property (nonatomic, strong) NSMutableDictionary *lastPercentByTask;
@property (nonatomic, strong) NSURLSession *session;
@end

@implementation LPDownloadManager

+ (instancetype)sharedManager { static LPDownloadManager *manager; static dispatch_once_t once; dispatch_once(&once, ^{ manager = [[self alloc] initPrivate]; }); return manager; }
- (id)init { return [LPDownloadManager sharedManager]; }
- (id)initPrivate {
    self = [super init];
    if (self) {
        NSArray *saved = [NSArray arrayWithContentsOfFile:[self manifestPath]];
        self.records = saved ? [saved mutableCopy] : [NSMutableArray array];
        self.taskRecords = [NSMutableDictionary dictionary];
        self.lastPercentByTask = [NSMutableDictionary dictionary];
        self.session = [NSURLSession sessionWithConfiguration:[NSURLSessionConfiguration defaultSessionConfiguration] delegate:self delegateQueue:[NSOperationQueue mainQueue]];
    }
    return self;
}
- (NSString *)downloadsDirectory { NSString *documents = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES)[0]; NSString *directory = [documents stringByAppendingPathComponent:@"LegacyPlexDownloads"]; [[NSFileManager defaultManager] createDirectoryAtPath:directory withIntermediateDirectories:YES attributes:nil error:nil]; return directory; }
- (NSString *)manifestPath { return [[self downloadsDirectory] stringByAppendingPathComponent:@"downloads.plist"]; }
- (void)notifyChange { [[NSNotificationCenter defaultCenter] postNotificationName:LPDownloadManagerDidChangeNotification object:self]; }
- (void)save { [self.records writeToFile:[self manifestPath] atomically:YES]; [self notifyChange]; }
- (NSArray *)downloads { return [self.records copy]; }
- (NSDictionary *)downloadForMediaPath:(NSString *)mediaPath { for (NSDictionary *record in self.records) if ([record[@"mediaPath"] isEqualToString:mediaPath]) return record; return nil; }
- (NSURL *)localURLForMediaPath:(NSString *)mediaPath { NSDictionary *record = [self downloadForMediaPath:mediaPath]; if (![record[@"state"] isEqualToString:@"complete"]) return nil; NSString *path = [[self downloadsDirectory] stringByAppendingPathComponent:record[@"filename"] ?: @""]; return [[NSFileManager defaultManager] fileExistsAtPath:path] ? [NSURL fileURLWithPath:path] : nil; }
- (NSString *)encoded:(NSString *)value { NSMutableCharacterSet *set = [[NSCharacterSet URLQueryAllowedCharacterSet] mutableCopy]; [set removeCharactersInString:@"&=+?#"]; return [value stringByAddingPercentEncodingWithAllowedCharacters:set]; }
- (void)downloadMetadata:(NSDictionary *)metadata token:(NSString *)token completion:(void (^)(NSString *))completion {
    NSString *mediaPath = [metadata[@"key"] isKindOfClass:[NSString class]] ? metadata[@"key"] : nil;
    if (!mediaPath.length) { if (completion) completion(@"This item has no Plex media key."); return; }
    NSDictionary *existing = [self downloadForMediaPath:mediaPath];
    if (existing) {
        if ([existing[@"state"] isEqualToString:@"failed"]) {
            [self removeDownload:existing];
        } else {
            if (completion) completion(@"This item is already downloaded or downloading.");
            return;
        }
    }
    NSString *type = metadata[@"type"];
    NSArray *media = [metadata[@"Media"] isKindOfClass:[NSArray class]] ? metadata[@"Media"] : nil; NSDictionary *firstMedia = media.count ? media[0] : nil; NSArray *parts = [firstMedia[@"Part"] isKindOfClass:[NSArray class]] ? firstMedia[@"Part"] : nil; NSDictionary *part = parts.count ? parts[0] : nil; NSString *partKey = [part[@"key"] isKindOfClass:[NSString class]] ? part[@"key"] : nil;
    if (!partKey.length) { if (completion) completion(@"Plex did not provide a downloadable file."); return; }
    NSString *extension = [[part[@"file"] pathExtension] lowercaseString];
    NSString *codec = [firstMedia[@"audioCodec"] isKindOfClass:[NSString class]] ? [firstMedia[@"audioCodec"] lowercaseString] : @"";
    if ([type isEqualToString:@"track"] && !([codec isEqualToString:@"mp3"] || [codec isEqualToString:@"aac"] || [codec isEqualToString:@"alac"] || [extension isEqualToString:@"mp3"] || [extension isEqualToString:@"m4a"] || [extension isEqualToString:@"aac"])) { if (completion) completion(@"This audio format needs Plex server conversion; it cannot be saved directly yet."); return; }
    if (!extension.length || extension.length > 5) extension = [type isEqualToString:@"track"] ? @"mp3" : @"mp4";
    NSString *separator = [partKey rangeOfString:@"?"].location == NSNotFound ? @"?" : @"&";
    NSString *urlText = [NSString stringWithFormat:@"http://%@%@%@X-Plex-Token=%@", LPDownloadServer, partKey, separator, [self encoded:token] ?: @""];
    NSMutableDictionary *record = [@{ @"mediaPath": mediaPath, @"title": metadata[@"title"] ?: @"Plex item", @"type": type ?: @"video", @"library": metadata[@"librarySectionTitle"] ?: @"Downloads", @"show": metadata[@"grandparentTitle"] ?: @"", @"season": metadata[@"parentTitle"] ?: @"", @"artist": metadata[@"grandparentTitle"] ?: @"", @"album": metadata[@"parentTitle"] ?: @"", @"filename": [NSString stringWithFormat:@"%@.%@", [[NSUUID UUID] UUIDString], extension], @"state": @"downloading", @"progress": @(0.0) } mutableCopy];
    [self.records addObject:record];
    [self save];
    NSURLSessionDownloadTask *task = [self.session downloadTaskWithURL:[NSURL URLWithString:urlText]];
    self.taskRecords[@(task.taskIdentifier)] = record;
    self.lastPercentByTask[@(task.taskIdentifier)] = @(-1);
    [task resume];
    if (completion) completion(@"Downloading to this iPad…");
}
- (void)URLSession:(NSURLSession *)session downloadTask:(NSURLSessionDownloadTask *)task didFinishDownloadingToURL:(NSURL *)location {
    NSMutableDictionary *record = self.taskRecords[@(task.taskIdentifier)];
    if (!record) return;
    NSString *destination = [[self downloadsDirectory] stringByAppendingPathComponent:record[@"filename"]];
    [[NSFileManager defaultManager] removeItemAtPath:destination error:nil];
    NSError *error = nil;
    [[NSFileManager defaultManager] moveItemAtURL:location toURL:[NSURL fileURLWithPath:destination] error:&error];
    if (error) {
        record[@"state"] = @"failed";
        record[@"error"] = error.localizedDescription ?: @"Could not save file.";
    } else {
        record[@"progress"] = @(1.0);
        record[@"state"] = @"complete";
    }
    [self.taskRecords removeObjectForKey:@(task.taskIdentifier)];
    [self.lastPercentByTask removeObjectForKey:@(task.taskIdentifier)];
    [self save];
}
- (void)URLSession:(NSURLSession *)session downloadTask:(NSURLSessionDownloadTask *)task didWriteData:(int64_t)bytesWritten totalBytesWritten:(int64_t)totalBytesWritten totalBytesExpectedToWrite:(int64_t)totalBytesExpectedToWrite {
    NSMutableDictionary *record = self.taskRecords[@(task.taskIdentifier)];
    if (!record || totalBytesExpectedToWrite <= 0) return;
    double progress = (double)totalBytesWritten / (double)totalBytesExpectedToWrite;
    NSInteger pct = (NSInteger)floor(progress * 100.0);
    NSInteger prevPct = [self.lastPercentByTask[@(task.taskIdentifier)] integerValue];
    record[@"progress"] = @(progress);
    if (pct != prevPct) {
        self.lastPercentByTask[@(task.taskIdentifier)] = @(pct);
        if (pct % 5 == 0) {
            [self save];
        } else {
            [self notifyChange];
        }
    }
}
- (void)URLSession:(NSURLSession *)session task:(NSURLSessionTask *)task didCompleteWithError:(NSError *)error {
    if (!error) return;
    NSMutableDictionary *record = self.taskRecords[@(task.taskIdentifier)];
    if (record) {
        record[@"state"] = @"failed";
        record[@"error"] = error.localizedDescription ?: @"Download failed.";
        [self.taskRecords removeObjectForKey:@(task.taskIdentifier)];
        [self.lastPercentByTask removeObjectForKey:@(task.taskIdentifier)];
        [self save];
    }
}
- (void)removeDownload:(NSDictionary *)download {
    NSString *filename = download[@"filename"];
    if (filename.length) [[NSFileManager defaultManager] removeItemAtPath:[[self downloadsDirectory] stringByAppendingPathComponent:filename] error:nil];
    [self.records removeObject:download];
    [self save];
}
@end
