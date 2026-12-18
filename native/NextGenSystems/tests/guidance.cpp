#ifdef NDEBUG
#undef NDEBUG
#endif
#include "../route.hpp"
#include "../flight_guidance.hpp"
#include "../vnav.hpp"
#include <limits>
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
void missedAndHold(){
    flight::Input x{};
    x[0]=1;x[5]=100;x[12]=419;x[13]=50;x[15]=420;x[16]=.75;x[18]=17;x[19]=1;
    x[20]=6;x[21]=0;x[22]=1;x[24]=1;
    x[28]=7;x[29]=0;x[30]=-1;x[32]=1;
    auto y=flight::solve(x);
    assert(y[2]==0 && y[4]==0 && y[6]==1 && y[57]==17);
    assert(y[8]==6 && y[32]==7 && y[12]==9 && y[36]==9 && y[14]==-y[38]);
    x[13]=51;assert(flight::solve(x)[2]==1);
    x[2]=1;x[13]=200;assert(flight::solve(x)[2]==0);
    x[13]=201;x[12]=420;assert(lnav::retainHeading(30,355,0)==25);
    y=flight::solve(x);assert(y[2]==1 && y[3]==0 && y[4]==1);
    x[13]=400;x[16]=0;assert(!flight::solve(x)[3] && !flight::solve(x)[6]);
    x[13]=401;x[17]=2;assert(lnav::retainHeading(355,30,0)==-25);
    y=flight::solve(x);assert(y[3]==1 && y[6]==1);
    x[14]=1;y=flight::solve(x);
    assert(!y[2] && !y[3] && !y[4] && !y[6]);
    x[8]=2;x[12]=14000;x[33]=1;assert(flight::solve(x)[10]==1);
    x[12]=14001;y=flight::solve(x);assert(y[10]==1.5f && y[34]==1);
    x[30]=0;y=flight::solve(x);assert(y[8]==6 && y[32]==0);
    x[3]=std::numeric_limits<float>::quiet_NaN();assert(flight::solve(x)==flight::Output{});
    vnav::DepartureSpeed speed{};
    vnav::Inputs v{};v[9]=1;v[28]=1;v[31]=130;v[4]=140;
    speed.update(v);assert(v[18]==145);
    v[4]=180;speed.update(v);assert(v[18]==155);
    v[26]=1;v[29]=145;v[30]=150;speed.update(v);assert(v[18]==150);
    v[1]=4.99f;speed.update(v);assert(v[18]==150);
    v[1]=5;speed.update(v);assert(v[18]==170);
    v[26]=2;v[29]=0;v[30]=155;speed.update(v);assert(v[18]==155);
    v[1]=8;v[4]=154;speed.update(v);
    v[1]=13;v[4]=165;speed.update(v);assert(v[18]==155);
    std::puts("PASS native hold isolation, missed approach gates, bank and speed timer");
}
int main(){
    missedAndHold();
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
