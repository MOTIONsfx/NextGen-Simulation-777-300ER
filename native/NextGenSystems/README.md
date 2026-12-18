# NextGen 777-300ER systems for X-Plane

The Windows x64 module works with this aircraft's XLua, XTLua and SASL scripts. Keep the plugin, scripts, panel definitions and cockpit objects at the same revision. The X-Plane SDK and simulator are separate dependencies. This is a development build for simulation only.

## Data flow

Keep both Windows plugins. The original `777_systems` provides legacy avionics and input interfaces. The C++17 `NextGenSystems` plugin has a separate signature, `nextgen.b77w.systems.v1`. It looks up only `Strato/777/native/` arrays and writes only their output channels. The offline host checks this boundary during the FMC test. The host does not run the legacy binary or validate simultaneous NAV radio tuning in X-Plane.

The Windows C++17 plugin uses the X-Plane navigation database to index station positions, resolve candidates and compute great-circle geometry on the main thread. The worker publishes a leg token, sample timestamp and position for each steering result. The FMC accepts results only for the current leg and a recent aircraft position. The aircraft's XLua initialization scripts declare the datarefs. XTLua manages draft and committed routes, mode changes, sequencing, messages and heading retention. The existing SASL modules draw both displays and pass bank demand to the roll servo.

| Dataref suffix under Strato/777 | Meaning |
| --- | --- |
| native/v1/route_in | 26 floats. Slots 0–6 hold leg identity, endpoints and aircraft position. 7–16 hold search input. 17–25 hold track, heading, speed, next fix, time and prior distances. A negative token requests heading retention using magnetic heading and variation in slots 1–2. |
| native/v1/route_out | 45 floats. Slots 0–5 hold geometry, 6–31 hold candidates and 32–44 hold course, demand, turn lead, gates, sample identity and sequence decision. |
| native/v1/guidance_in | 36 floats. Slots 0–19 carry time, state, air data and TO/GA event. Active and pending hold definitions start at 20 and 28. |
| native/v1/guidance_out | 58 floats. Slots 0–7 return sample identity and gate decisions. Hold replies at 8 and 32 each include a token, entry, duration, period, point count, leg distance and up to nine bearing/distance pairs. Slots 56–57 echo the missed state and TO/GA event. |
| native/v1/vnav_in | 632 floats. Header slots 26–31 carry go-around event, radio height, flap handle, selected and initial IAS, and V2. C++ computes the speed demand, including the five-second increase timer. |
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

With LuaJIT on PATH at configure time, CTest runs 12 cases. Without LuaJIT only the C++ guidance test runs. The offline host supplies simulated XPLM calls. Keep `tests/XPLM_64.dll` in the build directory. The only deployable build output is `NextGenSystems.xpl`, which belongs in `plugins/NextGenSystems/win_x64/`.

### FMC route management

The Windows plugin reads local Custom Data files with a per-file fallback to Resources/default data. The worker reads earth_fix.dat, earth_nav.dat, earth_awy.dat and airport CIFP files off the flight loop. XPLM calls stay on the main thread. The two CDUs share a request with a serial and chunk number in `native/v1/fmc_in` (52 floats) and `native/v1/fmc_out` (620 floats). Reload the aircraft after replacing navigation data. Use a consistent cycle across files.

* Set origin and destination on RTE. Select a runway, procedures and transitions on DEP ARR. Enter an airway in VIA after its entry fix, then enter the exit fix under TO. Inspect the expanded LEGS page, resolve any initial discontinuity, ACTIVATE and EXEC. ERASE discards a modification to the active route.
* FMC COMM loads a local X-Plane 1100 plan from Output/FMS plans. Enter its alphanumeric base name without the extension, up to 20 characters. Check the procedures, route and restrictions before execution. RTE COPY stores one secondary plan. ALTN accepts up to four airports and computes straight-line estimates at current groundspeed.
* HOLD accepts a fix or present position, quadrant/radial, magnetic course, direction and leg time or distance. The FMC uses track at the fix to select direct, parallel or teardrop entry. The simulated 70/110 degree sectors mirror for left turns. The teardrop uses 40 degrees. True airspeed and wind determine the nominal radius and timed leg distance. EXEC applies EFC to the next fix ETA and downstream time estimates. EFC never automatically exits a hold. Only one hold is supported. Straight chords approximate turns and the solver does not check protected airspace.
* TO/GA on an airborne active runway approach with flaps extended or glide slope captured selects the associated missed route. Supported legs include CA, CF, DF, TF and a terminal HM at the preceding fix. The altitude leg sequences on measured altitude. Its drawn endpoint is provisional. With a continuous path the AIMS automatic LNAV option uses radio height above 50 ft without AP or above 200 ft with AP. VNAV requires a fresh selection above 400 ft. The modeled initial acceleration transition uses 1,500 ft or flaps up. An unsupported leg produces a gap and inhibits automatic LNAV. Review the route and MCP settings. A missed approach without TO/GA is not detected.
* NAV RADIO supports manual VOR frequency/course, whole-kHz ADF, preselection and ILS entry. An executed ILS/LOC with a matched localizer and runway course can tune both receivers. Manual ILS takes priority until deleted. Shared simulator NAV receivers limit simultaneous VOR/ILS tuning.
* IDENT reads cycle headers for fixes, navaids and airways. FIX INFO uses the standard two-page option with three bearing and distance entries per page. Both NDs draw these references. Copy a bearing/distance result to LEGS before erasing the fix. Crossings use great-circle geometry and current groundspeed. The display omits predicted crossing altitude. PROGRESS estimates straight across discontinuities, while LNAV stops sequencing there.
* Check LEGS before coupling. IF, TF, DF and CF endpoints use the existing lateral solver. CF is a straight segment approximation. Unsupported legs, vectors and unresolved fixes leave gaps. Online datalink, airway altitude validation and a full ARINC 424 solver remain outside this build. The plan limit is 120 legs including temporary hold points.

CTest's fmc case writes synthetic files only under the build tree's test-sim directory. It exercises the actual x64 plugin with the offline XPLM host and XTLua namespace, both CDUs and 24-column pages. The optional local smoke test uses cycle-specific procedures. From the build directory, set NG_TEST_SIM_ROOT to an existing X-Plane installation and run LuaJIT with tests/fmc.lua, the aircraft root, tests/XPLM_64.dll and NextGenSystems.xpl as arguments. A fifth argument can name a local test plan. Never distribute the simulator's navdata or flight plans.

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
