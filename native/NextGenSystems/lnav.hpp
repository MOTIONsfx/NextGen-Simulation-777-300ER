#pragma once
#include <algorithm>
#include <cmath>
namespace ng::lnav {
// Angular quantities at this interface are true degrees, speeds m/s, distances NM.
// Capture gates from FCOM 4.10.6, 11.42.7 and AMM 34-61-00. The control law,
// roll-in schedule and fly-by limits are simulator approximations.
constexpr double rad=0.017453292519943295, earth=3440.065;
inline double wrap(double d){ return std::remainder(d,360.); }
inline double retainHeading(double selected,double heading,double variation) {
    return std::clamp(wrap(selected-heading-variation)*1.3,-25.,25.);
}
struct Guidance {
    double target{},bank{},lead{},turnRadius{},captureDistance{};
    bool intercept{},capture{},flyby{};
};
inline Guidance solve(double x,double remaining,double length,double course,
                      double track,double heading,double speed,double turn,double nextLength) {
    Guidance g;
    const double v=std::clamp(speed,0.,350.);
    const double r=v*v/(9.80665*std::tan(25*rad)*1852.);
    g.turnRadius=r;
    // Positive cross track is right. Ray must meet this *segment* before its TO fix.
    const double delta=wrap(heading-course);
    const double sine=std::sin(delta*rad);
    const double along=length-remaining;
    if (remaining>0 && std::abs(delta)<90) {
        if(std::abs(x)<.025 && along>=-.05) g.intercept=true;
        else if (x*sine<0 && std::abs(sine)>1e-6) {
            const double toCross=-x/std::tan(delta*rad);
            g.intercept=toCross<remaining && along+toCross>=-.01;
        }
    }
    // The perpendicular distance needed to complete a constant bank turn plus
    // roll-in time. A large intersection angle at high speed can capture early.
    g.captureDistance=std::max(2.5,r*(1-std::cos(delta*rad))+v*3./1852.*std::abs(sine));
    const double miss=std::hypot(x,std::min(along,0.));
    g.capture=remaining>0 && (miss<=2.5 || (g.intercept && miss<=g.captureDistance));
    if(nextLength>.02 && std::abs(turn)>2 && std::abs(turn)<150) {
        g.lead=std::min(.45*std::min(length,nextLength),r*std::tan(std::abs(turn)*rad/2)+v*2./1852.);
        g.flyby=std::abs(x)<std::clamp(.25*r,.12,.55) && std::abs(wrap(track-course))<32;
    }
    const double look=std::clamp(.70*r+v*6./1852.,.40,9.);
    // Blend a turn-limited intercept with line tracking near path centre.
    const double maxAngle=std::min(70.,std::acos(std::clamp(1.-std::abs(x)/std::max(r,.10),-1.,1.))/rad);
    double correction=std::clamp(std::atan2(-x,look)/rad,-maxAngle,maxAngle);
    if (remaining>0 && remaining<look)
        correction=std::clamp(std::atan2(-x,std::max(.15,remaining))/rad,-70.,70.);
    g.target=std::fmod(720.+course+correction,360.);
    const double rate=std::clamp(wrap(g.target-track)/5.,-8.,8.);
    g.bank=std::clamp(std::atan(v*rate*rad/9.80665)/rad,-25.,25.);
    return g;
}
// Advance once on a converging leg. Reject a changed fix, slew or ground sample
// before calling. Final fixes and gaps deliberately have no fly-by anticipation.
inline bool sequence(double priorRemaining,double remaining,double priorRange,double range,
                     double cross,double lead,bool aligned,bool hasNext) {
    if (priorRemaining<=0 || remaining>=priorRemaining) return false;
    if (remaining<=0) return std::abs(cross)<.35 && range<.55;
    if (!hasNext || range>=priorRange) return false;
    return (aligned && remaining<=lead) || range<.08;
}
}
