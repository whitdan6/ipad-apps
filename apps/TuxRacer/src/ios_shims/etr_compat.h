#ifndef IOS_SHIM_ETR_COMPAT_H
#define IOS_SHIM_ETR_COMPAT_H

#ifdef __cplusplus
#include <algorithm>
#include <cmath>

// Clang does not support GCC's -fsingle-precision-constant, so with ETR_DOUBLE=float
// literals like 1.0 or 0.5 are double. Provide mixed float/double min/max helpers.
inline float min(float a, double b) { float bf = (float)b; return a < bf ? a : bf; }
inline float min(double a, float b) { float af = (float)a; return af < b ? af : b; }
inline float max(float a, double b) { float bf = (float)b; return a > bf ? a : bf; }
inline float max(double a, float b) { float af = (float)a; return af > b ? af : b; }
inline float min(float a, int b)    { float bf = (float)b; return a < bf ? a : bf; }
inline float min(int a, float b)    { float af = (float)a; return af < b ? af : b; }
inline float max(float a, int b)    { float bf = (float)b; return a > bf ? a : bf; }
inline float max(int a, float b)    { float af = (float)a; return af > b ? af : b; }
#endif

#endif
