% Define constants
USE_EXTINS_1 = true;
USE_EXTINS_2 = false;
USE_ECU = true;

% Define the structure of the binary data
timestamp_fields = {
    'index', 'uint64';
    'timestamp', 'uint64';
};

vehicle_status_fields = {
    'main_state', 'uint8';
    'nav_state', 'uint8';
    'arming_state', 'uint8';
    'failsafe', 'uint8';
    'condition_landed', 'uint8';
    'cpu_load', 'single';
    'is_fix_wing', 'uint8';
    'is_vtol', 'uint8';
    'is_rotary_wing', 'uint8';
    'vehicle_wing_state', 'uint8';
    'cpuload_0', 'uint32';
    'cpuload_1', 'uint32';
};

battery_status_fields = {
    'power_voltage', 'single';
    'power_current', 'single';
    'fmu_voltage', 'single';
    'payload_voltage', 'single';
};

vehicle_gps_position_fields = {
    'gps_fix_type', 'uint8';
    'gps_lon', 'int32';
    'gps_lat', 'int32';
    'gps_alt', 'int32';
    'gps_vel_n', 'single';
    'gps_vel_e', 'single';
    'gps_vel_d', 'single';
    'gps_eph', 'single';
    'gps_epv', 'single';
    'gps_num_SV', 'uint8';
    'gps_dualAnt_heading', 'single';
    'time_utc_usec','uint64';
};

esc_can_fields = {
    'esc1_rpm','uint16';
    'esc1_current','single';
    'esc1_voltage','single';
    'esc1_temperature','single';
    'esc1_state','uint16';
    'esc2_rpm','uint16';
    'esc2_current','single';
    'esc2_voltage','single';
    'esc2_temperature','single';
    'esc2_state','uint16';
    'esc3_rpm','uint16';
    'esc3_current','single';
    'esc3_voltage','single';
    'esc3_temperature','single';
    'esc3_state','uint16';
    'esc4_rpm','uint16';
    'esc4_current','single';
    'esc4_voltage','single';
    'esc4_temperature','single';
    'esc4_state','uint16';
    'esc5_rpm','uint16';
    'esc5_current','single';
    'esc5_voltage','single';
    'esc5_temperature','single';
    'esc5_state','uint16';
    'esc6_rpm','uint16';
    'esc6_current','single';
    'esc6_voltage','single';
    'esc6_temperature','single';
    'esc6_state','uint16';
    'esc7_rpm','uint16';
    'esc7_current','single';
    'esc7_voltage','single';
    'esc7_temperature','single';
    'esc7_state','uint16';
    'esc8_rpm','uint16';
    'esc8_current','single';
    'esc8_voltage','single';
    'esc8_temperature','single';
    'esc8_state','uint16';
}


rc_channels_fields = {
    'rc1', 'single';
    'rc2', 'single';
    'rc3', 'single';
    'rc4', 'single';
    'rc5', 'single';
    'rc6', 'single';
    'rc7', 'single';
    'rc8', 'single';
    'rc_num', 'uint8';
    'rc_lost', 'uint8';
    'rssi', 'uint8';
};

sensor_combined_fields = {
    'gyro_x', 'single';
    'gyro_y', 'single';
    'gyro_z', 'single';
    'acc_x', 'single';
    'acc_y', 'single';
    'acc_z', 'single';
    'mag_x', 'single';
    'mag_y', 'single';
    'mag_z', 'single';
    'static_pressure', 'single';
    'baro_alt', 'single';
    'baro_temp', 'single';
    'diff_pressure', 'single';
};

attitude_estimate_fields = {
    'ekf_roll', 'single';
    'ekf_pitch', 'single';
    'ekf_yaw', 'single';
    'ekf_roll_rate', 'single';
    'ekf_pitch_rate', 'single';
    'ekf_yaw_rate', 'single';
};

global_position_estimate_fields = {
    'ekf_lon', 'double';
    'ekf_lat', 'double';
    'ekf_alt', 'single';
    'ekf_vel_n', 'single';
    'ekf_vel_e', 'single';
    'ekf_vel_d', 'single';
    'ekf_eph', 'single';
    'ekf_epv', 'single';
};

sensor_extIns_fields = {
    'extIns_Gx_raw', 'single';
    'extIns_Gy_raw', 'single';
    'extIns_Gz_raw', 'single';
    'extIns_Ax_raw', 'single';
    'extIns_Ay_raw', 'single';
    'extIns_Az_raw', 'single';
    'extIns_temp_raw', 'single';
    'extIns_fix_status', 'uint32';
    'extIns_flags', 'uint8';
    'extIns_num_SV', 'uint8';
    'extIns_year', 'uint16';
    'extIns_month', 'uint8';
    'extIns_day', 'uint8';
    'extIns_hour', 'uint8';
    'extIns_min', 'uint8';
    'extIns_sec', 'uint8';
    'extIns_roll', 'single';
    'extIns_pitch', 'single';
    'extIns_yaw', 'single';
    'extIns_roll_rate', 'single';
    'extIns_pitch_rate', 'single';
    'extIns_yaw_rate', 'single';
    'extIns_xAcc', 'single';
    'extIns_yAcc', 'single';
    'extIns_zAcc', 'single';
    'extIns_lon', 'double';
    'extIns_lat', 'double';
    'extIns_alt', 'single';
    'extIns_vel_n', 'single';
    'extIns_vel_e', 'single';
    'extIns_vel_d', 'single';
    'extIns_gps_true_heading_deg', 'single';
    'extIns_lat_raw', 'double';
    'extIns_lon_raw', 'double';
    'extIns_alt_raw', 'single';
};

airspeed_inside_fields = {
    'indicated_airspeed_inside', 'single';
    'true_airspeed_inside', 'single';
};

vehicle_attitude_fields = {
    'roll', 'single';
    'pitch', 'single';
    'yaw', 'single';
    'roll_rate', 'single';
    'pitch_rate', 'single';
    'yaw_rate', 'single';
};

vehicle_global_position_fields = {
    'lon', 'double';
    'lat', 'double';
    'alt', 'single';
    'vel_n', 'single';
    'vel_e', 'single';
    'vel_d', 'single';
    'eph', 'single';
    'epv', 'single';
    'Vg_2d', 'single';
    'Vg_3d', 'single';
};

airspeed_fields = {
    'indicated_airspeed', 'single';
    'true_airspeed', 'single';
};

vehicle_sensor_manage_fields = {
    'pos_src', 'uint8';
    'att_src', 'uint8';
    'yaw_src', 'uint8';
    'alt_src', 'uint8';
    'Vg_src', 'uint8';
    'Vi_src', 'uint8';
    'Valid_interINS_ATT', 'uint8';
    'Valid_interINS_NAV', 'uint8';
    'Valid_interINS_baroAlt', 'uint8';
    'Valid_interINS_GNSS', 'uint8';
    'Valid_interINS_Vi', 'uint8';
    'Valid_interINS_MAG', 'uint8';
    'Valid_extINS_ATT', 'uint8';
    'Valid_extINS_NAV', 'uint8';
    'Valid_extINS_baroAlt', 'uint8';
    'Valid_extINS_GNSS', 'uint8';
    'Valid_extINS_Vi', 'uint8';
    'Valid_extINS_MAG', 'uint8';
    'Valid_extINS_HDT', 'uint8';
};

% vehicle_attitude_setpoint_fields = {
%     'setpoint_roll': 'single';
%     'setpoint_pitch': 'single';
%     'setpoint_yaw': 'single';
%     'setpoint_thrust': 'single';
%     'setpoint_Vi': 'single';
%     'setpoint_alt': 'single';
%     'setpoint_hdot': 'single';
%     'setpoint_Track_dY': 'single';
%     'setpoint_Track_Vy': 'single';
%     'setpoint_brake': 'uint8';
%     'LonCtlType': 'uint8';
%     'LatCtlType': 'uint8';
%     'ThrustCtlType': 'uint8';
%     'TaxiCtlType': 'uint8';
%     'rollRCdirect': 'single';
%     'pitchRCdirect': 'single';
%     'yawRCdirect': 'single';
%     'actCmd_ail_deg': 'single';
%     'actCmd_ele_deg': 'single';
%     'actCmd_rud_deg': 'single';
%     'actCmd_throttle_percent': 'single';
%     'actCmd_frontWheel_deg': 'single';
%     'feedforward_pitch_deg': 'single';
%     'feedforward_throttle_norm1': 'single';
% };

% control_law_output_fields = {
%     'law_ail_deg': 'single';
%     'law_ele_deg': 'single';
%     'law_rud_deg': 'single';
%     'law_thr': 'single';
%     'law_wheel_deg': 'single';
%     'law_L_Brk_deg': 'single';
%     'law_R_Brk_deg': 'single';
%     'vel_src': 'uint8';
% };

% Pitch
control_law_theta_fields = {
    'theta_cmd', 'single';
    'theta_cmd_phi', 'single';
    'theta_var', 'single';
    'theta_integra', 'single';
    'theta', 'single';
    'ele', 'single';
    'Q', 'single';
    'ctrl_type_theta', 'uint8';
};

% Roll
control_law_phi_fields = {
    'dyaw', 'single';
    'psi2phicmd_integra', 'single';
    'phi_cmd', 'single';
    'phi_var', 'single';
    'phi_integra', 'single';
    'phi', 'single';
    'ail', 'single';
    'P', 'single';
    'ctrl_type_phi', 'uint8';
};

% Yaw
control_law_psi_fields = {
    'yaw_ctl_mode', 'uint8';
    'psi_cmd', 'single';
    'yaw_rate_cmd', 'single';
    'yaw_rate_var', 'single';
    'R', 'single';
    'yaw_rate_integar', 'single';
    'taxi_rud_u_integra_dY', 'single';
    'taxi_rud_u_dY', 'single';
    'taxi_rud_u_psi', 'single';
    'Rud', 'single';
    'psi', 'single';
    'ctrl_type_yaw', 'uint8';
};

control_law_thrust_fields = {
    'vx_src', 'uint8';
    'vx_cmd', 'single';
    'vx_var', 'single';
    'vx_integra', 'single';
    'thrust_u', 'single';
    'thrust_var', 'single';
    'ctrl_type_thrust', 'uint8';
    'vias', 'single';
    'vground', 'single';
};

control_law_wheel_fields = {
    'wheel_front_u_integra_dY', 'single';
    'wheel_front_u_dY', 'single';
    'wheel_front_u_psi', 'single';
    'wheel_front_u', 'single';
};

control_law_break_fields = {
    'break_cmd', 'single';
    'break_u', 'single';
};

control_law_alt_fields = {
    'h_cmd', 'single';
    'h', 'single';
    'hdot_cmd', 'single';
    'hdot_cmd_h', 'single';
    'hdot_var', 'single';
    'hdot_integra', 'single';
    'hdot', 'single';
    'theta_trim', 'single';
    'theta_cmd', 'single';
    'ctrl_type_lon', 'uint8';
};

control_law_track_fields = {
    'track_vy', 'single';
    'track_dy', 'single';
    'track_dl', 'single';
    'track_psi', 'single';
    'track_vycmd', 'single';
    'phicmd_vy_integra', 'single';
    'PhiCmd_Vy', 'single';
    'PhiCmd_Psi', 'single';
};

control_law_track_mc_fields = {
    'xy_ctlMode_mc', 'uint8';
    'dL_mc', 'single';
    'Vx_cmd_mc', 'single';
    'Vx_var_mc', 'single';
    'Vx_int_mc', 'single';
    'Vx_mc', 'single';
    
    'dY_mc', 'single';
    'Vy_cmd_mc', 'single';
    'Vy_var_mc', 'single';
    'Vy_int_mc', 'single';
    'Vy_mc', 'single';
    
    'z_ctlMode_mc', 'uint8';
    'H_cmd_mc', 'single';
    'H_mc', 'single';
    'Hdot_cmd_mc', 'single';
    'Hdot_var_mc', 'single';
    'Hdot_int_mc', 'single';
    'Hdot_mc', 'single';
    'thrust_mc', 'single';    
};

control_law_xyz_mc_fields = {
    'theta_cmd_mc', 'single';
    'theta_mc', 'single';
    'thetaRate_filter_mc', 'single';
    'thetaRate_cmd_mc', 'single';
    'thetaRate_int_mc', 'single';
    'thetaRate_mc', 'single';
    'theta_M_mc', 'single';
    
    'phi_cmd_mc', 'single';
    'phi_mc', 'single';
    'phiRate_filter_mc', 'single';
    'phiRate_cmd_mc', 'single';
    'phiRate_int_mc', 'single';
    'phiRate_mc', 'single';
    'phi_M_mc', 'single';
    
    'psi_ctlMod_mc', 'uint8';
    'psi_cmd_mc', 'single';
    'psi_mc', 'single';
    'psiRate_filter_mc', 'single';
    'psiRate_cmd_mc', 'single';
    'psiRate_int_mc', 'single';
    'psiRate_mc', 'single';
    'psi_M_mc', 'single';   
};

control_law_vtol_fields = {
    'fw_thr_weight', 'single';
    'fw_roll_weight', 'single';
    'fw_pitch_weight', 'single';
    'fw_yaw_weight', 'single';
    
    'mc_thr_weight', 'single';
    'mc_roll_weight', 'single';    
    'mc_pitch_weight', 'single';
    'mc_yaw_weight', 'single';
    
    'gain_fw', 'single';
};


actuator_controls_0_fields = {
    'act_ctl1', 'single';
    'act_ctl2', 'single';
    'act_ctl3', 'single';
    'act_ctl4', 'single';
    'act_ctl5', 'single';
    'act_ctl6', 'single';
    'act_ctl7', 'single';
    'act_ctl8', 'single';
    'act_ctl9', 'single';
    'act_ctl10', 'single';
    'act_ctl11', 'single';
    'act_ctl12', 'single';
    'act_ctl13', 'single';
    'act_ctl14', 'single';
    'act_ctl15', 'single';
    'act_ctl16', 'single';
};

actuator_outputs_fields = {
    'act_out1', 'single';
    'act_out2', 'single';
    'act_out3', 'single';
    'act_out4', 'single';
    'act_out5', 'single';
    'act_out6', 'single';
    'act_out7', 'single';
    'act_out8', 'single';
    'act_out9', 'single';
    'act_out10', 'single';
    'act_out11', 'single';
    'act_out12', 'single';
    'act_out13', 'single';
    'act_out14', 'single';
    'act_out15', 'single';
    'act_out16', 'single';
};

actuator_inputs_fields = {
    'act_pulse1', 'single';
    'act_pulse2', 'single';
    'act_pulse3', 'single';
    'act_pulse4', 'single';
    'act_pulse5', 'single';
    'act_pulse6', 'single';
    'act_pulse7', 'single';
    'act_pulse8', 'single';
    'act_pulse9', 'single';
    'act_pulse10', 'single';
    'act_pulse11', 'single';
    'act_pulse12', 'single';
    'act_pulse13', 'single';
    'act_pulse14', 'single';
    'act_pulse15', 'single';
    'act_pulse16', 'single';
};

ecu_fields = {
    'seq', 'uint8';
    'engine_status', 'uint8';
    'total_runtime', 'single';
    'run_time_current', 'uint16';
    'oil_consume_current', 'single';
    'oil_consumption_rate', 'single';
    'throttle_feedback', 'single';
    'engine_speed', 'uint16';
    'cylinder_temp1', 'int16';
    'cylinder_temp2', 'int16';
    'cylinder_temp3', 'int16';
    'cylinder_temp4', 'int16';
    'exhaust_temp1', 'int16';
    'exhaust_temp2', 'int16';
    'exhaust_temp3', 'int16';
    'exhaust_temp4', 'int16';
    'oil_lowPress_sp', 'single';
    'oil_lowPress', 'single';
    'oilPump_speed', 'uint16';
    'oil_railPress_sp', 'uint8';
    'oil_railPress', 'uint8';
    'thrAngle_offset', 'single';
    'thrAngle', 'single';
    'thrAngle_offset2', 'single';
    'thrAngle2', 'single';
    'voltage_sys', 'single';
    'dutyCycle_cool1', 'single';
    'dutyCycle_cool2', 'single';
    'dutyCycle_cool3', 'single';
    'dutyCycle_cool4', 'single';
    'adjust_coe1', 'single';
    'adjust_coe2', 'single';
    'adjust_coe3', 'single';
    'adjust_coe4', 'single';
    'intake_temp', 'uint16';
    'env_press', 'single';
    'oil_level', 'single';
    'fault_status1', 'uint8';
    'fault_status2', 'uint8';
    'fault_status3', 'uint8';
    'fault_status4', 'uint8';
    'fault_status5', 'uint8';
    'fault_status6', 'uint8';
    'fault_status7', 'uint8';
    'fault_status8', 'uint8';
};

% Define all field groups
field_groups = {
    'timestamp_data', timestamp_fields;
    'vehicle_status_data', vehicle_status_fields;
    'battery_status_data', battery_status_fields;
    'vehicle_gps_position_data', vehicle_gps_position_fields;
    'rc_channels_data', rc_channels_fields;
    'sensor_combined_data', sensor_combined_fields;
    'attitude_estimate_data', attitude_estimate_fields;
    'global_position_estimate_data', global_position_estimate_fields;
    'sensor_extIns_data', sensor_extIns_fields;
    'airspeed_inside_data', airspeed_inside_fields;
    'vehicle_attitude_data', vehicle_attitude_fields;
    'vehicle_global_position_data', vehicle_global_position_fields;
    'airspeed_data', airspeed_fields;
    'vehicle_sensor_manage_data', vehicle_sensor_manage_fields;
    % 'vehicle_attitude_setpoint_data', vehicle_attitude_setpoint_fields;
    % 'control_law_output_data', control_law_output_fields;
    'control_law_theta_data', control_law_theta_fields;
    'control_law_phi_data', control_law_phi_fields;
    'control_law_psi_data', control_law_psi_fields;
    'control_law_thrust_data', control_law_thrust_fields;
    'control_law_wheel_data', control_law_wheel_fields;
    'control_law_break_data', control_law_break_fields;
    'control_law_alt_data', control_law_alt_fields;
    'control_law_track_data', control_law_track_fields;
    'control_law_track_mc_data', control_law_track_mc_fields;
    'control_law_xyz_mc_data', control_law_xyz_mc_fields;
    'control_law_vtol_data', control_law_vtol_fields;   
    'actuator_controls_0_data', actuator_controls_0_fields;
    'actuator_outputs_data', actuator_outputs_fields;
    'actuator_inputs_data', actuator_inputs_fields
};

% Append additional fields based on configuration
if USE_EXTINS_1
    field_groups = [field_groups; {'sensor_extIns_1_data', sensor_extIns_fields}];
end

field_groups = [field_groups; {'esc_can_data', esc_can_fields}];

if USE_EXTINS_2
    field_groups = [field_groups; {'sensor_extIns_2_data', sensor_extIns_fields}];
end

if USE_ECU
    field_groups = [field_groups; {'ecu_data', ecu_fields}];
end


% Define a cell array with parameter names and their corresponding types
param_map = {
    % Gyro calibration parameters
    'cal_gyro0_xoff', 'float';
    'cal_gyro0_yoff', 'float';
    'cal_gyro0_zoff', 'float';
    'cal_gyro0_xscale', 'float';
    'cal_gyro0_yscale', 'float';
    'cal_gyro0_zscale', 'float';
    'cal_mag0_rot', 'int32';
    'cal_mag0_xoff', 'float';
    'cal_mag0_yoff', 'float';
    'cal_mag0_zoff', 'float';
    'cal_mag0_xscale', 'float';
    'cal_mag0_yscale', 'float';
    'cal_mag0_zscale', 'float';

    % Accelerometer calibration parameters
    'cal_acc0_xoff', 'float';
    'cal_acc0_yoff', 'float';
    'cal_acc0_zoff', 'float';
    'cal_acc0_xscale', 'float';
    'cal_acc0_yscale', 'float';
    'cal_acc0_zscale', 'float';

    % Gyro calibration (sensor 1)
    'cal_gyro1_xoff', 'float';
    'cal_gyro1_yoff', 'float';
    'cal_gyro1_zoff', 'float';
    'cal_gyro1_xscale', 'float';
    'cal_gyro1_yscale', 'float';
    'cal_gyro1_zscale', 'float';

    % Magnetic calibration (sensor 1)
    'cal_mag1_rot', 'int32';
    'cal_mag1_xoff', 'float';
    'cal_mag1_yoff', 'float';
    'cal_mag1_zoff', 'float';
    'cal_mag1_xscale', 'float';
    'cal_mag1_yscale', 'float';
    'cal_mag1_zscale', 'float';

    % Accelerometer calibration (sensor 1)
    'cal_acc1_xoff', 'float';
    'cal_acc1_yoff', 'float';
    'cal_acc1_zoff', 'float';
    'cal_acc1_xscale', 'float';
    'cal_acc1_yscale', 'float';
    'cal_acc1_zscale', 'float';

    % IMU cutoff frequencies
    'imu_gyro_cutoff', 'float';
    'imu_accel_cutoff', 'float';
    
    % EKF2 parameters
    'ekf2_min_obs_dt', 'int32';
    'ekf2_mag_delay', 'float';
    'ekf2_baro_delay', 'float';
    'ekf2_gps_delay', 'float';
    'ekf2_of_delay', 'float';
    'ekf2_rng_delay', 'float';
    'ekf2_asp_delay', 'float';
    'ekf2_ev_delay', 'float';
    'ekf2_avel_delay', 'float';
    'ekf2_gps_check', 'int32';
    'ekf2_req_eph', 'float';
    'ekf2_req_epv', 'float';
    'ekf2_req_sacc', 'float';
    'ekf2_req_nsats', 'int32';
    'ekf2_req_gdop', 'float';
    'ekf2_req_hdrift', 'float';
    'ekf2_req_vdrift', 'float';
    'ekf2_gyr_noise', 'float';
    'ekf2_acc_noise', 'float';
    'ekf2_gyr_b_noise', 'float';
    'ekf2_acc_b_noise', 'float';
    'ekf2_mag_b_noise', 'float';
    'ekf2_mag_e_noise', 'float';
    'ekf2_wind_noise', 'float';
    'ekf2_gps_v_noise', 'float';
    'ekf2_gps_p_noise', 'float';
    'ekf2_noaid_noise', 'float';
    'ekf2_baro_noise', 'float';
    'ekf2_head_noise', 'float';
    'ekf2_mag_noise', 'float';
    'ekf2_eas_noise', 'float';
    'ekf2_beta_gate', 'float';
    'ekf2_beta_noise', 'float';
    'ekf2_mag_decl', 'float';
    'ekf2_hdg_gate', 'float';
    'ekf2_mag_gate', 'float';
    'ekf2_decl_type', 'int32';
    'ekf2_mag_type', 'int32';
    'ekf2_mag_acclim', 'float';
    'ekf2_mag_yawlim', 'float';
    'ekf2_baro_gate', 'float';
    'ekf2_gnd_eff_dz', 'float';
    'ekf2_gnd_max_hgt', 'float';
    'ekf2_gps_p_gate', 'float';
    'ekf2_gps_v_gate', 'float';
    'ekf2_tas_gate', 'float';
    'ekf2_aid_mask', 'int32';
    'ekf2_hgt_mode', 'int32';
    'ekf2_noaid_tout', 'int32';
    'ekf2_rng_noise', 'float';
    'ekf2_rng_sfe', 'float';
    'ekf2_rng_gate', 'float';
    'ekf2_min_rng', 'float';
    'ekf2_evp_noise', 'float';
    'ekf2_eva_noise', 'float';
    'ekf2_ev_gate', 'float';
    'ekf2_of_n_min', 'float';
    'ekf2_of_n_max', 'float';
    'ekf2_of_qmin', 'int32';
    'ekf2_of_gate', 'float';
    'ekf2_terr_noise', 'float';
    'ekf2_terr_grad', 'float';
    'ekf2_imu_pos_x', 'float';
    'ekf2_imu_pos_y', 'float';
    'ekf2_imu_pos_z', 'float';
    'ekf2_gps_pos_x', 'float';
    'ekf2_gps_pos_y', 'float';
    'ekf2_gps_pos_z', 'float';
    'ekf2_rng_pos_x', 'float';
    'ekf2_rng_pos_y', 'float';
    'ekf2_rng_pos_z', 'float';
    'ekf2_of_pos_x', 'float';
    'ekf2_of_pos_y', 'float';
    'ekf2_of_pos_z', 'float';
    'ekf2_ev_pos_x', 'float';
    'ekf2_ev_pos_y', 'float';
    'ekf2_ev_pos_z', 'float';
    'ekf2_arsp_thr', 'float';
    'ekf2_fuse_beta', 'int32';
    'ekf2_tau_vel', 'float';
    'ekf2_tau_pos', 'float';
    'ekf2_gbias_init', 'float';
    'ekf2_abias_init', 'float';
    'ekf2_angerr_init', 'float';
    'ekf2_rng_pitch', 'float';
    'ekf2_magbias_x', 'float';
    'ekf2_magbias_y', 'float';
    'ekf2_magbias_z', 'float';
    'ekf2_magbias_id', 'int32';
    'ekf2_magb_vref', 'float';
    'ekf2_magb_k', 'float';
    'ekf2_rng_aid', 'int32';
    'ekf2_rng_a_vmax', 'float';
    'ekf2_rng_a_hmax', 'float';
    'ekf2_rng_a_igate', 'float';
    'ekf2_drag_noise', 'float';
    'ekf2_bcoef_x', 'float';
    'ekf2_bcoef_y', 'float';
    'ekf2_aspd_max', 'float';
    'ekf2_pcoef_xp', 'float';
    'ekf2_pcoef_xn', 'float';
    'ekf2_pcoef_yp', 'float';
    'ekf2_pcoef_yn', 'float';
    'ekf2_pcoef_z', 'float';
    'ekf2_abl_lim', 'float';
    'ekf2_abl_acclim', 'float';
    'ekf2_abl_gyrlim', 'float';
    'ekf2_abl_tau', 'float';
    'ekf2_gps_mask', 'int32';
    'ekf2_gps_tau', 'float';
    'ekf2_move_test', 'float';
    'ekf2_req_gps_h', 'float';

    % Trim parameters
    'trim_roll', 'float';
    'trim_pitch', 'float';
    'trim_yaw', 'float';

    % RC channels parameters
    'rc1_min', 'float';
    'rc1_trim', 'float';
    'rc1_max', 'float';
    'rc1_rev', 'float';
    'rc1_dz', 'float';

    'rc2_min', 'float';
    'rc2_trim', 'float';
    'rc2_max', 'float';
    'rc2_rev', 'float';
    'rc2_dz', 'float';

    'rc3_min', 'float';
    'rc3_trim', 'float';
    'rc3_max', 'float';
    'rc3_rev', 'float';
    'rc3_dz', 'float';

    'rc4_min', 'float';
    'rc4_trim', 'float';
    'rc4_max', 'float';
    'rc4_rev', 'float';
    'rc4_dz', 'float';

    'rc5_min', 'float';
    'rc5_trim', 'float';
    'rc5_max', 'float';
    'rc5_rev', 'float';
    'rc5_dz', 'float';

    'rc6_min', 'float';
    'rc6_trim', 'float';
    'rc6_max', 'float';
    'rc6_rev', 'float';
    'rc6_dz', 'float';

    'rc7_min', 'float';
    'rc7_trim', 'float';
    'rc7_max', 'float';
    'rc7_rev', 'float';
    'rc7_dz', 'float';

    'rc8_min', 'float';
    'rc8_trim', 'float';
    'rc8_max', 'float';
    'rc8_rev', 'float';
    'rc8_dz', 'float';

    'rc9_min', 'float';
    'rc9_trim', 'float';
    'rc9_max', 'float';
    'rc9_rev', 'float';
    'rc9_dz', 'float';

    'rc10_min', 'float';
    'rc10_trim', 'float';
    'rc10_max', 'float';
    'rc10_rev', 'float';
    'rc10_dz', 'float';

    'rc11_min', 'float';
    'rc11_trim', 'float';
    'rc11_max', 'float';
    'rc11_rev', 'float';
    'rc11_dz', 'float';

    'rc12_min', 'float';
    'rc12_trim', 'float';
    'rc12_max', 'float';
    'rc12_rev', 'float';
    'rc12_dz', 'float';

    'rc13_min', 'float';
    'rc13_trim', 'float';
    'rc13_max', 'float';
    'rc13_rev', 'float';
    'rc13_dz', 'float';

    'rc14_min', 'float';
    'rc14_trim', 'float';
    'rc14_max', 'float';
    'rc14_rev', 'float';
    'rc14_dz', 'float';

    'rc15_min', 'float';
    'rc15_trim', 'float';
    'rc15_max', 'float';
    'rc15_rev', 'float';
    'rc15_dz', 'float';

    'rc16_min', 'float';
    'rc16_trim', 'float';
    'rc16_max', 'float';
    'rc16_rev', 'float';
    'rc16_dz', 'float';

    'rc17_min', 'float';
    'rc17_trim', 'float';
    'rc17_max', 'float';
    'rc17_rev', 'float';
    'rc17_dz', 'float';

    'rc18_min', 'float';
    'rc18_trim', 'float';
    'rc18_max', 'float';
    'rc18_rev', 'float';
    'rc18_dz', 'float';

    % RC map parameters
    'rc_map_roll', 'int32';
    'rc_map_pitch', 'int32';
    'rc_map_failsafe', 'int32';
    'rc_map_throttle', 'int32';
    'rc_map_yaw', 'int32';
    'rc_map_mode_sw', 'int32';
    'rc_map_return_sw', 'int32';
    'rc_map_posctl_sw', 'int32';
    'rc_map_loiter_sw', 'int32';
    'rc_map_acro_sw', 'int32';
    'rc_map_offb_sw', 'int32';
    'rc_map_flaps', 'int32';
    'rc_map_aux1', 'int32';
    'rc_map_aux2', 'int32';
    'rc_map_aux3', 'int32';
    
    % RC failsafe and thresholds
    'rc_fails_thr', 'int32';
    'rc_assist_th', 'float';
    'rc_auto_th', 'float';
    'rc_posctl_th', 'float';
    'rc_return_th', 'float';
    'rc_loiter_th', 'float';
    'rc_acro_th', 'float';
    'rc_offb_th', 'float';
    
    % MAVLink parameters
    'mav_sys_id', 'int32';
    'mav_comp_id', 'int32';
    'mav_radio_id', 'int32';
    'mav_type', 'int32';
    'mav_softmultrate', 'int32';
    'mav_teleratemul', 'int32';

    % System parameters
    'sys_vehicle_type', 'int32';
    'sys_restart_type', 'int32';
    'sys_parachute', 'int32';
    'sys_dis2homelmt', 'float';
    'sys_flighttimelmt', 'float';
    'sys_emgtrig_en', 'int32';
    'sys_emgphi', 'float';
    'sys_emgtheta', 'float';
    'sys_emgvel', 'float';
    'sys_vehicle_id', 'int32';

    % Sensor parameters
    'sens_dpres_off', 'float';
    'sens_dpres_ansc', 'float';
    'sens_baro_qnh', 'float';
    'sens_board_rot', 'int32';
    'sens_flow_rot', 'int32';
    'sens_board_x_off', 'float';
    'sens_board_y_off', 'float';
    'sens_board_z_off', 'float';
    'sens_altsrc', 'int32';
    'sens_possrc', 'int32';
    'sens_attsrc', 'int32';
    'sens_yawsrc', 'int32';
    'sens_grdspdscr', 'int32';
    'sens_airspdscr', 'int32';

    % System yaw bias and mag calibration type
    'sys_yawbias_deg', 'float';
    'sys_mag_cal_type', 'int32';

    % Communication parameters
    'com_para_save', 'int32';
    'com_safety_en', 'int32';
    'com_dl_loss_t', 'float';
    'com_dl_reg_t', 'float';
    'com_rc_in_mode', 'int32';
    'com_rc_loss_t', 'float';
    'com_ef_throt', 'int32';
    'com_ef_c2t', 'int32';
    'com_ef_time', 'int32';
    'com_home_h_t', 'float';
    'com_home_v_t', 'float';
    'bat_fmu_v_thd', 'float';
    'bat_motor_v_thd', 'float';
    'bat_low_land_en', 'int32';
    'bat_low_land_v', 'float';

    % Navigator parameters
    'nav_acc_rad', 'float';
    'nav_loiter_rad', 'float';
    'nav_dll_obc', 'int32';
    'nav_rcl_obc', 'int32';

    % PWM channel parameters
    'pwm1_min', 'int32';
    'pwm1_trim', 'int32';
    'pwm1_max', 'int32';
    'pwm1_rev', 'int32';

    'pwm2_min', 'int32';
    'pwm2_trim', 'int32';
    'pwm2_max', 'int32';
    'pwm2_rev', 'int32';

    'pwm3_min', 'int32';
    'pwm3_trim', 'int32';
    'pwm3_max', 'int32';
    'pwm3_rev', 'int32';
    
    'pwm4_min', 'int32';
    'pwm4_trim', 'int32';
    'pwm4_max', 'int32';
    'pwm4_rev', 'int32';
    
    'pwm5_min', 'int32';
    'pwm5_trim', 'int32';
    'pwm5_max', 'int32';
    'pwm5_rev', 'int32';
    
    'pwm6_min', 'int32';
    'pwm6_trim', 'int32';
    'pwm6_max', 'int32';
    'pwm6_rev', 'int32';
    
    'pwm7_min', 'int32';
    'pwm7_trim', 'int32';
    'pwm7_max', 'int32';
    'pwm7_rev', 'int32';
    
    'pwm8_min', 'int32';
    'pwm8_trim', 'int32';
    'pwm8_max', 'int32';
    'pwm8_rev', 'int32';
    
    'pwm9_min', 'int32';
    'pwm9_trim', 'int32';
    'pwm9_max', 'int32';
    'pwm9_rev', 'int32';
    
    'pwm10_min', 'int32';
    'pwm10_trim', 'int32';
    'pwm10_max', 'int32';
    'pwm10_rev', 'int32';
    
    'pwm11_min', 'int32';
    'pwm11_trim', 'int32';
    'pwm11_max', 'int32';
    'pwm11_rev', 'int32';
    
    'pwm12_min', 'int32';
    'pwm12_trim', 'int32';
    'pwm12_max', 'int32';
    'pwm12_rev', 'int32';
    
    'pwm13_min', 'int32';
    'pwm13_trim', 'int32';
    'pwm13_max', 'int32';
    'pwm13_rev', 'int32';
    
    'pwm14_min', 'int32';
    'pwm14_trim', 'int32';
    'pwm14_max', 'int32';
    'pwm14_rev', 'int32';
    
    'pwm15_min', 'int32';
    'pwm15_trim', 'int32';
    'pwm15_max', 'int32';
    'pwm15_rev', 'int32';
    
    'pwm16_min', 'int32';
    'pwm16_trim', 'int32';
    'pwm16_max', 'int32';
    'pwm16_rev', 'int32';

    % SD Log parameters
    'sdlog_ext', 'int32';
    'sdlog_ext_rate', 'float';
    'sdlog_rate', 'float';
    'sdlog_gpstime', 'float';

    % Flags
    'f_use_sonar', 'int32';
    'f_arm_with_gps', 'int32';
    'f_mission_rc_en', 'int32';
    'f_safeswitake_en', 'int32';
    'f_as_mc2fw', 'float';
    'f_emglnd_use', 'int32';
    'f_emglnd_lon', 'int32';
    'f_emglnd_lat', 'int32';
    'f_emglnd_alt', 'float';
    'f_crashlnd_type', 'int32';

    % Fixed-wing parameters
    % Feedforward parameters for rudder, aileron, and elevator
    'fw_trimrud_d', 'float';
    'fw_trimele_d', 'float';
    'fw_trimail_d', 'float';

    % Elevator parameters
    'fw_keq', 'float';
    'fw_ketheta', 'float';
    'fw_ietheta', 'float';
    'fw_kevx', 'float';
    'fw_ievx', 'float';
    'fw_kehdot', 'float';
    'fw_iehdot', 'float';
    'fw_keh', 'float';
    'fw_ieh', 'float';
    'fw_kthetaphi', 'float';

    % Landing stage parameters
    'fw_kethetalnd', 'float';
    'fw_iethetalnd', 'float';
    'fw_kehdotlnd', 'float';
    'fw_iehdotlnd', 'float';

    % Aileron parameters
    'fw_kap', 'float';
    'fw_kaphi', 'float';
    'fw_iaphi', 'float';
    'fw_kapsi', 'float';
    'fw_iapsi', 'float';

    % Rudder parameters
    'fw_yawctlmode', 'int32';
    'fw_krrdamp', 'float';
    'fw_krr', 'float';
    'fw_irr', 'float';
    'fw_krpsi', 'float';
    'fw_irpsi', 'float';
    'fw_krvy', 'float';
    'fw_kry', 'float';
    'fw_iry', 'float';
    'fw_krphi', 'float';

    % Front wheel parameters
    'fw_kwy', 'float';
    'fw_iwy', 'float';
    'fw_kwvy', 'float';
    'fw_kwpsi', 'float';
    'fw_kwr', 'float';

    % Maximum angle limitation parameters
    'fw_maxactpitch_d', 'float';
    'fw_maxactroll_d', 'float';
    'fw_maxactyaw_d', 'float';
    'fw_maxactfwheel', 'float';
    'fw_maxactflap_d', 'float';

    % Maximum angle for channel output parameters
    'fw_ctllmtdeg_ele', 'float';
    'fw_ctllmtdeg_ail', 'float';
    'fw_ctllmtdeg_rud', 'float';
    'fw_ctllmt_thr', 'float';
    'fw_idling', 'float';
    'fw_ctllmtdeg_wheel', 'float';

    % Maximum attitude angle limitation parameters
    'fw_maxattroll_d', 'float';
    'fw_maxattpitch_d', 'float';
    'fw_maxattyaw_d', 'float';

    % Airspeed to throttle parameters
    'fw_ktvi', 'float';
    'fw_itvi', 'float';
    'fw_vifilt', 'float';

    % Velocity source and heading source parameters
    'fw_velsrc', 'int32';
    'fw_psisrc', 'int32';

    % Fixed thrust parameters
    'fw_stdthrust', 'float';
    'fw_fixthrclde_en', 'int32';
    'fw_fixthr_climb', 'float';
    'fw_fixthr_level', 'float';
    'fw_fixthr_decen', 'float';

    % Takeoff and landing parameters
    'fw_take_type', 'int32';
    'fw_lnd_type', 'int32';

    % Yaw control parameters
    'fw_fy', 'float';
    'fw_kpyawdiff', 'float';
    'fw_maxdistance', 'float';
    'fw_maxyawdif', 'float';
    'fw_kpsidy', 'float';
    'fw_kay', 'float';
    'fw_kavy', 'float';
    'fw_iavy', 'float';
    'fw_kapsi', 'float';

    % Fixed waypoint parameters
    'fw_use_fixwp', 'int32';
    'fw_runwaylen', 'float';
    'fw_runwaypsideg', 'float';
    'fw_tak_wpa_lat', 'int32';
    'fw_tak_wpa_lon', 'int32';
    'fw_tak_wpb_lat', 'int32';
    'fw_tak_wpb_lon', 'int32';

    % Takeoff parameters
    'fw_take_thro', 'float';
    'fw_take_thei', 'float';
    'fw_take_vr', 'float';
    'fw_take_thecli', 'float';
    'fw_take_stopdist', 'float';
    'fw_take_stopdy', 'float';
    'fw_take_safedh', 'float';
    'fw_tsoftrate', 'float';

    % Cruising speed parameters
    'fw_cru_vi', 'float';
    'fw_cru_vimax', 'float';
    'fw_cru_vimin', 'float';

    % Cruising altitude parameters
    'fw_cru_h', 'float';
    'fw_cru_hmax', 'float';
    'fw_cru_hmin', 'float';
    'fw_cru_hdotu', 'float';
    'fw_cru_hdotd', 'float';

    % Cruising throttle parameters
    'fw_cru_thetalevl', 'float';
    'fw_cru_thetaclim', 'float';
    'fw_cru_thetadect', 'float';
    'fw_lnd_wpa_lat', 'int32';
    'fw_lnd_wpa_lon', 'int32';
    'fw_lnd_dherr', 'float';
    'fw_lnd_wpb_lat', 'int32';
    'fw_lnd_wpb_lon', 'int32';
    'fw_lnd_angdeg', 'float';
    'fw_lnd_dhdecent', 'float';
    'fw_lnd_dhflare', 'float';
    'fw_lnd_flaredeg', 'float';
    'fw_lnd_dhpsicor', 'float';
    'fw_lnd_viascmd', 'float';
    'fw_lnd_thetalevl', 'float';
    'fw_lnd_dhpachut', 'float';
    'fw_lnd_vpachut', 'float';

    % Splash detection parameters
    'lndfw_vel_xy_max', 'float';
    'lndfw_vel_z_max', 'float';
    'lndfw_airspd_max', 'float';

    % Multicopter parameters
    % Multicopter control gains
    'fmc_kpx', 'float';
    'fmc_kivx', 'float';
    'fmc_kpvx', 'float';
    'fmc_kpy', 'float';
    'fmc_kivy', 'float';
    'fmc_kpvy', 'float';
    'fmc_kpz', 'float';
    'fmc_kivz', 'float';
    'fmc_kpvz', 'float';
    'fmc_thr_hover', 'float';

    % Multicopter takeoff and landing parameters
    'fmc_takeoffalt', 'float';
    'fmc_takeoffthrur', 'float';
    'fmc_takeofftrlm', 'float';
    'fmc_takeoffspd', 'float';
    'fmc_landspd', 'float';
    'fmc_landspd2', 'float';
    'fmc_landthr', 'float';

    % Multicopter maximum angle settings
    'fmc_maxrollset', 'float';
    'fmc_maxpitchset', 'float';
    'fmc_maxyawset', 'float';

    % Multicopter maximum angle step settings
    'fmc_maxrollstep', 'float';
    'fmc_maxpitchstep', 'float';
    'fmc_maxyawstep', 'float';

    % Multicopter velocity settings
    'fmc_maxvzupset', 'float';
    'fmc_maxvzdnset', 'float';
    'fmc_maxvxset', 'float';
    'fmc_maxvyset', 'float';
    'fmc_vxspd', 'float';
    'fmc_vxsoftrate', 'float';
    'fmc_vysoftrate', 'float';

    % Multicopter landing parameters
    'fmc_airline_en', 'int32';
    'fmc_landlo_t', 'float';
    'fmc_droph1', 'float';
    'fmc_droph2', 'float';
    'fmc_landtilt1', 'float';
    'fmc_landtilt2', 'float';
    'fmc_landradius', 'float';

    % Multicopter position and yaw control
    'fmc_posaltctl_en', 'int32';
    'fmc_yawrmax', 'float';

    % Multicopter roll control gains
    'fmc_kp1roll', 'float';
    'fmc_kp2roll', 'float';
    'fmc_kprollt', 'float';
    'fmc_rollrmax', 'float';
    'fmc_kprollr', 'float';
    'fmc_kirollr', 'float';
    'fmc_kdrollr', 'float';

    % Multicopter pitch control gains
    'fmc_kp1pitch', 'float';
    'fmc_kp2pitch', 'float';
    'fmc_kppitcht', 'float';
    'fmc_pitchrmax', 'float';
    'fmc_kppitchr', 'float';
    'fmc_kipitchr', 'float';
    'fmc_kdpitchr', 'float';

    % Multicopter yaw control gains
    'fmc_kp1yaw', 'float';
    'fmc_kp2yaw', 'float';
    'fmc_kpyawt', 'float';
    'fmc_yawrmax', 'float';
    'fmc_kpyawr', 'float';
    'fmc_kiyawr', 'float';
    'fmc_kdyawr', 'float';

    % Multicopter altitude control gains
    'fmc_kph', 'float';
    'fmc_kpvz', 'float';
    'fmc_kivz', 'float';
    'fmc_maxkivz', 'float';

    % Multicopter trim settings
    'fmc_trimroll', 'float';
    'fmc_trimpitch', 'float';
    'fmc_trimyaw', 'float';

    % Multicopter integrator limits
    'fmc_maxintegmr', 'float';
    'fmc_maxintegmp', 'float';
    'fmc_maxintegmy', 'float';

    % Multicopter miscellaneous settings
    'fmc_trimm', 'float';
    'fmc_maxtang', 'float';
    'fmc_trima', 'float';

    % Multicopter maximum vertical speed settings
    'fmc_maxvzupset', 'float';
    'fmc_maxvzdnset', 'float';
    'fmc_idling', 'float';

    % Multicopter motor test parameters
    'fmc_motortest', 'int32';
    'fmc_motortestval', 'float';

    % Multicopter mission parameters
    'fmc_mission_rad', 'float';
    'fmc_head_mode', 'int32';
    
    % IP and simulation parameters
    'fc_ip_3', 'int32';
    'fc_ip_4', 'int32';
    'sim_ip_3', 'int32';
    'sim_ip_4', 'int32';
    'debug_ip_3', 'int32';
    'debug_ip_4', 'int32';
    'link_0_ip_3', 'int32';
    'link_0_ip_4', 'int32';
    'sim_enable', 'int32';

    % Splash detection parameters
    'lndmc_rot_max', 'float';
    'lndmc_xy_vel_max', 'float';
    'lndmc_z_vel_max', 'float';
    'lndmc_thr_max', 'float';

    % Serial parameters
    'serial_rs422_en', 'int32';
};