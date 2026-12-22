#import "GameView.h"
#import "JNBAssets.h"
#import <QuartzCore/QuartzCore.h>
#include <string.h>
#include <math.h>
#include <stdlib.h>

/* Classic player_anims from fabiangreffrath/jumpnbump main.c */
typedef struct { int image; int ticks; } JNBAnimFrame;
static const struct {
    int numFrames;
    int restartFrame;
    JNBAnimFrame frame[4];
} kPlayerAnims[7] = {
    { 1, 0, { {0, 0x7fff}, {0, 0}, {0, 0}, {0, 0} } },
    { 4, 0, { {0, 4}, {1, 4}, {2, 4}, {3, 4} } },
    { 1, 0, { {4, 0x7fff}, {0, 0}, {0, 0}, {0, 0} } },
    { 4, 2, { {5, 8}, {6, 10}, {7, 3}, {6, 3} } },
    { 1, 0, { {6, 0x7fff}, {0, 0}, {0, 0}, {0, 0} } },
    { 2, 1, { {5, 8}, {4, 0x7fff}, {0, 0}, {0, 0} } },
    { 1, 0, { {8, 5}, {0, 0}, {0, 0}, {0, 0} } }
};

static int JNBBanXY(int x, int y) {
    if (y < 0) y = 0;
    if (x < 0) x = 0;
    return [[JNBAssets shared] banAtWorldX:x y:y];
}

static int JNBSolidish(int ban) {
    return ban == JNBBanSolid || ban == JNBBanIce || ban == JNBBanSpring;
}

static void JNBSyncFloat(JNBBunny *p) {
    p->x = (float)(p->px >> 16);
    p->y = (float)(p->py >> 16);
    p->vx = (float)p->xAdd / 65536.0f;
    p->vy = (float)p->yAdd / 65536.0f;
}

static void JNBSetAnim(JNBBunny *p, int anim) {
    p->anim = anim;
    p->frame = 0;
    p->frameTick = 0;
    p->image = kPlayerAnims[anim].frame[0].image + p->direction * 9;
}

@implementation GameView {
    JNBBunny _b[JNB_PLAYERS];
    UILabel *_hud;
    CGRect _leftPad, _rightPad, _jumpPad;
    CGRect _playRect;
    NSInteger _fingerLeft, _fingerRight, _fingerJump;
    NSMutableArray *_springTiles; /* NSValue CGPoint tile */
    uint8_t _idx[JNBScreenW * JNBScreenH];
    uint8_t *_rgba;
    CGColorSpaceRef _cs;
    CALayer *_worldLayer;
    UIView *_padLeftView, *_padRightView, *_padJumpView;
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor blackColor];
        self.opaque = YES;
        self.multipleTouchEnabled = YES;
        self.contentScaleFactor = 1.0;
        [[JNBAssets shared] loadFromBundle];
        _winner = -1;
        _winScore = 10;
        _humanSlots = 1;
        _mySlot = 0;
        _fingerLeft = _fingerRight = _fingerJump = -1;
        _hud = [[UILabel alloc] initWithFrame:CGRectZero];
        _hud.textColor = [UIColor colorWithRed:1 green:0.95 blue:0.55 alpha:1];
        _hud.font = [UIFont boldSystemFontOfSize:16];
        _hud.textAlignment = NSTextAlignmentCenter;
        _hud.backgroundColor = [UIColor colorWithWhite:0 alpha:0.0];
        _hud.hidden = YES;
        [self addSubview:_hud];
        _springTiles = [NSMutableArray array];
        _rgba = calloc(JNBScreenW * JNBScreenH, 4);
        _cs = CGColorSpaceCreateDeviceRGB();
        _worldLayer = [CALayer layer];
        _worldLayer.magnificationFilter = kCAFilterNearest;
        _worldLayer.minificationFilter = kCAFilterNearest;
        _worldLayer.contentsGravity = kCAGravityResize;
        _worldLayer.opaque = YES;
        _worldLayer.actions = @{ @"contents": [NSNull null] };
        [self.layer addSublayer:_worldLayer];
        _padLeftView = [self makePadLabel:@"◀"];
        _padRightView = [self makePadLabel:@"▶"];
        _padJumpView = [self makePadLabel:@"▲"];
        [self addSubview:_padLeftView];
        [self addSubview:_padRightView];
        [self addSubview:_padJumpView];
        [self resetMatch];
    }
    return self;
}

- (UIView *)makePadLabel:(NSString *)title {
    UILabel *lab = [[UILabel alloc] initWithFrame:CGRectZero];
    lab.text = title;
    lab.textAlignment = NSTextAlignmentCenter;
    lab.font = [UIFont boldSystemFontOfSize:28];
    lab.textColor = [UIColor whiteColor];
    lab.backgroundColor = [UIColor colorWithWhite:0.12 alpha:0.92];
    lab.layer.cornerRadius = 14;
    lab.clipsToBounds = YES;
    lab.userInteractionEnabled = NO;
    return lab;
}

- (void)dealloc {
    if (_cs) CGColorSpaceRelease(_cs);
    free(_rgba);
}

- (JNBBunny *)bunnyAt:(int)i {
    if (i < 0 || i >= JNB_PLAYERS) return NULL;
    return &_b[i];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat w = self.bounds.size.width;
    CGFloat h = self.bounds.size.height;
    /* Original SDL scale_up: 400x256 → 800x512, nearest neighbour. */
    CGFloat scale = 2.0;
    CGFloat pw = JNBScreenW * scale;
    CGFloat ph = JNBScreenH * scale;
    if (pw > w || ph > h) {
        scale = MIN(w / (CGFloat)JNBScreenW, h / (CGFloat)JNBScreenH);
        pw = JNBScreenW * scale;
        ph = JNBScreenH * scale;
    }
    _playRect = CGRectMake(floor((w - pw) * 0.5), floor((h - ph) * 0.5), pw, ph);
    _hud.frame = CGRectMake(40, MAX(8, _playRect.origin.y - 28), w - 80, 24);
    CGFloat pad = 72;
    CGFloat y = h - pad - 10;
    if (y < CGRectGetMaxY(_playRect) - pad) {
        y = h - pad - 10;
    }
    _leftPad = CGRectMake(16, y, pad, pad);
    _rightPad = CGRectMake(16 + pad + 12, y, pad, pad);
    _jumpPad = CGRectMake(w - pad - 16, y, pad, pad);
    _worldLayer.frame = _playRect;
    _padLeftView.frame = _leftPad;
    _padRightView.frame = _rightPad;
    _padJumpView.frame = _jumpPad;
}

- (void)collectSprings {
    [_springTiles removeAllObjects];
    JNBAssets *a = [JNBAssets shared];
    for (int ty = 0; ty < 16; ty++) {
        for (int tx = 0; tx < 22; tx++) {
            if ([a banAtTileX:tx y:ty] == JNBBanSpring) {
                [_springTiles addObject:[NSValue valueWithCGPoint:CGPointMake(tx, ty)]];
            }
        }
    }
}

- (void)positionBunny:(int)i {
    JNBAssets *a = [JNBAssets shared];
    for (int attempt = 0; attempt < 200; attempt++) {
        int s1 = (int)arc4random_uniform(22);
        int s2 = (int)arc4random_uniform(16);
        int here = [a banAtTileX:s1 y:s2];
        int below = [a banAtTileX:s1 y:s2 + 1];
        if (here != JNBBanVoid) continue;
        if (!(below == JNBBanSolid || below == JNBBanIce)) continue;
        int ok = 1;
        for (int j = 0; j < JNB_PLAYERS; j++) {
            if (j == i || !_b[j].enabled) continue;
            if (fabsf((s1 << 4) - _b[j].x) < 32 && fabsf((s2 << 4) - _b[j].y) < 32) {
                ok = 0;
                break;
            }
        }
        if (!ok) continue;
        _b[i].px = (s1 << 4) << 16;
        _b[i].py = (s2 << 4) << 16;
        _b[i].xAdd = _b[i].yAdd = 0;
        _b[i].direction = 0;
        _b[i].jumpReady = 1;
        _b[i].jumpAbort = 0;
        _b[i].inWater = 0;
        _b[i].dead = 0;
        _b[i].respawnTimer = 0;
        _b[i].grounded = 1;
        JNBSetAnim(&_b[i], 0);
        JNBSyncFloat(&_b[i]);
        return;
    }
    _b[i].px = (48 + i * 64) << 16;
    _b[i].py = 32 << 16;
    JNBSyncFloat(&_b[i]);
}

- (void)resetMatch {
    _winner = -1;
    [self collectSprings];
    for (int i = 0; i < JNB_PLAYERS; i++) {
        memset(&_b[i], 0, sizeof(JNBBunny));
        _b[i].enabled = 1;
        _b[i].isAI = (i >= _humanSlots) ? 1 : 0;
        _b[i].score = 0;
        [self positionBunny:i];
    }
    [self updateHUD];
    [self presentFrame];
}

- (void)killBunny:(int)victim by:(int)killer {
    if (_b[victim].dead || !_b[victim].enabled) return;
    _b[victim].dead = 1;
    _b[victim].yAdd = -280000;
    _b[victim].xAdd = (_b[killer].direction == 0 ? 98304 : -98304);
    _b[victim].respawnTimer = 90;
    JNBSetAnim(&_b[victim], 6);
    JNBSyncFloat(&_b[victim]);
    if (killer >= 0 && killer < JNB_PLAYERS && killer != victim) {
        _b[killer].score++;
        _b[killer].yAdd = -200000;
        if (_winner < 0 && _b[killer].score >= _winScore) {
            _winner = killer;
        }
    }
    [self updateHUD];
}

- (void)updateAIForSlot:(int)i {
    if (!_b[i].isAI || _b[i].dead || !_b[i].enabled) return;
    int target = -1;
    int best = 0x7fffffff;
    for (int j = 0; j < JNB_PLAYERS; j++) {
        if (j == i || _b[j].dead || !_b[j].enabled) continue;
        int dx = (_b[j].px - _b[i].px) >> 16;
        int dy = (_b[j].py - _b[i].py) >> 16;
        int d = dx * dx + dy * dy;
        if (d < best) { best = d; target = j; }
    }
    _b[i].left = _b[i].right = _b[i].up = 0;
    if (target < 0) return;

    int curX = _b[i].px >> 16;
    int curY = _b[i].py >> 16;
    int tarX = _b[target].px >> 16;
    int tarY = _b[target].py >> 16;
    int lm = 0, rm = 0, jm = 0;
    if (tarX > curX) rm = 1;
    else lm = 1;

    /* Original cpu_move: reverse when close and target is slightly above (stomp). */
    if (curY - tarY < 32 && curY - tarY > 0 && tarX - curX < 40 && tarX - curX > -32) {
        lm = !lm;
        rm = !rm;
    } else if (tarX - curX < 12 && tarX - curX > -4) {
        lm = 0;
        rm = 0;
    }

    int onGround = JNBBanXY(curX, curY + 16) != JNBBanVoid;
    if (onGround && _b[i].up) {
        jm = 0;
    } else if (JNBBanXY(curX, curY - 8) != JNBBanVoid && JNBBanXY(curX, curY - 8) != JNBBanWater) {
        jm = 0;
    } else if (JNBBanXY(curX - (lm * 8) + (rm * 16), curY) != JNBBanVoid &&
               JNBBanXY(curX - (lm * 8) + (rm * 16), curY) != JNBBanWater &&
               curX > 16 && curX < 352 - 16 - 8) {
        jm = 1;
    } else if (curY - tarY < 32 && curY - tarY > 0 && tarX - curX < 40 && tarX - curX > -32) {
        jm = 0;
    } else if (tarY <= curY) {
        jm = 1;
    }

    _b[i].left = lm;
    _b[i].right = rm;
    _b[i].up = jm;
}

- (void)applyLocalTouchToSlot:(int)slot {
    if (slot < 0 || slot >= JNB_PLAYERS) return;
    if (_b[slot].isAI) return;
    _b[slot].left = self.touchLeft ? 1 : 0;
    _b[slot].right = self.touchRight ? 1 : 0;
    _b[slot].up = self.touchJump ? 1 : 0;
}

- (void)setInputForSlot:(int)slot left:(int)left right:(int)right up:(int)up {
    if (slot < 0 || slot >= JNB_PLAYERS) return;
    _b[slot].left = left ? 1 : 0;
    _b[slot].right = right ? 1 : 0;
    _b[slot].up = up ? 1 : 0;
}

- (void)advanceAnim:(int)i {
    JNBBunny *p = &_b[i];
    if (p->anim < 0 || p->anim > 6) p->anim = 0;
    p->frameTick++;
    if (p->frameTick >= kPlayerAnims[p->anim].frame[p->frame].ticks) {
        p->frame++;
        if (p->frame >= kPlayerAnims[p->anim].numFrames) {
            if (p->anim != 6)
                p->frame = kPlayerAnims[p->anim].restartFrame;
            else {
                [self positionBunny:i];
                return;
            }
        }
        p->frameTick = 0;
    }
    if (p->frame < 0 || p->frame >= kPlayerAnims[p->anim].numFrames) p->frame = 0;
    p->image = kPlayerAnims[p->anim].frame[p->frame].image + p->direction * 9;
}

- (void)steerBunny:(int)c1 {
    JNBBunny *p = &_b[c1];
    int s1 = 0, s2 = 0;

    if (p->dead) {
        [self advanceAnim:c1];
        return;
    }

    /* Original: if both directions held, keep facing and only apply that way. */
    if (p->left && p->right) {
        if (p->direction == 0) p->right = 1, p->left = 0;
        else p->left = 1, p->right = 0;
    }

    if (p->left) {
        s1 = p->px >> 16;
        s2 = p->py >> 16;
        int belowLeft = JNBBanXY(s1, s2 + 16);
        int below = JNBBanXY(s1 + 8, s2 + 16);
        int belowRight = JNBBanXY(s1 + 15, s2 + 16);
        if (below == JNBBanIce) {
            p->xAdd += (p->xAdd > 0) ? -1024 : -768;
        } else if ((belowLeft != JNBBanSolid && belowRight == JNBBanIce) ||
                   (belowLeft == JNBBanIce && belowRight != JNBBanSolid)) {
            p->xAdd += (p->xAdd > 0) ? -1024 : -768;
        } else {
            if (p->xAdd > 0) p->xAdd -= 16384;
            else p->xAdd -= 12288;
        }
        if (p->xAdd < -98304) p->xAdd = -98304;
        p->direction = 1;
        if (p->anim == 0) JNBSetAnim(p, 1);
    } else if (p->right) {
        s1 = p->px >> 16;
        s2 = p->py >> 16;
        int belowLeft = JNBBanXY(s1, s2 + 16);
        int below = JNBBanXY(s1 + 8, s2 + 16);
        int belowRight = JNBBanXY(s1 + 15, s2 + 16);
        if (below == JNBBanIce) {
            p->xAdd += (p->xAdd < 0) ? 1024 : 768;
        } else if ((belowLeft != JNBBanSolid && belowRight == JNBBanIce) ||
                   (belowLeft == JNBBanIce && belowRight != JNBBanSolid)) {
            p->xAdd += (p->xAdd > 0) ? 1024 : 768;
        } else {
            if (p->xAdd < 0) p->xAdd += 16384;
            else p->xAdd += 12288;
        }
        if (p->xAdd > 98304) p->xAdd = 98304;
        p->direction = 0;
        if (p->anim == 0) JNBSetAnim(p, 1);
    } else {
        s1 = p->px >> 16;
        s2 = p->py >> 16;
        int belowLeft = JNBBanXY(s1, s2 + 16);
        int below = JNBBanXY(s1 + 8, s2 + 16);
        int belowRight = JNBBanXY(s1 + 15, s2 + 16);
        if (below == JNBBanSolid || below == JNBBanSpring ||
            (((belowLeft == JNBBanSolid || belowLeft == JNBBanSpring) && belowRight != JNBBanIce) ||
             (belowLeft != JNBBanIce && (belowRight == JNBBanSolid || belowRight == JNBBanSpring)))) {
            if (p->xAdd < 0) {
                p->xAdd += 16384;
                if (p->xAdd > 0) p->xAdd = 0;
            } else {
                p->xAdd -= 16384;
                if (p->xAdd < 0) p->xAdd = 0;
            }
        }
        if (p->anim == 1) JNBSetAnim(p, 0);
    }

    if (p->jumpReady == 1 && p->up) {
        s1 = p->px >> 16;
        s2 = p->py >> 16;
        if (s2 < -16) s2 = -16;
        if (JNBBanXY(s1, s2 + 16) == JNBBanSolid || JNBBanXY(s1, s2 + 16) == JNBBanIce ||
            JNBBanXY(s1 + 15, s2 + 16) == JNBBanSolid || JNBBanXY(s1 + 15, s2 + 16) == JNBBanIce) {
            p->yAdd = -280000;
            JNBSetAnim(p, 2);
            p->jumpReady = 0;
            p->jumpAbort = 1;
        }
        if ((JNBBanXY(s1, s2 + 7) == JNBBanVoid || JNBBanXY(s1 + 15, s2 + 7) == JNBBanVoid) &&
            (JNBBanXY(s1, s2 + 8) == JNBBanWater || JNBBanXY(s1 + 15, s2 + 8) == JNBBanWater)) {
            p->yAdd = -196608;
            p->inWater = 0;
            JNBSetAnim(p, 2);
            p->jumpReady = 0;
            p->jumpAbort = 1;
        }
    }
    if (!p->up) {
        p->jumpReady = 1;
        if (p->inWater == 0 && p->yAdd < 0 && p->jumpAbort == 1) {
            p->yAdd += 32768;
            if (p->yAdd > 0) p->yAdd = 0;
        }
    }

    p->px += p->xAdd;
    if ((p->px >> 16) < 0) {
        p->px = 0;
        p->xAdd = 0;
    }
    if ((p->px >> 16) + 15 > 351) {
        p->px = 336 << 16;
        p->xAdd = 0;
    }

    s2 = (p->py > 0) ? (p->py >> 16) : 0;
    s1 = p->px >> 16;
    if (JNBSolidish(JNBBanXY(s1, s2)) || JNBSolidish(JNBBanXY(s1, s2 + 15))) {
        p->px = (((s1 + 16) & 0xfff0)) << 16;
        p->xAdd = 0;
    }
    s1 = p->px >> 16;
    if (JNBSolidish(JNBBanXY(s1 + 15, s2)) || JNBSolidish(JNBBanXY(s1 + 15, s2 + 15))) {
        p->px = ((((s1 + 16) & 0xfff0) - 16) << 16);
        p->xAdd = 0;
    }

    p->py += p->yAdd;

    s1 = p->px >> 16;
    s2 = p->py >> 16;
    if (s2 < 0) s2 = 0;
    if (JNBBanXY(s1 + 8, s2 + 15) == JNBBanSpring ||
        ((JNBBanXY(s1, s2 + 15) == JNBBanSpring && JNBBanXY(s1 + 15, s2 + 15) != JNBBanSolid) ||
         (JNBBanXY(s1, s2 + 15) != JNBBanSolid && JNBBanXY(s1 + 15, s2 + 15) == JNBBanSpring))) {
        p->py = ((p->py >> 16) & 0xfff0) << 16;
        p->yAdd = -400000;
        JNBSetAnim(p, 2);
        p->jumpReady = 0;
        p->jumpAbort = 0;
    }

    s1 = p->px >> 16;
    s2 = p->py >> 16;
    if (s2 < 0) s2 = 0;
    if (JNBSolidish(JNBBanXY(s1, s2)) || JNBSolidish(JNBBanXY(s1 + 15, s2))) {
        p->py = (((s2 + 16) & 0xfff0)) << 16;
        p->yAdd = 0;
        JNBSetAnim(p, 0);
    }

    s1 = p->px >> 16;
    s2 = p->py >> 16;
    if (s2 < 0) s2 = 0;
    p->grounded = 0;
    if (JNBBanXY(s1 + 8, s2 + 8) == JNBBanWater) {
        if (p->inWater == 0) {
            p->inWater = 1;
            JNBSetAnim(p, 4);
        }
        p->yAdd -= 1536;
        if (p->yAdd < 0 && p->anim != 5) JNBSetAnim(p, 5);
        if (p->yAdd < -65536) p->yAdd = -65536;
        if (p->yAdd > 65535) p->yAdd = 65535;
        if (JNBBanXY(s1, s2 + 15) == JNBBanSolid || JNBBanXY(s1, s2 + 15) == JNBBanIce ||
            JNBBanXY(s1 + 15, s2 + 15) == JNBBanSolid || JNBBanXY(s1 + 15, s2 + 15) == JNBBanIce) {
            p->py = ((((s2 + 16) & 0xfff0) - 16) << 16);
            p->yAdd = 0;
            p->grounded = 1;
        }
    } else if (JNBSolidish(JNBBanXY(s1, s2 + 15)) || JNBSolidish(JNBBanXY(s1 + 15, s2 + 15))) {
        p->inWater = 0;
        p->py = ((((s2 + 16) & 0xfff0) - 16) << 16);
        p->yAdd = 0;
        p->grounded = 1;
        if (p->anim != 0 && p->anim != 1) JNBSetAnim(p, 0);
    } else {
        if (p->inWater == 0) {
            p->yAdd += 12288;
            if (p->yAdd > 327680) p->yAdd = 327680;
        } else {
            p->py = (p->py & ~0xffff) + 0x10000;
            p->yAdd = 0;
        }
        p->inWater = 0;
    }
    if (p->yAdd > 36864 && p->anim != 3 && p->inWater == 0) {
        JNBSetAnim(p, 3);
    }

    [self advanceAnim:c1];
    JNBSyncFloat(p);
}

- (void)stepBunny:(int)i {
    if (!_b[i].enabled) return;
    [self steerBunny:i];
}

- (void)resolveStomps {
    for (int a = 0; a < JNB_PLAYERS; a++) {
        if (_b[a].dead || !_b[a].enabled) continue;
        for (int b = 0; b < JNB_PLAYERS; b++) {
            if (a == b || _b[b].dead || !_b[b].enabled) continue;
            int dx = abs((_b[a].px >> 16) - (_b[b].px >> 16));
            int dy = (_b[a].py >> 16) - (_b[b].py >> 16);
            if (dx < 12 && dy > -8 && dy < 10 && _b[a].yAdd > 0 && (_b[a].py >> 16) < (_b[b].py >> 16)) {
                [self killBunny:b by:a];
            }
        }
    }
}

- (void)stepSimulation {
    if (_winner >= 0) return;
    for (int i = 0; i < JNB_PLAYERS; i++) {
        if (_b[i].isAI) [self updateAIForSlot:i];
        [self stepBunny:i];
    }
    [self resolveStomps];
    [self presentFrame];
}

- (void)updateHUD {
    static NSString *names[] = { @"Dot", @"Jiffy", @"Fizz", @"Mijji" };
    if (_winner >= 0) {
        _hud.hidden = NO;
        _hud.text = [NSString stringWithFormat:@"%@ wins!", names[_winner]];
        return;
    }
    _hud.hidden = YES;
    _hud.text = @"";
}

- (NSString *)encodeStatePacket {
    NSMutableString *s = [NSMutableString stringWithFormat:@"T|%d", _winner];
    for (int i = 0; i < JNB_PLAYERS; i++) {
        [s appendFormat:@"|%d,%.1f,%.1f,%.2f,%.2f,%d,%d,%d,%d,%d",
         _b[i].score, (float)(_b[i].px >> 16), (float)(_b[i].py >> 16),
         (float)_b[i].xAdd / 65536.0f, (float)_b[i].yAdd / 65536.0f,
         _b[i].direction, _b[i].dead, _b[i].respawnTimer, _b[i].isAI, _b[i].image];
    }
    return s;
}

- (void)applyStatePacket:(NSString *)packet {
    if (![packet hasPrefix:@"T|"]) return;
    NSArray *parts = [packet componentsSeparatedByString:@"|"];
    if (parts.count < 6) return;
    _winner = [parts[1] intValue];
    for (int i = 0; i < JNB_PLAYERS; i++) {
        NSArray *f = [parts[2 + i] componentsSeparatedByString:@","];
        if (f.count < 10) continue;
        _b[i].score = [f[0] intValue];
        _b[i].x = [f[1] floatValue];
        _b[i].y = [f[2] floatValue];
        _b[i].vx = [f[3] floatValue];
        _b[i].vy = [f[4] floatValue];
        _b[i].px = (int)(_b[i].x * 65536.0f);
        _b[i].py = (int)(_b[i].y * 65536.0f);
        _b[i].xAdd = (int)(_b[i].vx * 65536.0f);
        _b[i].yAdd = (int)(_b[i].vy * 65536.0f);
        _b[i].direction = [f[5] intValue];
        _b[i].dead = [f[6] intValue];
        _b[i].respawnTimer = [f[7] intValue];
        _b[i].isAI = [f[8] intValue];
        _b[i].image = [f[9] intValue];
        _b[i].enabled = 1;
    }
    [self updateHUD];
    [self presentFrame];
}

#pragma mark - Paletted blit (matches original put_pob / mask)

static void JNBBlitPob(uint8_t *fb, const uint8_t *mask, JNBGob *gob, int image, int x, int y) {
    const uint8_t *pix = [gob pixelsAt:image];
    if (!pix) return;
    int w = [gob widthAt:image];
    int h = [gob heightAt:image];
    x -= [gob hsXAt:image];
    y -= [gob hsYAt:image];
    int x0 = x < 0 ? 0 : x;
    int y0 = y < 0 ? 0 : y;
    int x1 = x + w;
    int y1 = y + h;
    if (x1 > JNBScreenW) x1 = JNBScreenW;
    if (y1 > JNBScreenH) y1 = JNBScreenH;
    for (int py = y0; py < y1; py++) {
        int sy = py - y;
        for (int px = x0; px < x1; px++) {
            int sx = px - x;
            int di = py * JNBScreenW + px;
            if (mask && mask[di] != 0) continue; /* foreground scenery */
            uint8_t c = pix[sy * w + sx];
            if (c != 0) fb[di] = c;
        }
    }
}

static void JNBReleaseRGBA(void *info, const void *data, size_t size) {
    (void)info;
    (void)size;
    free((void *)data);
}

- (void)refreshPads {
    _padLeftView.backgroundColor = [UIColor colorWithWhite:(self.touchLeft ? 0.38 : 0.12) alpha:0.92];
    _padRightView.backgroundColor = [UIColor colorWithWhite:(self.touchRight ? 0.38 : 0.12) alpha:0.92];
    _padJumpView.backgroundColor = [UIColor colorWithWhite:(self.touchJump ? 0.38 : 0.12) alpha:0.92];
}

- (void)presentFrame {
    JNBAssets *assets = [JNBAssets shared];
    const uint8_t *bg = assets.levelPixels;
    const uint8_t *mask = assets.maskPixels;
    const uint8_t *pal = assets.paletteRGB;
    if (!bg || !pal || !_rgba || !_cs) return;

    memcpy(_idx, bg, sizeof(_idx));

    JNBGob *rabbit = assets.rabbit;
    for (int i = 0; i < JNB_PLAYERS; i++) {
        if (!_b[i].enabled) continue;
        int img = _b[i].image + i * 18;
        if (img < 0 || img >= rabbit.count) img = i * 18;
        JNBBlitPob(_idx, mask, rabbit, img, (int)_b[i].x, (int)_b[i].y);
    }

    JNBGob *nums = assets.numbers;
    if (nums.count >= 10) {
        for (int i = 0; i < JNB_PLAYERS; i++) {
            int s = _b[i].score % 100;
            int y = 34 + i * 64;
            JNBBlitPob(_idx, NULL, nums, s / 10, 360, y);
            JNBBlitPob(_idx, NULL, nums, s % 10, 376, y);
        }
    }

    /* Mask pixels are foreground: bunnies stay behind scenery. */
    if (mask) {
        for (int i = 0; i < JNBScreenW * JNBScreenH; i++) {
            if (mask[i] != 0) _idx[i] = bg[i];
        }
    }

    uint8_t *dst = _rgba;
    for (int i = 0; i < JNBScreenW * JNBScreenH; i++) {
        uint8_t p = _idx[i];
        dst[0] = pal[p * 3 + 0];
        dst[1] = pal[p * 3 + 1];
        dst[2] = pal[p * 3 + 2];
        dst[3] = 255;
        dst += 4;
    }

    size_t nbytes = (size_t)JNBScreenW * (size_t)JNBScreenH * 4;
    uint8_t *copy = malloc(nbytes);
    if (!copy) return;
    memcpy(copy, _rgba, nbytes);
    CGDataProviderRef provider = CGDataProviderCreateWithData(NULL, copy, nbytes, JNBReleaseRGBA);
    CGImageRef frame = CGImageCreate(JNBScreenW, JNBScreenH, 8, 32, JNBScreenW * 4, _cs,
                                     kCGBitmapByteOrder32Big | kCGImageAlphaNoneSkipLast,
                                     provider, NULL, false, kCGRenderingIntentDefault);
    CGDataProviderRelease(provider);
    if (frame) {
        [CATransaction begin];
        [CATransaction setDisableActions:YES];
        _worldLayer.contents = (__bridge id)frame;
        [CATransaction commit];
        CGImageRelease(frame);
    }
    [self refreshPads];
}

#pragma mark - Touches

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    for (UITouch *t in touches) {
        CGPoint p = [t locationInView:self];
        NSInteger ti = (NSInteger)(__bridge void *)t;
        if (CGRectContainsPoint(_leftPad, p)) { self.touchLeft = YES; _fingerLeft = ti; }
        else if (CGRectContainsPoint(_rightPad, p)) { self.touchRight = YES; _fingerRight = ti; }
        else if (CGRectContainsPoint(_jumpPad, p)) { self.touchJump = YES; _fingerJump = ti; }
    }
    [self refreshPads];
}

- (void)touchesMoved:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    for (UITouch *t in touches) {
        CGPoint p = [t locationInView:self];
        NSInteger ti = (NSInteger)(__bridge void *)t;
        if (ti == _fingerLeft) self.touchLeft = CGRectContainsPoint(_leftPad, p);
        if (ti == _fingerRight) self.touchRight = CGRectContainsPoint(_rightPad, p);
        if (ti == _fingerJump) self.touchJump = CGRectContainsPoint(_jumpPad, p);
    }
    [self refreshPads];
}

- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    for (UITouch *t in touches) {
        NSInteger ti = (NSInteger)(__bridge void *)t;
        if (ti == _fingerLeft) { self.touchLeft = NO; _fingerLeft = -1; }
        if (ti == _fingerRight) { self.touchRight = NO; _fingerRight = -1; }
        if (ti == _fingerJump) { self.touchJump = NO; _fingerJump = -1; }
    }
    [self refreshPads];
}

- (void)touchesCancelled:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [self touchesEnded:touches withEvent:event];
}

@end
