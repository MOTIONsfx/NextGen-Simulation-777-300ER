-- Headless contract test for the built aircraft module. No simulator required.
local root=assert(arg[1]):gsub("\\","/")
local bridge=dofile(root.."/native/NextGenSystems/tests/bridge.lua")
local function bind(name,count)
    local prefix="Strato/777/native/v1/"..name
    local function array(suffix)
        bridge.define(prefix..suffix,"array["..count.."]")
        return bridge.refs[prefix..suffix]
    end
    return {input=array("_in"),output=array("_out"),name=name}
end
local h,e,f=bind("hyd",13),bind("elec",7),bind("fuel",13)
local cases=0
local function run(bank,lane,key,expected)
    bank.input[lane]=key+1
    assert(bridge.host.advance()>0)
    local raw=bank.output[lane]
    assert(raw==(key+1)*4096+expected+1,bank.name.." "..lane.." key "..key.." raw "..raw)
    cases=cases+1
end
local function yes(k,w)return math.floor(k/w)%2==1 end
local function bit(b)return b and 1 or 0 end
for lane=0,7 do
    local electric=({false,true,true,false,true,false,false,true})[lane+1]
    for k=0,31 do
        local flow=yes(k,1) and yes(k,2) and yes(k,electric and 8 or 16)
        local ind=yes(k,4) and 2 or not yes(k,1) and 0 or flow and 1 or -1
        run(h,lane,k,bit(flow)+2*(ind+1))
    end
end
for lane=8,11 do
    for k=0,15 do
        local cmd=yes(k,1)
        local closed=yes(k,4) or (cmd and not yes(k,2))
        local ind=yes(k,8) and 2 or cmd~=closed and -1 or bit(closed)
        run(h,lane,k,bit(closed)+2*(ind+1))
    end
end
for k=0,2047 do
    local auto=k%4==3 and math.floor(k/4)%4>0 and math.floor(k/16)%4>0
    local power=yes(k,256) or yes(k,512)
    local release=yes(k,1024) or (yes(k,128) and yes(k,256)) or (power and (auto or yes(k,64)))
    run(h,12,k,bit(release))
end
print("PASS HYD pump channels, valve failures and RAT deployment",cases)
for lane=0,4 do
    for k=0,1023 do
        local sides=yes(k,64) and 2 or 1
        local cap=k%64-1
        local cabin,ife=yes(k,128),yes(k,256)
        local load=sides*((cabin and 23 or 0)+(ife and 6 or 0))
        local shed=0
        for i,cost in ipairs{cabin and 14 or 0,cabin and 9 or 0,ife and 6 or 0} do
            if load>cap then shed=i;load=load-sides*cost end
        end
        if load>cap and yes(k,512) then shed=4 end
        run(e,lane,k,shed)
    end
end
for k=0,255 do
    local l,r=yes(k,1),yes(k,2)
    local rat=k%8==4
    local mask=0
    local mains={false,false}
    for i,available in ipairs{l,l or rat,r or rat,r} do
        if available and not yes(k,2^(i+2)) then
            mask=mask+2^(i-1)
            if i==1 then mains[1]=true elseif i==4 then mains[2]=true end
        end
    end
    if rat and mask>0 then mask=mask+64 end
    for i=1,2 do
        if mains[i] or (not yes(k,128) and mains[3-i]) then mask=mask+2^(i+3) end
    end
    run(e,5,k,mask)
end
for k=0,511 do
    local c1,c2,batt,landing=yes(k,1),yes(k,2),yes(k,4),yes(k,16)
    local bat=k%16==12
    local i1,i2=c1,c2
    if not landing and (c1 or c2) then i1,i2=true,true end
    local regulated=i1 or (landing and yes(k,32))
    local direct=yes(k,64) and not landing
    local inv=not direct and not yes(k,128) and not yes(k,256) and (regulated or batt)
    local ac=not yes(k,128) and (direct or inv)
    run(e,6,k,bit(i1 or bat)+2*bit(i2)+4*bit(bat)+8*bit(regulated)+16*bit(inv)+32*bit(ac))
end
print("PASS ELEC all source priorities, TRUs, standby and RAT ties, cumulative",cases)
for lane=0,8 do
    for k=0,127 do
        local req=yes(k,1)
        local motor=k%4==3 and not yes(k,8) and k<64
        local flow=motor and yes(k,4)
        local sensor=math.floor(k/16)%4
        local low=k>=64 or sensor==1 or (sensor~=2 and not flow)
        local psi=flow and ({12,12,36,36,12,12,24,36,36})[lane+1] or 0
        local ind=sensor==3 and 3 or req and low and -1 or bit(motor)
        run(f,lane,k,bit(motor)+2*bit(flow)+4*bit(low)+8*(ind+1)+64*psi)
    end
end
for k=0,31 do
    local cross=k>=16
    local function route(own,other,localCenter,remoteCenter,source)
        if localCenter then return 2,0 end
        if cross and remoteCenter then return 2,1 end
        if own then return source,0 end
        if cross and other then return 4-source,1 end
        return 0,0
    end
    local l,a=route(yes(k,1),yes(k,2),yes(k,4),yes(k,8),1)
    local r,b=route(yes(k,2),yes(k,1),yes(k,8),yes(k,4),3)
    run(f,9,k,l+4*r+16*a+32*b)
end
for k=0,127 do
    local allowed=k%4==3
    local enabled=allowed and not yes(k,4)
    local live=allowed and yes(k,4) and yes(k,8) and not yes(k,16) and k>=32
    run(f,10,k,live and 3 or enabled and 1 or 0)
end
run(f,11,0,1224);run(f,11,1,1406);run(f,12,0,363);run(f,12,1,1043)
print("PASS FUEL pumps, crossfeed routing, jettison enables and rates, cumulative",cases)
for _,v in ipairs{0,-1,4096,1.5,math.huge,0/0} do
    h.input[0]=v
    assert(bridge.host.advance()>0 and h.output[0]==0)
end
bridge.close()
print("PASS invalid requests and plugin lifetime")
