-- Passenger 777-300ER, degrees C, no forward cargo A/C. FCOM 2.10,
-- 2.40 and AMM 31-61-00-075. Graphics consume the system solution only.
local a={}
for _,k in ipairs({"zone_temps_target","zone_temps_status","zone_invalid","pack_valves_status","pack_invalid",
    "pack_standby","pack_fault","trim_air_valves_status","trim_fault","duct_press","duct_invalid",
    "bleed_valves_status","bleed_failed","isln_failed","isolation_valves_status","isln_flow",
    "starter_valve_status","engine_anti_ice_valves_status","wing_anti_ice_valves_status","segment"}) do
    a[k]=globalPropertyfa("Strato/777/air/"..k)
end
for _,k in ipairs({"ready","fd_trim","ground_air","apu_running"}) do a[k]=globalPropertyf("Strato/777/air/"..k) end
a.cowlFail=globalPropertyfa("Strato/777/air/ice/eai_disagree")
a.wingFail=globalPropertyfa("Strato/777/air/ice/wai_disagree")
a.pump=globalPropertyia("Strato/777/hydraulics/pump/demand/actual")
local paper,lime,gold={.98,.99,1},{.1,1,.26},{1,.65,.03}
local sky,pink,body,ink={.27,.86,1},{1,.19,1},{.26,.29,.34},{.006,.012,.021}
local function text(x,y,s,c,size)
    drawText(font,x,y,s,size or 32,false,false,TEXT_ALIGN_CENTER,c or paper)
end
local function line(x,y,u,v,c,w) sasl.gl.drawWideLine(x,y,u,v,w or 3,c or paper) end
local function rect(x,y,w,h,c) sasl.gl.drawRectangle(x-w/2,y-h/2,w,h,c) end
local function tri(x,y,u,v,p,q,c) sasl.gl.drawTriangle(x,y,u,v,p,q,c) end
local function box(x,y,w,h,c)
    local l,r,b,t=x-w/2,x+w/2,y-h/2,y+h/2
    line(l,b,r,b,c) line(l,t,r,t,c) line(l,b,l,t,c) line(r,b,r,t,c)
end
local function arc(x,y,r,start,span,c,w)
    local u,v=x+r*math.cos(start),y+r*math.sin(start)
    for j=1,20 do
        local angle=start+j*span/20
        local p,q=x+r*math.cos(angle),y+r*math.sin(angle)
        line(u,v,p,q,c,w)
        u,v=p,q
    end
end
local function path(on,...)
    local points={...}
    for i=1,#points-2,2 do
        line(points[i],points[i+1],points[i+2],points[i+3],on and lime or paper,on and 12 or 3)
    end
end
local function arrow(x,y,dx,dy,on)
    local p,q=x-30*dx,y-30*dy
    local l,b,r,t=p+17*dy,q-17*dx,p-17*dy,q+17*dx
    tri(x,y,l,b,r,t,on and lime or ink)
    if not on then path(false,x,y,l,b,r,t,x,y) end
end
local function cross(x,y)
    line(x-20,y-20,x+20,y+20,gold,5)
    line(x-20,y+20,x+20,y-20,gold,5)
end
local function valve(x,y,vertical,open,flow,failed,antiIce)
    local c=failed and gold or flow and lime or paper
    rect(x,y,52,52,ink)
    arc(x,y,27,0,2*math.pi,antiIce and not failed and paper or c,4)
    if failed then cross(x,y) return end
    local function bar(offset)
        if vertical==open then line(x+offset,y-25,x+offset,y+25,c,flow and 9 or 4)
        else line(x-25,y+offset,x+25,y+offset,c,flow and 9 or 4) end
    end
    if open then bar(0) else bar(-5) bar(5) end
end
local function temp(i,x,y)
    rect(x,y+13,146,52,ink)
    if get(a.zone_invalid,i)~=1 then
        text(x-35,y,tostring(math.floor(get(a.zone_temps_status,i)+.5)),paper,35)
    end
    text(x+35,y,tostring(math.floor(get(a.zone_temps_target,i)+.5)),pink,36)
end
local function zones()
    rect(760,1182,1080,232,body)
    tri(1300,1298,1300,1335,1160,1298,body)
    for j=0,57 do
        local distance=(j+.5)/58
        local w=171*math.sqrt(1-distance*distance)
        rect(220-w/2,1182+j*2,w+1,3,body)
        rect(220-w/2,1182-j*2,w+1,3,body)
    end
    text(581,1243,"MASTER",paper,33)
    rect(759,1256,150,51,ink)
    text(759,1243,tostring(math.floor(get(a.zone_temps_target,10)+.5)).." C",pink,37)
    for i,name in ipairs({"F/D","A","B","C","D","E","F"}) do
        local x=155+(i-1)*173
        text(x,1190,name,paper,32)
        temp(i,x,1141)
    end
    text(868,1083,"AFT",paper,28) temp(8,868,1037)
    text(1041,1083,"BULK",paper,28) temp(9,1041,1037)
    for j=1,20 do
        local u,v=(j-1)*math.pi/20,j*math.pi/20
        tri(196,1028,196+55*math.cos(u),1028+55*math.sin(u),196+55*math.cos(v),1028+55*math.sin(v),ink)
    end
    arc(196,1028,55,0,math.pi,paper,3)
    line(141,1028,251,1028,paper)
    local t=math.pi*(1-get(a.fd_trim))
    line(196,1028,196+50*math.cos(t),1028+50*math.sin(t),paper,5)
    text(118,1024,"C",paper,26) text(274,1024,"W",paper,26)
    text(196,981,"F/D TRIM",paper,29)
end
local function side(i)
    local right=i==2
    local dir=right and -1 or 1
    local function X(x) return right and 1365-x or x end
    local label=right and "R" or "L"
    local on=get(a.pack_valves_status,i)==2
    local invalid=get(a.pack_invalid,i)==1
    local bad=get(a.pack_fault,i)==1 and not invalid
    local trim=get(a.trim_air_valves_status,i)==2
    local src=get(a.bleed_valves_status,i)==2
    local wai=get(a.wing_anti_ice_valves_status,i)==2
    local eai=get(a.engine_anti_ice_valves_status,i)==2
    local start=get(a.starter_valve_status,i)==1 and get(a.duct_press,i)>1
    local pump=get(a.pump,i+1)==1 and get(a.segment,i+1)==1
    local packColor=bad and gold or on and not invalid and lime or paper
    local x=X(365)
    path(on or trim,x,602,x,781)
    path(on and not invalid,x,781,x,940)
    arrow(x,965,0,1,on and not invalid)
    arc(x-39,864,27,math.pi/2,math.pi,packColor,4)
    arc(x+39,864,27,-math.pi/2,math.pi,packColor,4)
    for _,y in ipairs{837,891} do line(x-39,y,x+39,y,packColor,4) end
    if bad then cross(x,864) end
    text(X(195),852,label.." PACK",paper,32)
    if get(a.pack_standby,i)==1 then text(X(182),802,"STBY COOLING",gold,28) end
    path(trim,x,781,X(518),781,X(518),940)
    arrow(X(518),965,0,1,trim)
    valve(X(518),864,true,trim,trim,get(a.trim_fault,i)==1)
    text(X(574),851,label)
    text(X(179),687,"DUCT PRESS",paper,31)
    box(X(179),635,112,63,paper)
    if get(a.duct_invalid,i)~=1 then text(X(179),618,tostring(math.floor(get(a.duct_press,i)+.5)),paper,45) end
    path(wai,x,481,X(178),481)
    valve(X(279),481,false,wai,wai,get(a.wingFail,i)==1,true)
    arrow(X(150),481,-dir,0,wai)
    text(X(94),469,"WAI")
    path(pump,X(610),602,X(610),481,X(564),481)
    arrow(X(535),481,-dir,0,pump)
    text(X(456),484,"AIR C"..i,sky,28) text(X(456),447,"HYD",sky,28)
    -- Tapered engine symbol. The starter is fed from the riser even
    -- with the engine supply valve closed during a pneumatic start.
    rect(X(175),225,102,104,body)
    for _,sign in ipairs{-1,1} do
        local y=225+sign*52
        rect(X(175),y+sign*12,76,24,body)
        tri(X(124),y,X(137),y,X(137),y+sign*24,body)
        tri(X(226),y,X(213),y,X(213),y+sign*24,body)
        path(false,X(124),y,X(137),y+sign*24,X(213),y+sign*24,X(226),y)
    end
    path(false,X(124),173,X(124),277)
    path(false,X(226),173,X(226),277)
    path(src,X(175),225,x,225)
    path(src or start,x,225,x,481)
    path(src or start or wai,x,481,x,602)
    valve(X(175),225,false,src,src,get(a.bleed_failed,i)==1)
    text(X(175),96,label.." ENG",paper,31)
    path(eai,X(125),178,X(63),178,X(63),273,X(103),273)
    arrow(X(132),273,dir,0,eai)
    valve(X(63),225,true,eai,eai,get(a.cowlFail,i)==1,true)
    text(X(91),321,"EAI",paper,30)
    path(start,x,225,x,144,X(249),144)
    arrow(X(220),144,-dir,0,start)
    valve(X(304),144,false,get(a.starter_valve_status,i)==1,start,false)
    text(X(322),80,"START",paper,30)
end
function DrawAirSynoptic()
    if get(a.ready)~=1 then return end
    zones()
    local joints={365,610,755,1000}
    for i,x in ipairs({487,682,878}) do
        local flow=get(a.isln_flow,i)==1
        path(flow,joints[i],602,joints[i+1],602)
        valve(x,602,false,get(a.isolation_valves_status,i)==1,flow,get(a.isln_failed,i)==1)
        text(x,650,({"L","C","R"})[i])
    end
    text(583,650,"ISLN",paper,28) text(779,650,"ISLN",paper,28)
    text(682,866,"TRIM",paper,33) text(682,824,"AIR",paper,33)
    side(1) side(2)
    local apu=get(a.bleed_valves_status,3)==2
    local start=get(a.starter_valve_status,3)==1
    path(apu,610,602,610,188)
    valve(610,363,true,apu,apu,get(a.bleed_failed,3)==1)
    text(684,351,"APU")
    if get(a.ground_air)==1 then
        text(872,352,"GND AIR",sky,32)
        path(true,755,400,755,602)
        arrow(755,438,0,1,true)
        path(true,610,400,610,602)
        arrow(610,438,0,1,true)
    end
    path(start,610,268,760,268,760,145,680,145)
    valve(760,206,true,start,start,false)
    arrow(654,145,-1,0,start)
    text(856,194,"START",paper,31)
    box(610,145,86,86,get(a.apu_running)==1 and lime or paper)
    text(610,57,"APU",paper,31)
end
