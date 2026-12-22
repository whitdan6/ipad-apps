#ifndef SH_COURSE_H
#define SH_COURSE_H

#include <stdbool.h>

#ifdef __cplusplus
extern "C" {
#endif

#define SH_COURSE_LENGTH 2600.0
#define SH_COURSE_BOUNDARY 260.0
#define SH_COURSE_SUMMIT 2400.0
#define SH_COURSE_GRADE 0.22
#define SH_LAKE_START 2220.0
#define SH_LAKE_END 2400.0
#define SH_TRAIL_START 300.0

#define SH_LIFT_BASE_X -42.0
#define SH_LIFT_BASE_D 2580.0
#define SH_LIFT_TOP_D -12.0
#define SH_LIFT_STATIONS 36
#define SH_LIFT_DURATION 72.0

typedef enum {
    SHRunPark = 0,
    SHRunCruiser = 1,
    SHRunPines = 2,
    SHRunGlacier = 3,
    SHRunSummit = 4,
    SHRunLake = 5,
    SHRunVillage = 6
} SHRun;

typedef enum {
    SHSurfacePowder = 0,
    SHSurfaceIce = 1,
    SHSurfacePacked = 2
} SHSurface;

typedef struct {
    int id;
    double x;
    double w;
    double bank;
    double camber;
    double floor;
} SHValley;

typedef struct {
    double z;
    double fade;
    double path;
    double cut;
    SHValley valleys[4];
} SHSection;

typedef struct {
    double x;
    double lip;
    double width;
    int kind; /* 0=kicker, 1=tabletop, 2=big air, 3=bowl */
} SHJump;

typedef struct {
    double x;
    double d;
    bool collected;
} SHCollectible;

void sh_course_init(void);

double sh_local(double d);
double sh_clamp(double x, double lo, double hi);
double sh_smooth(double x);

double sh_center(SHRun run, double d);
double sh_width(SHRun run, double d);
SHRun sh_current_run(double x, double d);
const char *sh_run_name(SHRun run);

void sh_section(double z, SHSection *out);
double sh_bed(double d);
double sh_lap_drop(void);
double sh_ramp(double x, double d);
double sh_ground_section(double x, double d, const SHSection *row);
double sh_ground(double x, double d);
double sh_elevation(double x, double d);
void sh_gradient(double x, double d, double *out_gx, double *out_gz);

bool sh_on_lake(double x, double d);
SHSurface sh_surface_at(double x, double d);
double sh_fall_line(double x, double d);

/* Chairlift path (travel.ts) */
double sh_lift_x(double d);
double sh_lift_cable(double d);

/* Static course props */
int sh_jump_count(void);
SHJump sh_jump_at(int index);

#ifdef __cplusplus
}
#endif

#endif /* SH_COURSE_H */
