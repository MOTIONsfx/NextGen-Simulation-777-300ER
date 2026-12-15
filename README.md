# NextGen-Simulation-777-300ER

[![Discord](https://img.shields.io/badge/Discord-community%20chat-5865F2?logo=discord&logoColor=white)](https://discord.gg/9SUeY7FBx)
[![License: CC BY-NC-SA 4.0](https://img.shields.io/badge/License-CC%20BY--NC--SA%204.0-lightgrey.svg)](https://creativecommons.org/licenses/by-nc-sa/4.0/)

A continued community update of the Stratosphere Studios 777-300ER with **49 high-confidence bug fixes**, the corrected wing and tail flight model, a **weather radar control page**, new **CDU PROGRESS, FIX and LEGS pages**, and a CDU-freeze fix with a realistic landing gear transit in **v1.0.6**.

After the fixes, all Lua files still parse cleanly. The aircraft's original `README.md` is preserved as `AIRCRAFT_README.md`.

## Latest release: v1.0.6

**Defect fixes**

- **Frozen CDU** - the PROGRESS and FIX pages stored their `find_dataref()` handles in local variables. xtlua only unwraps a handle when it is read through the namespace, so the first comparison threw inside `after_physics`, xtlua disabled the FMS script, and every page and key stopped responding until the aircraft was reloaded. The handles are namespace globals now.
- **Page safety** - `getPage()` and `getSmallPage()` are called through `pcall`. A page that throws is logged, draws blank and leaves the rest of the CDU alive, so one bad page can never take the FMS down again.
- **Left CDU keys** - DEP ARR was mapped to the legacy HOLD key and answered KEY/FUNCTION INOP. It now opens DEP/ARR INDEX; ALTN, VNAV, FMC COMM and DELETE are bound to their pages too.
- **Paging** - NEXT and PREV PAGE no longer index a missing page table on a page without a page count.
- **Landing gear transit** - the per-frame gear steps had never been matched to the aircraft and gave a 19-second retraction. A full cycle now takes about 10 seconds (main 10.4 s retract / 9.9 s extend, nose 9.5 s / 8.8 s) and still scales with hydraulic pressure.

No airfoil changed in v1.0.6.

**Flight model**

- v1.0.6 ACF refresh: lower roll, pitch and yaw inertia (Jxx 42.98, Jyy 53.48, Jzz 32.81 unit mass), maximum weight 774,999.9 lb, corrected fuel-tank lateral arms, and trimmed main and nose gear strut force limits.

## Previous release: v1.0.5

**Defect fixes**

- **Engine start** - the EEC forced the left engine to 30 % N2 every physics frame, so the starter could not spool it up and the start sequence never completed. The override is removed and the ignition selector now releases correctly after both engines reach idle.
- **Battery discharge** - only the right generator and the APU generator were tied to the main buses, leaving one battery without a source. The buses are now tied, matching the 777 automatic bus-tie behaviour.
- **MCP mode buttons** - HDG HOLD and HDG SEL now toggle on press with mutual exclusion, and ALT HOLD, V/S and FLCH clear each other, so the lamps and modes behave like the real MCP.

**CDU additions**

- **PROGRESS** - 1/2: TO / NEXT / DEST, selected speed, great-circle DTG and zulu ETA to destination, fuel remaining. 2/2: head or tailwind, wind, TAS, SAT and fuel used.
- **FIX** - enter an airport or navaid ident on L1 to see its magnetic bearing, distance and position from the present position.
- **LEGS** - read-only route summary: origin, destination, or `ROUTE NOT ENTERED`.
- All line-select keys now route correctly. `hasChild()` only understood the legacy Sparky744 page format, so every LSK on every page silently fell through to the scratchpad. RTE 1, PERF INIT and the other existing pages now accept entries too, and the 3D CDU function keys (INIT REF, RTE, MENU, DEP ARR, NEXT/PREV PAGE, DELETE) are bound.

**Flight model**

- v1.0.5 ACF refresh: outer wing segments use the tip airfoil, engine nacelles are at the corrected station, main-gear damping and eagle-claw angles are retuned, custom gear damping is enabled, and inertia, Vne (330 kt), maximum weight and control-deflection schedules were updated.
- The v1.0.2 wing, horizontal-tail and vertical-tail airfoils and corrected wing segment geometry are included.

**Heading note:** the displayed heading comes directly from X-Plane's magnetic heading dataref. An offset of about 8 degrees matches local magnetic variation and is not an aircraft error. The FIX page is a quick cross-check: a navaid's magnetic radial should agree with the ND.

## Community

Got a question, a bug to report, or an idea for a fix? Drop into the Discord server: **https://discord.gg/9SUeY7FBx**

Issues and pull requests here on GitHub are just as welcome — use whichever you prefer.

## Credits

This is a fan-made fix pack, not the original aircraft. **All credit for the aircraft,
modelling, textures, systems and original code belongs to Stratosphere Studios and their
contributors.** The continued update is maintained as **NextGen Simulations**.

- **Stratosphere Studios 777-300ER:** https://github.com/Stratosphere-Studios/777-300ER
- **This update:** https://github.com/MOTIONsfx/NextGen-Simulation-777-300ER
- Licensed under CC BY-NC-SA 4.0 (see below).

If you enjoy the aircraft, please support and star the original project.

## License

This project is distributed under the **Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International (CC BY-NC-SA 4.0)** license. See the [LICENSE](LICENSE) file for the full terms.

## What each fix does

**1. ZFW autofill crash**
When the ZFW field was left blank, the code tried to write to a misspelled variable. Fixed the spelling.

**2. "KEY/FUNCTION INOP" crash**
Fourteen error messages used an undefined variable name. Each would crash when shown. They now use the correct FMS module id.

**3. Dead IRS code**
Removed writes to `irsSystem` (never defined) and `B777DR_fmc_notifications` (does not exist). The real IRS position data (`initIRSLat` / `initIRSLon`) is still saved.

**4. ILS entry crash**
`findILS` has no implementation in this build. Entering an ILS ident now shows "INVALID ENTRY" instead of crashing.

**5. Undefined radio datarefs**
VOR/CRS/ADF entries used dataref names that were never created. They now use the correct `sim/cockpit/radios/...` datarefs.

**6. Missing dataref declarations**
Added the missing nav OBS, ADF, and EFIS weather declarations so the pages that use them no longer read nil.

**7. EFIS WXR `<SEL>`**
The weather line on the EFIS OPTIONS page now shows `<SEL>` when WXR is on (a result of fix #6).

**8. Popup resize typo**
One branch checked a misspelled variable, so it was always false. Bottom-pinned popups now get the right vertical resize offset.

**9. Log spam**
Removed a message that printed on every physics frame.

**10. DEPARTURES page crash**
A stray dataref expression with no comma made the page throw `attempt to call a ... value`. Removing it also stopped every row on the page from being shifted down by one.

**11. EICAS DISPLAY MODES keys**
Two keys were wired to misspelled handlers (`setDisetEicasPagesp`, `ssetEicasPageetDisp`), so they called a `nil` function. Both now use `setEicasPage`.

**12. INIT REF MAINT crash**
`R6` pointed at `setpage "MAINT"`, but the MAINT page is not loaded, so the next frame indexed a `nil` page. The binding is removed; the label stays and the key is now inert.

**13. Checklist text typos**
`DECENT` -> `DESCENT`, `breifing` -> `briefing`, `EMER EOPT` -> `EMER EQPT`, `perfrom` -> `perform`.

**14. EFB power button**
An outer `> 1` guard made the "turn on" branch unreachable, so the EFB could be switched off but never back on. Power now toggles on from page 0.

**15. EFB BACK button**
The button indexed `pages[page]` without checking that the page exists, which could nil-index in the off/AviTab states. It now guards `pages[B777DR_efb_page]`.

**16. EFB `setDref` dead write**
It assigned a local variable and never wrote the dataref. It now calls the dataref wrapper's `__set`.

**17. FMS notification loop**
A `return` inside the per-CDU loop aborted the whole function, so remaining CDU messages were not scanned and the EICAS FMC flags were not reset. Changed to `break`.

**18. `toDMS` 0-degree hemisphere**
A coordinate of exactly 0 was formatted as S/W. `value > 0` is now `value >= 0`, so 0 is N/E.

**19. Missing-command error message**
The error used the undefined global `name`, producing a nil-concatenation error instead of the intended message. It now uses `tostring(self.name)`.

**20. `validate()` center CDU**
The center CDU checked the right CDU's "not in database" backend flag. L/R are now mapped explicitly and the center CDU is skipped.

**21. `utils.split` / `utils.pad`**
`split` treated the delimiter as a Lua pattern; it now escapes it. `pad` errored on strings longer than the target width; it now truncates and clamps instead.

**22. `calc_stab_trim` guards**
`calc_stab_trim` is never defined but was called unguarded from live `setdata` code. The calls are now guarded so a future CG-MAC binding cannot crash.

**23. Comment typo**
`independant` -> `independent` in the simconfig comment.

**24. `toDMS` coordinate formatting**
The old code turned leftovers into seconds and then printed only the first digit of the seconds, which is not the same as tenths of a minute, and it could produce `60` without carrying into degrees. It now computes tenths of a minute directly and carries 60 minutes into the next degree. `prefix` is also local instead of leaking globally.

**25. Debug print in `setDref`**
`print(fmsO.id)` ran on every value entry. Removed.

**26. EEC demand pump lookup**
The EEC read `Strato/777/hydraulics/pump/demand/state[0]` and `[1]` as property names. The dataref is a 1-based array, so both reads returned nothing and the EEC thought the pumps were always off. It now uses `globalPropertyiae(..., 1)` and `(..., 2)`, matching the rest of the code.

**27. SASL dataref type mismatches**
Ten places declared a property with the wrong type: float array reads of integer arrays (hydraulic pressure and pump failures), a `globalPropertyi` read of a float (`autobrake_pos`), and a float-array read of an integer array (`windows_tgt`). Corrected the accessors so the systems read the values they actually create.

**28. Flap/slat secondary-mode inhibit**
The "both engines below 50% N2" check read engine 1 twice instead of engines 1 and 2. It now compares both engines, so the secondary flap/slat mode engages correctly.

**29. Hydraulic temperature update rate**
The update gate was inverted (`>=` instead of `<=`), so temperatures were recomputed every physics frame instead of every 0.5 s, heating and cooling far too fast. Corrected.

**30. Brake accumulator load**
The load total called `get()` on plain numeric brake targets, which does not return a usable value. It now sums the numbers directly.

**31. Nose gear retraction speed**
The nose gear stepping formula used the main gear actuator pressure. It now uses the nose gear's own actuator pressure.

**32. Main-wheel steering lock**
The lock condition compared the right steering command to itself. It now checks that both the left and right commands are centred.

**33. Eagle-claw target angles**
The left and right target values were swapped relative to every other use of `target[1]`/`target[2]`. Corrected the mapping so left maps to left and right to right.

**34. Brake temperature divide-by-zero**
At zero airspeed the heat formula divided by `tas`, producing NaN temperatures while parked. It is now guarded.

**35. Trim-speed PID applied twice**
In the normal (non-override) pitch path the trim-speed PID output was added to the command twice. It is now applied once.

**36. Average CAS in autopilot pitch**
Four autopilot pitch paths averaged the pilot airspeed with itself. They now average pilot and copilot, as intended.

**37. Pilot heading/track handles**
In the roll logic the pilot heading and track handles were mapped to the copilot datarefs, so the average used the copilot side twice. They now point at the real pilot datarefs.

**38. Average radio altitude**
The FMS data bus averaged the pilot radio altimeter with itself. It now averages pilot and copilot.

**39. Reverser "deployed" detection**
In Lua `0` is truthy, so `get(L) or get(R)` always returned the left value and the right reverser was ignored. Each side is now compared to 1.

**40. Wing and tail airfoils**
Every lifting surface used the generic symmetric NACA 0012 (the nacelle sections used NACA 0009), so the model had no wing camber and the 777 airfoils shipped with the aircraft were never referenced. The supplied root/mid1/mid2/tip, horizontal-tail and vertical-tail airfoils are now assigned to the matching sections.

**41. Empty weight**
The aircraft data used the 777-300 empty weight (353,600 lb). It now uses the 777-300ER operating empty weight (370,000 lb).

**42. EGT limits in the wrong units**
The aircraft is configured for Celsius EGT, but the green/red limits held Fahrenheit numbers (1750/1790). They are now 954.4 °C and 976.7 °C.

**43. CDU/README unlock code removed**
The flight instruments and both CDUs used to stay dead until the hidden README page was given the code "BOEING", and on Windows a nag pop-up was spawned while locked. The unlock gate, the code-entry handler, the `mshta` pop-up, and the cockpit "READ THE README" overlay and texture are all removed. The CDU now boots straight to the normal IDENT page like a regular 777.

**44. Autothrottle flight-director interlock**
The test named `flt_dir_off` compared both flight directors to 1 (on), so the autothrottle treated the flight directors as off whenever they were on. It now requires both switches to be 0, correcting SPD-mode engagement and release.

**45. Flap movement rate**
The flap animation picked a travel time from the current detent instead of the segment being travelled, then applied frame scaling twice. Some segments crawled and full travel took almost a minute. Each segment now uses its own degrees-per-second rate; secondary and alternate modes stay at one-third speed, and full travel takes about 20 seconds.

**46. Left engine would not start**
The EEC wrote 30 % to `sim/flightmodel/engine/ENGN_N2_[0]` on every physics frame. The left engine was pinned at 30 % N2, could not spool on the starter, and never reached the ignition release point. The override is removed.

**47. Ignition selector stayed latched**
The shutdown branch called `sim/starters/shut_down_1` twice and never issued `igniter_contin_off`, so the ignition selector remained engaged after start. It now stops the starter and releases the igniters for both engines.

**48. Battery discharge with the aircraft powered**
The ACF mapped only the right generator and the APU generator onto the main buses, leaving battery 1 on a bus with no source. The buses are now always tied (`acf/_buses_always_tied 1`), matching the 777 automatic bus-tie behaviour.

**49. Dead line-select keys and unwired CDU function keys**
`hasChild()` only looked inside the legacy Sparky744 `values` wrapper, which the 777 page tables do not use, so every line-select key returned false and the entry fell through to the scratchpad. It now accepts both table styles. The CDU command names used by the 3D object (`func_key/initref`, `rte`, `menu`, `deparr`, `nextpage`, `prevpage`, `key/delete`) also had no handler and are now bound.

## Added: CDU PROGRESS, FIX and LEGS pages

These are CDU-only pages driven by the data the aircraft actually publishes. No route legs exist in the FMC backend, so nothing is drawn on the ND and LNAV/roll modes are unchanged.

**PROGRESS**

- `1/2` - `TO`, `NEXT`, `DEST`, `SEL SPD`, great-circle `DTG` and zulu `ETA` to destination, `FUEL REMAINING`.
- `2/2` - head or tailwind component, wind, TAS, SAT and fuel used.
- Reachable with the CDU **PROG** function key; footer links to `INDEX` and `RTE 1`.

**FIX**

- Type an airport or navaid ident on `L1`; the aircraft prefers an airport when the ident is shared.
- Shows magnetic bearing, distance and the fix position in degrees/minutes from the present position.
- Pressing `L1` with an empty scratchpad recalls the stored fix. `ERASE>` on `R6` clears it.
- Invalid idents show `INVALID ENTRY`; valid idents missing from the navigation data show `NOT IN DATABASE`.

**LEGS**

- Read-only summary of the entered origin and destination, with a placeholder leg between them.
- Shows `ROUTE NOT ENTERED` until RTE 1 has both ends.

## Added: weather radar control page

The 777 ND is X-Plane's own EFIS map instrument (`EFIS_map_s_HM ND` in `777.acf`), so X-Plane 12.3+ draws weather radar returns on it directly. The aircraft already had radar installed in PlaneMaker and a working WXR button, but nothing ever selected a radar mode, so on a cold & dark start the ND stayed blank.

The panel itself is not modelled in 3D, so the full control set lives on a new CDU page.

**Where:** `INDEX` -> `EFIS OPTIONS` -> `RADAR` (left key 6), or `EFIS OPTIONS` bottom-left `<RADAR`.

| Key | Action |
|-----|--------|
| L1 / R1 | Radar mode: OFF / TEST / WX / WX+T / MAP / TURB |
| L2 / R2 | Gain down / up (shows `CAL` in the calibrated 0.95-1.05 band) |
| L3 / R3 | Antenna tilt down / up (-15 to +15 degrees) |
| L4 / R4 | STAB / GCS toggle |
| L5 / R5 | PWS toggle / multi-scan mode (OFF/AUTO/PATH/ALL/ELEV) |
| L6 / R6 | Auto-tilt toggle / back to EFIS OPTIONS |

Left and right CDUs control the captain and first officer radars separately. Selecting any mode other than `OFF` also switches that side's ND radar display on (the title shows `ND:ON`). The EFIS **WXR** switch / EFIS OPTIONS `WXR` line still turns the display off and on by itself.

**Requires:** X-Plane 12.3 or newer. On older versions the page appears but the controls do nothing.

## Flight-model and systems notes

The airfoil, empty-weight and EGT corrections are clear data errors. The v1.0.2 wing segment geometry and airfoils are included in this build. v1.0.5 also applies the supplied ACF refresh: outer wing segments use the tip airfoil, engine nacelles moved to the corrected station, main-gear damping and eagle-claw angles were retuned, custom gear damping is enabled, and inertia, Vne (330 kt), maximum weight and control-deflection schedules were updated. Other flight-model values
(control-surface travel and the FBW thrust normalisation) were left as authored because they
are tuning values with no single correct figure. The fuel system was verified: three tanks
(left/centre/right) with a total capacity of 320,773 lb, matching the real 777-300ER maximum
fuel load.

In-sim checks still needed:

1. The aircraft trims, rotates and cruises sensibly with the new wing and tail airfoils (watch stall speed and cruise AoA).
2. Weight & Balance reports about 370,000 lb empty and 320,770 lb of fuel at full load.
3. The EGT amber/red arcs start near 954/977 °C rather than 1750/1790.
4. A cold & dark engine start completes on both engines and the ignition selector releases at idle.
5. The battery does not discharge with the aircraft powered and the generators online.
6. The MCP heading and vertical mode buttons latch, extinguish and hand over correctly.
7. The CDU PROGRESS, FIX, LEGS and existing RTE 1 / PERF INIT line-select keys accept entries.

## Known gaps left alone

These are dormant code paths or features that were never implemented, so nothing was invented:

- `calc_stab_trim` (CG-MAC entry) - no implementation exists; calls are now guarded.
- `packL` / `packR` / `trimL` / `trimR` and `wai` / `eai_l` / `eai_r` - dead handlers that are never called.
- `acarsSystem` and `posreport.lua` - dormant; their `dofile`s are commented out.
- The FMC route/LEGS route editing, VNAV, LNAV, HOLD and ATC pages - upstream features that were never implemented. Those keys still show KEY/FUNCTION INOP; this is not a one-line defect.
- The FMC backend publishes no route-leg, progress or wind data, so the new LEGS page is read-only and no route is drawn on the ND.
- The center-CDU `idNum` ternary is unchanged: the backing arrays only contain L/R entries, so returning a third index would crash.
