#include "SHPhysics.h"
#include <math.h>
#include <stdio.h>
#include <string.h>

#ifndef M_PI
#define M_PI 3.14159265358979323846
#endif

static const SHRideSpec kRides[SHRideCount] = {
    { "toboggan",   "Toboggan",   0.34, 3.8, 16.0, 22.0, 14.0,  5.0, 7.0, 2.0, "Runner Grab",        "Backflip",          "Frontflip" },
    { "snowboard",  "Snowboard",  0.40, 0.7, 16.0, 22.0, 18.0,  6.0, 9.0, 3.5, "Indy Grab",          "Rodeo",             "Tamedog" },
    { "skis",       "Skis",       0.89, 2.7, 16.0, 24.0, 20.0, 10.0, 7.5, 2.3, "Mute Grab",          "Backflip",          "Lincoln Loop" },
    { "tube",       "Tube",       0.28, 1.8, 12.0, 21.0, 15.0,  3.0, 8.0, 3.0, "Starfish",           "Crazy Corkscrew",   "Belly-Flop Bounce" },
    { "snowmobile", "Snowmobile", 0.32, 0.5, 17.0, 24.0, 16.0,  4.0, 8.5, 2.0, "Superman Seat-Grab", "Tsunami Backflip",  "Hood Flip" },
    { "penguin",    "Penguin",    0.09, 1.0, 15.0, 23.0, 20.0,  9.0, 8.0, 3.2, "Flipper Flap",       "Happy Feet Flip",   "Belly Roll" }
};

static const SHCostumeSpec kCostumes[SHCostumeCount] = {
    { "classic",  "Classic" },
    { "santa",    "Santa" },
    { "duck",     "Duck" },
    { "dino",     "Dino" },
    { "princess", "Princess" },
    { "bunny",    "Bunny" }
};

static const SHOutfitSpec kOutfits[SH_OUTFIT_COUNT] = {
    { "Evergreen Classic", 0x167163, 0x17483f, 0xe44249 },
    { "Crimson Hearth",    0xb22f45, 0x832942, 0xffc54b },
    { "Aurora Knit",       0x744496, 0x38325f, 0x59efd6 },
    { "Golden Starlight",  0xf3ac30, 0xa93548, 0xffefbc },
    { "Glacier Frost",     0x347bc0, 0xe3faff, 0x74efff },
    { "Timber Explorer",   0x94552c, 0x295143, 0xff7829 }
};

const SHRideSpec *sh_ride_spec(SHRide ride) {
    if (ride < 0 || ride >= SHRideCount) ride = SHRideToboggan;
    return &kRides[ride];
}

SHRide sh_ride_from_id(const char *id) {
    if (!id) return SHRideToboggan;
    for (int i = 0; i < SHRideCount; i++) {
        if (strcmp(kRides[i].id, id) == 0) return (SHRide)i;
    }
    return SHRideToboggan;
}

const SHCostumeSpec *sh_costume_spec(SHCostume costume) {
    if (costume < 0 || costume >= SHCostumeCount) costume = SHCostumeClassic;
    return &kCostumes[costume];
}

SHCostume sh_costume_from_id(const char *id) {
    if (!id) return SHCostumeClassic;
    for (int i = 0; i < SHCostumeCount; i++) {
        if (strcmp(kCostumes[i].id, id) == 0) return (SHCostume)i;
    }
    return SHCostumeClassic;
}

const SHOutfitSpec *sh_outfit_spec(int outfit) {
    if (outfit < 0 || outfit >= SH_OUTFIT_COUNT) outfit = 0;
    return &kOutfits[outfit];
}

static void populate_collectibles(SHPlayerState *p) {
    sh_course_init();
    int n = 0;
    /* Place stars/fish along Cruiser, Park, Pines, Glacier, and Frozen Lake */
    for (int i = 0; i < 14 && n < SH_MAX_COLLECTIBLES; i++) {
        double d = 140.0 + i * 155.0;
        SHRun run = (SHRun)(i % 4);
        double offset = ((i % 3) - 1) * 5.0;
        p->collectibles[n++] = (SHCollectible){ sh_center(run, d) + offset, d, false };
    }
    /* Extra stars right down Cruiser & Lake for welcoming kid runs */
    for (int i = 0; i < 14 && n < SH_MAX_COLLECTIBLES; i++) {
        double d = 95.0 + i * 165.0;
        p->collectibles[n++] = (SHCollectible){ sh_center(SHRunCruiser, d), d, false };
    }
    /* Frozen Lake collectibles */
    for (int i = 0; i < 6 && n < SH_MAX_COLLECTIBLES; i++) {
        double d = 2245.0 + i * 26.0;
        double x = ((i % 2 == 0) ? -14.0 : 14.0);
        p->collectibles[n++] = (SHCollectible){ x, d, false };
    }
    p->collectibleCount = n;
}

void sh_player_init(SHPlayerState *p) {
    sh_course_init();
    memset(p, 0, sizeof(*p));
    p->ride = SHRideToboggan;
    p->costume = SHCostumeClassic;
    p->outfit = 0;
    p->combo = 1;
    populate_collectibles(p);
    sh_player_reset_summit(p);
}

void sh_player_reset_summit(SHPlayerState *p) {
    sh_course_init();
    p->x = 0.0;
    p->d = 8.0;
    p->y = sh_ground(p->x, p->d);
    p->vx = 0.0;
    p->vy = 0.0;
    p->vz = -6.0; /* initial gentle glide downhill */
    p->yaw = 0.0;
    p->pitch = -0.20;
    p->roll = 0.0;
    p->speed = 6.0;
    p->steer = 0.0;
    p->air = false;
    p->tuck = false;
    p->tumble = false;
    p->tumbleTimer = 0.0;
    p->airTime = 0.0;
    p->trickSpin = 0.0;
    p->trickFlip = 0.0;
    p->activeTrickName = NULL;
    p->onLift = false;
    p->liftProgress = 0.0;
    for (int i = 0; i < p->collectibleCount; i++) {
        p->collectibles[i].collected = false;
    }
}

void sh_player_set_ride(SHPlayerState *p, SHRide ride) {
    if (ride >= 0 && ride < SHRideCount) p->ride = ride;
}

void sh_player_set_costume(SHPlayerState *p, SHCostume costume) {
    if (costume >= 0 && costume < SHCostumeCount) p->costume = costume;
}

void sh_player_set_outfit(SHPlayerState *p, int outfit) {
    if (outfit >= 0 && outfit < SH_OUTFIT_COUNT) p->outfit = outfit;
}

void sh_player_start_lift(SHPlayerState *p) {
    p->onLift = true;
    p->liftProgress = 0.0;
    p->liftChairIndex = ((int)(p->elapsedTime * 2.0)) % 24;
    p->air = false;
    p->tumble = false;
    p->vx = 0.0;
    p->vy = 0.0;
    p->vz = 0.0;
    p->speed = 0.0;
    p->trickSpin = 0.0;
    p->trickFlip = 0.0;
    p->activeTrickName = NULL;
}

void sh_player_skip_lift(SHPlayerState *p) {
    p->lapCount++;
    sh_player_reset_summit(p);
}

static void push_off(SHPlayerState *p, double amount) {
    p->vx += sin(p->yaw) * amount;
    p->vz -= cos(p->yaw) * amount;
}

void sh_player_step(SHPlayerState *p, const SHInput *in, double dt) {
    if (dt <= 0.0) return;
    if (dt > 0.05) dt = 0.05;

    p->evtJumped = false;
    p->evtLanded = false;
    p->evtCrashed = false;
    p->evtCollected = false;
    p->evtTrickScored = false;
    p->evtReachedVillage = false;

    p->elapsedTime += dt;
    if (p->bannerTimer > 0.0) {
        p->bannerTimer -= dt;
        if (p->bannerTimer < 0.0) p->bannerTimer = 0.0;
    }
    if (p->comboTimer > 0.0) {
        p->comboTimer -= dt;
        if (p->comboTimer <= 0.0) {
            p->combo = 1;
            p->comboTimer = 0.0;
        }
    }

    /* Chairlift transit from Base Village (d=2580) to Summit (d=-12) */
    if (p->onLift) {
        p->liftProgress += dt / SH_LIFT_DURATION;
        if (p->liftProgress >= 1.0) {
            p->lapCount++;
            sh_player_reset_summit(p);
            return;
        }
        double d = SH_LIFT_BASE_D - p->liftProgress * (SH_LIFT_BASE_D - SH_LIFT_TOP_D);
        p->d = d;
        p->x = sh_lift_x(d);
        p->y = sh_lift_cable(d) - 2.3;
        p->yaw = M_PI;
        p->pitch = 0.0;
        p->roll = 0.0;
        p->speed = 0.0;
        p->steer = 0.0;
        return;
    }

    const SHRideSpec *r = sh_ride_spec(p->ride);
    double turn = sh_clamp(in->steer, -1.0, 1.0);
    p->steer = turn;
    p->tuck = in->tuck && !p->tumble;

    if (p->tumbleTimer > 0.0) {
        p->tumbleTimer -= dt;
        if (p->tumbleTimer <= 0.0) {
            p->tumble = false;
            p->tumbleTimer = 0.0;
        }
        turn *= 0.25;
    }

    SHSurface surf = sh_surface_at(p->x, p->d);
    bool isIce = (surf == SHSurfaceIce);
    bool isPowder = (surf == SHSurfacePowder);
    bool penguinGlide = (p->ride == SHRidePenguin && isIce);

    /* handling() from physics.ts */
    double grip = r->grip * (isIce ? r->iceGrip : (isPowder ? 1.12 : 1.0));
    double cruise = r->speed +
                    (penguinGlide ? 16.0 : (isIce ? 7.0 : 0.0)) -
                    fabs(turn) * (penguinGlide ? 0.5 : 1.7) -
                    (isPowder ? r->powderDrag * (0.36 + turn * turn) : 0.0);
    if (cruise < 8.0) cruise = 8.0;

    /* groundMove() tuck/boost adjustments */
    double steerMult = 1.0;
    if (p->tuck && !p->air) {
        switch (p->ride) {
            case SHRideToboggan:   cruise += 5.0 - fabs(turn) * 2.0; steerMult = 0.82; grip *= 1.1; break;
            case SHRideSnowboard:  cruise -= 1.0; steerMult = 1.14; grip *= 0.76; break;
            case SHRideSkis:       cruise += 3.8 + 2.0 * cos(p->elapsedTime * 10.0); steerMult = 0.94; break;
            case SHRideTube:       cruise += 3.0 * fabs(turn); steerMult = 1.32; grip *= 1.36; break;
            case SHRideSnowmobile: cruise += 7.0; steerMult = 0.9; break;
            case SHRidePenguin:    cruise += 4.0; steerMult = 0.75; grip *= 0.9; break;
            default: break;
        }
    }

    double gx = 0.0, gz = 0.0;
    sh_gradient(p->x, p->d, &gx, &gz);

    /* Soft fall-line self-alignment when steering is neutral */
    double effTurn = turn * steerMult;
    if (fabs(turn) < 0.05 && !p->air) {
        double targetX = sh_fall_line(p->x, p->d);
        double dx = targetX - p->x;
        double desiredYaw = sh_clamp(dx * 0.025, -0.55, 0.55);
        double diff = atan2(sin(desiredYaw - p->yaw), cos(desiredYaw - p->yaw));
        effTurn = sh_clamp(diff * 0.65, -0.35, 0.35);
    }

    /* Jump / Air Trick input */
    if (in->jumpPressed && !p->tumble) {
        if (!p->air) {
            double rampBoost = (sh_ramp(p->x, p->d) > 0.4) ? 4.8 : 0.0;
            p->vy = r->pop + rampBoost;
            p->air = true;
            p->airTime = 0.0;
            p->trickSpin = 0.0;
            p->trickFlip = 0.0;
            p->activeTrickName = NULL;
            p->evtJumped = true;
        } else {
            /* Mid-air trick grab/flip */
            p->activeTrickName = in->trickFlip ? r->upFlipName : r->grabName;
            if (in->trickFlip) {
                p->trickFlip += 0.35;
            }
        }
    }

    /* glideStep() from physics.ts */
    bool motor = (p->ride == SHRideSnowmobile);
    bool drive = (motor && p->tuck) || (!motor && p->tuck && p->speed < 12.0);
    double delta = effTurn * dt * r->turn * 0.096;
    p->yaw += delta;

    double fx = sin(p->yaw);
    double fz = -cos(p->yaw);
    bool rollingBack = (!drive && (p->vx * fx + p->vz * fz) < 0.0);
    double arc = delta * (rollingBack ? 0.0 : (p->air ? 0.85 : sh_clamp(grip * 0.13, 0.28, 0.99)));
    double ca = cos(arc), sa = sin(arc);
    double nvx = p->vx * ca - p->vz * sa;
    p->vz = p->vx * sa + p->vz * ca;
    p->vx = nvx;

    if (!p->air) {
        double lateral = (p->vz * fx - p->vx * fz) * (1.0 - exp(-(rollingBack ? 0.28 : grip) * dt));
        p->vx += lateral * fz;
        p->vz -= lateral * fx;

        /* Project gravity onto tangent plane of y = h(x, z) */
        double g = 24.0 / (1.0 + gx * gx + gz * gz);
        p->vx -= dt * gx * g;
        p->vz -= dt * gz * g;

        double forward = p->vx * fx + p->vz * fz;
        if (drive) {
            double thrust = motor ? 18.0 : 8.8;
            double pace = motor ? cruise : 8.0;
            push_off(p, dt * (thrust * sh_clamp(1.0 - forward / pace, 0.0, 1.0) +
                              (!motor && forward > 8.0 ? 1.7 : 0.0)));
        }
        if (p->tuck) {
            push_off(p, dt * sh_clamp((cruise - forward) * 2.4, 0.0, 18.0));
        }
        double spd = hypot(p->vx, p->vz);
        double drag = (5.0 * spd) / (cruise * cruise);
        double decay = in->brake
            ? fmax(0.0, 1.0 - (30.0 * dt) / fmax(spd, 0.001))
            : exp(-dt * drag);
        double factor = fmin(decay, 48.0 / fmax(1.0, spd));
        p->vx *= factor;
        p->vz *= factor;
    } else {
        /* Airborne: gravity + spin/flip tricks */
        p->airTime += dt;
        p->vy -= r->gravity * dt;
        if (fabs(turn) > 0.25) {
            p->trickSpin += turn * r->spin * dt * 0.55;
        }
        if (in->trickFlip || in->tuck) {
            p->trickFlip += r->spin * dt * 0.42;
            if (!p->activeTrickName) p->activeTrickName = r->upFlipName;
        }
    }

    /* Integrate world position (d = -z) */
    double prevY = p->y;
    p->x += p->vx * dt;
    p->d += (-p->vz) * dt;

    /* Keep within mountain bounds */
    if (p->x < -(SH_COURSE_BOUNDARY - 12.0)) {
        p->x = -(SH_COURSE_BOUNDARY - 12.0);
        if (p->vx < 0.0) p->vx *= -0.35;
    } else if (p->x > (SH_COURSE_BOUNDARY - 12.0)) {
        p->x = (SH_COURSE_BOUNDARY - 12.0);
        if (p->vx > 0.0) p->vx *= -0.35;
    }
    if (p->d < 0.0) {
        p->d = 0.0;
        if (p->vz > 0.0) p->vz = -2.0;
    }

    double groundY = sh_ground(p->x, p->d);

    /* Ramp launch detection when cresting a kicker at speed */
    if (!p->air) {
        double expectedY = prevY + p->vy * dt;
        if (p->y > groundY + 0.45 && p->speed > 14.0 && sh_ramp(p->x, p->d - 2.0) > 0.5) {
            p->air = true;
            p->airTime = 0.0;
            p->vy = fmax(4.5, (expectedY - groundY) / dt * 0.5);
            p->trickSpin = 0.0;
            p->trickFlip = 0.0;
            p->activeTrickName = NULL;
            p->evtJumped = true;
        }
    }

    if (p->air) {
        p->y += p->vy * dt;
        if (p->y <= groundY) {
            p->y = groundY;
            p->vy = 0.0;
            p->air = false;
            p->evtLanded = true;

            /* Score air tricks if airborne long enough */
            int spins = (int)llround(fabs(p->trickSpin) * 2.0) * 180;
            int flips = (int)llround(fabs(p->trickFlip));
            int pts = 0;
            if (p->airTime > 0.35 && (spins >= 180 || flips >= 1 || p->activeTrickName != NULL)) {
                pts = 100 + spins + flips * 250 + (p->activeTrickName ? 150 : 0);
                p->combo = (p->combo < 6) ? (p->combo + 1) : 6;
                p->comboTimer = 5.0;
                pts *= p->combo;
                p->score += pts;
                if (p->score > p->bestScore) p->bestScore = p->score;
                p->lastTrickPoints = pts;
                if (p->activeTrickName && spins >= 360) {
                    snprintf(p->lastTrickBanner, sizeof(p->lastTrickBanner), "%d %s +%d", spins, p->activeTrickName, pts);
                } else if (p->activeTrickName) {
                    snprintf(p->lastTrickBanner, sizeof(p->lastTrickBanner), "%s +%d", p->activeTrickName, pts);
                } else if (spins >= 180) {
                    snprintf(p->lastTrickBanner, sizeof(p->lastTrickBanner), "%d Spin +%d", spins, pts);
                } else {
                    snprintf(p->lastTrickBanner, sizeof(p->lastTrickBanner), "Big Air +%d", pts);
                }
                p->bannerTimer = 2.2;
                p->evtTrickScored = true;
            }
            p->trickSpin = 0.0;
            p->trickFlip = 0.0;
            p->activeTrickName = NULL;
            p->airTime = 0.0;
        }
    } else {
        p->y = groundY;
        p->vy = 0.0;
    }

    p->speed = hypot(p->vx, p->vz);

    /* Smooth pitch & carving roll for rendering + multiplayer packet */
    double forwardSlope = gx * fx + gz * fz;
    double targetPitch = p->air ? sh_clamp(p->vy * 0.05, -0.5, 0.5) : atan(forwardSlope);
    double targetRoll = sh_clamp(-turn * 0.38 * sh_clamp(p->speed / 18.0, 0.2, 1.0), -0.45, 0.45);
    double sBlend = 1.0 - exp(-10.0 * dt);
    p->pitch += (targetPitch - p->pitch) * sBlend;
    p->roll += (targetRoll - p->roll) * sBlend;

    /* Collectibles check */
    for (int i = 0; i < p->collectibleCount; i++) {
        SHCollectible *c = &p->collectibles[i];
        if (c->collected) continue;
        double dx = p->x - c->x;
        double dd = p->d - c->d;
        if (dx * dx + dd * dd < 12.25) { /* 3.5 m pickup radius */
            c->collected = true;
            p->collectiblesGathered++;
            int pts = 75 * p->combo;
            p->score += pts;
            if (p->score > p->bestScore) p->bestScore = p->score;
            p->comboTimer = 4.5;
            p->evtCollected = true;
        }
    }

    /* Base Village arrival: gentle stop + ready for chairlift */
    if (p->d >= SH_COURSE_LENGTH - 22.0) {
        p->d = SH_COURSE_LENGTH - 22.0;
        p->vx *= 0.85;
        p->vz *= 0.85;
        p->speed = hypot(p->vx, p->vz);
        p->evtReachedVillage = true;
    }
}

int sh_speed_mph(double metersPerSec) {
    /* km/h = m/s * 3.6; mph = km/h * 0.621371 = m/s * 2.236936 */
    return (int)llround(metersPerSec * 2.236936);
}

int sh_feet(double meters) {
    return (int)llround(meters * 3.28084);
}
