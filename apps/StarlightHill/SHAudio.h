#import <Foundation/Foundation.h>

@interface SHAudio : NSObject

@property (nonatomic, assign) BOOL muted;

+ (instancetype)sharedAudio;

- (void)effect:(NSString *)name value:(double)value;
- (void)playJump;
- (void)playLand;
- (void)playCollect;
- (void)playTrick;

@end
