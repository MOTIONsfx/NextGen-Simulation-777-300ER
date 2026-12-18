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
-- Evaluate priorities from lowest to highest. Both copies of each lane
-- are checked independently against the compiled aircraft module.
for k=0,2047 do
    local descent,one,apu,ten,wing=yes(k,1),yes(k,2),yes(k,4),yes(k,8),yes(k,16)
    local ground,single,fire=yes(k,32),yes(k,64),yes(k,128)
    local want=1
    if ten then want=2 end
    if not apu then
        if descent or one then want=2 end
        if single or (one and ground) or (one and wing) then want=3 end
        if wing and (single or (descent and one)) then want=4 end
    end
    if yes(k,512) or (one and yes(k,256)) then want=4 end
    if fire then want=2 end
    if yes(k,1024) then want=0 end
    for i=8,9 do check(i,k,want) end
end
local rate={197,165,113,67.5}
for k=0,2047 do
    local sched,fans=k%8,math.floor(k/128)%8
    if sched<5 and fans<5 then
        local up,lo,high,apu,bak=yes(k,8),yes(k,16),yes(k,32),yes(k,64),yes(k,1024)
        local want=0
        if sched~=0 and not (up and lo) then
            local valve=high and 2 or 1
            local demand=rate[sched]
            if sched==1 then demand=demand+33.5*fans end
            if apu then demand=197 valve=1 end
            if up then valve=2 end
            if lo then valve=1 end
            if bak then
                valve=2
                demand=({150,200,250,250,250})[fans+1]
                if sched==4 and fans<3 then demand=67 end
                if lo then valve=0 demand=0 end
            end
            want=demand*8+valve
        end
        for i=10,11 do check(i,k,want) end
    end
end
for k=0,511 do
    local current,request,ground,both,elapsed=k%4,yes(k,4),yes(k,8),yes(k,16),yes(k,32)
    local want=0
    if current==1 and ground then want=both and elapsed and 2 or 1 end
    if current==2 and both then want=2 end
    if request and ground then want=both and 2 or 1 end
    if want==2 and not yes(k,256) then want=0 end
    if yes(k,64) or not yes(k,128) then want=0 end
    check(12,k,want)
end
b.close()
assert(cases==6208)
print("PASS",cases,"pack schedule, valve demand and APU takeoff combinations")
