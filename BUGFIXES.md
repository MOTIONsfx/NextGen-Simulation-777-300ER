# Bug Fixes

Simple list of the bugs fixed in this copy of the **Stratosphere Studios 777-300ER**.

> **Aircraft by Stratosphere Studios**
> Original project: https://github.com/Stratosphere-Studios/777-300ER
>
> All credit for the aircraft, modelling, textures, systems and original code belongs to
> Stratosphere Studios and their contributors. This repository only contains independent
> bug fixes and two small added feature sets.

The Lua fixes are in the plugins; the flight-model corrections are in the aircraft data file. After the Lua fixes, all Lua files still parse cleanly.

---

## Quick list

| # | What was wrong | Fixed |
|---|----------------|-------|
| 1 | Typo `sfmsModules` instead of `fmsModules` crashed the ZFW field when left blank | Renamed to `fmsModules` |
| 2 | An undefined variable made 14 "KEY/FUNCTION INOP" paths crash with a nil index | Uses the correct FMS module id |
| 3 | Code wrote to `irsSystem` and a phantom FMC notification slot that do not exist | Removed the dead writes |
| 4 | `findILS` is never defined, so entering an ILS ident crashed | Added a nil guard; shows "INVALID ENTRY" |
| 5 | Radio code used undefined datarefs (`simDR_radio_nav_freq_hz`, etc.) | Switched to the real nav/ADF datarefs |
| 6 | Several datarefs used by the FMS were never declared | Declared the nav OBS, ADF and EFIS weather datarefs |
| 7 | EFIS OPTIONS never showed `<SEL>` next to WXR | Works now that the EFIS weather dataref exists |
| 8 | Typo `propportionalOption` broke bottom-pinned popup resizing | Renamed to `proportionalOption` |
| 9 | A developer message printed every frame | Removed the `print` |
| 10 | A stray dataref line on DEPARTURES threw an error and shifted rows down | Removed the stray line |
| 11 | Two EICAS DISPLAY MODES keys used misspelled handlers, calling a `nil` function | Corrected both handler names |
| 12 | INIT REF `R6` pointed at the unloaded MAINT page and crashed the next frame | Removed the `R6` binding |
| 13 | Checklist text typos `DECENT`, `breifing`, `EMER EOPT`, `perfrom` | Corrected to `DESCENT`, `briefing`, `EMER EQPT`, `perform` |
| 14 | EFB power button could switch off but never back on | Removed the outer guard; power toggles from page 0 |
| 15 | EFB BACK button indexed a page that might not exist | Guarded the page lookup |
| 16 | EFB `setDref` assigned a local and never wrote the dataref | Writes through the dataref wrapper |
| 17 | FMS notification scan used `return`, skipping later CDUs and flag resets | Changed to `break` |
| 18 | `toDMS` put 0 degrees on the S/W hemisphere | `> 0` -> `>= 0` |
| 19 | Missing-command error used the undefined global `name` | Uses `tostring(self.name)` |
| 20 | `validate()` checked the right CDU's flag for the center CDU | Explicit L/R mapping; center CDU skipped |
| 21 | `utils.split` treated the delimiter as a pattern; `utils.pad` errored on long strings | Escape the delimiter; clamp/truncate pad |
| 22 | `calc_stab_trim` is never defined but was called unguarded | Added `if calc_stab_trim then ... end` guards |
| 23 | Comment typo `independant` | Corrected to `independent` |
| 24 | `toDMS` printed the first digit of seconds instead of tenths of a minute and could print `60` without carrying | Computes tenths directly, carries 60' into degrees, localizes `prefix` |
| 25 | Debug `print(fmsO.id)` fired on every scratchpad entry | Removed the print |
| 26 | EEC read demand hydraulic pump states with invalid `state[0]` / `state[1]` names | Uses `globalPropertyiae(..., 1)` / `(..., 2)` |
| 27 | Ten SASL dataref type mismatches (float array reads of int arrays, int read of a float, and similar) | Corrected the accessor types |
| 28 | Flap and slat secondary-mode inhibit checked engine 1 N2 twice instead of both engines | Uses both engines' N2 |
| 29 | Hydraulic temperature update used a flipped comparator, so it ran every frame instead of every 0.5 s | Corrected the comparator |
| 30 | Brake accumulator load called `get()` on plain numbers | Uses the numeric targets directly |
| 31 | Nose gear retraction speed read the main gear actuator pressure | Uses the nose gear actuator pressure |
| 32 | Main-wheel steering lock check read the right steering command twice | Second check uses the left command |
| 33 | Eagle-claw target angles were assigned with L/R swapped | Corrected the left/right mapping |
| 34 | Brake-temperature math divided by `tas` with no guard, producing NaN at a standstill | Guarded against zero airspeed |
| 35 | Trim-speed PID output was added to the pitch command twice in normal mode | Applied once |
| 36 | Average CAS used the pilot side twice in four autopilot pitch calculations | Uses pilot + copilot |
| 37 | Pilot heading/track handles pointed at the copilot datarefs in roll logic | Uses the real pilot datarefs |
| 38 | Average radio altitude used the pilot side twice | Uses pilot + copilot |
| 39 | Reverser "deployed" test used `or` on 0/1 datarefs (`0` is truthy in Lua), so only the left reverser counted | Compares each side to 1 |
| 40 | Wing and tail used generic symmetric NACA airfoils; the supplied 777 airfoils were not referenced | Assigned the correct wing, horizontal-tail and vertical-tail airfoils |
| 41 | Empty weight was the 777-300's 353,600 lb instead of the 777-300ER's 370,000 lb | Corrected the empty weight |
| 42 | EGT green/red limits were Fahrenheit values (1750/1790) on a Celsius-configured EGT system | Converted to 954.4/976.7 °C |
| 43 | Both CDUs stayed locked until the hidden README page received the code "BOEING", and Windows spawned an `mshta` nag pop-up while locked | Removed the unlock gate, README overlay and splash; the CDU boots straight to IDENT |
| 44 | Autothrottle treated "both flight directors on" as "both flight directors off" | The FD-off test now requires both switches to be off |
| 45 | Flap travel used the wrong segment time and scaled the rate with frame time twice, so movement was very slow and changed speed between detents | Each detent segment now uses its own travel time and true seconds-based rate |
| 46 | The EEC forced the left engine to 30 % N2 every physics frame, so the starter could not spool it and the start never completed | Removed the N2 override |
| 47 | The ignition release called `shut_down_1` twice and never issued `igniter_contin_off`, leaving the selector latched | Stops the starter and releases the igniters on both engines |
| 48 | Only the right and APU generators fed the main buses; battery 1 had no source and discharged with the aircraft powered | Set `acf/_buses_always_tied` to `1` (777 automatic bus tie) |
| 49 | `hasChild()` only read the legacy Sparky744 page wrapper, so every CDU line-select key fell through to the scratchpad; several 3D CDU function keys had no handler | Accepts both page table styles; bound INIT REF, RTE, MENU, DEP ARR, NEXT/PREV PAGE and DELETE |

---

## What each fix does

1. **ZFW autofill crash** - the blank-field path wrote to a misspelled variable; fixed the spelling.
2. **"KEY/FUNCTION INOP" crash** - fourteen error messages used an undefined name; they now use the correct FMS module id.
3. **Dead IRS code** - removed writes to variables that were never created. Real IRS position data is still saved.
4. **ILS entry crash** - `findILS` has no implementation in this build; entering an ident now shows "INVALID ENTRY" instead of crashing.
5. **Undefined radio datarefs** - VOR/CRS/ADF entries now use the real `sim/cockpit/radios/...` datarefs.
6. **Missing dataref declarations** - added nav OBS, ADF and EFIS weather declarations so dependent pages no longer read nil.
7. **EFIS WXR `<SEL>`** - the weather line now shows `<SEL>` when WXR is on (result of fix 6).
8. **Popup resize typo** - a branch checked a misspelled variable and was always false; corrected.
9. **Log spam** - removed a message that printed on every physics frame.
10. **DEPARTURES page error** - a stray dataref expression without a comma threw an error and shifted every row; removed.
11. **EICAS DISPLAY MODES keys** - two keys called misspelled (nil) handlers; both now call `setEicasPage`.
12. **INIT REF R6** - pointed at a page that is not loaded; removed the binding so the key is inert.
13. **Checklist typos** - corrected four misspelled words.
14. **EFB power** - the "on" branch was unreachable from page 0; the unit now powers back on.
15. **EFB BACK** - guards against a missing page in off/AviTab states.
16. **EFB `setDref`** - now writes the dataref instead of a dead local.
17. **FMS notification loop** - `return` -> `break` so all CDUs are scanned and flags reset.
18. **`toDMS` hemisphere** - 0 degrees now reports N/E.
19. **Missing-command error** - no longer references an undefined global.
20. **`validate()`** - maps left/right explicitly and skips the center CDU.
21. **`utils` helpers** - escaped the split delimiter and clamped padding.
22. **`calc_stab_trim`** - calls are guarded because the function does not exist.
23. **Comment typo** - `independant` -> `independent`.
24. **`toDMS` tenths** - now prints true tenths of a minute, carries 60 minutes into the next degree, and no longer leaks `prefix` as a global.
25. **Scratchpad debug print** - removed the per-call print.
26. **EEC demand pumps** - the dataref is a 1-based array, so `state[0]`/`state[1]` read nothing; corrected the accessors.
27. **SASL dataref types** - corrected ten accessors so each system reads the type it actually creates.
28. **Flap/slat inhibit** - the "both engines below 50% N2" check read engine 1 twice; it now checks both engines, so secondary mode engages correctly.
29. **Hydraulic temperatures** - the update gate was inverted and ran every frame, heating/cooling about thirty times too fast; it now updates every 0.5 s like the pressure model.
30. **Brake accumulator** - `get()` was being called on numeric brake targets, which does not return a usable value; the load now sums the actual numbers.
31. **Nose gear speed** - the nose gear stepping formula used the main gear actuator pressure; it now uses the nose gear's own pressure.
32. **Steering lock** - the lock condition compared the right steering command to itself; it now checks that both left and right are centred.
33. **Eagle claw** - the left/right target values were swapped relative to every other use of `target[1]`/`target[2]`; corrected.
34. **Brake temperature NaN** - at zero airspeed the heat formula divided by `tas`; it is now guarded so temperatures stay valid when parked.
35. **Trim-speed PID** - the output was added twice in the normal (non-override) path; it is now applied once.
36. **Average CAS** - four autopilot pitch paths averaged the pilot airspeed with itself; they now average pilot and copilot.
37. **Pilot heading/track** - the pilot handles were mapped to the copilot datarefs, so the heading average used the copilot side twice; corrected.
38. **Average radio altitude** - the FMS data bus averaged the pilot radio altimeter with itself; now pilot + copilot.
39. **Reverser detection** - in Lua `0` is truthy, so `get(L) or get(R)` always returned the left value; each side is now compared to 1.
40. **Airfoils** - the wing, horizontal tail and vertical tail were using the generic symmetric NACA 0012 (the nacelle sections used NACA 0009), so the model had no wing camber and the realistic 777 airfoils shipped with the aircraft were never used. The supplied root/mid1/mid2/tip, horizontal-tail and vertical-tail airfoils are now assigned to the matching sections.
41. **Empty weight** - the aircraft data carried the 777-300 empty weight of 353,600 lb. The 777-300ER operating empty weight of 370,000 lb is now used.
42. **EGT limits** - the aircraft is configured for Celsius EGT, but the green/red limits were stored as Fahrenheit numbers (1750/1790). They are now 954.4 °C and 976.7 °C.
43. **CDU unlock code** - the flight instruments/CDUs were gated behind a hidden README page that had to be given the code "BOEING" before any CDU key worked, and on Windows a nag pop-up was spawned while locked. The gate, the code-entry handler, the pop-up and the cockpit "READ THE README" overlay and texture are removed, and the CDU now boots straight to the normal IDENT page.
44. **Autothrottle flight-director state** - the mode logic named its test `flt_dir_off` but compared both flight-director datarefs to 1 (on). That made the autothrottle think the flight directors were off whenever they were on, and vice versa. It now tests for both switches being 0, so SPD mode engages and releases on the correct interlock.
45. **Flap movement rate** - the flap animation picked a time from the current detent rather than the segment being travelled, then multiplied that time by a fixed frame factor and divided by frame time again at the point of use. The result was inconsistent: some segments crawled and the full 0-to-30 travel took almost a minute. Movement now uses the actual degrees in each detent segment divided by that segment's travel time, applied once per frame; secondary and alternate modes keep their one-third rate. Full travel is about 20 seconds, with the short UP-to-1 and 1-to-5 segments moving quickly and the long 5-to-15 segment moving slowly, as on the real aircraft.
46. **Engine start** - `B777.28.xt.EEC.lua` wrote 30 to `sim/flightmodel/engine/ENGN_N2_[0]` on every physics frame. The left engine stayed at 30 % N2, the starter could not accelerate it, and the ignition release point (N2 > 55) was never reached. The override and an empty debug loop are removed.
47. **Ignition selector release** - after start the shutdown branch called `sim/starters/shut_down_1` twice and never stopped the continuous igniters, so the selector stayed latched. It now stops the starter and issues `igniter_contin_off` for both engines.
48. **Battery source** - the ACF map fed battery 0's bus from the right generator while battery 1 sat on a bus with no source, so it discharged even with the aircraft powered. `P acf/_buses_always_tied` is now `1`, which ties the buses as the real 777 does automatically.
49. **CDU line-select routing** - `hasChild()` inspected only a `values` wrapper used by the legacy Sparky744 page format. The 777 page tables are plain, so the function always returned false and every line-select key fell through to the scratchpad. It now also checks `rawget(parent, childKey)`. The CDU command names bound in `cockpit.obj` (`func_key/initref`, `rte`, `menu`, `deparr`, `nextpage`, `prevpage`, `key/delete`) also had no XLua handler and are now created and bound.

---

## Not changed (intentionally)

These are known gaps, but they are either dormant code (never loaded) or features that were never implemented, so nothing was invented:

- `calc_stab_trim` (CG-MAC entry) - the UI binding that would call it is commented out.
- `packL` / `packR` / `trimL` / `trimR` and `wai` / `eai_l` / `eai_r` - dead handlers that are never called.
- `acarsSystem` and `posreport.lua` - dormant; their loads are commented out.
- FMC route editing, VNAV, LNAV, HOLD and ATC pages - upstream features that were never implemented (the keys deliberately show KEY/FUNCTION INOP), not defects that can be repaired by correcting a line of code.
- Route-leg, progress and wind data in the FMC backend - it publishes none, so LEGS is read-only and no route is drawn on the ND.
- Control-surface travel and the FBW thrust normalisation - these are tuning values with no single correct figure, so they were left as authored and need an in-sim pass.

---

## Added: CDU PROGRESS, FIX and LEGS pages

CDU-only pages, built from the data the aircraft publishes. LNAV, roll modes and the ND are untouched.
**PROGRESS** - `1/2`: `TO`, `NEXT`, `DEST`, `SEL SPD`, great-circle `DTG`, zulu `ETA` and `FUEL REMAINING`. `2/2`: head or tailwind component, wind, TAS, SAT and fuel used. Reached with the CDU **PROG** key.

**FIX** - enter an airport or navaid ident on `L1` to see magnetic bearing, distance and position from the present position. Empty `L1` recalls the stored fix; `ERASE>` on `R6` clears it. Rejected entries show `INVALID ENTRY` or `NOT IN DATABASE`.

**LEGS** - read-only origin/destination summary with a placeholder leg, or `ROUTE NOT ENTERED`.

---

## Flight-model update in v1.0.5

The supplied ACF refresh is included:

- Outer wing segments 4 and 5 use `tip.afl` instead of repeating `mid1.afl`.
- Engine and nacelle bodies moved outward to the corrected station.
- Main-gear damping raised and eagle-claw angles retuned; custom gear damping enabled.
- Inertia tensor, Vne (330 kt), maximum weight and control-deflection schedules updated.
- The v1.0.2 wing, horizontal-tail and vertical-tail airfoils and wing segment positions are carried over.

---

## Added: weather radar control page

The 777 ND is X-Plane's own EFIS map instrument, so X-Plane 12.3+ draws weather radar
returns on it directly - no plugin rendering needed. The aircraft already had radar
installed in PlaneMaker and a working WXR button, but nothing ever selected a radar mode,
so on a cold & dark start the ND stayed blank. The panel is not modelled in 3D, so the
full control set is on a new CDU page.

**Where:** `INDEX` -> `EFIS OPTIONS` -> `RADAR` (left key 6), or the bottom-left `<RADAR`
entry on EFIS OPTIONS.

**Keys:**

| Key | Action |
|-----|--------|
| L1 / R1 | Radar mode: OFF / TEST / WX / WX+T / MAP / TURB |
| L2 / R2 | Gain down / up (shows `CAL` in the calibrated 0.95-1.05 band) |
| L3 / R3 | Antenna tilt down / up (-15 to +15 degrees) |
| L4 / R4 | STAB / GCS toggle |
| L5 / R5 | PWS toggle / multi-scan mode (OFF/AUTO/PATH/ALL/ELEV) |
| L6 / R6 | Auto-tilt toggle / back to EFIS OPTIONS |

Left and right CDUs control the captain and first officer radars separately. Selecting any
mode other than `OFF` also switches that side's ND radar display on (the title shows `ND:ON`),
so a cold & dark start only needs one selection. The EFIS **WXR** switch still turns the
display off and on by itself. Radar returns only appear where there is precipitation.

**Requires:** X-Plane 12.3 or newer. On older versions the page appears but the controls do
nothing (the radar datarefs/commands do not exist).
