#ifndef STATES_H
#define STATES_H

#include "bh.h"
#include <SDL2/SDL.h>

class CWinsys;

class State {
    State(const State&);
    State& operator=(const State&);
protected:
    State() {}
public:
    class Manager {
        friend class State;

        CWinsys& Winsys;
        State* previous;
        State* current;
        State* next;
        bool quit;
        double clock_time;
        bool clock_init;

        Manager(CWinsys& winsys)
            : Winsys(winsys), previous(NULL), current(NULL), next(NULL),
              quit(false), clock_time(0.0), clock_init(false) {}
        Manager(const Manager&);
        Manager& operator=(const Manager&);
        ~Manager();

        void EnterNextState();
        void CallLoopFunction();
    public:
        void RequestEnterState(State& state) { next = &state; }
        void RequestQuit() { quit = true; }
        void ClearQuit() { quit = false; }
        bool QuitRequested() const { return quit; }

        void Start(State& entranceState);
        void StepFrame();
        void Stop();
        void Run(State& entranceState);

        void SendMouse(int button, int state, int x, int y);
        void SendMotion(int x, int y);
        void SendKey(unsigned int key, bool release);
        void SendAxis(int axis, float value);
        void SendButton(int button, int state);

        State* PreviousState() { return previous; }
        State* CurrentState() { return current; }
    };
    static Manager manager;

    virtual ~State() {}
    virtual void Enter() {}
    virtual void Loop() {}
    virtual void Keyb(unsigned int key, bool special, bool release, int x, int y) {}
    virtual void Mouse(int button, int state, int x, int y) {}
    virtual void Motion(int x, int y) {}
    virtual void Jaxis(int axis, float value) {}
    virtual void Jbutt(int button, int state) {}
    virtual void Keyb_spec(SDL_Keysym sym, bool release) {}
    virtual void Exit() {}
};

#endif
