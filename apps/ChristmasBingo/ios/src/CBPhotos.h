#import <UIKit/UIKit.h>

@interface CBPhotos : NSObject

+ (NSInteger)maxPhotoCount;
+ (NSArray<NSString *> *)localPhotoSlugs;
+ (NSArray<NSString *> *)sessionPhotoSlugs;
+ (NSArray<NSString *> *)activePhotoSlugs;
+ (NSInteger)photoRevision;

+ (BOOL)saveLocalPhoto:(UIImage *)image;
+ (void)clearLocalPhotos;
+ (void)clearSessionPhotos;
+ (BOOL)saveSessionPhotoData:(NSData *)data slug:(NSString *)slug;

+ (NSString *)pathForSlug:(NSString *)slug;
+ (UIImage *)imageForSlug:(NSString *)slug;
+ (NSData *)dataForSlug:(NSString *)slug;
+ (NSData *)servedPhotoDataForSlug:(NSString *)slug;

@end
