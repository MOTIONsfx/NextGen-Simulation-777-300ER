#pragma once
#include "systems.hpp"

namespace ng {
// Passenger 777-300ER, AMM 21-30-00-004 and 21-31-00-006/012.
// Discrete snapshots only. No time or previous-sample dependencies here.
constexpr int press(int lane, int k) noexcept {
    if (lane==0) {
        // Left and right channel availability for FWD then AFT. A single
        // controller commands both valves, giving the aft path priority.
        const int left=k&3, right=(k>>2)&3;
        const int requested=(k>>4)&3;
        const int l=left&requested, r=right&requested;
        const bool useRight=r>l;
        const int controlled=useRight?r:l;
        const bool equal=left!=3 || right!=3 || has(k,6);
        return controlled | flag(useRight,2) | flag(equal,3) | flag(!controlled,4);
    }
    if (lane==1) {
        // Ground, prepressure, climb, cruise, descent, landing, abort.
        if (has(k,0)) return has(k,1) ? 1 : has(k,2) ? 6 : 0;
        if (has(k,3)) return 7;
        if (has(k,4)) return 4;
        return has(k,5) ? 3 : 2;
    }
    if (lane==2 || lane==3) {
        // Hold, manual open, manual close, automatic, limiter, ground vent.
        if (has(k,0)) return 0; // stuck actuator
        if (has(k,1)) {
            if (!has(k,2) || has(k,3)==has(k,4)) return 0;
            return has(k,3) ? 1 : 2;
        }
        if (!has(k,5)) return 0;
        if (has(k,7)) return 5;
        return has(k,6) ? 4 : 3;
    }
    if (lane==4) {
        // Select the applicable altitude warning and data block colors.
        const bool excessive=!has(k,0) ? has(k,4) : has(k,1) ? has(k,3) : has(k,2);
        const bool warning=excessive && !has(k,5);
        const int altitude=warning ? 2 : has(k,6) ? 1 : 0;
        const int differential=has(k,8) ? 2 : has(k,7) ? 1 : 0;
        return altitude | (differential<<2) | flag(warning,4);
    }
    if (lane==5) {
        // Air page, manual LDG ALT, manual/inoperative valves, landing
        // advisory, abnormal cabin or differential, running + low ducts.
        return int((k&127)!=0 || (has(k,7)&&has(k,8)) || (has(k,9)&&has(k,10)));
    }
    if (lane==6) {
        // Remote and integral positive relief ports, negative vent stages.
        if (has(k,0) ? has(k,2) : has(k,1)) return 1;
        return has(k,4) ? 3 : has(k,3) ? 2 : 0;
    }
    // Desired combined effective opening, in thousandths of one valve.
    // Preserve total demand when the preferred aft share saturates.
    const int total=k&2047;
    const int fwd=has(k,11) ? (total+1)/2 : (total+2)/5;
    return total-fwd>1000 ? total-1000 : fwd;
}
} // namespace ng
