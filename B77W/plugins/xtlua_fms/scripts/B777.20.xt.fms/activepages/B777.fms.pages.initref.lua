fmsPages["INITREF"]=createPage("INITREF")
fmsPages["INITREF"].getPage=function(self,pgNo,fmsID)
	local lineA="                        "
	local lineB="<APPROACH               "
--  if simDR_onGround ==1 then
    fmsFunctionsDefs["INITREF"]["L5"]={"setpage","TAKEOFF"}
    -- R6 (MAINT) intentionally left unwired: the MAINT page is not implemented,
    -- and pointing at it caused a nil-index crash on the next frame.
    lineA="<TAKEOFF                "
    lineB="<APPROACH         MAINT>;r06"
--  else
--    fmsFunctionsDefs["INITREF"]["L5"]=nil
--    fmsFunctionsDefs["INITREF"]["R6"]=nil
--  end
	return {
	"     INIT/REF INDEX     ",
	"                        ",
	"<IDENT         NAV DATA>",
	"                        ",
	"<POS               ALTN>",
	"                        ",
	"<PERF                   ",
	"                        ",
	"<THRUST LIM             ",
	"                        ",
	lineA,
	"                        ",
	lineB
	}
end

fmsFunctionsDefs["INITREF"]={}
fmsFunctionsDefs["INITREF"]["L1"]={"setpage","IDENT"}
fmsFunctionsDefs["INITREF"]["L2"]={"setpage","POSINIT"}
fmsFunctionsDefs["INITREF"]["L3"]={"setpage","PERFINIT"}
fmsFunctionsDefs["INITREF"]["L4"]={"setpage","THRUSTLIM"}
fmsFunctionsDefs["INITREF"]["L6"]={"setpage","APPROACH"}
fmsFunctionsDefs["INITREF"]["R1"]={"setpage","REFNAVDATA"}
fmsFunctionsDefs["INITREF"]["R2"]={"setpage","ALTN"}

fmsPages["INITREF"].getNumPages=function(self, fmsID)
	return 1
end
