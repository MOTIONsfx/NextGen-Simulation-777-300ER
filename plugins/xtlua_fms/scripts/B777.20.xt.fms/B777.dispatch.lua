-- One active plan and one stored route, with independent CDU page selection.
local R=B777Route
local T=R.terminal
local rows,line,register,reject,page,copy=T.rows,T.line,T.register,T.reject,T.page,T.copy
local alts,detail,stored,file,status
local function snapshot(r)
    local s=copy(r)
    s.legs=copy(r.legs);s.limits=copy(r.limits)
    s.hold=r.hold and copy(r.hold)
    s.switch=nil
    return s
end
function T.resetExtra()
    alts,detail,stored,file,status={},{},nil,nil,"READY"
end
T.resetExtra()
local function eta(dist)
    if routeGS<25 then return "----" end
    local z=math.floor((hh or 0)*60+(mm or 0)+dist*1852/routeGS/60+.5)%1440
    return string.format("%02d%02d",math.floor(z/60),z%60)
end
local function altList()
    local list=copy(alts)
    local p=R.plane()
    table.sort(list,function(a,b)return R.distance(p,a)<R.distance(p,b) end)
    return list
end
register("ALTN",function(pg,id)
    if R.selection(id) then return R.page(1,id,false,false),R.page(1,id,false,true) end
    local l,s=rows()
    l[1]=line("        ALTN")
    local list=altList()
    s[2]=line(" AIRPORT  DIST","ETA UTC ")
    for i=1,4 do
        local w=list[i]
        local d=w and R.distance(R.plane(),w)
        l[i*2+1]=w and line(string.format("%-4s   %5.0fNM",w.id,d),eta(d).."Z >") or line("----")
    end
    s[12]=string.rep("-",24);l[13]=line("<RTE","FMC COMM>")
    return l,s
end)
register("DIVERT",function(pg,id)
    local l,s=rows()
    local w=detail[id]
    if w then
        local d=R.distance(R.plane(),w)
        l[1]=line("      "..w.id.." ALTN")
        s[2]=line(" VIA","DIST ")
        l[3]=line("<DIRECT TO",string.format("%.0fNM",d))
        s[4]=line(" BRG MAG","ETA UTC ")
        l[5]=line(string.format("%03d",math.floor((R.bearing(R.plane(),w)+routeVar)%360+.5)),eta(d).."Z")
        s[8]=line(" CURRENT GROUND SPEED")
        l[9]=line(string.format("%3.0fKT",routeGS*1.943844))
    end
    l[13]=line("<ALTN","RTE>")
    return l,s
end)
local function altn(c,k,i)
    if c.currentPage=="DIVERT" then
        if k=="L6" then return page(c,"ALTN") end
        if k=="R6" then return page(c,"RTE1") end
        local w=detail[c.id]
        if k~="L1" or not w or c.scratchpad~="" then return reject(c) end
        local r,a,d=R.view()
        if a and d then return reject(c,"MOD ROUTE EXISTS") end
        if not r.origin then return reject(c,"NO ORIGIN") end
        R.replace({origin=r.origin,dest=w,legs={w},limits={},direct=true,number=r.number})
        return page(c,"LEGS")
    end
    if k=="L6" then return page(c,"RTE1") end
    if k=="R6" then return page(c,"FMCCOMM") end
    if i>4 then return reject(c) end
    local x=altList()[i]
    if k:sub(1,1)=="R" then
        if not x then return reject(c) end
        detail[c.id]=x;return page(c,"DIVERT")
    end
    if c.scratchpad=="" then
        if not x then return reject(c) end
        c.scratchpad=x.id;return true
    end
    if c.scratchpad=="DELETE" then
        if not x then return reject(c,"INVALID DELETE") end
        for j,w in ipairs(alts)do if w==x then table.remove(alts,j);break end end
        c.scratchpad="";return true
    end
    return R.resolve(c,true,function(p,w)
        for _,other in ipairs(alts) do if other.id==w.id then return reject(p,"DUPLICATE ENTRY") end end
        if x then
            for j,v in ipairs(alts)do if v==x then alts[j]=w end end
        elseif #alts<4 then alts[#alts+1]=w
        else return reject(p) end
        p.scratchpad="";return true
    end)
end
register("SECOND",function(pg)
    local l,s=rows()
    local r=R.view()
    local n=stored and stored.number or ((r.number or 1)==1 and 2 or 1)
    local pages=stored and math.max(1,math.ceil(#stored.legs/4)) or 1
    l[1]=line("        RTE "..n);s[1]=line("",pg.."/"..pages)
    s[2]=line(" ORIGIN","DEST ")
    if stored then
        l[3]=line(stored.origin.id,stored.dest.id)
        s[4]=line(" VIA","TO ")
        for i=1,4 do
            local w=stored.legs[(pg-1)*4+i]
            if w then l[3+2*i]=line(w.gap and "DISCONTINUITY" or w.via or "DIRECT",w.id) end
        end
    else
        l[3]=line("----","----");l[7]=line("<CO ROUTE")
    end
    l[13]=line("<RETURN",stored and "ACTIVATE>" or "FMC COMM>")
    return l,s,pages
end)
function T.indexExtra(l,s)
    local r,a=R.view()
    s[2]=line("       RTE "..(r.number or 1)..(a and " (ACT)" or ""))
    if stored then l[9]=line("<RTE "..stored.number.."   "..stored.origin.id,stored.dest.id) end
end
register("FMCCOMM",function()
    local l,s=rows()
    l[1]=line("       FMC COMM")
    s[2]=line(" LOCAL CO ROUTE","RTE ")
    l[3]=line(file or "----------","LOAD>")
    s[4]=line(" SOURCE");l[5]=line("X-PLANE FMS PLANS")
    s[6]=line(" STATUS");l[7]=line(status)
    s[8]=line(" FILE FORMAT");l[9]=line("1100 .FMS")
    l[13]=line("<RTE","ALTN>")
    return l,s
end)
local function loadPlan(c,secondary)
    local name=c.scratchpad
    if name=="" then name=file end
    if not name or not name:match("^[A-Z0-9]+$") or #name>20 then return reject(c) end
    local r,a,d=R.view()
    if a and d then return reject(c,"MOD ROUTE EXISTS") end
    if T.busy() then return reject(c,"FMC BUSY") end
    local rev,scratch,pg=R.revision(),c.scratchpad,c.currentPage
    status="REQUESTING"
    return T.request(c,"F "..name,nil,function(data,err)
        if not data then status=err;return reject(c,err) end
        if rev~=R.revision() or scratch~=c.scratchpad or c.currentPage~=pg then status="CANCELLED";return end
        local p={legs={},limits={},company=name,number=r.number}
        local meta={}
        for row in data:gmatch("[^\n]+") do
            local v=T.words(row)
            if v[1]=="W" then
                local w={id=v[2],lat=tonumber(v[4]),lon=tonumber(v[5])}
                if v[3]=="ADEP" then p.origin=w
                elseif v[3]=="ADES" then p.dest=w
                else
                    if v[3]~="DRCT" and v[3]~="DCT" then w.via=v[3] end
                    p.legs[#p.legs+1]=w
                end
            else meta[v[1]]=v[2] end
        end
        T.cycle=meta.DB
        if meta.DB=="MIXED" then status="NAV DATA MISMATCH";return reject(c,status) end
        if not p.origin or not p.dest or p.origin.id~=meta.ADEP or p.dest.id~=meta.ADES
            or (a and a.origin.id~=p.origin.id) then
            status="INVALID ROUTE";return reject(c,status)
        end
        -- Resolve both terminals into a private copy. An obsolete identifier
        -- must never leave the aircraft flying half an imported flight plan.
        local function abort(reason)
            status=reason
            return reject(c,reason)
        end
        local function commit()
            if rev~=R.revision() or scratch~=c.scratchpad or c.currentPage~=pg then status="CANCELLED";return end
            if #p.legs>120 then return abort("ROUTE FULL") end
            if #p.legs==0 then return abort("INVALID ROUTE") end
            status="ROUTE LOADED"
            for _,w in ipairs(p.legs) do if w.gap then status="CHECK DISCONTINUITIES" end end
            if meta.CYCLE and meta.DB and meta.DB~="UNAVAILABLE" and meta.CYCLE~=meta.DB then
                status="CHECK NAV DATA CYCLE"
            end
            file=name;c.scratchpad=""
            if secondary then
                p.number=(r.number or 1)==1 and 2 or 1
                stored=p
            else
                R.replace(p)
                if not a then B777DR_backend_depIcao_in[c.id=="fmsL" and 1 or 2]=p.origin.id end
            end
            if status~="ROUTE LOADED" then reject(c,status) end
            return page(c,secondary and "SECOND" or "RTE1")
        end
        local function arrivals()
            if not (meta.STAR or meta.APP or meta.DESRWY) then
                p.legs[#p.legs+1]=p.dest
                return commit()
            end
            return T.fetch(c,meta.ADES,function(db)
                local app=meta.APP
                if app and not db.APPCH[app] then app=app:gsub("^ILS","I"):gsub("^RNV","R"):gsub("^LOC","L") end
                local rw=meta.DESRWY or (app and app:match("^%a(%d%d[LRC]?)"))
                if rw and rw:sub(1,2)~="RW" then rw="RW"..rw end
                local ok,why=T.apply(c,"arr",db,{proc=meta.STAR,trans=meta.STARTRANS,
                    rw=rw,app=app,atr=meta.APPTRANS},p)
                if not ok then return abort(why) end
                return commit()
            end,abort)
        end
        if not (meta.SID or meta.DEPRWY) then return arrivals() end
        return T.fetch(c,meta.ADEP,function(db)
            local ok,why=T.apply(c,"dep",db,{proc=meta.SID,trans=meta.SIDTRANS,rw=meta.DEPRWY},p)
            if not ok then return abort(why) end
            return arrivals()
        end,abort)
    end)
end

function T.fixTime(r)
    local h=r.hold
    if not h or routeGS<15 then return "----" end
    local p,dist=R.plane(),0
    for _,w in ipairs(r.legs) do
        if not w.gap then
            dist=dist+R.distance(p,w)
            if w==h.fix then
                local elapsed=dist*1852/routeGS
                local wait=0
                if h.efcAt and not h.exit then
                    local period=T.holdPeriod(h)
                    if not period then return "----" end
                    wait=math.max(0,math.ceil((h.efcAt-routeTime-elapsed)/period))*period
                end
                local z=math.floor(((hh or 0)*3600+(mm or 0)*60+(ss or 0)+elapsed+wait)/60+.5)%1440
                return string.format("%02d%02d",math.floor(z/60),z%60),wait
            end
            p=w
        end
    end
    return "----"
end
function T.beforeCommit(d,a)
    if B777DR_backend_repRwy_in and (d.dep or (a and a.dep)) then
        local runway=d.dep and d.dep.rw and d.dep.rw:sub(3) or ""
        B777DR_backend_repRwy_in[1],B777DR_backend_repRwy_in[2]=runway,runway
    end
    if d.switch and a then stored=snapshot(a);stored.number=a.number or 1;d.switch=nil end
    local h=d.hold
    if not h then return end
    if h.exit then d.hold=nil;return end
    if h.ppos then
        local p=R.plane()
        h.fix.lat,h.fix.lon,h.ppos=p.lat,p.lon,nil
        h.entered=true
        local path=T.circuit(h)
        for i=#path,1,-1 do table.insert(d.legs,1,path[i]) end
        d.direct=true
    end
    for _,w in ipairs(d.legs) do if w==h.fix then return end end
    d.hold=nil
end
local function addHold(c,w,i,present)
    local r=R.view()
    if #r.legs+(i and 9 or 10)>120 then return reject(c,"ROUTE FULL") end
    local prev=i and r.legs[i-1]
    local hdg=present and lnTrack or R.bearing((prev and not prev.gap) and prev or R.plane(),w)
    local d=R.amend()
    if not i then table.insert(d.legs,1,w);d.direct=true end
    d.hold={fix=w,course=math.floor(hdg+routeVar+.5)%360,dir="R",
        minutes=(vnAlt or 0)>14000 and 1.5 or 1,ppos=present}
    c.scratchpad=""
    return true
end
register("HOLD",function(pg,id)
    if R.selection(id) then return R.page(1,id,false,false),R.page(1,id,false,true) end
    local l,s=rows()
    local r,a,d=R.view()
    local h=r.hold
    l[1]=line("   "..(d and "MOD " or "ACT ").."RTE "..(r.number or 1).." HOLD")
    s[12]=string.rep("-",24)
    if not h then
        for i=1,math.min(5,#r.legs) do
            local w=r.legs[i]
            if not w.gap then l[2*i+1]=line(w.id) end
        end
        s[12]=line(" HOLD AT");l[13]=line("*****","PPOS>")
    else
        s[2]=line(" FIX","SPD/ALT ")
        l[3]=line(h.fix.id,B777VN and B777VN.label(r,a,d,h.fix) or "")
        s[4]=line(" QUAD/RADIAL","ENTRY ")
        l[5]=line(h.quad or "---/---",h.lastEntry or T.holdEntry(h))
        s[6]=line(" INBD CRS/DIR","FIX ETA ")
        l[7]=line(string.format("%03d",h.course==0 and 360 or h.course)..string.char(96).."/"..h.dir,T.fixTime(r).."Z")
        s[8]=line(" LEG TIME","EFC TIME ")
        l[9]=line(h.nm and "---" or string.format("%.1f MIN",T.holdMinutes(h)),h.efc or "----")
        s[10]=line(" LEG DIST")
        l[11]=line(h.nm and string.format("%.1f NM",h.nm) or "---")
        l[13]=line(d and "<ERASE" or "<LEGS",h.exit and "EXIT ARMED" or "EXIT HOLD>")
    end
    return l,s
end)
local function hold(c,k,i)
    local r,a,d=R.view()
    if not a then return reject(c,"NO ACTIVE ROUTE") end
    local z=c.scratchpad
    if not r.hold then
        if k=="R6" then local p=R.plane();p.id="PPOS";return addHold(c,p,nil,true) end
        if k=="L6" then
            for j,w in ipairs(r.legs) do if w.id==z and not w.virtual and not w.ray then return addHold(c,w,j) end end
            return R.resolve(c,false,function(p,w)return addHold(p,w)end)
        end
        if k:sub(1,1)=="L" and r.legs[i] and not r.legs[i].gap then c.scratchpad=r.legs[i].id;return true end
        return reject(c)
    end
    if k=="L6" then if d then R.erase() end;return page(c,"LEGS") end
    local h=copy(r.hold)
    if k=="L2" then
        local q,b=z:match("^([NSEW]*)/(%d%d%d)$")
        local compass={N=0,NE=45,E=90,SE=135,S=180,SW=225,W=270,NW=315}
        b=tonumber(b)
        if not b or b>360 or (q~="" and not compass[q]) then return reject(c) end
        if q~="" then
            local angle=(compass[q]-b+180)%360-180
            if math.abs(angle)>90 then return reject(c) end
            if angle~=0 then h.dir=angle<0 and "R" or "L" end
        end
        h.course,h.quad=(b+180)%360,z
    elseif k=="L3" then
        local num,dir=z:match("^(%d%d%d)/([LR])$")
        if z:match("^%d%d%d$") then num=z end
        if z:match("^/?[LR]$") then dir=z:sub(-1) end
        if not (num or dir) or (num and tonumber(num)>360) then return reject(c) end
        h.course,h.dir=tonumber(num) or h.course,dir or h.dir
        local bearing=(h.course+180)%360
        local side=(bearing+(h.dir=="R" and -45 or 45))%360
        local quadrant=({"N","NE","E","SE","S","SW","W","NW"})[math.floor(side/45+.5)%8+1]
        h.quad=quadrant..string.format("/%03d",bearing==0 and 360 or bearing)
    elseif k=="L4" or k=="L5" then
        local n=tonumber(z)
        if not n or not (z:match("^%d%d?$") or z:match("^%d?%d?%.%d$")) or
            n<.5 or n>(k=="L4" and 9.9 or 99.9) then return reject(c) end
        h.fixed=true
        if k=="L4" then h.minutes=n;h.nm=nil else h.nm=n end
    elseif k=="R4" then
        if z=="DELETE" then h.efc,h.efcAt=nil,nil
        else
            if not z:match("^%d%d%d%d$") or tonumber(z:sub(1,2))>=24 or tonumber(z:sub(3))>=60 then return reject(c) end
            h.efc=z
            local delta=(tonumber(z:sub(1,2))-(hh or 0))*3600+(tonumber(z:sub(3))-(mm or 0))*60-(ss or 0)
            h.efcAt=routeTime+delta%86400
        end
    elseif k=="R1" then
        for j,w in ipairs(r.legs) do if w==h.fix then return B777VN.entry(c,j) end end
        return reject(c)
    elseif k=="R6" then h.exit=not h.exit
    else return reject(c) end
    R.amend().hold=h;c.scratchpad=""
    return true
end
function T.extra(c,k,i)
    local name=c.currentPage
    local r,a,d=R.view()
    if name=="ALTN" or name=="DIVERT" then return altn(c,k,i) end
    if name=="HOLD" then return hold(c,k,i) end
    if name=="FMCCOMM" then
        if k=="L1" or k=="R1" then return loadPlan(c) end
        if k=="L6" then return page(c,"RTE1") end
        if k=="R6" then return page(c,"ALTN") end
        return reject(c)
    end
    if name=="SECOND" then
        if k=="L6" then return page(c,"RTE1") end
        if k=="L3" or k=="R1" then return loadPlan(c,true) end
        if k=="R6" then
            if not stored then return page(c,"FMCCOMM") end
            if d then return reject(c,"MOD ROUTE EXISTS") end
            local p=snapshot(stored);p.switch=true
            if simDR_onGround==0 then p.direct=true end
            R.replace(p)
            return page(c,"LEGS")
        end
        return reject(c)
    end
    if name=="DEPARRINDEX" and k=="L4" and stored then return page(c,"SECOND") end
    if (name=="RTE1" or name=="LEGS") and a and not d and k=="L6" then return page(c,"SECOND") end
    if name=="RTE1" and c.pgNo==1 then
        if k=="L3" or k=="L5" then return page(c,"FMCCOMM") end
        if k=="R3" then return loadPlan(c) end
        if k=="R5" then return page(c,"ALTN") end
        if k=="R4" and a and not d then
            stored=snapshot(a);stored.number=(a.number or 1)==1 and 2 or 1
            return page(c,"SECOND")
        end
    end
    return false
end
