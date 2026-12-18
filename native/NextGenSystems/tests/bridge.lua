-- CLI LuaJIT only. The aircraft itself never loads FFI or the test DLL.
local ffi=require("ffi")
ffi.cdef[[
    float *define_array(const char *name, int size);
    int advance(void);
    int XPluginStart(char *name,char *signature,char *description);
    int XPluginEnable(void);
    void XPluginDisable(void);
    void XPluginStop(void);
]]
local build=assert(arg[2]):gsub("\\","/")
local host=ffi.load(build.."/tests/XPLM_64.dll")
-- CTest passes the freshly built module. Direct fixture runs check the packaged one.
local plugin=ffi.load(os.getenv("NG_OFFLINE_PLUGIN") or
    assert(arg[1]):gsub("\\","/").."/plugins/NextGenSystems/win_x64/NextGenSystems.xpl")
local name,sig,desc=ffi.new("char[256]"),ffi.new("char[256]"),ffi.new("char[256]")
assert(plugin.XPluginStart(name,sig,desc)==1 and ffi.string(sig)=="nextgen.b77w.systems.v1")
assert(plugin.XPluginEnable()==1 and plugin.XPluginEnable()==1)
assert(host.advance()==1) -- no XLua refs until after enable
local bridge={refs={},sizes={},host=host,plugin=plugin}
function bridge.define(n,t)
    if n:find("Strato/777/native/",1,true)~=1 then return end
    local size=assert(tonumber(t:match("^array%[(%d+)%]$")))
    local a=host.define_array(n,size)
    assert(a~=nil and not bridge.refs[n],n)
    bridge.refs[n],bridge.sizes[n]=a,size
end
function bridge.close()
    plugin.XPluginDisable()
    assert(host.advance()==0)
    for n,a in pairs(bridge.refs) do
        if n:find("_out$") then
            for i=0,bridge.sizes[n]-1 do assert(a[i]==0,n) end
        end
    end
    assert(plugin.XPluginEnable()==1 and host.advance()>1)
    plugin.XPluginStop()
    assert(host.advance()==0)
end
return bridge
