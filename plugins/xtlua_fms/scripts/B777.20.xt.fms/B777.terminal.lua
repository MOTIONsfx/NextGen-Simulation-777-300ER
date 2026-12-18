-- Local X-Plane navigation data. A single transport is shared by both CDUs.
-- Only the response to a matching request and chunk can change page state.
local R=B777Route
local T=setmetatable({cache={},views={}},{})
R.terminal=T
fmcQuery=find_dataref("Strato/777/native/v1/fmc_in")
fmcReply=find_dataref("Strato/777/native/v1/fmc_out")
local serial,job,order=0,nil,{}
local function reject(c,msg)
    c:notify("advs",msg or "INVALID ENTRY")
    return true
end
local function gotoPage(c,page)
    fmsFunctions.setpage(c,page)
    return true
end
local function words(s)
    local v={}
    for x in s:gmatch("%S+") do v[#v+1]=x end
    return v
end
local function line(l,r)
    l,r=l or "",r or ""
    return l:sub(1,math.max(0,24-#r))..string.rep(" ",math.max(0,24-#l-#r))..r:sub(1,24)
end
local function rows()
    local l,s={},{}
    for i=1,13 do l[i],s[i]=line(),line() end
    return l,s
end
local function request(c,text,ref,callback)
    if job then return reject(c,"FMC BUSY") end
    serial=serial%15000000+1
    job={c=c,start=routeTime,chunk=0,buf={},callback=callback}
    fmcQuery[0]=0
    fmcQuery[1],fmcQuery[2],fmcQuery[3]=0,ref and ref.lat or 0,ref and ref.lon or 0
    for i=1,48 do fmcQuery[3+i]=text:byte(i) or 0 end
    fmcQuery[0]=serial
    return true
end
local function finish(data,err)
    local j=job
    job=nil;fmcQuery[0]=0
    if data and data:sub(1,1)=="!" then err=data:sub(2);data=nil end
    j.callback(data,err)
end
function T.update()
    if updateFmcRadios then
        local _,active=R.view()
        updateFmcRadios(active)
    end
    local j=job
    if not j then return end
    if routeTime-j.start>18 or routeTime<j.start then return finish(nil,"NAV DATA UNAVAILABLE") end
    if fmcReply[0]~=serial or fmcReply[1]~=j.chunk then return end
    local n=fmcReply[2]
    if n<1 or n>2000000 then return finish(nil,"NAV DATA ERROR") end
    local count=math.min(1851,n-j.chunk*1851)
    local b={}
    for i=0,math.ceil(count/3)-1 do
        local x=fmcReply[i+3]
        b[i+1]=string.char(x%256,math.floor(x/256)%256,math.floor(x/65536)%256)
    end
    j.buf[#j.buf+1]=table.concat(b):sub(1,count)
    j.chunk=j.chunk+1
    if j.chunk*1851>=n then return finish(table.concat(j.buf)) end
    fmcQuery[1]=j.chunk
end
function T.reset()
    T.resetGuidance()
    job=nil;fmcQuery[0]=0
    T.cycle=nil
    if resetFmcRadios then resetFmcRadios() end
    T.views={};T.via=nil;T.errors={}
    if T.resetExtra then T.resetExtra() end
end
local function parse(data)
    local db={SID={},STAR={},APPCH={},runways={},loc={}}
    for row in data:gmatch("[^\n]+") do
        local v=words(row)
        if v[1]=="L" then
            db.loc[v[2]]={frequency=tonumber(v[3]),course=tonumber(v[4])}
        elseif v[1]=="R" then
            db.runways[v[2]]={id=v[2],lat=tonumber(v[3]),lon=tonumber(v[4])}
        elseif #v==16 and db[v[1]] then
            local list=db[v[1]]
            local p=list[v[3]] or {legs={},rw={},trans={}}
            list[v[3]]=p
            local t=v[4]
            local role="main"
            if v[1]=="APPCH" then
                if v[2]=="A" then role="trans" end
            elseif t:match("^RW%d%d") or t=="ALL" then role="rw"
            elseif t~="_" then role="trans" end
            if role~="main" then p[role][t]=true end
            local x={name=v[5],path=v[6],lat=tonumber(v[7]),lon=tonumber(v[8]),
                code=v[9],a=tonumber(v[10]),b=tonumber(v[11]),speed=tonumber(v[12]),
                missed=v[13]=="1",role=role,t=t,turn=v[15],length=v[16],
                course=tonumber(v[14])>=0 and tonumber(v[14])/10 or nil}
            p.legs[#p.legs+1]=x
        end
    end
    return db
end
local function fetch(c,apt,callback,onError)
    if T.cache[apt] then callback(T.cache[apt]);return true end
    if job then return reject(c,"FMC BUSY") end
    T.errors[apt]=nil
    return request(c,"P "..apt,nil,function(data,err)
        if not data then
            T.errors[apt]=err
            if onError then return onError(err) end
            return reject(c,err)
        end
        local db=parse(data)
        if #order>=6 then T.cache[table.remove(order,1)]=nil end
        order[#order+1]=apt;T.cache[apt]=db
        callback(db)
    end)
end
local function match(pattern,rw)
    return pattern=="ALL" or pattern==rw or (pattern:sub(5)=="B" and
        pattern:sub(1,4)==rw:sub(1,4) and (rw:sub(5)=="L" or rw:sub(5)=="R"))
end
local function allowed(p,rw)
    if not p or not rw or not next(p.rw) then return true end
    for k in pairs(p.rw) do if match(k,rw) then return true end end
    return false
end
local function runway(id)
    local n=id and id:match("^%a(%d%d[LRC]?)")
    return n and "RW"..n or nil
end
local function approach(id)
    local names={I="ILS",R="RNV",L="LOC",V="VOR",N="NDB",G="GPS",X="LDA",D="VOR"}
    return (names[id:sub(1,1)] or id:sub(1,1))..id:sub(2)
end
local function copy(x)
    local y={}
    for k,v in pairs(x or {}) do y[k]=v end
    return y
end
local function same(a,b)
    return a and b and not a.gap and not b.gap and a.id==b.id and R.distance(a,b)<.1
end
local function limit(x,phase)
    local lo,hi=0,50000
    if x.a>0 and x.a<=43100 then
        if x.code=="B" and x.b>0 then lo,hi=math.min(x.a,x.b),math.max(x.a,x.b)
        elseif x.code=="-" then hi=x.a
        elseif x.code=="+" or x.code=="H" or x.code=="J" then lo=x.a
        elseif x.code=="_" or x.code=="I" or x.code=="G" then lo,hi=x.a,x.a end
    end
    local spd=(x.speed>=100 and x.speed<=330) and x.speed or 0
    if lo~=0 or hi~=50000 or spd>0 then return {lo=lo,hi=hi,spd=spd,phase=phase} end
end
-- Build a new list before changing the draft. Never invent a direct leg to
-- stand in for a radar vector, course reversal, arc or unresolved station.
local function procedure(out,limits,p,name,rw,tr,side,app)
    if not p then return end
    local function gap()
        if not out[#out] or not out[#out].gap then out[#out+1]={gap=true,side=side} end
    end
    local roles=side=="dep" and {"rw","main","trans"} or {"trans","main","rw"}
    for _,role in ipairs(roles) do
        for _,x in ipairs(p.legs) do
            if x.role==role and (role=="main" or (role=="trans" and tr==x.t) or
                (role=="rw" and ((rw and match(x.t,rw)) or x.t=="ALL"))) then
                if app and x.missed then return end
                if x.path~="IF" and x.path~="TF" and x.path~="DF" and x.path~="CF" then gap()
                elseif x.name=="_" or math.abs(x.lat)>90 or math.abs(x.lon)>180 then gap()
                else
                    local w={id=x.name,lat=x.lat,lon=x.lon,side=side,via=name,approach=app}
                    local last=out[#out]
                    if same(last,w) then w=last
                    else
                        if x.path=="IF" and last and not last.gap then gap() end
                        out[#out+1]=w
                    end
                    if app then w.approach=true end
                    limits[w]=limit(x,side=="dep" and 1 or 2) or limits[w]
                    if app and x.name:match("^RW%d") then return end
                end
            end
        end
    end
end
local function apply(c,side,db,sel,import)
    local r,active=R.view()
    if import then r=import end
    if not import and side=="dep" and active and simDR_onGround==0 then return reject(c,"INVALID ENTRY") end
    local part,limits={},copy(r.limits)
    local dep=side=="dep"
    local run=sel.rw
    if run and not db.runways[run] then return false,"NOT IN DATABASE" end
    local list=dep and db.SID or db.STAR
    local p=list[sel.proc]
    if sel.proc and (not p or not allowed(p,run)) then return false,"INVALID ENTRY" end
    if sel.trans and (not p or not p.trans[sel.trans]) then return false,"INVALID TRANSITION" end
    local app=sel.app and db.APPCH[sel.app]
    if sel.app and (not app or (run and runway(sel.app) and runway(sel.app)~=run)) then return false,"INVALID APPROACH" end
    if sel.atr and (not app or not app.trans[sel.atr]) then return false,"INVALID TRANSITION" end
    if p then procedure(part,limits,p,sel.proc,run,sel.trans,side) end
    if not dep then
        if sel.app then
            procedure(part,limits,db.APPCH[sel.app],approach(sel.app),run,sel.atr,side,true)
        elseif run then
            local w=copy(db.runways[run]);w.side=side;w.via="DIRECT"
            if not same(part[#part],w) then part[#part+1]=w end
        end
    end
    local core={}
    for _,w in ipairs(r.legs)do
        if w.side==side then limits[w]=nil
        elseif not (not dep and w==r.legs[#r.legs] and same(w,r.dest) and #part>0) then
            core[#core+1]=w
        end
    end
    local a,b=dep and part or core,dep and core or part
    local joined={}
    for _,w in ipairs(a) do joined[#joined+1]=w end
    for i,w in ipairs(b) do
        local last=joined[#joined]
        if i==1 and same(last,w) then
            if dep then joined[#joined]=w;limits[w]=limits[w] or limits[last]
            else limits[last]=limits[last] or limits[w] end
        elseif not (w.gap and last and last.gap) then
            if i==1 and last and not last.gap and not w.gap and
               ((not dep and (sel.proc or sel.app)) or (dep and w.side=="arr")) then
                joined[#joined+1]={gap=true,side=side}
            end
            joined[#joined+1]=w
        end
    end
    if #joined>120 then return false,"ROUTE FULL" end
    local d=import or R.amend()
    sel.threshold=db.runways[run]
    sel.ils=db.loc[sel.app]
    sel.missed=app and T.missedPlan(app,sel.threshold,limit) or nil
    d.legs,d.limits,d[side]=joined,limits,sel
    if not dep and d.missed then d.missed,d.top,d.hold=nil,nil,nil end
    if import then return true end
    if dep and run and not active and B777DR_backend_repRwy_in then
        B777DR_backend_repRwy_in[c.id=="fmsL" and 1 or 2]=run:sub(3)
    end
    if part[1] and part[1].gap then reject(c,"DISCONTINUITY") end
    c.scratchpad="";c.targetpgNo=1
    return true
end
local function open(c,dep,id,preview)
    if not id or not id:match("^%w%w%w%w$") then return reject(c,"INVALID ENTRY") end
    if job and not T.cache[id] then return reject(c,"FMC BUSY") end
    T.views[c.id]={apt=id,side=dep and "dep" or "arr",preview=preview}
    c.scratchpad=""
    gotoPage(c,dep and "DEPARTURES" or "ARRIVALS")
    return fetch(c,id,function()end)
end
function T.depart(c)
    local r,active=R.view()
    if active and simDR_onGround==0 and r.dest then return open(c,false,r.dest.id) end
    if r.origin and (active or c.currentPage=="RTE1" or c.currentPage=="LEGS") then
        return open(c,true,r.origin.id)
    end
    return gotoPage(c,"DEPARRINDEX")
end
local function sorted(t)
    local a={}
    for k in pairs(t) do a[#a+1]=k end
    table.sort(a)
    return a
end
local function choices(v,db,s)
    local left,right={},{}
    local dep=v.side=="dep"
    local procs=dep and db.SID or db.STAR
    local function add(t,field,k,label,selected,head)
        t[#t+1]={field=field,value=k,label=label,selected=selected,head=head}
    end
    local function branch(t,k,tr,p,label,field,tf)
        add(t,field,k,label,true)
        if tr then add(t,tf,tr,tr,true,"TRANS")
        else
            for i,x in ipairs(sorted(p.trans)) do add(t,tf,x,x,false,i==1 and "TRANS" or nil) end
        end
    end
    if s.proc and procs[s.proc] then branch(left,s.proc,s.trans,procs[s.proc],s.proc,"proc","trans")
    else
        for _,k in ipairs(sorted(procs)) do
            if allowed(procs[k],s.rw) then add(left,"proc",k,k) end
        end
    end
    if not dep and s.app and db.APPCH[s.app] then
        branch(right,s.app,s.atr,db.APPCH[s.app],approach(s.app),"app","atr")
    else
        if not dep and not s.rw then
            for _,k in ipairs(sorted(db.APPCH)) do
                local rw=runway(k)
                if (not rw or db.runways[rw]) and allowed(procs[s.proc],rw) then
                    add(right,"app",k,approach(k))
                end
            end
        end
        local start=true
        for _,k in ipairs(sorted(db.runways)) do
            if (not s.rw or k==s.rw) and allowed(procs[s.proc],k) then
                add(right,"rw",k,k:sub(3),k==s.rw,start and "RUNWAYS" or nil)
                start=false
            end
        end
    end
    return left,right,math.max(1,math.ceil(math.max(#left,#right)/5))
end
local function context(id)
    local v=T.views[id]
    if not v then return end
    local r,a=R.view()
    local apt=v.side=="dep" and r.origin or r.dest
    if not v.preview and (not apt or apt.id~=v.apt) then return end
    local s=v.preview and (v.sel or {}) or r[v.side] or {}
    return v,T.cache[v.apt],s,a and a[v.side]
end
local function display(pg,id)
    local l,s=rows()
    local v,db,sel,act=context(id)
    if not v then l[1]=line("  RESELECT AIRPORT");l[13]=line("<INDEX");return l,s,1 end
    local dep=v.side=="dep"
    l[1]=line("   "..v.apt..(dep and " DEPARTURES" or " ARRIVALS"))
    local _,_,_,exec=R.view()
    l[13]=line(exec and not v.preview and "<ERASE" or "<INDEX","ROUTE>")
    s[12]=string.rep("-",24)
    if not db then l[5]=line("  "..(T.errors[v.apt] or "LOADING NAV DATA"));return l,s,1 end
    local left,right,pages=choices(v,db,sel)
    pg=math.min(pg,pages)
    s[1]=line("",pg.."/"..pages)
    for j=1,5 do
        local n=(pg-1)*5+j
        local a,b=left[n],right[n]
        local function mark(x)
            return x and x.selected and (act and act[x.field]==x.value and "<ACT>" or "<SEL>") or ""
        end
        l[2*j+1]=line((a and (a.label..mark(a))) or (#left==0 and j==1 and "NONE" or ""),
            b and (mark(b)..b.label) or "")
        s[2*j]=line(" "..((a and a.head) or (j==1 and (dep and "SIDS" or "STARS")) or ""),
            ((b and b.head) or (j==1 and (dep and "RUNWAYS" or "APPROACHES")) or "").." ")
    end
    return l,s,pages
end
local function register(name,fn)
    local p=createPage(name)
    function p:getPage(pg,id) local l=fn(pg,id);return l end
    function p:getSmallPage(pg,id) local _,s=fn(pg,id);return s end
    function p:getNumPages(id) local _,_,n=fn(1,id);return n or 1 end
    fmsPages[name]=p;fmsFunctionsDefs[name]={}
end
register("DEPARTURES",display)
register("ARRIVALS",display)
register("DEPARRINDEX",function()
    local r,a=R.view()
    local l,s=rows()
    l[1]=line("      DEP/ARR INDEX")
    s[2]=line(a and "      RTE 1 (ACT)" or "         RTE 1")
    if r.origin then l[3]=line("<DEP      "..r.origin.id,"ARR>") end
    if r.dest then l[5]=line("          "..r.dest.id,"ARR>") end
    if T.indexExtra then T.indexExtra(l,s) end
    s[12]=line(" DEP     OTHER","ARR ")
    l[13]=line("<----","---->")
    return l,s
end)
local function choose(c,key,row)
    local v,db,sel=context(c.id)
    local r,_,_,exec=R.view()
    if key=="L6" then
        if v and not v.preview and exec then R.erase() end
        return gotoPage(c,"DEPARRINDEX")
    end
    if key=="R6" then return gotoPage(c,"RTE1") end
    if not v or not db then return reject(c,"NAV DATA UNAVAILABLE") end
    local left,right=choices(v,db,sel)
    local x=(key:sub(1,1)=="L" and left or right)[(c.pgNo-1)*5+row]
    if not x or (c.scratchpad~="" and c.scratchpad~="DELETE") then return reject(c) end
    if c.scratchpad=="DELETE" and not x.selected then return reject(c,"INVALID DELETE") end
    local s=copy(sel)
    if x.selected then s[x.field]=nil else s[x.field]=x.value end
    if x.field=="proc" then s.trans=nil end
    if x.field=="app" then s.atr=nil;s.rw=runway(s.app) end
    if v.preview then v.sel=s;c.targetpgNo=1;c.scratchpad="";return true end
    local ok,err=apply(c,v.side,db,s)
    return ok or reject(c,err)
end
-- The route page has one row per airway/procedure. LEGS retains every fix.
function T.segments(r)
    local out={}
    for i=R.firstVisible(r),#r.legs do
        local w=r.legs[i]
        local last=out[#out]
        if w.via and w.via~="DIRECT" and last and not last.gap and last.via==w.via then
            last.last=i;last.w=w
        else
            out[#out+1]={first=i,last=i,w=w,via=w.via,gap=w.gap}
        end
    end
    return out
end
function T.index(r,i)
    local x=T.segments(r)[i]
    return x and x.first or #r.legs+1
end
local function airway(c,i)
    local text=c.scratchpad
    local r=R.view()
    local prev=r.legs[i-1]
    if text=="DELETE" and T.via then T.via=nil;c.scratchpad="";return true end
    if text=="DIRECT" and r.legs[i] and not r.legs[i].gap then
        local d=R.amend();local w=copy(d.legs[i]);w.via=nil
        if d.limits then d.limits[w]=d.limits[d.legs[i]] end
        d.legs[i]=w;c.scratchpad="";return true
    end
    if not prev or prev.gap or prev.ray or not text:match("^%w+$") or #text>10 then return reject(c) end
    T.via={name=text,index=i,rev=R.revision(),id=c.id}
    c.scratchpad=""
    return true
end
local function exitFix(c,i)
    local via=T.via
    if via.id~=c.id then return reject(c,"FMC BUSY") end
    local r=R.view()
    local prev=r.legs[i-1]
    local text=c.scratchpad
    if text=="DELETE" then T.via=nil;c.scratchpad="";return true end
    if not text:match("^%w+$") or #text>5 or not prev then return reject(c) end
    return request(c,"A "..prev.id.." "..via.name.." "..text,prev,function(data,err)
        if via~=T.via or via.rev~=R.revision() or c.scratchpad~=text or c.currentPage~="RTE1" then return end
        if not data then return reject(c,err) end
        local add={}
        for row in data:gmatch("[^\n]+") do
            local v=words(row)
            add[#add+1]={id=v[1],lat=tonumber(v[2]),lon=tonumber(v[3]),via=via.name}
        end
        local tail=i
        for j=i,#r.legs do if same(add[#add],r.legs[j]) then tail=j+1;break end end
        if tail==i and r.legs[i] and not r.legs[i].gap then add[#add+1]={gap=true} end
        if #r.legs+#add-(tail-i)>120 then return reject(c,"ROUTE FULL") end
        local d=R.amend()
        if tail>i and d.limits then d.limits[add[#add]]=d.limits[d.legs[tail-1]] end
        for j=i,tail-1 do table.remove(d.legs,i) end
        for j=#add,1,-1 do table.insert(d.legs,i,add[j]) end
        T.via=nil;c.scratchpad=""
    end)
end
function T.key(c,key,row)
    local r=R.view()
    if c.currentPage=="ALTN" and R.selection(c.id) then return false end
    local custom=c.currentPage=="ALTN" or c.currentPage=="DEPARTURES" or c.currentPage=="ARRIVALS" or c.currentPage=="NAVRAD" or c.currentPage=="HOLD"
    if custom and key=="del" and c.scratchpad=="" then c.scratchpad="DELETE";return true end
    if custom and key=="clear" and c.scratchpad=="DELETE" then c.scratchpad="";return true end
    if key=="exec" and job then return reject(c,"FMC BUSY") end
    if T.via and T.via.rev~=R.revision() then T.via=nil end
    if key=="exec" and T.via then return reject(c,"INVALID ENTRY") end
    if not row then return false end
    local page=c.currentPage
    if T.extra and T.extra(c,key,row) then return true end
    if page=="DEPARRINDEX" then
        if key=="L1" or key=="R1" then return open(c,key=="L1",r.origin and r.origin.id,key=="R1") end
        if key=="R2" then return open(c,false,r.dest and r.dest.id) end
        if row==6 then return open(c,key=="L6",c.scratchpad,true) end
        return reject(c)
    end
    if page=="DEPARTURES" or page=="ARRIVALS" then return choose(c,key,row) end
    if page=="RTE1" and c.pgNo==1 and key=="L2" then
        if not r.origin then return reject(c) end
        local s=c.scratchpad:gsub("^RW","")
        if s=="" and r.dep and r.dep.rw then c.scratchpad=r.dep.rw:sub(3);return true end
        if s~="DELETE" and not s:match("^%d%d[LRC]?$") then return reject(c) end
        local rev=R.revision()
        return fetch(c,r.origin.id,function(db)
            if R.revision()~=rev or c.currentPage~="RTE1" or s~=c.scratchpad:gsub("^RW","") then return end
            local sel=copy(r.dep);sel.rw=nil
            if s~="DELETE" then sel.rw="RW"..s end
            local ok,err=apply(c,"dep",db,sel)
            if not ok then reject(c,err) end
        end)
    end
    if page=="RTE1" and c.pgNo>=2 and row<6 then
        local j=(c.pgNo-2)*5+row
        if j>#T.segments(r)+1 then return reject(c) end
        local i=T.index(r,j)
        if key:sub(1,1)=="L" then return airway(c,i) end
        if T.via and T.via.index==i then return exitFix(c,i) end
    end
    return false
end
T.reject,T.page,T.request,T.rows,T.line,T.words,T.register=reject,gotoPage,request,rows,line,words,register
T.copy,T.open,T.fetch,T.apply=copy,open,fetch,apply
T.busy=function() return job~=nil end
T.errors={}
