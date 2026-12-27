#import <Foundation/Foundation.h>

@interface KCSpeechHelper : NSObject
+ (instancetype)shared;
/** Play recorded clips: letter name, then phonetic letter sound, then creature name. */
- (void)speakLetter:(NSString *)letter creatureName:(NSString *)creatureName;
- (void)stop;
@end
