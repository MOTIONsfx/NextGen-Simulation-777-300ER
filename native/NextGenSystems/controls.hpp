#pragma once
namespace ng {
// 777-300ER high-lift, ground spoilers and autobrake interlocks.
constexpr int controls(int lane, int k) noexcept {
    if (k<0 || k>255) return -1;
    if(lane==0) {
        int requested=k&7, permitted=(k>>3)&7;
        if(requested==0 || permitted<3) return -1;
        if(k&64) return 1;
        return (k&128) && requested>permitted ? permitted:requested;
    }
    if(lane==1) {
        bool mains=k&1, normal=k&2, pressure=k&4, armed=k&8, idle=k&16,
             reverse=k&32, takeoff=k&64, up=k&128;
        if (!normal || !pressure) return 0;
        if(takeoff && up && !reverse) return 2;
        return mains && (reverse || (armed && idle)) ? 1:0;
    }
    if(lane==2) {
        bool both=k&1, idle=k&2, rto=k&4, fast=k&8, spin=k&16, applying=k&32,
             armed=k&64, disarm=k&128;
        if (disarm) return 2;
        return both && idle && armed && (applying || (rto?fast:spin)) ? 1:0;
    }
    return -1;
}
}
