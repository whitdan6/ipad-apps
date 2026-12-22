#ifndef ACLIB_HPP
#define ACLIB_HPP

#include <OpenGLES/ES1/gl.h>
#include "assets.hpp"
#include "log.hpp"
#include "lodepng.hpp"

class ACLib {
    public:
        ACLib(const char* assetRoot);
        ~ACLib();
        void destroy();
        void glOrthogonal(float left, float right, float bottom, float top, float near, float far);
        void finish();
};

extern ACLib* acLib;
extern void (*liquidWarsRequestFinish)(void);

#endif
