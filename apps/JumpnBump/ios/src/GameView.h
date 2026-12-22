#import <UIKit/UIKit.h>

enum {
    JNB_PLAYERS = 4
};

typedef struct {
    float x, y;       /* world pixels (classic top-left, x>>16) */
    float vx, vy;     /* pixels per tick, derived from 16.16 adds */
    int px, py;       /* 16.16 fixed position, matches original player.x/y */
    int xAdd, yAdd;   /* 16.16 velocity */
    int direction;    /* 0 right, 1 left */
    int anim;         /* classic player_anims index */
    int frame;
    int frameTick;
    int image;        /* base image before player*18 */
    int dead;
    int score;
    int grounded;
    int jumpHeld;
    int jumpReady;
    int jumpAbort;
    int inWater;
    int left, right, up;
    int isAI;
    int respawnTimer;
    int enabled;
} JNBBunny;

@interface GameView : UIView

@property (nonatomic, assign) int mySlot;
@property (nonatomic, assign) int humanSlots;
@property (nonatomic, assign) int winScore;
@property (nonatomic, assign) int winner; /* -1 none */
@property (nonatomic, assign) BOOL touchLeft;
@property (nonatomic, assign) BOOL touchRight;
@property (nonatomic, assign) BOOL touchJump;

- (void)resetMatch;
- (void)stepSimulation;
- (void)presentFrame;
- (void)applyLocalTouchToSlot:(int)slot;
- (void)setInputForSlot:(int)slot left:(int)left right:(int)right up:(int)up;
- (NSString *)encodeStatePacket;
- (void)applyStatePacket:(NSString *)packet;
- (JNBBunny *)bunnyAt:(int)i;

@end
