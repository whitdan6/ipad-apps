#include "winsys.h"
#include "ogl.h"
#include "audio.h"
#include "game_ctrl.h"
#include "font.h"
#include "score.h"
#include "textures.h"
#include "spx.h"
#include "course.h"
#include <cmath>

TVector2i cursor_pos(0, 0);
CWinsys Winsys;

CWinsys::CWinsys()
    : auto_resolution(1024, 732), joystick_active(true), resolution(1024, 732), scale(1.0f), orient(0)
{
    resolutions[0] = TScreenRes(0, 0);
    resolutions[1] = TScreenRes(800, 600);
    resolutions[2] = TScreenRes(1024, 768);
    resolutions[3] = TScreenRes(1152, 864);
    resolutions[4] = TScreenRes(1280, 960);
    resolutions[5] = TScreenRes(1280, 1024);
    resolutions[6] = TScreenRes(1360, 768);
    resolutions[7] = TScreenRes(1400, 1050);
    resolutions[8] = TScreenRes(1440, 900);
    resolutions[9] = TScreenRes(1680, 1050);
}

void CWinsys::SetOrient(int /*o*/) {
    // UIKit manages landscape rotation natively on iOS.
    orient = 0;
    param.orient = 0;
}

const TScreenRes& CWinsys::GetResolution(size_t idx) const {
    if (idx >= NUM_RESOLUTIONS || idx == 0) return auto_resolution;
    return resolutions[idx];
}

string CWinsys::GetResName(size_t idx) const {
    if (idx >= NUM_RESOLUTIONS) return "1024 x 732";
    if (idx == 0) return "auto";
    return Int_StrN(resolutions[idx].width) + " x " + Int_StrN(resolutions[idx].height);
}

ETR_DOUBLE CWinsys::CalcScreenScale() const {
    if (resolution.height < 640) return 0.78f;
    if (resolution.height <= 768) return (ETR_DOUBLE)resolution.height / 768.0f;
    return (ETR_DOUBLE)resolution.height / 768.0f;
}

void CWinsys::SetupVideoMode(const TScreenRes& res) {
    if (res.width > 0 && res.height > 0) {
        resolution = res;
        auto_resolution = res;
    }
    scale = CalcScreenScale();
    if (scale < 0.75f) scale = 0.75f;
    if (param.use_quad_scale) scale = sqrtf(scale);
}

void CWinsys::SetupVideoMode(size_t idx) {
    SetupVideoMode(GetResolution(idx));
}

void CWinsys::SetupVideoMode(int width, int height) {
    SetupVideoMode(TScreenRes(width, height));
}

void CWinsys::Init() {
    glHint(GL_PERSPECTIVE_CORRECTION_HINT, GL_FASTEST);
    glHint(GL_LINE_SMOOTH_HINT, GL_FASTEST);
    orient = 0;
    param.orient = 0;
    SetupVideoMode(auto_resolution);
    Reshape(resolution.width, resolution.height);
}

void CWinsys::SetFonttype() {
    if (param.use_papercut_font > 0) {
        FT.SetFont("pc20");
    } else {
        FT.SetFont("bold");
    }
}

void CWinsys::SwapBuffers() {
    glColorMask(GL_FALSE, GL_FALSE, GL_FALSE, GL_TRUE);
    glClear(GL_COLOR_BUFFER_BIT);
    glColorMask(GL_TRUE, GL_TRUE, GL_TRUE, GL_TRUE);
    tux_present_buffer();
}

void CWinsys::Quit() {
    Score.SaveHighScore();
    SaveMessages();
    Audio.Close();
    FT.Clear();
    if (g_game.argument < 1) Players.SavePlayers();
}

void CWinsys::Terminate() {
    Quit();
}
