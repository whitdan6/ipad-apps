#import <Foundation/Foundation.h>
#import <ImageIO/ImageIO.h>
#import <CoreGraphics/CoreGraphics.h>
#include "SDL_image.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static char *dup_png_path(const char *file) {
    size_t n = strlen(file);
    if (n < 4) return NULL;
    char *out = (char *)malloc(n + 1);
    if (!out) return NULL;
    memcpy(out, file, n + 1);
    memcpy(out + n - 3, "png", 3);
    return out;
}

SDL_Surface *IMG_Load(const char *file) {
    if (!file) return NULL;
    const char *path = file;
    char *alt = NULL;
    size_t n = strlen(file);
    if (n >= 4 && strcasecmp(file + n - 4, ".xpm") == 0) {
        alt = dup_png_path(file);
        if (alt) path = alt;
    }

    NSString *nsPath = [NSString stringWithUTF8String:path];
    NSURL *url = [NSURL fileURLWithPath:nsPath];
    CGImageSourceRef source = CGImageSourceCreateWithURL((__bridge CFURLRef)url, NULL);
    free(alt);
    if (!source) return NULL;
    CGImageRef image = CGImageSourceCreateImageAtIndex(source, 0, NULL);
    CFRelease(source);
    if (!image) return NULL;

    size_t w = CGImageGetWidth(image);
    size_t h = CGImageGetHeight(image);
    SDL_Surface *surf = SDL_CreateRGBSurface(SDL_SWSURFACE, (int)w, (int)h, 32,
                                             0x00FF0000, 0x0000FF00, 0x000000FF, 0xFF000000);
    if (!surf) {
        CGImageRelease(image);
        return NULL;
    }

    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    /* Draw premultiplied BGRA, then un-premultiply so SuperTux sees straight alpha. */
    CGContextRef ctx = CGBitmapContextCreate(surf->pixels, w, h, 8, surf->pitch, cs,
                                            kCGBitmapByteOrder32Little | kCGImageAlphaPremultipliedFirst);
    CGColorSpaceRelease(cs);
    if (!ctx) {
        CGImageRelease(image);
        SDL_FreeSurface(surf);
        return NULL;
    }
    CGContextClearRect(ctx, CGRectMake(0, 0, w, h));
    CGContextDrawImage(ctx, CGRectMake(0, 0, w, h), image);
    CGContextRelease(ctx);
    CGImageRelease(image);

    for (int y = 0; y < (int)h; y++) {
        uint8_t *row = (uint8_t *)surf->pixels + y * surf->pitch;
        for (int x = 0; x < (int)w; x++) {
            uint8_t *p = row + x * 4;
            uint8_t b = p[0], g = p[1], r = p[2], a = p[3];
            if (a == 0) {
                p[0] = p[1] = p[2] = 0;
            } else if (a < 255) {
                p[0] = (uint8_t)((b * 255) / a);
                p[1] = (uint8_t)((g * 255) / a);
                p[2] = (uint8_t)((r * 255) / a);
            }
        }
    }
    return surf;
}
