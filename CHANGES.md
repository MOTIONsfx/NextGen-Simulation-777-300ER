# Changes Made

A record of the fixes and improvements made to this copy of the **Stratosphere Studios 777-300ER**.

> **Aircraft by Stratosphere Studios**
> Original project: https://github.com/Stratosphere-Studios/777-300ER
>
> All credit for the aircraft, modelling, textures, systems and original code belongs to
> Stratosphere Studios and their contributors. This repository only contains independent
> bug fixes and one small added feature.

Summary: **49 bug fixes and 2 new feature sets** (weather radar control page, CDU PROGRESS/FIX/LEGS pages). Lua source and aircraft flight-model data - no textures or models were modified.

---

## Version 1.0.5

1. Fixed the left engine never starting. The EEC forced `sim/flightmodel/engine/ENGN_N2_[0]` to 30 % every physics frame; the override is removed.
2. Released the ignition selector after start. The shutdown branch called `shut_down_1` twice and never issued `igniter_contin_off`; it now stops the starter and releases the igniters on both engines.
3. Fixed the battery discharging with the aircraft powered. Only the right and APU generators were tied to the main buses, leaving battery 1 without a source. `acf/_buses_always_tied` is now `1`, matching the 777 automatic bus tie.
4. Fixed the MCP HDG HOLD / HDG SEL buttons (toggle on press, mutual exclusion) and made ALT HOLD, V/S and FLCH clear each other.
5. Fixed every CDU line-select key. `hasChild()` only understood the legacy Sparky744 `values` wrapper, so all LSK presses fell through to the scratchpad.
6. Bound the 3D CDU function keys that had no handler (`func_key/initref`, `rte`, `menu`, `deparr`, `nextpage`, `prevpage`, `key/delete`).

### Added in v1.0.5

- **PROGRESS** `1/2` and `2/2`: route ends, selected speed, great-circle DTG, zulu ETA, fuel remaining and used, wind and temperature.
- **FIX**: airport/navaid ident entry, magnetic bearing, distance and position from the present position.
- **LEGS**: read-only origin/destination summary, or `ROUTE NOT ENTERED`. No ND route drawing.

### Flight model in v1.0.5

The supplied ACF refresh is included: outer wing segments use the tip airfoil, engine nacelles are at the corrected station, main-gear damping and eagle-claw angles are retuned, custom gear damping is enabled, and inertia, Vne (330 kt), maximum weight and control-deflection schedules are updated. The v1.0.2 wing and tail airfoil correction is carried over.

---

## 1. Bug fixes

1. Fixed a typo (`sfmsModules` -> `fmsModules`) that caused a crash when the ZFW field was left blank.
2. Replaced an undefined variable with the correct FMS module id on 14 "KEY/FUNCTION INOP" paths (they used to crash).
3. Removed writes to two things that never existed (`irsSystem` and a phantom FMC notification slot).
4. Guarded the never-defined `findILS` so entering an ILS ident shows "INVALID ENTRY" instead of crashing.
5. Replaced undefined radio datarefs with the real nav/ADF datarefs.
6. Declared six datarefs that the FMS used but never created (nav OBS, ADF frequencies, EFIS weather).
7. The EFIS OPTIONS weather line now shows `<SEL>` correctly (a result of the fix above).
8. Fixed a typo in the popup code (`propportionalOption` -> `proportionalOption`) so bottom-pinned popups resize correctly.
9. Removed a developer `print` that fired every physics frame.
10. Removed a stray line on the DEPARTURES page that threw an error and shifted every row down by one.
11. Fixed two misspelled EICAS DISPLAY MODES handlers so L5/R1 no longer call a `nil` function.
12. Removed the INIT REF `R6` binding to the MAINT page, which was never loaded and crashed the next frame.
13. Fixed checklist text typos (`DECENT`, `breifing`, `EMER EOPT`, `perfrom`).
14. Fixed the EFB power button so the unit can be powered back on from page 0.
15. Guarded the EFB BACK button against a missing page.
16. Fixed the EFB `setDref` so it actually writes the dataref.
17. Changed a `return` to `break` in the FMS notification loop so every CDU is scanned.
18. Fixed `toDMS` treating 0 degrees as S/W instead of N/E.
19. Fixed the missing-command error message using an undefined global.
20. Fixed `validate()` checking the wrong CDU flag for the center CDU.
21. Hardened `utils.split` (delimiter treated as a pattern) and `utils.pad` (negative repeat on long strings).
22. Guarded the never-defined `calc_stab_trim` calls.
23. Fixed a comment typo (`independant` -> `independent`).
24. Rewrote `toDMS` to format true tenths of a minute and carry 60 minutes into the next degree.
25. Removed a per-call debug `print` from the FMS scratchpad entry.
26. Fixed the EEC reading the demand hydraulic pumps with invalid `state[0]`/`state[1]` names.
27. Corrected 10 SASL dataref type mismatches (float array reads of int arrays, an int read of a float, and similar).
28. Fixed the flap and slat secondary-mode inhibit checking engine 1 N2 twice instead of both engines.
29. Fixed the hydraulic temperature update running every frame instead of every half second.
30. Fixed the brake accumulator load calling `get()` on plain numbers.
31. Fixed the nose gear retraction speed reading the main gear actuator pressure.
32. Fixed the main-wheel steering lock check reading the right steering command twice.
33. Corrected a left/right swap in the eagle-claw target angles.
34. Guarded brake-temperature math against a divide-by-zero at a standstill (NaN temperatures).
35. Fixed the trim-speed PID output being applied twice in normal mode.
36. Fixed the average CAS using the pilot side twice in four autopilot pitch calculations.
37. Fixed the pilot heading/track handles pointing at the copilot datarefs in roll logic.
38. Fixed the average radio altitude using the pilot side twice.
39. Fixed the reverser "deployed" test treating the first (0/1) value as a boolean (`0` is truthy in Lua), so only the left reverser counted.
40. Assigned the supplied 777 airfoils to the matching wing, horizontal-tail and vertical-tail sections; the model was using the generic symmetric NACA 0012 (and NACA 0009 on the nacelle sections) instead.
41. Corrected the empty weight from the 777-300 value of 353,600 lb to the 777-300ER operating empty weight of 370,000 lb.
42. Converted the EGT green/red limits from Fahrenheit numbers (1750/1790) to Celsius (954.4/976.7 °C) to match the Celsius EGT configuration.
43. Removed the CDU/README unlock code. The flight instruments and both CDUs used to stay dead until the hidden README page was given the code "BOEING", and on Windows a nag pop-up was spawned while locked. The gate, the code-entry handler, the `mshta` pop-up, and the cockpit "READ THE README" overlay and texture are all removed. The CDU now boots straight to the normal IDENT page like a regular 777.
44. Fixed the autothrottle flight-director interlock being inverted. The test called `flt_dir_off` compared both flight directors to 1 (on), so the autothrottle saw the flight directors as off whenever they were on. It now requires both switches to be 0, which corrects SPD-mode engagement and release.
45. Fixed flap movement. The animation chose a travel time from the current detent rather than the segment being moved through, then applied frame scaling twice. Movement was very slow and changed speed between detents. Each segment now uses its own degrees-per-second rate, secondary and alternate modes remain one-third speed, and full flap travel takes about 20 seconds.

### Systems notes

The flight-director and flap fixes address the two confirmed coding defects behind the
reported autothrottle and flap behaviour. The remaining FMC limitation is upstream: route
LEGS, VNAV, LNAV, PROGRESS, FIX, HOLD and ATC pages are not implemented, so those keys
intentionally show KEY/FUNCTION INOP. Implementing them would be a new feature, not a bug fix.

### Flight-model notes

The three items above are clear data errors. Other flight-model values (control-surface travel
and the FBW thrust normalisation) were left as authored because they are tuning values and
need an in-sim check. The fuel system was verified: three tanks (left/centre/right) with a
total capacity of 320,773 lb, which matches the real 777-300ER maximum fuel load.

---

## 2. Weather radar control page

**Why:** The 777 ND is X-Plane's built-in EFIS map instrument, so X-Plane 12.3+ draws the
weather radar itself. The aircraft had radar installed in PlaneMaker and a working WXR
button, but nothing ever selected a radar mode, so the ND stayed blank on a cold & dark
start. The 3D cockpit has no weather-radar panel geometry, so the controls live on a CDU page.

### How to use

`INDEX` -> `EFIS OPTIONS` -> bottom-left **`<RADAR`** (or left key 6).
Return with right key 6 (**`EFIS>`**).

```
 1 |  WEATHER RADAR    ND:ON|
 3 |MODE <WX+T>        MODE>|
 5 |GAIN <CAL>        GAIN +|
 7 |TILT <+2.5>       TILT +|
 9 |STAB <ON>      GCS <OFF>|
11 |PWS <OFF>     SCAN <OFF>|
13 |AUTO TILT <ON>     EFIS>|
```

| Key | Action |
|-----|--------|
| L1 / R1 | Radar mode: OFF / TEST / WX / WX+T / MAP / TURB |
| L2 / R2 | Gain down / up (shows `CAL` at 0.95-1.05) |
| L3 / R3 | Antenna tilt down / up |
| L4 / R4 | STAB / GCS toggle |
| L5 / R5 | PWS toggle / multi-scan mode |
| L6 / R6 | Auto-tilt toggle / back to EFIS OPTIONS |

Left CDU controls the captain radar, right CDU the first officer radar. Selecting any
mode other than `OFF` also switches that side's ND display on, so a cold & dark start
needs one selection.

### Requirements

- X-Plane **12.3 or newer** (older versions show the page but the controls do nothing).
- PlaneMaker: `Standard` -> `Viewpoint` -> `General` -> `Map Panel` = `X-Plane`
  for both pilot and copilot.
- Precipitation must be present for returns to appear.

---

## Verification

- All **114 Lua files** parse cleanly with `luaparser`.
- The weather radar page was exercised under a real Lua interpreter with stubs:
  - every render is 13 lines x 24 characters;
  - all 12 key actions issue the correct X-Plane commands for both sides;
  - mode and multi-scan wrap in both directions;
  - selecting a live mode turns the ND display on, selecting `OFF` leaves it alone;
  - the page degrades safely when the 12.3 datarefs do not exist.

## Still to check in-sim

X-Plane cannot be launched here, so these remain to be verified on a real install:

1. Cold & dark -> CDU `INDEX` -> `EFIS OPTIONS` -> `RADAR`.
2. Cycle `MODE` to `WX+T`; the ND should show the radar sweep (`ND:ON`).
3. Load weather with precipitation; clear air correctly shows nothing.
4. Confirm the EFIS `WXR` button still turns the display off and on.
5. Load the aircraft and check that it trims, rotates and cruises sensibly with the new wing and tail airfoils (stall speed and cruise AoA are the main things to watch).
6. Check that Weight & Balance reports about 370,000 lb empty and 320,770 lb of fuel at full load.
7. Move the flap handle through UP, 1, 5, 15, 20, 25 and 30. Full travel should take about 20 seconds and the rate should slow noticeably on the 5-to-15 segment.
8. With the autopilot off, switch both flight directors on and engage SPD mode; the autothrottle should hold the MCP speed. Switching both flight directors off should release the mode.
9. Check that the EGT amber/red arcs start near 954/977 °C rather than 1750/1790.

---

## Not changed (intentionally)

Known gaps left alone because they are dormant code or features that were never
implemented: `calc_stab_trim`, `packL`/`packR`/`trimL`/`trimR`, `wai`/`eai_l`/`eai_r`,
`acarsSystem` and `posreport.lua`, plus the unimplemented FMC route/LEGS, VNAV, LNAV,
PROGRESS, FIX, HOLD and ATC pages. See `BUGFIXES.md` for details.
