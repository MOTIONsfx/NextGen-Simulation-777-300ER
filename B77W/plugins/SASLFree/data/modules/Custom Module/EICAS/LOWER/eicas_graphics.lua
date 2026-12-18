--[[
*****************************************************************************************
* Script Name: eicas_graphics
* Author Name: discord/bruh4096#4512(Tim G.)
* Script Description: Code for lower eicas graphics.
*****************************************************************************************
--]]

addSearchPath(moduleDirectory .. "/Custom Module/")
addSearchPath(moduleDirectory .. "/Custom Module/EICAS/LOWER/graphics")

include("misc_tools.lua")

--Finding simulator and own datarefs

battery = globalPropertyiae("sim/cockpit2/electrical/battery_on", 1)

c_time = globalPropertyf("Strato/777/time/current")
brake_acc_in_use = globalPropertyi("Strato/777/gear/brake_acc_in_use")
--eicas_power_lower = globalPropertyi("Strato/777/elec/eicas_power_lower")

--Creating our own

--loading font and images for drawing on eicas

font = loadFont("BoeingFont.ttf")
valve_open = loadImage("valve_open.png")

--Generic

white = {1, 1, 1}
amber = {1, 0.741, 0.161}
green = {0, 1, 0}

-- FCOM 13.10.3-4. Both formats read the same continuously updated signals.
local eicas_mode = globalPropertyi("Strato/777/displays/eicas_mode")
local pressure = globalPropertyia("Strato/777/hydraulics/press")
local readout = globalPropertyia("Strato/777/hydraulics/display_pressure")
local quantity = globalPropertyfa("Strato/777/hydraulics/qty")
local quantityStatus = globalPropertyia("Strato/777/hydraulics/qty_status")
local primary = globalPropertyia("Strato/777/hydraulics/pump/primary/indication")
local demand = globalPropertyia("Strato/777/hydraulics/pump/demand/indication")
local primaryHot = globalPropertyfa("Strato/777/hydraulics/pump/primary/ovht")
local demandHot = globalPropertyfa("Strato/777/hydraulics/pump/demand/ovht")
local suffix = {"LO", "RF", "OF"}
local statX = {420, 745, 1070}
local hydX = {156, 682, 1208}

local function drawHydraulicValues(stat)
    for i = 1, 3 do
        local x = stat and statX[i] or hydX[i]
        local y = stat and 927 or 263
        local flag = get(quantityStatus, i)
        local q = math.max(0, math.min(1.20, get(quantity, i)))
        local color = flag == 1 and amber or white
        local psi = get(pressure, i)
        local pColor = psi < 1200 and amber or white
        local label = suffix[flag]
        local size = stat and 49 or 44
        if label and not stat then
            -- Keep the complete readout inside the reservoir.
            sasl.gl.drawRectangle(x - 102, 242, 204, 66, {0, 0, 0})
        end
        local qx = label and not stat and x - 30 or x
        drawText(font, qx, y, string.format("%.2f", Round(q, 2)), size, false, false, TEXT_ALIGN_CENTER, color)
        if label then
            drawText(font, x + (stat and 72 or 32), y, label, size - 4, false, false, TEXT_ALIGN_LEFT, color)
        end
        local value=get(readout,i)
        if value>=0 then
            drawText(font,x,stat and 858 or 147,tostring(round(value/10)*10),size,false,false,TEXT_ALIGN_CENTER,pColor)
        end
    end
end

-- AMM 31-61-00-076. Coordinates below are in the original 1000 px
-- HYD_background artwork, with its origin at top left. 777.acf centers
-- the 1.35 scale image at (3412,675), relative to SASL's (2730,0).
local function X(x) return 7 + x * 1.35 end
local function Y(y) return 1350 - y * 1.35 end
local function flow(x1, y1, x2, y2)
    sasl.gl.drawWideLine(X(x1), Y(y1), X(x2), Y(y2), 15, green)
end

local function arrow(x)
    flow(x, 282, x, 202)
    sasl.gl.drawTriangle(X(x), Y(182), X(x - 18), Y(208), X(x + 18), Y(208), green)
end

local base="Strato/777/hydraulics/"
local valve=globalPropertyia(base.."valve/indication")
local closed=globalPropertyia(base.."valve/closed")
local priFlow=globalPropertyia(base.."pump/primary/flow")
local demFlow=globalPropertyia(base.."pump/demand/flow")
local ratInd=globalPropertyi(base.."rat/indication")
local ratFlow=globalPropertyi(base.."rat/flow")
local dim={0.55,0.55,0.55}
local dark={0.024,0.035,0.055}

-- 31-61-00-076. White empty rings indicate invalid feedback. Valve
-- position determines connectivity independently of feedback validity.
local function drawValve(i,cx,cy)
    local x,y=X(cx),Y(cy)
    local state=get(valve,i)
    if state==0 then
        if i<=2 then sasl.gl.drawTexture(valve_open,x-34,y-34,68,68,green)
        else sasl.gl.drawRotatedTexture(valve_open,90,x-34,y-34,68,68,green) end
        return
    end
    local color=state==-1 and amber or (state==2 and dim or white)
    sasl.gl.drawRectangle(x-34,y-34,68,68,dark)
    local px,py=x+31,y
    for j=1,32 do
        local a=j*math.pi/16
        local u,v=x+31*math.cos(a),y+31*math.sin(a)
        sasl.gl.drawWideLine(px,py,u,v,5,color)
        px,py=u,v
    end
    if state==-1 then
        sasl.gl.drawWideLine(x-21,y-21,x+21,y+21,5,color)
        sasl.gl.drawWideLine(x-21,y+21,x+21,y-21,5,color)
    elseif state==1 then
        if i==3 then
            sasl.gl.drawTriangle(x-29,y-10,x-29,y+10,x+29,y,white)
        else
            sasl.gl.drawWideLine(x-30,y,x+30,y,5,white)
        end
    end
end

local function pump(x,top,state,hot,labelX,labelY)
    if state==1 then
        DrawRect(X(x-27),Y(top),73,96,7,green,false)
    elseif state==-1 then
        DrawCrossedRect(X(x-27),Y(top),73,96,7,amber)
    elseif state==2 then
        DrawRect(X(x-27),Y(top),73,96,7,dim,false)
    end
    if hot==1 then
        drawText(font,X(labelX),Y(labelY),"OVHT",36,false,false,TEXT_ALIGN_CENTER,amber)
    end
end

local function side(i,eng,electric,out)
    local pri,dem=get(priFlow,i),get(demFlow,i)
    if pri==1 then
        flow(eng,745,eng,281)
        flow(eng,281,out,281)
    end
    if dem==1 then
        flow(electric,745,electric,281)
        flow(electric,281,out,281)
    end
    if pri==1 or dem==1 then arrow(out) end
    pump(eng,370,get(primary,i),get(primaryHot,i),out,396)
    pump(electric,580,get(demand,i),get(demandHot,i),out-(i==1 and 10 or -10),641)
end

local function drawHydraulicSynoptic()
    side(1,50,170,110)
    side(4,949,829,889)
    local p1,p2=get(priFlow,2)==1,get(priFlow,3)==1
    local d1,d2=get(demFlow,2)==1,get(demFlow,3)==1
    local turbine=get(ratFlow)==1
    local split=get(closed,3)==1
    local main=p2 or d1 or d2 or (p1 and not split)
    local reserve=p1 or (main and not split)
    if p1 then
        flow(440,745,440,712)
        flow(440,712,331,712)
        flow(331,712,331,281)
    end
    if p2 or d1 or d2 or turbine then flow(560,745,560,671) end
    local function feed(x)
        flow(560,671,x,671)
        flow(x,671,x,281)
    end
    if p2 then feed(630) end
    if d1 then feed(440) end
    if d2 then feed(515) end
    if turbine then feed(710) end
    if reserve then
        local nlg=get(closed,4)==0
        flow(nlg and 220 or 272,281,383,281)
        if nlg then arrow(220) end
        flow(331,281,331,220)
        flow(331,220,425,220)
        flow(425,220,425,202)
        sasl.gl.drawTriangle(X(425),Y(182),X(407),Y(208),X(443),Y(208),green)
    end
    if main then
        flow(383,281,710,281)
        arrow(560)
        sasl.gl.drawTriangle(X(654),Y(263),X(680),Y(281),X(654),Y(299),green)
    end
    if main or turbine then arrow(710) end
    pump(331,330,get(primary,2),get(primaryHot,2),397,356)
    pump(630,330,get(primary,3),get(primaryHot,3),563,356)
    pump(440,550,get(demand,2),get(demandHot,2),376,610)
    pump(515,550,get(demand,3),get(demandHot,3),578,610)
    pump(710,460,get(ratInd),0)
    drawValve(1,50,694)
    drawValve(2,949,694)
    drawValve(3,383,281)
    drawValve(4,272,281)
end

local stow=globalPropertyi(base.."rat/stow")
local statusPri=globalPropertyia(base.."pump/primary/status")
local statusDem=globalPropertyia(base.."pump/demand/status")
local reservoirLow=globalPropertyia(base.."reservoir_low")
-- AMM 30-81-00. Individual detector faults are status items.
local detectorFault=globalPropertyfa("Strato/777/air/ice/detector_bad")
local function systemStatusMessages()
    local x,y=160,320
    local function status(text)
        drawText(font,x,y,text,40,false,false,TEXT_ALIGN_LEFT,white)
        y=y-(get(detectorFault,1)==1 and get(detectorFault,2)==1 and 40 or 46)
        if y<40 then x,y=730,320 end
    end
    if get(valve,3)==-1 or get(valve,4)==-1 then status("HYD ISLN VALVE") end
    if get(stow)~=0 then status("RAT DEPLOY INOP") end
    for i,name in ipairs({"L","C1","C2","R"}) do
        if get(statusPri,i)==1 then status("HYD PUMP PRI "..name) end
        if get(statusDem,i)==1 then status("HYD PUMP DEM "..name) end
    end
    for i,name in ipairs({"L","C","R"}) do
        if get(reservoirLow,i)==1 then status("HYD RSVR PRESS "..name) end
    end
    for j,side in ipairs({"L","R"}) do
        if get(detectorFault,j)==1 then status("ICE DETECTOR "..side) end
    end
end
--Gear

brake_pos = {216, 805, 460, 890, 1134}

door_s_pos = {568, 920, 230, 205, 903, 205}

local pressureFlags=globalPropertyia("Strato/777/gear/tire_alert")
local nosePressure=globalPropertyfa("Strato/777/gear/nose_psi")
local skidFail=globalPropertyi("Strato/777/failures/gear/normal_antiskid")
local sourceBrake=globalPropertyi("Strato/777/gear/shuttle_valve")
function DrawBrakes()   
	local max_temp_L = globalPropertyf("Strato/777/gear/truck_L_max")
	local max_temp_R = globalPropertyf("Strato/777/gear/truck_R_max")
	--Drawing PSI of front tires
	drawText(font, 615, 1130, round(get(nosePressure,1)), 38, false, false, TEXT_ALIGN_CENTER, get(pressureFlags,13)==1 and amber or white)
	drawText(font, 750, 1130, round(get(nosePressure,2)), 38, false, false, TEXT_ALIGN_CENTER, get(pressureFlags,14)==1 and amber or white)
	for i=1,3 do
		--brake temperature colors
		local temp_color_L = white
		local temp_color_R = white
		--tire psi colors
		local psi_color_L = white
		local psi_color_LL = white
		local psi_color_R = white
		local psi_color_RR = white 
		--Brake temperatures
		local truck_t_L = globalPropertyfae("Strato/777/gear/truck_L_temp", i)
		local truck_t_R = globalPropertyfae("Strato/777/gear/truck_R_temp", i)
		--Tire pressure
		local psi_L = globalPropertyfae("Strato/777/gear/truck_L_psi", i)
		local psi_LL = globalPropertyfae("Strato/777/gear/truck_L_psi", i + 3)
		local psi_R = globalPropertyfae("Strato/777/gear/truck_R_psi", i)
		local psi_RR = globalPropertyfae("Strato/777/gear/truck_R_psi", i + 3)
		local output_L = Round(get(truck_t_L) * 0.0101 - 0.5051, 1)
		--Modifying output temperature
		if output_L >= 5 then
			temp_color_L = amber
		end
		if output_L < 0 then
			output_L = 0
		elseif output_L > 9.9 then
			output_L = 9.9
		end
		local draw_temp_L = output_L
		local output_R = Round(get(truck_t_R) * 0.0101 - 0.5051, 1)
		if output_R >= 5 then
			temp_color_R = amber
		end
		if output_R < 0 then
			output_R = 0
		elseif output_R > 9.9 then
			output_R = 9.9
		end
		local draw_temp_R = output_R
		if output_L % 1 == 0 then
			draw_temp_L = tostring(output_L) .. ".0"
		end
		if output_R % 1 == 0 then
			draw_temp_R = tostring(output_R) .. ".0"
		end
		--Configuring psi that we'll draw
		if get(pressureFlags,i+0)==1 then
			psi_color_L = amber
		end
		if get(pressureFlags,i+3)==1 then
			psi_color_LL = amber
		end
		if get(pressureFlags,i+6)==1 then
			psi_color_R = amber
		end
		if get(pressureFlags,i+9)==1 then
			psi_color_RR = amber
		end
		--Draw tire PSI
		drawText(font, brake_pos[1] + 61, brake_pos[2] + 22 - 196 * (i - 1), round(get(psi_L)), 38, false, false, TEXT_ALIGN_CENTER, psi_color_L)
		drawText(font, brake_pos[3] - 45, brake_pos[2] + 22 - 196 * (i - 1), round(get(psi_LL)), 38, false, false, TEXT_ALIGN_CENTER, psi_color_LL)
		drawText(font, brake_pos[4] + 61, brake_pos[2] + 22 - 196 * (i - 1), round(get(psi_R)), 38, false, false, TEXT_ALIGN_CENTER, psi_color_R)
		drawText(font, brake_pos[5] - 45, brake_pos[2] + 22 - 196 * (i - 1), round(get(psi_RR)), 38, false, false, TEXT_ALIGN_CENTER, psi_color_RR)
		--Draw brake temperatures
		drawText(font, brake_pos[1] - 13, brake_pos[2] - 196 * (i - 1), draw_temp_L, 38, false, false, TEXT_ALIGN_RIGHT, temp_color_L)
		drawText(font, brake_pos[3] + 89, brake_pos[2] - 196 * (i - 1), draw_temp_L, 38, false, false, TEXT_ALIGN_RIGHT, temp_color_L)
		drawText(font, brake_pos[4] - 13, brake_pos[2] - 196 * (i - 1), draw_temp_R, 38, false, false, TEXT_ALIGN_RIGHT, temp_color_R)
		drawText(font, brake_pos[5] + 89, brake_pos[2] - 196 * (i - 1), draw_temp_R, 38, false, false, TEXT_ALIGN_RIGHT, temp_color_R)
		if (i==3 and get(brake_acc_in_use)==1) or (get(sourceBrake)==3 and get(skidFail)==1) then
			drawText(font, brake_pos[1] - 13, brake_pos[2] - 196 * (i - 1) + 46, "ASKID", 38, false, false, TEXT_ALIGN_RIGHT, amber)
			drawText(font, brake_pos[3] + 124, brake_pos[2] - 196 * (i - 1) + 46, "ASKID", 38, false, false, TEXT_ALIGN_RIGHT, amber)
			drawText(font, brake_pos[4] - 13, brake_pos[2] - 196 * (i - 1) + 46, "ASKID", 38, false, false, TEXT_ALIGN_RIGHT, amber)
			drawText(font, brake_pos[5] + 124, brake_pos[2] - 196 * (i - 1) + 46, "ASKID", 38, false, false, TEXT_ALIGN_RIGHT, amber)
		end
		if output_L < 5 and get(truck_t_L) ~= get(max_temp_L) or output_L < 3 then
			DrawRect(brake_pos[1], brake_pos[2] - 196 * (i - 1), 15, 77, 3, white, true)
			DrawRect(brake_pos[3], brake_pos[2] - 196 * (i - 1), 15, 77, 3, white, true)
		elseif output_L < 5 and get(truck_t_L) == get(max_temp_L) and output_L > 2.9 then
			sasl.gl.drawRectangle(brake_pos[1], brake_pos[2] - 196 * (i - 1), 15, 77, white)
			sasl.gl.drawRectangle(brake_pos[3], brake_pos[2] - 196 * (i - 1), 15, 77, white)
		else
			sasl.gl.drawRectangle(brake_pos[1], brake_pos[2] - 196 * (i - 1), 15, 77, amber)
			sasl.gl.drawRectangle(brake_pos[3], brake_pos[2] - 196 * (i - 1), 15, 77, amber)
		end
		if output_R < 5 and get(truck_t_R) ~= get(max_temp_R) or output_R < 3 then
			DrawRect(brake_pos[4], brake_pos[2] - 196 * (i - 1), 15, 77, 3, white, true)
			DrawRect(brake_pos[5], brake_pos[2] - 196 * (i - 1), 15, 77, 3, white, true)
		elseif output_R < 5 and get(truck_t_R) == get(max_temp_R) and output_R > 2.9 then
			sasl.gl.drawRectangle(brake_pos[4], brake_pos[2] - 196 * (i - 1), 15, 77, white)
			sasl.gl.drawRectangle(brake_pos[5], brake_pos[2] - 196 * (i - 1), 15, 77, white)
		else                                                 
			sasl.gl.drawRectangle(brake_pos[4], brake_pos[2] - 196 * (i - 1), 15, 77, amber)
			sasl.gl.drawRectangle(brake_pos[5], brake_pos[2] - 196 * (i - 1), 15, 77, amber)
		end
	end
end

function DrawDoorStatus()
	for i=1,6,2 do
		DrawRect(door_s_pos[i], door_s_pos[i+1], 230, 80, 4, white, true)
		local door_pos = globalPropertyfae("Strato/777/gear/doors", 1 + (i + 1) / 2)
		if get(door_pos) == 0 then
			drawText(font, door_s_pos[i] + 115, door_s_pos[i+1] + 20, "CLOSED", 60, false, false, TEXT_ALIGN_CENTER, white)
		else
			Stripify(door_s_pos[i], door_s_pos[i+1], 230, 80, 11, 4, white)
		end
	end
end

-- FCOM 6.10.11, AMM 31-61-00-077. Read the same solved paths as the
-- consumers. Draw inactive wiring first, then the closed branches.
local eroot="Strato/777/electrical/"
local function ea(k) return globalPropertyfa(eroot..k) end
local function es(k) return globalPropertyf(eroot..k) end
local function cockpit(k) return globalPropertyf("Strato/777/cockpit/elec/"..k) end
local ready,mainDC=es("ready"),ea("main_dc")
local src,tie,idg,drive,backup=ea("main_source"),ea("tie"),ea("idg"),ea("drive"),ea("backup")
local available,utility,invalid,oil=ea("available"),ea("utility"),ea("invalid_bus"),ea("drive_low")
local converter,loadShed=es("backup_converter"),cockpit("load_shed")
local bVolts,bAmps=ea("battery_volts"),globalPropertyfa("Strato/777/cockpit/elec/battery_amps_indicated")
local tbb={cockpit("left_TBB"),cockpit("right_TBB")}
local buses={cockpit("left_main_bus_volts"),cockpit("right_main_bus_volts"),
             cockpit("left_xfr_bus_volts"),cockpit("right_xfr_bus_volts")}
local cyan={0.27,0.84,1}
local glass={.025,.038,.065}
local function drawElectrical()
    local function text(x,y,s,color,size)
        drawText(font,x,y,s,size or 36,false,false,TEXT_ALIGN_CENTER,color or cyan)
    end
    local function line(x,y,u,v,c,w)
        sasl.gl.drawWideLine(x,y,u,v,w or 4,c or white)
    end
    local function path(on,...)
        local a={...}
        for j=1,#a-3,2 do
            line(a[j],a[j+1],a[j+2],a[j+3],on and green or white,on and 10 or 3)
        end
    end
    local function box(x,y,w,h,state)
        local a,b=x-w/2,y-h/2
        local color=state<0 and amber or (state==1 and green or white)
        local weight=state==1 and 9 or 4
        line(a,b,a+w,b,color,weight)
        line(a+w,b,a+w,b+h,color,weight)
        line(a,b+h,a+w,b+h,color,weight)
        line(a,b,a,b+h,color,weight)
        if state<0 then
            line(a,b,a+w,b+h,amber,5)
            line(a,b+h,a+w,b,amber,5)
        end
    end
    local function arc(x,y,r,start,span,col,width)
        local px,py=x+r*math.cos(start),y+r*math.sin(start)
        for k=1,16 do
            local a=start+span*k/16
            local nx,ny=x+r*math.cos(a),y+r*math.sin(a)
            line(px,py,nx,ny,col,width)
            px,py=nx,ny
        end
    end
    local function bus(i,x,y,label)
        local color=get(invalid,i)==1 and white or (get(buses[i])>0 and green or amber)
        local weight=color==green and 9 or 4
        for _,s in ipairs({-1,1}) do
            line(x-82,y+s*32,x+82,y+s*32,color,weight)
            arc(x+s*82,y,32,-s*math.pi/2,s*math.pi,color,weight)
        end
        text(x,y-13,label,color,40)
    end
    local function contact(x,state)
        local col=state==1 and green or (state<0 and amber or white)
        for _,s in ipairs({-1,1}) do
            arc(x+s*28,1155,12,0,2*math.pi,col,4)
            if state==1 then line(x+s*28,1144,x+s*28,1166,green,19) end
        end
        if state==1 then line(x-28,1155,x+28,1155,green,10)
        else
            line(x-45,1187,x+45,1187,col)
            line(x,1187,x,1140,col)
            if state<0 then text(x,1204,"ISLN",amber) end
        end
    end
    local a,b=get(src,1),get(src,2)
    local apu=a==3 or b==3
    path(apu,665,1155,665,1286)
    box(665,1240,85,96,get(available,1))
    text(783,1243,"APU")
    text(783,1203,"GEN")
    path(a==5 or b==5,532,1028,665,1028,665,1155)
    path(a==4 or b==4,889,1028,1165,1028,1165,881)
    box(486,1028,92,76,get(available,3))
    box(843,1028,92,76,get(available,2))
    text(486,941,"SEC") text(486,902,"EXT PWR")
    text(843,941,"PRI") text(843,902,"EXT PWR")
    local backupL=get(buses[3])>0 and get(tbb[1])==0
    local backupR=get(buses[4])>0 and get(tbb[2])==0
    local conv=get(converter)
    path(false,485,466,485,504,844,504,844,466)
    path(false,544,504,544,588)
    path(false,785,504,785,588)
    if conv>0 then
        local x=conv==1 and 485 or 844
        if backupL then path(true,x,466,x,504,544,504,544,588) end
        if backupR then path(true,x,466,x,504,785,504,785,588) end
    end
    for i,side in ipairs({"L","R"}) do
        local s=i==1 and 1 or -1
        local mx,tx,ix=i==1 and 170 or 1165,i==1 and 485 or 844,i==1 and 112 or 1223
        local x=mx+s*117
        local connected=get(tie,i)==1
        path(connected,mx,881,mx,1155,x-s*40,1155)
        path(connected,x+s*40,1155,665,1155)
        contact(x,get(tie,i))
        text(x,1090,side.." BUS TIE")
        path(get(tbb[i])==1,mx+s*114,849,tx,849,tx,652)
        path(get(utility,i)>0,mx-s*34,817,mx-s*34,765,mx+s*12,765)
        text(mx+s*95,751,side.." UTIL",get(utility,i)>0 and green or white)
        path(get(idg,i)==1,ix,817,ix,450)
        box(ix,504,83,108,get(idg,i))
        text(ix+s*118,515,side.." GEN") text(ix+s*118,470,"CTRL")
        box(ix,382,94,94,get(drive,i))
        if get(oil,i)==1 then text(ix+s*124,370,"DRIVE",amber) end
        text(ix+s*30,283,side.." DRIVE")
        bus(i,mx,849,side.." MAIN")
        bus(i+2,tx,620,side.." XFR")
        box(tx,414,89,104,get(backup,i))
        text(tx,306,side)
        local bx=i==1 and 245 or 1093
        text(bx,170,i==1 and "MAIN BAT" or "APU BAT")
        local amps=get(bAmps,i)
        text(bx-95,114,"VOLTS") text(bx,114,tostring(round(get(bVolts,i))),white,40)
        text(bx-95,65,"AMPS") text(bx,65,tostring(math.abs(amps)),white,40)
        if amps~=0 then text(bx+132,65,amps>0 and "CHG" or "DISCH",white) end
    end
    text(665,415,"BACKUP") text(665,372,"GEN")
    if get(loadShed)==1 then text(245,685,"LOAD SHED",white,38) end
end

-- FCOM 12.10.11, 12.10.17-19 and 12.20.19, 300ER passenger layout.
-- Upper and lower displays consume the same measured states. Fuel mass in kg.
local function fuelPageRefs()
    local f={}
    for _,name in ipairs({"quantity","invalid_qty","invalid_temp","valve_state","indication","source",
        "suction","low_main","nozzle_rate","dump_rate"}) do f[name]=globalPropertyfa("Strato/777/fuel/"..name) end
    for _,name in ipairs({"armed","manual","remain","minutes","apu_source","invalid_freeze","pointer",
        "balanced","in_center","low_center","imbalance"}) do f[name]=globalPropertyf("Strato/777/fuel/"..name) end
    f.temp=globalPropertyf("Strato/777/cockpit/fuel/temp")
    f.min=globalPropertyf("Strato/777/cockpit/fuel/min_temp")
    f.units=globalPropertyf("Strato/777/lbs_kgs")
    return f
end
local fuel=fuelPageRefs()
local function drawFuel()
    local f=fuel
    local black,gray,tank={.005,.01,.02},{.48,.5,.52},{.18,.205,.225}
    local units=get(f.units)==1
    local k=units and .00220462262185 or .001
    local function text(x,y,t,c,s,align)
        drawText(font,x,y,t,s or 36,false,false,align or TEXT_ALIGN_CENTER,c or cyan)
    end
    local function rect(x,y,w,h,c) sasl.gl.drawRectangle(x-w/2,y-h/2,w,h,c) end
    local function line(x,y,u,v,c,w) sasl.gl.drawWideLine(x,y,u,v,w or 3,c or white) end
    local function path(c,...)
        local a={...}
        for j=1,#a-3,2 do line(a[j],a[j+1],a[j+2],a[j+3],c,c==white and 3 or 10) end
    end
    local function box(x,y,w,h,c,weight)
        local l,r,b,t=x-w/2,x+w/2,y-h/2,y+h/2
        line(l,b,r,b,c,weight) line(l,t,r,t,c,weight)
        line(l,b,l,t,c,weight) line(r,b,r,t,c,weight)
    end
    local function cross(x,y,w,h)
        line(x-w,y-h,x+w,y+h,amber,5)
        line(x-w,y+h,x+w,y-h,amber,5)
    end
    local function pump(i,x,y,vertical,active)
        local state=get(f.indication,i+1)
        local c=state==3 and gray or state<0 and amber or state==1 and green or white
        rect(x,y,94,74,black)
        box(x,y,94,74,c,state==1 and 9 or 4)
        if state<0 then cross(x,y,46,36)
        elseif state==1 and active then
            if vertical then line(x,y-37,x,y+37,green,10) else line(x-47,y,x+47,y,green,10) end
        end
    end
    local function valve(x,y,angle,state,flow)
        local c=state==3 and gray or state<0 and amber or state==0 and white or green
        local cr,sr=math.cos(angle),math.sin(angle)
        local function bar(dx,dy,ex,ey,width,col)
            line(x+cr*dx-sr*dy,y+sr*dx+cr*dy,x+cr*ex-sr*ey,y+sr*ex+cr*ey,col or c,width)
        end
        for j=0,23 do
            local a,b=j*math.pi/12,(j+1)*math.pi/12
            line(x+31*math.cos(a),y+31*math.sin(a),x+31*math.cos(b),y+31*math.sin(b),c,4)
        end
        if state==0 or state==-1 then
            bar(-5,-30,-5,30,4) bar(5,-30,5,30,4)
        elseif state~=3 then
            bar(-31,0,31,0,state==2 and 4 or 10,state==1 and flow or c)
        end
        if state<0 then cross(x,y,22,22) end
    end
    local function qty(i,x,y,alert)
        rect(x,y,160,69,black)
        if get(f.invalid_qty,i)==0 then text(x,y-19,string.format("%.1f",get(f.quantity,i)*k),alert and amber or white,48) end
    end
    local function press(b) return b and green or white end
    local function good(i) return get(f.indication,i+1)==1 end
    local function opened(i)
        local s=get(f.valve_state,i+1)
        return s==1 or s==-2
    end
    local jet=get(f.armed)==1 or get(f.valve_state,3)~=0 or get(f.valve_state,4)~=0
    local vertical=math.pi/2
    local crossPressure=false
    local discharge=get(f.nozzle_rate,1)+get(f.nozzle_rate,2)>0
    local pointer=get(f.pointer)
    rect(682,468,422,260,tank)
    text(682,293,"CENTER")
    qty(2,682,397,get(f.in_center)==1 or get(f.low_center)==1)
    for i=0,1 do
        local side=1-2*i
        local function x(p) return i==0 and p or 1364-p end
        local s=i+1
        local fwd,aft=i==0 and 0 or 5,i==0 and 1 or 4
        local source=get(f.source,s)
        local powered=get(f.suction,s)==0 and source>0
        local feed=get(f.suction,s)==1 and amber or press(powered)
        local ctr=source==2 and good(2+i)
        local mainFeed=source==1+2*i
        local wing=mainFeed and (good(fwd) or good(aft))
        if powered then crossPressure=true end
        rect(x(208),764,320,382,tank)
        text(x(208),974,i==0 and "L MAIN" or "R MAIN")
        text(x(111),892,"FWD")
        text(x(111),604,"AFT")
        text(x(604),558,i==0 and "L" or "R")
        path(press(ctr),x(604),510,x(414),510,x(414),688)
        path(feed,x(414),688,x(414),1050)
        local spar=get(f.valve_state,7+i)
        local engineColor=opened(6+i) and feed or white
        path(engineColor,x(414),1112,x(414),1176)
        path(engineColor,x(414),1238,x(414),1288)
        path(white,x(375),1288,x(453),1288,x(467),1240,x(450),1162,x(378),1162,x(361),1240,x(375),1288)
        valve(x(414),1081,vertical,spar,feed)
        valve(x(414),1207,vertical,spar,engineColor)
        if get(f.suction,s)==1 then path(amber,x(359),765,x(414),765) end
        for j,p in ipairs({fwd,aft}) do
            local y=j==1 and 839 or 688
            path(press(wing and good(p)),x(111),y,x(414),y)
            pump(p,x(111),y,false,wing)
        end
        if jet then
            local a=x(260)
            local flowing=get(f.dump_rate,2*i+1)>0
            path(press(flowing),a,615,a,234)
            pump(7+i,a,615,true,flowing)
            local route=x(521)
            local pumping=get(f.dump_rate,2)>0 and good(2+i) and opened(4+i)
            path(press(pumping),route,510,route,426)
            path(press(pumping),route,364,route,234)
            valve(route,395,vertical,get(f.valve_state,5+i),green)
            local yes=get(f.nozzle_rate,s)>0
            path(press(yes),a,234,x(163),234,x(137),208)
            valve(x(115),186,side*math.pi/4,get(f.valve_state,3+i),green)
            path(press(yes),x(93),164,x(63),134)
            if yes then sasl.gl.drawTriangle(x(54),125,x(88),134,x(63),159,green) end
            text(x(238),166,i==0 and "L NOZZLE" or "R NOZZLE",cyan,31)
        end
        pump(i+2,x(604),510,false,ctr or get(f.dump_rate,2)>0)
        qty(i*2+1,x(260),764,get(f.low_main,s)==1)
        if pointer==-side then
            sasl.gl.drawTriangle(x(347),764,x(367),780,x(367),748,get(f.imbalance)==1 and amber or white)
        end
    end
    if jet then path(press(discharge),260,234,1104,234) end
    -- Parallel forward and aft crossfeed paths.
    local shared=press(crossPressure and (opened(0) or opened(1)))
    path(shared,414,764,558,764)
    path(shared,806,764,950,764)
    for i=0,1 do
        local y=i==0 and 835 or 693
        local c=press(opened(i) and crossPressure)
        path(c,558,764,558,y,651,y)
        path(c,713,y,806,y,806,764)
        valve(682,y,0,get(f.valve_state,1+i),green)
    end
    text(682,748,"CROSSFEED",cyan,34)
    if get(f.balanced)==1 then text(682,897,"FUEL BALANCED",white,35) end
    local apu=get(f.apu_source)>0
    local dc=good(6)
    path(press(apu and not dc or dc and opened(9)),275,1028,414,1028)
    path(press(dc),275,970,275,1028)
    path(press(apu),275,1028,167,1028,167,1176)
    pump(6,275,972,true,dc)
    text(194,977,"DC",cyan,32)
    box(167,1200,96,48,white,3)
    text(167,1185,"APU",cyan,35)
    box(682,1143,324,93,white,3)
    text(586,1150,"TOTAL",cyan,32) text(586,1112,"FUEL",cyan,32)
    if get(f.invalid_qty,1)+get(f.invalid_qty,2)+get(f.invalid_qty,3)==0 then
        text(740,1121,string.format("%.1f",(get(f.quantity,1)+get(f.quantity,2)+get(f.quantity,3))*k),white,53)
    end
    text(682,1031,units and "LBS X 1000" or "KGS X 1000",cyan,34)
    text(66,77,"MIN FUEL TEMP",cyan,34,TEXT_ALIGN_LEFT)
    text(66,30,"FUEL TEMP",cyan,34,TEXT_ALIGN_LEFT)
    if get(f.invalid_freeze)==0 then text(447,77,string.format("%+.0f C",get(f.min)),white,36) end
    if get(f.invalid_temp,1)==0 then
        local t=get(f.temp)
        text(447,30,string.format("%+.0f C",t),(t>=55 or (get(f.invalid_freeze)==0 and t<=get(f.min))) and amber or white,36)
    end
    if get(f.armed)==1 then
        text(842,77,"TO REMAIN",cyan,34,TEXT_ALIGN_LEFT)
        text(1138,77,string.format("%.1f",get(f.remain)*k),white,39)
        text(1252,77,get(f.manual)==1 and "MAN" or "MLW",white,36)
        if get(f.minutes)>=0 then
            text(842,30,"JETT TIME",cyan,34,TEXT_ALIGN_LEFT)
            text(1138,30,string.format("%d",get(f.minutes)),white,39)
            text(1252,30,"MIN",white,36)
        end
    end
end

include("EICAS/LOWER/air_synoptic.lua")

local drawSelected
do
include("ND/panel_map.lua")
    local router=globalPropertyfa("Strato/777/controls/display_route")
    local power=globalPropertyfa("sim/cockpit2/electrical/bus_volts")

    drawSelected=function()
        local selection=get(router,2)
        if selection~=1 and selection~=2 then return false end
        if get(power,1)<18 and get(power,2)<18 then return true end
        if selection==1 then DrawCommPage(1)
        else
            sasl.gl.drawRectangle(0,0,1365,1365,{0,0,0,1})
            DrawPanelMap(get(power,1)>=18 and 1 or 2,true)
        end
        return true
    end
end
function draw()
    -- 31-61-00-006. Standby DC does not supply the lower center DU.
    if get(ready)==1 and get(mainDC,1)<18 then
        sasl.gl.drawRectangle(0,0,1365,1365,{0,0,0})
        return
    end
    if get(eicas_mode)==0 and drawSelected() then return end
    if get(eicas_mode)==1 then
        DrawAirSynoptic()
    elseif get(eicas_mode)==6 then
        drawFuel()
    elseif get(eicas_mode)==3 then
        drawElectrical()
    elseif get(eicas_mode) == 8 then
        drawHydraulicSynoptic()
        drawHydraulicValues(false)
    elseif get(eicas_mode) == 9 then
        drawHydraulicValues(true)
        systemStatusMessages()
	elseif get(eicas_mode) == 7 then --Updating gear synoptic page
		DrawBrakes()
		DrawDoorStatus()
	end
end