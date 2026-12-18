-- Loaded inside each XTLua script's namespace. Arrays are XLua-owned so
-- the scripts work even when the platform has no native plugin.
function NG_bind(system,version)
    local base="Strato/777/native/"..(version or "v1").."/"
    NG_inputs = find_dataref(base..system.."_in")
    NG_outputs = find_dataref(base..system.."_out")
end

-- A single float carries the exact input and the result. The worker may
-- see an older frame. Never use a reply for a different input combination.
function NG_result(lane,key)
    local request=key+1
    if NG_inputs[lane]~=request then NG_inputs[lane]=request end
    local result=NG_outputs[lane]-request*4096-1
    if result>=0 and result<4095 and result%1==0 then return result end
    return nil
end

function NG_flag(value,weight)
    return math.floor(value/weight)%2==1
end
