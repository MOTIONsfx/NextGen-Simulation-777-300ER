-- Offline only. Load the actual x64 plugin against a local XPLM test double.
local ffi=require("ffi")
ffi.cdef[[
float* define_array(const char*,int); int advance(void);
int XPluginStart(char*,char*,char*); int XPluginEnable(void);
void XPluginDisable(void); void XPluginStop(void);
]]
local host=ffi.load(assert(arg[2]),true)
local plugin=ffi.load(assert(arg[3]))
assert(plugin.XPluginStart(ffi.new("char[256]"),ffi.new("char[256]"),ffi.new("char[256]"))==1)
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
f.dofile("B777.route.lua")

local function cdu(id)
 return {id=id,currentPage="LEGS",targetPage="LEGS",pgNo=1,scratchpad="",dispMSG={},notify=function(c,t,msg)c.dispMSG[1]={msg=msg}end}
end
f.getSimConfig=function()return 1 end
f.hasChild=function(t,k)return t and t[k]~=nil end
f.B777DR_cdu_act={[0]=1,1,1}
f.fmsPages={RTE1={}};f.fmsFunctionsDefs={};f.fmsFunctions={}
f.dofile("B777.notifications.lua")
f.dofile("B777.createfms.lua")
f.B777DR_backend_arrIcao_in={};f.B777DR_backend_page={}
f.fmsModules={fmsL=cdu("fmsL"),fmsR=cdu("fmsR"),data={crzalt="35000"}}
f.switchCustomMode=function()end
f.createPage=function()return {}end
f.dofile("B777.vnav.lua")
f.dofile("activepages/B777.fms.pages.legs.lua")
local l,R,V=f.fmsModules.fmsL,f.B777Route,f.B777VN
local m=create_namespace()
m.find_dataref=find_dataref;m.B777DR_mcp_button_target={}
m.AF_press=function()end;m.deferred_command=function()end
local manip=read(root.."xtlua/scripts/B777.01.xt.manipulators/B777.01.xt.manipulators.lua")
local methods=manip:match("(simDR_vnGround=find_dataref.-)\nfunction B777_ap_hdgHold_switch_CMDhandler")..manip:match("(function B777_ap_vnav_switch_CMDhandler.-)\nfunction B777_ap_flch_switch_CMDhandler")
setfenv(assert(loadstring(methods)),m)()
local interval=tonumber(arg[4]) or 1
local ticks,checks=0,0
local function check(a,b) checks=checks+1;assert(a==b,tostring(a).." expected "..tostring(b).." at "..debug.getinfo(2).currentline) end
local function tick(count,drop)
 for i=1,count or 18 do
  ticks=ticks+1;f.routeTime=f.routeTime+.03;R.update()
  if ticks%interval==0 and not drop then assert(host.advance()>0) end
 end
end
local function key(k,s)l.scratchpad=s or "";check(R.key(l,k),true)end
local function press()m.B777_ap_vnav_switch_CMDhandler(0);m.B777_ap_vnav_switch_CMDhandler(2);tick()end
local trace=assert(io.open("vnav"..interval..".tsv","w"))
trace:write("scenario\tphase\tmode\taltitude_ft\tmcp_ft\tgoal_ft\ttarget_kt\tmach\tfpm\tthrust\ttod_nm\talert\n")
local function state(name,phase,mode)
 print(name,f.vnPhase,f.vnState,f.vnGoal,f.vnSpeed,f.vnCommand,f.vnDistance,f.vnAlert)
 trace:write(table.concat({name,f.vnPhase,f.vnState,f.vnAlt,f.vnMcp,f.vnGoal,f.vnSpeed,f.vnMach,f.vnCommand,f.vnThrust,f.vnDistance,f.vnAlert},"\t"),"\n")
 check(f.vnPhase,phase);check(f.vnState,mode)
end
local function fix(id,lon)return {id=id,lat=0,lon=lon}end
f.lnAlign=2;f.lnFD1=1;f.routeTime=0;f.routeGS=150;f.simDR_onGround=1;f.simDR_latitude=0;f.simDR_longitude=0;f.lnAGL=0;f.vnPressure=101325;f.vnCas=180;f.vnVsi=0;f.vnMcp=35000;f.vnMin=130;f.vnMax=330;f.vnV2=155;f.vnFlap=.5
local function init()
 R.reset();l.currentPage="LEGS";l.pgNo=1
 local r=R.view()
 r.origin=fix("ORIG",0);r.dest=fix("DEST",8)
 return r
end
local d=init()
press();check(f.vnState,0);check(l.dispMSG[1].msg,"NO ACTIVE ROUTE")
d.legs[1]=fix("UP",.5);d.legs[2]=fix("LAST",7.9)
for _,s in ipairs({"220/","280/FL500","280/5000A4000B","90/5000","000","250/FL210C","340/5000","0/","250//10000"}) do check(V.parse(s),nil) end
check(V.parse("240/10000B7000A").lo,7000)
check(V.parse(".80/FL230").spd,.8)
check(V.parse("FL240A").hi,50000)
key("R1","220/6000B");key("R2","210/3000")
key("R6");key("exec");tick()
check(f.routeExec[0],0)
check(f.fmsPages.LEGS:getPage(1,"fmsL")[3]:find("220/6000B",1,true)~=nil,true)
f.keyDown("fmsL","des");check(l.targetPage,"VNAV")
l.currentPage="VNAV"
for i=1,3 do
 for _,method in ipairs({"getPage","getSmallPage"}) do
  local lines=f.fmsPages.VNAV[method](f.fmsPages.VNAV,i)
  check(#lines,13)
  for _,line in ipairs(lines) do check(#line:match("^[^;]*")<=24,true) end
 end
end
key("L2","291/.83");key("L4","230/9000");key("exec")
check(f.fmsPages.VNAV:getPage(1)[5]:find("291/.830",1,true)~=nil,true)
l.currentPage="LEGS";press();state("on ground",1,1)
f.simDR_onGround=0;f.lnAGL=400;f.vnAlt=400;tick();state("400 ft",1,1)
f.lnAGL=401;f.vnAlt=401;tick();state("takeoff",1,2);check(f.vnSpeed,180);check(f.vnGoal,6000);check(f.vnThrust,1)
f.lnAGL=2000;f.vnAlt=2000;f.vnCas=220;f.vnFlap=0;tick()
state("climb restriction",1,2);check(f.vnSpeed,220);check(f.vnWindow,1)
key("R1","215/5000B");tick();check(f.vnSpeed,220);check(f.vnGoal,6000)
key("L6");tick();check(f.vnGoal,6000)
key("R1","215/5000B");key("exec");tick();check(f.vnGoal,5000);check(f.vnSpeed,215)
f.vnMcp=3000;f.vnAlt=2990;tick();state("MCP level",1,4);check(f.vnGoal,3000)
f.vnMcp=35000;tick();check(f.vnGoal,3000)
m.VN_alt_cmd(0);tick();check(f.vnGoal,5000)
f.vnAlt=5000;tick();state("FMC level",1,3)
m.VN_alt_cmd(0);tick();check(f.vnGoal,35000);check(f.vnSpeed,230)
f.vnDial=205;f.vnSelected=205;m.VN_speed_cmd(0);tick();check(f.vnSpeed,205);check(f.vnWindow,0);check(f.vnDisplay,205)
m.VN_speed_cmd(0);tick();check(f.vnSpeed,230)
f.vnAlt=12000;f.vnCas=291;tick();check(f.vnSpeed,291)
f.vnAlt=33000;f.vnPressure=24500;f.vnCas=280;tick()
check(math.abs(f.vnMach-.83)<.001,true)
f.vnAlt=35000;f.vnPressure=23842;f.vnCas=274;tick(26);state("cruise",2,3)
check(math.abs(f.vnDisplay-.84)<.001,true);check(f.vnDisplayMach,1)
check(f.vnPointer[0],1)
local function cruise(lon)
 f.vnGS=0;f.vnGa=0;f.simDR_longitude=lon;f.vnAlt=35000;f.vnMcp=35000;f.vnPressure=23842;f.vnCas=274;f.lnAGL=35000
 local d=init();d.legs[1]=fix("LAST",7.9);key("R1","210/3000");key("R6");key("exec");press()
end
cruise(6.1);state("MCP alert",2,3);check(f.vnAlert,1)
f.vnMcp=3000;tick();check(f.vnCommand,0)
f.simDR_longitude=6.245;tick(24);state("path descent",3,3);check(f.vnTrack,1);check(f.vnCommand<0,true)
f.vnCas=320;tick();state("speed reversion",3,2);check(f.vnAlert>=4,true)
f.vnAlt=11000;f.simDR_longitude=7.48;f.vnCas=250;f.vnPressure=67800;tick();check(f.vnSpeed,250)
f.vnMcp=10000;f.vnAlt=10010;tick();state("descent MCP capture",3,4);check(f.vnGoal,10000)
f.vnMcp=3000;tick();check(f.vnGoal,10000);m.VN_alt_cmd(0);tick()
f.simDR_longitude=7.85;f.vnAlt=3900;f.vnCas=210;tick();state("terminal restriction",3,3);check(f.vnSpeed,210)
f.vnGS=2;tick();check(f.vnState,0);check(f.vnWindow,0)
cruise(5.75)
l.currentPage="VNAV";l.pgNo=3;f.vnMcp=5000;key("R6");tick();check(f.vnPhase,2);key("exec");tick(24)
state("DES NOW",3,3);check(f.vnCommand,-1000)
f.vnGa=1;tick();check(f.vnState,0)
cruise(5);tick(65,true);state("stale native data",2,0)
check(l.dispMSG[1].msg,"VNAV UNAVAILABLE")
cruise(5);R.view().legs[1].gap=true;tick();check(f.vnState,0)
trace:close()
plugin.XPluginDisable();plugin.XPluginStop()
print("PASS",checks,"VNAV tests, native interval",interval)
