// Argument-passing checks for 32-bit iOS, called from abi.dart.
#include <stdint.h>
#define X __attribute__((visibility("default"), used))
X double abi_split(void* p, double a, double b, double c) { return a * 100 + b * 10 + c; }
X double abi_five(int a, int b, int c, int d, int e, double x, double y, int f) { return a + b + c + d + e + x * 100 + y * 1000 + f * 10000; }
X int64_t abi_long(int a, int64_t b, int c, int64_t d) { return a + b * 10 + c * 100 + d * 1000; }
X double abi_mixed(float a, double b, float c, int64_t d, double e, float f) { return a + b * 10 + c * 100 + d * 1000 + e * 10000 + f * 100000; }
X double abi_rect(void* p, double l, double t, double r, double b, void* q, void* s, int i) { return l + t * 10 + r * 100 + b * 1000 + i * 10000; }
X double abi_callback(double (*f)(int, double, double, int64_t, float, double)) { return f(1, 2.5, 3.5, 4, 5.5f, 6.5); }
