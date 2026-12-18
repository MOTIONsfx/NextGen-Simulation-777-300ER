B777DR_backend_depIcao_out = find_dataref("Strato/777/FMC/RTE1/dep_icao_out") -- 4 characters
B777DR_backend_arrIcao_out = find_dataref("Strato/777/FMC/RTE1/arr_icao_out") -- 4 characters
B777DR_backend_depRwy_out = find_dataref("Strato/777/FMC/RTE1/dep_rnw_out") -- 3 characters

B777DR_backend_depIcao_in = {find_dataref("Strato/777/FMC/FMC_L/RTE1/dep_icao_in"), find_dataref("Strato/777/FMC/FMC_R/RTE1/dep_icao_in")}
B777DR_backend_arrIcao_in = {find_dataref("Strato/777/FMC/FMC_L/RTE1/arr_icao_in"), find_dataref("Strato/777/FMC/FMC_R/RTE1/arr_icao_in")}
B777DR_backend_repRwy_in = {find_dataref("Strato/777/FMC/FMC_L/RTE1/dep_rnw_in"), find_dataref("Strato/777/FMC/FMC_R/RTE1/dep_rnw_in")}

fmsPages["RTE1"]=createPage("RTE1")

-- The shared LEGS renderer binds the RTE 1 page, including its continuation rows.
fmsFunctionsDefs["RTE1"]={}
fmsFunctionsDefs["RTE1"]["L2"] = {"setdata", "depRwy"}
fmsFunctionsDefs["RTE1"]["R2"] = {"setdata", "flightNum"}
