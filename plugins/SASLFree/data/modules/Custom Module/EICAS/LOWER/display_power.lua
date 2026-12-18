-- AMM 31-61-00-006. The left and right instrument buses supply their
-- respective outboard and inboard displays. Panel atlas units, bottom up.
local ready=globalPropertyf("Strato/777/electrical/ready")
local feed=globalPropertyfa("Strato/777/electrical/instruments")
local dark={0,0,0}
function draw()
    if get(ready)~=1 then return end
    if get(feed,1)<18 then sasl.gl.drawRectangle(0,1365,2730,1365,dark) end
    if get(feed,2)<18 then sasl.gl.drawRectangle(0,0,2730,1365,dark) end
end
