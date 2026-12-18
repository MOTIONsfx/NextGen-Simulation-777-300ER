-- Run from LuaJIT CLI against the compiled plugin, with an external host.
local root=assert(arg[1]):gsub("\\","/")
local b=dofile(root.."/native/NextGenSystems/tests/bridge.lua")
local prefix="Strato/777/native/v1/press_"
for _,s in ipairs({"in","out"})do b.define(prefix..s,"array[8]")end
local req,res=b.refs[prefix.."in"],b.refs[prefix.."out"]
local checks=0
local function run(i,k,v)
    req[i]=k+1
    assert(b.host.advance()>0)
    assert(res[i]==(k+1)*4096+v+1,"press lane "..i.." key "..k)
    checks=checks+1
end
local function yes(k,w)return math.floor(k/w)%2==1 end
for k=0,127 do
    local l,r=bit.band(k,3),bit.band(bit.rshift(k,2),3)
    local mask=bit.band(bit.rshift(k,4),3)
    local choice=16
    for _,m in ipairs({3,2,1}) do
        if bit.band(mask,l)==m then choice=m break end
        if bit.band(mask,r)==m then choice=m+4 break end
    end
    if l<3 or r<3 or k>=64 then choice=choice+8 end
    run(0,k,choice)
end
for k=0,63 do
    local phase=2
    if yes(k,32) then phase=3 end
    if yes(k,16) then phase=4 end
    if yes(k,8) then phase=7 end
    if yes(k,1) then phase=yes(k,2) and 1 or yes(k,4) and 6 or 0 end
    run(1,k,phase)
end
for k=0,255 do
    local want=0
    if yes(k,32) then want=k>=128 and 5 or k>=64 and 4 or 3 end
    if yes(k,2) then
        want=0
        if yes(k,4) then want=({0,1,2,0})[math.floor(k/8)%4+1] end
    end
    if yes(k,1) then want=0 end
    run(2,k,want);run(3,k,want)
end
for k=0,511 do
    local threshold=({16,4,16,8})[k%4+1]
    local v=yes(k,64) and 1 or 0
    if yes(k,threshold) and not yes(k,32) then v=18 end
    run(4,k,v+(k>=256 and 8 or k>=128 and 4 or 0))
end
for k=0,2047 do
    run(5,k,(k%128>0 or bit.band(k,384)==384 or bit.band(k,1536)==1536) and 1 or 0)
end
for k=0,31 do
    local v=k>=16 and 3 or k>=8 and 2 or 0
    if yes(k,k%2==1 and 4 or 2) then v=1 end
    run(6,k,v)
end
for total=0,2000 do
    run(7,total,total-math.min(1000,math.floor(.8*total+.5)))
    run(7,total+2048,math.ceil(total/2))
end
for _,bad in ipairs({-5,1.5,4096}) do
    req[0]=bad;b.host.advance();assert(res[0]==0)
end
b.close()
print("PASS",checks,"pressure channel, phase, motor, warning, display, relief and split combinations")
