-- Run from LuaJIT CLI against the compiled plugin, with an external host.
local root=assert(arg[1]):gsub("\\","/")
local bridge=dofile(root.."/native/NextGenSystems/tests/bridge.lua")
local prefix="Strato/777/native/v1/ice_"
for _,s in ipairs({"in","out"})do bridge.define(prefix..s,"array[13]")end
local req,res=bridge.refs[prefix.."in"],bridge.refs[prefix.."out"]
local checks=0
local function run(i,k,v)
    req[i]=k+1
    assert(bridge.host.advance()>0)
    assert(res[i]==(k+1)*4096+v+1,"ice lane "..i.." key "..k)
    checks=checks+1
end
local function yes(k,w)return math.floor(k/w)%2==1 end
local function b(x,w)return x and w or 0 end
for k=0,127 do
    local count=k%16
    local r=k>=32 and 0 or b(count>=2 or k>=16,1)+b(count>=10,2)
    for j=0,1 do run(j,k,r) end
end
for k=0,1023 do
    local sel=k%4
    local icing=yes(k,4)
    local allowed=not (yes(k,8) or yes(k,16) or yes(k,32))
    local cmd=allowed and (sel==2 or ((sel==1 or sel==3) and icing))
    local heat=cmd and yes(k,64) and not yes(k,128) and not yes(k,256)
    local output=b(cmd,1)+b(heat,2)+b(cmd or sel==2,4)+b(sel==0 and icing,8)+b(heat and k>=512,16)
    for j=2,3 do run(j,k,output) end
    local prime=yes(k,1) and yes(k,2) and yes(k,4) and not yes(k,8) and not yes(k,16)
    local fog=not prime and yes(k,4) and not yes(k,16) and yes(k,32) and yes(k,64) and yes(k,128) and not yes(k,256)
    for j=6,9 do run(j,k,b(prime,1)+b(fog,2)+b((prime or fog) and yes(k,512),4)) end
end
for k=0,2047 do
    local sel=k%4
    local to=yes(k,16) or (sel==1 and yes(k,32))
    local off=to or yes(k,8)
    for i=6,10 do off=off or yes(k,2^i) end
    local cmd=not off and (sel==2 or (sel==1 and yes(k,4)))
    run(4,k,b(cmd,1)+b((to or sel==0) and yes(k,4),2)+b(off,4)+b(to,8))
end
for k=0,31 do
    local f=b(not yes(k,2) or yes(k,8),2)+b(not yes(k,4) or yes(k,16),4)
    run(5,k,yes(k,1) and math.max(1,f) or 0)
end
for k=0,15 do
    local air,engine=yes(k,1),yes(k,2)
    local level=(air or yes(k,4)) and 2 or engine and 1 or 0
    run(10,k,level+b(air or engine or yes(k,8),4)+b(air,8))
    for j=11,12 do run(j,k,k>=4 and k<8 and k-4 or 0) end
end
bridge.close()
print("PASS",checks,"ATA 30 input combinations across 13 native lanes")
