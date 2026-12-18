-- FCOM 10.40.15-16, AMM 34-61-00. Draw over the aircraft's EFIS map.
-- ND regions of cockpit.obj are 1372..2724 x 1364..2728 and 1372..2724 x 0..1364.
size={1365,1365}
defineProperty("station",1)
if addSearchPath then addSearchPath(moduleDirectory.."/Custom Module/") end
font=loadFont("BoeingFont.ttf")
include("ND/panel_map.lua")
function draw()DrawPanelMap(get(station),false)end
