#pragma once
#include <XPLMNavigation.h>
#include <XPLMDataAccess.h>
#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
#include <vector>
#include "lnav.hpp"

namespace ng::route {
// The worker owns no simulator paths or navdata files. Use the active X-Plane
// database, including custom cycles, and never touch the stock FMS flight plan.
constexpr double rad=0.017453292519943295, radius=3440.065;
struct Point { double lat, lon; };
inline bool valid(Point a) {
    return std::abs(a.lat)<=90 && std::abs(a.lon)<=180;
}
inline double angular(Point a, Point b) {
    double y=std::sin((b.lat-a.lat)*rad/2), x=std::sin((b.lon-a.lon)*rad/2);
    return 2*std::asin(std::sqrt(std::clamp(y*y+std::cos(a.lat*rad)*std::cos(b.lat*rad)*x*x,0.,1.)));
}
inline double bearing(Point a,Point b) {
    double d=(b.lon-a.lon)*rad;
    return std::atan2(std::sin(d)*std::cos(b.lat*rad),
        std::cos(a.lat*rad)*std::sin(b.lat*rad)-std::sin(a.lat*rad)*std::cos(b.lat*rad)*std::cos(d));
}
inline double degrees(double a) { return std::fmod(360.+a/rad,360.); }
inline bool project(Point a, Point b, Point aircraft, float *out) {
    if (!valid(a)||!valid(b)||!valid(aircraft)) return false;
    double length=angular(a,b), flown=angular(a,aircraft);
    if(length<1e-8 || length>179.999*rad) return false;
    double course=bearing(a,b), delta=bearing(a,aircraft)-course;
    double across=std::asin(std::clamp(std::sin(flown)*std::sin(delta),-1.,1.));
    double along=std::atan2(std::sin(flown)*std::cos(delta),std::cos(flown));
    out[1]=float(radius*angular(aircraft,b));
    out[2]=float(degrees(bearing(aircraft,b)));
    out[3]=float(radius*across);
    out[4]=float(radius*(length-along));
    out[5]=float(degrees(course));
    return true;
}
struct Station {
    char id[6]{};
    int type{}, freq{};
    Point pos{};
};
struct Worker {
    XPLMDataRef input{},output{};
    std::vector<Station> db;
    XPLMNavRef cursor=XPLM_NAV_NOT_FOUND;
    bool started=false, complete=false;
    float lastQuery=0;
    // Bound database work per frame. Never return a partial duplicate list.
    void index() {
        if (complete) return;
        if (!started) {
            cursor=XPLMGetFirstNavAid();
            if (cursor==XPLM_NAV_NOT_FOUND) return;
            started=true;
        }
        for(int i=0;i<1600 && cursor!=XPLM_NAV_NOT_FOUND;++i) {
            XPLMNavType type{};
            char id[256]{};
            float lat=0,lon=0;
            int freq=0;
            XPLMGetNavAidInfo(cursor,&type,&lat,&lon,nullptr,&freq,nullptr,id,nullptr,nullptr);
            cursor=XPLMGetNextNavAid(cursor);
            if (type!=xplm_Nav_Airport && type!=xplm_Nav_Fix && type!=xplm_Nav_NDB &&
                type!=xplm_Nav_VOR && type!=xplm_Nav_DME) continue;
            if (!*id || std::strlen(id)>5 || !valid({lat,lon})) continue;
            Station item{{},type,freq,{lat,lon}};
            std::strcpy(item.id,id);
            db.push_back(item);
        }
        complete=cursor==XPLM_NAV_NOT_FOUND;
    }
    void lookup(const float *in,float *out) {
        char key[6]{};
        for (int i=0;i<5;++i) {
            float code=in[8+i];
            if (code>=48 && code<=90) key[i]=static_cast<char>(code);
        }
        Point ref{in[13],in[14]};
        if (!valid(ref) || !*key) return;
        std::vector<const Station*> list;
        for (const auto& s:db) {
            if (std::strcmp(key,s.id)!=0 || (in[15]==1 && s.type!=xplm_Nav_Airport)) continue;
            auto same=std::find_if(list.begin(),list.end(),[&](auto p){
                return angular(s.pos,p->pos)*radius<0.05 &&
                    (p->type==s.type || (p->type==xplm_Nav_VOR && s.type==xplm_Nav_DME) ||
                    (p->type==xplm_Nav_DME && s.type==xplm_Nav_VOR));});
            if (same==list.end()) list.push_back(&s);
            else if (s.type==xplm_Nav_VOR) *same=&s;
        }
        std::stable_sort(list.begin(),list.end(),[&](auto a,auto b){
            return angular(ref,a->pos)<angular(ref,b->pos);});
        out[6]=in[7]; out[7]=float(list.size());
        int offset=int(std::clamp(std::isfinite(in[16])?in[16]:0.f,0.f,100000.f));
        for (int i=0;i<6 && i+offset<int(list.size());++i) {
            auto s=list[i+offset]; int j=8+4*i;
            out[j]=float(s->pos.lat); out[j+1]=float(s->pos.lon);
            out[j+2]=float(s->type); out[j+3]=float(s->freq);
        }
    }
    std::array<float,45> reply{};
    void step() {
        if (!input) input=XPLMFindDataRef("Strato/777/native/v1/route_in");
        if (!output) output=XPLMFindDataRef("Strato/777/native/v1/route_out");
        float in[26]{};
        if (!input || !output || !XPLMCanWriteDataRef(output) ||
            XPLMGetDatavf(output,nullptr,0,0)!=45 || XPLMGetDatavf(input,in,0,26)!=26) return;
        index();
        if (in[0]>0 && std::isfinite(in[0]) && project({in[1],in[2]},{in[3],in[4]},{in[5],in[6]},reply.data()))
            reply[0]=in[0];
        else reply[0]=0;
        if (in[7]!=lastQuery || in[7]==0) {
            std::fill(reply.begin()+6,reply.begin()+32,0.f);
            if (in[7]>0 && std::isfinite(in[7]) && complete) lookup(in,reply.data());
            lastQuery=reply[6];
        }
        std::fill(reply.begin()+32,reply.end(),0.f);
        // A negative leg token requests magnetic heading retention across
        // a gap or at route end. Leave the independent station query intact.
        if(in[0]<0 && std::isfinite(in[0]) && in[1]>=0 && in[1]<=360 &&
           std::abs(in[2])<=180 && std::abs(in[18])<=360 && std::isfinite(in[23])) {
            reply[0]=in[0];
            reply[34]=float(lnav::retainHeading(in[1],in[18],in[2]));
            reply[40]=in[23];
        } else if(reply[0]>0 && std::all_of(in+17,in+26,[](float v){return std::isfinite(v);})) {
            Point a{in[1],in[2]}, b{in[3],in[4]}, p{in[5],in[6]}, next{in[21],in[22]};
            const bool onward=in[20]==1 && valid(next);
            const double length=angular(a,b)*radius;
            const double turn=onward ? lnav::wrap(degrees(bearing(b,next))-degrees(bearing(b,a))-180.) : 0.;
            // Transport the great-circle tangent to the projection at this aircraft.
            const double to=std::atan2(std::sin(reply[4]/radius),std::cos(reply[4]/radius)*-std::sin(reply[3]/radius));
            const double course=std::fmod(720.+degrees(bearing(p,b))+to/rad-90.,360.);
            const auto g=lnav::solve(reply[3],reply[4],length,course,in[17],in[18],in[19],
                                      turn,onward?angular(b,next)*radius:0.);
            reply[32]=float(course); reply[33]=float(g.target); reply[34]=float(g.bank);
            reply[35]=float(g.lead); reply[36]=float(g.intercept); reply[37]=float(g.capture);
            reply[38]=float(g.flyby); reply[39]=float(g.captureDistance);
            reply[40]=in[23]; reply[41]=float(length); reply[42]=in[5]; reply[43]=in[6];
            reply[44]=float(lnav::sequence(in[24],reply[4],in[25],reply[1],reply[3],
                                           g.lead,g.flyby,onward));
        }
        XPLMSetDatavf(output,reply.data(),0,45);
    }
    void reset() {
        reply.fill(0);
        if (output && XPLMCanWriteDataRef(output) && XPLMGetDatavf(output,nullptr,0,0)==45)
            XPLMSetDatavf(output,reply.data(),0,45);
        *this=Worker{};
    }
};
} // namespace ng::route
