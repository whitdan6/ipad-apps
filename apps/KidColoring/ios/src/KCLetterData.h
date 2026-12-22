#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

/** One stroke: ordered points in normalized 0..1 board coords. Start = first point (green dot). */
@interface KCLetterStroke : NSObject
@property (nonatomic, copy) NSArray *points; // NSValue CGPoint
@end

/** Capital + lowercase for one alphabet letter, stroke-order for kids handwriting. */
@interface KCLetterForm : NSObject
@property (nonatomic, copy) NSString *glyph;      // @"A" or @"a"
@property (nonatomic, assign) BOOL isCapital;
@property (nonatomic, copy) NSArray *strokes;     // KCLetterStroke*
@end

@interface KCLetterLesson : NSObject
@property (nonatomic, copy) NSString *letter;     // @"A".."Z"
@property (nonatomic, strong) KCLetterForm *capital;
@property (nonatomic, strong) KCLetterForm *lowercase;
@end

@interface KCLetterData : NSObject
/** 26 lessons A–Z with capital then lowercase stroke orders. */
+ (NSArray<KCLetterLesson *> *)allLessons;
+ (KCLetterLesson *)lessonAtIndex:(NSInteger)idx;
@end
