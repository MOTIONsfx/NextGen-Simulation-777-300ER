-- FCOM 11.40.30-33. One manual receiver selection shared by the CDUs.
local path="Strato/777/afds/"
navFrequency=find_dataref(path.."frequency")
navCourse=find_dataref(path.."course")
navLock=find_dataref(path.."tune_lock")
navSourceL=find_dataref("sim/cockpit2/radios/actuators/HSI_source_select_pilot")
navSourceR=find_dataref("sim/cockpit2/radios/actuators/HSI_source_select_copilot")
navObsR=find_dataref("sim/cockpit2/radios/actuators/nav2_obs_deg_mag_copilot")
local mode,park,ground,airborne,pre,manual
local departed,selected
function resetFmcRadios()
    if mode and navLock~=1 then navFrequency=0 end
    departed,selected=false,nil
    mode,park,ground,airborne,pre,manual=nil,nil,nil,nil,{},{}
end
resetFmcRadios()
local function active()
    return navFrequency>0 and simDR_nav1Freq==navFrequency
end
local function formatILS()
    return string.format("%06.2f/%03d",navFrequency/100,navCourse)
end
local function channel(f)
    return f and f>=10810 and f<=11195 and f%20>=10 and f%5==0
end
local function tune(freq,course,status)
    -- Both raw data receivers share the simulator NAV channels.
    simDR_nav1Freq,simDR_nav2Freq=freq,freq
    simDR_nav1OBS,simDR_nav2OBS,navObsR=course%360,course%360,course%360
    navSourceL,navSourceR=0,1
    navCourse,navFrequency=course,freq
    mode,park,manual=status,nil,{}
end
function updateFmcRadios(r)
    -- Initial departure only. A newly executed approach releases this
    -- inhibit, while manual tuning and the capture lock retain priority.
    local a=r and r.arr
    local id=a and a.app and (r.dest.id.."/"..a.app)
    if not departed and ground==1 and simDR_onGround==0 then
        departed,airborne=true,routeTime
    end
    ground=simDR_onGround
    if ground==1 or (id and id~=selected) then airborne=nil end
    selected=id
    if navLock==1 or mode=="M" then return end
    local ils=a and a.ils
    park=nil
    if ils and a.threshold and channel(ils.frequency) and not (airborne and routeTime-airborne<600) then
        local dist=B777Route.distance(B777Route.plane(),a.threshold)
        local td=(vnPhase==2 and vnDistance>=0) and vnDistance or 99999
        if dist<150 or td<50 or vnPhase==3 then
            if mode~="A" or navFrequency~=ils.frequency or navCourse~=ils.course then
                tune(ils.frequency,ils.course,"A")
            end
            return
        elseif td<200 and r.origin and dist<B777Route.distance(r.origin,a.threshold)*.5 then
            park=string.format("%06.2f/%03d PARK",ils.frequency/100,ils.course)
        end
    end
    if mode=="A" then mode=nil;navFrequency=0 end
end
fmsFunctions["manualILS"]=function(unit)
    local text=unit.scratchpad or ""
    if text=="" then
        if active() then unit.scratchpad=formatILS()
        elseif park and navLock~=1 then
            tune(math.floor(tonumber(park:sub(1,6))*100+.5),tonumber(park:sub(8,10)),"M")
        end
        return
    end
    if navLock==1 then return unit:notify("entry",entryMsgs[4]) end
    if text=="DELETE" and mode=="M" then
        mode=nil;navFrequency=0;unit.scratchpad="";return
    end
    local mhz,hundredths,front=text:match("^(%d%d%d)%.(%d%d)/(%d%d%d)$")
    local freq=mhz and (tonumber(mhz)*100+tonumber(hundredths))
    if not freq and active() then
        front=text:match("^/(%d%d%d)$")
        freq=navFrequency
    end
    local course=tonumber(front)
    if not course or course>360 or not channel(freq) then
        return unit:notify("entry",entryMsgs[6])
    end
    tune(freq,course,"M")
    unit.scratchpad=""
end
local function vor(s)
    local mhz,sub=s:match("^(%d%d%d)%.(%d%d?)$")
    local f=mhz and tonumber(mhz..(sub.."0"):sub(1,2))
    if f and f>=10800 and f<=11795 and f%5==0 and not channel(f) then return f end
end
local function readVor(side)
    local f=(side=="L" and simDR_nav1Freq or simDR_nav2Freq) or 0
    if f>=10800 and f<=11795 and not channel(f) then return string.format("%06.2f",f/100) end
end
local function readAdf(side)
    local f=(side=="L" and simDR_adf1Freq or simDR_adf2Freq) or 0
    if f>=190 and f<=1799 then return string.format("%.1f",f) end
end
local function crs(side)
    if manual[side] and readVor(side) then
        return string.format("%03d",(side=="L" and simDR_nav1OBS or simDR_nav2OBS) or 0)
    end
end
fmsFunctions.radioEntry=function(unit,key)
    local side,row=key:sub(1,1),key:sub(2,2)
    local t=unit.scratchpad or ""
    if t=="" then
        local read=({["1"]=readVor,["2"]=crs,["3"]=readAdf,["6"]=function(s)return pre[s] end})[row]
        unit.scratchpad=read(side) or ""
        return
    end
    local function invalid()return unit:notify("entry",entryMsgs[6])end
    if row=="6" then
        if t=="DELETE" then pre[side]=nil
        elseif #t<=10 and t:match("^[%d%./]+$") then pre[side]=t
        else return invalid() end
    elseif row=="3" then
        local freq=tonumber(t:match("^(%d%d%d%d?)$") or t:match("^(%d%d%d%d?)%.0$"))
        if not freq or freq<190 or freq>1799 then return invalid() end
        if side=="L" then simDR_adf1Freq=freq else simDR_adf2Freq=freq end
    else
        if navLock==1 or active() then return unit:notify("entry",entryMsgs[4]) end
        if row=="1" and t=="DELETE" then manual[side]=nil;unit.scratchpad="";return end
        local freq,course=t:match("^([^/]+)/(%d%d%d)$")
        if row=="2" then
            if not readVor(side) or not t:match("^%d%d%d$") then return invalid() end
            course=t
        else
            freq=vor(freq or t)
            if not freq then return invalid() end
        end
        if course and tonumber(course)>360 then return invalid() end
        if side=="L" then
            if freq then simDR_nav1Freq=freq end
            if course then simDR_nav1OBS=tonumber(course)%360 end
        else
            if freq then simDR_nav2Freq=freq end
            if course then simDR_nav2OBS,navObsR=tonumber(course)%360,tonumber(course)%360 end
        end
        manual[side]=true
    end
    unit.scratchpad=""
end

fmsPages["NAVRAD"]=createPage("NAVRAD")
fmsFunctionsDefs.NAVRAD={L4={"manualILS",""}}
for _,k in ipairs({"L1","R1","L2","R2","L3","R3","L6","R6"}) do
    fmsFunctionsDefs.NAVRAD[k]={"radioEntry",k}
end
local function pair(l,r)return string.format("%-12s%12s",l,r) end
fmsPages["NAVRAD"].getPage=function(self,pgNo,fmsID)
    return {
        "       NAV RADIO        ",
        "                        ",
        pair((readVor("L") or "---.--")..(manual.L and " M" or ""),(manual.R and "M " or "")..(readVor("R") or "---.--")),
        "                        ",
        pair(crs("L") or "---",crs("R") or "---"),
        "                        ",
        pair(readAdf("L") or "---.-",readAdf("R") or "---.-"),
        "                        ",
        string.format("%-24s",active() and (formatILS().." "..(mode or "M")) or park or " PARK"),
        "                        ",
        "                        ",
        "                        ",
        pair(pre.L or "------",pre.R or "------"),
    }
end

fmsPages["NAVRAD"].getSmallPage=function(self,pgNo,fmsID)
    return {
        "                        ",
        " VOR L             VOR R",
        "                        ",
        " CRS                 CRS",
        "                        ",
        " ADF L             ADF R",
        "                        ",
        " ILS                    ",
        "                        ",
        "                        ",
        "                        ",
        "       PRESELECT        ",
        "                        ",
    }
end

fmsPages["NAVRAD"].getNumPages=function(self, fmsID)
    return 1
end
