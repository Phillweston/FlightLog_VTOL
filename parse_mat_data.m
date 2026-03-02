% MATLAB script to parse the mat log file and display the data
close all;

ENABLE_SELECT_GROUP = true;

% Load field structures
run('field_definitions.m');

if ENABLE_SELECT_GROUP
    % Extract field group names
    field_group_names = field_groups(:, 1);
    
    % Display dialog for user to select data to parse
    [selected_indices, ok] = listdlg('PromptString', 'Select data to parse:', ...
                                     'SelectionMode', 'multiple', ...
                                     'ListString', field_group_names);
    
    if ok
        % Create a new variable to store the selected field groups
        selected_field_groups = field_groups(selected_indices, :);
    else
        disp('No data selected for parsing.');
        selected_field_groups = {};
    end
    
    % Use selected_field_groups for further processing
    % Example: Display selected field groups
    disp('Selected field groups:');
    disp(selected_field_groups);
else
    selected_field_groups = field_groups;
end

% Prompt the user to select the combined .mat file
[mat_file, mat_path] = uigetfile('*.mat', 'Select the combined .mat file');
if isequal(mat_file, 0)
    disp('User selected Cancel');
    return;
else
    mat_file_path = fullfile(mat_path, mat_file);
end

% Load the combined .mat file
loaded_data = load(mat_file_path);

% Display the contents of the .mat file
% disp(['Contents of the .mat file: ', file.name]);
% disp(loaded_data);

% Iterate over each field group in the combined data
field_names = fieldnames(loaded_data);

% Check if the loaded data contains the 'name' field
for i = 1:length(field_names)
    group_name = field_names{i};
    group_data = loaded_data.(group_name);

    % Display the group name
    disp(['Parsing data for group: ', group_name]);

	% % Access and display specific fields in the group data
	% for i = 1:size(fields, 1)
	%     field_name = fields{i, 1};
	%     if isfield(group_data, field_name)
	%         disp([field_name, ':']);
	%         disp(group_data.(field_name));
	%     end
	% end

	% Plot for vehicle status fields
	if strcmp(group_name, 'vehicle_status_data')
		if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
			isfield(group_data, 'main_state') && ...
			isfield(group_data, 'nav_state') && ...
			isfield(group_data, 'arming_state') && ...
			isfield(group_data, 'failsafe') && ...
			isfield(group_data, 'condition_landed') && ...
			isfield(group_data, 'cpu_load') && ...
			isfield(group_data, 'vehicle_wing_state')

			figure('Name', 'Parsed Vehicle Status Data');
			plot(group_data.timestamp, group_data.main_state, 'DisplayName', 'Main State');
			hold on;
			plot(group_data.timestamp, group_data.nav_state, 'DisplayName', 'Nav State');
			plot(group_data.timestamp, group_data.arming_state, 'DisplayName', 'Arming State');
			plot(group_data.timestamp, group_data.failsafe, 'DisplayName', 'Failsafe');
			plot(group_data.timestamp, group_data.condition_landed, 'DisplayName', 'Condition Landed');
			plot(group_data.timestamp, group_data.cpu_load, 'DisplayName', 'CPU Load');
			plot(group_data.timestamp, group_data.vehicle_wing_state, 'DisplayName', 'Vehicle Wing State');
			xlabel('Timestamp');
			ylabel('Vehicle Status');
			legend;
			grid on;
		else
			disp('Timestamp data is missing or empty, skipping plot.');
		end
	end

	% Plot battery status fields
	if strcmp(group_name, 'battery_status_data')
		if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
		isfield(group_data, 'power_voltage') && ...
		isfield(group_data, 'power_current') && ...
		isfield(group_data, 'fmu_voltage') && ...
		isfield(group_data, 'payload_voltage')

			figure('Name', 'Parsed Battery Status Data');
			plot(group_data.timestamp, group_data.power_voltage, 'DisplayName', 'Power Voltage');
			hold on;
			plot(group_data.timestamp, group_data.power_current, 'DisplayName', 'Power Current');
			plot(group_data.timestamp, group_data.fmu_voltage, 'DisplayName', 'FMU Voltage');
			plot(group_data.timestamp, group_data.payload_voltage, 'DisplayName', 'Payload Voltage');
			xlabel('Timestamp');
			ylabel('Battery Status');
			legend;
			grid on;
		else
			disp('Timestamp data is missing or empty, skipping plot.');
		end
	end

	% Plot vehicle GPS position fields in separate subplots
	if strcmp(group_name, 'vehicle_gps_position_data')
		if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
			isfield(group_data, 'gps_fix_type') && ...
			isfield(group_data, 'gps_lon') && ...
			isfield(group_data, 'gps_lat') && ...
			isfield(group_data, 'gps_alt') && ...
			isfield(group_data, 'gps_vel_n') && ...
			isfield(group_data, 'gps_vel_e') && ...
			isfield(group_data, 'gps_vel_d') && ...
			isfield(group_data, 'gps_eph') && ...
			isfield(group_data, 'gps_epv') && ...
			isfield(group_data, 'gps_num_SV') && ...
			isfield(group_data, 'gps_dualAnt_heading')

			figure('Name', 'Parsed Vehicle GPS Position Data');

			% GPS Fix Type
			subplot(5, 1, 1);
			plot(group_data.timestamp, group_data.gps_fix_type, 'DisplayName', 'GPS Fix Type');
			xlabel('Timestamp');
			ylabel('Fix Type');
			legend;
			grid on;

			% GPS Longitude and Latitude and Altitude
			subplot(5, 1, 2);
			plot(group_data.timestamp, group_data.gps_lon, 'DisplayName', 'GPS Lon');
			hold on;
			plot(group_data.timestamp, group_data.gps_lat, 'DisplayName', 'GPS Lat');
			plot(group_data.timestamp, group_data.gps_alt, 'DisplayName', 'GPS Alt');
			xlabel('Timestamp');
			ylabel('Longitude / Latitude / Altitude');
			legend;
			grid on;

			% GPS Velocity (North, East, Down)
			subplot(5, 1, 3);
			plot(group_data.timestamp, group_data.gps_vel_n, 'DisplayName', 'GPS vel_n');
			hold on;
			plot(group_data.timestamp, group_data.gps_vel_e, 'DisplayName', 'GPS vel_e');
			plot(group_data.timestamp, group_data.gps_vel_d, 'DisplayName', 'GPS vel_d');
			xlabel('Timestamp');
			ylabel('Velocity (N/E/D)');
			legend;
			grid on;

			% GPS EPH and EPV
			subplot(5, 1, 4);
			plot(group_data.timestamp, group_data.gps_eph, 'DisplayName', 'GPS EPH');
			hold on;
			plot(group_data.timestamp, group_data.gps_epv, 'DisplayName', 'GPS EPV');
			xlabel('Timestamp');
			ylabel('EPH / EPV');
			legend;
			grid on;

			% GPS Num SV and DualAnt Heading
			subplot(5, 1, 5);
			plot(group_data.timestamp, group_data.gps_num_SV, 'DisplayName', 'GPS Num SV');
			hold on;
			plot(group_data.timestamp, group_data.gps_dualAnt_heading, 'DisplayName', 'GPS DualAnt Heading');
			xlabel('Timestamp');
			ylabel('Num SV / DualAnt Heading');
			legend;
			grid on;
		else
			disp('Timestamp data is missing or empty, skipping plot.');
		end
	end

	% Plot RC channels fields
	if strcmp(group_name, 'rc_channels_data')
		if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
		isfield(group_data, 'rc1') && ...
		isfield(group_data, 'rc2') && ...
		isfield(group_data, 'rc3') && ...
		isfield(group_data, 'rc4') && ...
		isfield(group_data, 'rc5') && ...
		isfield(group_data, 'rc6') && ...
		isfield(group_data, 'rc7') && ...
		isfield(group_data, 'rc8') && ...
		isfield(group_data, 'rc_num') && ...
		isfield(group_data, 'rc_lost') && ...
		isfield(group_data, 'rssi')

			figure('Name', 'Parsed RC Channels Data');
			plot(group_data.timestamp, group_data.rc1, 'DisplayName', 'RC1');
			hold on;
			plot(group_data.timestamp, group_data.rc2, 'DisplayName', 'RC2');
			plot(group_data.timestamp, group_data.rc3, 'DisplayName', 'RC3');
			plot(group_data.timestamp, group_data.rc4, 'DisplayName', 'RC4');
			plot(group_data.timestamp, group_data.rc5, 'DisplayName', 'RC5');
			plot(group_data.timestamp, group_data.rc6, 'DisplayName', 'RC6');
			plot(group_data.timestamp, group_data.rc7, 'DisplayName', 'RC7');
			plot(group_data.timestamp, group_data.rc8, 'DisplayName', 'RC8');
			plot(group_data.timestamp, group_data.rc_num, 'DisplayName', 'RC Num');
			plot(group_data.timestamp, group_data.rc_lost, 'DisplayName', 'RC Lost');
			plot(group_data.timestamp, group_data.rssi, 'DisplayName', 'RSSI');
			xlabel('Timestamp');
			ylabel('RC Channels');
			legend;
			grid on;
		else
			disp('Timestamp data is missing or empty, skipping plot.');
		end
	end

	% Plot sensor combined fields in separate subplots
	if strcmp(group_name, 'sensor_combined_data')
		if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
		isfield(group_data, 'gyro_x') && ...
		isfield(group_data, 'gyro_y') && ...
		isfield(group_data, 'gyro_z') && ...
		isfield(group_data, 'acc_x') && ...
		isfield(group_data, 'acc_y') && ...
		isfield(group_data, 'acc_z') && ...
		isfield(group_data, 'mag_x') && ...
		isfield(group_data, 'mag_y') && ...
		isfield(group_data, 'mag_z') && ...
		isfield(group_data, 'static_pressure') && ...
		isfield(group_data, 'baro_alt') && ...
		isfield(group_data, 'baro_temp') && ...
		isfield(group_data, 'diff_pressure')

			figure('Name', 'Parsed Sensor Combined Data');

			% Gyro data
			subplot(4, 1, 1);
			plot(group_data.timestamp, group_data.gyro_x, 'DisplayName', 'Gyro X');
			hold on;
			plot(group_data.timestamp, group_data.gyro_y, 'DisplayName', 'Gyro Y');
			plot(group_data.timestamp, group_data.gyro_z, 'DisplayName', 'Gyro Z');
			xlabel('Timestamp');
			ylabel('Gyro');
			legend;
			grid on;

			% Accelerometer data
			subplot(4, 1, 2);
			plot(group_data.timestamp, group_data.acc_x, 'DisplayName', 'Acc X');
			hold on;
			plot(group_data.timestamp, group_data.acc_y, 'DisplayName', 'Acc Y');
			plot(group_data.timestamp, group_data.acc_z, 'DisplayName', 'Acc Z');
			xlabel('Timestamp');
			ylabel('Accelerometer');
			legend;
			grid on;

			% Magnetometer data
			subplot(4, 1, 3);
			plot(group_data.timestamp, group_data.mag_x, 'DisplayName', 'Mag X');
			hold on;
			plot(group_data.timestamp, group_data.mag_y, 'DisplayName', 'Mag Y');
			plot(group_data.timestamp, group_data.mag_z, 'DisplayName', 'Mag Z');
			xlabel('Timestamp');
			ylabel('Magnetometer');
			legend;
			grid on;

			% Pressure and temperature data
			subplot(4, 1, 4);
			plot(group_data.timestamp, group_data.static_pressure, 'DisplayName', 'Static Pressure');
			hold on;
			plot(group_data.timestamp, group_data.baro_alt, 'DisplayName', 'Baro Alt');
			plot(group_data.timestamp, group_data.baro_temp, 'DisplayName', 'Baro Temp');
			plot(group_data.timestamp, group_data.diff_pressure, 'DisplayName', 'Diff Pressure');
			xlabel('Timestamp');
			ylabel('Pressure & Temp');
			legend;
			grid on;

			drawnow; % Force MATLAB to update the figure window
		else
			disp('Timestamp data is missing or empty, skipping plot.');
		end
	end

	% Plot global position estimate fields
	if strcmp(group_name, 'global_position_estimate_data')
		if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
		isfield(group_data, 'ekf_roll') && ...
		isfield(group_data, 'ekf_pitch') && ...
		isfield(group_data, 'ekf_yaw') && ...
		isfield(group_data, 'ekf_roll_rate') && ...
		isfield(group_data, 'ekf_pitch_rate') && ...
		isfield(group_data, 'ekf_yaw_rate') && ...
		isfield(group_data, 'ekf_lon') && ...
		isfield(group_data, 'ekf_lat') && ...
		isfield(group_data, 'ekf_alt') && ...
		isfield(group_data, 'ekf_vel_n') && ...
		isfield(group_data, 'ekf_vel_e') && ...
		isfield(group_data, 'ekf_vel_d') && ...
		isfield(group_data, 'ekf_eph') && ...
		isfield(group_data, 'ekf_epv')

			figure('Name', 'Parsed Global Position Estimate Data');

			% Subplot 1: EKF Roll, Pitch, Yaw
			subplot(3, 1, 1);
			plot(group_data.timestamp, group_data.ekf_roll, 'DisplayName', 'EKF Roll');
			hold on;
			plot(group_data.timestamp, group_data.ekf_pitch, 'DisplayName', 'EKF Pitch');
			plot(group_data.timestamp, group_data.ekf_yaw, 'DisplayName', 'EKF Yaw');
			legend;
			title('EKF Roll, Pitch, Yaw');
			xlabel('Timestamp');
			ylabel('Angle (degrees)');
			grid on;

			% Subplot 2: EKF Roll Rate, Pitch Rate, Yaw Rate
			subplot(3, 1, 2);
			plot(group_data.timestamp, group_data.ekf_roll_rate, 'DisplayName', 'EKF Roll Rate');
			hold on;
			plot(group_data.timestamp, group_data.ekf_pitch_rate, 'DisplayName', 'EKF Pitch Rate');
			plot(group_data.timestamp, group_data.ekf_yaw_rate, 'DisplayName', 'EKF Yaw Rate');
			legend;
			title('EKF Roll Rate, Pitch Rate, Yaw Rate');
			xlabel('Timestamp');
			ylabel('Rate (degrees/s)');
			grid on;

			% Subplot 3: EKF Position and Velocity
			subplot(3, 1, 3);
			plot(group_data.timestamp, group_data.ekf_lon, 'DisplayName', 'EKF Lon');
			hold on;
			plot(group_data.timestamp, group_data.ekf_lat, 'DisplayName', 'EKF Lat');
			plot(group_data.timestamp, group_data.ekf_alt, 'DisplayName', 'EKF Alt');
			plot(group_data.timestamp, group_data.ekf_vel_n, 'DisplayName', 'EKF Velocity North');
			plot(group_data.timestamp, group_data.ekf_vel_e, 'DisplayName', 'EKF Velocity East');
			plot(group_data.timestamp, group_data.ekf_vel_d, 'DisplayName', 'EKF Velocity Down');
			plot(group_data.timestamp, group_data.ekf_eph, 'DisplayName', 'EKF EPH');
			plot(group_data.timestamp, group_data.ekf_epv, 'DisplayName', 'EKF EPV');
			legend;
			title('EKF Position and Velocity');
			xlabel('Timestamp');
			ylabel('Position (degrees) / Velocity (m/s)');
			grid on;
		else
			disp('Timestamp data is missing or empty, skipping plot.');
		end
	end

	% Plot sensor extIns fields
	if strcmp(group_name, 'sensor_extIns_data')
		if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
		isfield(group_data, 'extIns_Gx_raw') && ...
		isfield(group_data, 'extIns_Gy_raw') && ...
		isfield(group_data, 'extIns_Gz_raw') && ...
		isfield(group_data, 'extIns_Ax_raw') && ...
		isfield(group_data, 'extIns_Ay_raw') && ...
		isfield(group_data, 'extIns_Az_raw') && ...
		isfield(group_data, 'extIns_temp_raw') && ...
		isfield(group_data, 'extIns_fix_status') && ...
		isfield(group_data, 'extIns_flags') && ...
		isfield(group_data, 'extIns_num_SV') && ...
		isfield(group_data, 'extIns_year') && ...
		isfield(group_data, 'extIns_month') && ...
		isfield(group_data, 'extIns_day') && ...
		isfield(group_data, 'extIns_hour') && ...
		isfield(group_data, 'extIns_min') && ...
		isfield(group_data, 'extIns_sec') && ...
		isfield(group_data, 'extIns_roll') && ...
		isfield(group_data, 'extIns_pitch') && ...
		isfield(group_data, 'extIns_yaw') && ...
		isfield(group_data, 'extIns_roll_rate') && ...
		isfield(group_data, 'extIns_pitch_rate') && ...
		isfield(group_data, 'extIns_yaw_rate') && ...
		isfield(group_data, 'extIns_xAcc') && ...
		isfield(group_data, 'extIns_yAcc') && ...
		isfield(group_data, 'extIns_zAcc') && ...
		isfield(group_data, 'extIns_lon') && ...
		isfield(group_data, 'extIns_lat') && ...
		isfield(group_data, 'extIns_alt') && ...
		isfield(group_data, 'extIns_vel_n') && ...
		isfield(group_data, 'extIns_vel_e') && ...
		isfield(group_data, 'extIns_vel_d') && ...
		isfield(group_data, 'extIns_gps_true_heading_deg') && ...
		isfield(group_data, 'extIns_posAccuracy_lat_raw') && ...
		isfield(group_data, 'extIns_posAccuracy_lon_raw') && ...
		isfield(group_data, 'extIns_posAccuracy_alt_raw')

			figure('Name', 'Parsed Sensor ExtIns Data');
			
			subplot(5, 1, 1);
			plot(group_data.timestamp, group_data.extIns_Gx_raw, 'DisplayName', 'Gx Raw');
			hold on;
			plot(group_data.timestamp, group_data.extIns_Gy_raw, 'DisplayName', 'Gy Raw');
			plot(group_data.timestamp, group_data.extIns_Gz_raw, 'DisplayName', 'Gz Raw');
			plot(group_data.timestamp, group_data.extIns_Ax_raw, 'DisplayName', 'Ax Raw');
			plot(group_data.timestamp, group_data.extIns_Ay_raw, 'DisplayName', 'Ay Raw');
			plot(group_data.timestamp, group_data.extIns_Az_raw, 'DisplayName', 'Az Raw');
			plot(group_data.timestamp, group_data.extIns_temp_raw, 'DisplayName', 'Temp Raw');
			xlabel('Timestamp');
			ylabel('Sensor ExtIns Raw');
			legend;
			grid on;

			subplot(5, 1, 2);
			plot(group_data.timestamp, group_data.extIns_fix_status, 'DisplayName', 'Fix Status');
			hold on;
			plot(group_data.timestamp, group_data.extIns_flags, 'DisplayName', 'Flags');
			plot(group_data.timestamp, group_data.extIns_num_SV, 'DisplayName', 'Num SV');
			plot(group_data.timestamp, group_data.extIns_year, 'DisplayName', 'Year');
			plot(group_data.timestamp, group_data.extIns_month, 'DisplayName', 'Month');
			plot(group_data.timestamp, group_data.extIns_day, 'DisplayName', 'Day');
			plot(group_data.timestamp, group_data.extIns_hour, 'DisplayName', 'Hour');
			plot(group_data.timestamp, group_data.extIns_min, 'DisplayName', 'Min');
			plot(group_data.timestamp, group_data.extIns_sec, 'DisplayName', 'Sec');
			xlabel('Timestamp');
			ylabel('Sensor ExtIns Fix');
			legend;
			grid on;

			subplot(5, 1, 3);
			plot(group_data.timestamp, group_data.extIns_roll, 'DisplayName', 'Roll');
			hold on;
			plot(group_data.timestamp, group_data.extIns_pitch, 'DisplayName', 'Pitch');
			plot(group_data.timestamp, group_data.extIns_yaw, 'DisplayName', 'Yaw');
			plot(group_data.timestamp, group_data.extIns_roll_rate, 'DisplayName', 'Roll Rate');
			plot(group_data.timestamp, group_data.extIns_pitch_rate, 'DisplayName', 'Pitch Rate');
			plot(group_data.timestamp, group_data.extIns_yaw_rate, 'DisplayName', 'Yaw Rate');
			plot(group_data.timestamp, group_data.extIns_xAcc, 'DisplayName', 'XAcc');
			plot(group_data.timestamp, group_data.extIns_yAcc, 'DisplayName', 'YAcc');
			plot(group_data.timestamp, group_data.extIns_zAcc, 'DisplayName', 'ZAcc');
			xlabel('Timestamp');
			ylabel('Sensor ExtIns Attitude');
			legend;
			grid on;

			subplot(5, 1, 4);
			plot(group_data.timestamp, group_data.extIns_lon, 'DisplayName', 'Longitude');
			hold on;
			plot(group_data.timestamp, group_data.extIns_lat, 'DisplayName', 'Latitude');
			plot(group_data.timestamp, group_data.extIns_alt, 'DisplayName', 'Altitude');
			plot(group_data.timestamp, group_data.extIns_vel_n, 'DisplayName', 'Velocity North');
			plot(group_data.timestamp, group_data.extIns_vel_e, 'DisplayName', 'Velocity East');
			plot(group_data.timestamp, group_data.extIns_vel_d, 'DisplayName', 'Velocity Down');
			xlabel('Timestamp');
			ylabel('Sensor ExtIns Position');
			legend;
			grid on;

			subplot(5, 1, 5);
			plot(group_data.timestamp, group_data.extIns_gps_true_heading_deg, 'DisplayName', 'GPS True Heading');
			hold on;
			plot(group_data.timestamp, group_data.extIns_posAccuracy_lat_raw, 'DisplayName', 'Lat Raw');
			plot(group_data.timestamp, group_data.extIns_posAccuracy_lon_raw, 'DisplayName', 'Lon Raw');
			plot(group_data.timestamp, group_data.extIns_posAccuracy_alt_raw, 'DisplayName', 'Alt Raw');
			xlabel('Timestamp');
			ylabel('Sensor ExtIns HDT for SBG');
			legend;
			grid on;
		else
			disp('Timestamp data is missing or empty, skipping plot.');
		end
	end

	% Plot airspeed inside fields
	if strcmp(group_name, 'airspeed_inside_data')
		if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
		isfield(group_data, 'indicated_airspeed_inside') && ...
		isfield(group_data, 'true_airspeed_inside')

			figure('Name', 'Parsed Airspeed Inside Data');
			plot(group_data.timestamp, group_data.indicated_airspeed_inside, 'DisplayName', 'Indicated Airspeed Inside');
			hold on;
			plot(group_data.timestamp, group_data.true_airspeed_inside, 'DisplayName', 'True Airspeed Inside');
			xlabel('Timestamp');
			ylabel('Airspeed Inside');
			legend;
			grid on;
		else
			disp('Timestamp data is missing or empty, skipping plot.');
		end
	end

	% Plot vehicle attitude fields
	if strcmp(group_name, 'vehicle_attitude_data')
		if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
		isfield(group_data, 'roll') && ...
		isfield(group_data, 'pitch') && ...
		isfield(group_data, 'yaw') && ...
		isfield(group_data, 'roll_rate') && ...
		isfield(group_data, 'pitch_rate') && ...
		isfield(group_data, 'yaw_rate')

			figure('Name', 'Parsed Vehicle Attitude Data');
			plot(group_data.timestamp, group_data.roll, 'DisplayName', 'Roll');
			hold on;
			plot(group_data.timestamp, group_data.pitch, 'DisplayName', 'Pitch');
			plot(group_data.timestamp, group_data.yaw, 'DisplayName', 'Yaw');
			plot(group_data.timestamp, group_data.roll_rate, 'DisplayName', 'Roll Rate');
			plot(group_data.timestamp, group_data.pitch_rate, 'DisplayName', 'Pitch Rate');
			plot(group_data.timestamp, group_data.yaw_rate, 'DisplayName', 'Yaw Rate');
			xlabel('Timestamp');
			ylabel('Vehicle Attitude');
			legend;
			grid on;
		else
			disp('Timestamp data is missing or empty, skipping plot.');
		end
	end

	% Plot vehicle global position fields
	if strcmp(group_name, 'vehicle_global_position_data')
		if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
		isfield(group_data, 'lon') && ...
		isfield(group_data, 'lat') && ...
		isfield(group_data, 'alt') && ...
		isfield(group_data, 'vel_n') && ...
		isfield(group_data, 'vel_e') && ...
		isfield(group_data, 'vel_d') && ...
		isfield(group_data, 'eph') && ...
		isfield(group_data, 'epv') && ...
		isfield(group_data, 'Vg_2d') && ...
		isfield(group_data, 'Vg_3d')

			figure('Name', 'Parsed Vehicle Global Position Data');
			plot(group_data.timestamp, group_data.lon, 'DisplayName', 'Lon');
			hold on;
			plot(group_data.timestamp, group_data.lat, 'DisplayName', 'Lat');
			plot(group_data.timestamp, group_data.alt, 'DisplayName', 'Alt');
			plot(group_data.timestamp, group_data.vel_n, 'DisplayName', 'vel_n');
			plot(group_data.timestamp, group_data.vel_e, 'DisplayName', 'vel_e');
			plot(group_data.timestamp, group_data.vel_d, 'DisplayName', 'vel_d');
			plot(group_data.timestamp, group_data.eph, 'DisplayName', 'EPH');
			plot(group_data.timestamp, group_data.epv, 'DisplayName', 'EPV');
			plot(group_data.timestamp, group_data.Vg_2d, 'DisplayName', 'Vg 2D');
			plot(group_data.timestamp, group_data.Vg_3d, 'DisplayName', 'Vg 3D');
			xlabel('Timestamp');
			ylabel('Vehicle Global Position');
			legend;
			grid on;
			drawnow; % Force MATLAB to update the figure window
		else
			disp('Timestamp data is missing or empty, skipping plot.');
		end
	end

	% Plot airspeed fields
	if strcmp(group_name, 'airspeed_data')
		if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
		isfield(group_data, 'indicated_airspeed') && ...
		isfield(group_data, 'true_airspeed')

			figure('Name', 'Parsed Airspeed Data');
			plot(group_data.timestamp, group_data.indicated_airspeed, 'DisplayName', 'Indicated Airspeed');
			hold on;
			plot(group_data.timestamp, group_data.true_airspeed, 'DisplayName', 'True Airspeed');
			xlabel('Timestamp');
			ylabel('Airspeed');
			legend;
			grid on;
		else
			disp('Timestamp data is missing or empty, skipping plot.');
		end
	end

	% Plot vehicle sensor manage fields
	if strcmp(group_name, 'vehicle_sensor_manage_data')
		if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
		isfield(group_data, 'pos_src') && ...
		isfield(group_data, 'att_src') && ...
		isfield(group_data, 'yaw_src') && ...
		isfield(group_data, 'alt_src') && ...
		isfield(group_data, 'Vg_src') && ...
		isfield(group_data, 'Vi_src') && ...
		isfield(group_data, 'Valid_interINS_ATT') && ...
		isfield(group_data, 'Valid_interINS_NAV') && ...
		isfield(group_data, 'Valid_interINS_baroAlt') && ...
		isfield(group_data, 'Valid_interINS_GNSS') && ...
		isfield(group_data, 'Valid_interINS_Vi') && ...
		isfield(group_data, 'Valid_interINS_MAG') && ...
		isfield(group_data, 'Valid_extINS_ATT') && ...
		isfield(group_data, 'Valid_extINS_NAV') && ...
		isfield(group_data, 'Valid_extINS_baroAlt') && ...
		isfield(group_data, 'Valid_extINS_GNSS') && ...
		isfield(group_data, 'Valid_extINS_Vi') && ...
		isfield(group_data, 'Valid_extINS_MAG') && ...
		isfield(group_data, 'Valid_extINS_HDT')

			figure('Name', 'Parsed Vehicle Sensor Manage Data');
			
			subplot(3, 1, 1);
			plot(group_data.timestamp, group_data.pos_src, 'DisplayName', 'Pos Src');
			hold on;
			plot(group_data.timestamp, group_data.att_src, 'DisplayName', 'Att Src');
			plot(group_data.timestamp, group_data.yaw_src, 'DisplayName', 'Yaw Src');
			plot(group_data.timestamp, group_data.alt_src, 'DisplayName', 'Alt Src');
			plot(group_data.timestamp, group_data.Vg_src, 'DisplayName', 'Vg Src');
			plot(group_data.timestamp, group_data.Vi_src, 'DisplayName', 'Vi Src');
			xlabel('Timestamp');
			ylabel('Sensor Src');
			legend;
			grid on;

			subplot(3, 1, 2);
			plot(group_data.timestamp, group_data.Valid_interINS_ATT, 'DisplayName', 'Valid InterINS ATT');
			hold on;
			plot(group_data.timestamp, group_data.Valid_interINS_NAV, 'DisplayName', 'Valid InterINS NAV');
			plot(group_data.timestamp, group_data.Valid_interINS_baroAlt, 'DisplayName', 'Valid InterINS Baro Alt');
			plot(group_data.timestamp, group_data.Valid_interINS_GNSS, 'DisplayName', 'Valid InterINS GNSS');
			plot(group_data.timestamp, group_data.Valid_interINS_Vi, 'DisplayName', 'Valid InterINS Vi');
			plot(group_data.timestamp, group_data.Valid_interINS_MAG, 'DisplayName', 'Valid InterINS MAG');
			xlabel('Timestamp');
			ylabel('Valid InterINS');
			legend;
			grid on;

			subplot(3, 1, 3);
			plot(group_data.timestamp, group_data.Valid_extINS_ATT, 'DisplayName', 'Valid ExtINS ATT');
			hold on;
			plot(group_data.timestamp, group_data.Valid_extINS_NAV, 'DisplayName', 'Valid ExtINS NAV');
			plot(group_data.timestamp, group_data.Valid_extINS_baroAlt, 'DisplayName', 'Valid ExtINS Baro Alt');
			plot(group_data.timestamp, group_data.Valid_extINS_GNSS, 'DisplayName', 'Valid ExtINS GNSS');
			plot(group_data.timestamp, group_data.Valid_extINS_Vi, 'DisplayName', 'Valid ExtINS Vi');
			plot(group_data.timestamp, group_data.Valid_extINS_MAG, 'DisplayName', 'Valid ExtINS MAG');
			plot(group_data.timestamp, group_data.Valid_extINS_HDT, 'DisplayName', 'Valid ExtINS HDT');
			xlabel('Timestamp');
			ylabel('Valid ExtINS');
			legend;
			grid on;
		else
			disp('Timestamp data is missing or empty, skipping plot.');
		end
	end

	% Plot vehicle attitude setpoint fields
	% if strcmp(group_name, 'vehicle_attitude_setpoint_data')
	%     if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
	%     isfield(group_data, 'setpoint_roll') && ...
	%     isfield(group_data, 'setpoint_pitch') && ...
	%     isfield(group_data, 'setpoint_yaw') && ...
	%     isfield(group_data, 'setpoint_thrust') && ...
	%     isfield(group_data, 'setpoint_Vi') && ...
	%     isfield(group_data, 'setpoint_alt') && ...
	%     isfield(group_data, 'setpoint_hdot') && ...
	%     isfield(group_data, 'setpoint_Track_dY') && ...
	%     isfield(group_data, 'setpoint_Track_Vy') && ...
	%     isfield(group_data, 'setpoint_brake') && ...
	%     isfield(group_data, 'LonCtlType') && ...
	%     isfield(group_data, 'LatCtlType') && ...
	%     isfield(group_data, 'ThrustCtlType') && ...
	%     isfield(group_data, 'TaxiCtlType') && ...
	%     isfield(group_data, 'rollRCdirect') && ...
	%     isfield(group_data, 'pitchRCdirect') && ...
	%     isfield(group_data, 'yawRCdirect') && ...
	%     isfield(group_data, 'actCmd_ail_deg') && ...
	%     isfield(group_data, 'actCmd_ele_deg') && ...
	%     isfield(group_data, 'actCmd_rud_deg') && ...
	%     isfield(group_data, 'actCmd_throttle_percent') && ...
	%     isfield(group_data, 'actCmd_frontWheel_deg') && ...
	%     isfield(group_data, 'feedforward_pitch_deg') && ...
	%     isfield(group_data, 'feedforward_throttle_norm1')

	%         figure('Name', 'Parsed Vehicle Attitude Setpoint Data');
			
	%         subplot(2, 1, 1);
	%         plot(group_data.timestamp, group_data.setpoint_roll, 'DisplayName', 'Setpoint Roll');
	%         hold on;
	%         plot(group_data.timestamp, group_data.setpoint_pitch, 'DisplayName', 'Setpoint Pitch');
	%         plot(group_data.timestamp, group_data.setpoint_yaw, 'DisplayName', 'Setpoint Yaw');
	%         plot(group_data.timestamp, group_data.setpoint_thrust, 'DisplayName', 'Setpoint Thrust');
	%         plot(group_data.timestamp, group_data.setpoint_Vi, 'DisplayName', 'Setpoint Vi');
	%         plot(group_data.timestamp, group_data.setpoint_alt, 'DisplayName', 'Setpoint Alt');
	%         plot(group_data.timestamp, group_data.setpoint_hdot, 'DisplayName', 'Setpoint Hdot');
	%         plot(group_data.timestamp, group_data.setpoint_Track_dY, 'DisplayName', 'Setpoint Track dY');
	%         plot(group_data.timestamp, group_data.setpoint_Track_Vy, 'DisplayName', 'Setpoint Track Vy');
	%         plot(group_data.timestamp, group_data.setpoint_brake, 'DisplayName', 'Setpoint Brake');
	%         plot(group_data.timestamp, group_data.LonCtlType, 'DisplayName', 'Lon Ctl Type');
	%         plot(group_data.timestamp, group_data.LatCtlType, 'DisplayName', 'Lat Ctl Type');
	%         plot(group_data.timestamp, group_data.ThrustCtlType, 'DisplayName', 'Thrust Ctl Type');
	%         plot(group_data.timestamp, group_data.TaxiCtlType, 'DisplayName', 'Taxi Ctl Type');
	%         xlabel('Timestamp');
	%         ylabel('Vehicle Attitude Setpoint1');
	%         legend;
	%         grid on;

	%         subplot(2, 1, 2);
	%         plot(group_data.timestamp, group_data.rollRCdirect, 'DisplayName', 'Roll RC Direct');
	%         hold on;
	%         plot(group_data.timestamp, group_data.pitchRCdirect, 'DisplayName', 'Pitch RC Direct');
	%         plot(group_data.timestamp, group_data.yawRCdirect, 'DisplayName', 'Yaw RC Direct');
	%         plot(group_data.timestamp, group_data.actCmd_ail_deg, 'DisplayName', 'Act Cmd Ail Deg');
	%         plot(group_data.timestamp, group_data.actCmd_ele_deg, 'DisplayName', 'Act Cmd Ele Deg');
	%         plot(group_data.timestamp, group_data.actCmd_rud_deg, 'DisplayName', 'Act Cmd Rud Deg');
	%         plot(group_data.timestamp, group_data.actCmd_throttle_percent, 'DisplayName', 'Act Cmd Throttle Percent');
	%         plot(group_data.timestamp, group_data.actCmd_frontWheel_deg, 'DisplayName', 'Act Cmd Front Wheel Deg');
	%         plot(group_data.timestamp, group_data.feedforward_pitch_deg, 'DisplayName', 'Feedforward Pitch Deg');
	%         plot(group_data.timestamp, group_data.feedforward_throttle_norm1, 'DisplayName', 'Feedforward Throttle Norm1');
	%         xlabel('Timestamp');
	%         ylabel('Vehicle Attitude Setpoint2');
	%         legend;
	%         grid on;
	%     else
	%         disp('Timestamp data is missing or empty, skipping plot.');
	%     end
	% end

	% Plot control law theta fields
	if strcmp(group_name, 'control_law_theta_data')
		if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
		isfield(group_data, 'theta_cmd') && ...
		isfield(group_data, 'theta_cmd_phi') && ...
		isfield(group_data, 'theta_var') && ...
		isfield(group_data, 'theta_integra') && ...
		isfield(group_data, 'theta') && ...
		isfield(group_data, 'ele') && ...
		isfield(group_data, 'Q') && ...
		isfield(group_data, 'ctrl_type_theta')

			figure('Name', 'Parsed Control Law Theta FW Data');
			plot(group_data.timestamp, group_data.theta_cmd, 'DisplayName', 'Theta Cmd');
			hold on;
			plot(group_data.timestamp, group_data.theta_cmd_phi, 'DisplayName', 'Theta Cmd Phi');
			plot(group_data.timestamp, group_data.theta_var, 'DisplayName', 'Theta Var');
			plot(group_data.timestamp, group_data.theta_integra, 'DisplayName', 'Theta Integra');
			plot(group_data.timestamp, group_data.theta, 'DisplayName', 'Theta');
			plot(group_data.timestamp, group_data.ele, 'DisplayName', 'Ele');
			plot(group_data.timestamp, group_data.Q, 'DisplayName', 'Q');
			plot(group_data.timestamp, group_data.ctrl_type_theta, 'DisplayName', 'Ctrl Type Theta');
			xlabel('Timestamp');
			ylabel('Control Law Theta');
			legend;
			grid on;
		else
			disp('Timestamp data is missing or empty, skipping plot.');
		end
	end

	% Plot control law phi fields
	if strcmp(group_name, 'control_law_phi_data')
		if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
		isfield(group_data, 'dyaw') && ...
		isfield(group_data, 'psi2phicmd_integra') && ...
		isfield(group_data, 'phi_cmd') && ...
		isfield(group_data, 'phi_var') && ...
		isfield(group_data, 'phi_integra') && ...
		isfield(group_data, 'phi') && ...
		isfield(group_data, 'ail') && ...
		isfield(group_data, 'P') && ...
		isfield(group_data, 'ctrl_type_phi')

			figure('Name', 'Parsed Control Law Phi Data');
			plot(group_data.timestamp, group_data.dyaw, 'DisplayName', 'Dyaw');
			hold on;
			plot(group_data.timestamp, group_data.psi2phicmd_integra, 'DisplayName', 'Psi2phicmd Integra');
			plot(group_data.timestamp, group_data.phi_cmd, 'DisplayName', 'Phi Cmd');
			plot(group_data.timestamp, group_data.phi_var, 'DisplayName', 'Phi Var');
			plot(group_data.timestamp, group_data.phi_integra, 'DisplayName', 'Phi Integra');
			plot(group_data.timestamp, group_data.phi, 'DisplayName', 'Phi');
			plot(group_data.timestamp, group_data.ail, 'DisplayName', 'Ail');
			plot(group_data.timestamp, group_data.P, 'DisplayName', 'P');
			plot(group_data.timestamp, group_data.ctrl_type_phi, 'DisplayName', 'Ctrl Type Phi');
			xlabel('Timestamp');
			ylabel('Control Law Phi');
			legend;
			grid on;
		else
			disp('Timestamp data is missing or empty, skipping plot.');
		end
	end

	% Plot control law psi fields
	if strcmp(group_name, 'control_law_psi_data')
		if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
		isfield(group_data, 'yaw_ctl_mode') && ...
		isfield(group_data, 'psi_cmd') && ...
		isfield(group_data, 'yaw_rate_cmd') && ...
		isfield(group_data, 'yaw_rate_var') && ...
		isfield(group_data, 'R') && ...
		isfield(group_data, 'yaw_rate_integar') && ...
		isfield(group_data, 'taxi_rud_u_integra_dY') && ...
		isfield(group_data, 'taxi_rud_u_dY') && ...
		isfield(group_data, 'taxi_rud_u_psi') && ...
		isfield(group_data, 'Rud') && ...
		isfield(group_data, 'psi') && ...
		isfield(group_data, 'ctrl_type_yaw')

			figure('Name', 'Parsed Control Law Psi Data');
			plot(group_data.timestamp, group_data.yaw_ctl_mode, 'DisplayName', 'Yaw Ctl Mode');
			hold on;
			plot(group_data.timestamp, group_data.psi_cmd, 'DisplayName', 'Psi Cmd');
			plot(group_data.timestamp, group_data.yaw_rate_cmd, 'DisplayName', 'Yaw Rate Cmd');
			plot(group_data.timestamp, group_data.yaw_rate_var, 'DisplayName', 'Yaw Rate Var');
			plot(group_data.timestamp, group_data.R, 'DisplayName', 'R');
			plot(group_data.timestamp, group_data.yaw_rate_integar, 'DisplayName', 'Yaw Rate Integar');
			plot(group_data.timestamp, group_data.taxi_rud_u_integra_dY, 'DisplayName', 'Taxi Rud U Integra dY');
			plot(group_data.timestamp, group_data.taxi_rud_u_dY, 'DisplayName', 'Taxi Rud U dY');
			plot(group_data.timestamp, group_data.taxi_rud_u_psi, 'DisplayName', 'Taxi Rud U Psi');
			plot(group_data.timestamp, group_data.Rud, 'DisplayName', 'Rud');
			plot(group_data.timestamp, group_data.psi, 'DisplayName', 'psi');
			plot(group_data.timestamp, group_data.ctrl_type_yaw, 'DisplayName', 'Ctrl Type Yaw');
			xlabel('Timestamp');
			ylabel('Control Law Psi');
			legend;
			grid on;
		else
			disp('Timestamp data is missing or empty, skipping plot.');
		end
	end

	% Plot control law thrust fields
	if strcmp(group_name, 'control_law_thrust_data')
		if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
		isfield(group_data, 'vx_src') && ...
		isfield(group_data, 'vx_cmd') && ...
		isfield(group_data, 'vx_var') && ...
		isfield(group_data, 'vx_integra') && ...
		isfield(group_data, 'thrust_u') && ...
		isfield(group_data, 'thrust_var') && ...
		isfield(group_data, 'ctrl_type_thrust') && ...
		isfield(group_data, 'vias') && ...
		isfield(group_data, 'vground')

			figure('Name', 'Parsed Control Law Thrust Data');
			plot(group_data.timestamp, group_data.vx_src, 'DisplayName', 'Vx Src');
			hold on;
			plot(group_data.timestamp, group_data.vx_cmd, 'DisplayName', 'Vx Cmd');
			plot(group_data.timestamp, group_data.vx_var, 'DisplayName', 'Vx Var');
			plot(group_data.timestamp, group_data.vx_integra, 'DisplayName', 'Vx Integra');
			plot(group_data.timestamp, group_data.thrust_u, 'DisplayName', 'Thrust U');
			plot(group_data.timestamp, group_data.thrust_var, 'DisplayName', 'Thrust Var');
			plot(group_data.timestamp, group_data.ctrl_type_thrust, 'DisplayName', 'Ctrl Type Thrust');
			plot(group_data.timestamp, group_data.vias, 'DisplayName', 'Vias');
			plot(group_data.timestamp, group_data.vground, 'DisplayName', 'Vground');
			xlabel('Timestamp');
			ylabel('Control Law Thrust');
			legend;
			grid on;
		else
			disp('Timestamp data is missing or empty, skipping plot.');
		end
	end

	% Plot control law wheel fields
	if strcmp(group_name, 'control_law_wheel_data')
		if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
			isfield(group_data, 'wheel_front_u_integra_dY') && ...
			isfield(group_data, 'wheel_front_u_dY') && ...
			isfield(group_data, 'wheel_front_u_psi') && ...
			isfield(group_data, 'wheel_front_u')

			figure('Name', 'Parsed Control Law Wheel Data');
			plot(group_data.timestamp, group_data.wheel_front_u_integra_dY, 'DisplayName', 'Wheel Front U Integra dY');
			hold on;
			plot(group_data.timestamp, group_data.wheel_front_u_dY, 'DisplayName', 'Wheel Front U dY');
			plot(group_data.timestamp, group_data.wheel_front_u_psi, 'DisplayName', 'Wheel Front U Psi');
			plot(group_data.timestamp, group_data.wheel_front_u, 'DisplayName', 'Wheel Front U');
			xlabel('Timestamp');
			ylabel('Control Law Wheel');
			legend;
			grid on;
			drawnow; % Force MATLAB to update the figure window
		else
			disp('Timestamp data is missing or empty, skipping plot.');
		end
	end

	% Plot control law break fields
	if strcmp(group_name, 'control_law_break_data')
		if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
			isfield(group_data, 'break_cmd') && ...
			isfield(group_data, 'break_u')

			figure('Name', 'Parsed Control Law Break Data');
			plot(group_data.timestamp, group_data.break_cmd, 'DisplayName', 'Break Cmd');
			hold on;
			plot(group_data.timestamp, group_data.break_u, 'DisplayName', 'Break U');
			xlabel('Timestamp');
			ylabel('Control Law Break');
			legend;
			grid on;
		else
			disp('Timestamp data is missing or empty, skipping plot.');
		end
	end

	% Plot control law alt fields
	if strcmp(group_name, 'control_law_alt_data')
		if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
			isfield(group_data, 'h_cmd') && ...
			isfield(group_data, 'h') && ...
			isfield(group_data, 'hdot_cmd') && ...
			isfield(group_data, 'hdot_cmd_h') && ...
			isfield(group_data, 'hdot_var') && ...
			isfield(group_data, 'hdot_integra') && ...
			isfield(group_data, 'hdot') && ...
			isfield(group_data, 'theta_trim') && ...
			isfield(group_data, 'theta_cmd') && ...
			isfield(group_data, 'ctrl_type_lon')

			figure('Name', 'Parsed Control Law Alt Data');
			plot(group_data.timestamp, group_data.h_cmd, 'DisplayName', 'H Cmd');
			hold on;
			plot(group_data.timestamp, group_data.h, 'DisplayName', 'H');
			plot(group_data.timestamp, group_data.hdot_cmd, 'DisplayName', 'Hdot Cmd');
			plot(group_data.timestamp, group_data.hdot_cmd_h, 'DisplayName', 'Hdot Cmd H');
			plot(group_data.timestamp, group_data.hdot_var, 'DisplayName', 'Hdot Var');
			plot(group_data.timestamp, group_data.hdot_integra, 'DisplayName', 'Hdot Integra');
			plot(group_data.timestamp, group_data.hdot, 'DisplayName', 'Hdot');
			plot(group_data.timestamp, group_data.theta_trim, 'DisplayName', 'Theta Trim');
			plot(group_data.timestamp, group_data.theta_cmd, 'DisplayName', 'Theta Cmd');
			plot(group_data.timestamp, group_data.ctrl_type_lon, 'DisplayName', 'Ctrl Type Lon');
			xlabel('Timestamp');
			ylabel('Control Law Alt');
			legend;
			grid on;
			drawnow; % Force MATLAB to update the figure window
		else
			disp('Timestamp data is missing or empty, skipping plot.');
		end
	end

	% Plot control law track fields
	if strcmp(group_name, 'control_law_track_data')
		if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
			isfield(group_data, 'track_vy') && ...
			isfield(group_data, 'track_dy') && ...
			isfield(group_data, 'track_dl') && ...
			isfield(group_data, 'track_psi') && ...
			isfield(group_data, 'track_vycmd') && ...
			isfield(group_data, 'phicmd_vy_integra') && ...
			isfield(group_data, 'PhiCmd_Vy') && ...
			isfield(group_data, 'PhiCmd_Psi')

			figure('Name', 'Parsed Control Law Track Data');
			plot(group_data.timestamp, group_data.track_vy, 'DisplayName', 'Track Vy');
			hold on;
			plot(group_data.timestamp, group_data.track_dy, 'DisplayName', 'Track dY');
			plot(group_data.timestamp, group_data.track_dl, 'DisplayName', 'Track dL');
			plot(group_data.timestamp, group_data.track_psi, 'DisplayName', 'Track Psi');
			plot(group_data.timestamp, group_data.track_vycmd, 'DisplayName', 'Track Vy Cmd');
			plot(group_data.timestamp, group_data.phicmd_vy_integra, 'DisplayName', 'Phicmd Vy Integra');
			plot(group_data.timestamp, group_data.PhiCmd_Vy, 'DisplayName', 'Phi Cmd Vy');
			plot(group_data.timestamp, group_data.PhiCmd_Psi, 'DisplayName', 'Phi Cmd Psi');
			xlabel('Timestamp');
			ylabel('Control Law Track');
			legend;
			grid on;
			drawnow; % Force MATLAB to update the figure window
		else
			disp('Timestamp data is missing or empty, skipping plot.');
		end
	end

	% Plot control law XYZ MC fields
	if strcmp(group_name, 'control_law_xyz_mc_data')
		if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
		isfield(group_data, 'theta_cmd_mc') && ...
		isfield(group_data, 'theta_mc') && ...
		isfield(group_data, 'thetaRate_cmd_mc') && ...
		isfield(group_data, 'thetaRate_int_mc') && ...
		isfield(group_data, 'thetaRate_mc') && ...
		isfield(group_data, 'thetaRate_filter_mc') && ...
		isfield(group_data, 'theta_M_mc') && ...
		isfield(group_data, 'phi_cmd_mc') && ...
		isfield(group_data, 'phi_mc') && ...
		isfield(group_data, 'phiRate_cmd_mc') && ...
		isfield(group_data, 'phiRate_int_mc') && ...
		isfield(group_data, 'phiRate_mc') && ...
		isfield(group_data, 'phiRate_filter_mc') && ...
		isfield(group_data, 'phi_M_mc') && ...
		isfield(group_data, 'psi_ctlMod_mc') && ...
		isfield(group_data, 'psi_cmd_mc') && ...
		isfield(group_data, 'psi_mc') && ...
		isfield(group_data, 'psiRate_cmd_mc') && ...
		isfield(group_data, 'psiRate_int_mc') && ...
		isfield(group_data, 'psiRate_mc') && ...
		isfield(group_data, 'psiRate_filter_mc') && ...
		isfield(group_data, 'psi_M_mc')

			figure('Name', 'Parsed Control Law XYZ MC Data');
			
			% Plot Phi Command and Phi Rate Command
			subplot(4, 1, 1);
			plot(group_data.timestamp, group_data.phi_cmd_mc, 'DisplayName', 'Phi Cmd MC');
			hold on;
			plot(group_data.timestamp, group_data.phi_mc, 'DisplayName', 'Phi MC');
			plot(group_data.timestamp, group_data.phiRate_cmd_mc, 'DisplayName', 'Phi Rate Cmd MC');
			plot(group_data.timestamp, group_data.phiRate_int_mc, 'DisplayName', 'Phi Rate Int MC');
			plot(group_data.timestamp, group_data.phiRate_mc, 'DisplayName', 'Phi Rate MC');
			plot(group_data.timestamp, group_data.phiRate_filter_mc, 'DisplayName', 'Phi Rate Filter MC');
			plot(group_data.timestamp, group_data.phi_M_mc, 'DisplayName', 'Phi M MC');
			xlabel('Timestamp');
			ylabel('Phi Commands');
			legend;
			grid on;

			% Plot Theta Command and Theta Rate Command
			subplot(4, 1, 2);
			plot(group_data.timestamp, group_data.theta_cmd_mc, 'DisplayName', 'Theta Cmd MC');
			hold on;
			plot(group_data.timestamp, group_data.theta_mc, 'DisplayName', 'Theta MC');
			plot(group_data.timestamp, group_data.thetaRate_cmd_mc, 'DisplayName', 'Theta Rate Cmd MC');
			plot(group_data.timestamp, group_data.thetaRate_int_mc, 'DisplayName', 'Theta Rate Int MC');
			plot(group_data.timestamp, group_data.thetaRate_mc, 'DisplayName', 'Theta Rate MC');
			plot(group_data.timestamp, group_data.thetaRate_filter_mc, 'DisplayName', 'Theta Rate Filter MC');
			plot(group_data.timestamp, group_data.theta_M_mc, 'DisplayName', 'Theta M MC');
			xlabel('Timestamp');
			ylabel('Theta Commands');
			legend;
			grid on;

			% Plot Psi Command and Psi Rate Command
			subplot(4, 1, 3);
			plot(group_data.timestamp, group_data.psi_cmd_mc, 'DisplayName', 'Psi Cmd MC');
			hold on;
			plot(group_data.timestamp, group_data.psi_mc, 'DisplayName', 'Psi MC');
			plot(group_data.timestamp, group_data.psiRate_cmd_mc, 'DisplayName', 'Psi Rate Cmd MC');
			plot(group_data.timestamp, group_data.psiRate_int_mc, 'DisplayName', 'Psi Rate Int MC');
			plot(group_data.timestamp, group_data.psiRate_mc, 'DisplayName', 'Psi Rate MC');
			plot(group_data.timestamp, group_data.psiRate_filter_mc, 'DisplayName', 'Psi Rate Filter MC');
			plot(group_data.timestamp, group_data.psi_M_mc, 'DisplayName', 'Psi M MC');
			xlabel('Timestamp');
			ylabel('Psi Commands');
			legend;
			grid on;

			% Plot Height Command and Height Rate Command
			subplot(4, 1, 4);
			plot(group_data.timestamp, group_data.psi_ctlMod_mc, 'DisplayName', 'Psi Control Mode MC');
			xlabel('Timestamp');
			ylabel('Control Mode');
			legend;
			grid on;
		else
			disp('Timestamp data is missing or empty, skipping plot.');
		end
	end

	% Plot control law vtol fields
	if strcmp(group_name, 'control_law_vtol_data')
		if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
			isfield(group_data, 'fw_thr_weight') && ...
			isfield(group_data, 'fw_roll_weight') && ...
			isfield(group_data, 'fw_pitch_weight') && ...
			isfield(group_data, 'fw_yaw_weight') && ...
			isfield(group_data, 'mc_thr_weight') && ...
			isfield(group_data, 'mc_roll_weight') && ...
			isfield(group_data, 'mc_pitch_weight') && ...
			isfield(group_data, 'mc_yaw_weight') && ...
			isfield(group_data, 'gain_fw')

			figure('Name', 'Parsed Control Law VTOL Data');
			
			% Plot Fixed-Wing Weights
			subplot(3, 1, 1);
			plot(group_data.timestamp, group_data.fw_thr_weight, 'DisplayName', 'FW Thrust Weight');
			hold on;
			plot(group_data.timestamp, group_data.fw_roll_weight, 'DisplayName', 'FW Roll Weight');
			plot(group_data.timestamp, group_data.fw_pitch_weight, 'DisplayName', 'FW Pitch Weight');
			plot(group_data.timestamp, group_data.fw_yaw_weight, 'DisplayName', 'FW Yaw Weight');
			xlabel('Timestamp');
			ylabel('FW Weights');
			legend;
			grid on;

			% Plot Multicopter Weights
			subplot(3, 1, 2);
			plot(group_data.timestamp, group_data.mc_thr_weight, 'DisplayName', 'MC Thrust Weight');
			hold on;
			plot(group_data.timestamp, group_data.mc_roll_weight, 'DisplayName', 'MC Roll Weight');
			plot(group_data.timestamp, group_data.mc_pitch_weight, 'DisplayName', 'MC Pitch Weight');
			plot(group_data.timestamp, group_data.mc_yaw_weight, 'DisplayName', 'MC Yaw Weight');
			xlabel('Timestamp');
			ylabel('MC Weights');
			legend;
			grid on;

			% Plot Gain
			subplot(3, 1, 3);
			plot(group_data.timestamp, group_data.gain_fw, 'DisplayName', 'Gain FW');
			xlabel('Timestamp');
			ylabel('Gain');
			legend;
			grid on;
		else
			disp('Timestamp data is missing or empty, skipping plot.');
		end
	end

	% % Plot vehicle local position setpoint fields
	% if strcmp(group_name, 'vehicle_local_position_setpoint_data')
	%     if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
	%        isfield(group_data, 'Sp_Z') && ...
	%        isfield(group_data, 'Sp_Vz') && ...
	%        isfield(group_data, 'Hdot_Int') && ...
	%        isfield(group_data, 'F_thrust') && ...
	%        isfield(group_data, 'CtrlType_H')

	%         figure('Name', 'Parsed Vehicle Local Position Setpoint Data');
	%         plot(group_data.timestamp, group_data.Sp_Z, 'DisplayName', 'Sp Z');
	%         hold on;
	%         plot(group_data.timestamp, group_data.Sp_Vz, 'DisplayName', 'Sp Vz');
	%         plot(group_data.timestamp, group_data.Hdot_Int, 'DisplayName', 'Hdot Int');
	%         plot(group_data.timestamp, group_data.F_thrust, 'DisplayName', 'F Thrust');
	%         plot(group_data.timestamp, group_data.CtrlType_H, 'DisplayName', 'CtrlType H');
	%         xlabel('Timestamp');
	%         ylabel('Local Position Setpoint');
	%         legend;
	%         grid on;
	%     else
	%         disp('Timestamp data is missing or empty, skipping plot.');
	%     end
	% end

	% Plot control law track MC fields
	if strcmp(group_name, 'control_law_track_mc_data')
		if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
		isfield(group_data, 'xy_ctlMode_mc') && ...
		isfield(group_data, 'dL_mc') && ...
		isfield(group_data, 'Vx_cmd_mc') && ...
		isfield(group_data, 'Vx_var_mc') && ...
		isfield(group_data, 'Vx_int_mc') && ...
		isfield(group_data, 'Vx_mc') && ...
		isfield(group_data, 'dY_mc') && ...
		isfield(group_data, 'Vy_cmd_mc') && ...
		isfield(group_data, 'Vy_var_mc') && ...
		isfield(group_data, 'Vy_int_mc') && ...
		isfield(group_data, 'Vy_mc') && ...
		isfield(group_data, 'z_ctlMode_mc') && ...
		isfield(group_data, 'H_cmd_mc') && ...
		isfield(group_data, 'H_mc') && ...
		isfield(group_data, 'Hdot_cmd_mc') && ...
		isfield(group_data, 'Hdot_var_mc') && ...
		isfield(group_data, 'Hdot_int_mc') && ...
		isfield(group_data, 'Hdot_mc') && ...
		isfield(group_data, 'thrust_mc')

			figure('Name', 'Parsed Control Law Track MC Data');
			
			subplot(5, 1, 1);
			plot(group_data.timestamp, group_data.xy_ctlMode_mc, 'DisplayName', 'XY Control Mode MC');
			hold on;
			plot(group_data.timestamp, group_data.dL_mc, 'DisplayName', 'dL MC');
			xlabel('Timestamp');
			ylabel('XY Control Mode');
			title('XY Control Mode and dL MC');
			legend;
			grid on;

			subplot(5, 1, 2);
			plot(group_data.timestamp, group_data.Vx_cmd_mc, 'DisplayName', 'Vx Cmd MC');
			hold on;
			plot(group_data.timestamp, group_data.Vx_var_mc, 'DisplayName', 'Vx Var MC');
			plot(group_data.timestamp, group_data.Vx_int_mc, 'DisplayName', 'Vx Int MC');
			plot(group_data.timestamp, group_data.Vx_mc, 'DisplayName', 'Vx MC');
			xlabel('Timestamp');
			ylabel('Vx Commands');
			title('Vx Commands');
			legend;
			grid on;

			subplot(5, 1, 3);
			plot(group_data.timestamp, group_data.dY_mc, 'DisplayName', 'dY MC');
			hold on;
			plot(group_data.timestamp, group_data.Vy_cmd_mc, 'DisplayName', 'Vy Cmd MC');
			plot(group_data.timestamp, group_data.Vy_var_mc, 'DisplayName', 'Vy Var MC');
			plot(group_data.timestamp, group_data.Vy_int_mc, 'DisplayName', 'Vy Int MC');
			plot(group_data.timestamp, group_data.Vy_mc, 'DisplayName', 'Vy MC');
			xlabel('Timestamp');
			ylabel('Vy Commands');
			title('Vy Commands');
			legend;
			grid on;

			subplot(5, 1, 4);
			plot(group_data.timestamp, group_data.z_ctlMode_mc, 'DisplayName', 'Z Control Mode MC');
			hold on;
			plot(group_data.timestamp, group_data.H_cmd_mc, 'DisplayName', 'H Cmd MC');
			plot(group_data.timestamp, group_data.H_mc, 'DisplayName', 'H MC');
			plot(group_data.timestamp, group_data.Hdot_cmd_mc, 'DisplayName', 'Hdot Cmd MC');
			plot(group_data.timestamp, group_data.Hdot_var_mc, 'DisplayName', 'Hdot Var MC');
			plot(group_data.timestamp, group_data.Hdot_int_mc, 'DisplayName', 'Hdot Int MC');
			plot(group_data.timestamp, group_data.Hdot_mc, 'DisplayName', 'Hdot MC');
			xlabel('Timestamp');
			ylabel('Height Commands');
			title('Height Commands');
			legend;
			grid on;

			subplot(5, 1, 5);
			plot(group_data.timestamp, group_data.thrust_mc, 'DisplayName', 'Thrust MC');
			xlabel('Timestamp');
			ylabel('Thrust');
			title('Thrust MC');
			legend;
			grid on;
		else
			disp('Timestamp data is missing or empty, skipping plot.');
		end
	end

	% Plot actuator controls 0 fields
	if strcmp(group_name, 'actuator_controls_0_data')
		if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
		isfield(group_data, 'act_ctl1') && ...
		isfield(group_data, 'act_ctl2') && ...
		isfield(group_data, 'act_ctl3') && ...
		isfield(group_data, 'act_ctl4') && ...
		isfield(group_data, 'act_ctl5') && ...
		isfield(group_data, 'act_ctl6') && ...
		isfield(group_data, 'act_ctl7') && ...
		isfield(group_data, 'act_ctl8') && ...
		isfield(group_data, 'act_ctl9') && ...
		isfield(group_data, 'act_ctl10')

			figure('Name', 'Parsed Actuator Controls 0 Data');
			plot(group_data.timestamp, group_data.act_ctl1, 'DisplayName', 'Actuator Control 1');
			hold on;
			plot(group_data.timestamp, group_data.act_ctl2, 'DisplayName', 'Actuator Control 2');
			plot(group_data.timestamp, group_data.act_ctl3, 'DisplayName', 'Actuator Control 3');
			plot(group_data.timestamp, group_data.act_ctl4, 'DisplayName', 'Actuator Control 4');
			plot(group_data.timestamp, group_data.act_ctl5, 'DisplayName', 'Actuator Control 5');
			plot(group_data.timestamp, group_data.act_ctl6, 'DisplayName', 'Actuator Control 6');
			plot(group_data.timestamp, group_data.act_ctl7, 'DisplayName', 'Actuator Control 7');
			plot(group_data.timestamp, group_data.act_ctl8, 'DisplayName', 'Actuator Control 8');
			plot(group_data.timestamp, group_data.act_ctl9, 'DisplayName', 'Actuator Control 9');
			plot(group_data.timestamp, group_data.act_ctl10, 'DisplayName', 'Actuator Control 10');
			xlabel('Timestamp');
			ylabel('Actuator Controls 0');
			legend;
			grid on;
		else
			disp('Timestamp data is missing or empty, skipping plot.');
		end
	end

	% Plot actuator outputs fields
	if strcmp(group_name, 'actuator_outputs_data')
		if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
		isfield(group_data, 'act_out1') && ...
		isfield(group_data, 'act_out2') && ...
		isfield(group_data, 'act_out3') && ...
		isfield(group_data, 'act_out4') && ...
		isfield(group_data, 'act_out5') && ...
		isfield(group_data, 'act_out6') && ...
		isfield(group_data, 'act_out7') && ...
		isfield(group_data, 'act_out8') && ...
		isfield(group_data, 'act_out9') && ...
		isfield(group_data, 'act_out10')

			figure('Name', 'Parsed Actuator Outputs Data');
			plot(group_data.timestamp, group_data.act_out1, 'DisplayName', 'Actuator Output 1');
			hold on;
			plot(group_data.timestamp, group_data.act_out2, 'DisplayName', 'Actuator Output 2');
			plot(group_data.timestamp, group_data.act_out3, 'DisplayName', 'Actuator Output 3');
			plot(group_data.timestamp, group_data.act_out4, 'DisplayName', 'Actuator Output 4');
			plot(group_data.timestamp, group_data.act_out5, 'DisplayName', 'Actuator Output 5');
			plot(group_data.timestamp, group_data.act_out6, 'DisplayName', 'Actuator Output 6');
			plot(group_data.timestamp, group_data.act_out7, 'DisplayName', 'Actuator Output 7');
			plot(group_data.timestamp, group_data.act_out8, 'DisplayName', 'Actuator Output 8');
			plot(group_data.timestamp, group_data.act_out9, 'DisplayName', 'Actuator Output 9');
			plot(group_data.timestamp, group_data.act_out10, 'DisplayName', 'Actuator Output 10');
			xlabel('Timestamp');
			ylabel('Actuator Outputs');
			legend;
			grid on;
		else
			disp('Timestamp data is missing or empty, skipping plot.');
		end
	end

	% Plot actuator inputs fields
	if strcmp(group_name, 'actuator_inputs_data')
		if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
		isfield(group_data, 'act_pulse1') && ...
		isfield(group_data, 'act_pulse2') && ...
		isfield(group_data, 'act_pulse3') && ...
		isfield(group_data, 'act_pulse4') && ...
		isfield(group_data, 'act_pulse5') && ...
		isfield(group_data, 'act_pulse6') && ...
		isfield(group_data, 'act_pulse7') && ...
		isfield(group_data, 'act_pulse8') && ...
		isfield(group_data, 'act_pulse9') && ...
		isfield(group_data, 'act_pulse10')

			figure('Name', 'Parsed Actuator Inputs Data');
			plot(group_data.timestamp, group_data.act_pulse1, 'DisplayName', 'Actuator Pulse 1');
			hold on;
			plot(group_data.timestamp, group_data.act_pulse2, 'DisplayName', 'Actuator Pulse 2');
			plot(group_data.timestamp, group_data.act_pulse3, 'DisplayName', 'Actuator Pulse 3');
			plot(group_data.timestamp, group_data.act_pulse4, 'DisplayName', 'Actuator Pulse 4');
			plot(group_data.timestamp, group_data.act_pulse5, 'DisplayName', 'Actuator Pulse 5');
			plot(group_data.timestamp, group_data.act_pulse6, 'DisplayName', 'Actuator Pulse 6');
			plot(group_data.timestamp, group_data.act_pulse7, 'DisplayName', 'Actuator Pulse 7');
			plot(group_data.timestamp, group_data.act_pulse8, 'DisplayName', 'Actuator Pulse 8');
			plot(group_data.timestamp, group_data.act_pulse9, 'DisplayName', 'Actuator Pulse 9');
			plot(group_data.timestamp, group_data.act_pulse10, 'DisplayName', 'Actuator Pulse 10');
			xlabel('Timestamp');
			ylabel('Actuator Inputs');
			legend;
			grid on;
		else
			disp('Timestamp data is missing or empty, skipping plot.');
		end
	end

	if USE_EXTINS_1
		if strcmp(group_name, 'sensor_extIns_1_data')
			% Plot sensor extIns 300E fields
			if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
			isfield(group_data, 'extIns_Gx_raw') && ...
			isfield(group_data, 'extIns_Gy_raw') && ...
			isfield(group_data, 'extIns_Gz_raw') && ...
			isfield(group_data, 'extIns_Ax_raw') && ...
			isfield(group_data, 'extIns_Ay_raw') && ...
			isfield(group_data, 'extIns_Az_raw') && ...
			isfield(group_data, 'extIns_temp_raw') && ...
			isfield(group_data, 'extIns_fix_status') && ...
			isfield(group_data, 'extIns_flags') && ...
			isfield(group_data, 'extIns_num_SV') && ...
			isfield(group_data, 'extIns_year') && ...
			isfield(group_data, 'extIns_month') && ...
			isfield(group_data, 'extIns_day') && ...
			isfield(group_data, 'extIns_hour') && ...
			isfield(group_data, 'extIns_min') && ...
			isfield(group_data, 'extIns_sec') && ...
			isfield(group_data, 'extIns_roll') && ...
			isfield(group_data, 'extIns_pitch') && ...
			isfield(group_data, 'extIns_yaw') && ...
			isfield(group_data, 'extIns_roll_rate') && ...
			isfield(group_data, 'extIns_pitch_rate') && ...
			isfield(group_data, 'extIns_yaw_rate') && ...
			isfield(group_data, 'extIns_xAcc') && ...
			isfield(group_data, 'extIns_yAcc') && ...
			isfield(group_data, 'extIns_zAcc') && ...
			isfield(group_data, 'extIns_lon') && ...
			isfield(group_data, 'extIns_lat') && ...
			isfield(group_data, 'extIns_alt') && ...
			isfield(group_data, 'extIns_vel_n') && ...
			isfield(group_data, 'extIns_vel_e') && ...
			isfield(group_data, 'extIns_vel_d') && ...
			isfield(group_data, 'extIns_gps_true_heading_deg') && ...
			isfield(group_data, 'extIns_posAccuracy_lat_raw') && ...
			isfield(group_data, 'extIns_posAccuracy_lon_raw') && ...
			isfield(group_data, 'extIns_posAccuracy_alt_raw')

				figure('Name', 'Parsed Sensor ExtIns 300E Data');

				% Subplot 1: Raw sensor data
				subplot(6, 1, 1);
				plot(group_data.timestamp, group_data.extIns_Gx_raw, 'DisplayName', 'Gx raw');
				hold on;
				plot(group_data.timestamp, group_data.extIns_Gy_raw, 'DisplayName', 'Gy raw');
				plot(group_data.timestamp, group_data.extIns_Gz_raw, 'DisplayName', 'Gz raw');
				plot(group_data.timestamp, group_data.extIns_Ax_raw, 'DisplayName', 'Ax raw');
				plot(group_data.timestamp, group_data.extIns_Ay_raw, 'DisplayName', 'Ay raw');
				plot(group_data.timestamp, group_data.extIns_Az_raw, 'DisplayName', 'Az raw');
				plot(group_data.timestamp, group_data.extIns_temp_raw, 'DisplayName', 'Temp raw');
				legend;
				title('Raw Sensor Data');
				xlabel('Timestamp');
				ylabel('Value');
				grid on;

				% Subplot 2: Fix status and flags
				subplot(6, 1, 2);
				plot(group_data.timestamp, group_data.extIns_fix_status, 'DisplayName', 'Fix Status');
				hold on;
				plot(group_data.timestamp, group_data.extIns_flags, 'DisplayName', 'Flags');
				plot(group_data.timestamp, group_data.extIns_num_SV, 'DisplayName', 'Num SV');
				legend;
				title('Fix Status and Flags');
				xlabel('Timestamp');
				ylabel('Value');
				grid on;

				% Subplot 3: Date and time
				subplot(6, 1, 3);
				plot(group_data.timestamp, group_data.extIns_year, 'DisplayName', 'Year');
				hold on;
				plot(group_data.timestamp, group_data.extIns_month, 'DisplayName', 'Month');
				plot(group_data.timestamp, group_data.extIns_day, 'DisplayName', 'Day');
				plot(group_data.timestamp, group_data.extIns_hour, 'DisplayName', 'Hour');
				plot(group_data.timestamp, group_data.extIns_min, 'DisplayName', 'Min');
				plot(group_data.timestamp, group_data.extIns_sec, 'DisplayName', 'Sec');
				legend;
				title('Date and Time');
				xlabel('Timestamp');
				ylabel('Value');
				grid on;

				% Subplot 4: Orientation and rates
				subplot(6, 1, 4);
				plot(group_data.timestamp, group_data.extIns_roll, 'DisplayName', 'Roll');
				hold on;
				plot(group_data.timestamp, group_data.extIns_pitch, 'DisplayName', 'Pitch');
				plot(group_data.timestamp, group_data.extIns_yaw, 'DisplayName', 'Yaw');
				plot(group_data.timestamp, group_data.extIns_roll_rate, 'DisplayName', 'Roll Rate');
				plot(group_data.timestamp, group_data.extIns_pitch_rate, 'DisplayName', 'Pitch Rate');
				plot(group_data.timestamp, group_data.extIns_yaw_rate, 'DisplayName', 'Yaw Rate');
				plot(group_data.timestamp, group_data.extIns_xAcc, 'DisplayName', 'xAcc');
				plot(group_data.timestamp, group_data.extIns_yAcc, 'DisplayName', 'yAcc');
				plot(group_data.timestamp, group_data.extIns_zAcc, 'DisplayName', 'zAcc');
				legend;
				title('Orientation and Rates');
				xlabel('Timestamp');
				ylabel('Value');
				grid on;

				% Subplot 5: Position and velocity
				subplot(6, 1, 5);
				plot(group_data.timestamp, group_data.extIns_lon, 'DisplayName', 'Longitude');
				hold on;
				plot(group_data.timestamp, group_data.extIns_lat, 'DisplayName', 'Latitude');
				plot(group_data.timestamp, group_data.extIns_alt, 'DisplayName', 'Altitude');
				plot(group_data.timestamp, group_data.extIns_vel_n, 'DisplayName', 'Velocity North');
				plot(group_data.timestamp, group_data.extIns_vel_e, 'DisplayName', 'Velocity East');
				plot(group_data.timestamp, group_data.extIns_vel_d, 'DisplayName', 'Velocity Down');
				legend;
				title('Position and Velocity');
				xlabel('Timestamp');
				ylabel('Value');
				grid on;

				% Subplot 6: Other data
				subplot(6, 1, 6);
				plot(group_data.timestamp, group_data.extIns_gps_true_heading_deg, 'DisplayName', 'State');
				hold on;
				plot(group_data.timestamp, group_data.extIns_posAccuracy_lat_raw, 'DisplayName', 'Data');
				plot(group_data.timestamp, group_data.extIns_posAccuracy_lon_raw, 'DisplayName', 'Time');
				plot(group_data.timestamp, group_data.extIns_posAccuracy_alt_raw, 'DisplayName', 'Type');
				legend;
				title('Other Data');
				xlabel('Timestamp');
				ylabel('Value');
				grid on;
			else
				disp('Timestamp data is missing or empty, skipping plot.');
			end
		end
	end

	% Plot sensor extIns WIS1000 fields
	if USE_EXTINS_2
		if strcmp(group_name, 'sensor_extIns_2_data')
			% Plot sensor extIns WIS1000 fields
			if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
			isfield(group_data, 'extIns_Gx_raw') && ...
			isfield(group_data, 'extIns_Gy_raw') && ...
			isfield(group_data, 'extIns_Gz_raw') && ...
			isfield(group_data, 'extIns_Ax_raw') && ...
			isfield(group_data, 'extIns_Ay_raw') && ...
			isfield(group_data, 'extIns_Az_raw') && ...
			isfield(group_data, 'extIns_temp_raw') && ...
			isfield(group_data, 'extIns_fix_status') && ...
			isfield(group_data, 'extIns_flags') && ...
			isfield(group_data, 'extIns_num_SV') && ...
			isfield(group_data, 'extIns_year') && ...
			isfield(group_data, 'extIns_month') && ...
			isfield(group_data, 'extIns_day') && ...
			isfield(group_data, 'extIns_hour') && ...
			isfield(group_data, 'extIns_min') && ...
			isfield(group_data, 'extIns_sec') && ...
			isfield(group_data, 'extIns_roll') && ...
			isfield(group_data, 'extIns_pitch') && ...
			isfield(group_data, 'extIns_yaw') && ...
			isfield(group_data, 'extIns_roll_rate') && ...
			isfield(group_data, 'extIns_pitch_rate') && ...
			isfield(group_data, 'extIns_yaw_rate') && ...
			isfield(group_data, 'extIns_xAcc') && ...
			isfield(group_data, 'extIns_yAcc') && ...
			isfield(group_data, 'extIns_zAcc') && ...
			isfield(group_data, 'extIns_lon') && ...
			isfield(group_data, 'extIns_lat') && ...
			isfield(group_data, 'extIns_alt') && ...
			isfield(group_data, 'extIns_vel_n') && ...
			isfield(group_data, 'extIns_vel_e') && ...
			isfield(group_data, 'extIns_vel_d') && ...
			isfield(group_data, 'extIns_gps_true_heading_deg') && ...
			isfield(group_data, 'extIns_posAccuracy_lat_raw') && ...
			isfield(group_data, 'extIns_posAccuracy_lon_raw') && ...
			isfield(group_data, 'extIns_posAccuracy_alt_raw')

				figure('Name', 'Parsed Sensor ExtIns WIS1000 Data');

				% Subplot 1: Raw sensor data
				subplot(6, 1, 1);
				plot(group_data.timestamp, group_data.extIns_Gx_raw, 'DisplayName', 'Gx raw');
				hold on;
				plot(group_data.timestamp, group_data.extIns_Gy_raw, 'DisplayName', 'Gy raw');
				plot(group_data.timestamp, group_data.extIns_Gz_raw, 'DisplayName', 'Gz raw');
				plot(group_data.timestamp, group_data.extIns_Ax_raw, 'DisplayName', 'Ax raw');
				plot(group_data.timestamp, group_data.extIns_Ay_raw, 'DisplayName', 'Ay raw');
				plot(group_data.timestamp, group_data.extIns_Az_raw, 'DisplayName', 'Az raw');
				plot(group_data.timestamp, group_data.extIns_temp_raw, 'DisplayName', 'Temp raw');
				legend;
				title('Raw Sensor Data');
				xlabel('Timestamp');
				ylabel('Value');
				grid on;

				% Subplot 2: Fix status and flags
				subplot(6, 1, 2);
				plot(group_data.timestamp, group_data.extIns_fix_status, 'DisplayName', 'Fix Status');
				hold on;
				plot(group_data.timestamp, group_data.extIns_flags, 'DisplayName', 'Flags');
				plot(group_data.timestamp, group_data.extIns_num_SV, 'DisplayName', 'Num SV');
				legend;
				title('Fix Status and Flags');
				xlabel('Timestamp');
				ylabel('Value');
				grid on;

				% Subplot 3: Date and time
				subplot(6, 1, 3);
				plot(group_data.timestamp, group_data.extIns_year, 'DisplayName', 'Year');
				hold on;
				plot(group_data.timestamp, group_data.extIns_month, 'DisplayName', 'Month');
				plot(group_data.timestamp, group_data.extIns_day, 'DisplayName', 'Day');
				plot(group_data.timestamp, group_data.extIns_hour, 'DisplayName', 'Hour');
				plot(group_data.timestamp, group_data.extIns_min, 'DisplayName', 'Min');
				plot(group_data.timestamp, group_data.extIns_sec, 'DisplayName', 'Sec');
				legend;
				title('Date and Time');
				xlabel('Timestamp');
				ylabel('Value');
				grid on;

				% Subplot 4: Orientation and rates
				subplot(6, 1, 4);
				plot(group_data.timestamp, group_data.extIns_roll, 'DisplayName', 'Roll');
				hold on;
				plot(group_data.timestamp, group_data.extIns_pitch, 'DisplayName', 'Pitch');
				plot(group_data.timestamp, group_data.extIns_yaw, 'DisplayName', 'Yaw');
				plot(group_data.timestamp, group_data.extIns_roll_rate, 'DisplayName', 'Roll Rate');
				plot(group_data.timestamp, group_data.extIns_pitch_rate, 'DisplayName', 'Pitch Rate');
				plot(group_data.timestamp, group_data.extIns_yaw_rate, 'DisplayName', 'Yaw Rate');
				plot(group_data.timestamp, group_data.extIns_xAcc, 'DisplayName', 'xAcc');
				plot(group_data.timestamp, group_data.extIns_yAcc, 'DisplayName', 'yAcc');
				plot(group_data.timestamp, group_data.extIns_zAcc, 'DisplayName', 'zAcc');
				legend;
				title('Orientation and Rates');
				xlabel('Timestamp');
				ylabel('Value');
				grid on;

				% Subplot 5: Position and velocity
				subplot(6, 1, 5);
				plot(group_data.timestamp, group_data.extIns_lon, 'DisplayName', 'Longitude');
				hold on;
				plot(group_data.timestamp, group_data.extIns_lat, 'DisplayName', 'Latitude');
				plot(group_data.timestamp, group_data.extIns_alt, 'DisplayName', 'Altitude');
				plot(group_data.timestamp, group_data.extIns_vel_n, 'DisplayName', 'Velocity North');
				plot(group_data.timestamp, group_data.extIns_vel_e, 'DisplayName', 'Velocity East');
				plot(group_data.timestamp, group_data.extIns_vel_d, 'DisplayName', 'Velocity Down');
				legend;
				title('Position and Velocity');
				xlabel('Timestamp');
				ylabel('Value');
				grid on;

				% Subplot 6: Other data
				subplot(6, 1, 6);
				plot(group_data.timestamp, group_data.extIns_gps_true_heading_deg, 'DisplayName', 'State');
				hold on;
				plot(group_data.timestamp, group_data.extIns_posAccuracy_lat_raw, 'DisplayName', 'Data');
				plot(group_data.timestamp, group_data.extIns_posAccuracy_lon_raw, 'DisplayName', 'Time');
				plot(group_data.timestamp, group_data.extIns_posAccuracy_alt_raw, 'DisplayName', 'Type');
				legend;
				title('Other Data');
				xlabel('Timestamp');
				ylabel('Value');
				grid on;
			else
				disp('Timestamp data is missing or empty, skipping plot.');
			end
		end
	end

	if USE_ECU
		if strcmp(group_name, 'ecu_data')
			if isfield(group_data, 'timestamp') && ~isempty(group_data.timestamp) && ...
				isfield(group_data, 'seq') && ...
				isfield(group_data, 'engine_status') && ...
				isfield(group_data, 'total_runtime') && ...
				isfield(group_data, 'run_time_current') && ...
				isfield(group_data, 'oil_consume_current') && ...
				isfield(group_data, 'oil_consumption_rate') && ...
				isfield(group_data, 'throttle_feedback') && ...
				isfield(group_data, 'engine_speed') && ...
				isfield(group_data, 'cylinder_temp1') && ...
				isfield(group_data, 'cylinder_temp2') && ...
				isfield(group_data, 'cylinder_temp3') && ...
				isfield(group_data, 'cylinder_temp4') && ...
				isfield(group_data, 'exhaust_temp1') && ...
				isfield(group_data, 'exhaust_temp2') && ...
				isfield(group_data, 'exhaust_temp3') && ...
				isfield(group_data, 'exhaust_temp4') && ...
				isfield(group_data, 'oil_lowPress_sp') && ...
				isfield(group_data, 'oil_lowPress') && ...
				isfield(group_data, 'oilPump_speed') && ...
				isfield(group_data, 'oil_railPress_sp') && ...
				isfield(group_data, 'oil_railPress') && ...
				isfield(group_data, 'thrAngle_offset') && ...
				isfield(group_data, 'thrAngle') && ...
				isfield(group_data, 'thrAngle_offset2') && ...
				isfield(group_data, 'thrAngle2') && ...
				isfield(group_data, 'voltage_sys') && ...
				isfield(group_data, 'dutyCycle_cool1') && ...
				isfield(group_data, 'dutyCycle_cool2') && ...
				isfield(group_data, 'dutyCycle_cool3') && ...
				isfield(group_data, 'dutyCycle_cool4') && ...
				isfield(group_data, 'adjust_coe1') && ...
				isfield(group_data, 'adjust_coe2') && ...
				isfield(group_data, 'adjust_coe3') && ...
				isfield(group_data, 'adjust_coe4') && ...
				isfield(group_data, 'intake_temp') && ...
				isfield(group_data, 'env_press') && ...
				isfield(group_data, 'oil_level') && ...
				isfield(group_data, 'fault_status1') && ...
				isfield(group_data, 'fault_status2') && ...
				isfield(group_data, 'fault_status3') && ...
				isfield(group_data, 'fault_status4') && ...
				isfield(group_data, 'fault_status5') && ...
				isfield(group_data, 'fault_status6') && ...
				isfield(group_data, 'fault_status7') && ...
				isfield(group_data, 'fault_status8')

				figure('Name', 'Parsed ECU Data');

				% Subplot 1: Engine Speed and Throttle Feedback
				subplot(6, 1, 1);
				plot(data.timestamp_data.timestamp, data.ecu_data.engine_speed, 'DisplayName', 'Engine Speed');
				hold on;
				plot(data.timestamp_data.timestamp, data.ecu_data.throttle_feedback, 'DisplayName', 'Throttle Feedback');
				title('Engine Speed and Throttle Feedback');
				xlabel('Timestamp');
				ylabel('Value');
				legend('Engine Speed', 'Throttle Feedback');
				grid on;

				% Subplot 2: Cylinder Temperatures, Exhaust Temperatures and Intake Temperature
				subplot(6, 1, 2);
				plot(data.timestamp_data.timestamp, data.ecu_data.cylinder_temp1, 'DisplayName', 'Cylinder Temp1');
				hold on;
				plot(data.timestamp_data.timestamp, data.ecu_data.cylinder_temp2, 'DisplayName', 'Cylinder Temp2');
				plot(data.timestamp_data.timestamp, data.ecu_data.cylinder_temp3, 'DisplayName', 'Cylinder Temp3');
				plot(data.timestamp_data.timestamp, data.ecu_data.cylinder_temp4, 'DisplayName', 'Cylinder Temp4');
				plot(data.timestamp_data.timestamp, data.ecu_data.exhaust_temp1, 'DisplayName', 'Exhaust Temp1');
				plot(data.timestamp_data.timestamp, data.ecu_data.exhaust_temp2, 'DisplayName', 'Exhaust Temp2');
				plot(data.timestamp_data.timestamp, data.ecu_data.exhaust_temp3, 'DisplayName', 'Exhaust Temp3');
				plot(data.timestamp_data.timestamp, data.ecu_data.exhaust_temp4, 'DisplayName', 'Exhaust Temp4');
				plot(data.timestamp_data.timestamp, data.ecu_data.intake_temp, 'DisplayName', 'Intake Temperature');
				legend;
				title('Cylinder Temperatures, Exhaust Temperatures and Intake Temperature');
				xlabel('Timestamp');
				ylabel('Temperature (°C)');
				grid on;

				% Subplot 3: Adjust Coe
				subplot(6, 1, 3);
				plot(data.timestamp_data.timestamp, data.ecu_data.adjust_coe1, 'DisplayName', 'Adjust Coe1');
				hold on;
				plot(data.timestamp_data.timestamp, data.ecu_data.adjust_coe2, 'DisplayName', 'Adjust Coe2');
				plot(data.timestamp_data.timestamp, data.ecu_data.adjust_coe3, 'DisplayName', 'Adjust Coe3');
				plot(data.timestamp_data.timestamp, data.ecu_data.adjust_coe4, 'DisplayName', 'Adjust Coe4');
				legend;
				title('Adjust Coe');
				xlabel('Timestamp');
				ylabel('Value');
				grid on;

				% Subplot 4: Oil Pressure, Oil Level and Environment Pressure
				subplot(6, 1, 4);
				plot(data.timestamp_data.timestamp, data.ecu_data.oil_lowPress, 'DisplayName', 'Oil Low Pressure');
				hold on;
				plot(data.timestamp_data.timestamp, data.ecu_data.oil_level, 'DisplayName', 'Oil Level');
				plot(data.timestamp_data.timestamp, data.ecu_data.env_press, 'DisplayName', 'Environment Pressure');
				legend;
				title('Oil Pressure and Oil Level');
				xlabel('Timestamp');
				ylabel('Value');
				grid on;

				% Subplot 5: Oil Consumption and Oil Pump Speed
				subplot(6, 1, 5);
				plot(data.timestamp_data.timestamp, data.ecu_data.oil_consume_current, 'DisplayName', 'Oil Consumption');
				hold on;
				plot(data.timestamp_data.timestamp, data.ecu_data.oilPump_speed, 'DisplayName', 'Oil Pump Speed');
				legend;
				title('Oil Consumption and Oil Pump Speed');
				xlabel('Timestamp');
				ylabel('Value');
				grid on;

				% Subplot 6: Voltage and Duty Cycle
				subplot(6, 1, 6);
				plot(data.timestamp_data.timestamp, data.ecu_data.voltage_sys, 'DisplayName', 'System Voltage');
				hold on;
				plot(data.timestamp_data.timestamp, data.ecu_data.dutyCycle_cool1, 'DisplayName', 'Duty Cycle Cool1');
				plot(data.timestamp_data.timestamp, data.ecu_data.dutyCycle_cool2, 'DisplayName', 'Duty Cycle Cool2');
				plot(data.timestamp_data.timestamp, data.ecu_data.dutyCycle_cool3, 'DisplayName', 'Duty Cycle Cool3');
				plot(data.timestamp_data.timestamp, data.ecu_data.dutyCycle_cool4, 'DisplayName', 'Duty Cycle Cool4');
				legend;
				title('Voltage and Duty Cycle');
				xlabel('Timestamp');
				ylabel('Value');
				grid on;
			else
				disp('Timestamp data is missing or empty, skipping plot.');
			end
		end
    end
end