--[[
*****************************************************************************************
* Script Name: FMC FIX Information Page
* Description: CDU only FIX page for the Stratosphere 777.
*              Enter an airport or navaid identifier on line 1 and the page shows the
*              magnetic bearing and distance from the airplane present position, plus
*              the position of the fix. Nothing is drawn on the ND.
*****************************************************************************************
--]]

-- Namespace global: in xtlua reading a global dataref returns its value, while
-- find_dataref() returns a wrapper table.
B777DR_fix_mag_variation = find_dataref("sim/flightmodel/position/magnetic_variation")

local BLANK = string.rep(" ", 24)

-- Build one 24 character CDU line, see B777.fms.pages.progress.lua for the format.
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

local function bearingTo(lat1, lon1, lat2, lon2)
    local p1 = math.rad(lat1)
    local p2 = math.rad(lat2)
    local dl = math.rad(lon2 - lon1)
    local y = math.sin(dl) * math.cos(p2)
    local x = math.cos(p1) * math.sin(p2) - math.sin(p1) * math.cos(p2) * math.cos(dl)
    return (math.deg(math.atan2(y, x)) + 360) % 360
end

-- find an airport or navaid position in the local navigation data
local function lookupFix(ident)
    if not navAidsJSON or #navAidsJSON < 3 then return nil end

    local ok, navAids = pcall(json.decode, navAidsJSON)
    if not ok or type(navAids) ~= "table" then return nil end

    local fallback = nil
    for n = #navAids, 1, -1 do
        if navAids[n][8] == ident and navAids[n][5] and navAids[n][6] then
            if navAids[n][2] == 1 then -- airport
                return navAids[n][5], navAids[n][6]
            end
            fallback = navAids[n]
        end
    end

    if fallback then return fallback[5], fallback[6] end
    return nil
end

local fixState = {fmsL = {}, fmsR = {}, fmsC = {}}

function fmsFunctions.setFixIdent(fmsO, _)
    local state = fixState[fmsO.id] or fixState.fmsL
    local input = fmsO["scratchpad"]

    -- pressing the key with an empty scratchpad recalls the stored fix
    if input == "" then
        if state.ident then fmsO["scratchpad"] = state.ident end
        return
    end

    local ident = input:upper()
    if #ident < 1 or #ident > 5 or ident:match("[^%w]") then
        fmsModules[fmsO.id]:notify("entry", entryMsgs[6]) -- INVALID ENTRY
        return
    end

    local lat, lon = lookupFix(ident)
    if lat and lon then
        fixState[fmsO.id] = {ident = ident, lat = lat, lon = lon}
        fmsO["scratchpad"] = ""
    else
        fmsModules[fmsO.id]:notify("entry", entryMsgs[7]) -- NOT IN DATABASE
    end
end

function fmsFunctions.eraseFix(fmsO, _)
    fixState[fmsO.id] = {}
    fmsO["scratchpad"] = ""
end

local function fixIdentLine(state)
    if not (state.ident and state.lat and state.lon) then
        return render{{2, "-----"}}
    end
    return render{{2, state.ident, "m"}}
end

fmsPages["FIX"] = createPage("FIX")

fmsPages["FIX"].getPage = function(self, pgNo, fmsID)
    local state = fixState[fmsID] or fixState.fmsL
    local hasFix = state.ident and state.lat and state.lon

    local brgText, distText, posText = "---`", "---", ""
    if hasFix then
        local brg = bearingTo(simDR_latitude, simDR_longitude, state.lat, state.lon)
                    - B777DR_fix_mag_variation
        brg = (brg + 360) % 360
        local dist = getDistance(simDR_latitude, simDR_longitude, state.lat, state.lon)
        if dist > 999 then dist = 999 end
        brgText = string.format("%03.0f`", brg)
        distText = string.format("%03.0f NM", dist)
        posText = toDMS(state.lat, true).." "..toDMS(state.lon, false)
    end

    local page = {}
    page[1]  = render{{9, "FIX INFO", "c"}, {22, "1/1"}}
    page[2]  = blankLine()
    page[3]  = render{{2, "FIX"}}
    page[4]  = fixIdentLine(state)
    page[5]  = render{{2, "BEARING   DISTANCE"}}
    page[6]  = render{{2, brgText}, {14, distText}}
    page[7]  = render{{2, posText}}
    page[8]  = blankLine()
    page[9]  = blankLine()
    page[10] = blankLine()
    page[11] = blankLine()
    page[12] = blankLine()
    page[13] = render{{1, "<INDEX"}, {19, "ERASE>"}}

    return page
end

fmsPages["FIX"].getSmallPage = function(self, pgNo, fmsID)
    local page = {}
    for i = 1, 13 do page[i] = blankLine() end

    page[1]  = render{{22, "1/1"}}
    page[2]  = render{{2, " FIX INFORMATION"}}
    page[3]  = render{{2, " FIX"}}
    page[5]  = render{{2, " BEARING"}}
    page[7]  = render{{2, " DISTANCE"}}
    page[9]  = render{{2, " POSITION"}}
    page[13] = render{{1, "------------------------"}}

    return page
end

fmsPages["FIX"].getNumPages = function(self, fmsID)
    return 1
end

fmsFunctionsDefs["FIX"] = {}
fmsFunctionsDefs["FIX"]["L1"] = {"setFixIdent"}
fmsFunctionsDefs["FIX"]["L6"] = {"setpage", "INITREF"}
fmsFunctionsDefs["FIX"]["R6"] = {"eraseFix"}
