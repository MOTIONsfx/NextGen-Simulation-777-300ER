-- Run in CLI LuaJIT only, with checkout and external test build paths.
local root=assert(arg[1]):gsub("\\","/")
local b=dofile(root.."/native/NextGenSystems/tests/bridge.lua")
local base="Strato/777/native/v2/air_"
for _,s in ipairs{"in","out"} do b.define(base..s,"array[13]") end
local req,res=b.refs[base.."in"],b.refs[base.."out"]
local cases=0
local function check(lane,key,answer)
    req[lane]=key+1
    assert(b.host.advance()>0)
    assert(res[lane]==(key+1)*4096+answer+1,"lane "..lane.." key "..key)
    cases=cases+1
end
local function bit(x)return x and 1 or 0 end
local function yes(k,w)return math.floor(k/w)%2==1 end
for lane=0,2 do
    for k=0,31 do
        local auto,isolated,join=yes(k,1),yes(k,2),yes(k,4)
        local command=auto and not isolated and (lane~=1 or join)
        local actual=command
        if yes(k,8) then actual=false end
        if yes(k,16) then actual=true end
        local lamp=not actual and (not auto or isolated or command)
        check(lane,k,bit(command)+2*bit(actual)+4*bit(command~=actual)+8*bit(lamp))
    end
end
-- Flood fill each source. Remove one edge at a time to identify
-- precisely the valves on which some active consumer depends.
for k=0,2047 do
    local function fill(blocked)
        local p={}
        for j=0,3 do p[j]=yes(k,2^j) end
        for _=1,3 do
            for j=0,2 do
                if j~=blocked and yes(k,16*2^j) and (p[j] or p[j+1]) then p[j],p[j+1]=true,true end
            end
        end
        return p
    end
    local actual,answer=fill(-1),0
    for j=0,3 do answer=answer+bit(actual[j])*2^j end
    for j=0,2 do
        local cut=fill(j)
        for i=0,3 do
            if actual[i] and not cut[i] and yes(k,128*2^i) then
                answer=answer+16*2^j
                break
            end
        end
    end
    check(3,k,answer)
end
for lane=4,5 do
    for k=0,511 do
        local standby=yes(k,1) and yes(k,16) and not yes(k,8)
        local off=k%16~=3 or (standby and yes(k,32) and yes(k,64))
        local fault=not yes(k,128) or yes(k,256)
        check(lane,k,bit(not off)+2*bit(standby)+4*bit(not off and not fault)+8*bit(off)+16*bit(fault))
    end
end
for lane=6,7 do
    for k=0,127 do
        local failed=not yes(k,1) or yes(k,16) or yes(k,64)
        check(lane,k,bit(k==3)+2*bit(failed))
    end
end
b.close()
print("PASS",cases,"AIR combinations including 2048 manifold keys and single-valve dependency checks")
