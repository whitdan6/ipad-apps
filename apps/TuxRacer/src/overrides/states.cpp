#include "states.h"
#include "ogl.h"
#include "winsys.h"

State::Manager State::manager(Winsys);

State::Manager::~Manager() {
    if (current) {
        current->Exit();
        current = NULL;
    }
}

void State::Manager::Start(State& entranceState) {
    quit = false;
    next = NULL;
    previous = NULL;
    clock_init = false;
    current = &entranceState;
    current->Enter();
}

void State::Manager::EnterNextState() {
    if (!next) return;
    if (current) current->Exit();
    previous = current;
    current = next;
    next = NULL;
    if (current) current->Enter();
    clock_init = false;
}

void State::Manager::CallLoopFunction() {
    if (!current) return;
    double cur_time = SDL_GetTicks() * 1.e-3;
    if (!clock_init) {
        clock_time = cur_time;
        clock_init = true;
        g_game.time_step = 1.0f / 30.0f;
    } else {
        double dt = cur_time - clock_time;
        clock_time = cur_time;
        if (dt < 0.0001) dt = 0.0001;
        if (dt > 0.05) dt = 0.05; // clamp after pause/loading
        g_game.time_step = (ETR_DOUBLE)dt;
    }
    current->Loop();
}

void State::Manager::StepFrame() {
    if (!current) return;
    if (next) EnterNextState();
    if (current) CallLoopFunction();
    if (next) EnterNextState();
}

void State::Manager::Stop() {
    if (current) {
        current->Exit();
        previous = current;
        current = NULL;
    }
    next = NULL;
}

void State::Manager::Run(State& entranceState) {
    Start(entranceState);
}

void State::Manager::SendMouse(int button, int state, int x, int y) {
    cursor_pos.x = x;
    cursor_pos.y = y;
    if (current && !next) {
        current->Mouse(button, state, x, y);
    }
}

void State::Manager::SendMotion(int x, int y) {
    TVector2i old = cursor_pos;
    cursor_pos.x = x;
    cursor_pos.y = y;
    if (current && !next) {
        current->Motion(x - old.x, y - old.y);
    }
}

void State::Manager::SendKey(unsigned int key, bool release) {
    if (current && !next) {
        current->Keyb(key, key >= 256, release, cursor_pos.x, cursor_pos.y);
        SDL_Keysym sym;
        sym.sym = (SDL_Keycode)key;
        sym.mod = 0;
        sym.scancode = 0;
        current->Keyb_spec(sym, release);
    }
}

void State::Manager::SendAxis(int axis, float value) {
    if (current && !next) {
        current->Jaxis(axis, value);
    }
}

void State::Manager::SendButton(int button, int state) {
    if (current && !next) {
        current->Jbutt(button, state);
    }
}
