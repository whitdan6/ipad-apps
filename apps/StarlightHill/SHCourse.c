#include "SHCourse.h"
#include <math.h>
#include <stddef.h>
#include <stdint.h>

#ifndef M_PI
#define M_PI 3.14159265358979323846
#endif

static bool g_initialized = false;

double sh_local(double d) {
    double m = fmod(d, SH_COURSE_LENGTH);
    return m < 0.0 ? m + SH_COURSE_LENGTH : m;
}

double sh_clamp(double x, double lo, double hi) {
    if (x < lo) return lo;
    if (x > hi) return hi;
    return x;
}

double sh_smooth(double x) {
    double u = sh_clamp(x, 0.0, 1.0);
    return u * u * (3.0 - 2.0 * u);
}

/* Trail metadata matching resort.ts */
typedef struct {
    double width;
    double camber;
    double relief;
} SHTrailInfo;

static const SHTrailInfo kTrails[4] = {
    /* park    */ { 34.0, 1.7, 1.4 },
    /* cruiser */ { 39.0, 1.0, 1.8 },
    /* pines   */ { 25.0, 2.1, 3.2 },
    /* glacier */ { 21.0, 2.8, 6.0 }
};

/* Monotone cubic Hermite splines matching resort.ts */
typedef struct {
    int count;
    double z[18];
    double x[18];
    double tangent[18];
} SHSpline;

static SHSpline g_splines[4];

static void init_spline(SHSpline *s, const double (*pts)[2], int count) {
    s->count = count;
    double slopes[18];
    for (int i = 0; i < count; i++) {
        s->z[i] = pts[i][0];
        s->x[i] = pts[i][1];
    }
    for (int i = 0; i < count - 1; i++) {
        slopes[i] = (s->x[i + 1] - s->x[i]) / (s->z[i + 1] - s->z[i]);
    }
    for (int i = 0; i < count; i++) {
        if (i == 0 || i == count - 1) {
            s->tangent[i] = 0.0;
        } else {
            double a = slopes[i - 1];
            double b = slopes[i];
            s->tangent[i] = (a * b > 0.0) ? (2.0 * a * b) / (a + b) : 0.0;
        }
    }
}

static double eval_spline(const SHSpline *s, double d) {
    int i = 0;
    while (i + 2 < s->count && s->z[i + 1] < d) {
        i++;
    }
    double start = s->z[i];
    double a = s->x[i];
    double end = s->z[i + 1];
    double b = s->x[i + 1];
    double span = end - start;
    double t = sh_clamp((d - start) / span, 0.0, 1.0);
    return a + (b - a) * sh_smooth(t) +
           span * t * (1.0 - t) * ((1.0 - t) * s->tangent[i] - t * s->tangent[i + 1]);
}

/* Caves, forks, connectors, jumps, lips */
typedef struct { double x; double start; double end; } SHGallery;
static const double kCaveStarts[3] = { 430.0, 940.0, 1750.0 };
static SHGallery g_caves[3];
static const SHGallery kHollow = { 77.0, 1380.0, 1416.0 };
static const double kOpening = 7.0;
static const double kOutside = 12.0;

static const double kParkStart = 330.0;
static const double kParkEnd = 1910.0;

static const double kForks[4][2] = {
    { 365.0, 585.0 },
    { 640.0, 916.0 },
    { 980.0, 1250.0 },
    { 1540.0, 1850.0 }
};

typedef struct { int from; int to; double start; double end; } SHConnector;
static const SHConnector kConnectors[3] = {
    { SHRunCruiser, SHRunPark,    630.0,  930.0 },
    { SHRunCruiser, SHRunPines,  1040.0, 1320.0 },
    { SHRunPines,   SHRunGlacier,1450.0, 1710.0 }
};

static SHJump g_jumps[11];

typedef struct { double x; double d; bool drop; } SHLip;
static SHLip g_lips[11];

static const double kTowX = -14.0;
static const double kTowD = 815.0;
static const double kTowTop = 895.0;
static const double kTowEnd = 993.0;

static const double kWaterfallX = 177.0;
static const double kWaterfallD = 1150.0;
static const double kWaterfallEnd = 1204.0;

static double g_liftHeights[SH_LIFT_STATIONS + 1];
static double g_guideHeight = 0.0;
static double g_rampGuide = 0.0;

/* aurora.ts hash/noise/contour (exact 32-bit imul semantics) */
static double sh_hash(int32_t i, int32_t j) {
    uint32_t n = (uint32_t)((int32_t)((uint32_t)i * 374761393u) + (int32_t)((uint32_t)j * 668265263u));
    n = (uint32_t)((n ^ (n >> 13)) * 1274126177u);
    uint32_t u = (n ^ (n >> 16));
    return (double)u / 2147483648.0 - 1.0;
}

static double sh_noise(double x, double d) {
    int32_t i = (int32_t)floor(x);
    int32_t j = (int32_t)floor(d);
    double a = sh_smooth(x - (double)i);
    double b = sh_smooth(d - (double)j);
    double h00 = sh_hash(i, j);
    double h10 = sh_hash(i + 1, j);
    double h01 = sh_hash(i, j + 1);
    double h11 = sh_hash(i + 1, j + 1);
    return (h00 * (1.0 - a) + h10 * a) * (1.0 - b) +
           (h01 * (1.0 - a) + h11 * a) * b;
}

static double sh_contour(double x, double d) {
    double u = x + sh_noise(x / 53.0, d / 58.0) * 13.0;
    double v = d + sh_noise(x / 77.0, d / 62.0) * 17.0;
    return sh_noise(u / 42.0, v / 67.0) +
           0.45 * sh_noise(u / 21.0, v / 31.0) +
           0.19 * sh_noise(u / 9.0, v / 14.0) +
           0.08 * sh_noise(u / 6.0, v / 8.0);
}

/* ridge.ts shoulder */
static double sh_shoulder(const SHGallery *c, double dx, double d, double inner, double outer, bool wild) {
    double r = fabs(dx);
    if (r <= inner + 1.25 || r >= outer + 78.0) return 0.0;
    bool chute = (!wild && dx > 0.0);
    double runout = chute ? (c->end - 24.0) : (c->end + 32.0);
    double along = sh_smooth((d - c->start + 36.0) / 49.0) *
                   sh_smooth((runout - d) / (chute ? 19.0 : 47.0));
    if (along == 0.0) return 0.0;
    double phase = d * 0.071 + dx * 0.036;
    double spread = (wild ? 59.0 : 39.0) + 9.0 * sin(phase) + 6.0 * sin(dx * 0.09);
    double crest = (wild ? 21.0 : 10.5) * (1.0 + 0.14 * cos(phase) + 0.05 * sin(d * 0.23 + dx * 0.19));
    return crest * along *
           sh_smooth((r - inner - 1.25) / (outer - inner - 1.25)) *
           sh_smooth(1.0 - (r - outer) / spread);
}

static void sh_wood_lines(double d, double *out_log, double *out_high, double *out_cabin) {
    double z = sh_local(d);
    double x = eval_spline(&g_splines[SHRunPines], z);
    double split = 0.0;
    for (int i = 0; i < 4; i++) {
        double m = fmin(z - kForks[i][0], kForks[i][1] - z);
        split += sh_smooth(m / 66.0);
    }
    double branch = sh_smooth(fmin(z - 730.0, 940.0 - z) / 96.0);
    *out_log = x + split * 10.0;
    *out_high = x - split * 10.0;
    *out_cabin = x - split * 10.0 + (40.0 - x + split * 10.0) * branch +
                 9.0 * sh_smooth(fmin(z - 850.0, 897.0 - z) / 13.0);
}

void sh_course_init(void) {
    if (g_initialized) return;
    g_initialized = true;

    static const double parkPts[13][2] = {
        {0, 0}, {54, 0}, {150, -48}, {300, -138}, {510, -198}, {790, -159},
        {1080, -207}, {1390, -154}, {1700, -202}, {1870, -161}, {2040, -90},
        {2220, 0}, {2600, 0}
    };
    static const double cruiserPts[13][2] = {
        {0, 0}, {54, 0}, {150, -21}, {300, -46}, {490, -85}, {720, -37},
        {985, -76}, {1220, -38}, {1520, -94}, {1800, -43}, {1960, -55},
        {2220, 0}, {2600, 0}
    };
    static const double pinesPts[15][2] = {
        {0, 0}, {54, 0}, {150, 21}, {300, 46}, {490, 82}, {705, 39},
        {940, 79}, {1190, 38}, {1380, 77}, {1420, 77}, {1620, 37},
        {1830, 82}, {2000, 41}, {2220, 0}, {2600, 0}
    };
    static const double glacierPts[17][2] = {
        {0, 0}, {54, 0}, {150, 48}, {300, 138}, {430, 191}, {526, 191},
        {740, 146}, {940, 201}, {1036, 201}, {1210, 162}, {1390, 206},
        {1610, 151}, {1750, 194}, {1846, 194}, {2040, 90}, {2220, 0}, {2600, 0}
    };

    init_spline(&g_splines[SHRunPark], parkPts, 13);
    init_spline(&g_splines[SHRunCruiser], cruiserPts, 13);
    init_spline(&g_splines[SHRunPines], pinesPts, 15);
    init_spline(&g_splines[SHRunGlacier], glacierPts, 17);

    for (int i = 0; i < 3; i++) {
        g_caves[i].x = eval_spline(&g_splines[SHRunGlacier], kCaveStarts[i]);
        g_caves[i].start = kCaveStarts[i];
        g_caves[i].end = kCaveStarts[i] + 96.0;
    }

    /* Jumps matching course.ts */
    g_jumps[0] = (SHJump){ 0.0, 78.0, 8.0, 0 };
    static const double cruiserLips[3] = { 419.0, 970.0, 1660.0 };
    for (int i = 0; i < 3; i++) {
        g_jumps[1 + i] = (SHJump){ eval_spline(&g_splines[SHRunCruiser], cruiserLips[i]), cruiserLips[i], 11.0, 0 };
    }
    static const double parkLips[6] = { 380.0, 610.0, 950.0, 1295.0, 1640.0, 1860.0 };
    static const int parkKinds[6] = { 1, 0, 1, 2, 3, 2 };
    for (int i = 0; i < 6; i++) {
        g_jumps[4 + i] = (SHJump){ eval_spline(&g_splines[SHRunPark], parkLips[i]), parkLips[i], 11.0, parkKinds[i] };
    }
    g_jumps[10] = (SHJump){ 0.0, 2510.0, 22.0, 2 };

    /* Forest & glacier lips */
    static const double forestLipDs[4] = { 464.0, 728.0, 1084.0, 1666.0 };
    int li = 0;
    for (int i = 0; i < 4; i++) {
        double l, h, c;
        sh_wood_lines(forestLipDs[i], &l, &h, &c);
        g_lips[li++] = (SHLip){ l, forestLipDs[i], false };
        g_lips[li++] = (SHLip){ h, forestLipDs[i], true };
    }
    static const double glacierDropDs[3] = { 655.0, 1530.0, 1900.0 };
    for (int i = 0; i < 3; i++) {
        g_lips[li++] = (SHLip){ eval_spline(&g_splines[SHRunGlacier], glacierDropDs[i]), glacierDropDs[i], true };
    }

    /* Chairlift cable heights (travel.ts) */
    double span = (SH_LIFT_BASE_D - SH_LIFT_TOP_D) / (double)SH_LIFT_STATIONS;
    static const double topClear[5] = { 0.0, 14.0, 15.6, 13.0, 19.0 };
    static const double botClear[7] = { 0.0, 9.0, 11.0, 14.0, 10.0, 14.0, 22.0 };
    for (int i = 0; i <= SH_LIFT_STATIONS; i++) {
        double d = SH_LIFT_TOP_D + (double)i * span;
        int end = (i < SH_LIFT_STATIONS - i) ? i : (SH_LIFT_STATIONS - i);
        if (end == 0) {
            g_liftHeights[i] = sh_bed(d) + 4.3;
        } else if (i <= 4) {
            g_liftHeights[i] = sh_bed(d) + topClear[i];
        } else if (i >= SH_LIFT_STATIONS - 6) {
            g_liftHeights[i] = sh_bed(d) + botClear[end];
        } else {
            g_liftHeights[i] = sh_bed(d) + 32.0 + 15.0 * sh_smooth(1.0 - fabs(d - 910.0) / 240.0);
        }
    }
    g_guideHeight = sh_bed(SH_LIFT_TOP_D + span * (1.0 / 8.0)) + 10.0;
    double rampDist = SH_LIFT_TOP_D + span * 1.5;
    g_rampGuide = sh_ground(sh_lift_x(rampDist), rampDist) + 14.5;
}

double sh_center(SHRun run, double d) {
    sh_course_init();
    if (run < 0 || run > 3) return 0.0;
    return eval_spline(&g_splines[run], sh_local(d));
}

double sh_width(SHRun run, double d) {
    if (run < 0 || run > 3) return 30.0;
    return kTrails[run].width + 4.0 * sin(sh_local(d) / 71.0 + kTrails[run].camber);
}

SHRun sh_current_run(double x, double d) {
    sh_course_init();
    double z = sh_local(d);
    if (z < 60.0) return SHRunSummit;
    if (z >= SH_LAKE_START) return (z <= SH_LAKE_END) ? SHRunLake : SHRunVillage;
    SHRun best = SHRunCruiser;
    double gap = fabs(x - eval_spline(&g_splines[SHRunCruiser], z));
    for (int i = 0; i < 4; i++) {
        double dx = fabs(x - eval_spline(&g_splines[i], z));
        if (dx < gap) {
            gap = dx;
            best = (SHRun)i;
        }
    }
    return best;
}

const char *sh_run_name(SHRun run) {
    switch (run) {
        case SHRunPark: return "Terrain Park";
        case SHRunCruiser: return "Starlight Cruiser";
        case SHRunPines: return "Whispering Pines";
        case SHRunGlacier: return "Glacier Caves";
        case SHRunSummit: return "Starlight Summit";
        case SHRunLake: return "Frozen Lake";
        case SHRunVillage: return "Base Village";
        default: return "Starlight Hill";
    }
}

static double track_x(const SHConnector *c, double z) {
    double t = sh_smooth((z - c->start) / (c->end - c->start));
    return eval_spline(&g_splines[c->from], z) * (1.0 - t) +
           eval_spline(&g_splines[c->to], z) * t;
}

void sh_section(double z, SHSection *out) {
    sh_course_init();
    out->z = z;
    out->fade = sh_smooth((z - 65.0) / 255.0) * sh_smooth((SH_LAKE_START - z) / 310.0);
    const SHConnector *link = NULL;
    for (int i = 0; i < 3; i++) {
        if (z >= kConnectors[i].start && z <= kConnectors[i].end) {
            link = &kConnectors[i];
            break;
        }
    }
    out->path = link ? track_x(link, z) : INFINITY;
    out->cut = link ? sh_smooth(fmin(z - link->start, link->end - z) / 60.0) : 0.0;
    for (int i = 0; i < 4; i++) {
        double x = eval_spline(&g_splines[i], z);
        double w = kTrails[i].width + 4.0 * sin(z / 71.0 + kTrails[i].camber);
        double bank = sh_clamp((x - eval_spline(&g_splines[i], z - 50.0) +
                                x - eval_spline(&g_splines[i], z + 50.0)) / 12.0, -1.0, 1.0);
        double floorVal = kTrails[i].relief * sin(z / (i == SHRunGlacier ? 43.0 : 85.0) + (double)i) +
                          (i == SHRunCruiser ? 0.6 * sin(z / 11.0) : 0.0);
        out->valleys[i] = (SHValley){ i, x, w, bank, kTrails[i].camber, floorVal };
    }
}

static double relief_at(double x, const SHSection *row) {
    if (row->fade == 0.0) return 0.0;
    double z = row->z;
    double ridge = 1.0;
    double total = 0.0;
    double weights = 0.0;
    for (int i = 0; i < 4; i++) {
        const SHValley *v = &row->valleys[i];
        double u = (x - v->x) / v->w;
        double a = fabs(u);
        double weight = 1.0 - sh_smooth((a - 0.5) / 1.42);
        if (weight == 0.0) continue;
        ridge *= (1.0 - weight);
        double bowl = v->camber * (u * u + v->bank * u) +
                      (v->id == SHRunPark ? 6.0 * sh_smooth((a - 0.65) / 0.45) : 0.0);
        total += (v->floor + bowl) * weight;
        weights += weight;
    }
    double hills = 14.0 +
                   3.0 * sin(z / 54.0 + x / 26.0) +
                   2.3 * cos(z / 31.0 - x / 17.0) +
                   1.4 * sin(z / 14.0 + x / 11.0);
    double terrain = ridge * hills + ((1.0 - ridge) * total) / (weights != 0.0 ? weights : 1.0);
    double dx = fabs(x - row->path);
    return row->fade * (terrain * (1.0 - 0.78 * row->cut * (1.0 - sh_smooth((dx - 4.0) / 22.0))));
}

static double eased_distance(double d, double at) {
    double u = sh_clamp((d - at) / 20.0, 0.0, 1.0);
    double tail = d - at - 20.0;
    return 20.0 * (u * u * u) * (1.0 - 0.5 * u) + (tail > 0.0 ? tail : 0.0);
}

double sh_lap_drop(void) {
    return SH_COURSE_GRADE * (SH_COURSE_LENGTH - (SH_LAKE_END - SH_LAKE_START) - 20.0);
}

double sh_bed(double d) {
    double z = sh_local(d);
    double lapDrop = sh_lap_drop();
    return -lapDrop * floor(d / SH_COURSE_LENGTH) -
           SH_COURSE_GRADE * (z - eased_distance(z, SH_LAKE_START - 20.0) + eased_distance(z, SH_LAKE_END));
}

double sh_ramp(double x, double d) {
    sh_course_init();
    double z = sh_local(d);
    for (int i = 0; i < 11; i++) {
        const SHJump *j = &g_jumps[i];
        double u = z - j->lip;
        if (u < -16.0 || u > 46.0 || fabs(x - j->x) >= j->width) continue;
        double edge = sh_clamp((j->width - fabs(x - j->x)) / 3.0, 0.0, 1.0);
        double deck = (j->kind == 1) ? 14.0 : 0.0;
        double h;
        if (u < 0.0) {
            h = pow((16.0 + u) / 16.0, (j->kind == 3) ? 2.8 : 1.65);
        } else if (u <= deck) {
            h = 1.0;
        } else {
            h = 0.5 + 0.5 * cos(M_PI * sh_clamp((u - deck) / (46.0 - deck), 0.0, 1.0));
        }
        double rise = (j->kind == 3) ? 5.0 : (j->kind == 2 ? 4.4 : 3.0);
        return rise * edge * h;
    }
    return 0.0;
}

static double forest_height(double x, double z) {
    double total = 0.0;
    for (int i = 0; i < 11; i++) {
        const SHLip *lip = &g_lips[i];
        double u = z - lip->d;
        if (u < -30.0 || u > 50.0) continue;
        double edge = sh_smooth((10.0 - fabs(x - lip->x)) / 6.0);
        if (lip->drop) {
            double s = sin(M_PI * sh_clamp(u / 50.0, 0.0, 1.0));
            total += edge * (7.0 * sh_smooth(1.0 + u / 30.0) * sh_smooth(1.0 - u / 7.0) - 2.9 * s * s);
        } else {
            total += edge * (1.8 * sh_smooth(1.0 + u / 12.0) * sh_smooth(1.0 - u / 9.0));
        }
    }
    return total;
}

static double ridge_height(double x, double z) {
    return 26.0 *
           sh_smooth((z - kTowD) / (kTowTop - kTowD)) *
           sh_smooth((kTowEnd + 38.0 - z) / 38.0) *
           sh_smooth((38.0 - fabs(x - kTowX)) / 32.0);
}

double sh_ground_section(double x, double d, const SHSection *row) {
    sh_course_init();
    double z = row->z;
    double blend = 1.0;
    double ridge = 0.0;

    for (int i = 0; i < 4; i++) {
        const SHGallery *c = (i < 3) ? &g_caves[i] : &kHollow;
        if (i < 3 && z > c->start - 36.0 && z < c->end + 32.0) {
            ridge = sh_shoulder(c, x - c->x, z, kOpening, kOutside, false);
        }
        double m = fmax(fmax(c->start - z, z - c->end), fabs(x - c->x) - 14.0);
        double sb = sh_smooth(m / 32.0);
        if (sb < blend) blend = sb;
    }

    if (z >= kParkStart - 50.0 && z < kParkEnd + 50.0) {
        double dx = fabs(x - row->valleys[0].x);
        double m = fmax(fmax(kParkStart - z, z - kParkEnd), dx - 12.0);
        double sb = sh_smooth(m / 16.0);
        if (sb < blend) blend = sb;
    }

    double bank = fabs(x) - (SH_COURSE_BOUNDARY - 32.0);
    if (bank < 0.0) bank = 0.0;

    return sh_bed(d) +
           ridge +
           0.018 * bank * bank +
           blend * (relief_at(x, row) +
                    row->fade * sh_smooth((fabs(x) - 210.0) / 38.0) * 2.0 * sh_contour(x, z)) +
           sh_ramp(x, z) +
           forest_height(x, z) +
           ridge_height(x, z);
}

double sh_ground(double x, double d) {
    SHSection row;
    sh_section(sh_local(d), &row);
    return sh_ground_section(x, d, &row);
}

double sh_elevation(double x, double d) {
    return SH_COURSE_SUMMIT * (1.0 + sh_ground(x, d) / sh_lap_drop());
}

void sh_gradient(double x, double d, double *out_gx, double *out_gz) {
    const double r = 0.55;
    *out_gx = (sh_ground(x + r, d) - sh_ground(x - r, d)) / (2.0 * r);
    *out_gz = (sh_ground(x, d - r) - sh_ground(x, d + r)) / (2.0 * r);
}

bool sh_on_lake(double x, double d) {
    double z = sh_local(d);
    return (z >= SH_LAKE_START && z <= SH_LAKE_END &&
            fabs(x) < 110.0 + 18.0 * sin((z - SH_LAKE_START) / 56.0));
}

static double sh_creek(double z) {
    return eval_spline(&g_splines[SHRunGlacier], z) + 5.0 * sin(z / 25.0);
}

SHSurface sh_surface_at(double x, double d) {
    sh_course_init();
    SHSection row;
    sh_section(sh_local(d), &row);
    double z = row.z;
    for (int i = 0; i < 3; i++) {
        if (z >= g_caves[i].start && z <= g_caves[i].end) {
            if (fabs(x - g_caves[i].x) < kOutside) {
                return (x - g_caves[i].x < 1.5) ? SHSurfaceIce : SHSurfacePacked;
            }
        }
    }
    if (sh_on_lake(x, z) ||
        (z > kWaterfallD - 10.0 && z < kWaterfallEnd && fabs(x - kWaterfallX) < 5.0)) {
        return SHSurfaceIce;
    }
    if (z >= SH_LAKE_START) return (fabs(x) < 70.0) ? SHSurfacePacked : SHSurfacePowder;
    if (z > 37.0 && z < 64.0 && fabs(x) < 6.0) return SHSurfaceIce;
    if (z < 90.0) return (fabs(x) < 28.0) ? SHSurfacePacked : SHSurfacePowder;
    if (fabs(x - row.path) < 8.0 || sh_ramp(x, z) > 0.02) return SHSurfacePacked;
    if (z > 300.0 && z < 2010.0 && fabs(x - sh_creek(z)) < 7.0) return SHSurfaceIce;
    for (int i = 0; i < 4; i++) {
        const SHValley *v = &row.valleys[i];
        double dx = fabs(x - v->x);
        if (dx > v->w) continue;
        if (v->id == SHRunPines && z > 340.0) {
            double l, h, c;
            sh_wood_lines(z, &l, &h, &c);
            for (int li = 0; li < 11; li++) {
                if (g_lips[li].drop && z > g_lips[li].d && z < g_lips[li].d + 56.0 &&
                    fabs(x - g_lips[li].x) < 12.0) {
                    return SHSurfacePowder;
                }
            }
            return (fmin(fabs(x - h), fabs(x - l)) < 4.0) ? SHSurfacePacked : SHSurfacePowder;
        }
        if (v->id == SHRunCruiser && dx > v->w * 0.68 + 5.0 * sin(z / 25.0)) {
            return SHSurfacePowder;
        }
        return SHSurfacePacked;
    }
    return SHSurfacePowder;
}

double sh_fall_line(double x, double d) {
    sh_course_init();
    double z = sh_local(d);
    if (z < 60.0) return x;
    if (z > 2040.0) return 0.0;
    SHRun run = sh_current_run(x, d);
    if (run == SHRunSummit || run == SHRunLake || run == SHRunVillage) return x;
    double target = sh_center(run, z);
    if (run == SHRunPines && z > 340.0 && z < 1940.0) {
        double l, h, c;
        sh_wood_lines(z, &l, &h, &c);
        target = (fabs(x - h) < fabs(x - l)) ? h : l;
        if (fabs(x - c) < fabs(x - target)) target = c;
    }
    for (int i = 0; i < 3; i++) {
        if (z >= kConnectors[i].start && z <= kConnectors[i].end) {
            double tx = track_x(&kConnectors[i], z);
            if (fabs(x - tx) < 12.0 && fabs(x - tx) + 6.0 < fabs(x - target)) {
                target = tx;
            }
        }
    }
    return (fabs(target - x) < sh_width(run, z)) ? target : x;
}

double sh_lift_x(double d) {
    return (SH_LIFT_BASE_X * (d - SH_LIFT_TOP_D)) / (SH_LIFT_BASE_D - SH_LIFT_TOP_D);
}

double sh_lift_cable(double d) {
    sh_course_init();
    double span = (SH_LIFT_BASE_D - SH_LIFT_TOP_D) / (double)SH_LIFT_STATIONS;
    double k = sh_clamp((d - SH_LIFT_TOP_D) / span, 0.0, (double)SH_LIFT_STATIONS);
    if (k < 1.0) {
        if (k <= 0.125) return g_liftHeights[0] + (g_guideHeight - g_liftHeights[0]) * k * 8.0;
        double t = (k * 8.0 - 1.0) / 7.0;
        return g_guideHeight + (g_liftHeights[1] - g_guideHeight) * t - 6.0 * t * (1.0 - t);
    }
    if (k < 2.0) {
        double t = (k < 1.5) ? (k - 1.0) * 2.0 : (k - 1.5) * 2.0;
        double a = (k < 1.5) ? g_liftHeights[1] : g_rampGuide;
        double b = (k < 1.5) ? g_rampGuide : g_liftHeights[2];
        return a + (b - a) * t - 1.75 * t * (1.0 - t);
    }
    int i = (int)floor(k);
    if (i >= SH_LIFT_STATIONS) i = SH_LIFT_STATIONS - 1;
    double t = k - (double)i;
    return g_liftHeights[i] + t * (g_liftHeights[i + 1] - g_liftHeights[i]) - 7.0 * t * (1.0 - t);
}

int sh_jump_count(void) {
    sh_course_init();
    return 11;
}

SHJump sh_jump_at(int index) {
    sh_course_init();
    if (index < 0 || index >= 11) return (SHJump){0,0,0,0};
    return g_jumps[index];
}
