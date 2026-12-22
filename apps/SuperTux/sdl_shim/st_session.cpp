static volatile int g_level_in_progress = 0;

extern "C" void st_set_level_in_progress(int on) {
    g_level_in_progress = on ? 1 : 0;
}

extern "C" int st_level_in_progress(void) {
    return g_level_in_progress;
}
