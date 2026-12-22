#ifndef SH_PHYSICS_H
#define SH_PHYSICS_H

#include "SHCourse.h"
#include <stdbool.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef enum {
    SHRideToboggan = 0,
    SHRideSnowboard = 1,
    SHRideSkis = 2,
    SHRideTube = 3,
    SHRideSnowmobile = 4,
    SHRidePenguin = 5,
    SHRideCount = 6
} SHRide;

typedef enum {
    SHCostumeClassic = 0,
    SHCostumeSanta = 1,
    SHCostumeDuck = 2,
    SHCostumeDino = 3,
    SHCostumePrincess = 4,
    SHCostumeBunny = 5,
    SHCostumeCount = 6
} SHCostume;

#define SH_OUTFIT_COUNT 6
#define SH_MAX_COLLECTIBLES 64

typedef struct {
    const char *id;
    const char *label;
    double iceGrip;
    double powderDrag;
    double gravity;
    double speed;
    double turn;
    double grip;
    double pop;
    double spin;
    const char *grabName;
    const char *upFlipName;
    const char *downFlipName;
} SHRideSpec;

typedef struct {
    const char *id;
    const char *label;
} SHCostumeSpec;

typedef struct {
    const char *name;
    uint32_t coatRGB;
    uint32_t hatRGB;
    uint32_t scarfRGB;
} SHOutfitSpec;

typedef struct {
    double steer;       /* -1..+1 */
    bool tuck;          /* boost / throttle / crouch */
    bool brake;
    bool jumpPressed;   /* edge-triggered jump or air trick */
    bool trickFlip;     /* hold/tap flip while airborne */
} SHInput;

typedef struct {
    /* World position (d = -z, y = altitude) */
    double x, y, d;
    /* World velocity (vd = -vz) */
    double vx, vy, vz;
    /* Orientation (radians) */
    double yaw, pitch, roll;
    double speed;
    double steer;

    SHRide ride;
    SHCostume costume;
    int outfit;

    bool air;
    bool tuck;
    bool tumble;
    double tumbleTimer;
    double airTime;

    /* Tricks */
    double trickSpin;
    double trickFlip;
    const char *activeTrickName;
    char lastTrickBanner[64];
    double bannerTimer;
    int lastTrickPoints;

    /* Chairlift transit */
    bool onLift;
    double liftProgress; /* 0..1 from base to summit */
    int liftChairIndex;

    /* Scoring & collectibles */
    int score;
    int bestScore;
    int combo;
    double comboTimer;
    int collectiblesGathered;
    int lapCount;
    double elapsedTime;

    /* Events emitted on step for audio/HUD */
    bool evtJumped;
    bool evtLanded;
    bool evtCrashed;
    bool evtCollected;
    bool evtTrickScored;
    bool evtReachedVillage;

    SHCollectible collectibles[SH_MAX_COLLECTIBLES];
    int collectibleCount;
} SHPlayerState;

const SHRideSpec *sh_ride_spec(SHRide ride);
SHRide sh_ride_from_id(const char *id);
const SHCostumeSpec *sh_costume_spec(SHCostume costume);
SHCostume sh_costume_from_id(const char *id);
const SHOutfitSpec *sh_outfit_spec(int outfit);

void sh_player_init(SHPlayerState *p);
void sh_player_reset_summit(SHPlayerState *p);
void sh_player_set_ride(SHPlayerState *p, SHRide ride);
void sh_player_set_costume(SHPlayerState *p, SHCostume costume);
void sh_player_set_outfit(SHPlayerState *p, int outfit);
void sh_player_start_lift(SHPlayerState *p);
void sh_player_skip_lift(SHPlayerState *p);
void sh_player_step(SHPlayerState *p, const SHInput *in, double dt);

/* Imperial unit helpers matching units.ts */
int sh_speed_mph(double metersPerSec);
int sh_feet(double meters);

#ifdef __cplusplus
}
#endif

#endif /* SH_PHYSICS_H */
