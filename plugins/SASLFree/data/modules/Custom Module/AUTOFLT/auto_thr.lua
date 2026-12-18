-- Autothrottle. FCOM 4.10.24 and 4.20.8-18 describe mode transitions.
include("constants.lua")

local arm = {
    globalPropertyi("Strato/777/mcp/autothr_arm_l"),
    globalPropertyi("Strato/777/mcp/autothr_arm_r")
}
local vnavAT={
    thrust=globalPropertyf("Strato/777/afds/vnav/thrust"),
    target=globalPropertyf("Strato/777/afds/vnav/speed"),
    inhibit=false,held=false,last=0}
local speedRequest = globalPropertyi("Strato/777/mcp/at_spd_request")
local speedActive = globalPropertyi("Strato/777/mcp/spd_hold")
local toga = globalPropertyi("Strato/777/mcp/toga")
local disconnect = globalPropertyi("Strato/777/mcp/at_disc")
local ap = globalPropertyi("Strato/777/afds/engaged")
local fdL = globalPropertyi("Strato/777/mcp/flt_dir_pilot")
local fdR = globalPropertyi("Strato/777/mcp/flt_dir_copilot")
local vertical = globalPropertyi("Strato/777/afds/fma/active_vert_mode")
local capture = globalPropertyi("Strato/777/afds/fma/alt_acq")
local modeOutput = globalPropertyi("Strato/777/afds/fma/at_mode")
local sideOutput = globalPropertyi("Strato/777/fma/at_side")
local boxOutput = globalPropertyi("Strato/777/fma/at_box")
local servoOutput = globalPropertyi("Strato/777/fma/at_servo")
local gaActive = globalPropertyi("Strato/777/autothr/go_around")
local caution = globalPropertyi("Strato/777/autothr/disconnect")

local cmd = globalPropertyfa("sim/cockpit2/engine/actuators/throttle_jet_rev_ratio")
local hardware = globalPropertyfa("sim/cockpit2/engine/actuators/hardware_throttle_ratio")
local reverse = globalPropertyfa("sim/flightmodel2/engines/thrust_reverser_deploy_ratio")
local n1 = globalPropertyfa("sim/flightmodel/engine/ENGN_N1_")
local running = globalPropertyia("sim/flightmodel/engine/ENGN_running")
local n1Bug = globalPropertyfa("sim/cockpit2/engine/actuators/N1_target_bug")
local takeoffN1 = globalPropertyf("Strato/777/engines/to_n1")
local goAroundN1 = globalPropertyf("Strato/777/engines/ga_n1")
local ratingMode = globalPropertyf("Strato/777/engines/rating_mode")
local n1Limit = createGlobalPropertyf("Strato/777/autothr/n1_lim", 95)
local debugCommand = createGlobalPropertyf("Strato/777/autothr_dbg/cmd", 0)
local failed = globalPropertyi("sim/operation/failures/rel_servo_thro")
local ground = globalPropertyi("sim/flightmodel/failures/onground_any")
local flaps = globalPropertyf("sim/cockpit2/controls/flap_handle_request_ratio")
local arrival={
    autoIdle=globalPropertyf("Strato/777/afds/land/idle"),
    autoLanding=globalPropertyf("Strato/777/afds/land/phase"),
    approachGS=globalPropertyf("Strato/777/afds/gs"),
    releasedGS=globalPropertyf("Strato/777/afds/ga_release")
}
local gs = globalPropertyi("sim/cockpit2/autopilot/glideslope_status")
local selectedSpeed = globalPropertyf("sim/cockpit2/autopilot/airspeed_dial_kts")
local mcpAltitude = globalPropertyf("sim/cockpit/autopilot/altitude")
local maxSpeed = globalPropertyi("Strato/777/fctl/vmax")
local stall = globalPropertyi("Strato/777/fctl/vstall")
local maneuver = globalPropertyi("Strato/777/fctl/vmanuever")
local ias = globalPropertyf("sim/cockpit2/gauges/indicators/airspeed_kts_pilot")
local ra = globalPropertyf("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_pilot")
local altitude = globalPropertyf("sim/cockpit2/gauges/indicators/altitude_ft_pilot")
local vsi = globalPropertyf("sim/cockpit2/gauges/indicators/vvi_fpm_pilot")
local period = globalPropertyf("sim/operation/misc/frame_rate_period")

local mode = AT_MODE_OFF
local takeoff, ga, flchHold = false, false, false
local previousDisc, previousFD = false, false
local previousVertical, flchAvailable = VERT_MODE_OFF, false
local fieldAltitude, previousSpeed
local hardwareAtEngagement = {}
local speedTrend, slowTime, boxTime, landingTime = 0, 0, 0, 0
local protectedSpeed = false
local selectionInhibited = false

local function clamp(value, minimum, maximum)
    return math.max(minimum, math.min(maximum, value))
end

local function rating(value)
    return value >= 50 and value <= 115
end

local function servoLimit(side)
    local target = get(n1Bug, side)
    local override = ga and get(goAroundN1) or takeoff and get(takeoffN1)
    if override and rating(override) then target = override end
    if rating(target) then return target end
    return 95
end

function update()
    local dt = clamp(get(period), 0, .25)
    local speed, height, baro = get(ias), get(ra), get(altitude)
    local wow = get(ground) ~= 0
    local flap = get(flaps)
    local descending = get(vsi) < -50
    local verticalMode = get(vertical)
    local inFlch = verticalMode == VERT_MODE_FLC_CLB or verticalMode == VERT_MODE_FLC_DES
    local acquiring = get(capture) == 1
    local fdOn = get(fdL) == 1 or get(fdR) == 1
    local apOn = get(ap) == 1
    local pressToga, pressSpeed = get(toga) == 1, get(speedRequest) == 1
    if pressToga then set(toga, 0) end
    if wow and get(arrival.autoLanding)>=3 then pressToga=false end
    if pressSpeed then set(speedRequest, 0) end
    local discDown = get(disconnect) == 1
    local pressDisc = discDown and not previousDisc
    previousDisc = discDown

    -- With an airborne load there is no recorded takeoff runway altitude.
    -- Use radio height for that load until the next ground contact.
    if wow and speed < 100 then fieldAltitude = baro end
    local departureHeight = fieldAltitude and baro - fieldAltitude or height
    if height < 2 and (descending or wow) then
        landingTime = landingTime + dt
    elseif height > 5 then
        landingTime = 0
    end

    if dt > 0 and previousSpeed then
        local acceleration = (speed - previousSpeed) / dt
        speedTrend = speedTrend + (acceleration - speedTrend) * (1 - math.exp(-dt / 1.5))
    end
    previousSpeed = speed

    local eligible, atIdle, moved, reversing = 0, true, false, false
    local enabled = {}
    local servoFailed = get(failed) == 6
    for side = 1, 2 do
        local lever = get(cmd, side)
        local input = get(hardware, side)
        local armed = get(arm[side]) == 1
        enabled[side] = armed and get(running, side) == 1 and not servoFailed
        if enabled[side] then
            eligible = eligible + side
            atIdle = atIdle and lever <= .005
            local origin = hardwareAtEngagement[side]
            moved = moved or origin ~= nil and math.abs(input - origin) > .035
        end
        reversing = reversing or lever < -.01 or get(reverse, side) > .01
    end

    if wow or departureHeight >= 400 then selectionInhibited = false end
    if wow and not takeoff and speed >= 50 then selectionInhibited = true end
    if not wow and takeoff and height > 1500 then takeoff = false end

    local approach = not wow and not takeoff and flap >= .5
    local speedMin = get(stall)
    local selectionAllowed = not selectionInhibited and (not wow or speed < 50)
    local canEngageFlch = inFlch and not wow and not acquiring and selectionAllowed
        and (not takeoff or departureHeight >= 400)
    local newFlch = canEngageFlch and (not flchAvailable or verticalMode ~= previousVertical)
    local protection = mode == AT_MODE_OFF and not wow and not inFlch
        and not takeoff and not ga and speedMin > 0 and speed > 0 and speed <= speedMin + 5
        and (approach and height > 100 or not approach and departureHeight >= 400)
    local belowRating = false
    for side = 1, 2 do
        belowRating = belowRating or enabled[side] and get(n1, side) < servoLimit(side) - 1
    end
    slowTime = protection and belowRating and slowTime + dt or 0

    local vcmd=verticalMode>=8 and verticalMode<=10 and get(vnavAT.thrust) or 0
    if vcmd==0 then vnavAT.inhibit=false end
    if vcmd~=vnavAT.last then vnavAT.held=false end
    if pressDisc and vcmd>0 then vnavAT.inhibit=true end
    local previousMode = mode
    local landingOverride = mode == AT_MODE_RETARD and moved
    if (pressDisc and not (protectedSpeed and speed <= speedMin + 5))
        or eligible == 0 or reversing or landingOverride then
        if mode ~= AT_MODE_OFF then
            if not reversing then set(caution, 1) end
        elseif pressDisc then
            set(caution, 0)
        end
        mode = AT_MODE_OFF
        takeoff, ga, flchHold, protectedSpeed = false, false, false, false
        slowTime = 0
    elseif pressToga and wow and not ga and speed < 50 and flap > .01 then
        mode = AT_MODE_THR_REF
        takeoff, ga, flchHold, protectedSpeed = true, false, false, false
        set(caution, 0)
    elseif pressToga and not wow and get(ratingMode) == 1 and not ga
        and (takeoff or selectionAllowed) then
        mode = AT_MODE_THR_REF
        takeoff, flchHold, protectedSpeed = true, false, false
        set(caution, 0)
    elseif pressToga and not wow and selectionAllowed and landingTime < 3
        and (flap > .01 or ga or get(gs) == 2 or get(arrival.approachGS)==2 or get(arrival.releasedGS)==1) and not takeoff then
        mode = ga and AT_MODE_THR_REF or AT_MODE_GA_THR
        ga, takeoff, flchHold, protectedSpeed = true, false, false, false
        set(caution, 0)
    elseif get(arrival.autoIdle)==1 and apOn and (mode==AT_MODE_IAS_HOLD or mode==AT_MODE_RETARD) then
        mode=AT_MODE_RETARD
        protectedSpeed=false
    elseif wow and takeoff and mode == AT_MODE_THR_REF and speed >= 80 then
        mode = AT_MODE_HOLD
    elseif pressSpeed and selectionAllowed and (not wow or takeoff) then
        mode = AT_MODE_IAS_HOLD
        takeoff, ga, flchHold, protectedSpeed = false, false, false, false
        set(caution, 0)
    elseif wow and not takeoff and not ga and mode == AT_MODE_IAS_HOLD then
        mode = AT_MODE_OFF
        ga, flchHold, protectedSpeed = false, false, false
    elseif slowTime >= 1 then
        mode = AT_MODE_IAS_HOLD
        protectedSpeed = true
        set(caution, 0)
    elseif not wow and not apOn and not fdOn and previousFD and mode ~= AT_MODE_OFF
        and (not takeoff or departureHeight >= 400) and mode ~= AT_MODE_RETARD then
        mode = AT_MODE_IAS_HOLD
        takeoff, ga, flchHold = false, false, false
    elseif vcmd>0 and not vnavAT.inhibit and not wow and (not ga or (height>400 and vnavAT.last==0)) then
        takeoff,ga,flchHold,protectedSpeed=false,false,false,false
        if vcmd==1 then mode=AT_MODE_THR_REF
        elseif vcmd==2 then mode=AT_MODE_IAS_HOLD
        elseif vcmd==4 then mode=AT_MODE_FLC_REF
        else
            if vnavAT.last==vcmd and (moved or atIdle) then vnavAT.held=true end
            mode=vnavAT.held and AT_MODE_HOLD or AT_MODE_FLC_RETARD
        end
        if vnavAT.last==0 then set(caution,0) end
    elseif vnavAT.last>0 and vcmd==0 and not newFlch and mode~=AT_MODE_OFF and not ga then
        mode=AT_MODE_IAS_HOLD
    elseif newFlch then
        mode = verticalMode == VERT_MODE_FLC_CLB and AT_MODE_FLC_REF or AT_MODE_FLC_RETARD
        takeoff, ga, flchHold, protectedSpeed = false, false, false, false
        set(caution, 0)
    elseif (mode == AT_MODE_FLC_REF or mode == AT_MODE_FLC_RETARD or flchHold)
        and (acquiring or not inFlch) then
        mode = AT_MODE_IAS_HOLD
        flchHold = false
    elseif (mode == AT_MODE_FLC_REF or mode == AT_MODE_FLC_RETARD)
        and (moved or mode == AT_MODE_FLC_RETARD and atIdle) then
        mode = AT_MODE_HOLD
        flchHold = true
    elseif approach and not apOn and descending and height <= 25 and mode == AT_MODE_IAS_HOLD then
        mode = AT_MODE_RETARD
        protectedSpeed = false
    end

    vnavAT.last=vcmd
    local activeSide = mode ~= AT_MODE_OFF and eligible or 0
    local drive = mode ~= AT_MODE_HOLD and activeSide or 0
    local watchesLevers = mode == AT_MODE_FLC_REF or mode == AT_MODE_FLC_RETARD or mode == AT_MODE_RETARD
    if not watchesLevers or mode ~= previousMode then
        for side = 1, 2 do hardwareAtEngagement[side] = get(hardware, side) end
    end
    local displayMode = mode == AT_MODE_FLC_RETARD and AT_MODE_RETARD or mode
    if displayMode ~= AT_MODE_OFF and (displayMode ~= get(modeOutput) or activeSide ~= get(sideOutput)) then
        boxTime = 10
    else
        boxTime = math.max(0, boxTime - dt)
    end
    set(modeOutput, displayMode)
    set(sideOutput, activeSide)
    set(boxOutput, displayMode ~= AT_MODE_OFF and boxTime > 1e-6 and 1 or 0)
    set(servoOutput, drive)
    set(gaActive, ga and 1 or 0)
    set(speedActive, mode == AT_MODE_IAS_HOLD and 1 or 0)

    local speedTarget = protectedSpeed and math.max(get(maneuver), speedMin + 10, get(selectedSpeed))
        or get(selectedSpeed)
    if vcmd>0 and not vnavAT.inhibit and not protectedSpeed then speedTarget=get(vnavAT.target) end
    if get(maxSpeed) >= 80 then speedTarget = math.min(speedTarget, get(maxSpeed)) end
    local sumLimit, sumStep = 0, 0
    for side = 1, 2 do
        local limit = servoLimit(side)
        sumLimit = sumLimit + limit
        if enabled[side] and drive ~= 0 and dt > 0 then
            local lever = get(cmd, side)
            local n1Error = limit - get(n1, side)
            local rate = .025 * n1Error
            if vcmd==4 and mode==AT_MODE_FLC_REF and not vnavAT.inhibit then
                -- Reduced thrust before path intercept. Trim for the FMC speed
                -- instead of driving to idle for a shallow early descent.
                rate = math.min(.005 * (speedTarget - speed) - .035 * speedTrend, rate)
            elseif mode == AT_MODE_RETARD or mode == AT_MODE_FLC_RETARD then
                rate = -.22
            elseif mode == AT_MODE_IAS_HOLD and speedTarget > 40 then
                rate = math.min(.007 * (speedTarget - speed) - .04 * speedTrend, rate)
            elseif mode == AT_MODE_IAS_HOLD then
                rate = 0
            elseif mode == AT_MODE_FLC_REF then
                local targetVsi = math.max(0, (get(mcpAltitude) - baro) / 2)
                rate = math.min((targetVsi - get(vsi)) * .00018, rate)
            elseif mode == AT_MODE_GA_THR then
                rate = math.min((2000 - get(vsi)) * .00018, rate)
            end
            local step = clamp(rate, -.22, .22) * dt
            set(cmd, clamp(lever + step, 0, 1), side)
            sumStep = sumStep + step
        end
    end
    set(n1Limit, sumLimit / 2)
    set(debugCommand, sumStep)
    previousFD, previousVertical, flchAvailable = fdOn, verticalMode, canEngageFlch
end
