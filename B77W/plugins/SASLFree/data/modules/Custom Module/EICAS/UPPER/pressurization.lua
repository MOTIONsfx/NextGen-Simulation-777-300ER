-- FCOM 2.10.13-14, AMM 21-30-00-004. Upper EICAS ECS block.
local cp={}
for _,key in ipairs({"visible","warning","auto_fail","cab_color","dp_color","delta",
    "cabin_ft","cabin_fpm","landing_valid"}) do
    cp[key]=globalPropertyf("Strato/777/air/press/"..key)
end
cp.advisory=globalPropertyfa("Strato/777/air/press/advisory")
cp.position=globalPropertyfa("Strato/777/air/outflow_valve_pos_status")
cp.auto=globalPropertyfa("Strato/777/air/outflow_valve_auto")
cp.landing=globalPropertyf("Strato/777/air/landing_alt_val")
cp.select=globalPropertyf("Strato/777/air/landing_alt_man")
cp.missing=globalPropertyf("Strato/777/air/landing_alt_missing")
cp.duct=globalPropertyfa("Strato/777/air/duct_press")
cp.invalid=globalPropertyfa("Strato/777/air/duct_invalid")
local previous=-1
function PressureChanged()
    local k=get(cp.warning)+2*get(cp.auto_fail)+4*get(cp.advisory,1)+8*get(cp.advisory,2)+16*get(cp.missing)
    local changed=k~=previous
    local caution=get(cp.auto_fail)==1 and (previous<0 or math.floor(previous/2)%2==0)
    previous=k
    return changed,caution
end
function PressureMessages(messages,level)
    local function add(s) table.insert(messages,#messages+1,s) end
    if level==2 then
        if get(cp.warning)==1 then add("CABIN ALTITUDE") end
    elseif level==1 then
        if get(cp.auto_fail)==1 then add("CABIN ALTITUDE AUTO") end
    else
        if get(cp.missing)==1 then add("LANDING ALTITUDE") end
        if get(cp.advisory,1)==1 then add("OUTFLOW VALVE FWD") end
        if get(cp.advisory,2)==1 then add("OUTFLOW VALVE AFT") end
    end
end
local cyan,white,amber,red={.27,.84,1},{1,1,1},{1,.66,.03},{1,.06,.04}
local function text(x,y,t,size,c,align)
    drawText(font,x,y,t,size,false,false,align or TEXT_ALIGN_CENTER,c or cyan)
end
local function line(x,y,a,b,w,col)
    sasl.gl.drawWideLine(x,y,a,b,w,col or white)
end
local colors={[0]=white,amber,red}
local function valve(x,j)
    local y,r=87,64
    local function point(t,radius)
        return x-math.sin(t*math.pi)*radius,y-math.cos(t*math.pi)*radius
    end
    text(x-26,170,j==1 and "FWD" or "AFT",31)
    for n=1,40 do
        local a,b=point((n-1)/40,r)
        local u,v=point(n/40,r)
        line(a,b,u,v,3)
    end
    for n=0,2 do
        local a,b=point(n*.5,r-12)
        local u,v=point(n*.5,r)
        line(a,b,u,v,3)
    end
    line(x+6,y-r,x+6,y-12,2) line(x+6,y+12,x+6,y+r,2)
    local t=math.min(1,math.max(0,get(cp.position,j)))
    local u,v=point(t,r-3)
    line(x,y,u,v,5)
    if get(cp.auto,j)==0 then text(x+7,y-12,"M",35,amber) end
end
function DrawPressure()
    if get(cp.visible)~=1 then return end
    text(263,169,"DUCT PRESS",32)
    for i,x in ipairs({85,440}) do
        local p=get(cp.duct,i)
        if get(cp.invalid,i)==0 then text(x,167,string.format("%.0f",p),44,p<11 and amber or white) end
    end
    text(18,106,"CAB ALT",31,cyan,TEXT_ALIGN_LEFT)
    text(304,105,tostring(math.floor(get(cp.cabin_ft)/10+.5)*10),43,colors[get(cp.cab_color)],TEXT_ALIGN_RIGHT)
    text(354,107,"RATE",30)
    local rate=math.floor(math.abs(get(cp.cabin_fpm))/50+.5)*50
    text(558,105,rate==0 and "0" or (get(cp.cabin_fpm)>0 and "+" or "-")..rate,41,white,TEXT_ALIGN_RIGHT)
    text(18,43,"LDG ALT",31,cyan,TEXT_ALIGN_LEFT)
    if get(cp.landing_valid)==1 then
        text(304,42,string.format("%.0f",get(cp.landing)),42,white,TEXT_ALIGN_RIGHT)
    end
    local man=get(cp.select)==1
    text(366,43,man and "MAN" or "AUTO",31,man and amber or white)
    -- Vector delta avoids depending on the font's Greek codepoints.
    line(428,45,440,68,3,cyan) line(440,68,452,45,3,cyan) line(428,45,452,45,3,cyan)
    text(464,43,"P",30)
    local dp=get(cp.delta)
    text(560,42,string.format("%.1f",math.abs(dp)<.05 and 0 or dp),40,colors[get(cp.dp_color)],TEXT_ALIGN_RIGHT)
    valve(643,1) valve(791,2)
    text(690,134,"OP",27) text(690,20,"CL",27)
end
