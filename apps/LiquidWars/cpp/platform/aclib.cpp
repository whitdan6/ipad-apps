#include "aclib.hpp"

ACLib* acLib;
void (*liquidWarsRequestFinish)(void) = 0;

ACLib::ACLib(const char* assetRoot) {
    acAssets = new ACAssets(assetRoot);
}

ACLib::~ACLib() {
    delete acAssets;
    acAssets = 0;
}

void ACLib::destroy() {
}

void ACLib::glOrthogonal(float left, float right, float bottom, float top, float nearVal, float farVal) {
    glMatrixMode(GL_PROJECTION);
    glLoadIdentity();
    glOrthof(left, right, bottom, top, nearVal, farVal);
    glMatrixMode(GL_MODELVIEW);
}

void ACLib::finish() {
    if (liquidWarsRequestFinish)
        liquidWarsRequestFinish();
}
