-- FCOM 4.10.16-17. Shared modes, separate PFD power and dimming.
include("constants.lua")
defineProperty("rheostat",1)
defineProperty("station",1)
local r={}
for _,k in ipairs({"loc","gs","frequency","course","no_land","land_box"})do
    r[k]=globalPropertyf("Strato/777/afds/"..k)
end
r.strike=globalPropertyfa("Strato/777/afds/strike")
r.box=globalPropertyfa("Strato/777/afds/box")
local land={}
for _,k in ipairs({"phase","status","flare_box","roll_box"})do
    land[k]=globalPropertyf("Strato/777/afds/land/"..k)
end
local roll=globalPropertyi("Strato/777/afds/fma/active_roll_mode")
local pitch=globalPropertyi("Strato/777/afds/fma/active_vert_mode")
local ap=globalPropertyi("Strato/777/afds/engaged")
local fd={globalPropertyi("Strato/777/mcp/flt_dir_pilot"),globalPropertyi("Strato/777/mcp/flt_dir_copilot")}
local volts=globalPropertyfa("sim/cockpit2/electrical/bus_volts")
local bright=globalPropertyfa("sim/cockpit2/switches/instrument_brightness_ratio")
local receivers={}
for j,seat in ipairs({"pilot","copilot"}) do
    local p="sim/cockpit2/radios/indicators/nav"..j.."_"
    receivers[j]={
        manual=globalPropertyf("Strato/777/afds/manual_"..(j==1 and "l" or "r")),
        dme=globalPropertyf(p.."dme_distance_nm"),range=globalPropertyi(p.."has_dme"),
        loc=globalPropertyi(p.."display_horizontal"),gs=globalPropertyi(p.."display_vertical"),
        x=globalPropertyf(p.."hdef_dots_"..seat),y=globalPropertyf(p.."vdef_dots_"..seat)
    }
end
local font=loadFont("BoeingFont.ttf")
local ln=globalPropertyf("Strato/777/afds/lnav/state")
local lnBox=globalPropertyf("Strato/777/afds/lnav/box")
local lateral={"HDG HOLD","HDG SEL","TRK HOLD","TRK SEL","LOC","ROLLOUT",[7]="LNAV"}
local vertical={"V/S","FPA","ALT","FLCH SPD","FLCH SPD","G/S","FLARE","VNAV SPD","VNAV PTH","VNAV ALT"}
local vnState=globalPropertyf("Strato/777/afds/vnav/state")
local vnBox=globalPropertyf("Strato/777/afds/vnav/box")

function draw()
    local side=get(station)
    local light=math.min(1,get(bright,get(rheostat)))
    if get(volts,side)<=0 or light<=0 then return end
    local green,white,amber={0,light,0,1},{light,light,light,1},{light,.67*light,0,1}
    local function text(x,y,label,size,color,align)
        drawText(font,x,y+1078,label,size,false,false,align or TEXT_ALIGN_CENTER,color)
    end
    local raw=sasl.gl.drawWideLine
    local function line(x,y,a,b,w,c)raw(x,y+1078,a,b+1078,w,c)end
    local function box(x,y,w,c)
        line(x-w,y-10,x+w,y-10,2,c)
        line(x+w,y-10,x+w,y+31,2,c)
        line(x+w,y+31,x-w,y+31,2,c)
        line(x-w,y+31,x-w,y-10,2,c)
    end
    local phase=get(land.phase)
    local function axis(j,x,label,armed)
        if label then
            text(x,224,label,31,green)
            if j==1 and phase>=3 then
                if get(land.roll_box)==1 then box(x,224,89,green) end
            elseif j==2 and phase>=2 then
                if get(land.flare_box)==1 then box(x,224,66,green) end
            elseif get(r.strike,j)==1 then line(x-54,235,x+54,235,4,amber)
            elseif j==2 and get(vnBox)==1 and get(pitch)>=8 then box(x,224,100,green)
            elseif get(r.box,j)==1 or (j==1 and get(lnBox)==1) then box(x,224,66,green) end
        end
        if armed then text(x,192,armed,25,white) end
    end
    if get(ap)==1 or get(fd[1])+get(fd[2])>0 then
        axis(1,377,lateral[get(roll)],get(ln)==1 and "LNAV" or (phase>0 and phase<3) and "ROLLOUT" or get(r.loc)==1 and "LOC")
        axis(2,628,vertical[get(pitch)],phase==1 and "FLARE" or get(r.gs)==1 and "G/S" or get(vnState)==1 and "VNAV")
        if get(r.no_land)>0 and get(ap)==1 then
            text(377,83,"NO AUTOLAND",32,amber)
            if get(r.land_box)==1 then box(377,83,135,amber) end
        elseif get(ap)==1 and get(land.status)>=2 then
            local dual=get(land.status)==2
            text(377,83,dual and "LAND 2" or "LAND 3",36,green)
            if dual then
                -- White triangles identify LAND 2 on each side of the legend.
                for _,side in ipairs({-1,1})do
                    for i=0,12 do
                        local x=377+side*(76+i)
                        line(x,96-i,x,96+i,2,white)
                    end
                end
            end
            if get(r.land_box)==1 then box(377,83,103,green) end
        elseif get(ap)==1 then text(377,83,"A/P",36,green)
        elseif get(fd[side])==1 then text(377,83,"FLT DIR",34,green) end
    end
    local f=get(r.frequency)
    local nav=receivers[side]
    if f>0 and get(nav.manual)==1 then
        text(38,132,string.format("%.2f/%03d",f/100,get(r.course)),27,white,TEXT_ALIGN_LEFT)
        if get(nav.range)==1 and get(nav.dme)>=0 and get(nav.dme)<999 then
            text(38,99,string.format("DME %.1f",get(nav.dme)),26,white,TEXT_ALIGN_LEFT)
        end
        -- ACF attitude centre at (604.5,696.5). Two-dot scales with
        -- independent raw receiver flags, before AFDS signal filtering.
        local magenta={light,0,light,1}
        local function scale(x,y,dx,dy,d)
            if d~=d or math.abs(d)>10 then return end
            for k=-2,2 do
                local a,b=x+100*k*dx,y+100*k*dy
                if k==0 then raw(a-21*dy,b-21*dx,a+21*dy,b+21*dx,4,white)
                else
                    for n=0,7 do
                        local t=n*math.pi/4
                        raw(a+8*math.cos(t),b+8*math.sin(t),a+8*math.cos(t+math.pi/4),b+8*math.sin(t+math.pi/4),3,white)
                    end
                end
            end
            local off=100*math.max(-2.5,math.min(2.5,d))
            local a,b=x+off*dx,y+off*dy
            local w,h=13+9*dx,13+9*dy
            raw(a-w,b,a,b+h,4,magenta)
            raw(a,b+h,a+w,b,4,magenta)
            raw(a+w,b,a,b-h,4,magenta)
            raw(a,b-h,a-w,b,4,magenta)
        end
        if get(nav.loc)==1 then scale(375.5,347.5,1,0,get(nav.x)) end
        if get(nav.gs)==1 then scale(727.5,696.5,0,1,get(nav.y)) end
    end
end
