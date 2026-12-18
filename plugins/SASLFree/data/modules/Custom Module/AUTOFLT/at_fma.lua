include("constants.lua")

defineProperty("rheostat", 1)
local mode = globalPropertyi("Strato/777/afds/fma/at_mode")
local side = globalPropertyi("Strato/777/fma/at_side")
local box = globalPropertyi("Strato/777/fma/at_box")
local bus = globalPropertyfae("sim/cockpit2/electrical/bus_volts", 1)
local brightness = globalPropertyfa("sim/cockpit2/switches/instrument_brightness_ratio")
local font = loadFont("BoeingFont.ttf")
local annunciations = {
    [AT_MODE_IAS_HOLD] = "SPD",
    [AT_MODE_RETARD] = "IDLE",
    [AT_MODE_HOLD] = "HOLD",
    [AT_MODE_THR_REF] = "THR REF",
    [AT_MODE_FLC_REF] = "THR",
    [AT_MODE_GA_THR] = "THR"
}
local prefix = {[1] = "L-", [2] = "R-"}

function draw()
    local label = annunciations[get(mode)]
    local light = math.min(1, get(brightness, get(rheostat)))
    if not label or get(bus) <= 0 or light <= 0 then return end

    local green = {0, light, 0, 1}
    drawText(font, 123, 21, (prefix[get(side)] or "") .. label, 31,
        false, false, TEXT_ALIGN_CENTER, green)
    if get(box) == 1 then
        local line = sasl.gl.drawWideLine
        line(35, 10, 211, 10, 2, green)
        line(211, 10, 211, 52, 2, green)
        line(211, 52, 35, 52, 2, green)
        line(35, 52, 35, 10, 2, green)
    end
end
