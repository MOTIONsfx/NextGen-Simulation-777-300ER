-- 777-300ER hydraulic sources, transducers, isolation and RAT.
-- Included by hydraulics.lua. All arrays here use the SASL 1-based convention.
-- Physical output, reported values and the display fallback are separate.
HydNetwork = {}
local N = HydNetwork
local root = "Strato/777/hydraulics/"
local function int(name) return createGlobalPropertyi(root .. name, 0) end
local function real(name) return createGlobalPropertyf(root .. name, 0) end
local function ints(name, v) return createGlobalPropertyia(root .. name, v or {0,0,0,0}) end
local function floats(name) return createGlobalPropertyfa(root .. name, {0,0,0,0}) end
local function flag(x) return x and 1 or 0 end
-- XLua creates these alongside the existing HYD display interfaces.
-- SASL uses one-based indices. Match the entire input before using a reply.
local nativeIn=globalPropertyfa("Strato/777/native/v1/hyd_in")
local nativeOut=globalPropertyfa("Strato/777/native/v1/hyd_out")
function N.nativeResult(lane,key)
    local request=key+1
    -- Before XTLua's first flight loop a linked array can still have
    -- zero length. SASL then returns a table instead of one scalar.
    local input,response=get(nativeIn,lane),get(nativeOut,lane)
    if type(input)~="number" or type(response)~="number" then return nil end
    if input~=request then set(nativeIn,request,lane) end
    local result=response-request*4096-1
    if result>=0 and result<4095 and result%1==0 then return result end
    return nil
end
local function limit(x,a,b) return math.max(a,math.min(x,b)) end
local function approach(x,target,rate,dt)
    return x + limit(target-x,-rate*dt,rate*dt)
end

-- Timers run on aircraft time and restart when their input drops.
local since = {}
local function held(key, condition, seconds, now)
    if not condition then since[key]=nil return false end
    if not since[key] or since[key]>now then since[key]=now end
    return now-since[key]+1e-6>=seconds
end

local function bank(name, actual, ind, hot)
    local p = "pump/"..name.."/"
    return {actual=actual,ind=ind,hot=hot,command=ints(p.."command"),
        output=floats(p.."outlet_psi"), psi=floats(p.."pressure"), temp=floats(p.."temperature"),
        flow=ints(p.."flow"), invalid=ints(p.."pressure_invalid"), badTemp=ints(p.."temperature_invalid"),
        tempAlert=ints(p.."temperature_fault"), loss=floats(p.."pressure_loss_psi"),
        heat=floats(p.."heat_rise_c"), tempSw=ints(p.."thermal_switch"),
        status=ints(p.."status"), case={0,0,0,0}, switch={}, hotLatch={}}
end
local slatPos=globalPropertyf("sim/flightmodel2/controls/slat1_deploy_ratio")
local slatPosOut=globalPropertyf("sim/flightmodel2/controls/slat2_deploy_ratio")
local slatTarget=globalPropertyf("Strato/777/flaps/slat_tgt")
local flapDrive=globalPropertyi("Strato/777/flaps/mode")
local slatMode=globalPropertyi("Strato/777/slats/mode")

local P,D
function N.bind(primaryInd,demandInd)
    P=bank("primary",primary_pumps_actual,primaryInd,hyd_ovht_primary)
    D=bank("demand",demand_pumps_actual,demandInd,hyd_ovht_demand)
end
local mainInvalid=ints("system_pressure_invalid",{0,0,0})
local displayed=ints("display_pressure",{0,0,0})
local leak=createGlobalPropertyfa(root.."leak_per_second",{0,0,0})
local handles=ints("fire_handle",{0,0})
local function fireControl(side,i)
    local command=sasl.createCommand("Strato/777/commands/hydraulics/fire_handle_"..side,
        "Toggle hydraulic fire shutoff ("..side..")")
    sasl.registerCommandHandler(command,1,function(phase)
        if phase==SASL_COMMAND_BEGIN then set(handles,1-get(handles,i),i) end
        return 0
    end)
end
fireControl("left",1)
fireControl("right",2)
local vTarget=ints("valve/command_closed")
local vClosed=ints("valve/closed")
local vFault=ints("valve/stuck") -- 1 forced open, 2 forced closed
local vInvalid=ints("valve/invalid")
local vStatus=ints("valve/indication") -- 0 normal, 1 shut, 2 invalid, -1 disagree
local slatIsolated=int("slat_isolated")
local reserveAlert=int("reserve_alert")
local altBrake=int("alternate_pressure")
local nose=int("nose_pressure")
local flightControl=int("flight_control_pressure")
-- AMM 29-10-00 reservoirs. Quantity 0.00 is the standpipe, not the
-- bottom pickup. The three branch leaks are expressed in US gal/s.
local capacity={2,1.2,2}
local reserveGal=createGlobalPropertyfa(root.."reserve_gal",{2,1.2,2})
local bottomLeak=createGlobalPropertyfa(root.."bottom_leak_gps",{0,0,0})
local noseLeak=real("nose_leak_gps")
local slatLeak=real("slat_leak_gps")
local resPsi=createGlobalPropertyfa(root.."reservoir_psia",{0,0,0})
local resLow=ints("reservoir_low",{0,0,0})
local resLoss=createGlobalPropertyfa(root.."reservoir_loss_psi",{0,0,0})
local gearDown=globalPropertyi("sim/cockpit2/controls/gear_handle_down")
local nosePos=globalPropertyfae("sim/aircraft/parts/acf_gear_deploy",1)
local noseDoor
local starter=globalPropertyfa("Strato/777/air/starter_valve_status")
local flapsTarget=globalPropertyf("Strato/777/flaps/tgt")
local stall=globalPropertyi("sim/cockpit2/annunciators/stall_warning")
local speedGround=globalPropertyf("sim/cockpit2/gauges/indicators/ground_speed_kt")
local xfrL=globalPropertyf("Strato/777/cockpit/elec/left_xfr_bus_volts")
local xfrR=globalPropertyf("Strato/777/cockpit/elec/right_xfr_bus_volts")
local leftShed=globalPropertyf("Strato/777/electrical/left_pump_shed")
local powerReady=globalPropertyf("Strato/777/electrical/ready")
local hotBus=globalPropertyf("Strato/777/electrical/hot_bus")
local apuBus=globalPropertyf("Strato/777/electrical/apu_bus")
local instruments=globalPropertyfa("Strato/777/electrical/instruments")
local batteryVolts=globalPropertyfa("sim/cockpit2/electrical/battery_voltage_actual_volts")
local annTest=globalPropertyi("Strato/777/cockpit/annunciator/test_mode")
local ratSwitch=globalPropertyi("sim/cockpit2/switches/ram_air_turbine_on")
local rat={deploy=int("rat/unlocked"), extension=real("rat/extension"), rpm=real("rat/rpm"),
    angle=real("rat/angle_deg"),
    pressure=real("rat/pressure"), validFault=int("rat/pressure_invalid"), failed=int("rat/pump_fail"),
    indication=int("rat/indication"), flow=int("rat/flow"), press=int("rat/press_light"),
    unlock=int("rat/unlocked_light"), volts=int("rat/generator_volts"), standby=int("rat/standby_dc"),
    stow=int("rat/stow"), aligned=int("rat/blades_aligned"), degraded=int("rat/generator_fail")}
local chis, noseReleased, last, nextADP, singleADP, liftOff, touch, retractUntil, wasGround
local mainPsi, recover, stowHold, onRoll
local function valve(i,closed)
    local fault=get(vFault,i)
    local invalid=get(vInvalid,i)==1
    local result=N.nativeResult(8+i,flag(closed)+2*flag(fault==1)+4*flag(fault==2)+8*flag(invalid))
    local actual,indication
    if result then
        actual=result%2==1
        indication=math.floor(result/2)-1
    else
        actual=fault==2 or (fault~=1 and closed)
        indication=invalid and 2 or (actual~=closed and -1 or flag(actual))
    end
    set(vTarget,flag(closed),i)
    set(vClosed,flag(actual),i)
    set(vStatus,indication,i)
    return actual
end

-- AMM 29-10-00-025. C1 draws below the standpipe. Keep reserve,
-- NLG and slat release conditions independent (FCOM 13.20.3).
local function isolation(now)
    local q=Round(get(hyd_qty,2),6)
    local speed=get(ias)
    local engines=get(engine_1_n2)>=HYD_EDP_MIN_N2 and get(engine_2_n2)>=HYD_EDP_MIN_N2
    local healthy=engines and get(P.output,1)>2400 and get(P.output,4)>2400
    local running=held("engines",engines,30,now)
    local qtyOK=held("qtyOK",q>0.42,5,now)
    local mainLow=math.max(get(P.output,3),get(D.output,2),get(D.output,3),get(rat.pressure))<1200
    local gearRequest=get(gearDown)==1 or get(nosePos)>0.001 or (get(noseDoor) or 0)>0.001
    if held("isolate",q<0.40 and speed>60,1,now) and not chis then
        chis=true
        set(slatIsolated,1)
    end
    local lowRelease=held("lowRelease",chis and mainLow,30,now)
    local gearRelease=held("gearRelease",chis and healthy and gearRequest,30,now)
    local slowReset=held("slowReset",chis and q>0.70 and speed<60,5,now)
    local engineReset=held("engineReset",chis and q>0.70 and healthy,30,now)
    if slowReset or engineReset then chis=false end
    if not chis then noseReleased=false
    elseif speed<60 or lowRelease or gearRelease then noseReleased=true end
    if running and qtyOK then set(slatIsolated,0) end
    valve(1,get(handles,1)==1)
    valve(2,get(handles,2)==1)
    valve(3,chis)
    valve(4,chis and not noseReleased)
end

-- Separate outlet dynamics and case-drain temperatures for all eight
-- pumps. Slew rates, transient droop and heat input are simulation tuning.
local function pump(b,i,command,actual,dt,now,initial)
    local sys=GetSysIdx(i)
    local center=sys==2
    local electric=(b==P)==center
    local bottom=(b==P and i==2) or (b==D and not center)
    local supplied=get(hyd_qty,sys)>0 or (bottom and get(reserveGal,sys)>0)
    local running=actual==1 and supplied and round(get(t_phi)/180)%2==0
    set(b.command,flag(command),i)
    set(b.actual,actual,i)
    local target=0
    if running then
        local load=limit(get(system_load,sys),0,1)
        target=limit(3000-180*load-math.max(0,get(b.loss,i)),0,4000)
    end
    local old=get(b.output,i)
    local psi=initial and target or approach(old,target,target>old and 1600 or 3200,dt)
    set(b.output,psi,i)
    local invalid=get(b.invalid,i)==1
    set(b.psi,invalid and -1 or psi,i)
    local result=N.nativeResult((b==P and 0 or 4)+i,flag(command)+2*flag(actual==1)
        +4*flag(invalid)+8*flag(psi>=1200)+16*flag(psi>=1800))
    local pressurized,indication
    if result then
        pressurized=result%2==1
        indication=math.floor(result/2)-1
    else
        pressurized=command and actual==1 and psi>=(electric and 1200 or 1800)
        indication=invalid and 2 or (not command and 0 or (pressurized and 1 or -1))
    end
    set(b.flow,flag(pressurized),i)
    set(b.ind,indication,i)

    -- 29-30-00-005. Thermal switch and case transducer have separate
    -- inputs. Sensor loss alone must not stop a running pump.
    local targetTemp=hyd_temp[sys]+(running and (4+6*get(system_load,sys)) or 0)
    local temp=targetTemp+(b.case[i]-targetTemp)*math.exp(-dt/(running and 35 or 60))
    b.case[i]=temp
    temp=temp+get(b.heat,i)
    local broken=get(b.badTemp,i)==1
    local sw=electric and (get(b.tempSw,i)==1 or temp>105 or (b.switch[i] and temp>=75))
    b.switch[i]=sw
    local reading=sw and 111.6 or limit(temp,-54,electric and 111.6 or 149)
    set(b.temp,broken and not sw and -100 or reading,i)
    local k=(b==P and "P" or "D")..i
    local fault=get(b.tempAlert,i)==1
    if held(k.."fault",broken~=fault,broken and 30 or 3,now) then set(b.tempAlert,flag(broken),i) end
    local hot=get(b.hot,i)==1
    local above=sw or (not broken and temp>105)
    local below=not sw and not broken and temp<75
    if held(k.."hot",hot and below or (not hot and above),hot and 1 or 2,now) then
        set(b.hot,flag(not hot),i)
        since[k.."hot"]=nil
    end
    -- A thermal status can persist after OVHT disappears. Pressure faults
    -- and overheat recovery are monitored on this pump alone (29-30-00).
    local edp=b==P and not center
    local idle=edp and get(i==1 and engine_1_n2 or engine_2_n2)<HYD_EDP_MIN_N2
    if get(b.hot,i)==1 then b.hotLatch[i]=true end
    local normal=not broken and not invalid and reading<100 and pressurized
    if held(k.."reset",b.hotLatch[i] and normal,edp and 10 or 60,now) then
        b.hotLatch[i]=false
        since[k.."reset"]=nil
    end
    local low=not idle and not invalid and command and not pressurized
    set(b.status,flag(b.hotLatch[i] or low),i)
end

local function lowDemand(key,low,recovered,now)
    if low then recover[key]=true end
    if held(key,recover[key] and recovered,15,now) then recover[key]=false end
    return recover[key]
end

-- 29-10-00-021/022. One decision per frame for the two air pumps.
local airReady=globalPropertyf("Strato/777/air/ready")
local bodyDuct=globalPropertyfa("Strato/777/air/hyd_duct_press")
local function demand(now,duct)
    -- C1 and C2 tap the body ducts inside the two wing isolation valves.
    if get(airReady)==1 then duct=bodyDuct end
    local ground=get(on_ground)==1
    local ra=math.min(get(ra_pilot),get(ra_copilot))
    local speed=get(ias)
    local powered=IsAcConnected()==1
    if get(powerReady)==1 then powered=get(instruments,1)>18 or get(instruments,2)>18 end
    local sel=demand_pumps_state
    local function run(i,requested,available)
        local on=requested and available
        local actual=get(hyd_fail_demand,i)==1 and -1 or flag(on)
        return on,actual
    end
    local function side(i)
        -- AMM 29-10-00-022. L demand shares R main with C2, R demand shares L with C1.
        local motorPower=HydraulicAC(i==1 and 2 or 1) and (i~=1 or get(leftShed)==0)
        local auto=get(sel,i)==1 and motorPower
        local key="acmp"..i
        if not auto then recover[key]=false end
        local pressure=get(P.output,i)
        local low=lowDemand(key,auto and (pressure<2400 or get(primary_pumps_actual,i)~=1),
            pressure>2800 and get(primary_pumps_actual,i)==1,now)
        return run(i,get(sel,i)==2 or (auto and (low or (ra<30 and (i==4 or speed>60)))),motorPower)
    end
    local l,la=side(1)
    local r,raState=side(4)
    if wasGround and not ground and onRoll then liftOff=now end
    if ground then onRoll=speed>80 and GetFltState()==1 end
    wasGround=ground
    local near=speed>80 and ra<30 and GetFltState()~=1
    if near then touch=true
    elseif ra>=30 then touch=false
    elseif touch and get(speedbrake_handle)<=0 then touch=false retractUntil=now+5 end
    local bothLow=math.max(get(P.output,2),get(P.output,3))<2400
    local low=lowDemand("adp",get(hyd_pressure,2)<2400 or bothLow,
        get(hyd_pressure,2)>2700 and not bothLow,now)
    local flapping=get(flapDrive)==FLAP_MD_PRI and math.abs(get(flapsTarget)-get(flaps))>0.01
    local slatting=get(slatMode)==FLAP_MD_PRI and get(slatIsolated)==0 and
        math.max(math.abs(get(slatPos)-get(slatTarget)),math.abs(get(slatPosOut)-get(slatTarget)))>0.001
    local gear=get(act_press)>0
    local takeoff=ground and onRoll
    local autoslat=not ground and get(stall)==1 and get(slatPos)>=0.5 and get(flaps)<=20
    local both=takeoff or (not ground and now-liftOff<10) or (gear and get(gearDown)==0) or autoslat
    local start=ground and (get(starter,1)==1 or get(starter,2)==1)
    local function ready(i)
        return get(sel,i)>0 and get(hyd_fail_demand,i)==0 and get(duct,i-1)>=1
    end
    local one=low or touch or now<retractUntil or flapping or slatting or gear or
        (not ground and (get(flaps)>0 or get(slatPos)>=0.5) and (not ready(2) or not ready(3)))
    if one and not both and not start and powered then
        if not singleADP then singleADP=nextADP nextADP=5-nextADP end
        if not ready(singleADP) and ready(5-singleADP) then singleADP=5-singleADP end
        if get(sel,2)==2 and ready(2) then singleADP=2
        elseif get(sel,3)==2 and ready(3) then singleADP=3 end
    else singleADP=nil end
    local function air(i)
        local continuous=get(sel,i)==2 and (i==2 or get(sel,2)~=2)
        local auto=get(sel,i)==1 and not start and (both or singleADP==i)
        local request=powered and (continuous or auto)
        local _,actual=run(i,request,get(duct,i-1)>=1)
        return request,actual
    end
    local a,aa=air(2)
    local b,bb=air(3)
    return {l,a,b,r},{la,aa,bb,raState}
end

-- 29-20-00-003/006/007/008 and FCOM 6.20.15, 13.20.3. The RAT
-- check valve feeds only the PFCS branch. Never write RAT pressure to
-- the main center circuit or feed either normal AC transfer bus.
local function turbine(now,dt)
    local air=get(on_ground)==0
    local speed=get(ias)
    local xfr=get(xfrL)>0 or get(xfrR)>0
    local batt=get(batteryVolts,1)>0 or get(batteryVolts,2)>0
    if get(powerReady)==1 then batt=get(hotBus)>18 or get(apuBus)>18 end
    local cLow=get(hyd_pressure,2)<1200
    local pumpsLow=math.max(get(P.output,2),get(P.output,3),get(D.output,2),get(D.output,3))<1200
    local enginesLow=get(engine_1_n2)<HYD_EDP_MIN_N2 and get(engine_2_n2)<HYD_EDP_MIN_N2
    local sidesLow=get(hyd_pressure,1)<1200 and get(hyd_pressure,3)<1200
    local fast=math.max(speed,get(speedGround))>80
    local elecAuto=held("transfer",air and not xfr,15,now)
    local manual=get(ratSwitch)==1
    local pos=get(rat.extension)
    local unlocked=get(rat.deploy)==1
    local leftPower=get(xfrL)>0
    local result=N.nativeResult(13,flag(air)+2*flag(fast)+4*flag(enginesLow)+8*flag(sidesLow)
        +16*flag(cLow)+32*flag(pumpsLow)+64*flag(elecAuto)+128*flag(manual)
        +256*flag(batt)+512*flag(leftPower)+1024*flag(unlocked))
    if result then
        unlocked=result==1
    else
        local hydAuto=air and fast and (enginesLow or sidesLow) and (cLow or pumpsLow)
        unlocked=unlocked or (manual and batt) or ((hydAuto or elecAuto) and (batt or leftPower))
    end
    if manual then set(ratSwitch,0) end -- momentary cockpit control
    local rpm=get(rat.rpm)
    local stowing=not air and get(rat.stow)==1 and unlocked
    if air or manual then stowHold=false end
    if stowing and not manual then
        if get(hyd_pressure,2)>=1200 and (batt or xfr) and rpm<1 then
            stowHold=true
            local stop=get(rat.aligned)==1 and 0 or 1-15/90
            pos=math.min(pos,math.max(stop,pos-dt/45))
            if pos<0.00001 then pos=0 unlocked=false stowHold=false end
        end
    elseif unlocked and not stowHold then
        pos=math.min(1,pos+dt/2)
    end
    -- Estimated two-second strut travel, unloaded spin-up and sub-rated
    -- curve. Rated flow is available from 115 kt. The governor limits RPM.
    local target=pos>0.9 and 4510*limit(speed/115,0,1) or 0
    local oldRPM=rpm
    rpm=approach(rpm,target,2255,dt)
    -- The original 300ER rotor is a child of the folding strut. Integrate
    -- revolutions over the ramp and any remaining constant-speed interval.
    local ramp=math.abs(rpm-oldRPM)/2255
    local angle=get(rat.angle)+3*(oldRPM+rpm)*ramp+6*rpm*math.max(0,dt-ramp)
    if get(rat.aligned)==1 and rpm==0 and not air then angle=0 end
    set(rat.angle,angle%360)
    local psi=0
    if rpm>1804 and get(rat.failed)==0 and get(hyd_qty,2)>0 then
        psi=3000*limit((rpm-1804)/2706,0,1)
    end
    local gen=rpm>=4509 and get(rat.degraded)==0
    local test=get(annTest)==1
    set(rat.deploy,flag(unlocked))
    set(rat.extension,pos)
    set(rat.rpm,rpm)
    set(rat.volts,gen and 115 or 0)
    local standby=not xfr and (gen or get(batteryVolts,1)>0) and 28 or 0
    if get(powerReady)==1 then standby=not xfr and get(instruments,1) or 0 end
    set(rat.standby,standby)
    set(rat.pressure,psi)
    set(rat.flow,flag(psi>1500))
    set(rat.indication,get(rat.validFault)==1 and 2 or (not unlocked and 0 or (psi>1500 and 1 or -1)))
    set(rat.unlock,flag((batt or xfr or gen) and (unlocked or test)))
    set(rat.press,flag((batt or xfr or gen) and ((unlocked and get(rat.validFault)==0 and psi>1500) or test)))
end

-- AMM 29-00-00-004. The system caution uses main pressure even when
-- an isolated C1 or the RAT is the only source indicated on the display.
local function distribute(dt,initial)
    local isolated=get(vClosed,3)==1
    local sources={0,0,0}
    local highest={-1,-1,-1}
    for i=1,4 do
        local sys=GetSysIdx(i)
        for _,b in ipairs({P,D}) do
            if not (isolated and i==2 and b==P) then
                sources[sys]=math.max(sources[sys],get(b.output,i))
            end
            highest[sys]=math.max(highest[sys],get(b.psi,i))
        end
    end
    for i=1,3 do
        local pressure=math.max(sources[i],get(hyd_qty,i)>0 and 50 or 0)
        mainPsi[i]=initial and pressure or approach(mainPsi[i],pressure,pressure>mainPsi[i] and 1600 or 190,dt)
        set(hyd_pressure,round(mainPsi[i]),i)
        set(displayed,get(mainInvalid,i)==1 and round(highest[i]) or round(mainPsi[i]),i)
    end
end

-- FCOM 13.10.6. Disconnect the branches downstream of main pressure.
local panel=globalPropertyfa("Strato/777/controls/position")
local shut=ints("flight_control_closed",{0,0,0,0,0,0})
local branch=ints("actuator_pressure",{0,0,0,0,0,0})
local function branches()
    local main=get(hyd_pressure,2)
    local reserve=get(vClosed,3)==1 and get(P.output,2) or main
    local noseShut=get(vClosed,4)==1
    set(altBrake,round(reserve))
    set(nose,noseShut and 0 or round(reserve))
    set(flightControl,round(math.max(main,get(rat.pressure))))
    for j=1,6 do
        local system=math.ceil(j/2)
        local closed=get(panel,26+j)==1 and (system~=2 or get(on_ground)==1)
        local pressure=system==2 and get(flightControl) or get(hyd_pressure,system)
        set(shut,closed and 1 or 0,j)
        set(branch,closed and 0 or pressure,j)
    end
    local reading=get(displayed,2)
    if get(vClosed,3)==1 and get(P.invalid,2)==0 then reading=math.max(reading,get(P.psi,2)) end
    if get(rat.deploy)==1 and get(rat.validFault)==0 then reading=math.max(reading,get(rat.pressure)) end
    set(displayed,round(reading),2)
    set(reserveAlert,flag((chis and (get(P.output,2)<1200 or main>1200)) or
        (get(vClosed,3)==1 and get(P.output,2)<1200) or (noseShut and get(vTarget,4)==0)))
end

function N.reset(now)
    last, since, mainPsi, recover = now, {}, {0,0,0}, {}
    nextADP,singleADP,liftOff,touch,retractUntil,wasGround=2,nil,now-11,false,now-6,get(on_ground)==1
    chis,noseReleased,stowHold,onRoll=false,false,false,false
    set(slatIsolated,0)
    for _,r in ipairs({rat.deploy,rat.extension,rat.pressure,rat.rpm,rat.angle,rat.stow,rat.aligned}) do set(r,0) end
    for _,b in ipairs({P,D}) do
        for i=1,4 do
            b.case[i]=get(oat)
            b.switch[i],b.hotLatch[i]=false,false
            set(b.hot,0,i)
            set(b.tempAlert,0,i)
        end
    end
    for i=1,3 do
        hyd_temp[i]=get(oat)
        set(reserveGal,capacity[i],i)
        set(resLow,0,i)
    end
end

-- ELMS staggers motor starts, never delaying the release of a contactor.
local nextMotor=0
local function permit(b,i,request,actual,now,initial)
    if request and actual==1 and not initial and get(powerReady)==1 and get(b.actual,i)~=1 then
        if now<nextMotor then return false,0 end
        nextMotor=now+1.125
    end
    return request,actual
end

local controlLoads
function N.update(duct,initial)
    -- Gear and FCTL create these after the hydraulic module is loaded.
    noseDoor=noseDoor or globalPropertyfae("Strato/777/gear/doors",2)

    controlLoads=controlLoads or globalPropertyfa(root.."load")
    local now=get(c_time)
    if initial or now<last then nextMotor=now end
    if now<last then since={} liftOff=now-11 retractUntil=now-6 end
    local dt=math.max(0,now-last)
    last=now
    isolation(now)
    for i=1,3 do
        -- Supply estimate for the reservoir switch, independent of
        -- system hydraulic pressure. Fault inputs reduce this pressure.
        local supply=i==2 and math.max(get(duct,1),get(duct,2)) or get(duct,i==1 and 1 or 2)
        local target=math.max(0,14.7+math.max(0,supply)-get(resLoss,i))
        local value=initial and target or approach(get(resPsi,i),target,6,dt)
        set(resPsi,value,i)
        if value<=21 then set(resLow,1,i)
        elseif value>=25 then set(resLow,0,i) end
    end
    for i=1,4 do
        local primary=GetPrimaryPumpState(i)
        local shut=(i==1 and get(vClosed,1)==1) or (i==4 and get(vClosed,2)==1)
        local fire=(i==1 and get(handles,1)==1) or (i==4 and get(handles,2)==1)
        local command=get(primary_pumps_state,i)==1 and not fire and primary~=0
        if shut or fire then primary=0 end
        if i==2 or i==3 then command,primary=permit(P,i,command,primary,now,initial) end
        set(primary_pumps_past,get(primary_pumps_actual,i),i)
        set(demand_pumps_past,get(demand_pumps_actual,i),i)
        pump(P,i,command,primary,dt,now,initial)
    end
    local requests,actual=demand(now,duct)
    for i=1,4 do
        if i==1 or i==4 then requests[i],actual[i]=permit(D,i,requests[i],actual[i],now,initial) end
        pump(D,i,requests[i],actual[i],dt,now,initial)
    end
    distribute(dt,initial)
    turbine(now,dt)
    branches()
end

function N.feedsMain(i)
    return get(P.flow,i)==1 and not (i==2 and get(vClosed,3)==1)
end

function N.leak(i,dt)
    -- A main-system leak drains only the volume above the standpipe.
    -- The isolated brake circuit can still drain the bottom pickup.
    local full=i==2 and 9.8 or 5.4
    local lower=math.max(0,get(bottomLeak,i))
    local upper=math.max(0,get(leak,i))*full
    if i==2 then
        if get(vClosed,4)==0 then lower=lower+math.max(0,get(noseLeak)) end
        if get(slatIsolated)==0 then upper=upper+math.max(0,get(slatLeak)) end
    end
    local rate=upper+lower
    local available=math.max(0,hyd_qty_initial[i])*full
    if available>0 then set(reserveGal,capacity[i],i) end
    if rate<=0 then return 0 end
    local extra=math.max(0,dt-available/rate)
    if extra>0 and lower>0 then
        set(reserveGal,math.max(0,get(reserveGal,i)-extra*lower),i)
    end
    return math.min(available,dt*rate)/full
end
