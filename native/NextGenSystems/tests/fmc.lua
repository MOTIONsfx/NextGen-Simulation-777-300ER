-- Offline only. Load the actual x64 plugin against a local XPLM test double.
local ffi=require("ffi")
if arg[5]=="--fixture" then
    -- Invented geography and records for the parser. Never write to a simulator.
    local root=assert(os.getenv("NG_TEST_SIM_ROOT"))
    assert(root:match("/test%-sim$"))
    local function put(path,body)
        if path:match("earth_") then body="I\n1200 Version - data cycle 9913, test fixture\n"..body end
        local file=assert(io.open(root.."/"..path,"w"));file:write(body);file:close()
    end
    local function leg(group,kind,id,trans,fix,term,code,a,b,spd,ils)
        local fields={group..":010",kind,id,trans,fix,"ZZ","P","C","","","",term,"",ils or "",
            "","","","","","",ils and "2840" or "","",code or "",a or "",b or "","",spd and "-" or "",spd or "","",";"}
        if term=="CA" then fields[9]="  M ";fields[21]="2840" end
        if term=="HM" then fields[10]="R";fields[21]="2810";fields[22]="T010" end
        return table.concat(fields,",").."\n"
    end
    local fixes={}
    for i,name in ipairs({"SSTIK","PORTE","CHAWZ","CAATE","AMAKR","QUINN","SIDBY","AXMUL"}) do
        fixes[#fixes+1]=string.format("%f -122.0 %s ENRT ZZ 0\n",37+i*.1,name)
    end
    put("Custom Data/earth_fix.dat",table.concat(fixes).."37.1 -122.3 VIKYU ENRT ZZ 0\n")
    put("Custom Data/earth_awy.dat","PORTE ZZ 11 CHAWZ ZZ 11 F 1 000 999 T257\nCHAWZ ZZ 11 CAATE ZZ 11 F 1 000 999 T257-T258\n")
    put("Custom Data/earth_nav.dat","4 37 -122 0 11170 20 284 ITST KSFO ZZ 28R\n")
    put("Custom Data/CIFP/KSFO.dat","RWY:RW01L,;N37000000,W122000000,\nRWY:RW28R,;N37000000,W122000000,\n"..
        leg("SID","1","SSTIK5","RW01L","","VA")..leg("SID","1","SSTIK5","RW01L","SSTIK","DF")..
        leg("SID","2","SSTIK5","","PORTE","TF","-","10000")..
        leg("STAR","1","BDEGA4","AMAKR","AMAKR","IF")..leg("STAR","2","BDEGA4","","QUINN","TF","B","FL280","FL240","280")..
        leg("APPCH","A","I28R","SIDBY","SIDBY","IF")..leg("APPCH","I","I28R","","AXMUL","CF")..
        leg("APPCH","I","I28R","","RW28R","CF",nil,nil,nil,nil,"ITST")..
        leg("APPCH","I","I28R","","","CA","+","00420")..
        leg("APPCH","I","I28R","","VIKYU","CF","+","03000")..
        leg("APPCH","I","I28R","","VIKYU","HM"))
    local plan="I\n1100 Version\nADEP KLAX\nADES KSFO\nDESRWY RW28R\nSTAR BDEGA4\nSTARTRANS AMAKR\nAPP I28R\nAPPTRANS SIDBY\nNUMENR 3\n1 KLAX ADEP 0 34 -118\n11 FXYZ DRCT 0 36 -121\n1 KSFO ADES 0 37 -122\n"
    put("Output/FMS plans/DEMO.fms",plan)
    put("Output/FMS plans/BAD.fms",plan:gsub("STAR BDEGA4","STAR EXPIRE"))
end
ffi.cdef[[
float* define_array(const char*,int); int advance(void);
int foreign_accesses(void); int native_writes(void);
int XPluginStart(char*,char*,char*); int XPluginEnable(void);
void XPluginDisable(void); void XPluginStop(void);
]]
local host=ffi.load(assert(arg[2]),true)
local plugin=ffi.load(assert(arg[3]))
local signature=ffi.new("char[256]")
assert(plugin.XPluginStart(ffi.new("char[256]"),signature,ffi.new("char[256]"))==1)
assert(ffi.string(signature)=="nextgen.b77w.systems.v1")
assert(plugin.XPluginEnable()==1)
local native="Strato/777/native/v1/"
local input=host.define_array(native.."route_in",26)
local output=host.define_array(native.."route_out",45)

local refs={[native.."route_in"]=input,[native.."route_out"]=output,[native.."vnav_in"]=host.define_array(native.."vnav_in",632),[native.."vnav_out"]=host.define_array(native.."vnav_out",24)}
-- Run the real XTLua metatable and late dataref lookup code.
local root=assert(arg[1]):gsub("\\","/").."/plugins/"
local fm=root.."xtlua_fms/scripts/B777.20.xt.fms/"
local types,vals={},{}
local function read(p)
 local f=assert(io.open(p));local s=f:read("*a");f:close();return s
end
for _,f in ipairs({root.."xtlua_fms/init/scripts/B777.20.fms/B777.20.fms.lua",
 root.."xtlua/init/scripts/B777.01.manipulators/B777.01.manipulators.lua"}) do
 for k,t in read(f):gmatch('deferred_dataref%("([^"]+)",%s*"([^"]+)"') do types[k]=t end
end
function XTLuaFindDataRef(k)return k end
function XTLuaGetDataRefType(k)return types[k] or "number" end
function XTLuaGetNumber(k)return vals[k] or 0 end
function XTLuaSetNumber(k,v)assert(type(v)=="number",k);vals[k]=v end
function XTLuaGetString(k)return vals[k] or "" end
function XTLuaSetString(k,v)assert(type(v)=="string");vals[k]=v end
local function check(k,i)
 local max=tonumber((types[k] or ""):match("(%d+)"))
 assert(max and i>=0 and i<max,k.." "..i)
end
function XTLuaGetArray(k,i)check(k,i);if refs[k] then return refs[k][i] end;return (vals[k] or {})[i] or 0 end
function XTLuaSetArray(k,i,v)check(k,i);if refs[k] then refs[k][i]=v;return end;vals[k]=vals[k] or {};vals[k][i]=v end
function XLuaGetCode(k)if not k:match("^%.%.") then return assert(loadfile(fm..k)) end end
types["sim/cockpit2/electrical/bus_volts"]="array[16]"
types["Strato/777/cdu_brt"]="array[3]"
dofile(root.."xtlua_fms/init.lua")
local f=create_namespace()
f.find_dataref=find_dataref
f.dofile=get_run_file_in_namespace(f)


local function cdu(id)
 return {id=id,currentPage="LEGS",targetPage="LEGS",pgNo=1,scratchpad="",dispMSG={},notify=function(c,t,msg)c.dispMSG[1]={msg=msg}end}
end
f.getSimConfig=function(section,field)if field=="drag_ff" then return "+0.0/+0.0" end;return 1 end
f.hasChild=function(t,k)return t and t[k]~=nil end
f.B777DR_cdu_act={[0]=1,1,1}
f.fmsPages={RTE1={}};f.fmsFunctionsDefs={};f.fmsFunctions={}
f.dofile("B777.notifications.lua")
f.dofile("B777.createfms.lua")
f.B777DR_backend_arrIcao_in={};f.B777DR_backend_page={}
f.fmsModules={fmsL=cdu("fmsL"),fmsR=cdu("fmsR"),data={crzalt="35000"}}
f.switchCustomMode=function()end
local mk=assert(read(fm.."B777.20.xt.fms.lua"):match("(function createPage%(page%).-\nend)"))
setfenv(assert(loadstring(mk)),f)()
for _,pair in ipairs({{"fmc_in",52},{"fmc_out",620},{"guidance_in",36},{"guidance_out",58}}) do
 refs[native..pair[1]]=host.define_array(native..pair[1],pair[2])
end
f.deferred_dataref=find_dataref
f.find_command=function()return {once=function()end}end
f.deferred_command=f.find_command
f.split=function(s,sep)local a={} for v in s:gmatch("[^"..sep.."]+")do a[#a+1]=v end return a end
f.dofile("B777.fms.pages.lua")
f.B777DR_backend_depIcao_in={};f.B777DR_backend_arrIcao_in={}
f.B777DR_backend_repRwy_in={};f.B777DR_backend_page={}

local l,R,V=f.fmsModules.fmsL,f.B777Route,f.B777VN

ffi.cdef[[void Sleep(unsigned long);]]
local T=assert(R.terminal)
local right=f.fmsModules.fmsR
local out=assert(io.open("fmc-pages.tsv","w"))
local function tick()
    f.routeTime=f.routeTime+.005
    R.update()
    assert(host.advance()>0)
end
local function readPage(c,p)
    local t=assert(f.fmsPages[c.currentPage],c.currentPage)
    local num=t:getNumPages(c.id)
    local pg=p or c.pgNo
    local a,b=t:getPage(pg,c.id),t:getSmallPage(pg,c.id)
    local lines={}
    for i=1,13 do
        local x,y=a[i]:gsub(";[a-z]+%d%d",""),b[i]
        assert(#x==24 and #y==24,c.currentPage.." "..i.." ["..x.."] ["..y.."]")
        local str=""
        for j=1,24 do str=str..(x:sub(j,j)~=" " and x:sub(j,j) or y:sub(j,j)) end
        lines[i]=str
    end
    return lines,num,a,b
end
local function record(name,c)
    c=c or l
    local lines,_,a,b=readPage(c)
    for i=1,13 do out:write(name,"\t",i,"\t",a[i],"\t",b[i],"\n") end
    out:flush()
    print("PAGE",name,table.concat(lines,"|"))
end
local function set(c,n,pg)
    c.currentPage=n;c.targetPage=n;c.pgNo=pg or 1;c.targetpgNo=c.pgNo;c.scratchpad=""
end
local function press(k,text,c)
    c=c or l;c.dispMSG={}
    if text then c.scratchpad=text end
    f.keyDown(c.id,k)
    for i=1,3400 do
        tick()
        if not T.busy() and f.routeState[9]==0 then break end
        if R.selection(c.id) then break end
        ffi.C.Sleep(1)
    end
    assert(not T.busy())
    c.currentPage,c.pgNo=c.targetPage,c.targetpgNo or 1
    if c.dispMSG[1] then print("MSG",k,c.dispMSG[1].msg) end
end
local function choose(name,side,c)
    c=c or l
    local _,count=readPage(c)
    for pg=1,count do
        local lines=readPage(c,pg)
        for i=1,5 do
            local s=lines[2*i+1]
            if (side=="L" and s:sub(1,#name)==name) or (side=="R" and s:sub(-#name)==name) then
                c.pgNo=pg;c.targetpgNo=pg
                press(side..i,"",c);return
            end
        end
    end
    error("Missing "..name.." on "..c.currentPage)
end
f.lnAlign=2;f.lnFD1=1;f.routeTime=0;f.routeGS=0;f.simDR_onGround=1
f.simDR_latitude=37.62;f.simDR_longitude=-122.38;f.lnAGL=0
f.vnPressure=101325;f.vnCas=0;f.vnVsi=0;f.vnMcp=35000;f.vnMin=130;f.vnMax=330;f.vnV2=155;f.vnFlap=.5
f.routePower[0]=115;f.routePower[1]=115
R.reset();set(l,"RTE1");set(right,"PROGRESS")
press("index");press("L1");readPage(l)
for i=1,3500 do tick();if not T.busy() then break end;ffi.C.Sleep(1) end
assert(T.cycle and (arg[5]~="--fixture" or T.cycle=="9913"))
print("PASS active navdata cycle",T.cycle)
record("ident")
press("navrad");press("L1","115.8/096");press("R1","112.35");press("R2","177")
press("L3","355.0");press("R3","987");press("L6","110.90/270")
assert(f.simDR_nav1Freq==11580 and f.simDR_nav2Freq==11235 and f.simDR_nav1OBS==96 and f.navObsR==177)
assert(f.simDR_adf1Freq==355 and f.simDR_adf2Freq==987)
press("L1","110.90");assert(f.simDR_nav1Freq==11580)
press("L6","");assert(l.scratchpad=="110.90/270");l.scratchpad=""
record("vor")
press("fpln")
press("L1","KSFO");press("R1","KLAX")
press("R2","NG777");press("R2","");assert(l.scratchpad=="NG777")
press("R2","DELETE");assert(f.fmsModules.data.fltno=="----------")
assert(R.view().origin.id=="KSFO" and R.view().dest.id=="KLAX")
press("clb")
record("departures")
assert(l.currentPage=="DEPARTURES")
choose("SSTIK5","L");choose("01L","R")
record("selected")
local route=R.view()
assert(route.dep.rw=="RW01L" and route.dep.proc=="SSTIK5")
for i,w in ipairs(route.legs) do print("leg",i,w.id,w.lat,w.lon,w.gap) end
assert(route.legs[1].gap and route.legs[2].id=="SSTIK" and route.legs[3].id=="PORTE")
assert(route.limits[route.legs[3]].hi==10000)
press("legs");press("L1","SSTIK")
assert(R.view().legs[1].id=="SSTIK")
press("fpln");press("next")
press("L2","T257");press("R2","CAATE")
record("airway")
assert(R.view().legs[3].id=="CHAWZ" and R.view().legs[4].id=="CAATE")
press("R6");assert(f.routeExec[0]>0)
press("exec");assert(f.routeTo=="SSTIK" and f.routeExec[0]==0)
press("legs");record("legs")
print("PASS SID, runway filter, gap closure, airway, EXEC, LEGS, speed and altitude")
f.fmsModules.data.fmcFuel={value=47000};f.simDR_autopilot_airspeed_kts=245;f.B777DR_engine_used_fuel=0
f.B777DR_prog_wind_speed=110;f.B777DR_prog_wind_dir=240;f.B777DR_prog_track=250;f.B777DR_prog_mag_variation=-10
press("prog");readPage(l);press("next")
local lines=readPage(l)
assert(lines[3]:match("110 KT") and lines[3]:match("H/WIND"))
print("PASS PROGRESS wind component and row widths")
press("fix");press("L1","KSFO");press("L2","/3");press("L3","120");press("L4","090/4.5")
record("fix")
assert(f.fixSymbols[0]==1 and f.fixSymbols[6]==3 and f.fixSymbols[7]==130)
press("L2","");assert(l.scratchpad:match("^KSFO%d%d%d/3%.0$"))
press("next","");press("L1","KLAX");assert(f.fixSymbols[12]==1)
press("R6");assert(f.fixSymbols[12]==0 and f.fixSymbols[0]==1)
press("prev");press("L2","/512");assert(f.fixSymbols[6]==3)
press("L4","");assert(l.scratchpad=="KSFO090/4.5")
press("legs");press("L5")
local w=R.view().legs[5]
assert(w.id=="KSF01" and math.abs(R.distance(w,R.view().origin)-4.5)<.01)
press("L6");assert(#R.view().legs==4)
-- Draw the actual SASL panel map with the live FIX dataref values.
local env=setmetatable({},{__index=_G})
local draws=0
env.sasl={gl={drawWideLine=function(x,y,u,v,width,color)
    if color[1]==0 and color[2]==1 and color[3]==0 then
        assert(math.min(x,u)>17 and math.max(x,u)<1348 and math.min(y,v)>59 and math.max(y,v)<1191)
        draws=draws+1
    end
end}}
env.drawText=function()end
env.globalPropertyfa=function(k)return k end
env.globalPropertyi,env.globalProperty,env.globalPropertyf=env.globalPropertyfa,env.globalPropertyfa,env.globalPropertyfa
env.get=function(k,i)
    if k:match("/route/fixes$") then return f.fixSymbols[i-1] end
    if k:match("latitude$") then return f.simDR_latitude end
    if k:match("longitude$") then return f.simDR_longitude end
    if k:match("bus_volts") then return 115 end
    if k:match("brightness_ratio") then return 1 end
    if k:match("adiru/status") then return 2 end
    if k:match("map_mode") then return k:match("copilot") and 4 or 3 end
    if k:match("map_range_nm") then return 10 end
    return 0
end
setfenv(assert(loadfile(root.."SASLFree/data/modules/Custom Module/ND/panel_map.lua")),env)()
for side=1,2 do draws=0;env.DrawPanelMap(side);assert(draws>35) end
press("fix");press("R6");draws=0;env.DrawPanelMap(1);assert(draws==0)
print("PASS two FIX slots, intersection, PBD entry, clipped MAP/PLAN overlays and erase")
press("fpln");press("R4")
assert(l.currentPage=="SECOND")
press("R6");assert(R.view().number==2)
press("exec");assert(R.view().number==2)
press("L6");press("R6");press("exec")
assert(R.view().number==1)
press("index");press("R2");assert(l.currentPage=="ALTN")
press("crz");press("L1","KSEA");press("L2","KPDX")
assert(l.currentPage=="ALTN")
record("alternates")
press("R1");press("L1")
local r,a,d=R.view()
assert(d and d.dest.id=="KPDX" and a.dest.id=="KLAX")
press("L6");assert(R.view().dest.id=="KLAX")
print("PASS route copy, activation and return, ALTN distance order, direct diversion and ERASE")
f.simDR_onGround=0;f.routeGS=112;f.lnAGL=4000;f.vnAlt=16000;f.hh=18;f.mm=12
f.B777DR_prog_wind_speed=0;f.B777DR_prog_true_speed=218;f.lnTrack=215
press("dep_arr");press("L6","PORTE");press("L2","NW/330")
assert(R.view().hold.course==150 and R.view().hold.dir=="R")
press("L3","284/L");press("L5","5")
press("R4","2460");assert(l.dispMSG[1].msg=="INVALID ENTRY")
press("R4","1830");press("exec")
record("hold")
local h=R.view().hold
assert(h.fix.id=="PORTE" and h.course==284 and h.dir=="L" and h.nm==5 and h.efc=="1830")
local path=T.circuit(h)
assert(#path==9 and math.abs(R.distance(path[4],path[5])-5)<.01)
-- Cross the active fix, enter the hold, then fly one full circuit through
-- the same sample gates as LNAV. No direct writes to the route sequencer.
local function cross()
    local r,_,_,_,anchor=R.view()
    local fix=r.legs[1]
    local inbound=(R.bearing(fix,anchor)+180)%360
    f.lnTrack=inbound;f.lnHeading=inbound
    for j=1,32 do
        local p=R.forward(fix,inbound+180,(12-j)*.005)
        f.simDR_latitude=p.lat;f.simDR_longitude=p.lon
        f.routeTime=f.routeTime+.075
        tick()
        if R.view().legs[1]~=fix then return end
    end
    error("failed to sequence "..fix.id)
end
cross();assert(R.view().legs[1].id=="PORTE")
cross();assert(R.view().legs[1].virtual)
press("legs")
assert(f.routeTo=="PORTE" and readPage(l)[3]:match("^PORTE"))
press("L1","");assert(l.scratchpad=="PORTE")
press("L1","DELETE");assert(R.view().legs[1].id=="CHAWZ" and not R.view().hold)
press("L6","");assert(R.view().hold and R.view().legs[1].virtual)
press("dep_arr")
for i=1,9 do cross() end
assert(R.view().legs[1].id=="PORTE")
cross();assert(R.view().legs[1].virtual)
assert(select(5,R.progress())>0)
press("R4","DELETE");press("exec")
assert(select(4,R.progress())==nil)
press("R6");press("exec");assert(not R.view().hold)
for i=1,10 do cross() end
assert(R.view().legs[1].id=="CHAWZ")
print("PASS LNAV hold entry, repeated circuit and exit to next fix")
press("R6")
f.simDR_latitude=37.7;press("exec")
assert(R.view().hold.fix.lat==37.7 and R.view().legs[1].virtual)
press("R6");press("exec");assert(not R.view().hold)
print("PASS inbound course, turn direction, hold leg length, EFC, PPOS captured at EXEC, exit")
do
    local hh={fix=R.plane(),course=360,dir="R",minutes=1}
    local function prepare()
        T.submitGuidance({hold=hh},nil)
        assert(host.advance()>0)
    end
    local trace=assert(io.open("hold-geometry.tsv","w"))
    local function legLength(path)return R.distance(path[4],path[5])end
    f.lnTrack=(360-f.routeVar)%360
    prepare()
    local still=legLength(T.circuit(hh))
    f.B777DR_prog_wind_dir=0;f.B777DR_prog_wind_speed=35
    prepare()
    local head=legLength(T.circuit(hh))
    f.B777DR_prog_wind_dir=180
    prepare()
    local tail=legLength(T.circuit(hh))
    assert(math.abs((tail-head)-70/60)<.01 and head<still and still<tail)
    f.B777DR_prog_wind_speed=0
    for _,sign in ipairs({-1,1}) do
        hh.dir=sign==1 and "R" or "L"
        for _,row in ipairs({{5,"DIRECT"},{145,"TEARDROP"},{-125,"PARALLEL"}}) do
            f.lnTrack=(sign*row[1]-f.routeVar)%360;f.lnHeading=10
            prepare()
            local kind=T.holdEntry(hh)
            assert(kind==row[2],kind)
            local path=T.circuit(hh)
            if sign==1 then
                for _,p in ipairs(path) do
                    local a=math.rad(R.bearing(hh.fix,p)+f.routeVar)
                    local d=R.distance(hh.fix,p)
                    trace:write(kind,"\t",math.sin(a)*d,"\t",math.cos(a)*d,"\n")
                end
            end
            local join=R.bearing(path[#path],hh.fix)
            assert(math.abs((join+f.routeVar+180)%360-180)<1.1 and #path<=9)
            if kind=="TEARDROP" then
                local brg=(R.bearing(hh.fix,path[1])+f.routeVar)%360
                assert(math.abs(brg-(180-40*sign))<.1)
            end
        end
    end
    trace:close()
    f.routeTime=f.routeTime+.7
    assert(#T.circuit(hh)==0 and not T.nativeGate(3))
    prepare();assert(#T.circuit(hh)>0)
    T.resetGuidance();assert(#T.circuit(hh)==0 and not T.nativeGate(3))
    print("PASS mirrored track entry sectors, 40 degree teardrop, inbound joins, stale reply rejection and wind-corrected timed legs")
end
R.reset();f.simDR_onGround=1;f.routeGS=0
press("fpln");press("L1","KLAX");press("R1","KSFO")
press("next");press("R1","TEST1");press("R6");press("exec")
assert(f.routeTo=="TEST1")
set(right,"DEPARRINDEX");press("R2","",right)
assert(right.currentPage=="ARRIVALS" and l.currentPage=="RTE1")
choose("BDEGA4","L",right);choose("AMAKR","L",right)
choose("ILS28R","R",right);choose("SIDBY","R",right)
record("arrivals",right)
local rev,old=R.view()
assert(rev.arr.rw=="RW28R" and rev.arr.atr=="SIDBY" and not old.arr)
local check,found,gaps=false,false,0
for i,w in ipairs(rev.legs) do
    if w.id=="QUINN" then
        local lim=rev.limits[w]
        check=lim.hi==28000 and lim.lo==24000 and lim.spd==280
    end
    if w.gap then gaps=gaps+1 end
    if w.id=="AXMUL" then found=true end
    print("arr",i,w.id,w.via,w.gap)
end
assert(check and found and gaps>=1 and rev.legs[#rev.legs].id=="RW28R")
assert(f.routeExec[0]>0 and f.routeExec[1]>0)
press("exec","",right)
assert(f.routeExec[0]==0 and R.view().arr.app=="I28R")
record("arrivalActive",right)
assert(select(4,R.progress())>0 and R.view().legs[2].gap)
assert(f.navFrequency==11170 and f.navCourse==284)
press("navrad");record("radios")
press("L4","110.90/270");assert(f.navFrequency==11090 and f.navCourse==270)
f.navLock=1;press("L4","DELETE");press("L1","115.8")
assert(f.navFrequency==11090 and f.simDR_nav1Freq==11090)
f.navLock=0;press("L4","DELETE");tick();assert(f.navFrequency==11170)
f.simDR_onGround=0;tick();assert(f.navFrequency==0)
f.routeTime=f.routeTime+601;tick();assert(f.navFrequency==11170)
f.simDR_onGround=1;tick();f.simDR_onGround=0;tick();assert(f.navFrequency==11170)
f.resetFmcRadios();f.simDR_onGround=1;tick();f.simDR_onGround=0;tick()
assert(f.navFrequency==0)
choose("ILS28R","R",right);press("exec","",right);assert(f.navFrequency==0)
choose("ILS28R","R",right);choose("SIDBY","R",right)
assert(f.navFrequency==0)
press("exec","",right);assert(f.navFrequency==11170)
print("PASS new approach EXEC releases departure inhibit, touch-and-go does not reinstate it")
print("PASS VOR/ADF, preselect, ILS auto/manual, lock, takeoff inhibit and release")
press("legs");record("arrivalLegs")
press("clb");press("L6");press("L6","KSFO")
assert(l.currentPage=="DEPARTURES");choose("01L","R")
assert(not R.view().dep)
print("PASS STAR/transition/ILS, bounded altitude and speed, vectors, two CDUs and reference-only airport")
local source=read(root.."xtlua/scripts/B777.01.xt.manipulators/B777.01.xt.manipulators.lua")
local manip=create_namespace()
manip.find_dataref=find_dataref
for _,name in ipairs({"LN_cancel","LN_togaEvent","VN_cancel"}) do
    setfenv(assert(loadstring(assert(source:match("("..name.."=find_dataref%([^\n]+)")))),manip)()
end
manip.B777_ctr1_button_target={}
manip.AF_press=function(ev)assert(ev==5)end
setfenv(assert(loadstring(assert(source:match("(function B777_ctr1_toga_CMDhandler.-\nend)")))),manip)()
local function toga()
    manip.simDR_vnGround=f.simDR_onGround
    manip.simDR_vnCas=160
    manip.B777_ctr1_toga_CMDhandler(0,0);manip.B777_ctr1_toga_CMDhandler(2,0)
    tick()
end
local base=R.view()
local plan=assert(base.arr.missed)
assert(not plan.blocked and plan.legs[1].ca==420 and plan.highest==3000 and plan.hold)
assert(plan.hold.fix.id=="VIKYU" and plan.hold.course==281 and plan.hold.dir=="R" and plan.hold.minutes==1)
for _,w in ipairs(base.legs) do assert(not w.missed) end
local threshold=base.arr.threshold
local near=R.forward(threshold,104-f.routeVar,1.8)
local function approach(ap,blocked)
    R.reset();f.simDR_onGround=0;f.lnAP=ap;f.lnAGL=40;f.vnAlt=100;f.vnCas=150
    f.routeGS=75;f.simDR_latitude=near.lat;f.simDR_longitude=near.lon
    f.lnHeading=284-f.routeVar;f.lnTrack=f.lnHeading;f.vnMcp=3000;f.vnSelected=145;f.vnFlap=.8
    local a=T.copy(base);a.legs={base.legs[#base.legs]}
    if blocked then a.arr=T.copy(a.arr);a.arr.missed=T.copy(plan);a.arr.missed.blocked=true
        a.arr.missed.legs={{gap=true},plan.legs[2]} end
    R.replace(a);set(l,"LEGS");press("R6");press("exec")
    assert(f.routeTo=="RW28R" and #R.view().legs==1 and not R.view().hold)
    f.vnPhase=3;f.fmsModules.data.crzalt="35000"
    f.lnLoc=2;f.vnGS=2;toga();f.lnLoc=0;f.vnGS=0;f.vnGa=1
    tick();tick()
end
approach(0,true);f.lnAGL=500;tick();assert(f.lnState==0 and R.view().legs[2].gap)
approach(0,false);assert(f.lnState==1);f.lnAGL=50;tick();assert(f.lnState==1)
f.lnAGL=51;tick();tick();assert(f.lnState==2)
approach(1,false);assert(f.lnState==1 and f.vnPhase==1 and tonumber(f.fmsModules.data.crzalt)==3000)
f.lnAGL=200;tick();assert(f.lnState==1)
f.lnAGL=201;tick();tick();assert(f.lnState==2)
assert(R.view().hold.fix.id=="VIKYU" and not R.view().limits[R.view().legs[1]])
record("missed")
cross();assert(R.view().legs[1].ca==420)
f.vnAlt=419;tick();assert(R.view().legs[1].ca==420)
f.vnAlt=420;tick();tick();assert(f.routeTo=="VIKYU")
f.lnAGL=400;f.vnRequest=f.vnRequest+1;tick();assert(f.vnState==0)
f.lnAGL=401;tick();f.vnRequest=f.vnRequest+1;for i=1,6 do tick() end
print("GA_CLIMB",f.vnState,f.vnGoal,f.vnCommand,f.vnSpeed)
assert(f.vnState==2 and f.vnGoal==3000 and f.vnCommand>0 and f.vnSpeed==150)
f.vnCas=183
for i=1,45 do f.routeTime=f.routeTime+.095;tick() end
assert(f.vnSpeed==150)
for i=1,10 do f.routeTime=f.routeTime+.095;tick() end
assert(f.vnSpeed==170)
f.vnAlt=3000;f.vnVsi=0;for i=1,6 do tick() end
assert(f.vnState==3 and f.vnPhase==2)
press("dep_arr");record("publishedHold")
cross();assert(R.view().legs[1].virtual)
print("PASS TOGA handler, published missed route, discontinuity block, 50/200/400 gates, CA 420, VNAV SPD to PTH and HM")
f.vnGa=0
R.reset();press("hold")
assert(l.currentPage=="FMCCOMM")
press("L1","NOFILE987654")
assert(l.dispMSG[1].msg=="ROUTE NOT FOUND" and #R.view().legs==0)
if arg[4] then
    press("R1",arg[4])
    assert(R.view().company==arg[4] and #R.view().legs>0)
    local p=R.view()
    if arg[5]=="--fixture" then
        assert(p.arr.app=="I28R" and p.arr.atr=="SIDBY" and p.arr.trans=="AMAKR")
        press("hold");press("R1","BAD")
        assert(R.view()==p and l.dispMSG[1].msg=="INVALID ENTRY")
        local err
        T.request(l,"A CAATE T257 PORTE",{lat=37.4,lon=-122},function(_,e)err=e end)
        for i=1,3500 do tick();if not T.busy() then break end;ffi.C.Sleep(1) end
        assert(err=="INVALID AIRWAY")
        print("PASS stale procedure rollback and reverse direction rejection")
    elseif arg[5]=="--check-arrival" then
        assert(p.dep.rw==arg[6] and p.arr.proc==arg[7] and p.arr.trans==arg[8] and p.arr.rw==arg[9])
    end
    print("PASS local flight plan import")
end
out:close()
plugin.XPluginDisable();plugin.XPluginStop()
assert(host.native_writes()>0 and host.foreign_accesses()==0)
assert(refs[native.."guidance_out"][0]==0)
print("PASS NextGenSystems dataref isolation",host.native_writes(),"native writes, zero external lookups or writes")
