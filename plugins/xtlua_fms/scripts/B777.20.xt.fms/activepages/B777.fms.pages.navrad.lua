-- FCOM 11.40.30-33. One manual receiver selection shared by the CDUs.
local path="Strato/777/afds/"
navFrequency=find_dataref(path.."frequency")
navCourse=find_dataref(path.."course")
navLock=find_dataref(path.."tune_lock")
navSourceL=find_dataref("sim/cockpit2/radios/actuators/HSI_source_select_pilot")
navSourceR=find_dataref("sim/cockpit2/radios/actuators/HSI_source_select_copilot")
navObsR=find_dataref("sim/cockpit2/radios/actuators/nav2_obs_deg_mag_copilot")
local function active()
    return navFrequency>0 and simDR_nav1Freq==navFrequency
end
local function formatILS()
    return string.format("%06.2f/%03d",navFrequency/100,navCourse)
end
fmsFunctions["manualILS"]=function(unit)
    local text=unit.scratchpad or ""
    if text=="" then
        if active() then unit.scratchpad=formatILS() end
        return
    end
    if navLock==1 then return unit:notify("entry",entryMsgs[4]) end
    local mhz,hundredths,front=text:match("^(%d%d%d)%.(%d%d)/(%d%d%d)$")
    local freq=mhz and (tonumber(mhz)*100+tonumber(hundredths))
    if not freq and active() then
        front=text:match("^/(%d%d%d)$")
        freq=navFrequency
    end
    local course=tonumber(front)
    if not course or course>360 or not freq or freq<10810 or freq>11195
        or freq%20<10 or freq%5~=0 then
        return unit:notify("entry",entryMsgs[6])
    end
    -- Commit only after validating both fields. The model uses NAV1 as
    -- its guidance source and tunes NAV2 for the first officer's raw data.
    simDR_nav1Freq,simDR_nav2Freq=freq,freq
    simDR_nav1OBS,simDR_nav2OBS,navObsR=course%360,course%360,course%360
    navSourceL,navSourceR=0,1
    navCourse,navFrequency=course,freq
    unit.scratchpad=""
end
fmsFunctionsDefs["NAVRAD"]={L4={"manualILS",""}}

fmsPages["NAVRAD"]=createPage("NAVRAD")
fmsPages["NAVRAD"].getPage=function(self,pgNo,fmsID)
    return {
        "       NAV RADIO        ",
        "                        ",
        "---.-- xxx    xxx ---.--",
        "                        ",
        "---     ---  ---     ---",
        "                        ",
        " ---.-            ------",
        "                        ",
        string.format("%-24s",active() and (formatILS().." M") or " PARK"),
        "                        ",
        "                        ",
        "                        ",
        "------            ------",
    }
end

fmsPages["NAVRAD"].getSmallPage=function(self,pgNo,fmsID)
    return {
        "                        ",
        " VOR L             VOR R",
        "      x          x      ",
        " CRS     RADIAL      CRS",
        "                        ",
        " ADF L             ADF R",
        "      xxx               ",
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