-- RTE 1 and LEGS share the same five rows. Small labels and large entries
-- use separate physical lines on the aircraft's 24-column CDU.
local R=B777Route
local function blank()
    local a={}
    for i=1,13 do a[i]=string.rep(" ",24) end
    return a
end
local function line(left,right)
    left,right=left or "",right or ""
    return left..string.rep(" ",math.max(0,24-#left-#right))..right
end
local function paint(s,color)
    return color and s..";"..color..string.format("%02d",#s) or s
end
local function ll(x,lat)
    local a=math.floor(math.abs(x)*600+0.5)
    local h=lat and (x<0 and "S" or "N") or (x<0 and "W" or "E")
    return string.format(lat and "%s%02d`%04.1f" or "%s%03d`%04.1f",h,math.floor(a/600),(a%600)/10)
end
local types={[1]="APT",[2]="NDB",[4]="VOR",[512]="WPT",[1024]="DME"}
local function selectPage(q,large,small)
    large[1]=line(" SELECT DESIRED WPT",string.format("%d/%d",1+q.offset/6,math.ceil(q.total/6)))
    for i,w in ipairs(q.choices) do
        local frequency=w.freq>0 and string.format(w.kind==2 and "%.0f" or "%.2f",w.freq/(w.kind==2 and 1 or 100)) or ""
        small[2*i]=line(" "..w.id.."  "..(types[w.kind] or "WPT"),frequency.." ")
        large[2*i+1]=line(" "..ll(w.lat,true),ll(w.lon,false).." ")
    end
end
local function count(legs,skip)
    return math.floor((#legs-(skip or 0))/5)+1
end
function R.page(pg,id,rte,labels)
    local large,small=blank(),blank()
    local q=R.selection(id)
    if q then
        selectPage(q,large,small)
        return labels and small or large
    end
    local r,active,draft,exec,anchor,seq=R.view()
    local segments=rte and R.terminal and R.terminal.segments(r)
    local skip=not rte and R.firstVisible(r)-1 or 0
    local total=count(segments or r.legs,skip)+(rte and 1 or 0)
    pg=math.min(pg,total)
    local title="RTE "..(r.number or 1)..(rte and "" or " LEGS")
    local name=(exec and "MOD " or active and "ACT " or "")..title
    local prefix=string.rep(" ",rte and 6 or 3)
    local pageNum=pg.."/"..total
    large[1]=prefix..paint(name,not active and not exec and "c" or nil)..string.rep(" ",24-#prefix-#name)
    small[1]=line("",pageNum)
    if rte and pg==1 then
        local dep=r.origin and r.origin.id or "****"
        local dest=r.dest and r.dest.id or "****"
        local runway=tostring(B777DR_backend_depRwy_out or ""):match("%d%d%a?") or "-----"
        if R.terminal then runway=r.dep and r.dep.rw and r.dep.rw:sub(3) or "-----" end
        small[2]=line(" ORIGIN","DEST ")
        large[3]=line(dep,dest)
        small[4]=line(" RUNWAY","FLT NO ")
        large[5]=line(runway,tostring(fmsModules.data.fltno or "----------"):sub(1,10))
        small[6]=line(" ROUTE","CO ROUTE ")
        large[7]=line("<REQUEST","----------")
        small[10]=line(" ROUTE","----------------")
        large[11]=line("<PRINT","ALTN>")
        if R.terminal then
            large[7]=line("<REQUEST",r.company or "----------")
            if active and not draft then large[9]=line("","RTE COPY>") end
            large[11]=line("<FMC COMM","ALTN>")
        end
        if id=="fmsL" or id=="fmsR" then B777DR_backend_page[id]=1 end
    else
        if rte then small[2]=line(" VIA","TO ") end
        for j=1,5 do
            local i=(pg-(rte and 2 or 1))*5+j
            local seg=segments and segments[i]
            local w=segments and seg and seg.w or (not segments and r.legs[i+skip])
            local prev=i==1 and (active and w==active.legs[1] and anchor or r.origin) or r.legs[i+skip-1]
            if i==1 and draft and draft.direct then prev=draft.from or R.plane() end
            local row=2*j+1
            local via=segments and R.terminal.via
            if via and via.id==id and via.rev==R.revision() and via.index==R.terminal.index(r,i) and i<=#segments+1 then
                large[row]=line(via.name,"*****")
            elseif w and w.gap then
                large[row]=rte and line("THEN","*****") or line("*****")
                small[row+1]="-- ROUTE DISCONTINUITY -"
            elseif w then
                local current=not (draft and draft.direct) and active and i==1 and w==active.legs[R.firstVisible(active)]
                local color=current and "m" or (active and draft and active.legs[i+skip]~=w and "h" or nil)
                if rte then
                    large[row]=line(w.via or "DIRECT",w.id)..(color and ";"..color..string.format("%02d",#w.id) or "")
                else
                    local label=paint(w.id,color)
                    local limit,shade=""
                    if B777VN then limit,shade=B777VN.label(r,active,draft,w) end
                    large[row]=label..string.rep(" ",math.max(0,24-#w.id-#limit))..paint(limit,shade)
                    if prev and not prev.gap then
                        local d=current and (seq and seq.range or R.distance(R.plane(),w)) or R.distance(prev,w)
                        local course=(R.bearing(prev,w)+routeVar)%360
                        if i==1 and draft and draft.direct and draft.course then course=draft.course
                        elseif current and seq then course=(seq.course+routeVar)%360 end
                        local heading=math.floor(course+0.5)%360
                        small[row-1]=line(string.format(" %03d`",heading==0 and 360 or heading),
                            w.ray and "" or string.format("%.0fNM       ",d))
                    end
                end
                    if w.ca then small[row-1]=line(string.format(" %03d",w.mag)..string.char(96).." TO ALT") end
                    if r.hold and r.hold.fix==w then small[row-1]=line(" HOLD AT") end
            elseif i==#(segments or r.legs)-skip+1 then
                large[row]=rte and line("-----","-----") or line("-----")
            end
        end
    end
    if not small[12]:find("DISCONTINUITY") then small[12]=string.rep("-",24) end
    local left=exec and "<ERASE" or (not active and (rte and "<LEGS" or "<RTE 1") or "")
    if active and not draft and R.terminal then left="<RTE "..((r.number or 1)==1 and "2" or "1") end
    large[13]=line(left,not active and not exec and "ACTIVATE>" or rte and "LEGS>" or "RTE "..(r.number or 1)..">")
    if not rte and pg==1 and draft and draft.direct then
        local from=draft.from~=nil
        local crs=draft.course or draft.suggest
        local value=crs and string.format("%03d",crs==0 and 360 or crs)..string.char(96) or "***"
        small[12]=from and "---------- INTC CRS FROM" or "------------ INTC CRS TO"
        large[13]=line("<ERASE",value..(draft.course and " " or ">"))
    end
    return labels and small or large
end
for _,page in ipairs({"LEGS","RTE1"}) do
    local rte=page=="RTE1"
    if not rte then
        fmsPages.LEGS=createPage("LEGS")
        fmsFunctionsDefs.LEGS={}
    end
    local t=fmsPages[page]
    t.getNumPages=function()
        local r=R.view()
        return count(rte and R.terminal and R.terminal.segments(r) or r.legs,not rte and R.firstVisible(r)-1 or 0)+(rte and 1 or 0)
    end
    t.getPage=function(self,pg,id) return R.page(pg,id,rte,false) end
    t.getSmallPage=function(self,pg,id) return R.page(pg,id,rte,true) end
end
