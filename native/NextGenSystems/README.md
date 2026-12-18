# NextGen 777-300ER systems for X-Plane

The Windows x64 module works with this aircraft's XLua, XTLua and SASL scripts. Keep the plugin, scripts, panel definitions and cockpit objects at the same revision. The X-Plane SDK and simulator are separate dependencies. This is a development build for simulation only.

## Data flow

The Windows C++17 plugin uses the X-Plane navigation database to index station positions, resolve candidates and compute great-circle geometry on the main thread. The worker publishes a leg token, sample timestamp and position for each steering result. The FMC accepts results only for the current leg and a recent aircraft position. The aircraft's XLua initialization scripts declare the datarefs. XTLua manages draft and committed routes, mode changes, sequencing, messages and heading retention. The existing SASL modules draw both displays and pass bank demand to the roll servo.

| Dataref suffix under Strato/777 | Meaning |
| --- | --- |
| native/v1/route_in | 26 floats. Slots 0–6 hold leg identity, endpoints and aircraft position. 7–16 hold search input. 17–25 hold track, heading, speed, next fix, time and prior distances. |
| native/v1/route_out | 45 floats. Slots 0–5 hold geometry, 6–31 hold candidates and 32–44 hold course, demand, turn lead, gates, sample identity and sequence decision. |
| afds/lnav/state | 0 off, 1 armed, 2 engaged. The AFDS reports roll mode 7 while following LNAV. |
| afds/lnav/bank | Bank demand in degrees, bounded to ±25°. |
| fmc/route/map | Revision and route status, followed by active and draft paths at offsets 2 and 614. Each path has a count and five values per vertex. A negative kind breaks the polyline. |
| fmc/route/state | Active and modified flags, leg count, gap, range, bearing, cross-track, along-track, native validity, lookup, target validity and revision. |

The flight loop also handles hydraulic, electrical, fuel, bleed, pressurization, ice protection, approach, autoland, start and control requests. Each channel binds its datarefs when they become available. The scripts check for a matching response before consuming a result. VNAV uses a separate input array for up to 120 fixes and a 24-value response. Its gradients, climb capability and deceleration model are estimates.

## Build and test offline

Use CMake 3.20 or newer, Ninja, LLVM-MinGW Clang++, 64-bit LuaJIT and a local X-Plane SDK. In PowerShell, set `$env:XPLANE_SDK` to the SDK directory containing `CHeaders` and `Libraries`. From the repository root, run

```powershell
$build = Join-Path $env:TEMP "nextgen-777-build"
cmake -G Ninja -S native/NextGenSystems -B "$build" "-DXPLANE_SDK=$env:XPLANE_SDK" -DCMAKE_CXX_COMPILER=clang++ -DNG_OFFLINE_TESTS=ON -DCMAKE_BUILD_TYPE=Release
cmake --build "$build"
ctest --test-dir "$build" --output-on-failure
```

With LuaJIT on PATH at configure time, CTest runs 11 cases. Without LuaJIT only the C++ guidance test runs. The offline host supplies simulated XPLM calls. Keep `tests/XPLM_64.dll` in the build directory. The only deployable build output is `NextGenSystems.xpl`, which belongs in `plugins/NextGenSystems/win_x64/`.

## Open simulator checks

The guidance test uses fixed groundspeed and an idealized bank response. Check LNAV, VNAV, approach capture, flare and rollout in the simulator before release. The automated tests also omit in-simulator mouse hit testing and plugin shutdown.

During a stationary check of an integrated development build, six overhead electrical targets changed while the corresponding switch positions stayed at zero. The aircraft APU selector did not start the APU through that interface. Standard simulator commands started it and connected its generator. Recheck the command callbacks, position updates and physical switches on a clean installation.


## Pack flow and APU-to-pack option

The modeled passenger configuration uses the optional APU entry with GE A-TO indication, with no forward cargo A/C. FCOM 2.40 and 11.40 govern entry and reversion. AMM 21-51 governs schedule priority, valve selection and response. Nominal mass flows use the manual's sea-level examples. They are independent of actual seats and altitude. APU demand is a ventilation proxy. It does not simulate the internal APU controller or supply a new thrust table. The roll timer starts above 70% throttle with both engines running. A reduction below 40% on the ground resets it. The previous pneumatic pressure approximation now weights measured flow.

The datarefs below use the prefix `Strato/777/air/` and zero-based XTLua indices. The second index in each pair is right. The first is left.

* `schedule`, `flow_target`, `flow_lbm`, `upper_flow`, `lower_flow`, `apu_demand` report per-pack schedule and flow in lb/min.
* `upper_failed`, `lower_failed`, `ctc_backup`, `fan_failed` (four, upper/lower pairs), `cargo_fire` (forward/aft) and `preflight_test` are discrete simulation inputs. They allow component and test injection. The two recirculation selectors each control two fans.
* `fan_trip` latches each failure until the input clears and AIR COND RESET is pressed. Backup sensor inputs `outlet_c` and `compressor_c` accept temperatures in Celsius. They initialize at 18 and 0 as test values. `temp_invalid` uses bit 0 for outlet and bit 1 for compressor. Backup regulation uses 150, 200, 250 or 67 lb/min. Invalid sensor data commands `backup_full_open` and uses 250 lb/min as a flow approximation. `overheat_latch` requires a cooled pack switch cycle. The simulator does not compute compressor thermodynamics here.
* The CDU writes a new positive `apu_entry` edge for selection or −1 to cancel. Air returns `apu_state` as 0 normal, 1 armed or 2 active. `apu_wait` and `takeoff_elapsed` use seconds. A negative elapsed value means before the roll.
