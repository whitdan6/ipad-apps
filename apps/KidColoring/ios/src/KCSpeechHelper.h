#import <Foundation/Foundation.h>

@interface KCSpeechHelper : NSObject
+ (instancetype)shared;
/** Speak letter name, then phonetic letter sound, then creature name. iOS 9 AVSpeech. */
- (void)speakLetter:(NSString *)letter creatureName:(NSString *)creatureName;
- (void)stop;
@end
