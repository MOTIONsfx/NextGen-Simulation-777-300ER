-- Position each reference against the corresponding 777.acf IAS tape.
defineProperty("station",1)
defineProperty("rheostat",1)
local ref=globalPropertyf("Strato/B777/airspeed/Vref")
local flap=globalPropertyf("Strato/B777/airspeed/VrefFlap")
local ias=globalPropertyfa("Strato/777/displays/ias")
local volts=globalPropertyfa("sim/cockpit2/electrical/bus_volts")
local light=globalPropertyfa("sim/cockpit2/switches/instrument_brightness_ratio")
local font=loadFont("BoeingFont.ttf")
function draw()
    local side=get(station)
    local f=({25,30,20})[get(flap)]
    local v=get(ref)
    local b=math.min(1,get(light,get(rheostat)))
    if not f or v<110 or v>200 or get(volts,side)<=0 or b<=0 then return end
    local green={0,b,0,1}
    local dy=(v-math.max(30,get(ias,side)))*8.24
    if math.abs(dy)<=417 then
        sasl.gl.drawWideLine(178,510+dy,210,510+dy,4,green)
        drawText(font,215,497+dy,"REF",30,false,false,TEXT_ALIGN_LEFT,green)
    end
    drawText(font,33,12,string.format("REF %02d/%03d",f,v),32,false,false,TEXT_ALIGN_LEFT,green)
end
