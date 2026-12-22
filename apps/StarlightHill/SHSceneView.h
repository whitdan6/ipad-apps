#import <SceneKit/SceneKit.h>
#import "SHModels.h"

@interface SHSceneView : SCNView
@property(nonatomic, readonly) SHModels *mountain;
@property(nonatomic) BOOL walking;
- (void)setupStarlightScene:(NSString *)name;
@end
