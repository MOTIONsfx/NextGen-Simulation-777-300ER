-- Use the cycle from the files the FMC actually reads. Calendar months do
-- not identify 28-day AIRAC cycles, especially around a year boundary.
local p=createPage("IDENT")
fmsPages.IDENT=p
function p:getPage(pg,id)
    local T=B777Route.terminal
    if not T.cycle and not T.busy() then
        T.request(fmsModules[id],"C",nil,function(value)
            T.cycle=value or "UNAVAILABLE"
        end)
    end
    local l=T.rows()
    l[1]=T.line("          IDENT")
    l[3]=T.line("777-300ER","GE90-115BL")
    local cycle=T.cycle or "LOADING"
    l[5]=T.line("AIRAC",cycle)
    l[11]=T.line("",tostring(getSimConfig("FMC","drag_ff") or ""))
    l[12]=string.rep("-",24)
    l[13]=T.line("<INDEX","POS INIT>")
    return l
end
function p:getSmallPage()
    local T=B777Route.terminal
    local _,s=T.rows()
    s[2]=T.line(" MODEL","ENG RATING ")
    s[4]=T.line(" NAV DATA","ACTIVE ")
    s[10]=T.line("",(fmsModules.data.dragFF_armed or "   ").." DRAG/FF")
    return s
end
fmsFunctionsDefs.IDENT={L6={"setpage","INITREF"},R6={"setpage","POSINIT"},R5={"setdata","drag_ff"}}
