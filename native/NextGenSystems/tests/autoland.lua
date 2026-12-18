-- Run from LuaJIT CLI against the compiled plugin, with an external host.
local root=assert(arg[1]):gsub("\\","/")
local b=dofile(root.."/native/NextGenSystems/tests/bridge.lua")
local prefix="Strato/777/native/v1/autoland_"
for _,s in ipairs({"in","out"})do b.define(prefix..s,"array[8]")end
local req,res=b.refs[prefix.."in"],b.refs[prefix.."out"]
local checks=0
local function run(i,k,v)
    req[i]=k+1
    assert(b.host.advance()>0)
    assert(res[i]==(k+1)*4096+v+1,"autoland lane "..i.." key "..k)
    checks=checks+1
end
local function is(k,b)return math.floor(k/b)%2==1 end
for k=0,2047 do
    local fault=false
    for _,unit in ipairs{1,4,16,64}do
        if math.floor(k/unit)%4>=2 then fault=true end
    end
    run(0,k,(fault or is(k,512)) and 1 or k>0 and 2 or 3)
end
for k=0,127 do
    local prev=math.floor(k/4)%4
    local live=k%4
    local shown=0
    if is(k,16) then
        shown=1
        if live>=2 and is(k,32) then
            if not is(k,64) then shown=live elseif prev>=2 then shown=prev end
        end
    end
    run(1,k,shown)
    local p=k%8
    local q=0
    if is(k,8)then
        if p==0 then q=1
        elseif p==1 then q=is(k,16) and 2 or 1
        elseif p<4 and not is(k,64) then q=(p==3 or is(k,32)) and 3 or 2
        else q=4 end
    end
    run(2,k,q)
end
for k=0,2000 do
    local x=k<=744 and 400+100*(k-240)/504 or 500+100*(k-744)/576
    run(3,k,math.max(400,math.min(600,math.floor(x+.50000001))))
end
for k=0,1000 do run(4,k,math.floor((k*(1600-math.floor(6*k/10))+500)/1000))end
for k=0,1023 do
    local a=k%256
    local delta=is(k,512) and math.min(a,50) or math.min(50,math.max(0,a-50))
    run(5,k,is(k,256) and delta or 0)
end
for k=0,63 do
    local severity=0
    if k%4==1 then severity=(is(k,4) or is(k,16)) and 2 or 1
    elseif k%4==2 and k<32 then severity=is(k,8) and 8 or 4 end
    run(6,k,severity)
end
for k=0,350 do run(7,k,math.min(60,math.max(10,math.ceil(70-k/2))))end
b.close()
print("PASS",checks,"autoland combinations through compiled plugin")
