-- Transport only. NextGenSystems computes the two hold paths, timing,
-- entry and engagement permissions from a single snapshot.
local R=B777Route
local T=R.terminal
guidanceIn=find_dataref("Strato/777/native/v1/guidance_in")
guidanceOut=find_dataref("Strato/777/native/v1/guidance_out")
local epoch,serial,slots=1,0,{}
local entries={"DIRECT","PARALLEL","TEARDROP"}
function T.resetGuidance()
    guidanceIn[0]=0
    epoch=epoch%15000000+1
    slots={}
end
local function submit(i,h)
    local k=20+8*i
    local slot=slots[i]
    if not h then slots[i]=nil;guidanceIn[k]=0;return end
    local entered=h.entered or h.ppos or false
    if not slot or slot.h~=h or slot.entered~=entered then
        serial=serial%15000000+1
        slot={h=h,entered=entered,token=serial}
        slots[i]=slot
    end
    guidanceIn[k],guidanceIn[k+1],guidanceIn[k+2]=slot.token,h.course,h.dir=="R" and 1 or -1
    guidanceIn[k+3],guidanceIn[k+4]=h.nm or 0,h.minutes or 1
    guidanceIn[k+5],guidanceIn[k+6]=(h.fixed or h.procedure) and 1 or 0,entered and 1 or 0
end
function T.submitGuidance(active,draft,event)
    local w=active and active.legs and active.legs[1]
    guidanceIn[0]=0
    guidanceIn[1],guidanceIn[2],guidanceIn[3]=routeTime,lnAP,lnTrack
    guidanceIn[4],guidanceIn[5],guidanceIn[6]=routeVar,routeGS,vnCas
    guidanceIn[7],guidanceIn[8]=vnSpeed,vnState
    guidanceIn[9]=B777DR_prog_true_speed or 0
    guidanceIn[10],guidanceIn[11]=B777DR_prog_wind_dir or 0,B777DR_prog_wind_speed or 0
    guidanceIn[12],guidanceIn[13],guidanceIn[14]=vnAlt,lnAGL,simDR_onGround
    guidanceIn[15],guidanceIn[16],guidanceIn[17]=w and w.ca or 0,vnFlap,vnGS
    guidanceIn[18],guidanceIn[19]=event or 0,active and active.missed and 1 or 0
    submit(0,active and active.hold)
    submit(1,draft and draft.hold)
    guidanceIn[0]=epoch
end
local function ready()
    local age=routeTime-guidanceOut[1]
    return guidanceOut[0]==epoch and age>=-.05 and age<.6
end
function T.nativeGate(i,arg)
    if not ready() or simDR_onGround~=0 then return false end
    if i==2 and (guidanceOut[7]~=lnAP or guidanceOut[56]~=(arg and 1 or 0)) then return false end
    if i==4 and guidanceOut[5]~=arg then return false end
    return guidanceOut[i]==1
end
function T.togaReady(event)
    return ready() and guidanceOut[57]==event
end
local function reply(h)
    if not ready() then return end
    for i=0,1 do
        local k=8+i*24
        local slot=slots[i]
        if slot and slot.h==h and guidanceOut[k]==slot.token and
            guidanceOut[k+4]>=1 and guidanceOut[k+4]<=9 then return k end
    end
end
function T.holdEntry(h)
    local k=reply(h)
    return k and entries[guidanceOut[k+1]] or "---"
end
function T.holdMinutes(h)
    local k=reply(h)
    return k and guidanceOut[k+2] or h.minutes
end
function T.holdPeriod(h)
    local k=reply(h)
    if k and guidanceOut[k+3]>0 then return guidanceOut[k+3] end
end
function T.circuit(h)
    local k=reply(h)
    local path={}
    if k then
        for i=1,guidanceOut[k+4] do
            local j=k+6+(i-1)*2
            local w=R.forward(h.fix,guidanceOut[j],guidanceOut[j+1])
            w.virtual,w.via,w.id=true,"HOLD","(HLD)"
            path[i]=w
        end
    end
    return path
end
-- Refresh the ND on the first reply and when entry or significant wind
-- changes require a different preview. Leave the route edit revision alone.
function T.holdPreview(r)
    local h=r and r.hold
    if not h or h.entered or h.exit then return "" end
    local k=reply(h)
    if not k then return "" end
    return string.format("%d/%d/%.1f/%.1f",guidanceOut[k],guidanceOut[k+1],guidanceOut[k+5],guidanceOut[k+7])
end
