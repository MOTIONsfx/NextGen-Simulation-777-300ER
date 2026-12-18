#pragma once
#include "lnav.hpp"
#include <array>

// No simulator handles here. The plugin runs this on an immutable per-frame
// snapshot. Active and pending holds get independent solutions, even if one
// CDU is still editing an entry when the other reaches the holding fix.
namespace ng::flight {
using Input=std::array<float,36>;
using Output=std::array<float,58>;
enum Entry {Direct=1, Parallel=2, Teardrop=3};
inline Entry classify(double track,double inbound,int direction) {
    const double angle=std::fmod((track-inbound)*direction+900.,360.)-180.;
    return angle>=110 ? Teardrop : angle< -70 ? Parallel : Direct;
}
struct Offset {
    double east=0,north=0;
    Offset move(double course,double nm) const {
        return {east+nm*std::sin(course*lnav::rad),north+nm*std::cos(course*lnav::rad)};
    }
};
struct Path {
    Offset p{};
    float* out;
    int count=0;
    void push(Offset next) {
        if(count>=9)return;
        p=next;
        out[2*count]=float(std::atan2(p.east,p.north)/lnav::rad);
        out[2*count+1]=float(std::hypot(p.east,p.north));
        ++count;
    }
    void turn(double axis,double sweep,int dir,double radius) {
        auto center=p.move(axis+dir*90,radius);
        int steps=int(std::ceil(sweep/45));
        for(int j=1;j<=steps;++j)
            push(center.move(axis-dir*90+dir*j*sweep/steps,radius));
    }
};
// FCOM 11.43.27–32. Mirrored 70/110 degree entry sectors and 23 degrees
// nominal bank are simulation choices. Output pairs are true bearing and
// distance relative to the hold fix, which can move until EXEC for PPOS.
inline void hold(const Input& x,const float* h,float* y) {
    if(h[0]<1 || h[1]<0 || h[1]>360 || std::abs(h[2])!=1 ||
       h[3]<0 || h[3]>99.9f || h[4]<0 || h[4]>9.9f)return;
    const int dir=int(h[2]);
    const double inbound=h[1]-x[4],outbound=inbound+180.;
    const auto entry=h[6]!=0 ? Direct : classify(x[3],inbound,dir);
    double tas=x[9]/1.943844;
    if(tas<25)tas=x[5];
    else if(x[8]>=2 && x[7]>=100 && x[6]>=100)tas*=x[7]/x[6];
    tas=std::clamp(tas,55.,190.);
    const double wind=std::clamp(x[11]/1.943844,0.,tas*.8);
    const double delta=(x[10]-h[1])*lnav::rad;
    const double cross=wind*std::sin(delta);
    const double along=std::sqrt(tas*tas-cross*cross);
    const double into=along-wind*std::cos(delta),away=along+wind*std::cos(delta);
    const double maxSpeed=std::max({into,away,tas});
    const double radius=maxSpeed*maxSpeed/(9.80665*std::tan(23*lnav::rad)*1852.);
    const double minutes=(h[5]==0 && x[8]>=2) ? (x[12]>14000?1.5:1.) : double(h[4]);
    const double length=h[3]>0 ? double(h[3]) : into*minutes*60/1852.;
    if(length<=0)return;
    Path path{{},y+6};
    if(entry==Parallel) {
        path.push(path.p.move(outbound,std::max(length,3.5*radius)));
        path.turn(outbound,225,-dir,radius);
        path.push(path.p.move(inbound-dir*45,2*radius));
        path.turn(inbound-dir*45,45,dir,radius);
    } else {
        if(entry==Teardrop) {
            const double offset=outbound-40*dir;
            const double travel=radius/std::tan(20*lnav::rad);
            path.push(path.p.move(offset,travel));
            path.turn(offset,40,dir,radius);
            if(length>travel+.15)path.push(path.p.move(outbound,length-travel));
        } else {
            path.turn(inbound,180,dir,radius);
            path.push(path.p.move(outbound,length));
        }
        path.turn(outbound,180,dir,radius);
    }
    y[0]=h[0];y[1]=float(entry);y[2]=float(minutes);
    y[3]=float(length*1852*(1/into+1/away)+360*lnav::rad*radius*1852/tas);
    y[4]=float(path.count);y[5]=float(length);
}
inline Output solve(const Input& x) {
    Output y{};
    for(float v:x)if(!std::isfinite(v))return {};
    if(x[0]<=0 || x[1]<0 || x[2]<0 || x[2]>1 || x[3]<-360 || x[3]>360 ||
       std::abs(x[4])>180 || x[5]<0 || x[5]>500 || x[12]<-2000 || x[12]>60000)return {};
    y[0]=x[0];y[1]=x[1];
    // Approach option in FCOM 4.20.16, 11.31.27. Never issue engagement
    // or altitude sequencing permissions for a ground sample.
    const bool airborne=x[14]==0;
    y[2]=float(airborne && x[13]>(x[19]==1 && x[2]==1?200.f:50.f));
    y[3]=float(airborne && x[13]>400);
    y[4]=float(airborne && x[15]>0 && x[12]>=x[15]);
    y[5]=x[15];
    y[6]=float(airborne && (x[16]>0.01f || x[17]==2));
    y[7]=x[2];
    hold(x,x.data()+20,y.data()+8);
    hold(x,x.data()+28,y.data()+32);
    y[56]=x[19];
    y[57]=x[18];
    return y;
}
} // namespace ng::flight
