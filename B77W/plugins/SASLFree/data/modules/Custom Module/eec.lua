--[[
*****************************************************************************************
* Script Name: eec
* Author Name: discord/bruh4096#4512(Tim G.)
* Script Description: Code for, guess what, eec!
*****************************************************************************************
--]]

include("misc_tools.lua")

--Getting handles to sim datarefs

--Engines
engn_1_throttle_act = globalProperty("sim/flightmodel/engine/ENGN_thro_use[0]")
engn_2_throttle_act = globalProperty("sim/flightmodel/engine/ENGN_thro_use[1]")
engn_1_throttle = globalProperty("sim/flightmodel/engine/ENGN_thro[0]")
engn_2_throttle = globalProperty("sim/flightmodel/engine/ENGN_thro[1]")
L_reverser_deployed = globalPropertyiae("sim/cockpit2/annunciators/reverser_on", 1)
R_reverser_deployed = globalPropertyiae("sim/cockpit2/annunciators/reverser_on", 2)
engn_n1 = globalPropertyfa("sim/flightmodel/engine/ENGN_N1_")
engn_n2 = globalPropertyfa("sim/flightmodel/engine/ENGN_N2_")
--Flight controls
flaps = globalPropertyfae("sim/flightmodel2/wing/flap1_deg", 1)
--Operation
f_time = globalPropertyf("sim/operation/misc/frame_rate_period")
on_ground = globalPropertyi("sim/flightmodel/failures/onground_any")

--Own datarefs
--Hydraulics
demand_c1 = globalPropertyiae("Strato/777/hydraulics/pump/demand/state", 1)
demand_c2 = globalPropertyiae("Strato/777/hydraulics/pump/demand/state", 2)

n1_errtotal_eng1 = 0
n1_errlast_eng1 = 0

local servo=globalPropertyi("Strato/777/fma/at_servo")
local lever=globalPropertyfa("sim/cockpit2/engine/actuators/throttle_jet_rev_ratio")
local iceIdle=globalPropertyfa("Strato/777/air/ice/approach_idle")
local function drive(i,manual,reverse,output)
    local active=get(servo)
    local commanded=get(manual)
    if (active==3 or active==i) and get(reverse)==0 then commanded=get(lever,i) end
    local idle=get(on_ground)==0 and (get(flaps)>=25 or get(iceIdle,i)==1) and .1 or 0
    local target=idle+commanded*(1-idle-.55*get(reverse))
    set(output,get(output)+(target-get(output))*(1-math.exp(-.4*math.max(0,get(f_time)))))
end
function update()
    drive(1,engn_1_throttle,L_reverser_deployed,engn_1_throttle_act)
    drive(2,engn_2_throttle,R_reverser_deployed,engn_2_throttle_act)
end
