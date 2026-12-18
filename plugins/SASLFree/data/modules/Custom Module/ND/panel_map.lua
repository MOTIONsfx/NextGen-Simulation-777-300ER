local path=globalPropertyfa("Strato/777/fmc/route/map")
local fixes=globalPropertyfa("Strato/777/fmc/route/fixes")
local state=globalPropertyfa("Strato/777/fmc/route/state")
local power=globalPropertyfa("sim/cockpit2/electrical/bus_volts")
local light=globalPropertyfa("sim/cockpit2/switches/instrument_brightness_ratio")
local aligned=globalPropertyf("Strato/777/fltInst/adiru/status")
local y=globalProperty("sim/flightmodel/position/latitude")
local x=globalProperty("sim/flightmodel/position/longitude")
local track=globalPropertyf("sim/flightmodel/position/hpath")
local heading=globalPropertyf("sim/flightmodel/position/true_psi")
local speed=globalPropertyf("sim/flightmodel/position/groundspeed")
local utc=globalPropertyf("sim/time/zulu_time_sec")
local vMarker=globalPropertyfa("Strato/777/afds/vnav/marker")
local vTrack=globalPropertyf("Strato/777/afds/vnav/track")
local vDeviation=globalPropertyf("Strato/777/afds/vnav/deviation")
local efis={}
for i,s in ipairs({"","_copilot"}) do
    local p="sim/cockpit2/EFIS/"
    efis[i]={mode=globalPropertyi(p.."map_mode"..s),ctr=globalPropertyi(p.."map_mode_is_HSI"..s),
        range=globalPropertyf(p.."map_range_nm"..s)}
end

local sin,cos,rad,atan2=math.sin,math.cos,math.rad,math.atan2
local function unpack3(n)
    return string.char(math.floor(n/65536)%256,math.floor(n/256)%256,n%256)
end
local function readPath(base)
    local points={}
    for i=0,math.min(122,get(path,base+1) or 0)-1 do
        local j=base+2+5*i
        local name=(unpack3(get(path,j+3))..unpack3(get(path,j+4))):gsub("%z","")
        points[i+1]={lat=rad(get(path,j)),lon=rad(get(path,j+1)),kind=get(path,j+2),id=name}
    end
    return points
end
local rev,act,mod
local function bearingRange(a,b)
    local d=b.lon-a.lon
    local e=sin(d)*cos(b.lat)
    local n=cos(a.lat)*sin(b.lat)-sin(a.lat)*cos(b.lat)*cos(d)
    return atan2(e,n),atan2(math.sqrt(e*e+n*n),sin(a.lat)*sin(b.lat)+cos(a.lat)*cos(b.lat)*cos(d))
end
local function polar(p,brg,d)
    local lat=math.asin(math.max(-1,math.min(1,sin(p.lat)*cos(d)+cos(p.lat)*sin(d)*cos(brg))))
    local lon=p.lon+atan2(sin(brg)*sin(d)*cos(p.lat),cos(d)-sin(p.lat)*sin(lat))
    return {lat=lat,lon=lon}
end
local function same(a,b)
    return a and b and a.lat==b.lat and a.lon==b.lon and a.kind>=0 and b.kind>=0
end
-- First clip a segment to the map. This bounds dash generation even for a
-- transoceanic segment on the ten-mile scale and avoids drawing on other DUs.
local function line(x1,y1,x2,y2,width,color,dash,phase)
    local dx,dy=x2-x1,y2-y1
    local length=math.sqrt(dx*dx+dy*dy)
    if length<.01 then return phase end
    local low,high=0,1
    local function clip(p,q)
        if p<0 then low=math.max(low,q/p)
        elseif p>0 then high=math.min(high,q/p)
        elseif q<0 then high=-1 end
    end
    clip(-dx,x1-18);clip(dx,1347-x1);clip(-dy,y1-60);clip(dy,1190-y1)
    local function stroke(a,b)
        sasl.gl.drawWideLine(x1+dx*a,y1+dy*a,x1+dx*b,y1+dy*b,width,color)
    end
    if dash then
        local at=math.floor((low*length+phase)/(dash*2))*dash*2-phase
        while at<high*length do
            local a,b=math.max(low,at/length),math.min(high,(at+dash)/length)
            if b>a then stroke(a,b) end
            at=at+dash*2
        end
        return (phase+length)%(dash*2)
    end
    if low<high then stroke(low,high) end
    return phase
end
-- MFD routing and local radio monitor. External transmitter, data-link
-- message transport, real audio and terrain rendering are not provided.
local function panelArray(k)return globalPropertyfa("Strato/777/controls/"..k) end
local router=panelArray("display_route")
local ctlPos=panelArray("position")
local ctrlState=panelArray("panel_status")
local sources=panelArray("display_source")
local radioA,radioS=panelArray("active_khz"),panelArray("standby_khz")
local chan,reply,requests=panelArray("transmit"),panelArray("datalink_response"),panelArray("datalink_request")
function DrawCommPage(bright)
    sasl.gl.drawRectangle(0,0,1365,1365,{0,0,0,1})
    local white,cyan,green={bright,bright,bright,1},{0,bright,bright,1},{0,bright,0,1}
    local function put(x,y,title,color,pt)
        drawText(font,x,y,title,pt or 39,false,false,TEXT_ALIGN_LEFT,color)
    end
    put(80,1220,"COMM",white,54)
    put(80,1080,"RADIO",cyan);put(490,1080,"ACTIVE",cyan);put(920,1080,"STANDBY",cyan)
    for k,id in ipairs({"VHF L","VHF C","VHF R","HF L","HF R"}) do
        local j=({1,3,2,4,5})[k]
        local y=1070-97*k
        put(80,y,id,white)
        local function frequency(ref)
            local value=get(ref,j)
            if type(value)~="number" or value<=0 then return "------" end
            return string.format("%.3f",value/1000)
        end
        put(490,y,frequency(radioA),green,46)
        put(920,y,frequency(radioS),white,46)
    end
    put(80,455,"MIC",cyan)
    for j,seat in ipairs({"CAPT","F/O","OBS"}) do
        put(80+400*(j-1),365,seat,white)
        put(80+400*(j-1),298,({"VHF L","VHF R","VHF C","FLT","CAB","PA","HF L","HF R","SAT 1","SAT 2"})[get(chan,j)] or "----",green)
    end
    if get(requests,1)>0 then
        put(80,125,"DATALINK",cyan)
        local action=get(reply,1)==get(requests,1) and get(reply,2)%10 or 0
        put(490,125,({"ACCEPT","REJECT","CANCEL"})[action] or "PENDING",white)
    end
end

local atc=panelArray("traffic")
local function tcasProp(k)return globalPropertyfa("sim/cockpit2/tcas/indicators/relative_"..k) end
local relative,distance,bearing=tcasProp("altitude_mtrs"),tcasProp("distance_mtrs"),tcasProp("bearing_degs")
local tcasEnable={globalPropertyi("sim/cockpit2/EFIS/EFIS_tcas_on"),globalPropertyi("sim/cockpit2/EFIS/EFIS_tcas_on_copilot")}
local tcasStatus=globalPropertyi("Strato/777/TCAS/mode")
local altimeter={globalPropertyf("sim/cockpit2/gauges/indicators/altitude_ft_pilot"),globalPropertyf("sim/cockpit2/gauges/indicators/altitude_ft_copilot")}
function DrawPanelMap(side,lowerDisplay)
    local seat=efis[side]
    local mode=get(seat.mode)
    local bright=math.min(1,get(light,side==1 and 2 or 4) or 0)
    if get(power,side)<18 or bright<=0 then return end
    if not lowerDisplay and get(router,2*side-1)==1 then DrawCommPage(bright);return end
    if mode<2 or mode>4 or get(aligned)~=2 then return end
    local r=get(path,1)
    if not r or r==0 then act,mod,rev={},{},r end
    if rev~=r then act,mod,rev=readPath(2),readPath(614),r end

    local magenta={bright,0,bright,1}
    local white={bright,bright,bright,1}
    local cyan={0,bright,bright,1}
    local black={0,0,0,1}
    local plan=mode==4
    local centered=plan or get(seat.ctr)==1
    local own={lat=rad(get(y)),lon=rad(get(x))}
    local up=plan and 0 or rad(get(speed)>2 and get(track) or get(heading))
    local range=get(seat.range)
    if not range or range<1 or range>1280 then return end
    -- Local projection is azimuthal equidistant. Use true bearings throughout,
    -- including across the date line. Magnetic variation applies only on the CDU.
    local cx,cy=side==1 and 692 or 695,centered and 682 or (side==1 and 419 or 439)
    local scale=3440.065*(centered and 487 or 685)/range
    local function project(p)
        local a,d=bearingRange(own,p)
        return cx+sin(a-up)*d*scale,cy+cos(a-up)*d*scale
    end
    local function text(u,v,label,pt,color,align)
        drawText(font,u+2,v-2,label,pt,false,false,align,black)
        drawText(font,u,v,label,pt,false,false,align,color)
    end
    local data=get(ctlPos,35+side*2)==1
    if get(ctlPos,36+side*2)==1 then
        local d=plan and 0 or get(heading)-math.deg(up)
        local function mark(radius,offset)
            local a=rad(d+offset)
            return cx+radius*sin(a),cy+radius*cos(a)
        end
        local px,py=mark(69,0)
        for _,dir in ipairs({-1,1}) do
            local u,v=mark(63,dir*32)
            line(u,v,px,py,3,cyan)
        end
        text(54,136,"POS",30,cyan,TEXT_ALIGN_LEFT)
    end
    if get(ctrlState,16)==1 then
        -- Keep heading reference outside the route clip (upper edge 1190).
        text(682,1240,string.format("%03d TRUE",math.floor(get(heading)+.5)%360),32,white,TEXT_ALIGN_CENTER)
    end
    if get(sources,side)==side+2 then text(55,220,"CDU",32,white,TEXT_ALIGN_LEFT) end
    if get(sources,side+2)==3-side then text(55,265,"DSPL ALTN",28,white,TEXT_ALIGN_LEFT) end
    if get(sources,side+4)==side+2 then text(55,310,"ATT ALTN",28,white,TEXT_ALIGN_LEFT) end
    -- Supplement the TCAS bearing symbols with the selected altitude tags.
    if not plan and get(tcasEnable[side])==1 and get(tcasStatus)>0 then
        local j=(side-1)*3
        local pilot=get(atc,7)==1 and 3-side or side
        local ownAlt=get(altimeter[pilot])
        for k=2,64 do
            local nm=get(distance,k)/1852
            local ft=get(relative,k)*3.28084
            if nm>.01 and nm<=range and ft>=get(atc,j+1) and ft<=get(atc,j+2) then
                local a=rad(get(bearing,k)+get(heading))-up
                local u,v=cx+scale*nm*sin(a)/3440.065,cy+scale*nm*cos(a)/3440.065
                if u>54 and u<1300 and v>100 and v<1110 then
                    local abs=get(atc,j+3)==1
                    local tag=string.format(abs and "%03d" or "%+03d",math.floor((ft+(abs and ownAlt or 0))/100+.5))
                    text(u,v+(ft>=0 and 18 or -38),tag,26,cyan,TEXT_ALIGN_CENTER)
                end
            end
        end
    end
    local strokes={}
    local function segment(a,b,col,dash)
        local brg,d=bearingRange(a,b)
        local xx,yy=project(a)
        local steps=math.max(1,math.ceil(d*3440.065/60))
        local phase=0
        for s=1,steps do
            local ux,uy=project(s==steps and b or polar(a,brg,d*s/steps))
            -- The antipode of the map centre is a projection discontinuity.
            if math.abs(xx-ux)+math.abs(yy-uy)<scale*math.pi then
                if math.min(xx,ux)<1350 and math.max(xx,ux)>15 and math.min(yy,uy)<1195 and math.max(yy,uy)>55 then
                    strokes[#strokes+1]={xx,yy,ux,uy}
                    phase=line(xx,yy,ux,uy,5,col,dash,phase)
                end
            end
            xx,yy=ux,uy
        end
    end
    local function common(a,b)
        for j=2,#act do
            if same(a,act[j-1]) and same(b,act[j]) then return true end
        end
        return false
    end
    local function pathLines(points,col,dash)
        for i=2,#points do
            local a,b=points[i-1],points[i]
            if a.kind>=0 and b.kind>=0 and (not dash or not common(a,b)) then
                segment(a,b,col,dash)
            end
        end
    end
    local pending=get(path,2)~=0
    pathLines(act,magenta,nil)
    pathLines(mod,pending and white or cyan,pending and 14 or 35)
    local used={{cx-43,cy-55,cx+43,cy+12}}
    for i=1,3 do
        local tick=cy+scale*range*i/(3440.065*4)
        used[#used+1]={cx-(i==2 and 106 or 20),tick-22,cx+22,tick+22}
    end
    -- A separating-axis test rejects labels on a route stroke, including a
    -- modification running through a label belonging to the committed path.
    local function blocks(s,x,y,w,h)
        local dx,dy=(s[3]-s[1])/2,(s[4]-s[2])/2
        local u,v=s[1]+dx-x,s[2]+dy-y
        return math.abs(u)<=w+math.abs(dx) and math.abs(v)<=h+math.abs(dy)
            and math.abs(u*dy-v*dx)<=w*math.abs(dy)+h*math.abs(dx)
    end
    local function free(a,b,w,allowCrowded)
        if a<23 or a+w>1340 or b<68 or b>1140 then return false end
        for _,p in ipairs(used) do
            if a<p[3] and a+w>p[1] and b<p[4] and b+42>p[2] then return false end
        end
        if not allowCrowded then
            for _,s in ipairs(strokes) do
                if blocks(s,a+w/2,b+16,w/2+6,24) then return false end
            end
            local radius=scale*range/3440.065
            if math.abs(math.sqrt((a+w/2-cx)^2+(b+16-cy)^2)-radius)<43 then return false end
        end
        used[#used+1]={a,b,a+w,b+42}
        return true
    end
    local function point(p,col,eta)
        if not p or p.kind<1 or p.kind>2 then return end
        local u,v=project(p)
        if u<40 or u>1325 or v<83 or v>1160 then return end
        if math.abs(cx-u)+math.abs(cy-v)<24 then return end
        local a,b=u,v+21
        for k=1,8 do
            local radius=k%2==1 and 7 or 21
            local xx,yy=u+radius*sin(k*math.pi/4),v+radius*cos(k*math.pi/4)
            line(a,b,xx,yy,3,col)
            a,b=xx,yy
        end
        local w=22*#p.id
        for pass=1,2 do
            for _,dy in ipairs({4,-40,42,-79}) do
                for _,dx in ipairs({27,-27-w}) do
                    if free(u+dx,v+dy,w,pass==2) then
                        text(u+dx,v+dy,p.id,34,col,TEXT_ALIGN_LEFT)
                        if eta and free(u+dx,v+dy-42,96,false) then
                            text(u+dx,v+dy-42,eta,27,white,TEXT_ALIGN_LEFT)
                        end
                        return
                    end
                end
            end
        end
    end
    local nm,prior=0,own
    for i,p in ipairs(act) do
        local eta
        if data and i>1 and prior and p.kind>0 and get(speed)>15 then
            local _,arc=bearingRange(prior,p)
            nm=nm+arc*3440.065
            local minute=math.floor(get(utc)/60+nm/(get(speed)*1.943844)*60+.5)%1440
            eta=string.format("%02d%02dz",math.floor(minute/60),minute%60)
            prior=p
        elseif i>1 then prior=nil end
        point(p,i==2 and magenta or white,eta)
    end
    for _,p in ipairs(mod) do
        local dup=false
        for _,a in ipairs(act) do if same(p,a) then dup=true;break end end
        if not dup then point(p,pending and white or cyan) end
    end
    local green={0,bright,0,1}
    -- CDU FIX INFO publishes two independent slots. Project geographic
    -- rings on the same sphere as the route, including in north-up PLAN.
    local function symbol(p,name)
        local u,v=project(p)
        if u<35 or u>1330 or v<77 or v>1173 then return end
        for j=0,15 do
            local a,b=j*math.pi/8,(j+1)*math.pi/8
            line(u+16*cos(a),v+16*sin(a),u+16*cos(b),v+16*sin(b),3,green)
        end
        if name and free(u+21,v+12,#name*21,false) then
            text(u+21,v+12,name,31,green,TEXT_ALIGN_LEFT)
        end
    end
    for base=1,13,12 do
        if get(fixes,base)==1 then
            local p={lat=rad(get(fixes,base+1)),lon=rad(get(fixes,base+2))}
            local id=(unpack3(get(fixes,base+3))..unpack3(get(fixes,base+4))):gsub("%z","")
            symbol(p,id)
            local _,sep=bearingRange(own,p)
            for j=5,9,2 do
                local b,nm=get(fixes,base+j),get(fixes,base+j+1)
                if b>=0 and nm>0 then
                    symbol(polar(p,rad(b),nm/3440.065))
                elseif b>=0 then
                    segment(p,polar(p,rad(b),math.min(math.pi*.99,sep+range*3/3440.065)),green,12)
                elseif nm>0 and math.abs(sep*3440.065-nm)<range*3 then
                    local steps=math.min(256,math.max(48,math.ceil(36*math.sqrt(nm/range))))
                    local x1,y1=project(polar(p,0,nm/3440.065))
                    local phase=0
                    for k=1,steps do
                        local x2,y2=project(polar(p,k*2*math.pi/steps,nm/3440.065))
                        phase=line(x1,y1,x2,y2,3,green,12,phase)
                        x1,y1=x2,y2
                    end
                end
            end
        end
    end
    if get(vMarker,1)==1 then
        local u,v=project({lat=rad(get(vMarker,2)),lon=rad(get(vMarker,3))})
        if u>52 and u<1210 and v>85 and v<1150 then
            for i=0,15 do
                local a,b=i*math.pi/8,(i+1)*math.pi/8
                line(u+12*cos(a),v+12*sin(a),u+12*cos(b),v+12*sin(b),3,green)
            end
            text(u+18,v+13,"T/D",30,green,TEXT_ALIGN_LEFT)
        end
    end
    if get(vTrack)==1 and not plan then
        local delta=get(vDeviation)
        local py=665-math.min(1,math.max(-1,delta/400))*146
        line(1260,519,1260,811,2,white)
        for k=-2,2 do line(1250,665+k*73,1270,665+k*73,3,white) end
        line(1232,py,1248,py+11,4,magenta)
        line(1248,py+11,1260,py,4,magenta)
        line(1260,py,1248,py-11,4,magenta)
        line(1248,py-11,1232,py,4,magenta)
        if math.abs(delta)>400 then text(1280,470,string.format("%+.0f",delta),30,magenta,TEXT_ALIGN_RIGHT) end
    end
    if act[2] and act[2].kind==1 then
        local nm=get(state,5)
        if get(state,11)~=1 then local _,d=bearingRange(own,act[2]);nm=d*3440.065 end
        local gs=get(speed)*1.943844
        local eta="----.-z"
        if gs>30 then
            local minutes=math.floor((get(utc)/60+nm/gs*60)*10+.5)%14400
            eta=string.format("%02d%02d.%dz",math.floor(minutes/600),math.floor(minutes%600/10),minutes%10)
        end
        text(1313,1298,act[2].id,44,magenta,TEXT_ALIGN_RIGHT)
        text(1313,1248,eta,38,white,TEXT_ALIGN_RIGHT)
        text(1313,1201,string.format(nm<100 and "%.1f NM" or "%.0f NM",nm),38,white,TEXT_ALIGN_RIGHT)
    end
end
