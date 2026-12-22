#ifndef TUX_BRIDGE_H
#define TUX_BRIDGE_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

// Implemented by ObjC layer
const char *tux_get_data_dir(void);
const char *tux_get_config_dir(void);
void tux_present_buffer(void);
void tux_audio_set_paused(int paused);

// Implemented by C++ bridge
uint32_t tux_get_ticks_ms(void);
void tux_init(int width, int height);
void tux_resize(int width, int height);
void tux_step_frame(void);
void tux_shutdown(void);
void tux_save_state(void);

// Input
void tux_mouse(int pressed, int x, int y);
void tux_motion(int x, int y);
void tux_key(unsigned int sdlk, int pressed);
void tux_set_steer_axis(float val);    // -1..+1
void tux_set_throttle_axis(float val); // -1 (paddle) .. +1 (brake)
void tux_pause_if_racing(void);

// State queries
int tux_is_racing(void);
int tux_is_paused(void);

#ifdef __cplusplus
}
#endif

#endif
