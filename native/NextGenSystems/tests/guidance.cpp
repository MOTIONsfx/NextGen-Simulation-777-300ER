#ifdef NDEBUG
#undef NDEBUG
#endif
#include "../route.hpp"
#include <cassert>
#include <cstdio>
#include <algorithm>
#include <cmath>
using namespace ng;
void converge(double speed, double xtk, double initial, double dt) {
    // Idealised bank response, level coordinated turn, no wind. Does not
    // substitute for the add-on's flight model, hydraulics or live AP testing.
    double bank=0,track=initial,peak=0,settled=0,orig=xtk;
    for(double t=0;t<240;t+=dt){
        auto g=lnav::solve(xtk,80,100,0,track,track,speed,0,0);
        bank+=std::clamp((g.bank-bank)*dt/1.8,-5*dt,5*dt);
        assert(std::abs(bank)<=25);
        track=lnav::wrap(track+dt*9.80665*std::tan(bank*lnav::rad)/speed/lnav::rad);
        xtk+=speed*dt*std::sin(track*lnav::rad)/1852.;
        peak=std::max(peak,std::abs(bank));
        if(t>210)settled=std::max(settled,std::abs(xtk));
    }
    std::printf("GS %3.0f m/s  start %+5.2f NM  dt %.3f  peak %.2f deg  last 30s max %.4f NM\n",
        speed,orig,dt,peak,settled);
    assert(settled<.1 && std::abs(track)<1.);
}
int main(){
    float a[6]{};
    assert(route::project({0,179},{0,-179},{-.1,179.5},a));
    assert(std::abs(a[3]-6)<.01 && std::abs(a[4]-90.06)<.02);
    assert(!route::project({0,179},{0,179},{0,179.5},a));
    assert(!route::project({90.1,179},{0,179},{0,179.5},a));
    assert(!route::project({0,0},{0,180},{0,90},a));
    assert(lnav::solve(2.5,10,20,0,0,0,100,0,0).capture);
    assert(!lnav::solve(2.51,10,20,0,0,0,100,0,0).capture);
    assert(lnav::solve(4,10,20,0,330,330,100,0,0).intercept);
    assert(!lnav::solve(4,6,20,0,330,330,100,0,0).intercept);
    assert(!lnav::solve(4,6,20,0,30,30,100,0,0).intercept);
    assert(!lnav::solve(4,0,20,0,330,330,100,0,0).intercept);
    assert(!lnav::solve(4,10,20,0,270,270,100,0,0).intercept);
    assert(lnav::solve(-5,100,120,358,68,68,265,65,8).capture);
    assert(lnav::solve(.1,10,20,0,0,0,140,120,1).lead<=.45);
    assert(!lnav::sequence(.05,.04,.05,.04,0,0,false,false));
    assert(lnav::sequence(.01,-.01,.01,.01,0,0,false,false));
    assert(!lnav::sequence(.01,-.01,.8,.8,.8,0,false,false));
    assert(!lnav::sequence(-.01,-.1,.01,.1,0,0,false,false));
    for(double rate:{12.,30.,60.,120.})
        for(double speed:{85.,140.,250.})
            for(int sign:{-1,1})
                converge(speed,2.0*sign,-25.*sign,1./rate);
    std::puts("PASS 24 convergence cases, intercept, turn lead, segment and date-line gates");
}
