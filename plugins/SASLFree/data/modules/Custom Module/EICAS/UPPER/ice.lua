-- FCOM 3.10.2 and 3.30.1. The displayed state follows the valves.
local ice={}
for _,k in ipairs({"engine_caution","wing_advisory","hot_advisory","wing_fault","pitot_demand"}) do
    ice[k]=globalPropertyf("Strato/777/air/ice/"..k)
end
for _,k in ipairs({"detector_bad","eai_leak","eai_loss","eai_disagree","pitot_heat","window_inop"}) do
    ice[k]=globalPropertyfa("Strato/777/air/ice/"..k)
end
ice.eng=globalPropertyfa("Strato/777/air/engine_anti_ice_valves_status")
ice.wing=globalPropertyfa("Strato/777/air/wing_anti_ice_valves_status")

local sides={"L","R"}
local windows={"L SIDE","L FWD","R FWD","R SIDE"}
local pitots={"L","C","R"}
local function grouped(messages,keys,failed,title,group,threshold)
    local count=0
    for j=1,#keys do if failed(j) then count=count+1 end end
    if count>=threshold then table.insert(messages,group)
    elseif count>0 then
        for j,k in ipairs(keys) do if failed(j) then table.insert(messages,title..k) end end
    end
end

function IceMessages(messages,caution)
    local function add(s) table.insert(messages,s) end
    if caution then
        for j,side in ipairs(sides) do
            if get(ice.eai_leak,j)==1 then add("ANTI-ICE LEAK ENG "..side) end
        end
        if get(ice.engine_caution)==1 then add("ICING ENG") end
        return
    end
    for j,side in ipairs(sides) do
        if get(ice.eai_loss,j)==1 then add("ANTI-ICE LOSS ENG "..side)
        elseif get(ice.eai_disagree,j)==1 then add("ANTI-ICE ENG "..side) end
    end
    if get(ice.hot_advisory)==1 then add("ANTI-ICE ON") end
    if get(ice.wing_fault)==1 then add("ANTI-ICE WING") end
    if get(ice.wing_advisory)==1 then add("ICING WING") end
    if get(ice.detector_bad,1)==1 and get(ice.detector_bad,2)==1 then add("ICE DETECTORS") end
    if get(ice.pitot_demand)>0 then
        grouped(messages,pitots,function(j) return get(ice.pitot_heat,j)==0 end,
            "HEAT PITOT ","HEAT PITOT L+C+R",3)
    end
    grouped(messages,windows,function(j) return get(ice.window_inop,j)==1 end,
        "WINDOW HEAT ","WINDOW HEAT",2)
end

function IceAdvisory(s)
    return (s:match("^ANTI%-ICE ") and not s:match("^ANTI%-ICE LEAK ")) or s=="ICING WING"
        or s=="ICE DETECTORS" or s:match("^HEAT PITOT ") or s:match("^WINDOW HEAT")
end

-- Refresh on exchanges of equal-length lists. An advisory alone must
-- never illuminate the master caution or cancel a crew acknowledgement.
local last,prior=nil,{}
function IceChanged()
    local current,active,new={},{},false
    IceMessages(current,true)
    for _,s in ipairs(current) do
        if not prior[s] then new=true end
        active[s]=true
    end
    IceMessages(current,false)
    local state=table.concat(current,"|")
    local changed=state~=last
    last,prior=state,active
    return changed,new
end

function DrawIce()
    for j=1,2 do
        if get(ice.eng,j)==2 then
            drawText(font,j==1 and 114 or 483,1148,"EAI",37,false,false,TEXT_ALIGN_CENTER,CL_GREEN)
        end
        if get(ice.wing,j)==2 then
            drawText(font,j==1 and 55 or 664,934,"WAI",37,false,false,TEXT_ALIGN_CENTER,CL_GREEN)
        end
    end
end
