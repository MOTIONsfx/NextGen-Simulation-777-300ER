-- Run from LuaJIT CLI against the compiled plugin, with an external host.
local root=assert(arg[1]):gsub("\\","/")
local b=dofile(root.."/native/NextGenSystems/tests/bridge.lua")
local prefix="Strato/777/native/v1/approach_"
for _,s in ipairs({"in","out"})do b.define(prefix..s,"array[7]")end
local req,res=b.refs[prefix.."in"],b.refs[prefix.."out"]
local checks=0
local function run(i,k,v)
    req[i]=k+1
    assert(b.host.advance()>0)
    assert(res[i]==(k+1)*4096+v+1,"approach lane "..i.." key "..k)
    checks=checks+1
end
local function yes(k,w)return math.floor(k/w)%2==1 end
-- Expected transitions expressed as event tables, separate from solver code.
local function flag(t,n)return t and n or 0 end
for k=0,511 do
    local m,e=k%8,math.floor(k/8)%8
    local high,tune=yes(k,64),yes(k,128)
    local t={
        [1]={[0]=tune and 1 or 0,0,high and 0 or 2,0,4,5,6},
        [2]={[0]=tune and 3 or 0,tune and 3 or 1,tune and 4 or 2,0,high and 0 or 4,high and 0 or 5,high and 0 or 6},
        [3]={[2]=0,[4]=0},[4]={[5]=0}
    }
    local result=t[e] and t[e][m] or m
    if k<256 or e>=5 or m==7 then result=0 end
    run(0,k,result)
    local app=m>=3 and m<=6
    local captured=m==2 or (app and m>=4)
    local lock=yes(k,64) or captured and (yes(k,8) or yes(k,16) and yes(k,32))
    local unavailable=app and yes(k,8) and yes(k,128)
    run(2,k,flag(lock,1)+flag(m==1 or m==2,2)+flag(app,4)+flag(unavailable,8)+flag(unavailable and k>=256 and m~=6,16))
end
for k=0,1023 do
    local m=k%8
    local l=bit.band(k,56)==56
    local g=bit.band(k,448)==448
    local first=m==4 or m==6
    local state=0
    if m==1 then state=l and 2 or 1 elseif m==2 then state=2
    elseif m>=3 and m<=6 then
        state=3+flag(l or first,1)+flag(m>=5 or g and (first or k>=512),2)
    end
    run(1,k,state)
end
for k=0,2047 do
    for j=3,4 do
        local low=j==3 and 250 or 120
        local high=j==3 and 150 or 60
        local limit=k<1024 and low or high
        run(j,k,math.min(512+limit,math.max(512-limit,k%1024)))
    end
end
for k=0,31 do
    local v=k%4==1 and (k%8==1 and 1 or k%16==5 and 3 or k<16 and 7 or 15) or 0
    run(5,k,v);run(6,k,v)
end
b.close()
print("PASS",checks,"AFDS snapshots through compiled plugin")
