#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

// Grid mazes: 0 = wall (impassable), 1 = corridor.
@interface KCMazeModel : NSObject
@property (nonatomic, copy) NSString *name;
@property (nonatomic, assign) NSInteger cols;
@property (nonatomic, assign) NSInteger rows;
@property (nonatomic, strong) NSMutableData *cells; // rows*cols bytes
@property (nonatomic, assign) NSInteger startCol;
@property (nonatomic, assign) NSInteger startRow;
@property (nonatomic, assign) NSInteger endCol;
@property (nonatomic, assign) NSInteger endRow;
- (BOOL)isCorridorAtCol:(NSInteger)c row:(NSInteger)r;
- (BOOL)canMoveFromCol:(NSInteger)c row:(NSInteger)r toCol:(NSInteger)nc row:(NSInteger)nr;
+ (NSArray<KCMazeModel *> *)allMazes;
@end
