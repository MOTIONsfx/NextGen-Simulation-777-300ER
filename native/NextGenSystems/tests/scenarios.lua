-- Usage from an empty working directory:
-- luajit scenarios.lua CHECKOUT BUILD_DIR VERIFY_LUA [callback_interval]
-- Reuse the standalone HYD, ELEC or FUEL verification fixture unchanged.
local root=assert(arg[1]):gsub("\\","/")
local bridge=dofile(root.."/native/NextGenSystems/tests/bridge.lua")
local fixture=assert(io.open(arg[3],"rb"))
local script=fixture:read("*a"):gsub("\r\n","\n"):gsub("^\239\187\191","")
fixture:close()
local interval=tonumber(arg[4]) or 1
local calls,stats=0,{}
function stepNative()
    if calls%interval==0 then assert(bridge.host.advance()>1) end
    calls=calls+1
end
-- Count values returned by the aircraft's real request readers. Check the
-- snapshot identity independently, including when the C++ loop is delayed.
function watch(env,fn,name,base)
    local original=assert(env[fn])
    local hits,misses,used=0,0,{}
    stats[name]=function()
        local lanes=0
        for _ in pairs(used) do lanes=lanes+1 end
        assert(hits>0 and misses>0,name)
        print("NATIVE",name,"accepted",hits,"fallback",misses,"lanes",lanes)
    end
    env[fn]=function(i,key)
        local v=original(i,key)
        local out=bridge.refs["Strato/777/native/"..(name=="air" and "v2/" or "v1/")..name.."_out"]
        local raw=out[i-base]
        if v~=nil then
            assert(math.floor(raw/4096)==key+1 and raw%4096==v+1)
            hits=hits+1
            used[i]=true
        else
            assert(math.floor(raw/4096)~=key+1 or raw%4096==0)
            misses=misses+1
        end
        return v
    end
end
_G.testBridge=bridge
local function insert(find,replacement)
    local i,j=script:find(find,1,true)
    assert(i,find)
    script=script:sub(1,i-1)..replacement..script:sub(j+1)
end
insert("local values,types,commands={},{},{}",'local values,types,commands={},{["Strato/777/controls/panel_status"]="array[32]"},{}')
insert("local function get(n,i) return", "local function get(n,i) local a=testBridge.refs[n];if a then return a[i-1] end; return")
insert("local function set(n,v,i) values", "local function set(n,v,i) local a=testBridge.refs[n];if a then a[i-1]=v return end; values")
insert("function e.XLuaCreateDataRef(n,t)","function e.XLuaCreateDataRef(n,t) testBridge.define(n,t);")
insert("local hyd=sasl(\"HYD/hydraulics.lua\")",'local hyd=sasl("HYD/hydraulics.lua")\nwatch(hyd.HydNetwork,"nativeResult","hyd",1)')
insert("return e.n\nend",[[if not init and elec=="approach" then watch(e.n,"AF_result","approach",0) watch(e.n,"AL_result","autoland",0) elseif not init and elec then watch(e.n,"NG_result",type(elec)=="string" and elec or "elec",0) if elec=="air" then watch(e.n,"pressResult","press",0) watch(e.n,"iceResult","ice",0) end end
    return e.n
end]])
script=script:gsub("hyd%.update%(%)","stepNative();hyd.update()")
assert(loadstring(script,"@"..arg[3]))()
for _,name in ipairs{"hyd","elec","fuel","air","press","ice","approach","autoland"} do if stats[name] then stats[name]() end end
bridge.close()
print("PASS plugin lifecycle, delayed datarefs, matching response keys, interval",interval)
