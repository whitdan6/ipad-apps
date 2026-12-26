#import "CBPhotos.h"

static NSInteger const CBMaxPhotos = 8;
static NSInteger sPhotoRevision = 1;

@implementation CBPhotos

+ (NSInteger)maxPhotoCount {
    return CBMaxPhotos;
}

+ (NSString *)docsDir {
    NSString *docs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    if (!docs.length) docs = @"/tmp";
    return docs;
}

+ (NSString *)localDir {
    NSString *dir = [[self docsDir] stringByAppendingPathComponent:@"BingoPhotos"];
    [[NSFileManager defaultManager] createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:nil];
    return dir;
}

+ (NSString *)sessionDir {
    NSString *dir = [[self docsDir] stringByAppendingPathComponent:@"BingoHostPhotos"];
    [[NSFileManager defaultManager] createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:nil];
    return dir;
}

+ (NSString *)slugAtIndex:(NSInteger)idx {
    return [NSString stringWithFormat:@"kid_photo_%ld", (long)idx];
}

+ (NSArray<NSString *> *)slugsInDir:(NSString *)dir {
    NSMutableArray *out = [NSMutableArray array];
    for (NSInteger i = 1; i <= CBMaxPhotos; i++) {
        NSString *slug = [self slugAtIndex:i];
        NSString *path = [dir stringByAppendingPathComponent:[slug stringByAppendingString:@".jpg"]];
        if ([[NSFileManager defaultManager] fileExistsAtPath:path]) {
            [out addObject:slug];
        }
    }
    return out;
}

+ (NSArray<NSString *> *)localPhotoSlugs {
    return [self slugsInDir:[self localDir]];
}

+ (NSArray<NSString *> *)sessionPhotoSlugs {
    return [self slugsInDir:[self sessionDir]];
}

+ (NSArray<NSString *> *)activePhotoSlugs {
    NSArray *session = [self sessionPhotoSlugs];
    if (session.count > 0) return session;
    return [self localPhotoSlugs];
}

+ (NSInteger)photoRevision {
    return sPhotoRevision;
}

+ (UIImage *)squareThumb:(UIImage *)image side:(CGFloat)side {
    if (!image) return nil;
    CGFloat w = image.size.width;
    CGFloat h = image.size.height;
    if (w < 1 || h < 1) return nil;
    CGFloat scale = MAX(side / w, side / h);
    CGSize sz = CGSizeMake(w * scale, h * scale);
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(side, side), YES, 1.0);
    [[UIColor whiteColor] setFill];
    UIRectFill(CGRectMake(0, 0, side, side));
    [image drawInRect:CGRectMake((side - sz.width) / 2.0, (side - sz.height) / 2.0, sz.width, sz.height)];
    UIImage *out = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return out;
}

+ (BOOL)saveLocalPhoto:(UIImage *)image {
    NSArray *existing = [self localPhotoSlugs];
    if ((NSInteger)existing.count >= CBMaxPhotos) return NO;
    UIImage *thumb = [self squareThumb:image side:220.0];
    if (!thumb) return NO;
    NSData *jpg = UIImageJPEGRepresentation(thumb, 0.72);
    if (!jpg.length) return NO;
    NSInteger next = 1;
    while (next <= CBMaxPhotos) {
        NSString *slug = [self slugAtIndex:next];
        if (![existing containsObject:slug]) break;
        next++;
    }
    if (next > CBMaxPhotos) return NO;
    NSString *path = [[[self localDir] stringByAppendingPathComponent:[self slugAtIndex:next]] stringByAppendingString:@".jpg"];
    BOOL ok = [jpg writeToFile:path atomically:YES];
    if (ok) sPhotoRevision++;
    return ok;
}

+ (void)clearLocalPhotos {
    NSFileManager *fm = [NSFileManager defaultManager];
    for (NSString *slug in [self localPhotoSlugs]) {
        NSString *path = [[[self localDir] stringByAppendingPathComponent:slug] stringByAppendingString:@".jpg"];
        [fm removeItemAtPath:path error:nil];
    }
    sPhotoRevision++;
}

+ (void)clearSessionPhotos {
    NSFileManager *fm = [NSFileManager defaultManager];
    for (NSString *slug in [self sessionPhotoSlugs]) {
        NSString *path = [[[self sessionDir] stringByAppendingPathComponent:slug] stringByAppendingString:@".jpg"];
        [fm removeItemAtPath:path error:nil];
    }
    sPhotoRevision++;
}

+ (BOOL)saveSessionPhotoData:(NSData *)data slug:(NSString *)slug {
    if (!data.length || slug.length == 0) return NO;
    NSString *path = [[[self sessionDir] stringByAppendingPathComponent:slug] stringByAppendingString:@".jpg"];
    BOOL ok = [data writeToFile:path atomically:YES];
    if (ok) sPhotoRevision++;
    return ok;
}

+ (NSString *)pathForSlug:(NSString *)slug {
    if (![slug hasPrefix:@"kid_photo_"]) return nil;
    NSString *session = [[[self sessionDir] stringByAppendingPathComponent:slug] stringByAppendingString:@".jpg"];
    if ([[NSFileManager defaultManager] fileExistsAtPath:session]) return session;
    NSString *local = [[[self localDir] stringByAppendingPathComponent:slug] stringByAppendingString:@".jpg"];
    if ([[NSFileManager defaultManager] fileExistsAtPath:local]) return local;
    return nil;
}

+ (UIImage *)imageForSlug:(NSString *)slug {
    NSString *path = [self pathForSlug:slug];
    if (!path) return nil;
    return [UIImage imageWithContentsOfFile:path];
}

+ (NSData *)dataForSlug:(NSString *)slug {
    NSString *path = [self pathForSlug:slug];
    if (!path) return nil;
    return [NSData dataWithContentsOfFile:path];
}

+ (NSData *)servedPhotoDataForSlug:(NSString *)slug {
    if (![slug hasPrefix:@"kid_photo_"]) return nil;
    NSString *local = [[[self localDir] stringByAppendingPathComponent:slug] stringByAppendingString:@".jpg"];
    if ([[NSFileManager defaultManager] fileExistsAtPath:local]) {
        return [NSData dataWithContentsOfFile:local];
    }
    return [self dataForSlug:slug];
}

@end
