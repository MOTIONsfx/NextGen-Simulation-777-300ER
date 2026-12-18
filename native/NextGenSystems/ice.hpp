#pragma once
#include "systems.hpp"

namespace ng {
// Passenger 777, FCOM 3.10/20 and AMM 30-81/21/11/41/31/42.
// Inputs are snapshots. XLua integrates elapsed times, heat and valve strokes.
constexpr int ice(int lane, int k) noexcept {
    if (lane<2) {
        // Completed deice cycles, >=15 s heating, fault, ground.
        if (has(k,5) || has(k,6)) return 0;
        return flag((k&15)>=2 || has(k,4),0) | flag((k&15)>=10,1);
    }
    if (lane<4) {
        // OFF / AUTO / ON / invalid (defaults AUTO). GE approach idle
        // follows selection or command, independent of valve feedback.
        const int sel=k&3;
        const bool request=sel==2 || (sel!=0 && has(k,2));
        const bool cmd=request && !(has(k,3)||has(k,4)||has(k,5));
        const bool supply=has(k,6) && !has(k,7);
        const bool open=cmd && supply && !has(k,8);
        return flag(cmd,0) | flag(open,1) | flag(sel==2||cmd,2)
             | flag(has(k,2)&&sel==0,3) | flag(open&&has(k,9),4);
    }
    if (lane==4) {
        // Wing selector, demand, ground, warm first five minutes,
        // AUTO takeoff first ten minutes, slats, ADP, start, cool, DC loss.
        const int sel=k&3;
        const bool iceSignal=has(k,2);
        const bool takeoff=has(k,4)||(sel==1&&has(k,5));
        const bool inhibited=has(k,3)||takeoff||(k&0x7c0)!=0;
        const bool cmd=(sel==2||(sel==1&&iceSignal))&&!inhibited;
        return flag(cmd,0)|flag(iceSignal&&(sel==0||takeoff),1)
             | flag(inhibited,2)|flag(takeoff,3);
    }
    if (lane==5) {
        // Command, L/R pressure, L/R failed closed. Pair protection
        // suppresses the healthy valve without marking it as failed.
        if (!has(k,0)) return 0;
        const bool l=!has(k,1)||has(k,3), r=!has(k,2)||has(k,4);
        return flag(!(l||r),0)|flag(l,1)|flag(r,2);
    }
    if (lane<10) {
        // Selection, feeder, controller, primary fault, overheat, forward,
        // backup enabled, backup feeder, backup fault, reduced ground power.
        const bool primary=(k&31)==7;
        const bool backup=!primary && (k&0x1e4)==0xe4 && !has(k,4);
        return flag(primary,0)|flag(backup,1)|flag((primary||backup)&&has(k,9),2);
    }
    if (lane==10) {
        // Air, engine running, >=50 kt, >50 kt.
        const bool full=has(k,0)||has(k,2);
        return (full?2:has(k,1)?1:0)|flag((k&11)!=0,2)|flag(has(k,0),3);
    }
    // Park, intermittent, low, high, with DC and motor monitoring.
    return (k&12)==4 ? k&3 : 0;
}
} // namespace ng
