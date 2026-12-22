#ifndef FT_FONT_H
#define FT_FONT_H

#include "bh.h"

#define ft_encoding_unicode 0

struct FTFontImpl;

class FTFont {
protected:
    FTFontImpl *impl;
    int err;
public:
    explicit FTFont(const char *fontFilePath);
    virtual ~FTFont();

    int Error() const { return err; }
    bool FaceSize(float size);
    bool CharMap(int encoding) { (void)encoding; return true; }

    void Render(const char *str);
    void Render(const wchar_t *str);

    void BBox(const char *str, float &llx, float &lly, float &llz,
              float &urx, float &ury, float &urz);
    void BBox(const wchar_t *str, float &llx, float &lly, float &llz,
              float &urx, float &ury, float &urz);
};

class FTGLTextureFont : public FTFont {
public:
    explicit FTGLTextureFont(const char *fontFilePath) : FTFont(fontFilePath) {}
};

class FTGLPixmapFont : public FTFont {
public:
    explicit FTGLPixmapFont(const char *fontFilePath) : FTFont(fontFilePath) {}
};

#endif
