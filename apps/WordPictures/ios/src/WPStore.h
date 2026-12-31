#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

extern NSString * const kWPContentRoot;

@interface WPExample : NSObject
@property (nonatomic, copy) NSString *word;
@property (nonatomic, copy) NSString *gloss;
@property (nonatomic, copy) NSString *voice;
@property (nonatomic, copy) NSString *hear;
@end

@interface WPLesson : NSObject
@property (nonatomic, copy) NSString *lessonId;
@property (nonatomic, copy) NSString *kind;
@property (nonatomic, copy) NSString *part;
@property (nonatomic, copy) NSString *meaning;
@property (nonatomic, copy) NSString *story;
@property (nonatomic, copy) NSString *artName;
@property (nonatomic, copy) NSString *voice;
@property (nonatomic, copy) NSString *say;
@property (nonatomic, strong) NSArray *examples;
@end

@interface WPStore : NSObject
+ (instancetype)shared;
- (BOOL)contentReady;
- (NSArray *)lessonsOfKind:(NSString *)kind;
- (NSArray *)allLessons;
- (WPLesson *)lessonWithId:(NSString *)lessonId;
- (UIImage *)artForLesson:(WPLesson *)lesson;
- (void)markLearned:(NSString *)lessonId;
- (BOOL)isLearned:(NSString *)lessonId;
- (NSInteger)learnedCount;
@end
