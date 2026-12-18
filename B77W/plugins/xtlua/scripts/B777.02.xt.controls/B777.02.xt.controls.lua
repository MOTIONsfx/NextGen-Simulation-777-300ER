-- Generated from the local 777-300ER switch map. Array indices are zero based.
-- New cockpit controls share a command path for mouse and hardware inputs.
-- position = selected detent, pressed = physical hold, motion = OBJ travel.
local defs={
    {3,"Strato/777/cockpit/cockpit_ovhd_fire_test_cmd","moment","","fire_test","push"},
    {4,"Strato/777/controls/cargo_arm_fwd","toggle","","cargo_arm_fwd","push"},
    {5,"Strato/777/controls/cargo_arm_aft","toggle","","cargo_arm_aft","push"},
    {6,"Strato/777/controls/cargo_discharge","latch","aft4","cargo_discharge","push"},
    {7,"Strato/777/controls/apu_fire_handle","apu","","apu_fire_handle","pull"},
    {8,"Strato/777/controls/equipment_cooling","toggle","","equipment_cooling","push"},
    {9,"Strato/777/controls/gasper","toggle","","gasper","push"},
    {10,"Strato/777/controls/passenger_oxygen","latch","aft1","passenger_oxygen","push"},
    {11,"Strato/777/controls/emergency_lights","sel:2:1","aft5","emergency_lights","lever"},
    {12,"Strato/777/controls/service_interphone","toggle","","service_interphone","lever"},
    {13,"Strato/777/controls/camera_lights","generic:0","","camera_lights","lever"},
    {14,"Strato/777/controls/logo_lights","generic:1","","logo_lights","push"},
    {15,"Strato/777/controls/wing_lights","generic:2","","wing_lights","push"},
    {16,"Strato/777/controls/storm_lights","storm","","storm_lights","push"},
    {17,"Strato/777/controls/dome_lights","dimmer:0","","dome_lights","knob"},
    {18,"Strato/777/controls/master_brightness","master","","master_brightness","knob"},
    {19,"Strato/777/controls/backup_window_heat_l","toggle","","backup_window_heat_l","lever"},
    {20,"Strato/777/controls/backup_window_heat_r","toggle","","backup_window_heat_r","lever"},
    {21,"Strato/777/controls/standby_power","standby","","standby_power","lever"},
    {22,"Strato/777/controls/apu_maintenance","toggle","","apu_maintenance","lever"},
    {23,"Strato/777/controls/engine_maintenance_l","toggle","","engine_maintenance_l","lever"},
    {24,"Strato/777/controls/engine_maintenance_r","toggle","","engine_maintenance_r","lever"},
    {25,"Strato/777/controls/gnd_test","toggle","","gnd_test","lever"},
    {26,"Strato/777/controls/flight_controls_tail_l","toggle","","flight_controls_tail_l","lever"},
    {27,"Strato/777/controls/flight_controls_wing_l","toggle","","flight_controls_wing_l","lever"},
    {28,"Strato/777/controls/flight_controls_tail_c","toggle","","flight_controls_tail_c","lever"},
    {29,"Strato/777/controls/flight_controls_wing_c","toggle","","flight_controls_wing_c","lever"},
    {30,"Strato/777/controls/flight_controls_tail_r","toggle","","flight_controls_tail_r","lever"},
    {31,"Strato/777/controls/flight_controls_wing_r","toggle","","flight_controls_wing_r","lever"},
    {32,"Strato/777/controls/cargo_temp_fwd","sel:2:1","","cargo_temp_fwd","knob"},
    {33,"Strato/777/controls/cargo_temp_aft","sel:2:1","","cargo_temp_aft","knob"},
    {34,"Strato/777/controls/cvr_test","moment","","cvr_test","push"},
    {35,"Strato/777/controls/cvr_erase","moment","","cvr_erase","push"},
    {36,"Strato/777/controls/efis_data_cap","toggle","","efis_data_cap","push"},
    {37,"Strato/777/controls/efis_pos_cap","toggle","","efis_pos_cap","push"},
    {38,"Strato/777/controls/efis_data_fo","toggle","","efis_data_fo","push"},
    {39,"Strato/777/controls/efis_pos_fo","toggle","","efis_pos_fo","push"},
    {40,"Strato/777/controls/display_l_inbd","display","","display_l_inbd","push"},
    {41,"Strato/777/controls/display_lower","display","","display_lower","push"},
    {42,"Strato/777/controls/display_r_inbd","display","","display_r_inbd","push"},
    {43,"Strato/777/controls/display_comm","display","","display_comm","push"},
    {44,"Strato/777/controls/display_nav","display","","display_nav","push"},
    {45,"Strato/777/controls/clock_cap","once:sim/instruments/timer_start_stop","","clock_cap","push"},
    {46,"Strato/777/controls/mic_cap","moment","","mic_cap","push"},
    {47,"Strato/777/controls/map_light_cap","dimmer:1","","map_light_cap","knob"},
    {48,"Strato/777/controls/nav_source_cap","toggle","","nav_source_cap","push"},
    {49,"Strato/777/controls/display_control_source_cap","toggle","","display_control_source_cap","push"},
    {50,"Strato/777/controls/air_data_source_cap","toggle","","air_data_source_cap","push"},
    {51,"Strato/777/controls/inboard_display_cap","sel:3:1","","inboard_display_cap","knob"},
    {52,"Strato/777/controls/clock_fo","once:sim/instruments/timer_start_stop","","clock_fo","push"},
    {53,"Strato/777/controls/mic_fo","moment","","mic_fo","push"},
    {54,"Strato/777/controls/map_light_fo","dimmer:2","","map_light_fo","knob"},
    {55,"Strato/777/controls/nav_source_fo","toggle","","nav_source_fo","push"},
    {56,"Strato/777/controls/display_control_source_fo","toggle","","display_control_source_fo","push"},
    {57,"Strato/777/controls/air_data_source_fo","toggle","","air_data_source_fo","push"},
    {58,"Strato/777/controls/inboard_display_fo","sel:3:1","","inboard_display_fo","knob"},
    {59,"Strato/777/controls/gs_inhibit","toggle","","gs_inhibit","push"},
    {60,"Strato/777/controls/flap_override","toggle","main1","flap_override","push"},
    {61,"Strato/777/controls/gear_override","toggle","main2","gear_override","push"},
    {62,"Strato/777/controls/terrain_override","toggle","main3","terrain_override","push"},
    {63,"Strato/777/controls/heading_ref","toggle","main0","heading_ref","push"},
    {64,"Strato/777/controls/display_cancel","moment","","display_cancel","push"},
    {65,"Strato/777/controls/eicas_event_record","moment","","eicas_event_record","push"},
    {66,"Strato/777/controls/speedbrake","pair:sim/flight_controls/speed_brakes_up_one:sim/flight_controls/speed_brakes_down_one","","speedbrake","speedbrake"},
    {67,"Strato/777/controls/flaps","pair:sim/flight_controls/flaps_down:sim/flight_controls/flaps_up","","flaps","original"},
    {68,"Strato/777/controls/fire_handle_left","fire:left","","fire_handle_left","pull"},
    {69,"Strato/777/controls/fire_handle_right","fire:right","","fire_handle_right","pull"},
    {70,"Strato/777/controls/cursor_capt_lower","group:cursor_capt","","cursor_capt_lower","push"},
    {71,"Strato/777/controls/cursor_capt_inbd","group:cursor_capt","","cursor_capt_inbd","push"},
    {72,"Strato/777/controls/cursor_capt_side","group:cursor_capt","","cursor_capt_side","push"},
    {73,"Strato/777/controls/cursor_fo_lower","group:cursor_fo","","cursor_fo_lower","push"},
    {74,"Strato/777/controls/cursor_fo_inbd","group:cursor_fo","","cursor_fo_inbd","push"},
    {75,"Strato/777/controls/cursor_fo_side","group:cursor_fo","","cursor_fo_side","push"},
    {76,"Strato/777/controls/tune_l_vhf_l","radio:l:vhf_l","","tune_l_vhf_l","push"},
    {77,"Strato/777/controls/tune_l_vhf_c","radio:l:vhf_c","","tune_l_vhf_c","push"},
    {78,"Strato/777/controls/tune_l_vhf_r","radio:l:vhf_r","","tune_l_vhf_r","push"},
    {79,"Strato/777/controls/tune_l_hf_l","radio:l:hf_l","","tune_l_hf_l","push"},
    {80,"Strato/777/controls/tune_l_am","radio:l:am","","tune_l_am","push"},
    {81,"Strato/777/controls/tune_l_hf_r","radio:l:hf_r","","tune_l_hf_r","push"},
    {82,"Strato/777/controls/radio_off_l","radiooff:l","","radio_off_l","push"},
    {83,"Strato/777/controls/hf_sens_l","sel:10:5","","hf_sens_l","knob"},
    {84,"Strato/777/controls/mic_l_vhf_l","mic:l:vhf_l","","mic_l_vhf_l","push"},
    {85,"Strato/777/controls/mic_l_vhf_c","mic:l:vhf_c","","mic_l_vhf_c","push"},
    {86,"Strato/777/controls/volume_l_vhf_c","volume:vhf_c","","volume_l_vhf_c","knob"},
    {87,"Strato/777/controls/mic_l_vhf_r","mic:l:vhf_r","","mic_l_vhf_r","push"},
    {88,"Strato/777/controls/mic_l_flt","mic:l:flt","","mic_l_flt","push"},
    {89,"Strato/777/controls/volume_l_flt","volume:flt","","volume_l_flt","knob"},
    {90,"Strato/777/controls/mic_l_cab","mic:l:cab","","mic_l_cab","push"},
    {91,"Strato/777/controls/volume_l_cab","volume:cab","","volume_l_cab","knob"},
    {92,"Strato/777/controls/mic_l_pa","mic:l:pa","","mic_l_pa","push"},
    {93,"Strato/777/controls/volume_l_pa","volume:pa","","volume_l_pa","knob"},
    {94,"Strato/777/controls/mic_l_hf_l","mic:l:hf_l","","mic_l_hf_l","push"},
    {95,"Strato/777/controls/volume_l_hf_l","volume:hf_l","","volume_l_hf_l","knob"},
    {96,"Strato/777/controls/mic_l_hf_r","mic:l:hf_r","","mic_l_hf_r","push"},
    {97,"Strato/777/controls/volume_l_hf_r","volume:hf_r","","volume_l_hf_r","knob"},
    {98,"Strato/777/controls/mic_l_sat_1","mic:l:sat_1","","mic_l_sat_1","push"},
    {99,"Strato/777/controls/volume_l_sat_1","volume:sat_1","","volume_l_sat_1","knob"},
    {100,"Strato/777/controls/mic_l_sat_2","mic:l:sat_2","","mic_l_sat_2","push"},
    {101,"Strato/777/controls/volume_l_sat_2","volume:sat_2","","volume_l_sat_2","knob"},
    {102,"Strato/777/controls/mic_int_l","sel:2:1","","mic_int_l","lever"},
    {103,"Strato/777/controls/nav_l_vor","nav:vor","","nav_l_vor","knob"},
    {104,"Strato/777/controls/nav_l_adf","nav:adf","","nav_l_adf","knob"},
    {105,"Strato/777/controls/nav_l_mkr","nav:mkr","","nav_l_mkr","knob"},
    {106,"Strato/777/controls/tune_r_vhf_l","radio:r:vhf_l","","tune_r_vhf_l","push"},
    {107,"Strato/777/controls/tune_r_vhf_c","radio:r:vhf_c","","tune_r_vhf_c","push"},
    {108,"Strato/777/controls/tune_r_vhf_r","radio:r:vhf_r","","tune_r_vhf_r","push"},
    {109,"Strato/777/controls/tune_r_hf_l","radio:r:hf_l","","tune_r_hf_l","push"},
    {110,"Strato/777/controls/tune_r_am","radio:r:am","","tune_r_am","push"},
    {111,"Strato/777/controls/tune_r_hf_r","radio:r:hf_r","","tune_r_hf_r","push"},
    {112,"Strato/777/controls/radio_off_r","radiooff:r","","radio_off_r","push"},
    {113,"Strato/777/controls/hf_sens_r","sel:10:5","","hf_sens_r","knob"},
    {114,"Strato/777/controls/mic_r_vhf_l","mic:r:vhf_l","","mic_r_vhf_l","push"},
    {115,"Strato/777/controls/volume_r_vhf_l","volume:vhf_l","","volume_r_vhf_l","knob"},
    {116,"Strato/777/controls/mic_r_vhf_c","mic:r:vhf_c","","mic_r_vhf_c","push"},
    {117,"Strato/777/controls/volume_r_vhf_c","volume:vhf_c","","volume_r_vhf_c","knob"},
    {118,"Strato/777/controls/mic_r_vhf_r","mic:r:vhf_r","","mic_r_vhf_r","push"},
    {119,"Strato/777/controls/volume_r_vhf_r","volume:vhf_r","","volume_r_vhf_r","knob"},
    {120,"Strato/777/controls/mic_r_flt","mic:r:flt","","mic_r_flt","push"},
    {121,"Strato/777/controls/volume_r_flt","volume:flt","","volume_r_flt","knob"},
    {122,"Strato/777/controls/mic_r_cab","mic:r:cab","","mic_r_cab","push"},
    {123,"Strato/777/controls/volume_r_cab","volume:cab","","volume_r_cab","knob"},
    {124,"Strato/777/controls/mic_r_pa","mic:r:pa","","mic_r_pa","push"},
    {125,"Strato/777/controls/volume_r_pa","volume:pa","","volume_r_pa","knob"},
    {126,"Strato/777/controls/mic_r_hf_l","mic:r:hf_l","","mic_r_hf_l","push"},
    {127,"Strato/777/controls/volume_r_hf_l","volume:hf_l","","volume_r_hf_l","knob"},
    {128,"Strato/777/controls/mic_r_hf_r","mic:r:hf_r","","mic_r_hf_r","push"},
    {129,"Strato/777/controls/volume_r_hf_r","volume:hf_r","","volume_r_hf_r","knob"},
    {130,"Strato/777/controls/mic_r_sat_1","mic:r:sat_1","","mic_r_sat_1","push"},
    {131,"Strato/777/controls/volume_r_sat_1","volume:sat_1","","volume_r_sat_1","knob"},
    {132,"Strato/777/controls/mic_r_sat_2","mic:r:sat_2","","mic_r_sat_2","push"},
    {133,"Strato/777/controls/volume_r_sat_2","volume:sat_2","","volume_r_sat_2","knob"},
    {134,"Strato/777/controls/mic_int_r","sel:2:1","","mic_int_r","lever"},
    {135,"Strato/777/controls/nav_r_vor","nav:vor","","nav_r_vor","knob"},
    {136,"Strato/777/controls/nav_r_adf","nav:adf","","nav_r_adf","knob"},
    {137,"Strato/777/controls/nav_r_mkr","nav:mkr","","nav_r_mkr","knob"},
    {138,"Strato/777/controls/tune_c_vhf_l","radio:c:vhf_l","","tune_c_vhf_l","push"},
    {139,"Strato/777/controls/tune_c_vhf_c","radio:c:vhf_c","","tune_c_vhf_c","push"},
    {140,"Strato/777/controls/tune_c_vhf_r","radio:c:vhf_r","","tune_c_vhf_r","push"},
    {141,"Strato/777/controls/tune_c_hf_l","radio:c:hf_l","","tune_c_hf_l","push"},
    {142,"Strato/777/controls/tune_c_am","radio:c:am","","tune_c_am","push"},
    {143,"Strato/777/controls/tune_c_hf_r","radio:c:hf_r","","tune_c_hf_r","push"},
    {144,"Strato/777/controls/radio_off_c","radiooff:c","","radio_off_c","push"},
    {145,"Strato/777/controls/hf_sens_c","sel:10:5","","hf_sens_c","knob"},
    {146,"Strato/777/controls/radio_swap_c","swap","","radio_swap_c","push"},
    {147,"Strato/777/controls/radio_tune_c","tuning","","radio_tune_c","knob"},
    {148,"Strato/777/controls/mic_c_vhf_l","mic:c:vhf_l","","mic_c_vhf_l","push"},
    {149,"Strato/777/controls/volume_c_vhf_l","volume:vhf_l","","volume_c_vhf_l","knob"},
    {150,"Strato/777/controls/mic_c_vhf_c","mic:c:vhf_c","","mic_c_vhf_c","push"},
    {151,"Strato/777/controls/volume_c_vhf_c","volume:vhf_c","","volume_c_vhf_c","knob"},
    {152,"Strato/777/controls/mic_c_vhf_r","mic:c:vhf_r","","mic_c_vhf_r","push"},
    {153,"Strato/777/controls/volume_c_vhf_r","volume:vhf_r","","volume_c_vhf_r","knob"},
    {154,"Strato/777/controls/mic_c_flt","mic:c:flt","","mic_c_flt","push"},
    {155,"Strato/777/controls/volume_c_flt","volume:flt","","volume_c_flt","knob"},
    {156,"Strato/777/controls/mic_c_cab","mic:c:cab","","mic_c_cab","push"},
    {157,"Strato/777/controls/volume_c_cab","volume:cab","","volume_c_cab","knob"},
    {158,"Strato/777/controls/mic_c_pa","mic:c:pa","","mic_c_pa","push"},
    {159,"Strato/777/controls/volume_c_pa","volume:pa","","volume_c_pa","knob"},
    {160,"Strato/777/controls/mic_c_hf_l","mic:c:hf_l","","mic_c_hf_l","push"},
    {161,"Strato/777/controls/volume_c_hf_l","volume:hf_l","","volume_c_hf_l","knob"},
    {162,"Strato/777/controls/mic_c_hf_r","mic:c:hf_r","","mic_c_hf_r","push"},
    {163,"Strato/777/controls/volume_c_hf_r","volume:hf_r","","volume_c_hf_r","knob"},
    {164,"Strato/777/controls/mic_c_sat_1","mic:c:sat_1","","mic_c_sat_1","push"},
    {165,"Strato/777/controls/volume_c_sat_1","volume:sat_1","","volume_c_sat_1","knob"},
    {166,"Strato/777/controls/mic_c_sat_2","mic:c:sat_2","","mic_c_sat_2","push"},
    {167,"Strato/777/controls/volume_c_sat_2","volume:sat_2","","volume_c_sat_2","knob"},
    {168,"Strato/777/controls/mic_int_c","sel:2:1","","mic_int_c","lever"},
    {169,"Strato/777/controls/nav_c_vor","nav:vor","","nav_c_vor","knob"},
    {170,"Strato/777/controls/nav_c_adf","nav:adf","","nav_c_adf","knob"},
    {171,"Strato/777/controls/nav_c_mkr","nav:mkr","","nav_c_mkr","knob"},
    {172,"Strato/777/controls/traffic_level_l","sel:2:1","","traffic_level_l","knob"},
    {173,"Strato/777/controls/traffic_alt_l","toggle","","traffic_alt_l","knob"},
    {174,"Strato/777/controls/traffic_level_r","sel:2:1","","traffic_level_r","knob"},
    {175,"Strato/777/controls/traffic_alt_r","toggle","","traffic_alt_r","knob"},
    {176,"Strato/777/controls/alt_source","toggle","","alt_source","knob"},
    {177,"Strato/777/controls/atc_source","toggle","","atc_source","knob"},
    {178,"Strato/777/controls/transponder_mode","xpdr","","transponder_mode","knob"},
    {179,"Strato/777/controls/datalink_accept_capt","moment","","datalink_accept_capt","push"},
    {180,"Strato/777/controls/datalink_cancel_capt","moment","","datalink_cancel_capt","push"},
    {181,"Strato/777/controls/datalink_reject_capt","moment","","datalink_reject_capt","push"},
    {182,"Strato/777/controls/datalink_accept_fo","moment","","datalink_accept_fo","push"},
    {183,"Strato/777/controls/datalink_cancel_fo","moment","","datalink_cancel_fo","push"},
    {184,"Strato/777/controls/datalink_reject_fo","moment","","datalink_reject_fo","push"},
    {185,"Strato/777/controls/evac_command","toggle","ctr3","evac_command","lever"},
    {186,"Strato/777/controls/evac_test","moment","","evac_test","push"},
    {187,"Strato/777/controls/evac_horn_shutoff","moment","","evac_horn_shutoff","push"},
    {188,"Strato/777/controls/floor_lights","sel:2:0","","floor_lights","lever"},
    {189,"Strato/777/controls/observer_audio","sel:2:1","","observer_audio","knob"},
    {190,"Strato/777/controls/observer_audio_aft","sel:2:1","","observer_audio_aft","knob"},
    {191,"Strato/777/controls/flight_deck_door","toggle","","flight_deck_door","push"},
    {192,"Strato/777/controls/standby_compass_slew","moment","","standby_compass_slew","push"},
    {193,"Strato/777/controls/standby_compass_reset","moment","","standby_compass_reset","push"},
    {194,"Strato/777/controls/standby_compass_test","moment","","standby_compass_test","push"},
    {195,"Strato/777/controls/radar_l_transfer","wx:l:transfer","","radar_l_transfer","push"},
    {196,"Strato/777/controls/radar_l_wx","wx:l:wx","","radar_l_wx","push"},
    {197,"Strato/777/controls/radar_l_wxt","wx:l:wxt","","radar_l_wxt","push"},
    {198,"Strato/777/controls/radar_l_map","wx:l:map","","radar_l_map","push"},
    {199,"Strato/777/controls/radar_l_gcs","wx:l:gcs","","radar_l_gcs","push"},
    {200,"Strato/777/controls/radar_r_transfer","wx:r:transfer","","radar_r_transfer","push"},
    {201,"Strato/777/controls/radar_r_wx","wx:r:wx","","radar_r_wx","push"},
    {202,"Strato/777/controls/radar_r_wxt","wx:r:wxt","","radar_r_wxt","push"},
    {203,"Strato/777/controls/radar_r_map","wx:r:map","","radar_r_map","push"},
    {204,"Strato/777/controls/radar_r_gcs","wx:r:gcs","","radar_r_gcs","push"},
    {205,"Strato/777/controls/radar_auto","wx:both:auto","","radar_auto","push"},
    {206,"Strato/777/controls/radar_cr","wx:both:cr","","radar_cr","push"},
    {207,"Strato/777/controls/radar_test","wx:both:test","","radar_test","push"},
    {208,"Strato/777/controls/radar_tilt_l","wxknob:l:tilt","","radar_tilt_l","knob"},
    {209,"Strato/777/controls/radar_gain_l","wxknob:l:gain","","radar_gain_l","knob"},
    {210,"Strato/777/controls/radar_tilt_r","wxknob:r:tilt","","radar_tilt_r","knob"},
    {211,"Strato/777/controls/radar_gain_r","wxknob:r:gain","","radar_gain_r","knob"},
    {212,"Strato/B777/fms2/alphanum_key/A","watch:Strato/B777/fms2/alphanum_key/A","","key_212","key"},
    {213,"Strato/B777/fms2/alphanum_key/F","watch:Strato/B777/fms2/alphanum_key/F","","key_213","key"},
    {214,"Strato/B777/fms2/alphanum_key/K","watch:Strato/B777/fms2/alphanum_key/K","","key_214","key"},
    {215,"Strato/B777/fms2/alphanum_key/P","watch:Strato/B777/fms2/alphanum_key/P","","key_215","key"},
    {216,"Strato/B777/fms2/alphanum_key/U","watch:Strato/B777/fms2/alphanum_key/U","","key_216","key"},
    {217,"Strato/B777/fms3/alphanum_key/Z","watch:Strato/B777/fms3/alphanum_key/Z","","key_217","key"},
    {218,"Strato/B777/fms3/alphanum_key/U","watch:Strato/B777/fms3/alphanum_key/U","","key_218","key"},
    {219,"Strato/B777/fms3/alphanum_key/P","watch:Strato/B777/fms3/alphanum_key/P","","key_219","key"},
    {220,"Strato/B777/fms3/alphanum_key/K","watch:Strato/B777/fms3/alphanum_key/K","","key_220","key"},
    {221,"Strato/B777/fms3/alphanum_key/F","watch:Strato/B777/fms3/alphanum_key/F","","key_221","key"},
    {222,"Strato/B777/fms3/alphanum_key/A","watch:Strato/B777/fms3/alphanum_key/A","","key_222","key"},
    {223,"Strato/B777/fms2/alphanum_key/Z","watch:Strato/B777/fms2/alphanum_key/Z","","key_223","key"},
    {224,"Strato/B777/fms1/alphanum_key/Z","watch:Strato/B777/fms1/alphanum_key/Z","","key_224","key"},
    {225,"Strato/B777/fms1/alphanum_key/U","watch:Strato/B777/fms1/alphanum_key/U","","key_225","key"},
    {226,"Strato/B777/fms1/alphanum_key/P","watch:Strato/B777/fms1/alphanum_key/P","","key_226","key"},
    {227,"Strato/B777/fms1/alphanum_key/K","watch:Strato/B777/fms1/alphanum_key/K","","key_227","key"},
    {228,"Strato/B777/fms1/alphanum_key/F","watch:Strato/B777/fms1/alphanum_key/F","","key_228","key"},
    {229,"Strato/B777/fms1/alphanum_key/A","watch:Strato/B777/fms1/alphanum_key/A","","key_229","key"},
    {230,"Strato/B777/fms2/alphanum_key/B","watch:Strato/B777/fms2/alphanum_key/B","","key_230","key"},
    {231,"Strato/B777/fms2/alphanum_key/C","watch:Strato/B777/fms2/alphanum_key/C","","key_231","key"},
    {232,"Strato/B777/fms2/alphanum_key/D","watch:Strato/B777/fms2/alphanum_key/D","","key_232","key"},
    {233,"Strato/B777/fms2/alphanum_key/E","watch:Strato/B777/fms2/alphanum_key/E","","key_233","key"},
    {234,"Strato/B777/fms2/alphanum_key/J","watch:Strato/B777/fms2/alphanum_key/J","","key_234","key"},
    {235,"Strato/B777/fms2/alphanum_key/I","watch:Strato/B777/fms2/alphanum_key/I","","key_235","key"},
    {236,"Strato/B777/fms2/alphanum_key/H","watch:Strato/B777/fms2/alphanum_key/H","","key_236","key"},
    {237,"Strato/B777/fms2/alphanum_key/G","watch:Strato/B777/fms2/alphanum_key/G","","key_237","key"},
    {238,"Strato/B777/fms2/alphanum_key/L","watch:Strato/B777/fms2/alphanum_key/L","","key_238","key"},
    {239,"Strato/B777/fms2/alphanum_key/M","watch:Strato/B777/fms2/alphanum_key/M","","key_239","key"},
    {240,"Strato/B777/fms2/alphanum_key/N","watch:Strato/B777/fms2/alphanum_key/N","","key_240","key"},
    {241,"Strato/B777/fms2/alphanum_key/O","watch:Strato/B777/fms2/alphanum_key/O","","key_241","key"},
    {242,"Strato/B777/fms2/alphanum_key/T","watch:Strato/B777/fms2/alphanum_key/T","","key_242","key"},
    {243,"Strato/B777/fms2/alphanum_key/S","watch:Strato/B777/fms2/alphanum_key/S","","key_243","key"},
    {244,"Strato/B777/fms2/alphanum_key/R","watch:Strato/B777/fms2/alphanum_key/R","","key_244","key"},
    {245,"Strato/B777/fms2/alphanum_key/Q","watch:Strato/B777/fms2/alphanum_key/Q","","key_245","key"},
    {246,"Strato/B777/fms2/alphanum_key/V","watch:Strato/B777/fms2/alphanum_key/V","","key_246","key"},
    {247,"Strato/B777/fms2/alphanum_key/W","watch:Strato/B777/fms2/alphanum_key/W","","key_247","key"},
    {248,"Strato/B777/fms2/alphanum_key/X","watch:Strato/B777/fms2/alphanum_key/X","","key_248","key"},
    {249,"Strato/B777/fms2/alphanum_key/Y","watch:Strato/B777/fms2/alphanum_key/Y","","key_249","key"},
    {250,"Strato/B777/fms2/key/clear","watch:Strato/B777/fms2/key/clear","","key_250","key"},
    {251,"Strato/B777/fms2/key/slash","watch:Strato/B777/fms2/key/slash","","key_251","key"},
    {252,"Strato/B777/fms2/key/delete","watch:Strato/B777/fms2/key/delete","","key_252","key"},
    {253,"Strato/B777/fms3/key/space","watch:Strato/B777/fms3/key/space","","key_253","key"},
    {254,"Strato/B777/fms3/key/delete","watch:Strato/B777/fms3/key/delete","","key_254","key"},
    {255,"Strato/B777/fms3/key/slash","watch:Strato/B777/fms3/key/slash","","key_255","key"},
    {256,"Strato/B777/fms3/key/clear","watch:Strato/B777/fms3/key/clear","","key_256","key"},
    {257,"Strato/B777/fms3/alphanum_key/Y","watch:Strato/B777/fms3/alphanum_key/Y","","key_257","key"},
    {258,"Strato/B777/fms3/alphanum_key/X","watch:Strato/B777/fms3/alphanum_key/X","","key_258","key"},
    {259,"Strato/B777/fms3/alphanum_key/W","watch:Strato/B777/fms3/alphanum_key/W","","key_259","key"},
    {260,"Strato/B777/fms3/alphanum_key/V","watch:Strato/B777/fms3/alphanum_key/V","","key_260","key"},
    {261,"Strato/B777/fms3/alphanum_key/Q","watch:Strato/B777/fms3/alphanum_key/Q","","key_261","key"},
    {262,"Strato/B777/fms3/alphanum_key/R","watch:Strato/B777/fms3/alphanum_key/R","","key_262","key"},
    {263,"Strato/B777/fms3/alphanum_key/S","watch:Strato/B777/fms3/alphanum_key/S","","key_263","key"},
    {264,"Strato/B777/fms3/alphanum_key/T","watch:Strato/B777/fms3/alphanum_key/T","","key_264","key"},
    {265,"Strato/B777/fms3/alphanum_key/O","watch:Strato/B777/fms3/alphanum_key/O","","key_265","key"},
    {266,"Strato/B777/fms3/alphanum_key/N","watch:Strato/B777/fms3/alphanum_key/N","","key_266","key"},
    {267,"Strato/B777/fms3/alphanum_key/M","watch:Strato/B777/fms3/alphanum_key/M","","key_267","key"},
    {268,"Strato/B777/fms3/alphanum_key/L","watch:Strato/B777/fms3/alphanum_key/L","","key_268","key"},
    {269,"Strato/B777/fms3/alphanum_key/G","watch:Strato/B777/fms3/alphanum_key/G","","key_269","key"},
    {270,"Strato/B777/fms3/alphanum_key/H","watch:Strato/B777/fms3/alphanum_key/H","","key_270","key"},
    {271,"Strato/B777/fms3/alphanum_key/I","watch:Strato/B777/fms3/alphanum_key/I","","key_271","key"},
    {272,"Strato/B777/fms3/alphanum_key/J","watch:Strato/B777/fms3/alphanum_key/J","","key_272","key"},
    {273,"Strato/B777/fms3/alphanum_key/E","watch:Strato/B777/fms3/alphanum_key/E","","key_273","key"},
    {274,"Strato/B777/fms3/alphanum_key/D","watch:Strato/B777/fms3/alphanum_key/D","","key_274","key"},
    {275,"Strato/B777/fms3/alphanum_key/C","watch:Strato/B777/fms3/alphanum_key/C","","key_275","key"},
    {276,"Strato/B777/fms3/alphanum_key/B","watch:Strato/B777/fms3/alphanum_key/B","","key_276","key"},
    {277,"Strato/B777/fms2/key/space","watch:Strato/B777/fms2/key/space","","key_277","key"},
    {278,"Strato/B777/fms1/key/space","watch:Strato/B777/fms1/key/space","","key_278","key"},
    {279,"Strato/B777/fms1/key/delete","watch:Strato/B777/fms1/key/delete","","key_279","key"},
    {280,"Strato/B777/fms1/key/slash","watch:Strato/B777/fms1/key/slash","","key_280","key"},
    {281,"Strato/B777/fms1/key/clear","watch:Strato/B777/fms1/key/clear","","key_281","key"},
    {282,"Strato/B777/fms1/alphanum_key/Y","watch:Strato/B777/fms1/alphanum_key/Y","","key_282","key"},
    {283,"Strato/B777/fms1/alphanum_key/X","watch:Strato/B777/fms1/alphanum_key/X","","key_283","key"},
    {284,"Strato/B777/fms1/alphanum_key/W","watch:Strato/B777/fms1/alphanum_key/W","","key_284","key"},
    {285,"Strato/B777/fms1/alphanum_key/V","watch:Strato/B777/fms1/alphanum_key/V","","key_285","key"},
    {286,"Strato/B777/fms1/alphanum_key/Q","watch:Strato/B777/fms1/alphanum_key/Q","","key_286","key"},
    {287,"Strato/B777/fms1/alphanum_key/R","watch:Strato/B777/fms1/alphanum_key/R","","key_287","key"},
    {288,"Strato/B777/fms1/alphanum_key/S","watch:Strato/B777/fms1/alphanum_key/S","","key_288","key"},
    {289,"Strato/B777/fms1/alphanum_key/T","watch:Strato/B777/fms1/alphanum_key/T","","key_289","key"},
    {290,"Strato/B777/fms1/alphanum_key/O","watch:Strato/B777/fms1/alphanum_key/O","","key_290","key"},
    {291,"Strato/B777/fms1/alphanum_key/N","watch:Strato/B777/fms1/alphanum_key/N","","key_291","key"},
    {292,"Strato/B777/fms1/alphanum_key/M","watch:Strato/B777/fms1/alphanum_key/M","","key_292","key"},
    {293,"Strato/B777/fms1/alphanum_key/L","watch:Strato/B777/fms1/alphanum_key/L","","key_293","key"},
    {294,"Strato/B777/fms1/alphanum_key/G","watch:Strato/B777/fms1/alphanum_key/G","","key_294","key"},
    {295,"Strato/B777/fms1/alphanum_key/H","watch:Strato/B777/fms1/alphanum_key/H","","key_295","key"},
    {296,"Strato/B777/fms1/alphanum_key/I","watch:Strato/B777/fms1/alphanum_key/I","","key_296","key"},
    {297,"Strato/B777/fms1/alphanum_key/J","watch:Strato/B777/fms1/alphanum_key/J","","key_297","key"},
    {298,"Strato/B777/fms1/alphanum_key/E","watch:Strato/B777/fms1/alphanum_key/E","","key_298","key"},
    {299,"Strato/B777/fms1/alphanum_key/D","watch:Strato/B777/fms1/alphanum_key/D","","key_299","key"},
    {300,"Strato/B777/fms1/alphanum_key/C","watch:Strato/B777/fms1/alphanum_key/C","","key_300","key"},
    {301,"Strato/B777/fms1/alphanum_key/B","watch:Strato/B777/fms1/alphanum_key/B","","key_301","key"},
    {302,"Strato/777/controls/radio_swap_r","swap:r","","key_302","key"},
    {303,"Strato/777/controls/radio_swap_l","swap:l","","key_303","key"},
    {304,"Strato/B777/fms3/key/minus","watch:Strato/B777/fms3/key/minus","","key_304","key"},
    {305,"Strato/B777/fms3/alphanum_key/0","watch:Strato/B777/fms3/alphanum_key/0","","key_305","key"},
    {306,"Strato/B777/fms3/key/period","watch:Strato/B777/fms3/key/period","","key_306","key"},
    {307,"Strato/B777/fms3/alphanum_key/9","watch:Strato/B777/fms3/alphanum_key/9","","key_307","key"},
    {308,"Strato/777/efis_mtrs_capt","watch:Strato/777/efis_mtrs_capt","","key_308","key"},
    {309,"Strato/777/minimums_rst_capt","watch:Strato/777/minimums_rst_capt","","key_309","key"},
    {310,"Strato/B777/fms3/alphanum_key/8","watch:Strato/B777/fms3/alphanum_key/8","","key_310","key"},
    {311,"Strato/B777/fms3/alphanum_key/7","watch:Strato/B777/fms3/alphanum_key/7","","key_311","key"},
    {312,"Strato/B777/fms3/alphanum_key/6","watch:Strato/B777/fms3/alphanum_key/6","","key_312","key"},
    {313,"Strato/B777/fms3/alphanum_key/5","watch:Strato/B777/fms3/alphanum_key/5","","key_313","key"},
    {314,"Strato/B777/fms3/alphanum_key/4","watch:Strato/B777/fms3/alphanum_key/4","","key_314","key"},
    {315,"Strato/B777/fms3/alphanum_key/1","watch:Strato/B777/fms3/alphanum_key/1","","key_315","key"},
    {316,"Strato/B777/fms3/alphanum_key/2","watch:Strato/B777/fms3/alphanum_key/2","","key_316","key"},
    {317,"Strato/B777/fms3/alphanum_key/3","watch:Strato/B777/fms3/alphanum_key/3","","key_317","key"},
    {318,"Strato/777/altm_baro_rst_capt","watch:Strato/777/altm_baro_rst_capt","","key_318","key"},
    {319,"Strato/777/button_switch/efis/tfc","watch:Strato/777/button_switch/efis/tfc","","key_319","key"},
    {320,"Strato/B777/fms2/key/minus","watch:Strato/B777/fms2/key/minus","","key_320","key"},
    {321,"Strato/B777/fms2/alphanum_key/0","watch:Strato/B777/fms2/alphanum_key/0","","key_321","key"},
    {322,"Strato/B777/fms2/key/period","watch:Strato/B777/fms2/key/period","","key_322","key"},
    {323,"Strato/B777/fms2/alphanum_key/9","watch:Strato/B777/fms2/alphanum_key/9","","key_323","key"},
    {324,"Strato/B777/fms2/alphanum_key/8","watch:Strato/B777/fms2/alphanum_key/8","","key_324","key"},
    {325,"Strato/B777/fms2/alphanum_key/7","watch:Strato/B777/fms2/alphanum_key/7","","key_325","key"},
    {326,"Strato/B777/fms2/alphanum_key/6","watch:Strato/B777/fms2/alphanum_key/6","","key_326","key"},
    {327,"Strato/B777/fms2/alphanum_key/5","watch:Strato/B777/fms2/alphanum_key/5","","key_327","key"},
    {328,"Strato/B777/fms2/alphanum_key/4","watch:Strato/B777/fms2/alphanum_key/4","","key_328","key"},
    {329,"Strato/B777/fms2/alphanum_key/1","watch:Strato/B777/fms2/alphanum_key/1","","key_329","key"},
    {330,"Strato/B777/fms2/alphanum_key/2","watch:Strato/B777/fms2/alphanum_key/2","","key_330","key"},
    {331,"Strato/B777/fms2/alphanum_key/3","watch:Strato/B777/fms2/alphanum_key/3","","key_331","key"},
    {332,"Strato/B777/fms1/alphanum_key/3","watch:Strato/B777/fms1/alphanum_key/3","","key_332","key"},
    {333,"Strato/B777/fms1/alphanum_key/2","watch:Strato/B777/fms1/alphanum_key/2","","key_333","key"},
    {334,"Strato/B777/fms1/alphanum_key/1","watch:Strato/B777/fms1/alphanum_key/1","","key_334","key"},
    {335,"Strato/B777/fms1/alphanum_key/4","watch:Strato/B777/fms1/alphanum_key/4","","key_335","key"},
    {336,"Strato/B777/fms1/alphanum_key/5","watch:Strato/B777/fms1/alphanum_key/5","","key_336","key"},
    {337,"Strato/B777/fms1/alphanum_key/6","watch:Strato/B777/fms1/alphanum_key/6","","key_337","key"},
    {338,"Strato/B777/fms1/alphanum_key/7","watch:Strato/B777/fms1/alphanum_key/7","","key_338","key"},
    {339,"Strato/B777/fms1/alphanum_key/8","watch:Strato/B777/fms1/alphanum_key/8","","key_339","key"},
    {340,"Strato/B777/fms1/alphanum_key/9","watch:Strato/B777/fms1/alphanum_key/9","","key_340","key"},
    {341,"Strato/B777/fms1/key/period","watch:Strato/B777/fms1/key/period","","key_341","key"},
    {342,"Strato/B777/fms1/alphanum_key/0","watch:Strato/B777/fms1/alphanum_key/0","","key_342","key"},
    {343,"Strato/B777/fms1/key/minus","watch:Strato/B777/fms1/key/minus","","key_343","key"},
    {344,"Strato/777/minimums_rst_fo","watch:Strato/777/minimums_rst_fo","","key_344","key"},
    {345,"Strato/777/efis_mtrs_fo","watch:Strato/777/efis_mtrs_fo","","key_345","key"},
    {346,"Strato/777/button_switch/efis/tfc_fo","watch:Strato/777/button_switch/efis/tfc_fo","","key_346","key"},
    {347,"Strato/777/altm_baro_rst_fo","watch:Strato/777/altm_baro_rst_fo","","key_347","key"},
    {348,"Strato/777/button_switch/efis/lEicas/rcl","watch:Strato/777/button_switch/efis/lEicas/rcl","","key_348","key"},
    {349,"Strato/B777/fms1/func_key/initref","watch:Strato/B777/fms1/func_key/initref","","key_349","key"},
    {350,"Strato/B777/fms1/ls_key/L5","watch:Strato/B777/fms1/ls_key/L5","","key_350","key"},
    {351,"Strato/B777/fms1/ls_key/L4","watch:Strato/B777/fms1/ls_key/L4","","key_351","key"},
    {352,"Strato/B777/fms1/ls_key/L3","watch:Strato/B777/fms1/ls_key/L3","","key_352","key"},
    {353,"Strato/B777/fms1/ls_key/L2","watch:Strato/B777/fms1/ls_key/L2","","key_353","key"},
    {354,"Strato/B777/fms1/ls_key/L1","watch:Strato/B777/fms1/ls_key/L1","","key_354","key"},
    {355,"Strato/B777/fms1/ls_key/R1","watch:Strato/B777/fms1/ls_key/R1","","key_355","key"},
    {356,"Strato/B777/fms1/ls_key/L6","watch:Strato/B777/fms1/ls_key/L6","","key_356","key"},
    {357,"Strato/B777/fms1/ls_key/R2","watch:Strato/B777/fms1/ls_key/R2","","key_357","key"},
    {358,"Strato/B777/fms1/ls_key/R3","watch:Strato/B777/fms1/ls_key/R3","","key_358","key"},
    {359,"Strato/B777/fms1/ls_key/R4","watch:Strato/B777/fms1/ls_key/R4","","key_359","key"},
    {360,"Strato/B777/fms1/ls_key/R5","watch:Strato/B777/fms1/ls_key/R5","","key_360","key"},
    {361,"Strato/B777/fms1/key/execute","watch:Strato/B777/fms1/key/execute","","key_361","key"},
    {362,"Strato/B777/fms1/func_key/prog","watch:Strato/B777/fms1/func_key/prog","","key_362","key"},
    {363,"Strato/B777/fms1/func_key/hold","watch:Strato/B777/fms1/func_key/hold","","key_363","key"},
    {364,"Strato/B777/fms1/func_key/legs","watch:Strato/B777/fms1/func_key/legs","","key_364","key"},
    {365,"Strato/B777/fms1/func_key/fix","watch:Strato/B777/fms1/func_key/fix","","key_365","key"},
    {366,"Strato/B777/fms1/func_key/deparr","watch:Strato/B777/fms1/func_key/deparr","","key_366","key"},
    {367,"Strato/B777/fms1/func_key/menu","watch:Strato/B777/fms1/func_key/menu","","key_367","key"},
    {368,"Strato/B777/fms1/func_key/nextpage","watch:Strato/B777/fms1/func_key/nextpage","","key_368","key"},
    {369,"Strato/B777/fms1/func_key/prevpage","watch:Strato/B777/fms1/func_key/prevpage","","key_369","key"},
    {370,"Strato/B777/fms1/ls_key/R6","watch:Strato/B777/fms1/ls_key/R6","","key_370","key"},
    {371,"Strato/B777/fms1/func_key/navrad","watch:Strato/B777/fms1/func_key/navrad","","key_371","key"},
    {372,"Strato/B777/fms1/func_key/rte","watch:Strato/B777/fms1/func_key/rte","","key_372","key"},
    {373,"Strato/B777/fms3/func_key/initref","watch:Strato/B777/fms3/func_key/initref","","key_373","key"},
    {374,"Strato/B777/fms3/func_key/prog","watch:Strato/B777/fms3/func_key/prog","","key_374","key"},
    {375,"Strato/B777/fms3/func_key/hold","watch:Strato/B777/fms3/func_key/hold","","key_375","key"},
    {376,"Strato/B777/fms3/func_key/legs","watch:Strato/B777/fms3/func_key/legs","","key_376","key"},
    {377,"Strato/B777/fms3/func_key/fix","watch:Strato/B777/fms3/func_key/fix","","key_377","key"},
    {378,"Strato/B777/fms3/func_key/deparr","watch:Strato/B777/fms3/func_key/deparr","","key_378","key"},
    {379,"Strato/B777/fms2/func_key/altn","watch:Strato/B777/fms2/func_key/altn","","key_379","key"},
    {380,"Strato/B777/fms2/func_key/vnav","watch:Strato/B777/fms2/func_key/vnav","","key_380","key"},
    {381,"Strato/B777/fms2/func_key/fmccomm","watch:Strato/B777/fms2/func_key/fmccomm","","key_381","key"},
    {382,"Strato/B777/fms2/func_key/rte","watch:Strato/B777/fms2/func_key/rte","","key_382","key"},
    {383,"Strato/B777/fms2/func_key/navrad","watch:Strato/B777/fms2/func_key/navrad","","key_383","key"},
    {384,"Strato/B777/fms2/func_key/prevpage","watch:Strato/B777/fms2/func_key/prevpage","","key_384","key"},
    {385,"Strato/B777/fms2/func_key/nextpage","watch:Strato/B777/fms2/func_key/nextpage","","key_385","key"},
    {386,"Strato/B777/fms2/func_key/menu","watch:Strato/B777/fms2/func_key/menu","","key_386","key"},
    {387,"Strato/B777/fms2/func_key/deparr","watch:Strato/B777/fms2/func_key/deparr","","key_387","key"},
    {388,"Strato/B777/fms2/func_key/fix","watch:Strato/B777/fms2/func_key/fix","","key_388","key"},
    {389,"Strato/B777/fms2/func_key/legs","watch:Strato/B777/fms2/func_key/legs","","key_389","key"},
    {390,"Strato/B777/fms2/func_key/hold","watch:Strato/B777/fms2/func_key/hold","","key_390","key"},
    {391,"Strato/B777/fms2/func_key/prog","watch:Strato/B777/fms2/func_key/prog","","key_391","key"},
    {392,"Strato/B777/fms2/func_key/initref","watch:Strato/B777/fms2/func_key/initref","","key_392","key"},
    {393,"Strato/B777/fms1/func_key/fmccomm","watch:Strato/B777/fms1/func_key/fmccomm","","key_393","key"},
    {394,"Strato/B777/fms1/func_key/vnav","watch:Strato/B777/fms1/func_key/vnav","","key_394","key"},
    {395,"Strato/B777/fms3/func_key/menu","watch:Strato/B777/fms3/func_key/menu","","key_395","key"},
    {396,"Strato/B777/fms3/ls_key/L6","watch:Strato/B777/fms3/ls_key/L6","","key_396","key"},
    {397,"Strato/B777/fms3/ls_key/L5","watch:Strato/B777/fms3/ls_key/L5","","key_397","key"},
    {398,"Strato/B777/fms3/ls_key/L4","watch:Strato/B777/fms3/ls_key/L4","","key_398","key"},
    {399,"Strato/B777/fms3/ls_key/L3","watch:Strato/B777/fms3/ls_key/L3","","key_399","key"},
    {400,"Strato/B777/fms3/ls_key/L2","watch:Strato/B777/fms3/ls_key/L2","","key_400","key"},
    {401,"Strato/B777/fms3/ls_key/L1","watch:Strato/B777/fms3/ls_key/L1","","key_401","key"},
    {402,"Strato/B777/fms3/ls_key/R1","watch:Strato/B777/fms3/ls_key/R1","","key_402","key"},
    {403,"Strato/B777/fms3/ls_key/R2","watch:Strato/B777/fms3/ls_key/R2","","key_403","key"},
    {404,"Strato/B777/fms3/ls_key/R3","watch:Strato/B777/fms3/ls_key/R3","","key_404","key"},
    {405,"Strato/B777/fms3/ls_key/R4","watch:Strato/B777/fms3/ls_key/R4","","key_405","key"},
    {406,"Strato/B777/fms3/ls_key/R5","watch:Strato/B777/fms3/ls_key/R5","","key_406","key"},
    {407,"Strato/B777/fms3/key/execute","watch:Strato/B777/fms3/key/execute","","key_407","key"},
    {408,"Strato/B777/fms3/ls_key/R6","watch:Strato/B777/fms3/ls_key/R6","","key_408","key"},
    {409,"Strato/B777/fms1/func_key/altn","watch:Strato/B777/fms1/func_key/altn","","key_409","key"},
    {410,"Strato/B777/fms3/func_key/nextpage","watch:Strato/B777/fms3/func_key/nextpage","","key_410","key"},
    {411,"Strato/B777/fms3/func_key/prevpage","watch:Strato/B777/fms3/func_key/prevpage","","key_411","key"},
    {412,"Strato/B777/fms3/func_key/navrad","watch:Strato/B777/fms3/func_key/navrad","","key_412","key"},
    {413,"Strato/777/button_switch/efis/lEicas/door","watch:Strato/777/button_switch/efis/lEicas/door","","key_413","key"},
    {414,"Strato/B777/fms3/func_key/rte","watch:Strato/B777/fms3/func_key/rte","","key_414","key"},
    {415,"Strato/777/button_switch/efis/lEicas/stat","watch:Strato/777/button_switch/efis/lEicas/stat","","key_415","key"},
    {416,"Strato/777/button_switch/efis/lEicas/eng","watch:Strato/777/button_switch/efis/lEicas/eng","","key_416","key"},
    {417,"Strato/777/button_switch/efis/lEicas/fctl","watch:Strato/777/button_switch/efis/lEicas/fctl","","key_417","key"},
    {418,"Strato/777/button_switch/efis/lEicas/gear","watch:Strato/777/button_switch/efis/lEicas/gear","","key_418","key"},
    {419,"Strato/777/button_switch/efis/lEicas/chkl","watch:Strato/777/button_switch/efis/lEicas/chkl","","key_419","key"},
    {420,"Strato/777/button_switch/efis/lEicas/air","watch:Strato/777/button_switch/efis/lEicas/air","","key_420","key"},
    {421,"Strato/777/button_switch/efis/lEicas/fuel","watch:Strato/777/button_switch/efis/lEicas/fuel","","key_421","key"},
    {422,"Strato/777/button_switch/efis/lEicas/hyd","watch:Strato/777/button_switch/efis/lEicas/hyd","","key_422","key"},
    {423,"Strato/777/button_switch/efis/lEicas/elec","watch:Strato/777/button_switch/efis/lEicas/elec","","key_423","key"},
    {424,"Strato/777/button_switch/efis/arpt","watch:Strato/777/button_switch/efis/arpt","","key_424","key"},
    {425,"Strato/B777/fms3/func_key/fmccomm","watch:Strato/B777/fms3/func_key/fmccomm","","key_425","key"},
    {426,"Strato/777/button_switch/efis/wxr","watch:Strato/777/button_switch/efis/wxr","","key_426","key"},
    {427,"Strato/777/button_switch/efis/wpt","watch:Strato/777/button_switch/efis/wpt","","key_427","key"},
    {428,"Strato/777/button_switch/efis/sta","watch:Strato/777/button_switch/efis/sta","","key_428","key"},
    {429,"Strato/B777/fms3/func_key/vnav","watch:Strato/B777/fms3/func_key/vnav","","key_429","key"},
    {430,"Strato/B777/fms3/func_key/altn","watch:Strato/B777/fms3/func_key/altn","","key_430","key"},
    {431,"Strato/B777/fms2/ls_key/R6","watch:Strato/B777/fms2/ls_key/R6","","key_431","key"},
    {432,"Strato/B777/fms2/key/execute","watch:Strato/B777/fms2/key/execute","","key_432","key"},
    {433,"Strato/B777/fms2/ls_key/R5","watch:Strato/B777/fms2/ls_key/R5","","key_433","key"},
    {434,"Strato/B777/fms2/ls_key/R4","watch:Strato/B777/fms2/ls_key/R4","","key_434","key"},
    {435,"Strato/777/button_switch/efis/terr_fo","watch:Strato/777/button_switch/efis/terr_fo","","key_435","key"},
    {436,"Strato/777/button_switch/efis/sta_fo","watch:Strato/777/button_switch/efis/sta_fo","","key_436","key"},
    {437,"Strato/B777/fms2/ls_key/R3","watch:Strato/B777/fms2/ls_key/R3","","key_437","key"},
    {438,"Strato/B777/fms2/ls_key/R2","watch:Strato/B777/fms2/ls_key/R2","","key_438","key"},
    {439,"Strato/777/button_switch/efis/wpt_fo","watch:Strato/777/button_switch/efis/wpt_fo","","key_439","key"},
    {440,"Strato/777/button_switch/efis/wxr_fo","watch:Strato/777/button_switch/efis/wxr_fo","","key_440","key"},
    {441,"Strato/B777/fms2/ls_key/R1","watch:Strato/B777/fms2/ls_key/R1","","key_441","key"},
    {442,"Strato/B777/fms2/ls_key/L1","watch:Strato/B777/fms2/ls_key/L1","","key_442","key"},
    {443,"Strato/777/button_switch/efis/arpt_fo","watch:Strato/777/button_switch/efis/arpt_fo","","key_443","key"},
    {444,"Strato/777/button_switch/efis/terr","watch:Strato/777/button_switch/efis/terr","","key_444","key"},
    {445,"Strato/B777/fms2/ls_key/L2","watch:Strato/B777/fms2/ls_key/L2","","key_445","key"},
    {446,"Strato/B777/fms2/ls_key/L3","watch:Strato/B777/fms2/ls_key/L3","","key_446","key"},
    {447,"Strato/B777/fms2/ls_key/L4","watch:Strato/B777/fms2/ls_key/L4","","key_447","key"},
    {448,"Strato/B777/fms2/ls_key/L5","watch:Strato/B777/fms2/ls_key/L5","","key_448","key"},
    {449,"Strato/B777/fms2/ls_key/L6","watch:Strato/B777/fms2/ls_key/L6","","key_449","key"}
}
local base="Strato/777/controls/"
local pos=find_dataref(base.."position")
local travel=find_dataref(base.."motion")
local pressed=find_dataref(base.."pressed")
local doors=find_dataref("Strato/777/cockpit/door_lights")
local lights=find_dataref(base.."fire_light")
local fireElapsed=0
local flight=find_dataref("Strato/777/fuel/fire_handle")
local backup=find_dataref("Strato/777/air/ice/backup_switch")
local knob=find_dataref("Strato/777/cockpit/cockpit_panel_lights_knob_pos")
local dim=find_dataref("sim/cockpit2/switches/panel_brightness_ratio")
local generic=find_dataref("sim/cockpit2/switches/generic_lights_switch")
local prefix="Strato/777/cockpit/"
local covers={
    aft=find_dataref(prefix.."ovhd/aft/button_cover/position"),
    main=find_dataref(prefix.."main_pnl/button_cover/position"),
    ctr=find_dataref(prefix.."ctr/button_cover/position")
}
local radios="sim/cockpit2/radios/actuators/"
local standby="Strato/777/electrical/standby_selector"
local refs,commands,byname,held,pulse,storm={},{},{},{},{},{}
local function property(k)
    if not refs[k] then refs[k]=find_dataref(k) end
    return refs[k]
end
local function read(k) local p=property(k);return p:__get() end
local function set(k,v) local p=property(k);p:__set(v) end
local function once(k)
    if not commands[k] then commands[k]=find_command(k) end
    commands[k]:once()
end
local function clamp(v,hi)return math.min(hi,math.max(0,v))end
local function selectOne(group,id)
    for _,other in ipairs(defs) do
        if other.group==group then pos[other[1]]=other[1]==id and 1 or 0 end
    end
end
local function channel(k)return k=="vhf_l" and 1 or k=="vhf_r" and 2 end
-- FCOM 5.10.1-7, 5.20.2-3. Never key a microphone, open an audio
-- device or contact an online ATC client. The audio buses below carry
-- normalized signal levels. VHF L and R alone have X-Plane receivers.
local function bus(k)return find_dataref(base..k) end
local stations={"l","r","c"}
local banks={"vhf_l","vhf_r","vhf_c","hf_l","hf_r"}
local lines={"vhf_l","vhf_r","vhf_c","flt","cab","pa","hf_l","hf_r","sat_1","sat_2"}
local R={a=bus("active_khz"),s=bus("standby_khz"),am=bus("hf_am"),offside=bus("offside"),
    signal=bus("signal"),audio=bus("monitor"),key=bus("transmit"),level=bus("receive_level"),nav=bus("nav_monitor"),
    alert=bus("priority_call"),lastCab={},cabTimer={},manual={},hf=bus("hf_sensitivity")}
local function ix(st) return st=="l" and 0 or st=="r" and 1 or 2 end
local function selected(st)
    if pos[byname["radio_off_"..st]]==1 then return end
    for j,k in ipairs(banks) do if pos[byname["tune_"..st.."_"..k]]==1 then return j end end
end
local function number(st,k)return byname[k.."_"..st]end
local function tuning(st,kind,sign)
    local j=selected(st)
    if not j then return false end
    if j<3 then
        if kind=="swap" then once("sim/radios/com"..j.."_standy_flip")
        else once("sim/radios/stby_com"..j.."_"..kind..(sign>0 and "_up" or "_down")) end
    elseif kind=="swap" then
        local tmp=R.a[j-1]
        R.a[j-1]=R.s[j-1];R.s[j-1]=tmp
    else
        local f=R.s[j-1]
        local whole=math.floor(f/1000)
        local part=f%1000
        if kind=="coarse" then
            local lo,span=j==3 and 118 or 2,j==3 and 19 or 28
            whole=lo+(whole-lo+sign)%span
        else part=(part+(j==3 and 25 or 1)*sign)%1000 end
        R.s[j-1]=whole*1000+part
    end
    return true
end
local function freshRadio()
    R.manual={};R.cabTimer={}
    -- Local standby presets for the three receivers without a sim COM.
    R.a[2],R.s[2],R.a[3],R.s[3],R.a[4],R.s[4]=121500,122800,5598,8864,8906,11309
    R.am[0],R.am[1]=0,0
    for n,st in ipairs(stations) do
        R.alert[n-1]=0
        for _,k in ipairs(lines) do
            local knob=byname["volume_"..st.."_"..k]
            if knob then pos[knob]=.5 end
        end
    end
end
local function audioSelect(d,v)
    local st,k=d.x,d.y
    local a=ix(st)
    if k=="cab" and v==1 and (R.cabTimer[a] or 0)>0 then
        R.alert[a]=1;R.cabTimer[a]=0;return
    end
    if k=="cab" then R.cabTimer[a]=1;R.alert[a]=0 end
    selectOne(d.group,v==1 and -1 or d[1])
    if a<2 and (k=="vhf_l" or k=="vhf_r") then
        local prefix=a==1 and "sim/audio_panel_copilot/" or "sim/audio_panel/"
        local chan=k=="vhf_l" and "1" or "2"
        if v==0 then once(prefix.."transmit_audio_com"..chan) end
        once(prefix.."monitor_audio_com"..chan..(v==0 and "_on" or "_off"))
    end
end
local function navSelect(st,nav,v)
    if st=="c" then return end
    local start=st=="l" and "sim/audio_panel/" or "sim/audio_panel_copilot/"
    local function listen(k,enabled)once(start.."monitor_audio_"..k..(enabled and "_on" or "_off"))end
    if nav=="mkr" then listen("mkr",v~=1)
    else
        local key=nav=="vor" and "nav" or "adf"
        listen(key.."1",v==0);listen(key.."2",v==2)
    end
end
local function updateRadio(dt)
    for j=1,2 do
        R.a[j-1]=read(radios.."com"..j.."_frequency_khz")
        R.s[j-1]=read(radios.."com"..j.."_standby_frequency_khz")
    end
    local assigned={}
    for i,st in ipairs(stations) do
        local j=selected(st)
        local active,standby=0,0
        if j then active,standby=R.a[j-1],R.s[j-1] end
        local display="Strato/777/displays/com"..i
        set(display.."_act_khz",active/1000);set(display.."_stby_khz",standby/1000)
        pos[byname["tune_"..st.."_am"]]=(j and j>=4) and R.am[j-4] or 0
        local owner=j and (j>3 and j-3 or j)
        R.offside[i-1]=owner and owner~=i and 1 or 0
        if owner and owner~=i then assigned[owner]=true end
        if i<3 then R.hf[i-1]=pos[number(st,"hf_sens")]/10 end
    end
    for n in pairs(assigned) do if selected(stations[n]) then R.offside[n-1]=1 end end
    local transmitting=false
    for j,st in ipairs(stations) do
        local n=j-1
        R.cabTimer[n]=math.max(0,(R.cabTimer[n] or 0)-dt)
        local sel=pos[number(st,"mic_int")]
        local ptt=sel==0 or (st=="l" and pos[byname.mic_cap]==1) or (st=="r" and pos[byname.mic_fo]==1)
        local tx=sel==2 and 4 or 0
        local source=st
        if n<2 and pos[byname.observer_audio]==2*n then source="c" end
        if n==2 then
            local route=pos[byname.observer_audio_aft]
            source=route==0 and "l" or route==2 and "r" or "c"
        end
        if ptt then
            for k,line in ipairs(lines) do
                if pos[byname["mic_"..source.."_"..line]]==1 then tx=k end
            end
        end
        if tx==7 or tx==8 then if transmitting then tx=0 else transmitting=tx end end
        R.key[n]=tx
        for k,key in ipairs({"vor","adf","mkr"}) do
            R.nav[n*3+k-1]=pos[byname["nav_"..source.."_"..key]]-1
        end
    end
    for i,st in ipairs(stations) do
        local n=i-1
        local source=st
        if n<2 and pos[byname.observer_audio]==2*n then source="c" end
        if n==2 then
            local route=pos[byname.observer_audio_aft]
            source=route==0 and "l" or route==2 and "r" or "c"
        end
        for k,line in ipairs(lines) do
            local slot=10*n+k-1
            local ctrl=byname["volume_"..source.."_"..line]
            local gain=ctrl and pos[ctrl] or 0
            local on=pos[byname["mic_"..source.."_"..line]]==1 or R.manual[10*ix(source)+k-1]
            if k<3 and source~="c" then
                local suffix=source=="r" and "_copilot" or ""
                gain=read(radios.."audio_volume_com"..k..suffix)
                if ctrl then pos[ctrl]=gain end
                on=on or read(radios.."audio_selection_com"..k..suffix)==1
            elseif k==7 or k==8 then
                gain=transmitting and 0 or gain*R.hf[k-7]*(source=="c" and pos[byname.hf_sens_c]/10 or 1)
            end
            R.audio[slot]=on and gain or 0
            local signal=R.signal[k-1]
            if k==4 and pos[byname.service_interphone]==1 then signal=math.max(signal,R.signal[10]) end
            R.level[slot]=R.audio[slot]*clamp(signal,1)
        end
    end
end

local function radar(side,act)
    local function issue(suffix)
        once("sim/instruments/EFIS_wxr_"..act..suffix)
    end
    if side~="r" then issue("") end
    if side~="l" then issue("_copilot") end
end
-- Passenger configuration, no forward cargo air conditioning.
-- panel_status indexes are documented next to their publishers.
local S={status=bus("panel_status"),cargo=bus("cargo_alarm"),bottles=bus("cargo_bottles"),
    smoke=bus("cargo_smoke"),event=bus("event"),warn=bus("proximity_input"),out=bus("proximity"),
    armed=nil,detected=find_dataref("Strato/777/air/cargo_fire"),flapTime=0,gearTime=0,
    n1=find_dataref("sim/flightmodel2/engines/N1_percent"),n2=find_dataref("sim/flightmodel2/engines/N2_percent"),
    egt=find_dataref("sim/flightmodel2/engines/EGT_deg_C"),display=bus("display_route"),
    bus_select=bus("display_source"),request=bus("datalink_request"),answer=bus("datalink_response"),
    traffic=bus("traffic"),flightdata=bus("maintenance"),heading=bus("compass"),errors=bus("panel_fault")}
local gauges="sim/cockpit2/gauges/indicators/"
local function ground()return read("sim/flightmodel/failures/onground_any")==1 end
local function armReset()
    for i=0,31 do S.status[i]=0 end
    for i=0,4 do S.bottles[i]=0 end
    for i=0,1 do S.answer[i]=0 end
    for i=0,49 do S.event[i]=0 end
    S.armed=nil;S.flapTime=0;S.gearTime=0;S.gsTime=0;S.silent=false
    S.display[0],S.display[1],S.display[2]=0,0,0
    S.heading[0]=0
    pos[byname.cursor_capt_lower],pos[byname.cursor_fo_lower]=1,1
end
local function capture()
    local num=S.status[0]
    if num>=5 then return end
    -- FCOM 15.20.38. Five volatile snapshots, no rollover or audio.
    local data={read("sim/time/total_running_time_sec"),read(gauges.."altitude_ft_pilot"),
        read(gauges.."airspeed_kts_pilot"),S.n1[0],S.n1[1],S.n2[0],S.n2[1],S.egt[0],S.egt[1],
        read("sim/cockpit2/controls/flap_ratio")}
    for k,v in ipairs(data) do S.event[num*10+k-1]=v end
    S.status[0]=num+1
end
local function panelPress(name)
    if name=="cargo_discharge" and not S.armed then
        -- Lock the distribution path at discharge. Both valves opening
        -- together would feed the wrong compartment.
        local dest=pos[byname.cargo_arm_fwd]==1 and 1 or 2
        S.armed={dest=dest,elapsed=0,ground=ground()}
        S.bottles[0],S.bottles[1]=dest,dest
    elseif name=="evac_horn_shutoff" and pos[byname.evac_command]==1 then S.silent=true
    elseif name=="eicas_event_record" then capture()
    elseif name=="cvr_erase" and ground() and read("sim/cockpit2/controls/parking_brake_ratio")>.5 and S.status[13]==1 then
        S.status[11]=0
    elseif name=="standby_compass_reset" then S.heading[0]=0
    elseif name=="display_cancel" then S.status[14]=(S.status[14]+1)%65536
    elseif name:match("^datalink_") then
        local n=name:match("_fo$") and 1 or 0
        if S.request[0]>0 and S.request[0]~=S.answer[0] then
            S.answer[0],S.answer[1]=S.request[0],(name:match("_accept_") and 1 or name:match("_reject_") and 2 or 3)+n*10
        end
    end
end
local function updatePanels(dt,power,testing)
    local st=S.status
    local g=ground()
    -- Cargo smoke has four detector zones per hold on the -300ER.
    for j=0,1 do
        local active=S.detected[j]==1
        for k=j*4,j*4+3 do if S.smoke[k]==1 then active=true end end
        S.cargo[j]=active and 1 or 0
        S.cargo[2+j]=(active or testing) and 1 or 0
    end
    local armed=S.armed
    if armed then
        armed.elapsed=armed.elapsed+dt
        -- 20 minutes is the midpoint of the archived ATA 26-23-00
        -- timer check. Initial bottle-empty delay is a model estimate.
        if armed.elapsed>=3 then st[1]=1 end
        if not armed.ground and g then S.bottles[2]=armed.dest;armed.ground=true end
        if armed.elapsed>=1200 then
            S.bottles[2]=armed.dest
            if not armed.ground then S.bottles[3],S.bottles[4]=armed.dest,armed.dest end
        end
    end
    local fwd=pos[byname.cargo_arm_fwd]==1 or S.cargo[0]==1
    local aft=pos[byname.cargo_arm_aft]==1 or S.cargo[1]==1
    st[2]=(fwd or aft) and 1 or 0 -- cargo isolation, recirc and heat
    st[16]=pos[32]==0 and 1 or 0
    st[17]=pos[33]==0 and 1 or 0
    st[18]=power and not aft and pos[33]==2 and 1 or 0
    st[3]=aft and 1 or 0 -- bulk fan inhibit
    st[4]=power and pos[byname.gasper] or 0
    st[5]=fwd and 1 or pos[byname.equipment_cooling]
    if read("Strato/777/air/equip_cooling_status")~=st[5] then set("Strato/777/air/equip_cooling_status",st[5]) end
    local evac=pos[byname.evac_command]==1
    if not evac then S.silent=false end
    st[6]=(evac or pos[byname.evac_test]==1) and 1 or 0
    st[7]=evac and not S.silent and 1 or 0
    local emergency=pos[byname.emergency_lights]
    st[8]=(emergency==2 or (emergency==1 and not power)) and 1 or 0
    st[9]=power and pos[byname.floor_lights]/2 or 0
    st[10]=power and pos[byname.cvr_test]==1 and (S.errors[0]==1 and -1 or 1) or 0
    st[13]=power and 1 or 0
    if power then st[11]=math.min(7200,st[11]+dt) end -- simulated buffer age only
    local ias=read(gauges.."airspeed_kts_pilot")
    S.gsTime=S.gsTime+dt
    S.flapTime=ias>250 and pos[byname.flap_override]==1 and S.flapTime+dt or 0
    S.gearTime=ias>290 and pos[byname.gear_override]==1 and S.gearTime+dt or 0
    st[12]=(S.flapTime>60 or S.gearTime>60) and 1 or 0
    for j,k in ipairs({"gs_inhibit","flap_override","gear_override","terrain_override"}) do
        S.out[j-1]=pos[byname[k]]==1 and 0 or S.warn[j-1]
    end
    for j=0,1 do
        local side=j==0 and "l" or "r"
        local seat=j==0 and "cap" or "fo"
        local role=j==0 and "capt" or "fo"
        local h=pos[number(side,"traffic_level")]
        S.traffic[3*j]=h==2 and -7000 or -2700
        S.traffic[3*j+1]=h==0 and 7000 or 2700
        S.traffic[3*j+2]=pos[number(side,"traffic_alt")]
        S.display[3+j]=pos[number(seat,"inboard_display")]
        S.display[5+j]=pos[byname["cursor_"..role.."_inbd"]]==1 and 1 or pos[byname["cursor_"..role.."_side"]]==1 and 2 or 0
        S.bus_select[j]=pos[number(seat,"nav_source")]==1 and 3+j or 1+j
        S.bus_select[2+j]=pos[number(seat,"display_control_source")]==1 and 2-j or 1+j
        S.bus_select[4+j]=pos[number(seat,"air_data_source")]==1 and 3+j or 1+j
    end
    S.traffic[6],S.traffic[7]=pos[byname.alt_source],pos[byname.atc_source]
    -- Both ATC channels share the control head and squawk code. Keep
    -- the selected unit's output separate for receiver failure testing.
    local unit=pos[byname.atc_source]
    local mode=read(radios.."transponder_mode")
    for j=0,1 do
        local selected=unit==j and power and S.errors[5+j]~=1 and mode>1
        S.traffic[8+3*j]=selected and read(radios.."transponder_code") or 0
        S.traffic[9+3*j]=selected and mode>2 and read(gauges.."altitude_ft_"..(pos[byname.alt_source]==1 and "copilot" or "pilot")) or 0
        S.traffic[10+3*j]=selected and mode or 0
    end
    local trueRef=pos[byname.heading_ref]==1 or math.abs(read("sim/flightmodel/position/latitude"))>82
    st[15]=trueRef and 1 or 0
    if pos[byname.standby_compass_slew]==1 then S.heading[0]=(S.heading[0]+dt*10)%360 end
    S.heading[1]=pos[byname.standby_compass_test]==1 and 0 or (read("sim/cockpit/misc/compass_indicated")+S.heading[0])%360
    -- Ground test outputs are isolated from engine run and start commands.
    for j,name in ipairs({"apu_maintenance","engine_maintenance_l","engine_maintenance_r","gnd_test"}) do
        S.flightdata[j-1]=g and power and pos[byname[name]]==1 and (S.errors[j]==1 and -1 or 1) or 0
    end
end

local xpdr={1,2,3,6,7}
local stby={1,0,2}
local function change(d,sign,duration)
    local i,name,op,x,y=d[1],d[5],d.op,d.x,d.y
    if d.guard and d.guard[d.slot]<.8 then return false end
    if name=="cargo_discharge" and pos[byname.cargo_arm_fwd]+pos[byname.cargo_arm_aft]==0 then return false end
    local v=pos[i]
    if name=="gs_inhibit" then
        if v==1 and S.gsTime<5 then return false end
        S.gsTime=0
    end
    if name=="cargo_arm_fwd" or name=="cargo_arm_aft" then
        if v==0 then pos[name=="cargo_arm_fwd" and byname.cargo_arm_aft or byname.cargo_arm_fwd]=0 end
    end
    panelPress(name)
    if op=="moment" then
        pos[i]=1
    elseif op=="latch" then
        pos[i]=1
        if name=="passenger_oxygen" then set("sim/operation/failures/rel_pass_o2_on",6) end
    elseif name=="backup_window_heat_l" or name=="backup_window_heat_r" then
        local j=name=="backup_window_heat_l" and 0 or 1
        backup[j]=1-backup[j]
    elseif name=="equipment_cooling" then
        pos[i]=1-v
        set("Strato/777/air/equip_cooling_status",pos[i])
    elseif op=="apu" then
        pos[i]=1-v
        if pos[i]==1 then once("sim/electrical/APU_fire_shutoff") end
    elseif op=="fire" then
        local j=x=="left" and 0 or 1
        flight[j]=1-flight[j]
        pos[i]=flight[j]
    elseif op=="standby" then
        pos[i]=clamp(v+sign,2)
        set(standby,stby[pos[i]+1])
    elseif op=="xpdr" then
        pos[i]=clamp(v+sign,4)
        set(radios.."transponder_mode",xpdr[pos[i]+1])
    elseif op=="sel" or op=="nav" then
        pos[i]=clamp(v+sign,d.max)
        if i==32 or i==33 then
            local heat=property("Strato/777/air/cargo_high")
            heat[i-32]=pos[i]==2 and 1 or 0
        end
        if op=="nav" then navSelect(name:match("^nav_(%a)_"),x,pos[i]) end
    elseif op=="generic" then
        generic[tonumber(x)]=1-v;pos[i]=1-v
    elseif op=="dimmer" then
        local j=tonumber(x)
        dim[j]=clamp(dim[j]+sign*.05,1)
        pos[i]=dim[j]
    elseif op=="storm" then
        pos[i]=1-v
        if v==0 then storm[6]=dim[0];dim[0]=1 else dim[0]=storm[6] or 0 end
        for j=0,5 do
            if v==0 then storm[j]=knob[j];knob[j]=1 else knob[j]=storm[j] or knob[j] end
        end
    elseif op=="master" then
        pos[i]=clamp(v+sign*.05,1)
        for j=0,5 do knob[j]=clamp(knob[j]+pos[i]-v,1) end
    elseif op=="once" then
        once(x);pos[i]=1
    elseif op=="pair" then
        once(sign==1 and x or y)
    elseif op=="wxknob" then
        radar(x,y..(sign==1 and "_up" or "_down"))
        pos[i]=clamp(v+sign,40)
    elseif op=="wx" then
        if y=="transfer" then
            local to=x=="l" and "r" or "l"
            for _,mode in ipairs({"wx","wxt","map"}) do
                local j=byname["radar_"..to.."_"..mode]
                if pos[j]==1 then
                    radar(x,"radar_"..mode)
                    selectOne("radar_"..x,byname["radar_"..x.."_"..mode])
                end
            end
        elseif y=="gcs" then radar(x,"gcs_tog");pos[i]=1-v
        elseif y=="auto" then radar(x,"auto_tilt_tog");pos[i]=1-v
        elseif y=="cr" then radar(x,"gain_cal")
        elseif y=="test" then radar(x,"radar_test")
        else radar(x,"radar_"..y);selectOne(d.group,i) end
    elseif d.group=="page" then
        local target=pos[byname.display_lower]==1 and 1 or pos[byname.display_l_inbd]==1 and 0 or 2
        if target~=1 and S.display[3+target/2]~=2 then return false end
        local page=name=="display_comm" and 1 or 2
        S.display[target]=S.display[target]==page and 0 or page
        if target==1 and S.display[target]>0 then set("Strato/777/displays/eicas_mode",0) end
        selectOne(d.group,S.display[target]>0 and i or -1)
    elseif op=="group" or op=="display" then
        selectOne(d.group,i)
    elseif op=="radio" then
        if pos[number(x,"radio_off")]==1 then return false end
        if y=="am" then
            local j=selected(x)
            if not j or j<4 then return false end
            R.am[j-4]=1-R.am[j-4]
        else selectOne(d.group,i) end
    elseif op=="mic" then audioSelect(d,v)
    elseif op=="radiooff" then pos[i]=1-v
    elseif op=="volume" then
        local st=name:match("^volume_(%a)_")
        local j=channel(x)
        if j and st~="c" then
            local address=radios.."audio_volume_com"..j..(st=="r" and "_copilot" or "")
            pos[i]=clamp(read(address)+sign*.05,1);set(address,pos[i])
        else
            pos[i]=clamp(v+sign*.05,1)
            for k,line in ipairs(lines) do
                if x==line then R.manual[ix(st)*10+k-1]=pos[i]>0 end
            end
        end
    elseif op=="swap" or op=="tuning" then
        if not tuning(x~="" and x or "c",op=="swap" and "swap" or "fine",sign) then return false end
        if op=="tuning" then pos[i]=(v+sign)%36 end
    else pos[i]=1-v end
    return true
end
local function bind(d,k,sign)
    local id=d[1]
    replace_command(k,function(phase,t)
        if phase==0 then
            if not change(d,sign,0) then return end
            pressed[id]=1;pulse[id]=.13
            held[id]=.45
        elseif phase==1 and sign~=0 and held[id] and t>=held[id] then
            change(d,sign,t);held[id]=t+.12
        elseif phase==2 then
            if d[5]:match("^mic_int_") then pos[id]=1 end
            held[id]=nil;pressed[id]=0
            if d.op=="moment" or d.op=="once" then pos[id]=0 end
        end
    end)
end
for _,d in ipairs(defs) do
    local id,cmd,act,g,name=unpack(d)
    byname[name]=id;d.kind=d[6]
    d.op,d.x,d.y=act:match("^([^:]+):?([^:]*):?(.*)$")
    local op=d.op
    if g~="" then local p,k=g:match("^(%a+)(%d+)$");d.guard=covers[p];d.slot=tonumber(k) end
    if op=="mic" or op=="radio" then d.group=op.."_"..d.x
    elseif op=="display" then d.group=(name:match("_comm$") or name:match("_nav$")) and "page" or "display"
    elseif op=="group" then d.group=d.x
    elseif op=="wx" and (d.y=="wx" or d.y=="wxt" or d.y=="map") then d.group="radar_"..d.x end
    d.max=op=="sel" and tonumber(d.x) or op=="xpdr" and 4 or op=="wxknob" and 40 or op=="tuning" and 35 or
        (op=="standby" or op=="nav") and 2 or 1
    d.default=op=="sel" and tonumber(d.y) or op=="master" and .5 or op=="wxknob" and 20 or
        (op=="standby" or op=="nav") and 1 or 0
    if op=="watch" then
        -- Preserve the existing command owner. Observe both phases for the
        -- moving face and keep a short pulse for very quick mouse clicks.
        d.notify=function(phase)
            if phase==0 then pressed[id]=1;pulse[id]=.12
            elseif phase==2 then pressed[id]=0 end
        end
    elseif op=="sel" or op=="wxknob" or op=="tuning" or op=="standby" or op=="nav" or op=="xpdr"
        or op=="master" or op=="pair" or op=="dimmer" or op=="volume" then
        bind(d,cmd.."_up",1);bind(d,cmd.."_down",-1)
    else bind(d,cmd,0) end
end
local function bindRadio(cmd,station,kind,direction)
    local repeatAt
    replace_command(base..cmd,function(phase,t)
        if phase==0 or (phase==1 and repeatAt and t>=repeatAt) then
            tuning(station,kind,direction)
            repeatAt=t+(phase==0 and .45 or .12)
        elseif phase==2 then repeatAt=nil end
    end)
end
bindRadio("radio_l_fine_up","l","fine",1)
bindRadio("radio_l_fine_down","l","fine",-1)
bindRadio("radio_l_coarse_up","l","coarse",1)
bindRadio("radio_l_coarse_down","l","coarse",-1)
bindRadio("radio_r_fine_up","r","fine",1)
bindRadio("radio_r_fine_down","r","fine",-1)
bindRadio("radio_r_coarse_up","r","coarse",1)
bindRadio("radio_r_coarse_down","r","coarse",-1)
bindRadio("radio_c_coarse_up","c","coarse",1)
bindRadio("radio_c_coarse_down","c","coarse",-1)
function flight_start()
    fireElapsed=0
    set(base.."fire_test_result",0)
    for _,d in ipairs(defs) do
        local i=d[1]
        if d.notify and not d.bound then
            d.bound=wrap_command(d[2],d.notify,function()end)
        end
        pressed[i],pos[i],travel[i],pulse[i],held[i]=0,d.default,0,0,nil
    end
    pos[byname.tune_l_vhf_l],pos[byname.tune_r_vhf_r],pos[byname.tune_c_vhf_c]=1,1,1
    pos[byname.display_lower]=1
    freshRadio()
    armReset()
end
function after_physics()
    local dt=math.min(.1,math.max(0,SIM_PERIOD or 0))
    local gain=1-math.exp(-30*dt)
    updateRadio(dt)
    local st=read(standby)
    pos[byname.backup_window_heat_l],pos[byname.backup_window_heat_r]=1-backup[0],1-backup[1]
    pos[byname.passenger_oxygen]=read("sim/operation/failures/rel_pass_o2_on")==6 and 1 or 0
    pos[byname.standby_power]=st==1 and 0 or st==2 and 2 or 1
    local mode=read(radios.."transponder_mode")
    pos[byname.transponder_mode]=mode==2 and 1 or mode==3 and 2 or mode==6 and 3 or mode==7 and 4 or 0
    pos[byname.fire_handle_left],pos[byname.fire_handle_right]=flight[0],flight[1]
    doors[0]=pos[byname.flight_deck_door]
    doors[1]=math.max(doors[0],read("Strato/777/cockpit/annunciator/test_mode"))
    local power=math.max(read(prefix.."elec/left_main_bus_volts"),read(prefix.."elec/right_main_bus_volts"))>28
    local testing=pos[byname.fire_test]==1 and power
    updatePanels(dt,power,testing)
    if read("Strato/777/displays/eicas_mode")~=0 then S.display[1]=0 end
    for j=0,1 do
        if S.display[3+j]~=2 then S.display[2*j]=0 end
    end
    fireElapsed=testing and (fireElapsed+dt) or 0
    local result=testing and (fireElapsed<3 and 1 or read(base.."fire_test_fault")>0 and 3 or 2) or 0
    if read(base.."fire_test_result")~=result then set(base.."fire_test_result",result) end
    for j,k in ipairs({"rel_engfir0","rel_engfir1","rel_apu_fire"}) do
        lights[j-1]=power and (testing or read("sim/operation/failures/"..k)==6) and 1 or 0
    end
    for _,d in ipairs(defs) do
        local i,op=d[1],d.op
        if op~="watch" or (pulse[i] or 0)>0 or pressed[i]==1 or travel[i]>.00001 then
        pulse[i]=math.max(0,(pulse[i] or 0)-dt)
        if i==32 or i==33 then
            local heat=property("Strato/777/air/cargo_high")
            if heat[i-32]==1 then pos[i]=2 elseif pos[i]==2 then pos[i]=1 end
        end
        if op=="generic" then pos[i]=generic[tonumber(d.x)] end
        if op=="dimmer" then pos[i]=dim[tonumber(d.x)] end
        local value=pos[i]
        local m
        if d.kind=="knob" then
            m=(value-d.default)*(op=="tuning" and 10 or op=="wxknob" and 6 or d.max==1 and 240 or math.min(45,240/d.max))
        elseif d.kind=="lever" then m=(value-d.default)*30
        elseif d.kind=="pull" then m=value
        elseif d.kind=="speedbrake" then m=read("sim/cockpit2/controls/speedbrake_ratio")
        else m=(pulse[i]>0 or pressed[i]==1) and 1 or (d.op=="toggle" or d.op=="latch" or d.op=="generic" or d.op=="storm") and value*.55 or 0 end
        if math.abs(m-travel[i])>.00001 then travel[i]=travel[i]+(m-travel[i])*gain end
        end
    end
end
