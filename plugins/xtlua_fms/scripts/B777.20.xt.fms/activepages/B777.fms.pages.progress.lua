--[[
*****************************************************************************************
* Script Name: FMC Progress Pages
* Description: CDU only PROGRESS pages for the Stratosphere 777.
*              The FMC backend does not publish route or leg data, so these pages show
*              the live progress data that is available: origin/destination, distance
*              and ETA to destination, selected speed, fuel, wind and temperature.
*              Nothing is drawn on the ND.
*****************************************************************************************
--]]

-- These must be namespace globals, not locals: in xtlua reading a global dataref
-- returns its value, while find_dataref() returns a wrapper table.
B777DR_prog_ground_speed  = find_dataref("sim/cockpit2/gauges/indicators/ground_speed_kt")
B777DR_prog_true_speed    = find_dataref("sim/cockpit2/gauges/indicators/true_airspeed_kts_pilot")
B777DR_prog_wind_dir      = find_dataref("sim/cockpit2/gauges/indicators/wind_heading_deg_mag")
B777DR_prog_wind_speed    = find_dataref("sim/cockpit2/gauges/indicators/wind_speed_kts")
B777DR_prog_sat           = find_dataref("sim/cockpit2/temperature/outside_air_temp_degc")
B777DR_prog_mag_variation = find_dataref("sim/flightmodel/position/magnetic_variation")
B777DR_prog_track         = find_dataref("sim/flightmodel/position/hpath")

local BLANK = string.rep(" ", 24)

-- Build one 24 character CDU line. Each entry is {column, text, color}, where the
-- column is 1 based, and the optional color is one of g/h/r/m/c. The color markers
-- are inserted after the text they apply to, which is the format the CDU uses.
local function render(spec)
    local line = BLANK
    local marks = {}

    for i = 1, #spec do
        local col  = spec[i][1]
        local text = tostring(spec[i][2])
        local color = spec[i][3]
        if #text > 0 then
            if color then
                marks[#marks + 1] = {col = col, len = math.min(#text, 99), color = color}
            end
            line = line:sub(1, col - 1)..text..line:sub(col + #text)
        end
    end

    -- insert right to left so the earlier columns stay valid
    table.sort(marks, function(a, b) return a.col > b.col end)
    for i = 1, #marks do
        local at = marks[i].col + marks[i].len
        line = line:sub(1, at - 1)..";"..marks[i].color..
               string.format("%02d", marks[i].len)..line:sub(at)
    end

    return line
end

local function blankLine()
    return BLANK
end

local function weightInLBS()
    return simConfigData and simConfigData.PLANE
       and simConfigData.PLANE.weight_display_units == "LBS"
end

-- fuel and weight are always held in kgs, displayed in the airplane units
local function displayWeight(kg)
    local value = tonumber(kg) or 0
    if weightInLBS() then value = value * 2.204623 end
    return string.format("%.1f", value / 1000)
end

local function zuluString(minutes)
    minutes = math.floor(minutes) % 1440
    return string.format("%02d%02d", math.floor(minutes / 60), minutes % 60)
end

local function destinationIdent()
    local ident = B777DR_backend_arrIcao_out
    if ident and ident:match("%a") then
        return ident:upper()
    end
    return nil
end

-- position of the destination, cached until the destination changes
local destCache = {ident = nil, lat = nil, lon = nil}

local function destinationPosition()
    local ident = destinationIdent()
    if not ident then
        destCache.ident, destCache.lat, destCache.lon = nil, nil, nil
        return nil, nil, nil
    end

    if destCache.ident ~= ident then
        destCache.ident, destCache.lat, destCache.lon = ident, nil, nil
        if navAidsJSON and #navAidsJSON > 2 then
            local ok, navAids = pcall(json.decode, navAidsJSON)
            if ok and type(navAids) == "table" then
                local fallback = nil
                for n = #navAids, 1, -1 do
                    if navAids[n][8] == ident then
                        if navAids[n][2] == 1 then -- airport
                            destCache.lat, destCache.lon = navAids[n][5], navAids[n][6]
                            fallback = nil
                            break
                        end
                        fallback = navAids[n]
                    end
                end
                if fallback then
                    destCache.lat, destCache.lon = fallback[5], fallback[6]
                end
            end
        end
    end

    return ident, destCache.lat, destCache.lon
end

local function titleLine(pgNo)
    return render{{8, "PROGRESS", "c"}, {22, pgNo}}
end

local function progressPage1(fmsID)
    local dest = destinationIdent() or "----"
    local gs = B777DR_prog_ground_speed
    local dtgText, etaText = "--- NM", "---Z"

    local _, lat, lon = destinationPosition()
    if lat and lon then
        local distance = getDistance(simDR_latitude, simDR_longitude, lat, lon)
        dtgText = string.format("%.0f NM", distance)
        if gs > 50 then
            etaText = zuluString(hh * 60 + mm + distance / gs * 60).."Z"
        end
    end

    local page = {}
    page[1]  = titleLine("1/2")
    page[2]  = blankLine()
    page[3]  = render{{2, "TO"}, {21, dest, "m"}}
    page[4]  = render{{2, "NEXT"}, {21, "----"}}
    page[5]  = render{{2, "DEST"}, {21, dest, "m"}}
    page[6]  = render{{2, "SEL SPD"}, {19, string.format("%.0f KT", simDR_autopilot_airspeed_kts), "m"}}
    page[7]  = blankLine()
    page[8]  = render{{2, "DTG"}, {18, "ETA"}}
    page[9]  = render{{2, dtgText}, {18, etaText}}
    page[10] = blankLine()
    page[11] = render{{2, "FUEL REMAINING"}, {21, displayWeight(fmsModules["data"].fmcFuel.value)}}
    page[12] = blankLine()
    page[13] = render{{1, "<INDEX"}, {19, "RTE 1>"}}

    return page
end

local function progressPage2()
    local track = B777DR_prog_track
    local windTrue = (B777DR_prog_wind_dir + B777DR_prog_mag_variation + 360) % 360
    local component = B777DR_prog_wind_speed * math.cos(math.rad(windTrue - track))
    local componentLabel = component >= 0 and "H/WIND" or "T/WIND"

    local page = {}
    page[1]  = titleLine("2/2")
    page[2]  = blankLine()
    page[3]  = render{{2, componentLabel}, {21, string.format("%.0f KT", math.abs(component))}}
    page[4]  = blankLine()
    page[5]  = render{{2, "WIND"}, {18, string.format("%03.0f/%03.0f",
                   (B777DR_prog_wind_dir + 360) % 360, B777DR_prog_wind_speed)}}
    page[6]  = blankLine()
    page[7]  = render{{2, "TAS"}, {19, string.format("%.0f KT", B777DR_prog_true_speed)}}
    page[8]  = blankLine()
    page[9]  = render{{2, "SAT"}, {19, string.format("%.0f C", B777DR_prog_sat)}}
    page[10] = blankLine()
    page[11] = render{{2, "FUEL USED"}, {19, displayWeight(B777DR_engine_used_fuel)}}
    page[12] = blankLine()
    page[13] = render{{1, "<INDEX"}, {19, "RTE 1>"}}

    return page
end

fmsPages["PROGRESS"] = createPage("PROGRESS")

fmsPages["PROGRESS"].getPage = function(self, pgNo, fmsID)
    if pgNo == 2 then
        return progressPage2()
    end
    return progressPage1(fmsID)
end

fmsPages["PROGRESS"].getSmallPage = function(self, pgNo, fmsID)
    local page = {}
    for i = 1, 13 do page[i] = blankLine() end

    if pgNo == 2 then
        page[1]  = render{{22, "2/2"}}
        page[2]  = render{{2, " FLIGHT PROGRESS"}}
        page[3]  = render{{2, " H/WIND"}}
        page[4]  = render{{2, " WIND"}}
        page[5]  = render{{2, " TAS"}}
        page[6]  = render{{2, " SAT"}}
        page[7]  = render{{2, " FUEL USED"}}
    else
        page[1]  = render{{22, "1/2"}}
        page[2]  = render{{2, " FLIGHT PROGRESS"}}
        page[3]  = render{{2, " TO"}}
        page[5]  = render{{2, " DEST"}}
        page[7]  = render{{2, " SEL SPD"}}
        page[9]  = render{{2, " DTG            ETA"}}
        page[11] = render{{2, " FUEL REMAINING"}}
    end

    page[13] = render{{1, "------------------------"}}
    return page
end

fmsPages["PROGRESS"].getNumPages = function(self, fmsID)
    return 2
end

fmsFunctionsDefs["PROGRESS"] = {}
fmsFunctionsDefs["PROGRESS"]["L6"] = {"setpage", "INITREF"}
fmsFunctionsDefs["PROGRESS"]["R6"] = {"setpage", "RTE1"}
