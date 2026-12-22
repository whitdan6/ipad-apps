#ifndef WINSYS_H
#define WINSYS_H

#include "bh.h"
#include <SDL2/SDL.h>

#define NUM_RESOLUTIONS 10
#define ORIENT_ROTATE 1
#define ORIENT_MIRROR 2

extern TVector2i cursor_pos;

struct TScreenRes {
    int width, height;
    TScreenRes(int w = 0, int h = 0) : width(w), height(h) {}
};

extern "C" void tux_present_buffer(void);

class CWinsys {
private:
    TScreenRes resolutions[NUM_RESOLUTIONS];
    TScreenRes auto_resolution;
    bool joystick_active;
    ETR_DOUBLE CalcScreenScale() const;
public:
    TScreenRes resolution;
    ETR_DOUBLE scale;
    int orient;

    CWinsys();

    const TScreenRes& GetResolution(size_t idx) const;
    string GetResName(size_t idx) const;
    void Init();
    void SetupVideoMode(const TScreenRes& resolution);
    void SetupVideoMode(size_t idx);
    void SetupVideoMode(int width, int height);
    void KeyRepeat(bool repeat) { (void)repeat; }
    void SetFonttype();
    void PrintJoystickInfo() const {}
    void ShowCursor(bool /*visible*/) {}
    void SwapBuffers();
    void SetOrient(int o);
    void Quit();
    void Terminate();
    void InitJoystick() {}
    void CloseJoystick() {}
    bool joystick_isActive() const { return joystick_active; }
    ETR_DOUBLE ClockTime() const { return SDL_GetTicks() * 1.e-3f; }
};

extern CWinsys Winsys;

#endif
