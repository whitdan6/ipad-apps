#import <UIKit/UIKit.h>
#import "KCMazeModel.h"

@protocol KCMazeViewDelegate <NSObject>
- (void)mazeViewDidReachEnd:(id)mazeView;
- (void)mazeViewDidHitWall:(id)mazeView;
@end

@interface KCMazeView : UIView
@property (nonatomic, strong) KCMazeModel *maze;
@property (nonatomic, weak) id<KCMazeViewDelegate> delegate;
- (void)resetPlayer;
@end
