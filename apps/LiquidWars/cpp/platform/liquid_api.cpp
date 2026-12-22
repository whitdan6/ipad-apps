#include "liquid_api.h"
#include "aclib.hpp"
#include "main.hpp"
#include "graphics.hpp"

void liquid_init(const char* assetRoot) {
    if (acLib)
        return;
    acLib = new ACLib(assetRoot);
}

void liquid_uninit(void) {
    if (!acLib)
        return;
    acLib->destroy();
    delete acLib;
    acLib = 0;
}

void liquid_create_game(int team, int map, int seed, int dotsPerTeam) {
    createGame(team, map, seed, dotsPerTeam);
}

void liquid_destroy_game(void) {
    destroyGame();
}

void liquid_step_dots(void) {
    stepDots();
}

void liquid_set_player_position(int team, short* xs, short* ys) {
    setPlayerPosition(team, xs, ys);
}

int liquid_get_nearest_dot(int p, short px, short py) {
    return getNearestDot(p, px, py);
}

int liquid_team_score(int p) {
    return teamScore(p);
}

void liquid_set_time_sidebar(float t) {
    setTimeSidebar(t);
}

void liquid_on_surface_created(void) {
    onSurfaceCreated();
}

void liquid_on_draw_frame(void) {
    onDrawFrame();
}

void liquid_on_surface_changed(int width, int height) {
    onSurfaceChanged(width, height);
}

void liquid_set_finish_callback(void (*cb)(void)) {
    liquidWarsRequestFinish = cb;
}
