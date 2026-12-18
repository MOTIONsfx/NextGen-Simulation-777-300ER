--[[
*****************************************************************************************
* Script Name: engine_shake
* Script Description: Engine vibration / wobble. Writes Strato/B777/engine/vibration_pos[]
*                     (-1..1) for the nacelle and detail animations.
*                     Reacts to N1, engine start, reverse thrust, ground roll, touchdown,
*                     a failed (windmilling) engine, TURBULENCE (felt from the aircraft's
*                     own motion, so it works for any source: weather, thermals, wake)
*                     and BAD WEATHER (rain, hail, snow). Tune everything in the block below.
*****************************************************************************************
--]]

---------------------------------------------------------------------------------------
-- TUNING (all amplitudes are 0..1 of the animation range in the OBJ)
---------------------------------------------------------------------------------------
-- steady shake
local BASE_AMP     = 0.06   -- constant light vibration, scaled by N1
local RES_AMP      = 0.30   -- extra shake while the fan passes its critical speed (engine start)
local RES_N1       = 12     -- N1 % where that resonance peaks
local RES_WIDTH    = 4      -- how wide the resonance is (N1 %)
local REV_AMP      = 0.55   -- thrust reverser buffet (reverser deployed and N1 up)
local GROUND_AMP   = 0.10   -- runway roughness at full roll speed
local GROUND_REF   = 80     -- ground speed (m/s) for full roughness
local WINDMILL_AMP = 0.45   -- failed engine still spinning (fan imbalance)
-- turbulence (measured from how much the aircraft is being thrown around)
local TURB_AMP     = 0.70   -- shake at turbulence index 1.0 (index 1.0 is roughly moderate-to-severe)
local TURB_G_GAIN  = 1.6    -- weight of vertical g changes
local TURB_GS_GAIN = 2.0    -- weight of sideways g changes
local TURB_Q_GAIN  = 0.08   -- weight of pitch rate changes (deg/s)
local TURB_P_GAIN  = 0.06   -- weight of roll rate changes (deg/s)
local TURB_ATTACK  = 8.0    -- how fast the turbulence index rises (1/s)
local TURB_RELEASE = 1.2    -- how slowly it falls (1/s)
-- bad weather (needs N1 up; these are the 0..1 precipitation ratios from X-Plane)
local RAIN_AMP     = 0.12   -- heavy rain rumble
local HAIL_AMP     = 0.40   -- hail ingestion / impact
local SNOW_AMP     = 0.10   -- snow
local STORM_BOOST  = 0.35   -- turbulence shake gets up to this much stronger in heavy precipitation
-- touchdown
local TD_AMP       = 0.50   -- touchdown thump
local TD_DECAY     = 2.5    -- 1/s, how fast the thump dies away
-- smoothing and frequencies
local ATTACK       = 6.0    -- how fast steady shake builds (1/s)
local RELEASE      = 2.5    -- how fast it dies away (1/s)
local F_LOW        = 2.0    -- main wobble frequency at idle (Hz)
local F_LOW_N1     = 1.4    -- extra Hz at 100 % N1
local F_HIGH       = 11.0   -- fine vibration frequency at idle (Hz)
local F_HIGH_N1    = 7.0    -- extra Hz at 100 % N1 (keep total under about 20 Hz)

---------------------------------------------------------------------------------------
-- X-Plane datarefs (SASL arrays are 1-based: [1] = engine 1 = X-Plane index 0)
---------------------------------------------------------------------------------------
local f_time    = globalPropertyf("sim/operation/misc/frame_rate_period")
local gnd_speed = globalPropertyf("sim/flightmodel/position/groundspeed")
local ias       = globalPropertyf("sim/flightmodel/position/indicated_airspeed")
local vs_ms     = globalPropertyf("sim/flightmodel/position/vh_ind")
local g_nrml    = globalPropertyf("sim/flightmodel/forces/g_nrml")
local g_side    = globalPropertyf("sim/flightmodel/forces/g_side")
local roll_rate = globalPropertyf("sim/flightmodel/position/P")
local pitch_rate= globalPropertyf("sim/flightmodel/position/Q")
local on_ground = globalPropertyi("sim/flightmodel/failures/onground_any")
local rain      = globalPropertyf("sim/weather/aircraft/precipitation_on_aircraft_ratio")
local hail      = globalPropertyf("sim/weather/aircraft/hail_on_aircraft_ratio")
local snow      = globalPropertyf("sim/weather/aircraft/snow_on_aircraft_ratio")

local n1  = {globalPropertyfae("sim/cockpit2/engine/indicators/N1_percent", 1),
             globalPropertyfae("sim/cockpit2/engine/indicators/N1_percent", 2)}
local rev = {globalPropertyfae("sim/flightmodel2/engines/thrust_reverser_deploy_ratio", 1),
             globalPropertyfae("sim/flightmodel2/engines/thrust_reverser_deploy_ratio", 2)}
local running = {globalPropertyiae("sim/flightmodel/engine/ENGN_running", 1),
                 globalPropertyiae("sim/flightmodel/engine/ENGN_running", 2)}

---------------------------------------------------------------------------------------
-- Output datarefs
---------------------------------------------------------------------------------------
createGlobalPropertyfa("Strato/B777/engine/vibration_pos", {0, 0})   -- used by both engine OBJ files
createGlobalPropertyfa("Strato/777/engine/shake_amp", {0, 0})        -- for tuning only
createGlobalPropertyf("Strato/777/engine/turb_index", 0)             -- for tuning only
local vib = {globalPropertyfae("Strato/B777/engine/vibration_pos", 1),
             globalPropertyfae("Strato/B777/engine/vibration_pos", 2)}
local amp_out = {globalPropertyfae("Strato/777/engine/shake_amp", 1),
                 globalPropertyfae("Strato/777/engine/shake_amp", 2)}
local turb_out = globalPropertyf("Strato/777/engine/turb_index")

---------------------------------------------------------------------------------------
-- State
---------------------------------------------------------------------------------------
local TWO_PI = 2 * math.pi
local a_st     = {0, 0}              -- smoothed steady amplitude
local a_ir     = {0, 0}              -- smoothed irregular (turbulence / weather) amplitude
local phase_l  = {0, 1.7}
local phase_h  = {0.6, 4.1}
local phase_b  = {{0, 0, 0}, {2.1, 0.7, 5.0}}   -- three slow sines make the buffet look random
local freq_mul = {1.0, 1.03}         -- so the two engines never lock in step
local BUF_F    = {1.7, 2.9, 4.6}     -- Hz
local g_lp, gs_lp, q_lp, p_lp
local turb     = 0
local td       = 0
local was_gnd
local last_vs  = 0

local function clamp(x, lo, hi)
    if x < lo then return lo end
    if x > hi then return hi end
    return x
end

local function updateTurbulence(dt)
    -- Measure departures from the slow averages of acceleration and rotation rates.
    local k = clamp(dt / 1.5, 0, 1)
    local g, gs = get(g_nrml), get(g_side)
    local q, p  = get(pitch_rate), get(roll_rate)
    if g_lp == nil then
        g_lp, gs_lp, q_lp, p_lp = g, gs, q, p
    end
    g_lp  = g_lp  + (g  - g_lp)  * k
    gs_lp = gs_lp + (gs - gs_lp) * k
    q_lp  = q_lp  + (q  - q_lp)  * k
    p_lp  = p_lp  + (p  - p_lp)  * k
    local raw = TURB_G_GAIN  * math.abs(g  - g_lp)
              + TURB_GS_GAIN * math.abs(gs - gs_lp)
              + TURB_Q_GAIN  * math.abs(q  - q_lp)
              + TURB_P_GAIN  * math.abs(p  - p_lp)
    raw = clamp(raw, 0, 1.5)
    local trate = (raw > turb) and TURB_ATTACK or TURB_RELEASE
    turb = turb + (raw - turb) * clamp(trate * dt, 0, 1)
    set(turb_out, turb)
end

local function updateTouchdown(dt, gnd)
    if gnd and was_gnd == false then
        td = TD_AMP * clamp(math.abs(last_vs) / 3, 0.3, 1)
    end
    if not gnd then last_vs = get(vs_ms) end
    was_gnd = gnd
    td = td * math.exp(-TD_DECAY * dt)
end

local function updateEngine(i, dt, roll, flying_fast, weatherPower, storm)
    local n = clamp(get(n1[i]), 0, 120)
    local nf = n / 100
    local spun = clamp(nf * 2, 0, 1)      -- engines at idle shake less from outside causes

    -- steady shake sources
    local a_base = BASE_AMP * nf
    local a_res  = RES_AMP * math.exp(-((n - RES_N1) / RES_WIDTH) ^ 2)
    local a_rev  = REV_AMP * clamp(get(rev[i]), 0, 1) * (nf ^ 1.5)
    local a_gnd  = GROUND_AMP * roll * spun
    local a_wind = 0
    if get(running[i]) == 0 and n > 4 and flying_fast then
        a_wind = WINDMILL_AMP * clamp(n / 20, 0, 1)
    end
    local st_target = clamp(math.sqrt(a_base^2 + a_res^2 + a_rev^2 + a_gnd^2 + a_wind^2), 0, 1)

    -- irregular shake sources: turbulence, precipitation, touchdown
    local a_turb = TURB_AMP * clamp(turb, 0, 1.5) * spun * (1 + STORM_BOOST * storm)
    local a_td   = td * clamp(nf * 3, 0, 1)
    local ir_target = clamp(math.sqrt(a_turb^2 + weatherPower * nf^2 + a_td^2), 0, 1)

    if n < 1 then st_target = 0; ir_target = 0 end

    local r1 = (st_target > a_st[i]) and ATTACK or RELEASE
    a_st[i] = a_st[i] + (st_target - a_st[i]) * clamp(r1 * dt, 0, 1)
    local r2 = (ir_target > a_ir[i]) and (ATTACK * 1.5) or RELEASE
    a_ir[i] = a_ir[i] + (ir_target - a_ir[i]) * clamp(r2 * dt, 0, 1)

    local fl = (F_LOW  + F_LOW_N1  * nf) * freq_mul[i]
    local fh = (F_HIGH + F_HIGH_N1 * nf) * freq_mul[i]
    phase_l[i] = (phase_l[i] + TWO_PI * fl * dt) % TWO_PI
    phase_h[i] = (phase_h[i] + TWO_PI * fh * dt) % TWO_PI
    for j = 1, 3 do
        phase_b[i][j] = (phase_b[i][j] + TWO_PI * BUF_F[j] * freq_mul[i] * dt) % TWO_PI
    end
    local buffet = (math.sin(phase_b[i][1]) + 0.8 * math.sin(phase_b[i][2])
                    + 0.6 * math.sin(phase_b[i][3])) / 2.4

    local v = a_st[i] * (0.75 * math.sin(phase_l[i]) + 0.25 * math.sin(phase_h[i]))
            + a_ir[i] * buffet
    set(vib[i], clamp(v, -1, 1))
    set(amp_out[i], clamp(math.sqrt(a_st[i]^2 + a_ir[i]^2), 0, 1))
end

function update()
    local dt = get(f_time)
    if dt <= 0 or dt > 0.5 then return end   -- paused or a big hitch

    updateTurbulence(dt)
    local gnd = get(on_ground) == 1
    updateTouchdown(dt, gnd)

    local pr_rain = clamp(get(rain), 0, 1)
    local pr_hail = clamp(get(hail), 0, 1)
    local pr_snow = clamp(get(snow), 0, 1)
    local storm = math.max(pr_rain, pr_hail, pr_snow)
    local weatherPower = (RAIN_AMP * pr_rain)^2 + (HAIL_AMP * pr_hail)^2 + (SNOW_AMP * pr_snow)^2
    local roll = gnd and clamp(get(gnd_speed) / GROUND_REF, 0, 1) or 0
    local flying_fast = get(ias) > 60

    for i = 1, 2 do
        updateEngine(i, dt, roll, flying_fast, weatherPower, storm)
    end
end
