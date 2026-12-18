-- Input identity travels with every reply so a delayed plugin callback never
-- applies an earlier flight or ground state to the current command.
local request=globalPropertyfa("Strato/777/native/v1/controls_in")
local response=globalPropertyfa("Strato/777/native/v1/controls_out")
function controlBit(v) return v and 1 or 0 end
function controlResult(index,k,fallback)
    if get(request,index)~=k+1 then set(request,k+1,index) end
    local v=get(response,index)-(k+1)*4096-1
    if v>=0 and v<4095 and v%1==0 then return v end
    return fallback
end
