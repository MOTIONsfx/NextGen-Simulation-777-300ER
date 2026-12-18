#pragma once
namespace ng {
// Left/right independent engine starter commands. Time integrators and analog
// sensor thresholds remain in XLua. Missing or stale replies fall back locally.
constexpr int start(int lane, int key) noexcept {
    if (lane<0 || lane>1 || key<0 || key>=2048) return -1;
    bool selected=key&1, run=key&2, automatic=key&4, idle=key&8, air=key&16,
         purge=key&32, lock=key&64, ready=key&128, spar=key&256,
         airborne=key&512, coast=key&1024;
    bool valve=selected && !idle && !lock && !coast;
    bool sustain=idle && !purge && !coast && !lock;
    bool light=run && !lock && !purge && !coast && !idle &&
               (!automatic || (ready && (airborne || (valve && air))));
    return int(valve) | (valve && air ? 2:0) | (light ? 4:0) |
           (run && spar && (light || sustain) ? 8:0);
}
}
