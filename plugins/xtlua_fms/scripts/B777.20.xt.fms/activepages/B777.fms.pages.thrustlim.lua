fmsPages["THRUSTLIM"]=createPage("THRUSTLIM")
ratingBug=find_dataref("sim/cockpit2/engine/actuators/N1_target_bug")
ratingId=find_dataref("Strato/777/engines/rating_mode")
ratingCruise=find_dataref("Strato/777/engines/lrc_n1")
ratingInTable=find_dataref("Strato/777/engines/rating_in_table")
apuPackEntry=find_dataref("Strato/777/air/apu_entry")
apuPackState=find_dataref("Strato/777/air/apu_state")
apuPackElapsed=find_dataref("Strato/777/air/takeoff_elapsed")
apuPackGround=find_dataref("sim/flightmodel/failures/onground_any")
apuPackN1=find_dataref("sim/cockpit2/electrical/APU_N1_percent")
apuPackOAT=find_dataref("sim/cockpit2/temperature/outside_air_temp_degc")

local function canSelect()
    return apuPackGround==1 and apuPackN1>=95 and apuPackElapsed<0
end
local function reference()
    if apuPackState==1 or apuPackState==2 then return "A-TO" end
    return ({"TO","CLB","CLB","GA"})[ratingId] or "---"
end
function fmsPages_THRUSTLIM(self,pgNo,fmsID)
    local value=ratingInTable==1 and string.format("%.1f%%",ratingBug[0]) or "---"
    local oat=type(apuPackOAT)=="number" and string.format("%dC",math.floor(apuPackOAT+.5)) or "---"
    local entry=apuPackState==2 and "APU" or apuPackState==1 and "" or "---"
    local row=string.format("%-8s%-7s%9s",entry,oat,value)
    local lrc=ratingCruise>0 and string.format(" LRC TARGET %11.1f%%",ratingCruise) or ""
    return {"       THRUST LIM       ","",row,"","<TO","","","",lrc,"","","","<INDEX          TAKEOFF>"}
end
fmsPages["THRUSTLIM"].getPage=fmsPages_THRUSTLIM
fmsPages["THRUSTLIM"].getSmallPage=function()
    local header=string.format("%-8s%-6s%10s",canSelect() and "SEL-APU" or "SEL","OAT",reference().." N1")
    return {"",header,apuPackState==1 and "APU" or "","","","","","","","","","------------------------",""}
end
fmsPages["THRUSTLIM"].getNumPages=function() return 1 end

-- The air controller decides whether the requested configuration is
-- available. Both CDU pages read its accepted state, never a local flag.
local function clearSelectedSpeeds(fmsO)
    local data=fmsModules.data
    local hadSpeeds=false
    for _,id in ipairs({"v1","vr","v2"}) do
        if tonumber(data[id]) then hadSpeeds=true end
        data[id]="***"
    end
    local function valid(v) return type(v)=="number" and v>=100 and v<=200 end
    if valid(B777DR_airspeed_V1) then B777DR_airspeed_V1=999 hadSpeeds=true end
    if valid(B777DR_airspeed_Vr) then B777DR_airspeed_Vr=999 hadSpeeds=true end
    if valid(B777DR_airspeed_V2) then B777DR_airspeed_V2=999 hadSpeeds=true end
    if hadSpeeds then fmsO:notify("alert",alertMsgs[27]) end
end
fmsFunctions=fmsFunctions or {}
fmsFunctions["selectApuPack"]=function(fmsO,action)
    local value=fmsO.scratchpad
    local remove=(value=="DELETE" and action=="entry") or (value=="" and action=="to")
    if not remove and (action~="entry" or value~="APU" or not canSelect()) then
        return fmsO:notify("entry",entryMsgs[6])
    end
    if action=="to" and apuPackGround~=1 then return fmsO:notify("entry",entryMsgs[6]) end
    if remove then
        if apuPackState~=0 and apuPackGround==1 then clearSelectedSpeeds(fmsO) end
        apuPackEntry=-1
    else
        if apuPackState==0 then clearSelectedSpeeds(fmsO) end
        apuPackEntry=apuPackEntry==1 and 2 or 1
    end
    fmsO.scratchpad=""
end
fmsFunctionsDefs["THRUSTLIM"]={
    L1={"selectApuPack","entry"},L2={"selectApuPack","to"},
    L6={"setpage","INITREF"},R6={"setpage","TAKEOFF"}
}
