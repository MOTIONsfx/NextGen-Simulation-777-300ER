local root = (arg[1] or ".") .. "/plugins/SASLFree/data/modules/"
local function read(path)
    local file = assert(io.open(path))
    local content = file:read("*a")
    file:close()
    return content
end

local refs={}
local function name(n,i)return n..(i and tostring(i) or "")end
local function set(n,v,i)refs[name(n,i)]=v end
local function get(n,i)return refs[name(n,i)] or 0 end
local function component()
 local e=setmetatable({get=get,set=set,globalPropertyf=name,globalPropertyi=name,globalPropertyfae=name,globalPropertyiae=name,createGlobalPropertyfa=function()end,createGlobalPropertyf=set},{__index=_G})
 e.include=function(file) setfenv(assert(loadfile(root.."Custom Module/"..file)),e)() end
 return e
end
local period = "sim/operation/misc/frame_rate_period"
local ground = "sim/flightmodel/failures/onground_any"
local airspeed = "sim/flightmodel/position/indicated_airspeed"
local vertical = "sim/flightmodel/position/vh_ind"
local gForce = "sim/flightmodel/forces/g_nrml"
local pitch = "sim/flightmodel/position/Q"
local hail = "sim/weather/aircraft/hail_on_aircraft_ratio"
local rain = "sim/weather/aircraft/precipitation_on_aircraft_ratio"
local snow = "sim/weather/aircraft/snow_on_aircraft_ratio"
local n1 = "sim/cockpit2/engine/indicators/N1_percent"
local running = "sim/flightmodel/engine/ENGN_running"
local reverse = "sim/flightmodel2/engines/thrust_reverser_deploy_ratio"
local vib = "Strato/B777/engine/vibration_pos"
local amplitude = "Strato/777/engine/shake_amp"
local turb = "Strato/777/engine/turb_index"

local function newEngine(fps, wow, initialN1)
    for _, ref in ipairs{airspeed, vertical, hail, rain, snow, pitch, "sim/flightmodel/position/groundspeed",
                        "sim/flightmodel/forces/g_side", "sim/flightmodel/position/P"} do
        set(ref, 0)
    end
    set(period, 1/fps)
    set(ground, wow)
    set(gForce, 1.03)
    for side=1,2 do
        set(n1, initialN1, side)
        set(running, initialN1 > 30 and 1 or 0, side)
        set(reverse, 0, side)
        set(vib, 0, side)
        set(amplitude, 0, side)
    end
    local engine = component()
    engine.include("engine_shake.lua")
    return engine
end

local registrations = 0
for _ in read(root.."main.lua"):gmatch("engine_shake%s*%{%s*%}") do registrations=registrations+1 end
assert(registrations==1)
for _, fps in ipairs{12,30,60,120} do
    local function step(engine, frames)
        for _=1,frames do
            engine.update()
            for side=1,2 do
                assert(get(vib,side)>=-1 and get(vib,side)<=1)
                assert(get(amplitude,side)>=0 and get(amplitude,side)<=1)
            end
            assert(get(turb)>=0 and get(turb)<=1.5)
        end
    end

    local engine = newEngine(fps,1,60)
    step(engine,fps)
    assert(get(turb)==0 and math.abs(get(amplitude,1)-.036)<.0001)
    assert(get(amplitude,1)==get(amplitude,2) and get(vib,1)~=get(vib,2))

    engine = newEngine(fps,1,0)
    set(n1,12,1)
    step(engine,fps)
    assert(get(amplitude,1)>.29 and get(amplitude,2)==0)

    engine = newEngine(fps,1,75)
    set(reverse,1,2)
    step(engine,fps)
    assert(get(amplitude,2)>.34 and get(amplitude,1)<.046)
    local oldVib=get(vib,2)
    set(period,0)
    set(reverse,0,2)
    step(engine,1)
    assert(get(vib,2)==oldVib)
    set(period,.51)
    step(engine,1)
    assert(get(vib,2)==oldVib)
    set(period,1/fps)
    step(engine,4*fps)
    assert(get(amplitude,2)<.046)

    engine = newEngine(fps,0,20)
    set(running,1,2)
    set(airspeed,150)
    step(engine,fps)
    assert(get(amplitude,1)>.44 and get(amplitude,2)<.03)

    engine = newEngine(fps,0,75)
    step(engine,fps)
    set(hail,1)
    step(engine,fps)
    assert(get(amplitude,1)>.3 and get(amplitude,2)>.3 and get(turb)==0)

    engine = newEngine(fps,0,75)
    set(vertical,-3)
    step(engine,fps)
    set(ground,1)
    step(engine,math.max(1,math.floor(fps*.16)))
    assert(get(amplitude,1)>.27 and get(amplitude,2)>.27)
    step(engine,4*fps)
    assert(get(amplitude,1)<.047)

    engine = newEngine(fps,0,75)
    step(engine,1)
    set(gForce,1.9)
    set(pitch,5)
    step(engine,math.max(1,math.floor(fps*.2)))
    assert(get(turb)>.65 and get(amplitude,1)>.25 and get(amplitude,2)>.25)
end
print("PASS engine shake instantiation, per-engine output and startup, reverse, windmilling, hail, touchdown, turbulence and pause cases at 12/30/60/120 FPS")
