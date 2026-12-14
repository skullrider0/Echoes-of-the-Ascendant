#include "../Source/Vale/Duel.h"
#include <cassert>
int main(){
    using Nightwing::Duel;
    Duel a;
    a.Advance(.1f,120,1,true,false);
    assert(a.enemy==120 && a.state==Duel::Telegraph);
    a.Advance(.9f,120,1,true,false);
    assert(a.enemy==96 && a.state==Duel::Dive);
    Duel b=a;
    a.Advance(.33f,120,1,true,true);
    b.Advance(.33f,120,1,true,false);
    assert(a.hp==100 && b.hp==80 && b.enemy==96);
    b.Advance(.55f,120,-1,true,false);
    b.Advance(.55f,300,1,true,false);
    assert(b.enemy==96);
    for(int i=0;i<4;i++) b.Advance(.5f,150,1,true,false);
    assert(b.Ended() && b.enemy==0);
}
