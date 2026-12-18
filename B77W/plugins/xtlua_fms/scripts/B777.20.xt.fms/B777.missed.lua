-- FCOM 11.31.27–29. Retain the published missed segment outside the
-- landing route, including its own constraints and terminal hold.
local R=B777Route
local T=R.terminal
function T.missedPlan(app,threshold,limit)
    if not threshold then return end
    local plan={legs={},limits={},highest=0}
    local seen=false
    local function gap()
        plan.blocked=true
        if not plan.legs[#plan.legs] or not plan.legs[#plan.legs].gap then
            plan.legs[#plan.legs+1]={gap=true,side="arr"}
        end
    end
    for _,x in ipairs(app.legs) do
        if x.role=="main" then
            if x.name==threshold.id and not seen then
                seen=true
            elseif seen then
                local w
                local known=x.name~="_" and math.abs(x.lat)<=90 and math.abs(x.lon)<=180
                if x.path=="CA" and x.course and x.a>0 and x.a<=43100 then
                    w={id="("..x.a..")",ca=x.a,mag=x.course}
                elseif known and (x.path=="CF" or x.path=="TF" or x.path=="DF") then
                    w={id=x.name,lat=x.lat,lon=x.lon}
                elseif x.path=="HM" and known and x.course and (x.turn=="L" or x.turn=="R") then
                    local prev=plan.legs[#plan.legs]
                    local n=tonumber(x.length:match("^T(%d+)$") or x.length)
                    if prev and prev.id==x.name and R.distance(prev,x)<.1 and n and n>0 then
                        local h={fix=prev,course=x.course,dir=x.turn,procedure=true}
                        if x.length:sub(1,1)=="T" then h.minutes=n/10 else h.nm=n/10 end
                        plan.hold=h
                        break
                    end
                end
                if w then
                    w.side,w.via,w.missed="arr","MISSED",true
                    plan.legs[#plan.legs+1]=w
                    plan.limits[w]=limit(x,1)
                    if x.a<=43100 then plan.highest=math.max(plan.highest,x.a) end
                else gap() end
            end
        end
    end
    if #plan.legs>0 then return plan end
end

-- A CA ends on measured altitude. The plotted point is a provisional
-- course extension, never a distance-based termination.
function T.extendCA(w,from)
    local p=R.forward(from,w.mag-routeVar,math.max(3,math.min(30,(w.ca-vnAlt)/320)))
    w.lat,w.lon=p.lat,p.lon
end
function T.goAround(r,anchor)
    if not r or r.missed or not r.arr or not r.arr.app then return end
    local plan=r.arr.missed
    local first=r.legs[1] or anchor
    if not first or not first.approach or not r.arr.threshold then return end
    local last=r.legs[#r.legs] or anchor
    if last.id~=r.arr.rw or not last.approach then return false end
    if not plan or #r.legs+#plan.legs+(plan.hold and 9 or 0)>120 then return false end
    local missed=T.copy(r)
    missed.missed=true
    missed.legs,missed.limits={},{}
    missed.hold=nil
    local blocked=plan.blocked
    for i,w in ipairs(r.legs) do
        if w.gap or w.ray then blocked=true end
        missed.legs[i]=w
        local l=r.limits and r.limits[w]
        if l and l.spd>0 then missed.limits[w]={lo=0,hi=50000,phase=1,spd=l.spd} end
    end
    local from=last
    for _,x in ipairs(plan.legs) do
        local w=T.copy(x)
        if w.ca then
            if from.gap then w={gap=true,side="arr"} else T.extendCA(w,from) end
        end
        missed.legs[#missed.legs+1]=w
        missed.limits[w]=plan.limits[x]
        if plan.hold and x==plan.hold.fix then
            missed.hold=T.copy(plan.hold);missed.hold.fix=w
        end
        from=w
    end
    missed.top=plan.highest
    return missed,not blocked
end
