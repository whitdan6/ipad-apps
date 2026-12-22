#import <UIKit/UIKit.h>

enum {
    JNBBanVoid = 0,
    JNBBanSolid = 1,
    JNBBanWater = 2,
    JNBBanIce = 3,
    JNBBanSpring = 4,
    JNBScreenW = 400,
    JNBScreenH = 256,
    JNBMapW = 22,
    JNBMapH = 17
};

@interface JNBGob : NSObject
@property (nonatomic, assign, readonly) int count;
- (const uint8_t *)pixelsAt:(int)index;
- (int)widthAt:(int)index;
- (int)heightAt:(int)index;
- (int)hsXAt:(int)index;
- (int)hsYAt:(int)index;
@end

@interface JNBAssets : NSObject

@property (nonatomic, strong, readonly) UIImage *menuBackground;
@property (nonatomic, strong, readonly) JNBGob *rabbit;
@property (nonatomic, strong, readonly) JNBGob *numbers;
@property (nonatomic, strong, readonly) JNBGob *objects;
@property (nonatomic, readonly) const unsigned char *banMap; /* 17*22 */
@property (nonatomic, readonly) const uint8_t *levelPixels;  /* 400*256 indexed */
@property (nonatomic, readonly) const uint8_t *maskPixels;   /* 400*256, 0 = open */
@property (nonatomic, readonly) const uint8_t *paletteRGB;   /* 768 bytes, 8-bit after <<2 */
@property (nonatomic, copy, readonly) NSString *mapId;

+ (instancetype)shared;
+ (NSArray *)availableMaps; /* @{ @"id", @"title" } */
+ (NSString *)selectedMapId;
+ (void)setSelectedMapId:(NSString *)mapId;
+ (NSString *)titleForMapId:(NSString *)mapId;
- (BOOL)loadFromBundle;
- (BOOL)loadMapId:(NSString *)mapId;
- (int)banAtTileX:(int)tx y:(int)ty;
- (int)banAtWorldX:(int)x y:(int)y;
- (UIImage *)imageFromIndexed:(const uint8_t *)cmap width:(int)w height:(int)h palette:(const uint8_t *)pal;

@end
