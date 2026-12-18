#pragma once
#include "systems.hpp"

namespace ng {
// FCOM 2.40. Four duct segments, left wing -- C1 -- C2 -- right wing.
// Bits 0..3 are local sources, 4..6 actual open valves, 7..10 users.
// Only mark flow across a valve when a downstream load needs the route.
constexpr int manifold(int k) noexcept {
    const int sources=k & 15, valves=(k>>4)&7, consumers=(k>>7)&15;
    int result=0;
    for (int node=0; node<4; ++node) {
        int lo=node, hi=node;
        while (lo>0 && has(valves,lo-1)) --lo;
        while (hi<3 && has(valves,hi)) ++hi;
        const int segment=(2<<hi)-(1<<lo);
        if (sources & segment) result |= 1<<node;
        if (node==hi) continue;
        const int left=(2<<node)-(1<<lo), right=segment^left;
        const bool toRight=(sources & left) && !(sources & right) && (consumers & right);
        const bool toLeft=(sources & right) && !(sources & left) && (consumers & left);
        result |= flag(toRight || toLeft,4+node);
    }
    return result;
}

// AMM 21-51-00-009/010, passenger configuration without forward cargo A/C.
// Requests are complete snapshots. Priority is zero, cargo override,
// restricted flow, single engine, reduced flow, normal.
constexpr int packSchedule(int k) noexcept {
    const bool descent=has(k,0), singleBleed=has(k,1), apu=has(k,2);
    const bool tenMinutes=has(k,3), wing=has(k,4), ground=has(k,5);
    const bool singleEngine=has(k,6), cargoFire=has(k,7);
    const bool oppositeAdp=has(k,8), restricted=has(k,9), stop=has(k,10);
    if (stop) return 0;
    if (cargoFire) return 2;
    if (restricted || (oppositeAdp && singleBleed)
        || (!apu && wing && ((singleBleed && descent) || singleEngine))) return 4;
    if (!apu && (singleEngine || ((ground || wing) && singleBleed))) return 3;
    if (tenMinutes || (!apu && (descent || singleBleed))) return 2;
    return 1;
}

// Low two bits select closed, upper, or lower. Remaining bits count
// half lb/min, based on the published sea-level examples. During APU
// supply the upper valve is full open and demand goes to the APUC.
constexpr int packValve(int k) noexcept {
    const int schedule=k&7;
    const bool upperFail=has(k,3), lowerFail=has(k,4), high=has(k,5), apu=has(k,6);
    if (!schedule || schedule>4 || (upperFail && lowerFail)) return 0;
    // Bits 7..9 carry either the number of fans lost or the backup
    // controller's temperature step. Step 3 denotes invalid sensors.
    const int step=(k>>7)&7;
    const bool backup=has(k,10);
    if (backup) {
        if (lowerFail) return 0;
        const int flow=step>=3 ? 500 : schedule==4 ? 134 : 300+100*step;
        return 2+4*flow;
    }
    const bool lower=upperFail || (!lowerFail && high && !apu);
    constexpr int rates[]{0,394,330,226,135};
    const int flow=apu ? rates[1] : rates[schedule]+(schedule==1 ? 67*step : 0);
    return (lower ? 2 : 1) + 4*flow;
}

// FCOM 2.40, 11.40. Input timers are advanced only in XTLua.
constexpr int apuToPack(int k) noexcept {
    const int state=k&3;
    const bool newEntry=has(k,2), ground=has(k,3), both=has(k,4), elapsed=has(k,5);
    const bool cancel=has(k,6), ready=has(k,7), usable=has(k,8);
    if (cancel || !ready) return 0;
    if (newEntry && ground) return both ? (usable ? 2 : 0) : 1;
    if (state==2) return both && usable ? 2 : 0;
    if (state!=1 || !ground) return 0;
    return both && elapsed ? (usable ? 2 : 0) : 1;
}

constexpr int air(int lane, int k) noexcept {
    if (lane==12) return apuToPack(k);
    if (lane>=10) return packValve(k);
    if (lane>=8) return packSchedule(k);
    if (lane<3) {
        const bool selected=has(k,0), isolate=has(k,1), join=has(k,2);
        const bool command=selected && !isolate && (lane!=1 || join);
        const bool actual=has(k,4) || (command && !has(k,3));
        return flag(command,0) | flag(actual,1) | flag(command!=actual,2)
             | flag(!actual && (!selected || isolate || command),3);
    }
    if (lane==3) return manifold(k);
    if (lane<6) {
        // FCOM 2.20, AMM 21-52-00-018. An ACM failure can require a
        // warm-weather cutout only while the other pack can carry flow.
        const bool selected=has(k,0), pressure=has(k,1), inhibit=has(k,2);
        const bool fault=has(k,3), degraded=has(k,4), warm=has(k,5);
        const bool otherNormal=has(k,6), trim=has(k,7), trimFault=has(k,8);
        const bool standby=selected && degraded && !fault;
        const bool run=selected && pressure && !inhibit && !fault && !(standby && warm && otherNormal);
        return flag(run,0) | flag(standby,1) | flag(run && trim && !trimFault,2)
             | flag(!run,3) | flag(!trim || trimFault,4);
    }
    // FCOM 2.10 and 2.40. A cart, engine start or insufficient N2 can
    // suppress a source without generating a BLEED OFF fault advisory.
    const bool selected=has(k,0), available=has(k,1), starting=has(k,2);
    const bool cart=has(k,3), fault=has(k,4), isolated=has(k,5), fire=has(k,6);
    const bool open=selected && available && !starting && !cart && !fault && !isolated && !fire;
    return flag(open,0) | flag(!selected || fault || fire,1);
}
} // namespace ng
