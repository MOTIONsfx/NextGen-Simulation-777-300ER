#pragma once
#include "systems.hpp"

namespace ng {
// FCOM 4.10.14-15. Every answer depends only on the keyed snapshot.
enum Approach { off, locArm, locTrack, bothArm, locFirst, gsFirst, bothTrack };
constexpr int approach(int lane, int k) noexcept {
    const int m=k&7;
    const bool loc=m==locTrack || m==locFirst || m==bothTrack;
    const bool gs=m==gsFirst || m==bothTrack;
    if (lane==0) {
        // A new approach requires a valid tuning, not a live beam.
        const int event=(k>>3)&7;
        const bool high=has(k,6), tuned=has(k,7);
        if (!has(k,8) || event>=5 || m>bothTrack) return off;
        if (event==1) {
            if (m==off) return tuned?locArm:off;
            if (m==locArm || m==bothArm || (m==locTrack && high)) return off;
        }
        if (event==2) {
            if (m<bothArm) return !tuned?m:loc?locFirst:bothArm;
            if (m==bothArm || high) return off;
        }
        if ((event==3 && loc && !gs) || (event==4 && gs && !loc)) return off;
        return m;
    }
    if (lane==1) {
        if (!m || m>bothTrack) return off;
        const bool lateral=loc || (has(k,3)&&has(k,4)&&has(k,5));
        if (m<bothArm) return lateral?locTrack:locArm;
        const bool vertical=gs || (has(k,6)&&has(k,7)&&has(k,8)&&(loc||has(k,9)));
        return lateral?(vertical?bothTrack:locFirst):(vertical?gsFirst:bothArm);
    }
    if (lane==2) {
        // FCOM 11, inhibit with either captured axis. No LAND capability.
        const bool ap=has(k,3), fd=has(k,4), low=has(k,5);
        const bool inhibit=((loc||gs)&&(ap||(fd&&low)))||has(k,6);
        const bool app=m>=bothArm && m<=bothTrack;
        const bool noLand=ap&&app&&has(k,7);
        return flag(inhibit,0)|flag(m==locArm||m==locTrack,1)|flag(app,2)
             | flag(noLand,3)|flag(noLand&&has(k,8)&&m!=bothTrack,4);
    }
    if (lane==3 || lane==4) {
        // Bank in tenths and path in hundredths of a degree. Limit bank to 25 or 15,
        // and glideslope path correction to 1.2 or 0.6 deg near the ground.
        const int x=(k&1023)-512;
        const int limit=lane==3?(has(k,10)?150:250):(has(k,10)?60:120);
        return 512+(x>limit?limit:x< -limit?-limit:x);
    }
    // Persistent beam loss. Stabilize the affected axis, suppress the
    // steering bar, show an A/P strike and then a master caution.
    if (!has(k,0)||has(k,1)) return 0;
    return 1|flag(has(k,2),1)|flag(has(k,2)&&has(k,3),2)
            |flag(has(k,2)&&has(k,3)&&has(k,4),3);
}
} // namespace ng
