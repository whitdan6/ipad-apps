#import <Foundation/Foundation.h>

extern NSString * const LPDownloadManagerDidChangeNotification;

@interface LPDownloadManager : NSObject
+ (instancetype)sharedManager;
- (NSArray *)downloads;
- (NSDictionary *)downloadForMediaPath:(NSString *)mediaPath;
- (NSURL *)localURLForMediaPath:(NSString *)mediaPath;
- (void)downloadMetadata:(NSDictionary *)metadata token:(NSString *)token completion:(void (^)(NSString *message))completion;
- (void)removeDownload:(NSDictionary *)download;
@end
