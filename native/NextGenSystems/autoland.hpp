#pragma once
#include "systems.hpp"

namespace ng {
// FCOM 4.20.5 and 4.20.13-15, AMM 22-11-00. The old ARO manual
// supplies representative failure sets, not a complete dispatch matrix.
// Requests are quantized integers. No history lives on the plugin thread.
constexpr int autoland(int lane,int k) noexcept {
    switch(lane) {
    case 0: { // losses by family, isolation fault, ADIRU invalid, status
        const int n=k&3, h=(k>>2)&3, r=(k>>4)&3, b=(k>>6)&3;
        if (n>1 || h>1 || r>1 || b>1 || has(k,9)) return 1;
        return (n || h || r || b || has(k,8) || has(k,10)) ? 2 : 3;
    }
    case 1: { // displayed status, inhibit changes except NO AUTOLAND below 200
        const int raw=k&3, prior=(k>>2)&3;
        if (!has(k,4)) return 0;
        if (!has(k,5) || raw<=1) return 1;
        if (has(k,6)) return prior>=2?prior:1;
        return raw;
    }
    case 2: { // pitch/roll progression through contact, no regression on bounce
        if (!has(k,3)) return 0;
        const int prev=k&7;
        if (prev>=4) return 4;
        if (prev>=2 && has(k,6)) return 4;
        if (prev>=2 && (prev==3 || has(k,5))) return 3;
        if (prev==2 || (prev==1 && has(k,4))) return 2;
        return 1;
    }
    case 3: { // AMM figure 22-11-00 p89. FPM to tenths of a foot.
        if (k<=240) return 400;
        if (k<=744) return 400+((k-240)*100+252)/504;
        if (k<1320) return 500+((k-744)*100+288)/576;
        return 600;
    }
    case 4: // normalized sink blending, flare height fraction in thousandths
        return k>=1000?1000:(k*(1600-6*k/10)+500)/1000;
    case 5: { // remove crab angle in tenths of a degree
        const int crab=k&255;
        if (!has(k,8)) return 0;
        if (crab>100) return 50;
        if (has(k,9)) return crab>50?50:crab;
        return crab>50?crab-50:0;
    }
    case 6: { // 1/2 NO AUTOLAND advisory/caution, 4/8 NO LAND 3
        const int status=k&3;
        if (status==1) return has(k,2)||has(k,4)?2:1;
        if (status==2 && !has(k,5)) return has(k,3)?8:4;
        return 0;
    }
    case 7: // rollout steering envelope in tenths of a degree
        return k>=120?10:k<=20?60:60-(k-20)/2;
    default: return -1;
    }
}
}
