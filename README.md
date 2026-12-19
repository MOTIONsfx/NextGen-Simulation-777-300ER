# NextGen-Simulation-777-300ER

[![Discord](https://img.shields.io/badge/Discord-community%20chat-5865F2?logo=discord&logoColor=white)](https://discord.gg/9SUeY7FBx)
[![License: CC BY-NC-SA 4.0](https://img.shields.io/badge/License-CC%20BY--NC--SA%204.0-lightgrey.svg)](https://creativecommons.org/licenses/by-nc-sa/4.0/)

A community-maintained update of the **Stratosphere Studios Boeing 777-300ER** for **X-Plane 12**.

NextGen Simulations is a group of flight-sim enthusiasts and developers who came together to keep this freeware 777-300ER alive, fix what was broken, and move it steadily toward a more complete and dependable study-level aircraft. The original aircraft, models, textures, systems and code belong to Stratosphere Studios and their contributors. We build on their work with their license and community in mind.

**This is a fan-made community project. It is not affiliated with or endorsed by Stratosphere Studios, Boeing or Laminar Research.**

## Who we are

**NextGen Simulations** is a community development team working on freeware aircraft for X-Plane. Our 777-300ER project started from the Stratosphere Studios source and grew into an ongoing maintenance and improvement effort: fixing defects, restoring features, integrating aircraft systems and sharing releases with the community.

We work in the open through GitHub issues, pull requests and our Discord server, and we welcome bug reports, testing, documentation, liveries and code contributions from anyone who wants to help.

## Our goals

- **Keep the aircraft alive.** Make sure the 777-300ER stays installable, usable and fun on current X-Plane 12 releases.
- **Fix real defects.** Track down broken datarefs, scripting errors, flight-model mistakes and system logic problems instead of papering over them.
- **Make the cockpit feel complete.** Improve the FMC, navigation displays, autoflight, hydraulics, electrical, fuel, air and flight-deck controls.
- **Improve the flight model responsibly.** Correct aircraft data and airfoils where there is a clear source, and leave tuning values alone unless they are justified.
- **Respect the original work.** Preserve Stratosphere Studios' attribution, license and history, and keep everything free and open for the community.
- **Be honest about the state of the project.** Clearly separate what has been tested from what still needs in-sim verification.

## Current state

The v1.1.0 release brings together the work completed so far:

- **Passenger cabin** — restored ceiling, walls and floor, corrected cabin glass textures, repositioned window seats and corrected economy seat upholstery.
- **Engine and nacelle motion** — left and right engines and nacelles now move independently in response to fan speed, startup, reverse thrust, windmilling, turbulence and ground contact.
- **Hydraulics and RAT** — pump outlets, pressure sensors, overheat and failure logic, isolation valves, reserve supply, brake routing and ram air turbine deployment.
- **Electrical power** — generator, APU and external power transfers, bus ties, battery backup, standby power, load shedding and RAT generator supply.
- **Fuel** — pump motors, low-pressure indications, crossfeed valves, imbalance timing and fuel jettison controls.
- **Air, pressurization and ice protection** — bleed sources, packs, zone and cargo heat, outflow valves, cabin pressure warnings, anti-ice, ice detection, probe and window heat and wipers.
- **FMC and navigation displays** — LNAV route editing and sequencing, VNAV climb/cruise/descent pages and constraints, MCP altitude intervention, ND timing and traffic filters, plus CDU PROGRESS, FIX, LEGS and weather radar pages.
- **Autoflight and engines** — localizer and glideslope capture, LAND 2 and LAND 3, flare and rollout, revised autothrottle behavior and improved engine start sequencing.
- **Cockpit controls** — hundreds of switch commands and animations linked across the overhead, glareshield, MCP, main panel and pedestal.
- **Flight model and systems corrections** — corrected wing and tail airfoils, weight and EGT data, flight-model refreshes, realistic landing gear transit, fixed CDU paging and page safety, and many smaller defect fixes.

The FMC, systems and native C++ worker are still under active development. Some checks require a live X-Plane session, and the native systems module currently targets Windows x64. See the release notes and changelog PDF for the exact contents of each release and the remaining verification items.

## Installation

1. Download the latest release from the [Releases page](https://github.com/Next-Generation-simulations/NextGen-Simulation-777-300ER/releases).
2. Remove or rename any previous copy of the aircraft.
3. Place the `NextGen-Simulation-777-300ER` folder in your X-Plane 12 `Aircraft` directory.
4. Keep the `plugins` folder intact. The aircraft's plugins are included and no separate installer is required.
5. Start X-Plane 12, load the aircraft and follow the release notes for any first-flight checks.

Existing liveries continue to work. The original Stratosphere Studios README is preserved as [`AIRCRAFT_README.md`](AIRCRAFT_README.md).

## Requirements

- X-Plane 12.
- Windows x64 for the native systems plugin. Other platforms are currently unverified.
- No payware add-ons are required.

## Roadmap

What we are working on next. This is planned work and may change as development continues.

- **FMC and navigation** — full SID/STAR, airways and route sequencing on the ND; working RTE, LEGS, DEP/ARR, PERF INIT and TAKEOFF REF pages; fuel burn, T/C and T/D predictions.
- **Autopilot, LNAV and VNAV** — smoother autopilot and autothrottle with FMA status and N1 thrust management; LNAV tracking, turn anticipation, Direct-To and holds; VNAV constraints, step climbs and idle descent; ILS, RNAV, LAND 3 autoland, flare and rollout.
- **3D model and visuals** — cockpit mesh and texture cleanup, animated controls and night lighting; cabin details, wing flex and gear compression; better VR clickspots, paintkit alignment and FPS.
- **FMOD sounds** — custom GE90 spool-up, buzzsaw and reverser audio; avionics, packs, switches, flap/gear hydraulics and GPWS callouts; interior/exterior mixing, door acoustics and ground-roll rumble.
- **Electronic Flight Bag (EFB)** — SimBrief import, METAR/TAF weather and weight and balance loading; takeoff/landing performance, ground services and Navigraph charts; settings and engine selection inside the EFB.

## Community

Questions, bug reports, ideas and previews are welcome on our Discord server:

**https://discord.gg/9SUeY7FBx**

Issues and pull requests on GitHub are just as welcome. If you are reporting a bug, please include what you did, what you expected and what happened, plus your X-Plane version and log details if available.

## License

This project is distributed under the **Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International (CC BY-NC-SA 4.0)** license.

You are free to share and adapt the work for non-commercial purposes, as long as you give appropriate credit and distribute any derivative work under the same license. See the [LICENSE](LICENSE) file for the full terms.

## Credits

**Original aircraft — Stratosphere Studios and contributors**

All credit for the original Boeing 777-300ER, its modelling, textures, systems, original code and documentation belongs to Stratosphere Studios and their contributors, including Nathroxer, BRUHegg, remenkemi, Matt726, Ker, zeta976, mSparks43 and the Sparky744 Project, Laminar Research, IASXP, VII (Aleks), Phil Paysse, Potatohead123, Spherrrical, y4nn and kudosi. Their original documentation and credits are preserved in [`AIRCRAFT_README.md`](AIRCRAFT_README.md).

**Community update — NextGen Simulations**

The continued update, defect fixes, systems integration, flight-model corrections, flight-deck improvements, documentation and releases are maintained by NextGen Simulations and its community contributors.

**Third-party components**

SASL, XTLua, XLua and the other bundled libraries remain the property of their respective authors and are distributed under their own licenses. See the files beside each component for details.

Thank you to everyone who tests the aircraft, reports problems, paints liveries, shares feedback and contributes to the project.

## Links

- **Original project:** https://github.com/Stratosphere-Studios/777-300ER
- **This project:** https://github.com/Next-Generation-simulations/NextGen-Simulation-777-300ER
- **Discord community:** https://discord.gg/9SUeY7FBx

---

*For simulator use only. Not for real-world aviation or training.*
