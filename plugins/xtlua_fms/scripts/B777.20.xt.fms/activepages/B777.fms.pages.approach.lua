-- 777-300ER GE90-115BL. FCOM 11.43.18-19 and PI.60.33.
-- Sparse simulator estimates derived from the final approach VREF+10 rows.
-- Retain blanks outside the source weight range. Never extrapolate.
local schedule={[20]={144,161,176,190,200},[25]={135,150,164,177,187},[30]={128,143,156}}
local drafts={}
local kgToLb=2.20462262185
approachMass=find_dataref("sim/flightmodel/weight/m_total")
local function pounds() return getSimConfig("PLANE","weight_display_units")=="LBS" end
local function weight(id)
    return drafts[id] or approachMass*kgToLb/1000
end
local function speed(id,f)
    local w=weight(id)
    local row=schedule[f]
    if not row or w<400 or w>300+100*#row then return end
    local j=math.min(#row-1,math.floor((w-400)/100)+1)
    return math.floor(row[j]+(row[j+1]-row[j])*(w-300-100*j)/100+.5)
end
function resetApproach()
    drafts={}
    B777DR_airspeed_Vref,B777DR_airspeed_VrefFlap=0,0
end
function clearApproachDrafts()
    for id in pairs(drafts) do
        if fmsModules[id] and fmsModules[id].targetPage~="APPROACH" then drafts[id]=nil end
    end
end
local flapIndex={[25]=1,[30]=2,[20]=3}
local flapNumber={25,30,20}
local function displayed()
    local f=flapNumber[B777DR_airspeed_VrefFlap]
    return f and B777DR_airspeed_Vref>0 and string.format("%02d/%03d",f,B777DR_airspeed_Vref) or "--/---"
end
function fmsFunctions.approachEntry(o,action)
    local v,id=o.scratchpad,o.id
    local function errorMessage() return o:notify("entry",entryMsgs[6]) end
    if action=="mass" then
        if v=="DELETE" then drafts[id]=nil
        elseif v=="" then o.scratchpad=string.format("%.1f",weight(id)/(pounds() and 1 or kgToLb));return
        else
            if not (v:match("^%d%d%d%.%d$") or v:match("^%d%d%d$")) then return errorMessage() end
            local w=tonumber(v)*(pounds() and 1 or kgToLb)
            if w<399.88 or w>800.12 then return errorMessage() end
            drafts[id]=math.max(400,math.min(800,w))
        end
    elseif action=="select" then
        if v=="DELETE" then
            B777DR_airspeed_Vref,B777DR_airspeed_VrefFlap=0,0
        elseif v=="" and displayed()~="--/---" then o.scratchpad=displayed();return
        else
            local fl,kt=v:match("^(%d%d)/(%d%d%d)$")
            local index=flapIndex[tonumber(fl)]
            if not index or tonumber(kt)<110 or tonumber(kt)>200 then return errorMessage() end
            B777DR_airspeed_Vref,B777DR_airspeed_VrefFlap=tonumber(kt),index
        end
    else
        local f=tonumber(action)
        local knots=speed(id,f)
        if not knots or v~="" then return errorMessage() end
        o.scratchpad=string.format("%02d/%03d",f,knots)
        return
    end
    o.scratchpad=""
end
fmsPages.APPROACH=createPage("APPROACH")
function fmsPages.APPROACH:getPage(pg,id)
    local mass=weight(id)
    local function row(f)
        local n=speed(id,f)
        return string.format("%-13s%02d`  %3s   ",f==20 and (mass>0 and string.format(" %5.1f",mass/(pounds() and 1 or kgToLb)) or " *****") or "",f,n and tostring(n) or "")
    end
    return {"      APPROACH REF      ","",row(20),"",row(25),"",row(30),"",string.format("%23s ",displayed()),"","","","<INDEX       THRUST LIM>"}
end
function fmsPages.APPROACH:getSmallPage(pg,id)
    local function kt(f) return speed(id,f) and "                     KT " or "" end
    return {""," GROSS WT   FLAPS   VREF",kt(20),pounds() and " LBS" or " KGS",kt(25),"",kt(30),"              FLAP/SPEED","","","","------------------------",""}
end
function fmsPages.APPROACH:getNumPages() return 1 end
fmsFunctionsDefs.APPROACH={
    L1={"approachEntry","mass"},R1={"approachEntry","20"},R2={"approachEntry","25"},
    R3={"approachEntry","30"},R4={"approachEntry","select"},
    L6={"setpage","INITREF"},R6={"setpage","THRUSTLIM"}
}
