#pragma once
#include <algorithm>
#include <array>
#include <cmath>

// FCOM 4.20.8, 11.31.17-25, 11.41.9. The geometric gradient, climb
// capability and deceleration distances are simulator estimates, not PDB data.
namespace ng::vnav {
constexpr int maxFixes=120, header=32, size=header+maxFixes*5, results=24;
using Inputs=std::array<float,size>;
using Outputs=std::array<float,results>;
enum Phase { Climb=1, Cruise=2, Descent=3 };
enum Mode { Spd=2, Path=3, Alt=4 };
enum Thrust { Reference=1, Speed=2, Retard=3, Reduced=4 };
enum Advisory { ResetMcp=1, Unable=2, Drag=4, AddThrust=8 };
// FCOM 4.20 and 11.31. A new go-around latches IAS at TO/GA. Changing
// the leg or editing the route does not restart the five-second timer.
struct DepartureSpeed {
    float event=0, selected=0, demand=0, since=-1;
    void update(Inputs& x) {
        for(int i=0;i<header;++i)if(!std::isfinite(x[i]))return;
        if(x[1]<0 || x[4]<0 || x[4]>600 || x[26]<0 || x[30]<0 || x[30]>600)return;
        if(x[26]!=event) {
            event=x[26];
            selected=x[29]>=100 && x[29]<=330 ? x[29] : x[30];
            demand=std::max(selected,x[30]);
            since=-1;
        }
        if(x[9]!=Climb || x[28]<=.01f || x[27]>=1500) {since=-1;return;}
        if(event>0) {
            if(x[4]<=demand)since=-1;
            else if(since<0 || x[1]<since)since=x[1];
            else if(x[1]-since>=5) {
                demand=std::max(demand,std::min(x[4],selected+25));
                since=-1;
            }
            x[18]=demand;
        } else if(x[31]>80 && x[31]<300) {
            x[18]=std::clamp(x[4],x[31]+15,x[31]+25);
        }
    }
};
inline double cas(double mach, double pressure) {
    const auto qc=pressure*(std::pow(1+.2*mach*mach,3.5)-1);
    return 661.48*std::sqrt(5*(std::pow(1+qc/101325.,2./7)-1));
}
inline Outputs solve(const Inputs& x) {
    Outputs y{};
    for(int i=0;i<header;++i) if(!std::isfinite(x[i])) return {};
    if(x[0]<1 || x[1]<0 || x[2]<-2000 || x[2]>50000 || std::abs(x[3])>20000 ||
        x[4]<0 || x[4]>600 || x[5]<0 || x[5]>850 || x[6]<8000 || x[6]>115000 ||
        x[7]<1000 || x[7]>43100 || x[8]<0 || x[8]>50000 ||
        x[9]<1 || x[9]>3 || x[9]!=std::floor(x[9]) ||
        x[20]<1 || x[20]>maxFixes || x[20]!=std::floor(x[20])) return {};
    const double alt=x[2], vs=x[3], ias=x[4], gs=x[5], p=x[6], cruise=x[7], mcp=x[8];
    int phase=int(x[9]), count=int(x[20]), mode=Path, thrust=Speed, alert=0;
    const double vmax=x[11]>=90 ? std::min(330.,double(x[11])-5):325;
    const double vmin=std::clamp(double(x[10]),80.,vmax);
    const double gradient=318.4; // feet per NM at three degrees
    const double climbRate=std::clamp(3200.-.054*alt,700.,3200.);
    const double accelDistance=std::max(1.,gs/150.);
    double last=-1, cap=cruise, tod=99999, desFloor=0, prevUpper=0;
    int climbFix=0,desFix=0,spdFix=0;
    bool descending=false;
    for(int i=0;i<count;++i) {
        const float* leg=x.data()+header+5*i;
        for(int j=0;j<5;++j) if(!std::isfinite(leg[j])) return {};
        const double nm=leg[0],lo=leg[1],hi=leg[2],v=leg[3];
        if(nm<last || nm<0 || nm>50000 || lo<0 || hi<lo || hi>50000 ||
           (v!=0 && !((v>=.4 && v<=.89) || (v>=100 && v<=330))) ||
           leg[4]<0 || leg[4]>2) return {};
        last=nm;
        if(leg[4]==0) continue;
        if(leg[4]==2 || phase!=Climb) descending=true;
        if(!descending) {
            if(hi<cap) {cap=hi;climbFix=i+1;}
            if(lo>cruise || lo>alt+climbRate*60*nm/std::max(100.,gs)+200 ||
               hi+150<alt || (prevUpper && hi<prevUpper)) alert|=Unable;
            prevUpper=std::max(lo,prevUpper);
        } else {
            // A lower bound alone is a floor, not an instruction to descend.
            if(hi<cruise) {
                tod=std::min(tod,nm-(cruise-hi)/gradient);
                if(!desFix) desFix=i+1;
            }
            desFloor=std::max(desFloor,lo);
        }
    }
    const bool havePath=tod<90000;
    const double slopeAlt=havePath?cruise+gradient*std::min(0.,tod):cruise;
    if(desFloor>slopeAlt+150 && desFix) alert|=Unable;
    double pathAlt=std::max(desFloor,slopeAlt);
    if(x[22]>0) pathAlt=std::min(pathAlt,double(x[22]));
    if(phase==Climb && std::abs(alt-cruise)<=60 && cap>=cruise && std::abs(vs)<450) phase=Cruise;
    if(phase==Cruise && havePath && tod<=10 && mcp>=cruise-50) alert|=ResetMcp;
    if(phase==Cruise && havePath && (tod<=0 || x[19]>0) && mcp<cruise-50) phase=Descent;
    bool early=phase==Descent && x[19]>0 && alt<pathAlt-80;
    if(phase==Descent && x[19]>0 && tod>0) early=true;
    const bool transition=alt<10000 || (phase==Descent && alt<11200);
    double mach=phase==Descent?x[17]:x[14];
    double target=phase==Climb?x[13]:x[16];
    if(phase==Cruise) {
        mach=x[15]<1?x[15]:0;
        target=mach>0?330:x[15];
    }
    if(mach>0 && cas(mach,p)<target) target=cas(mach,p);
    else mach=0;
    auto limit=[&](double speed) {
        if(speed<target) { target=speed;mach=0;return true; }
        return false;
    };
    if(transition) limit(250);
    if(x[23]>0 && alt<x[24]+(phase==Descent?1200:0)) limit(x[23]);
    if(phase==Climb && x[18]>0) { target=x[18];mach=0; }
    if(x[12]>0) {target=x[12];mach=0;}
    else for(int i=0;i<count;++i) {
        const auto leg=x.data()+header+5*i;
        if(leg[3]<=0 || (phase==Climb && leg[4]==2)) continue;
        const auto v=leg[3]<1?cas(leg[3],p):double(leg[3]);
        const double room=std::max(0.,leg[0]-accelDistance);
        // Plan deceleration from the schedule. Using measured IAS here
        // would move the limit back up as soon as the pilot slowed down.
        const double allowed=phase==Climb?v:v+std::max(0.,room-(target-v)/10.)*10;
        if(limit(allowed)) spdFix=i+1;
        if(v<vmin && leg[0]<5) alert|=Unable;
    }
    if(target>vmax || target<vmin) mach=0;
    target=std::clamp(target,vmin,vmax);
    const double capture=std::clamp(std::abs(vs)*.14,90.,650.);
    double goal=cruise, command=0;
    int activeFix=phase==Climb?climbFix:desFix;
    bool hold=x[21]>=0;
    if(hold) {
        goal=x[21]; mode=Alt;
    } else if(phase==Climb) {
        const bool blocked=mcp<cap-5;
        goal=std::min(cap,mcp);
        if(goal<alt-100) {goal=alt;mode=Alt;}
        else if(goal-alt<=capture) mode=blocked?Alt:Path;
        else {mode=Spd;thrust=Reference;}
    } else if(phase==Descent) {
        if(!havePath && x[22]<=0) return {};
        if(!havePath) pathAlt=x[22];
        goal=std::max(mcp,desFloor);
        const bool blocked=mcp>desFloor+5;
        if(goal>alt+100) {goal=alt;mode=Alt;}
        else if(alt-goal<=capture) mode=blocked?Alt:Path;
        else {
            double slope=(slopeAlt>desFloor+1 && slopeAlt<=pathAlt+1 && havePath)?-gradient*gs/60:0;
            command=early?-1000:std::clamp(slope+(pathAlt-alt)*1.15,-5000.,0.);
            if(command<-90) thrust=early?Reduced:Retard;
            if(x[12]>0 && !early) mode=Spd;
            if(ias<target-15) {thrust=Speed;if(!x[25]) alert|=AddThrust;}
            if(ias>target+10 || ias>vmax-11) alert|=Drag;
            if((ias>=std::min(target+15,vmax) && alt>=pathAlt+150) ||
               (ias<=vmin+1 && alt<=pathAlt-150)) mode=Spd;
            if(mode==Spd) command=std::clamp(-gradient*gs/60+(ias-target)*95,-5000.,0.);
            command=std::max(command,(goal-alt)*5.);
        }
    }
    if(mode==Alt || phase==Cruise || (mode==Path && (phase==Climb || alt-goal<=capture)))
        command=std::clamp(5.*(goal-alt),-3000.,3000.);
    if(mode==Spd && phase==Climb)
        command=std::clamp(climbRate+(ias-target)*105.,0.,std::min(4500.,5.*(goal-alt)));
    if(phase==Descent && command>-90 && !early) thrust=Speed;
    y[0]=x[0];y[1]=x[1];y[2]=float(phase);y[3]=float(mode);y[4]=float(target);
    y[5]=float(goal);y[6]=float(command);y[7]=float(thrust);y[8]=float(tod);
    y[9]=float(pathAlt);y[10]=float(activeFix);y[11]=float(spdFix);y[12]=float(alert);
    y[13]=float(mach);y[14]=float(early);y[15]=float(havePath);
    y[16]=float(climbRate);y[17]=float(alt-pathAlt);
    return y;
}
} // namespace ng::vnav
