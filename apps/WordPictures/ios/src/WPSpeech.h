#import <Foundation/Foundation.h>

@interface WPSpeech : NSObject
+ (instancetype)shared;
- (void)playClip:(NSString *)name;
- (void)playClips:(NSArray *)names;
- (void)stop;
@end
