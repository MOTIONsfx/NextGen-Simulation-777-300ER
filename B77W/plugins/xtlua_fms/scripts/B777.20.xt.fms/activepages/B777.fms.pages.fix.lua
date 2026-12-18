-- FCOM 11.42.31-33, standard two-page FIX INFO option.
local R=B777Route
local T=R.terminal
local fixes={}
local radius=3440.065
local rad,cos,sin=math.rad,math.cos,math.sin
fixSymbols=find_dataref("Strato/777/fmc/route/fixes")
local function pack(s,i)
    return (s:byte(i) or 0)*65536+(s:byte(i+1) or 0)*256+(s:byte(i+2) or 0)
end
local function publish(pg)
    local i=(pg-1)*12
    local f=fixes[pg]
    fixSymbols[i]=0
    if not f then return end
    fixSymbols[i+1],fixSymbols[i+2]=f.lat,f.lon
    fixSymbols[i+3],fixSymbols[i+4]=pack(f.id,1),pack(f.id,4)
    for j=1,3 do
        local e=f[j] or {}
        fixSymbols[i+3+2*j]=e.course and (e.course-routeVar)%360 or -1
        fixSymbols[i+4+2*j]=e.nm or 0
    end
    fixSymbols[i]=1
end
function R.resetFixes()
    fixes={};publish(1);publish(2)
end
local function definition(f,b,nm)
    return f.id..string.format("%03d/%.1f",b,nm)
end
function R.offsetFix(s,r)
    local id,b,nm=s:match("^([A-Z0-9]+)(%d%d%d)/(%d+%.?%d?)$")
    b,nm=tonumber(b),tonumber(nm)
    if not id or b>360 or nm<=0 or nm>511 then return end
    for pg=1,2 do
        local f=fixes[pg]
        if f and f.id==id then
            local point=R.forward(f,b-routeVar,nm)
            for n=1,99 do
                point.id=id:sub(1,3)..string.format("%02d",n)
                local used=false
                for _,w in ipairs(r.legs) do if w.id==point.id then used=true;break end end
                if not used then return point end
            end
        end
    end
end
-- Intersect a great-circle segment with a small circle or forward radial.
-- Return the nearest crossing, in route order. Stop at an open gap.
local function crossing(f,e)
    local _,r=R.view()
    if not r or (e.course and e.nm) then return end
    local a,total=R.plane(),0
    for _,w in ipairs(r.legs) do
        if w.gap or w.ray then return end
        local length=R.distance(a,w)/radius
        if length>1e-7 then
            local cog=R.bearing(a,w)
            local d=R.distance(a,f)/radius
            local delta=rad(R.bearing(a,f)-cog)
            local along=math.atan2(sin(d)*cos(delta),cos(d))
            local cross=math.asin(math.min(1,math.max(-1,sin(d)*sin(delta))))
            local x
            if e.nm then
                local arc=e.nm/radius
                if math.abs(cross)<=arc then
                    local offset=math.acos(math.min(1,cos(arc)/cos(cross)))
                    x=along-offset
                    if x<0 then x=along+offset end
                end
            else
                local function side(p)
                    return sin(R.distance(f,p)/radius)*sin(rad(R.bearing(f,p)-e.course+routeVar))
                end
                local first,last=side(a),side(w)
                if first*last<=0 and math.abs(first-last)>1e-9 then
                    x=math.atan2(math.abs(first)*sin(length),math.abs(last)+math.abs(first)*cos(length))
                end
            end
            if x and x>=0 and x<=length then
                local p=R.forward(a,cog,x*radius)
                local b=(R.bearing(f,p)+routeVar)%360
                local nm=R.distance(f,p)
                if nm<=511 and (not e.course or cos(rad(b-e.course))>.9999) then
                    return total+x*radius,b,nm
                end
            end
            total=total+length*radius
        end
        a=w
    end
end
local function bearingText(b)
    if not b then return "---" end
    return string.format("%03d",(math.floor(b+.5)-1)%360+1)
end
local function distText(d)return d and string.format("%.1f",d) or "---.-" end
local function estimate(d)
    if not d then return "" end
    local eta="----"
    if routeGS>20 then
        local m=math.floor((hh or 0)*60+(mm or 0)+d*1852/routeGS/60+.5)%1440
        eta=string.format("%02d%02d",math.floor(m/60),m%60)
    end
    return string.format("%sZ %4.0f",eta,d)
end
T.register("FIX",function(pg,id)
    if R.selection(id) then return R.page(1,id,false,false),R.page(1,id,false,true),2 end
    local l,s=T.rows()
    local f=fixes[pg]
    l[1]=T.line("        FIX INFO");s[1]=T.line("",pg.."/2")
    s[2]=T.line(" FIX","BRG/DIS FR ")
    local from=""
    if f then
        local p=R.plane()
        from=bearingText(R.bearing(f,p)+routeVar).."/"..distText(R.distance(f,p))
    end
    l[3]=T.line(f and f.id or "-----",from)
    s[4]=T.line(" BRG/DIS","ETA   DTG ")
    for j=1,3 do
        local e=f and f[j]
        if e then
            local d,b,nm=crossing(f,e)
            l[3+2*j]=T.line(bearingText(e.course or b).."/"..distText(e.nm or nm),estimate(d))
        elseif f then l[3+2*j]=T.line("---/---.-") end
    end
    s[12]=string.rep("-",24)
    l[13]=T.line("<INDEX",f and "ERASE FIX>" or "")
    return l,s,2
end)
function R.fixKey(c,k,row)
    local pg=c.pgNo
    local f=fixes[pg]
    local t=c.scratchpad
    if k=="del" and t=="" then c.scratchpad="DELETE";return true end
    if k=="clear" and t=="DELETE" then c.scratchpad="";return true end
    if not row then return false end
    if k=="L6" then return T.page(c,"INITREF") end
    if k=="R6" or (k=="L1" and t=="DELETE") then
        fixes[pg]=nil;publish(pg);c.scratchpad="";return true
    end
    if k=="L1" then
        if t=="" then c.scratchpad=f and f.id or "";return true end
        return R.resolve(c,false,function(unit,p)
            fixes[pg]=p;publish(pg);unit.scratchpad="";return true
        end)
    end
    if not f or k:sub(1,1)~="L" or row>4 then return T.reject(c) end
    local j=row-1
    if t=="" then
        local e=f[j]
        if not e then return T.reject(c) end
        local _,b,nm=crossing(f,e)
        b,nm=e.course or b,e.nm or nm
        if not b or not nm then return T.reject(c,"NO INTERSECTION") end
        c.scratchpad=definition(f,math.floor(b+.5),nm)
        return true
    elseif t=="DELETE" then f[j]=nil
    else
        local course,dist=t:match("^(%d*)/(%d+%.?%d?)$")
        if t:match("^%d%d%d/?$") then course=t:sub(1,3) end
        local b,nm=tonumber(course),tonumber(dist)
        if (not b and not nm) or (b and (#course~=3 or b>360)) or
           (nm and (nm<=0 or nm>511 or dist:sub(-1)==".")) then return T.reject(c) end
        f[j]={course=b,nm=nm}
    end
    publish(pg);c.scratchpad="";return true
end
