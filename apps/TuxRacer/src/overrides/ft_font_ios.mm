#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <CoreText/CoreText.h>
#include "ft_font.h"
#include <map>
#include <vector>
#include <cmath>
#include <cstring>

struct AtlasPage {
    GLuint texId;
    int width;
    int height;
    int penX;
    int penY;
    int rowH;
};

struct GlyphInfo {
    int page;
    float u0, v0, u1, v1;
    float bearingX;
    float bearingY;
    float w;
    float h;
    float advance;
    bool hasBitmap;
};

struct FTFontImpl {
    CGFontRef cgFont;
    CTFontRef ctFont;
    float size;
    vector<AtlasPage> pages;
    map<uint32_t, GlyphInfo> glyphs;

    FTFontImpl() : cgFont(NULL), ctFont(NULL), size(18.0f) {}

    void clearGL() {
        for (size_t i = 0; i < pages.size(); ++i) {
            if (pages[i].texId) glDeleteTextures(1, &pages[i].texId);
        }
        pages.clear();
        glyphs.clear();
    }

    ~FTFontImpl() {
        clearGL();
        if (ctFont) CFRelease(ctFont);
        if (cgFont) CFRelease(cgFont);
    }

    int allocPage(int minDim) {
        int dim = 512;
        while (dim < minDim && dim < 1024) dim <<= 1;
        AtlasPage p;
        p.width = dim;
        p.height = dim;
        p.penX = 1;
        p.penY = 1;
        p.rowH = 0;
        p.texId = 0;

        GLint prevTex = 0;
        glGetIntegerv(GL_TEXTURE_BINDING_2D, &prevTex);
        glGenTextures(1, &p.texId);
        glBindTexture(GL_TEXTURE_2D, p.texId);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
        std::vector<unsigned char> zeros((size_t)dim * (size_t)dim, 0);
        glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
        glTexImage2D(GL_TEXTURE_2D, 0, GL_ALPHA, dim, dim, 0, GL_ALPHA, GL_UNSIGNED_BYTE, &zeros[0]);
        glPixelStorei(GL_UNPACK_ALIGNMENT, 4);
        glBindTexture(GL_TEXTURE_2D, (GLuint)prevTex);

        pages.push_back(p);
        return (int)pages.size() - 1;
    }

    const GlyphInfo* getGlyph(uint32_t cp) {
        map<uint32_t, GlyphInfo>::const_iterator it = glyphs.find(cp);
        if (it != glyphs.end()) return &it->second;

        GlyphInfo g;
        memset(&g, 0, sizeof(g));
        if (!ctFont) {
            glyphs[cp] = g;
            return &glyphs[cp];
        }

        UniChar chars[2];
        CFIndex count = 0;
        if (cp <= 0xFFFF) {
            chars[0] = (UniChar)cp;
            count = 1;
        } else if (cp <= 0x10FFFF) {
            uint32_t v = cp - 0x10000;
            chars[0] = (UniChar)(0xD800 + (v >> 10));
            chars[1] = (UniChar)(0xDC00 + (v & 0x3FF));
            count = 2;
        } else {
            chars[0] = '?';
            count = 1;
        }

        CGGlyph cgg[2] = { 0, 0 };
        bool ok = CTFontGetGlyphsForCharacters(ctFont, chars, cgg, count);
        if (!ok || cgg[0] == 0) {
            UniChar q = '?';
            CTFontGetGlyphsForCharacters(ctFont, &q, cgg, 1);
        }

        CGSize adv = CGSizeZero;
        CTFontGetAdvancesForGlyphs(ctFont, kCTFontOrientationHorizontal, &cgg[0], &adv, 1);
        g.advance = (float)adv.width;

        CGRect bbox = CTFontGetBoundingRectsForGlyphs(ctFont, kCTFontOrientationHorizontal, &cgg[0], NULL, 1);
        int x0 = (int)floorf((float)bbox.origin.x) - 1;
        int y0 = (int)floorf((float)bbox.origin.y) - 1;
        int x1 = (int)ceilf((float)(bbox.origin.x + bbox.size.width)) + 1;
        int y1 = (int)ceilf((float)(bbox.origin.y + bbox.size.height)) + 1;
        int gw = x1 - x0;
        int gh = y1 - y0;

        if (gw <= 0 || gh <= 0 || bbox.size.width <= 0.01 || bbox.size.height <= 0.01 || gw > 512 || gh > 512) {
            g.hasBitmap = false;
            glyphs[cp] = g;
            return &glyphs[cp];
        }

        std::vector<unsigned char> buf((size_t)gw * (size_t)gh, 0);
        CGColorSpaceRef cs = CGColorSpaceCreateDeviceGray();
        CGContextRef ctx = CGBitmapContextCreate(&buf[0], gw, gh, 8, gw, cs, kCGImageAlphaNone);
        CGColorSpaceRelease(cs);
        if (ctx) {
            CGContextSetAllowsAntialiasing(ctx, true);
            CGContextSetShouldAntialias(ctx, true);
            CGContextSetGrayFillColor(ctx, 1.0f, 1.0f);
            CGPoint pos = CGPointMake((CGFloat)(-x0), (CGFloat)(-y0));
            CTFontDrawGlyphs(ctFont, &cgg[0], &pos, 1, ctx);
            CGContextRelease(ctx);
        }

        int pageIdx = -1;
        for (size_t i = 0; i < pages.size(); ++i) {
            AtlasPage& pg = pages[i];
            if (pg.penX + gw + 1 <= pg.width && pg.penY + gh + 1 <= pg.height) {
                pageIdx = (int)i;
                break;
            }
            if (1 + gw + 1 <= pg.width && pg.penY + pg.rowH + 1 + gh + 1 <= pg.height) {
                pg.penX = 1;
                pg.penY += pg.rowH + 1;
                pg.rowH = 0;
                pageIdx = (int)i;
                break;
            }
        }
        if (pageIdx < 0) {
            pageIdx = allocPage((gw > gh ? gw : gh) + 2);
        }

        AtlasPage& pg = pages[pageIdx];
        int px = pg.penX;
        int py = pg.penY;
        pg.penX += gw + 1;
        if (gh > pg.rowH) pg.rowH = gh;

        GLint prevTex = 0;
        glGetIntegerv(GL_TEXTURE_BINDING_2D, &prevTex);
        glBindTexture(GL_TEXTURE_2D, pg.texId);
        glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
        glTexSubImage2D(GL_TEXTURE_2D, 0, px, py, gw, gh, GL_ALPHA, GL_UNSIGNED_BYTE, &buf[0]);
        glPixelStorei(GL_UNPACK_ALIGNMENT, 4);
        glBindTexture(GL_TEXTURE_2D, (GLuint)prevTex);

        g.page = pageIdx;
        g.u0 = (float)px / (float)pg.width;
        g.v0 = (float)py / (float)pg.height;
        g.u1 = (float)(px + gw) / (float)pg.width;
        g.v1 = (float)(py + gh) / (float)pg.height;
        g.bearingX = (float)x0;
        g.bearingY = (float)y0;
        g.w = (float)gw;
        g.h = (float)gh;
        g.hasBitmap = true;

        glyphs[cp] = g;
        return &glyphs[cp];
    }
};

static void decodeUTF8(const char *s, vector<uint32_t>& out) {
    out.clear();
    if (!s) return;
    const unsigned char *p = (const unsigned char *)s;
    while (*p) {
        uint32_t cp = *p++;
        if (cp >= 0xF0 && p[0] && p[1] && p[2]) {
            cp = ((cp & 0x07) << 18) | ((p[0] & 0x3F) << 12) | ((p[1] & 0x3F) << 6) | (p[2] & 0x3F);
            p += 3;
        } else if (cp >= 0xE0 && p[0] && p[1]) {
            cp = ((cp & 0x0F) << 12) | ((p[0] & 0x3F) << 6) | (p[1] & 0x3F);
            p += 2;
        } else if (cp >= 0xC0 && p[0]) {
            cp = ((cp & 0x1F) << 6) | (p[0] & 0x3F);
            p += 1;
        }
        out.push_back(cp);
    }
}

static void decodeWide(const wchar_t *s, vector<uint32_t>& out) {
    out.clear();
    if (!s) return;
    while (*s) {
        out.push_back((uint32_t)(*s++));
    }
}

FTFont::FTFont(const char *fontFilePath) : impl(new FTFontImpl()), err(0) {
    if (fontFilePath && fontFilePath[0]) {
        CGDataProviderRef prov = CGDataProviderCreateWithFilename(fontFilePath);
        if (prov) {
            impl->cgFont = CGFontCreateWithDataProvider(prov);
            CGDataProviderRelease(prov);
        }
    }
    FaceSize(18.0f);
}

FTFont::~FTFont() {
    delete impl;
    impl = NULL;
}

bool FTFont::FaceSize(float size) {
    if (size < 6.0f) size = 6.0f;
    if (impl->ctFont && fabsf(impl->size - size) < 0.25f) return true;
    impl->clearGL();
    if (impl->ctFont) {
        CFRelease(impl->ctFont);
        impl->ctFont = NULL;
    }
    impl->size = size;
    if (impl->cgFont) {
        impl->ctFont = CTFontCreateWithGraphicsFont(impl->cgFont, (CGFloat)size, NULL, NULL);
    }
    if (!impl->ctFont) {
        impl->ctFont = CTFontCreateUIFontForLanguage(kCTFontUIFontSystem, (CGFloat)size, NULL);
    }
    return impl->ctFont != NULL;
}

static void renderCodepoints(FTFontImpl *impl, const vector<uint32_t>& cps) {
    if (!impl || cps.empty()) return;

    GLboolean wasTex = glIsEnabled(GL_TEXTURE_2D);
    GLboolean wasBlend = glIsEnabled(GL_BLEND);
    GLboolean wasAlpha = glIsEnabled(GL_ALPHA_TEST);
    GLint prevTex = 0;
    glGetIntegerv(GL_TEXTURE_BINDING_2D, &prevTex);

    glEnable(GL_TEXTURE_2D);
    glEnable(GL_BLEND);
    if (wasAlpha) glDisable(GL_ALPHA_TEST);
    glBlendFunc(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
    glEnableClientState(GL_VERTEX_ARRAY);
    glEnableClientState(GL_TEXTURE_COORD_ARRAY);

    float penX = 0.0f;
    int boundPage = -1;

    for (size_t i = 0; i < cps.size(); ++i) {
        const GlyphInfo *g = impl->getGlyph(cps[i]);
        if (!g) continue;
        if (g->hasBitmap) {
            if (g->page != boundPage) {
                glBindTexture(GL_TEXTURE_2D, impl->pages[g->page].texId);
                boundPage = g->page;
            }
            float x0 = penX + g->bearingX;
            float y0 = g->bearingY;
            float x1 = x0 + g->w;
            float y1 = y0 + g->h;
            const GLfloat vtx[8] = {
                x0, y0,
                x1, y0,
                x1, y1,
                x0, y1
            };
            const GLfloat uv[8] = {
                g->u0, g->v1,
                g->u1, g->v1,
                g->u1, g->v0,
                g->u0, g->v0
            };
            glVertexPointer(2, GL_FLOAT, 0, vtx);
            glTexCoordPointer(2, GL_FLOAT, 0, uv);
            glDrawArrays(GL_TRIANGLE_FAN, 0, 4);
        }
        penX += g->advance;
    }

    glDisableClientState(GL_TEXTURE_COORD_ARRAY);
    glDisableClientState(GL_VERTEX_ARRAY);
    glBindTexture(GL_TEXTURE_2D, (GLuint)prevTex);
    if (!wasTex) glDisable(GL_TEXTURE_2D);
    if (!wasBlend) glDisable(GL_BLEND);
    if (wasAlpha) glEnable(GL_ALPHA_TEST);
}

static void bboxCodepoints(FTFontImpl *impl, const vector<uint32_t>& cps,
                           float &llx, float &lly, float &llz,
                           float &urx, float &ury, float &urz) {
    llx = lly = llz = urx = ury = urz = 0.0f;
    if (!impl || cps.empty()) return;
    float penX = 0.0f;
    float minY = 0.0f;
    float maxY = impl->size * 0.75f;
    for (size_t i = 0; i < cps.size(); ++i) {
        const GlyphInfo *g = impl->getGlyph(cps[i]);
        if (!g) continue;
        if (g->hasBitmap) {
            if (g->bearingY < minY) minY = g->bearingY;
            if (g->bearingY + g->h > maxY) maxY = g->bearingY + g->h;
        }
        penX += g->advance;
    }
    urx = penX;
    lly = minY;
    ury = maxY;
}

void FTFont::Render(const char *str) {
    vector<uint32_t> cps;
    decodeUTF8(str, cps);
    renderCodepoints(impl, cps);
}

void FTFont::Render(const wchar_t *str) {
    vector<uint32_t> cps;
    decodeWide(str, cps);
    renderCodepoints(impl, cps);
}

void FTFont::BBox(const char *str, float &llx, float &lly, float &llz,
                  float &urx, float &ury, float &urz) {
    vector<uint32_t> cps;
    decodeUTF8(str, cps);
    bboxCodepoints(impl, cps, llx, lly, llz, urx, ury, urz);
}

void FTFont::BBox(const wchar_t *str, float &llx, float &lly, float &llz,
                  float &urx, float &ury, float &urz) {
    vector<uint32_t> cps;
    decodeWide(str, cps);
    bboxCodepoints(impl, cps, llx, lly, llz, urx, ury, urz);
}
