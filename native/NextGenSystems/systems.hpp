#pragma once

// NextGen passenger 777-300ER. Each calculation is a pure function of the
// current discrete inputs. No host calls, timers, tank writes or retained state.
namespace ng {
constexpr bool has(int key, int bit) noexcept { return (key & (1 << bit)) != 0; }
constexpr int flag(bool value, int bit) noexcept { return int(value) << bit; }

// AMM 29-30, 29-10, 29-20. Pump order P L/C1/C2/R, D L/C1/C2/R.
constexpr int hydraulic(int lane, int k) noexcept {
    if (lane < 8) {
        const bool command = has(k,0), running = has(k,1), invalid = has(k,2);
        const bool electric = lane == 1 || lane == 2 || lane == 4 || lane == 7;
        const bool flow = command && running && has(k, electric ? 3 : 4);
        const int indication = invalid ? 2 : !command ? 0 : flow ? 1 : -1;
        return int(flow) + 2 * (indication + 1);
    }
    if (lane < 12) {
        const bool command = has(k,0), stuckOpen = has(k,1), stuckShut = has(k,2);
        const bool closed = stuckShut || (!stuckOpen && command);
        const int indication = has(k,3) ? 2 : (command != closed ? -1 : int(closed));
        return int(closed) + 2 * (indication + 1);
    }
    const bool airborne = has(k,0), speed = has(k,1);
    const bool enginesLow = has(k,2), sidesLow = has(k,3);
    const bool centerLow = has(k,4), pumpsLow = has(k,5);
    const bool transferLoss = has(k,6), manual = has(k,7);
    const bool battery = has(k,8), leftTransfer = has(k,9), unlocked = has(k,10);
    const bool autoHyd = airborne && speed && (enginesLow || sidesLow) && (centerLow || pumpsLow);
    return unlocked || (manual && battery) || ((autoHyd || transferLoss) && (battery || leftTransfer));
}

// FCOM 6.20. Shed by source. Capacity is expressed in the aircraft model's
// normalized units. One margin unit below zero through maximum optional load.
constexpr int electrical(int lane, int k) noexcept {
    if (lane < 5) {
        const int margin = (k & 63) - 1, sides = has(k,6) ? 2 : 1;
        const int galley = has(k,7) ? 14 * sides : 0;
        const int utility = has(k,7) ? 9 * sides : 0;
        const int ife = has(k,8) ? 6 * sides : 0;
        if (margin < 0 && has(k,9)) return 4;
        if (margin < ife) return 3;
        if (margin < ife + utility) return 2;
        return margin < ife + utility + galley ? 1 : 0;
    }
    if (lane == 5) {
        const bool l = has(k,0), r = has(k,1), rat = !l && !r && has(k,2);
        const bool left = l && !has(k,3), c1 = (l || rat) && !has(k,4);
        const bool c2 = (r || rat) && !has(k,5), right = r && !has(k,6);
        const bool tie = !has(k,7);
        return flag(left,0) | flag(c1,1) | flag(c2,2) | flag(right,3)
             | flag(left || (right && tie),4) | flag(right || (left && tie),5)
             | flag(rat && (c1 || c2),6);
    }
    const bool c1 = has(k,0), c2 = has(k,1), battery = has(k,2);
    const bool fromBattery = !c1 && !c2 && battery && has(k,3);
    const bool landing = has(k,4), charger = has(k,5), l = has(k,6);
    const bool enabled = !has(k,7), inverterHealthy = !has(k,8);
    const bool regulated = (landing && charger) || c1 || (c2 && !landing);
    const bool inverter = enabled && (!l || landing) && (regulated || battery) && inverterHealthy;
    return flag(c1 || (!landing && c2) || fromBattery,0) | flag(c2 || (!landing && c1),1)
         | flag(fromBattery,2) | flag(regulated,3) | flag(inverter,4)
         | flag(enabled && ((l && !landing) || inverter),5);
}

// AMM 28-22, 28-25 and 28-31. Sensor faults affect indications independently
// of delivery. The center pump low-pressure timer remains in aircraft time.
constexpr int fuel(int lane, int k) noexcept {
    if (lane < 9) {
        const bool request = has(k,0), powered = has(k,1), wet = has(k,2);
        const bool stopped = has(k,6), motor = request && powered && !has(k,3) && !stopped;
        const int sensor = (k >> 4) & 3;
        const bool delivery = motor && wet;
        const bool low = stopped || sensor == 1 || (sensor != 2 && !delivery);
        const int indication = sensor == 3 ? 3 : request && low ? -1 : int(motor);
        const bool overridePump = lane == 2 || lane == 3 || lane > 6;
        const int psi = delivery ? (overridePump ? 36 : lane == 6 ? 24 : 12) : 0;
        return flag(motor,0) | flag(delivery,1) | flag(low,2) | ((indication+1) << 3) | (psi << 6);
    }
    if (lane == 9) {
        const bool cross = has(k,4);
        int result = 0;
        for (int i = 0; i < 2; ++i) {
            const bool center = has(k,2+i) || (cross && has(k,3-i));
            const int source = center ? 2 : has(k,i) ? 1+2*i : cross && has(k,1-i) ? 3-2*i : 0;
            const bool via = source && !(has(k,2+i) || (!center && has(k,i)));
            result |= (source << (2*i)) | flag(via,4+i);
        }
        return result;
    }
    if (lane == 10) {
        const bool armed = has(k,0), healthy = has(k,1), air = has(k,2);
        const bool nozzle = has(k,3), complete = has(k,4);
        const bool headroom = has(k,5), stopFailed = has(k,6);
        // Ground maintenance can run the pumps, never discharge fuel.
        const bool enabled = armed && healthy && (!air || (nozzle && !complete && (headroom || stopFailed)));
        return flag(enabled,0) | flag(enabled && air,1);
    }
    // Per-inlet half-kg/min units. A single nozzle can serve both sides.
    const int mainRate = has(k,0) ? 1406 : 1224, total = has(k,0) ? 2449 : 1587;
    return lane == 11 ? mainRate : total - mainRate;
}

using Solver = int (*)(int, int) noexcept;
constexpr int reply(Solver solve, int lane, float request) noexcept {
    // Integers up to 2^24 are exact on XPLM float arrays. Zero means absent.
    if (!(request >= 1 && request < 4096) || request != int(request)) return 0;
    const int value = solve(lane, int(request)-1);
    return value >= 0 && value < 4095 ? int(request)*4096 + value+1 : 0;
}
} // namespace ng
