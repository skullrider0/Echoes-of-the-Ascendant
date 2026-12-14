#pragma once
#include <algorithm>
#include <cmath>

namespace Nightwing
{
struct Duel
{
    enum State { Approach, Telegraph, Dive, Recover };
    State state=Approach;
    float time=0, cooldown=0, wound=0, dodge=0, draw=.65f, clock=0;
    int hp=100, enemy=120;
    bool Ended() const { return hp<=0 || enemy<=0; }
    void Advance(float dt,float distance,float facing,bool attack,bool evade)
    {
        if(Ended()) return;
        clock+=dt;
        for(float* timer:{&cooldown,&wound,&dodge,&draw})
            *timer=std::max(0.f,*timer-dt);
        if(evade && dodge<=0) dodge=1.1f;
        if(attack && cooldown<=0 && draw<=0 && dodge<.85f){
            cooldown=.46f;
            if(distance<270 && facing>.45f){
                enemy=std::max(0,enemy-24);
                wound=.25f;
                if(Ended()) return;
            }
        }
        time-=dt;
        switch(state){
        case Approach: if(distance<410){state=Telegraph;time=.85f;} break;
        case Telegraph: if(time<=0){state=Dive;time=.32f;} break;
        case Dive:
            if(time<=0){
                if(distance<205 && dodge<.72f) hp=std::max(0,hp-20);
                state=Recover; time=1.4f;
            }
            break;
        case Recover: if(time<=0) state=Approach; break;
        }
    }
};
}
