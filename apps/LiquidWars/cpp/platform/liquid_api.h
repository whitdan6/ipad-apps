#ifndef LIQUID_API_H
#define LIQUID_API_H

#ifdef __cplusplus
extern "C" {
#endif

void liquid_init(const char* assetRoot);
void liquid_uninit(void);
void liquid_create_game(int team, int map, int seed, int dotsPerTeam);
void liquid_destroy_game(void);
void liquid_step_dots(void);
void liquid_set_player_position(int team, short* xs, short* ys);
int liquid_get_nearest_dot(int p, short px, short py);
int liquid_team_score(int p);
void liquid_set_time_sidebar(float t);

void liquid_on_surface_created(void);
void liquid_on_draw_frame(void);
void liquid_on_surface_changed(int width, int height);

void liquid_set_finish_callback(void (*cb)(void));

#ifdef __cplusplus
}
#endif

#endif
