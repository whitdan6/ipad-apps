#include "tux_bridge.h"
#include "bh.h"
#include "textures.h"
#include "ogl.h"
#include "splash_screen.h"
#include "audio.h"
#include "font.h"
#include "tools.h"
#include "winsys.h"
#include "states.h"
#include "racing.h"
#include "paused.h"
#include "intro.h"
#include "reset.h"
#include "score.h"
#include "game_ctrl.h"
#include <mach/mach_time.h>
#include <ctime>

TGameData g_game;
static bool g_initialized = false;
static uint64_t g_start_ticks = 0;
static mach_timebase_info_data_t g_timebase = {0, 0};

extern "C" uint32_t tux_get_ticks_ms(void) {
    if (g_timebase.denom == 0) {
        mach_timebase_info(&g_timebase);
        g_start_ticks = mach_absolute_time();
    }
    uint64_t elapsed = mach_absolute_time() - g_start_ticks;
    uint64_t ns = (elapsed * g_timebase.numer) / g_timebase.denom;
    return (uint32_t)(ns / 1000000ULL);
}

static void InitGameDefaults(void) {
    g_game.toolmode = NONE;
    g_game.argument = 0;
    g_game.player = NULL;
    g_game.start_player = 0;
    g_game.course = NULL;
    g_game.mirrorred = false;
    g_game.character = NULL;
    g_game.location_id = 0;
    g_game.light_id = 0;
    g_game.snow_id = 0;
    g_game.cup = 0;
    g_game.theme_id = 0;
    g_game.force_treemap = 0;
    g_game.treesize = 3;
    g_game.treevar = 3;
}

extern "C" void tux_init(int width, int height) {
    if (g_initialized) return;
    srand((unsigned int)time(NULL));
    InitConfig("TuxRacer");
    InitGameDefaults();
    Winsys.SetupVideoMode(width, height);
    Winsys.Init();
    InitOpenglExtensions();
    BuildGlobalVBO();

    Tex.LoadTextureList();
    FT.LoadFontlist();
    Winsys.SetFonttype();
    Audio.Open();
    Music.LoadMusicList();
    Music.SetVolume(param.music_volume);

    State::manager.Start(SplashScreen);
    g_initialized = true;
}

extern "C" void tux_resize(int width, int height) {
    if (width <= 0 || height <= 0) return;
    Winsys.SetupVideoMode(width, height);
    if (g_initialized) {
        Reshape(width, height);
    }
}

extern "C" void tux_step_frame(void) {
    if (!g_initialized) return;
    if (State::manager.QuitRequested()) {
        // On iOS, ignore in-game "Quit" button so the app doesn't abruptly terminate.
        State::manager.ClearQuit();
    }
    State::manager.StepFrame();
}

extern "C" void tux_save_state(void) {
    if (!g_initialized) return;
    Score.SaveHighScore();
    if (g_game.argument < 1) Players.SavePlayers();
    SaveConfigFile();
}

extern "C" void tux_shutdown(void) {
    if (!g_initialized) return;
    State::manager.Stop();
    Winsys.Quit();
    DeleteGlobalVBO();
    glesCleanUp();
    g_initialized = false;
}

extern "C" void tux_mouse(int pressed, int x, int y) {
    if (!g_initialized) return;
    State::manager.SendMouse(SDL_BUTTON_LEFT, pressed ? SDL_PRESSED : SDL_RELEASED, x, y);
}

extern "C" void tux_motion(int x, int y) {
    if (!g_initialized) return;
    State::manager.SendMotion(x, y);
}

extern "C" void tux_key(unsigned int sdlk, int pressed) {
    if (!g_initialized) return;
    State::manager.SendKey(sdlk, pressed ? false : true);
}

extern "C" void tux_set_steer_axis(float val) {
    if (!g_initialized) return;
    State::manager.SendAxis(0, val);
}

extern "C" void tux_set_throttle_axis(float val) {
    if (!g_initialized) return;
    State::manager.SendAxis(1, val);
}

extern "C" void tux_pause_if_racing(void) {
    if (!g_initialized) return;
    if (State::manager.CurrentState() == &Racing) {
        State::manager.RequestEnterState(Paused);
    }
}

extern "C" int tux_is_racing(void) {
    if (!g_initialized) return 0;
    State *cur = State::manager.CurrentState();
    return (cur == &Racing || cur == &Intro || cur == &Reset) ? 1 : 0;
}

extern "C" int tux_is_paused(void) {
    if (!g_initialized) return 0;
    return (State::manager.CurrentState() == &Paused) ? 1 : 0;
}
