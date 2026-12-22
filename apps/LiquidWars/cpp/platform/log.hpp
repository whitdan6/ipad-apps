#ifndef LOG_HPP
#define LOG_HPP

#include <stdio.h>

#define logInfo(...) do { fprintf(stderr, "LiquidWars: "); fprintf(stderr, __VA_ARGS__); fprintf(stderr, "\n"); } while (0)

#endif
