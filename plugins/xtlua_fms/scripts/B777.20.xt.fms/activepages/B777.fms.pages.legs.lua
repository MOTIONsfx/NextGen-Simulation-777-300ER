--[[
*****************************************************************************************
* Script Name: FMC LEGS Page
* Description: CDU only, read only RTE LEGS page for the Stratosphere 777.
*              The FMC backend only publishes the origin and destination airports, so
*              the page shows those two points. No intermediate waypoints exist and
*              nothing is drawn on the ND.
*****************************************************************************************
--]]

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

local function airportIdent(dataref)
    if dataref and dataref:match("%a") then
        return dataref:upper()
    end
    return nil
end

local function routePoints()
    return airportIdent(B777DR_backend_depIcao_out),
           airportIdent(B777DR_backend_arrIcao_out)
end

-- the page is read only: the line select keys only offer page changes
local function legsPage(fmsID, pgNo)
    local dep, arr = routePoints()

    local page = {}
    page[1] = render{{4, "ACT RTE 1 LEGS", "c"}, {22, "1/1"}}

    if not dep and not arr then
        page[2]  = blankLine()
        page[3]  = blankLine()
        page[4]  = blankLine()
        page[5]  = blankLine()
        page[6]  = render{{4, "ROUTE NOT ENTERED"}}
        page[7]  = blankLine()
        page[8]  = blankLine()
        page[9]  = blankLine()
        page[10] = blankLine()
        page[11] = blankLine()
        page[12] = blankLine()
    else
        local origin = dep or "----"
        local destination = arr or "----"

        page[2]  = render{{2, origin, "m"}, {21, "----", "g"}}
        page[3]  = render{{2, "-----"}, {20, "-----"}}
        page[4]  = blankLine()
        page[5]  = render{{2, "-----"}}
        page[6]  = blankLine()
        page[7]  = blankLine()
        page[8]  = render{{2, destination, "m"}, {21, "----", "g"}}
        page[9]  = blankLine()
        page[10] = blankLine()
        page[11] = blankLine()
        page[12] = blankLine()
    end

    page[13] = render{{1, "<INDEX"}, {19, "RTE 1>"}}
    return page
end

fmsPages["LEGS"] = createPage("LEGS")

fmsPages["LEGS"].getPage = function(self, pgNo, fmsID)
    return legsPage(fmsID, pgNo)
end

fmsPages["LEGS"].getSmallPage = function(self, pgNo, fmsID)
    local dep, arr = routePoints()

    local page = {}
    for i = 1, 13 do page[i] = blankLine() end

    page[1] = render{{22, "1/1"}}
    page[2] = render{{2, " ACT RTE 1 LEGS"}}

    if not dep and not arr then
        page[5] = render{{4, "ROUTE NOT ENTERED"}}
    else
        page[3]  = render{{2, " ORIGIN"}}
        page[5]  = render{{2, " VIA"}}
        page[8]  = render{{2, " DESTINATION"}}
    end

    page[13] = render{{1, "------------------------"}}
    return page
end

fmsPages["LEGS"].getNumPages = function(self, fmsID)
    return 1
end

fmsFunctionsDefs["LEGS"] = {}
fmsFunctionsDefs["LEGS"]["L6"] = {"setpage", "INITREF"}
fmsFunctionsDefs["LEGS"]["R6"] = {"setpage", "RTE1"}
