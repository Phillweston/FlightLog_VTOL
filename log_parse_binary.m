% MATLAB script to parse the binary log file and display the data
close all;
% Define constants and default values
option_fields = {
    'USE_INERTIAL_MODULE_COMPARISON', false, {'false', 'true'};
    'USE_DATA_ANALYSIS', true, {'false', 'true'};
    'LOG_FULL_PARAMETERS', true, {'false', 'true'};
    'SAVE_DATA_ANALYSIS_TO_EXCEL', false, {'false', 'true'};
    'SAVE_LOG_INFO_TO_EXCEL', false, {'false', 'true'};
    'ENABLE_DATA_PLOT', true, {'false', 'true'};
    'ENABLE_ESTIMATE_PRECISION_CALCULATION', false, {'false', 'true'};
    'ENABLE_CONTROL_PRECISION_CALCULATION', false, {'false', 'true'};
    'PRINT_HEADER_INFO', false, {'false', 'true'};
    'PRINT_PARAM_INFO', false, {'false', 'true'};
    'PRINT_RAW_DATA', false, {'false', 'true'};
    'PRINT_DATA_SIZE', false, {'false', 'true'};
    'PRINT_FRAME_DATA', false, {'false', 'true'};
    'PRINT_FRAME_NUM', 1, {'1', '2', '3', '4', '5'};
    'SAVE_AS_IMAGE', false, {'false', 'true'};
    'SAVE_AS_MAT', true, {'false', 'true'};
    'filename', '', {''}  % Keep filename as empty, handled later
};

% Create the input dialog
dlg_title = 'Set Default Values';
num_lines = 1;

% Prepare prompts and default values for inputdlg
prompts = option_fields(:, 1);
default_values = option_fields(:, 2);

% Convert boolean and numeric values to strings for inputdlg
default_values_str = cellfun(@(x) ...
    char(string(x)), default_values, 'UniformOutput', false);

% Display the input dialog
user_input = inputdlg(prompts, dlg_title, num_lines, default_values_str);

% Check if the user canceled the dialog
if isempty(user_input)
    disp('User canceled the dialog');
    return;
end

% Assign user input to variables
USE_INERTIAL_MODULE_COMPARISON = strcmp(user_input{1}, 'true');
USE_DATA_ANALYSIS = strcmp(user_input{2}, 'true');
LOG_FULL_PARAMETERS = strcmp(user_input{3}, 'true');
SAVE_DATA_ANALYSIS_TO_EXCEL = strcmp(user_input{4}, 'true');
SAVE_LOG_INFO_TO_EXCEL = strcmp(user_input{5}, 'true');
ENABLE_DATA_PLOT = strcmp(user_input{6}, 'true');
ENABLE_ESTIMATE_PRECISION_CALCULATION = strcmp(user_input{7}, 'true');
ENABLE_CONTROL_PRECISION_CALCULATION = strcmp(user_input{8}, 'true');
PRINT_HEADER_INFO = strcmp(user_input{9}, 'true');
PRINT_PARAM_INFO = strcmp(user_input{10}, 'true');
PRINT_RAW_DATA = strcmp(user_input{11}, 'true');
PRINT_DATA_SIZE = strcmp(user_input{12}, 'true');
PRINT_FRAME_DATA = strcmp(user_input{13}, 'true');
PRINT_FRAME_NUM = str2double(user_input{14});
SAVE_AS_IMAGE = strcmp(user_input{15}, 'true');
SAVE_AS_MAT = strcmp(user_input{16}, 'true');
filename = user_input{17}; % If empty, prompt for file selection later


if SAVE_DATA_ANALYSIS_TO_EXCEL
    % Excel limits
    EXCEL_MAX_ROWS = 1048576; % Maximum number of rows
    EXCEL_MAX_COLS = 16384;   % Maximum number of columns
end

% Get the current time and format it as a string
current_time = datestr(now, 'yyyymmdd_HHMMSS');

% Define the output folder
output_folder = ['output_' current_time];

% Create the folder if it does not exist
if ~exist(output_folder, 'dir')
    mkdir(output_folder);
end

% Load field structures
run('field_definitions.m');
% run('field_definitions_20250324.m');

if isempty(filename)
    % Open a dialog to prompt the user to select the log file
    [filename, pathname] = uigetfile('*.log', 'Select the log file');
    if isequal(filename, 0)
        disp('User selected Cancel');
        return;
    else
        fullpath = fullfile(pathname, filename);
    end
else
    fullpath = filename;
end
disp(fullpath);

% Open and read the binary log file
fid = fopen(fullpath, 'rb');

if fid == -1
    error('Failed to open the binary log file.');
end

% Get the total number of records (assuming you know the total number of records)
fseek(fid, 0, 'eof');
file_size = ftell(fid);
fseek(fid, 0, 'bof');

% Read the size of the entire header (4 bytes)
header_size = fread(fid, 1, 'int32');

if PRINT_HEADER_INFO
    % Debugging: Print the header size
    fprintf('Header Size: %d\n', header_size);
end

% Define the fixed sizes for each field
value_len = 32;
uuid_len = 64;

% Calculate the size of the log version fields
num_comma_fields = 16;      % Number of fields

% Define the struct to store the variables
log_version = struct();

% Read and parse the log version fields
log_version.sys_name = fread(fid, value_len, '*char')';
fseek(fid, 1, 'cof');
log_version.ver_hw = fread(fid, value_len, '*char')';
fseek(fid, 1, 'cof');
log_version.ver_hw_subtype = fread(fid, value_len, '*char')';
fseek(fid, 1, 'cof');
log_version.ver_sw = fread(fid, value_len, '*char')';
fseek(fid, 1, 'cof');
log_version.ver_sw_branch = fread(fid, value_len, '*char')';
fseek(fid, 1, 'cof');
log_version.ver_sw_release = uint32(hex2dec(fread(fid, 8, '*char')'));
fseek(fid, 1, 'cof');
log_version.sys_os_name = fread(fid, value_len, '*char')';
fseek(fid, 1, 'cof');
log_version.sys_os_ver = fread(fid, value_len, '*char')';
fseek(fid, 1, 'cof');
log_version.ver_os_release = uint32(hex2dec(fread(fid, 8, '*char')'));
fseek(fid, 1, 'cof');
log_version.sys_toolchain = fread(fid, value_len, '*char')';
fseek(fid, 1, 'cof');
log_version.sys_toolchain_ver = fread(fid, value_len, '*char')';
fseek(fid, 1, 'cof');
log_version.sys_mcu = fread(fid, value_len, '*char')';
fseek(fid, 1, 'cof');
log_version.sys_uuid = fread(fid, uuid_len, '*char')';
fseek(fid, 1, 'cof');
log_version.log_type = fread(fid, value_len, '*char')';
fseek(fid, 1, 'cof');
log_version.replay = fread(fid, value_len, '*char')';
fseek(fid, 1, 'cof');
log_version.time_ref_utc = int32(hex2dec(fread(fid, 8, '*char')'));
fseek(fid, 1, 'cof');

% Calculate the total size of the struct
log_version_data = whos('log_version');
% version_offset = log_version_data.bytes + num_comma_fields;
version_offset = value_len * 11 + uuid_len + 8 * 3 + value_len + num_comma_fields;

% Display the parsed log version fields
if PRINT_HEADER_INFO
    fprintf('sys_name: %s\n', log_version.sys_name);
    fprintf('ver_hw: %s\n', log_version.ver_hw);
    fprintf('ver_hw_subtype: %s\n', log_version.ver_hw_subtype);
    fprintf('ver_sw: %s\n', log_version.ver_sw);
    fprintf('ver_sw_branch: %s\n', log_version.ver_sw_branch);
    fprintf('ver_sw_release: %08x\n', log_version.ver_sw_release);
    fprintf('sys_os_name: %s\n', log_version.sys_os_name);
    fprintf('sys_os_ver: %s\n', log_version.sys_os_ver);
    fprintf('ver_os_release: %08x\n', log_version.ver_os_release);
    fprintf('sys_toolchain: %s\n', log_version.sys_toolchain);
    fprintf('sys_toolchain_ver: %s\n', log_version.sys_toolchain_ver);
    fprintf('sys_mcu: %s\n', log_version.sys_mcu);
    fprintf('sys_uuid: %s\n', log_version.sys_uuid);
    fprintf('log_type: %s\n', log_version.log_type);
    fprintf('replay: %s\n', log_version.replay);
    fprintf('time_ref_utc: %d\n', log_version.time_ref_utc);
end

% Check if the parsed values match the expected values
expected_sys_name = 'LKD';
expected_ver_hw = 'LKD-KFS-110A';
expected_ver_hw_subtype = 'V1';

% Remove all whitespace characters from the parsed values
parsed_sys_name = strrep(log_version.sys_name, ' ', '');
parsed_ver_hw = strrep(log_version.ver_hw, ' ', '');
parsed_ver_hw_subtype = strrep(log_version.ver_hw_subtype, ' ', '');
parsed_ver_sw = strrep(log_version.ver_sw, ' ', '');

% if ~strcmp(parsed_sys_name, expected_sys_name) || ...
%    ~strcmp(parsed_ver_hw, expected_ver_hw) || ...
%    ~strcmp(parsed_ver_hw_subtype, expected_ver_hw_subtype)
%     error('Parsed values do not match the expected values.');
% end

if SAVE_LOG_INFO_TO_EXCEL
    % Create a table for the log version
    log_version_table = struct2table(log_version);

    % Display the log version table for debugging
    disp('Log Version Table:');
    disp(log_version_table);
    % Write both tables to an Excel file
    writetable(log_version_table, fullfile(output_folder, ['log_info_' current_time '.xlsx']), 'Sheet', 'LogVersion');
end


% Calculate the offset after reading the log version fields

% Read the base fields
base_fields_size = header_size - version_offset; % Subtract version fields size and checksum size
base_fields = fread(fid, base_fields_size, 'char=>char')';

% Read the header checksum (1 byte)
header_checksum = fread(fid, 1, 'uint8');

% Convert the base fields to a string
base_fields_str = char(base_fields);

% Display the parsed base fields
if PRINT_HEADER_INFO
    % Print the base fields information
    disp('Base Fields Information:');
    disp(base_fields_str);
end

% Verify the header checksum
if ~verifyChecksum([log_version.sys_name, log_version.ver_hw, log_version.ver_hw_subtype, log_version.ver_sw, log_version.ver_sw_branch, ...
                    typecast(log_version.ver_sw_release, 'uint8'), log_version.sys_os_name, log_version.sys_os_ver, ...
                    typecast(log_version.ver_os_release, 'uint8'), log_version.sys_toolchain, log_version.sys_toolchain_ver, ...
                    log_version.sys_mcu, log_version.sys_uuid, log_version.log_type, log_version.replay, typecast(log_version.time_ref_utc, 'uint8'), ...
                    base_fields], header_checksum)
    error('Header checksum mismatch.');
    fclose(fid);
    return;
end

if SAVE_LOG_INFO_TO_EXCEL
    % Split the base fields string into separate variables using commas as delimiters
    base_fields_split = strsplit(base_fields_str, ',');
    
    % Handle duplicated names by adding a suffix
    unique_base_fields = base_fields_split;
    for i = 1:length(base_fields_split)
        count = sum(strcmp(base_fields_split{i}, base_fields_split(1:i)));
        if count > 1
            unique_base_fields{i} = [base_fields_split{i} '_' num2str(i)];
        end
    end
    
    % Create a table for the base fields
    base_fields_table = array2table(unique_base_fields, 'VariableNames', unique_base_fields);
    
    % Write the base fields table to the Excel file
    writetable(base_fields_table, fullfile(output_folder, ['log_info_' current_time '.xlsx']), 'Sheet', 'BaseFields');    
end

if LOG_FULL_PARAMETERS
    % Define the fixed size of the parameter data
    fixed_param_data_size = 4096;
    param_data = struct();

    % Iterate through the cell array to read the parameters from the file
    for i = 1:size(param_map, 1)
        param_name = param_map{i, 1};
        param_type = param_map{i, 2};
        param_value = fread(fid, 1, param_type);
        param_data.(param_name) = param_value;
        param_map{i, 3} = param_value; % Store the parameter value in the third column

        % Display the parsed log version fields
        if PRINT_PARAM_INFO
            if strcmp(param_type, 'float')
                fprintf('Parameter %s: %f\n', upper(param_name), param_value);
            elseif strcmp(param_type, 'int32')
                fprintf('Parameter %s: %d\n', upper(param_name), param_value);
            end
        end
    end

    % Convert the ParameterValue column to a cell array
    param_map(:, 3) = num2cell(param_map(:, 3));

    % Create a properly formatted table with column names
    param_table = cell2table(param_map, 'VariableNames', {'ParameterName', 'ParameterType', 'ParameterValue'});

    % Ensure data types in the table are correctly reflected
    for i = 1:height(param_table)
        if strcmp(param_table.ParameterType{i}, 'float')
            param_table.ParameterValue{i} = sprintf('%f', param_table.ParameterValue{i});
        elseif strcmp(param_table.ParameterType{i}, 'int32')
            param_table.ParameterValue{i} = sprintf('%d', param_table.ParameterValue{i});
        end
    end

    % Create a new figure window
    figure('Name', 'Parameter Map', 'NumberTitle', 'off');

    % Display the table in the new figure window
    uitable('Data', param_table{:,:}, 'ColumnName', param_table.Properties.VariableNames, ...
            'Units', 'Normalized', 'Position', [0, 0, 1, 1]);

    if SAVE_LOG_INFO_TO_EXCEL
        % Write the table to an Excel file
        writetable(param_table, fullfile(output_folder, ['log_info_' current_time '.xlsx']), 'Sheet', 'Parameters');
    end

    % Calculate the total size of the struct
    param_data_info = whos('param_data');
    param_data_size = 606 * 4;

    % Calculate the number of remaining bytes to skip
    remaining_bytes = fixed_param_data_size - param_data_size;

    % Skip the remaining bytes
    fseek(fid, remaining_bytes, 'cof');

    % Display the total size
    fprintf('Total size of the struct: %d bytes\n', param_data_size);

end

% Initialize the data structure with empty arrays
data = struct();
for i = 1:size(field_groups, 1)
    field_name = field_groups{i, 1}; % Use the first column for field names
    % disp the field_name
    %disp(["TEST", field_name]);
    data.(field_name) = struct(); % Initialize as a struct to hold subfields
    subfields = field_groups{i, 2}; % Get the subfields
    for j = 1:size(subfields, 1)
        subfield_name = subfields{j, 1};
        data.(field_name).(subfield_name) = [];
    end
end

% Initialize the main structure
if SAVE_AS_MAT
    mat_data = struct();

    % Initialize the structures and assign index and timestamp
    for i = 1:size(field_groups, 1)
        field_name = field_groups{i, 1}; % Use the first column for field names
        mat_data.(field_name) = struct();
        % Initialize index and timestamp as empty arrays - will be populated during parsing
        mat_data.(field_name).index = [];
        mat_data.(field_name).timestamp = [];
    end
end

record_index = 1;
last_record_index = 0;

% if SAVE_LOG_INFO_TO_EXCEL
%     % Initialize an empty struct to store parsed data
%     parsed_data = struct();
%     for i = 1:size(field_groups, 1)
%         % parsed_data.(field_groups{i, 1}) = {}; % Initialize as empty cell arrays
%         field_name = field_groups{i, 2}; % Use the second column for field names
%         parsed_data.(field_name) = {}; % Initialize as empty cell arrays
%     end
% end

total_records = file_size / (numel(typecast(cast(0, 'uint64'), 'uint8')) * size(timestamp_fields, 1)); % Adjust this calculation based on your data structure

fprintf('Total number of records: %d\n', total_records);
% Wait for 2 seconds
pause(2);

% Initialize the progress bar
h = waitbar(0, 'Parsing data...');

% Read all binary data at once
raw_data = fread(fid, inf, 'uint8');
file_size = numel(raw_data);
offset = 1; % initialize offset
fclose(fid); % close the file after reading

% Precompute field information for optimization
field_info = {};
total_record_size = 0;
field_count = 0;

for fg = 1:size(field_groups, 1)
    field_group_name = field_groups{fg, 1};
    field_group_fields = field_groups{fg, 2};
    
    for i = 1:size(field_group_fields, 1)
        field_count = field_count + 1;
        field_name = field_group_fields{i, 1};
        field_type = field_group_fields{i, 2};
        num_bytes = numel(typecast(cast(0, field_type), 'uint8'));
        
        field_info{field_count} = struct(...
            'group_name', field_group_name, ...
            'field_name', field_name, ...
            'field_type', field_type, ...
            'num_bytes', num_bytes);
        
        total_record_size = total_record_size + num_bytes + 1; % +1 for checksum
    end
end
total_record_size = total_record_size + 4; % +4 for size field

% Estimate number of records and preallocate memory
estimated_records = floor((file_size - offset) / total_record_size);
fprintf('Estimated records: %d\n', estimated_records);

% Preallocate data structures
for fg = 1:size(field_groups, 1)
    field_group_name = field_groups{fg, 1};
    field_group_fields = field_groups{fg, 2};
    
    for i = 1:size(field_group_fields, 1)
        field_name = field_group_fields{i, 1};
        field_type = field_group_fields{i, 2};
        
        % Preallocate with estimated size
        switch field_type
            case 'uint8'
                data.(field_group_name).(field_name) = zeros(estimated_records, 1, 'uint8');
            case 'int8'
                data.(field_group_name).(field_name) = zeros(estimated_records, 1, 'int8');
            case 'uint16'
                data.(field_group_name).(field_name) = zeros(estimated_records, 1, 'uint16');
            case 'int16'
                data.(field_group_name).(field_name) = zeros(estimated_records, 1, 'int16');
            case 'uint32'
                data.(field_group_name).(field_name) = zeros(estimated_records, 1, 'uint32');
            case 'int32'
                data.(field_group_name).(field_name) = zeros(estimated_records, 1, 'int32');
            case 'uint64'
                data.(field_group_name).(field_name) = zeros(estimated_records, 1, 'uint64');
            case 'int64'
                data.(field_group_name).(field_name) = zeros(estimated_records, 1, 'int64');
            case 'single'
                data.(field_group_name).(field_name) = zeros(estimated_records, 1, 'single');
            case 'double'
                data.(field_group_name).(field_name) = zeros(estimated_records, 1, 'double');
            otherwise
                data.(field_group_name).(field_name) = zeros(estimated_records, 1);
        end
    end
end

% Optimized parsing loop
progress_update_interval = max(1, floor(estimated_records / 100)); % Update progress every 1%

while offset <= file_size
    all_fields_read = true;
    data_size = 0;
    field_idx = 1;

    % Process all fields in a single loop
    while field_idx <= field_count && all_fields_read
        field = field_info{field_idx};
        
        % Check if enough bytes remain
        if offset + field.num_bytes - 1 > file_size
            warning('Insufficient bytes for field %s at record %d', field.field_name, record_index);
            all_fields_read = false;
            break;
        end

        % Extract and convert data in one operation
        raw_bytes = raw_data(offset:offset + field.num_bytes - 1);
        value = typecast(uint8(raw_bytes), field.field_type);
        
        % Store value directly
        data.(field.group_name).(field.field_name)(record_index) = value;
        
        offset = offset + field.num_bytes;

        if PRINT_RAW_DATA
            disp(['Parsed Data - ', field.field_name, ': ', mat2str(value)]);
        end

        % Verify checksum
        if offset <= file_size
            received_checksum = raw_data(offset);
            offset = offset + 1;
            
            % Skip checksum verification for better performance (optional)
            if ~verifyChecksum(raw_bytes, received_checksum)
                warning('Checksum mismatch at record index %d', record_index);
                last_record_index = record_index;
                all_fields_read = false;
                break;
            end
        else
            warning('Checksum byte missing at record index %d', record_index);
            all_fields_read = false;
            break;
        end

        data_size = data_size + field.num_bytes;
        field_idx = field_idx + 1;
    end

    if ~all_fields_read
        last_record_index = record_index;
        break;
    end

    % Read size_t (uint32)
    if offset + 4 - 1 <= file_size
        size_bytes = typecast(uint8(raw_data(offset:offset + 3)), 'uint32');
        offset = offset + 4;
    else
        warning('Size field missing at record index %d', record_index);
        break;
    end

    if size_bytes ~= data_size
        warning('Size mismatch at record index %d: expected %d bytes, but read %d bytes', record_index, data_size, size_bytes);
        last_record_index = record_index;
        break;
    end

    % Update progress bar less frequently
    if mod(record_index, progress_update_interval) == 0 || record_index == 1
        waitbar(record_index / estimated_records, h, sprintf('Parsing data... %d/%d', record_index, estimated_records));
        drawnow;
    end

    record_index = record_index + 1;
    
    % Resize arrays if needed (shouldn't happen often with good estimation)
    if record_index > size(data.(field_groups{1,1}).(field_groups{1,2}{1,1}), 1)
        % Grow arrays by 10%
        new_size = floor(size(data.(field_groups{1,1}).(field_groups{1,2}{1,1}), 1) * 1.1);
        for fg = 1:size(field_groups, 1)
            field_group_name = field_groups{fg, 1};
            field_group_fields = field_groups{fg, 2};
            for i = 1:size(field_group_fields, 1)
                field_name = field_group_fields{i, 1};
                current_data = data.(field_group_name).(field_name);
                data.(field_group_name).(field_name) = [current_data; zeros(new_size - length(current_data), 1, 'like', current_data)];
            end
        end
    end
end

% Trim excess preallocated memory
actual_records = record_index - 1;
for fg = 1:size(field_groups, 1)
    field_group_name = field_groups{fg, 1};
    field_group_fields = field_groups{fg, 2};
    for i = 1:size(field_group_fields, 1)
        field_name = field_group_fields{i, 1};
        data.(field_group_name).(field_name) = data.(field_group_name).(field_name)(1:actual_records);
    end
end

% Update mat_data if needed
if SAVE_AS_MAT
    for fg = 1:size(field_groups, 1)
        field_group_name = field_groups{fg, 1};
        field_group_fields = field_groups{fg, 2};
        
        % Initialize with index and timestamp from timestamp_data
        mat_data.(field_group_name).index = data.timestamp_data.index;
        mat_data.(field_group_name).timestamp = data.timestamp_data.timestamp;
        
        % Add all other fields
        for i = 1:size(field_group_fields, 1)
            field_name = field_group_fields{i, 1};
            field_type = field_group_fields{i, 2};
            mat_data.(field_group_name).(field_name) = cast(data.(field_group_name).(field_name), field_type);
        end
    end
end

fprintf('Parsed %d records successfully\n', actual_records);


% Close the progress bar
close(h);

% Remove the last record if it was not fully read
% disp(['Last record index: ', num2str(last_record_index)]); % Print the last_record_index
if last_record_index > 0
    for i = 1:size(field_groups, 1)
        field_name = field_groups{i, 1}; % Use the first column for field names
        subfields = field_groups{i, 2}; % Get the subfields
        for j = 1:size(subfields, 1)
            subfield_name = subfields{j, 1};
            % disp(['DEBUG: Printing subfield_name: ', subfield_name]); % Print the subfield_name
            data.(field_name).(subfield_name)(last_record_index:end) = [];
        end
    end
    if SAVE_AS_MAT
        % Remove the last record from index and timestamp in mat_data as well
        for i = 1:size(field_groups, 1)
            field_name = field_groups{i, 1}; % Use the first column for field names
            mat_data.(field_name).index(last_record_index:end) = [];
            mat_data.(field_name).timestamp(last_record_index:end) = [];
%             disp(['Processing field_names{', num2str(i), '}: ', field_name]);
    
            % Get the subfields for the current data type
            subfields = field_groups{i, 2};
            
            for j = 1:size(subfields, 1)
                subfield_name = subfields{j, 1};
%                 disp(['Processing subfield_name: ', subfield_name]); % Print the subfield_name
                if isfield(mat_data.(field_name), subfield_name)
                    mat_data.(field_name).(subfield_name)(last_record_index:end) = [];
                % else
                %     disp(['WARNING: Subfield ', subfield_name, ' not found in mat_data.', field_name]);
                end
            end
        end
    end
end

% Check the length of each field and remove 0x0 fields
fields = fieldnames(data);
for i = 1:numel(fields)
    field_length = length(data.(fields{i}));
%     disp(['Length of field ', fields{i}, ': ', num2str(field_length)]);

    % Print the lengths of the subfields
    subfields = fieldnames(data.(fields{i}));
    for j = 1:numel(subfields)
        subfield_length = length(data.(fields{i}).(subfields{j}));
%         disp(['  Length of subfield ', subfields{j}, ': ', num2str(subfield_length)]);
    end

    if isequal(size(data.(fields{i})), [0, 0])
        data = rmfield(data, fields{i});
        disp(['Removed field ', fields{i}, ' due to 0x0 size']);
    end
end

if SAVE_LOG_INFO_TO_EXCEL
    % Initialize cell array to store the data for writing to Excel
    excel_data = {};

    % Populate the first row with main field names
    main_fields = fieldnames(data);
    col = 1;
    for i = 1:numel(main_fields)
        subfields = fieldnames(data.(main_fields{i}));
        for j = 1:numel(subfields)
            if j == 1
                excel_data{1, col} = main_fields{i}; % Main field name
            else
                excel_data{1, col} = ''; % Empty cell for merged main field name
            end
            excel_data{2, col} = subfields{j}; % Subfield name
            col = col + 1;
        end
    end

    % Populate the rest of the rows with the data
    sub_fields = fieldnames(data.(main_fields{1}));
    num_records = numel(data.(main_fields{1}).(sub_fields{1}));
    for k = 1:num_records
        row = k + 2; % Offset by 2 to account for header rows
        col = 1;
        for i = 1:numel(main_fields)
            subfields = fieldnames(data.(main_fields{i}));
            for j = 1:numel(subfields)
                if isfield(data.(main_fields{i}), subfields{j}) && numel(data.(main_fields{i}).(subfields{j})) >= k
                    excel_data{row, col} = data.(main_fields{i}).(subfields{j})(k);
                else
                    disp(['Missing field: ', subfields{j}, ' in main field: ', main_fields{i}]);
                    excel_data{row, col} = NaN; % or some default value
                end
                col = col + 1;
            end
        end
    end

    % Convert cell array to table
    data_table = cell2table(excel_data);

    % Calculate the number of files needed
    num_files = ceil(height(data_table) / EXCEL_MAX_ROWS);

    for i = 1:num_files
        % Determine the row range for the current file
        start_row = (i - 1) * EXCEL_MAX_ROWS + 1;
        end_row = min(i * EXCEL_MAX_ROWS, height(data_table));

        % Extract the subset of data for the current file
        data_subset = data_table(start_row:end_row, :);

        % Determine the file name
        if i == 1
            file_name = ['log_info_' current_time '.xlsx'];
        else
            file_name = ['log_info_' current_time '_' num2str(i) '.xlsx'];
        end
        
        % Print the file name
        disp(['Writing to file: ', file_name]);

        % Write the subset to an Excel file
        writetable(data_subset, fullfile(output_folder, file_name), 'Sheet', 'Parsed Data', 'WriteVariableNames', false);
    end
end

% Close the file
% fclose(fid);

if PRINT_DATA_SIZE
    % Calculate and print the size of the timestamp_fields
    timestamp_size = 0;
    for i = 1:size(timestamp_fields, 1)
        field_type = timestamp_fields{i, 2};
        timestamp_size = timestamp_size + getFieldSize(field_type);
    end
    fprintf('Size of timestamp_fields: %d bytes\n', timestamp_size);


    % Calculate and print the size of the vehicle_status_fields
    vehicle_status_size = 0;
    for i = 1:size(vehicle_status_fields, 1)
        field_type = vehicle_status_fields{i, 2};
        vehicle_status_size = vehicle_status_size + getFieldSize(field_type);
    end
    fprintf('Size of vehicle_status_fields: %d bytes\n', vehicle_status_size);

    % Calculate and print the size of the battery_status_fields
    battery_status_size = 0;
    for i = 1:size(battery_status_fields, 1)
        field_type = battery_status_fields{i, 2};
        battery_status_size = battery_status_size + getFieldSize(field_type);
    end
    fprintf('Size of battery_status_fields: %d bytes\n', battery_status_size);

    % Calculate and print the size of the vehicle_gps_position_fields
    vehicle_gps_position_size = 0;
    for i = 1:size(vehicle_gps_position_fields, 1)
        field_type = vehicle_gps_position_fields{i, 2};
        vehicle_gps_position_size = vehicle_gps_position_size + getFieldSize(field_type);
    end
    fprintf('Size of vehicle_gps_position_fields: %d bytes\n', vehicle_gps_position_size);

    % Calculate and print the size of the rc_channels_fields
    rc_channels_size = 0;
    for i = 1:size(rc_channels_fields, 1)
        field_type = rc_channels_fields{i, 2};
        rc_channels_size = rc_channels_size + getFieldSize(field_type);
    end
    fprintf('Size of rc_channels_fields: %d bytes\n', rc_channels_size);

    % Calculate and print the size of the sensor_combined_fields
    sensor_combined_size = 0;
    for i = 1:size(sensor_combined_fields, 1)
        field_type = sensor_combined_fields{i, 2};
        sensor_combined_size = sensor_combined_size + getFieldSize(field_type);
    end
    fprintf('Size of sensor_combined_fields: %d bytes\n', sensor_combined_size);

    % Caculate and print the size of the attitude_estimate_fields
    attitude_estimate_size = 0;
    for i = 1:size(attitude_estimate_fields, 1)
        field_type = attitude_estimate_fields{i, 2};
        attitude_estimate_size = attitude_estimate_size + getFieldSize(field_type);
    end
    fprintf('Size of attitude_estimate_fields: %d bytes\n', attitude_estimate_size);

    % Calculate and print the size of the global_position_estimate_fields
    global_position_estimate_size = 0;
    for i = 1:size(global_position_estimate_fields, 1)
        field_type = global_position_estimate_fields{i, 2};
        global_position_estimate_size = global_position_estimate_size + getFieldSize(field_type);
    end
    fprintf('Size of global_position_estimate_fields: %d bytes\n', global_position_estimate_size);

    % Calculate and print the size of the sensor_extIns_fields
    sensor_extIns_size = 0;
    for i = 1:size(sensor_extIns_fields, 1)
        field_type = sensor_extIns_fields{i, 2};
        sensor_extIns_size = sensor_extIns_size + getFieldSize(field_type);
    end
    fprintf('Size of sensor_extIns_fields: %d bytes\n', sensor_extIns_size);

    % Calculate and print the size of the airspeed_inside_fields
    airspeed_inside_size = 0;
    for i = 1:size(airspeed_inside_fields, 1)
        field_type = airspeed_inside_fields{i, 2};
        airspeed_inside_size = airspeed_inside_size + getFieldSize(field_type);
    end
    fprintf('Size of airspeed_inside_fields: %d bytes\n', airspeed_inside_size);

    % Calculate and print the size of the vehicle_attitude_fields
    vehicle_attitude_size = 0;
    for i = 1:size(vehicle_attitude_fields, 1)
        field_type = vehicle_attitude_fields{i, 2};
        vehicle_attitude_size = vehicle_attitude_size + getFieldSize(field_type);
    end
    fprintf('Size of vehicle_attitude_fields: %d bytes\n', vehicle_attitude_size);

    % Calculate and print the size of the vehicle_global_position_fields
    vehicle_global_position_size = 0;
    for i = 1:size(vehicle_global_position_fields, 1)
        field_type = vehicle_global_position_fields{i, 2};
        vehicle_global_position_size = vehicle_global_position_size + getFieldSize(field_type);
    end
    fprintf('Size of vehicle_global_position_fields: %d bytes\n', vehicle_global_position_size);

    % Calculate and print the size of the airspeed
    airspeed_size = 0;
    for i = 1:size(airspeed_fields, 1)
        field_type = airspeed_fields{i, 2};
        airspeed_size = airspeed_size + getFieldSize(field_type);
    end
    fprintf('Size of airspeed_fields: %d bytes\n', airspeed_size);

    % Calculate and print the size of the vehicle_sensor_manage_fields
    vehicle_sensor_manage_size = 0;
    for i = 1:size(vehicle_sensor_manage_fields, 1)
        field_type = vehicle_sensor_manage_fields{i, 2};
        vehicle_sensor_manage_size = vehicle_sensor_manage_size + getFieldSize(field_type);
    end
    fprintf('Size of vehicle_sensor_manage_fields: %d bytes\n', vehicle_sensor_manage_size);

    if data.vehicle_status_data.is_fix_wing(1) || data.vehicle_status_data.is_vtol(1)
        % Calculate and print the size of the vehicle_attitude_setpoint
        % vehicle_attitude_setpoint_size = 0;
        % for i = 1:size(vehicle_attitude_setpoint_fields, 1)
        %     field_type = vehicle_attitude_setpoint_fields{i, 2};
        %     vehicle_attitude_setpoint_size = vehicle_attitude_setpoint_size + getFieldSize(field_type);
        % end
        % fprintf('Size of vehicle_attitude_setpoint_fields: %d bytes\n', vehicle_attitude_setpoint_size);

        % Calculate and print the size of the control_law_output
        % control_law_output_size = 0;
        % for i = 1:size(control_law_output_fields, 1)
        %     field_type = control_law_output_fields{i, 2};
        %     control_law_output_size = control_law_output_size + getFieldSize(field_type);
        % end
        % fprintf('Size of control_law_output_fields: %d bytes\n', control_law_output_size);

        % Calculate and print the size of the control_law_theta_fields
        control_law_theta_size = 0;
        for i = 1:size(control_law_theta_fields, 1)
            field_type = control_law_theta_fields{i, 2};
            control_law_theta_size = control_law_theta_size + getFieldSize(field_type);
        end
        fprintf('Size of control_law_theta_fields: %d bytes\n', control_law_theta_size);    

        % Calculate and print the size of the control_law_phi_fields
        control_law_phi_size = 0;
        for i = 1:size(control_law_phi_fields, 1)
            field_type = control_law_phi_fields{i, 2};
            control_law_phi_size = control_law_phi_size + getFieldSize(field_type);
        end
        fprintf('Size of control_law_phi_fields: %d bytes\n', control_law_phi_size);    

        % Calculate and print the size of the control_law_psi_fields
        control_law_psi_size = 0;
        for i = 1:size(control_law_psi_fields, 1)
            field_type = control_law_psi_fields{i, 2};
            control_law_psi_size = control_law_psi_size + getFieldSize(field_type);
        end
        fprintf('Size of control_law_psi_fields: %d bytes\n', control_law_psi_size);    

        % Calculate and print the size of the control_law_thrust_fields
        control_law_thrust_size = 0;
        for i = 1:size(control_law_thrust_fields, 1)
            field_type = control_law_thrust_fields{i, 2};
            control_law_thrust_size = control_law_thrust_size + getFieldSize(field_type);
        end
        fprintf('Size of control_law_thrust_fields: %d bytes\n', control_law_thrust_size); 

        % Calculate and print the size of the control_law_wheel_fields
        control_law_wheel_size = 0;
        for i = 1:size(control_law_wheel_fields, 1)
            field_type = control_law_wheel_fields{i, 2};
            control_law_wheel_size = control_law_wheel_size + getFieldSize(field_type);
        end
        fprintf('Size of control_law_wheel_fields: %d bytes\n', control_law_wheel_size);

        % Calculate and print the size of the control_law_break_fields
        control_law_break_size = 0;
        for i = 1:size(control_law_break_fields, 1)
            field_type = control_law_break_fields{i, 2};
            control_law_break_size = control_law_break_size + getFieldSize(field_type);
        end
        fprintf('Size of control_law_break_fields: %d bytes\n', control_law_break_size);

        % Calculate and print the size of the control_law_alt_fields
        control_law_alt_size = 0;
        for i = 1:size(control_law_alt_fields, 1)
            field_type = control_law_alt_fields{i, 2};
            control_law_alt_size = control_law_alt_size + getFieldSize(field_type);
        end
        fprintf('Size of control_law_alt_fields: %d bytes\n', control_law_alt_size);

        % Calculate and print the size of the control_law_track_fields
        control_law_track_size = 0;
        for i = 1:size(control_law_track_fields, 1)
            field_type = control_law_track_fields{i, 2};
            control_law_track_size = control_law_track_size + getFieldSize(field_type);
        end
        fprintf('Size of control_law_track_fields: %d bytes\n', control_law_track_size);
    end

    if data.vehicle_status_data.is_rotary_wing(1) || data.vehicle_status_data.is_vtol(1)
        % Calculate and print the size of the control_law_track_mc_fields
        control_law_track_mc_size = 0;
        for i = 1:size(control_law_track_mc_fields, 1)
            field_type = control_law_track_mc_fields{i, 2};
            control_law_track_mc_size = control_law_track_mc_size + getFieldSize(field_type);
        end
        fprintf('Size of control_law_track_mc_fields: %d bytes\n', control_law_track_mc_size);
        
        % Calculate and print the size of the control_law_xyz_mc_fields
        control_law_xyz_mc_size = 0;
        for i = 1:size(control_law_xyz_mc_fields, 1)
            field_type = control_law_xyz_mc_fields{i, 2};
            control_law_xyz_mc_size = control_law_xyz_mc_size + getFieldSize(field_type);
        end
        fprintf('Size of control_law_xyz_mc_size: %d bytes\n', control_law_xyz_mc_size);
    end
    
   if data.vehicle_status_data.is_vtol(1)
        % Calculate and print the size of the control_law_vtol_fields
        control_law_vtol_size = 0;
        for i = 1:size(control_law_vtol_fields, 1)
            field_type = control_law_vtol_fields{i, 2};
            control_law_vtol_size = control_law_vtol_size + getFieldSize(field_type);
        end
        fprintf('Size of control_law_vtol_fields: %d bytes\n', control_law_vtol_size);
    end

    % Calculate and print the size of the actuator_controls_0_fields
    actuator_controls_0_size = 0;
    for i = 1:size(actuator_controls_0_fields, 1)
        field_type = actuator_controls_0_fields{i, 2};
        actuator_controls_0_size = actuator_controls_0_size + getFieldSize(field_type);
    end
    fprintf('Size of actuator_controls_0_fields: %d bytes\n', actuator_controls_0_size);

    % Calculate and print the size of the actuator_outputs_fields
    actuator_outputs_size = 0;
    for i = 1:size(actuator_outputs_fields, 1)
        field_type = actuator_outputs_fields{i, 2};
        actuator_outputs_size = actuator_outputs_size + getFieldSize(field_type);
    end
    fprintf('Size of actuator_outputs_fields: %d bytes\n', actuator_outputs_size);

    % Calculate and print the size of the actuator_inputs_fields
    actuator_inputs_size = 0;
    for i = 1:size(actuator_inputs_fields, 1)
        field_type = actuator_inputs_fields{i, 2};
        actuator_inputs_size = actuator_inputs_size + getFieldSize(field_type);
    end
    fprintf('Size of actuator_inputs_fields: %d bytes\n', actuator_inputs_size);

    if USE_EXTINS_1
        % Calculate and print the size of the sensor_extIns_fields
        sensor_extIns_1_size = 0;
        for i = 1:size(sensor_extIns_fields, 1)
            field_type = sensor_extIns_fields{i, 2};
            sensor_extIns_1_size = sensor_extIns_1_size + getFieldSize(field_type);
        end
        fprintf('Size of sensor_extIns_fields: %d bytes\n', sensor_extIns_1_size);
    end

    if USE_EXTINS_2
        % Calculate and print the size of the sensor_extIns_fields
        sensor_extIns_2_size = 0;
        for i = 1:size(sensor_extIns_fields, 1)
            field_type = sensor_extIns_fields{i, 2};
            sensor_extIns_2_size = sensor_extIns_2_size + getFieldSize(field_type);
        end
        fprintf('Size of sensor_extIns_fields: %d bytes\n', sensor_extIns_2_size);
    end

    if USE_ECU
        % Calculate and print the size of the ecu_fields
        ecu_size = 0;
        for i = 1:size(ecu_fields, 1)
            field_type = ecu_fields{i, 2};
            ecu_size = ecu_size + getFieldSize(field_type);
        end
        fprintf('Size of ecu_fields: %d bytes\n', ecu_size);
    end
end

data.timestamp_data.timestamp = double(data.timestamp_data.timestamp)/1000000;
data.vehicle_status_data.vehicle_wing_state=data.vehicle_status_data.vehicle_wing_state-80;

if ENABLE_DATA_PLOT
    % Display the data using plots
    if PRINT_FRAME_DATA
        % Debug prints
        fprintf('Timestamp: %s, Main State: %s, Nav State: %s, Arming State: %s, Failsafe: %s, Condition Landed: %s, CPU Load: %s, is_fix_wing: %s, is_vtol: %s, is_rotary_wing: %s, vehicle_wing_state: %s\n', ...
            num2str(data.timestamp_data.timestamp(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_status_data.main_state(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_status_data.nav_state(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_status_data.arming_state(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_status_data.failsafe(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_status_data.condition_landed(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_status_data.cpu_load(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_status_data.is_fix_wing(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_status_data.is_vtol(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_status_data.is_rotary_wing(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_status_data.vehicle_wing_state(PRINT_FRAME_NUM)));
    end

    % Plot vehicle status fields
    figure('Name', 'Parsed Vehicle Status Data');
    plot(data.timestamp_data.timestamp, data.vehicle_status_data.main_state, 'DisplayName', 'Main State');
    hold on;
    plot(data.timestamp_data.timestamp, data.vehicle_status_data.nav_state, 'DisplayName', 'Nav State');
    plot(data.timestamp_data.timestamp, data.vehicle_status_data.arming_state, 'DisplayName', 'Arming State');
    plot(data.timestamp_data.timestamp, data.vehicle_status_data.failsafe, 'DisplayName', 'Failsafe');
    plot(data.timestamp_data.timestamp, data.vehicle_status_data.condition_landed, 'DisplayName', 'Condition Landed');
    plot(data.timestamp_data.timestamp, data.vehicle_status_data.cpu_load, 'DisplayName', 'CPU Load');
    plot(data.timestamp_data.timestamp, data.vehicle_status_data.vehicle_wing_state, 'DisplayName', 'vehicle_wing_state');
    xlabel('Timestamp');
    ylabel('Vehicle Status');
    legend;
    grid on;

    if SAVE_AS_IMAGE
        % Save the figure as an image
        saveas(gcf, fullfile(output_folder, ['vehicle_status_' current_time '.png']));
    end

    if PRINT_FRAME_DATA
        % Debug prints
        fprintf('Timestamp: %s, Power Voltage: %s, Power Current: %s, FMU Voltage: %s, Payload Voltage: %s\n', ...
            num2str(data.timestamp_data.timestamp(PRINT_FRAME_NUM)), ...
            num2str(data.battery_status_data.power_voltage(PRINT_FRAME_NUM)), ...
            num2str(data.battery_status_data.power_current(PRINT_FRAME_NUM)), ...
            num2str(data.battery_status_data.fmu_voltage(PRINT_FRAME_NUM)), ...
            num2str(data.battery_status_data.payload_voltage(PRINT_FRAME_NUM)));
    end

    % Plot battery status fields
    figure('Name', 'Parsed Battery Status Data');
    plot(data.timestamp_data.timestamp, data.battery_status_data.power_voltage, 'DisplayName', 'Power Voltage');
    hold on;
    plot(data.timestamp_data.timestamp, data.battery_status_data.power_current, 'DisplayName', 'Power Current');
    plot(data.timestamp_data.timestamp, data.battery_status_data.fmu_voltage, 'DisplayName', 'FMU Voltage');
    plot(data.timestamp_data.timestamp, data.battery_status_data.payload_voltage, 'DisplayName', 'Payload Voltage');
    xlabel('Timestamp');
    ylabel('Battery Status');
    legend;
    grid on;

    if SAVE_AS_IMAGE
        % Save the figure as an image
        saveas(gcf, fullfile(output_folder, ['battery_status_' current_time '.png']));
    end

    if PRINT_FRAME_DATA
        % Debug prints
        fprintf('Timestamp: %s, GPS Fix Type: %s, GPS Lon: %s, GPS Lat: %s, GPS Alt: %s, GPS vel_n: %s, GPS vel_e: %s, GPS vel_d: %s, GPS EPH: %s, GPS EPV: %s, GPS Num SV: %s, GPS DualAnt Heading: %s\n', ...
            num2str(data.timestamp_data.timestamp(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_gps_position_data.gps_fix_type(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_gps_position_data.gps_lon(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_gps_position_data.gps_lat(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_gps_position_data.gps_alt(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_gps_position_data.gps_vel_n(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_gps_position_data.gps_vel_e(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_gps_position_data.gps_vel_d(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_gps_position_data.gps_eph(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_gps_position_data.gps_epv(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_gps_position_data.gps_num_SV(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_gps_position_data.gps_dualAnt_heading(PRINT_FRAME_NUM)));
    end

    % Plot vehicle GPS position fields in separate subplots
    figure('Name', 'Parsed Vehicle GPS Position Data');

    % GPS Fix Type
    subplot(5, 1, 1);
    plot(data.timestamp_data.timestamp, data.vehicle_gps_position_data.gps_fix_type, 'DisplayName', 'GPS Fix Type');
    xlabel('Timestamp');
    ylabel('Fix Type');
    legend;
    grid on;

    % GPS Longitude and Latitude and Altitude
    subplot(5, 1, 2);
    plot(data.timestamp_data.timestamp, data.vehicle_gps_position_data.gps_lon, 'DisplayName', 'GPS Lon');
    hold on;
    plot(data.timestamp_data.timestamp, data.vehicle_gps_position_data.gps_lat, 'DisplayName', 'GPS Lat');
    plot(data.timestamp_data.timestamp, data.vehicle_gps_position_data.gps_alt, 'DisplayName', 'GPS Alt');
    xlabel('Timestamp');
    ylabel('Longitude / Latitude / Altitude');
    legend;
    grid on;

    % GPS Velocity (North, East, Down)
    subplot(5, 1, 3);
    plot(data.timestamp_data.timestamp, data.vehicle_gps_position_data.gps_vel_n, 'DisplayName', 'GPS vel_n');
    hold on;
    plot(data.timestamp_data.timestamp, data.vehicle_gps_position_data.gps_vel_e, 'DisplayName', 'GPS vel_e');
    plot(data.timestamp_data.timestamp, data.vehicle_gps_position_data.gps_vel_d, 'DisplayName', 'GPS vel_d');
    xlabel('Timestamp');
    ylabel('Velocity (N/E/D)');
    legend;
    grid on;

    % GPS EPH and EPV
    subplot(5, 1, 4);
    plot(data.timestamp_data.timestamp, data.vehicle_gps_position_data.gps_eph, 'DisplayName', 'GPS EPH');
    hold on;
    plot(data.timestamp_data.timestamp, data.vehicle_gps_position_data.gps_epv, 'DisplayName', 'GPS EPV');
    xlabel('Timestamp');
    ylabel('EPH / EPV');
    legend;
    grid on;

    % GPS Num SV and DualAnt Heading
    subplot(5, 1, 5);
    plot(data.timestamp_data.timestamp, data.vehicle_gps_position_data.gps_num_SV, 'DisplayName', 'GPS Num SV');
    hold on;
    plot(data.timestamp_data.timestamp, data.vehicle_gps_position_data.gps_dualAnt_heading, 'DisplayName', 'GPS DualAnt Heading');
    xlabel('Timestamp');
    ylabel('Num SV / DualAnt Heading');
    legend;
    grid on;

    if SAVE_AS_IMAGE
        % Save the figure as an image
        saveas(gcf, fullfile(output_folder, ['vehicle_gps_position_' current_time '.png']));
    end

    if PRINT_FRAME_DATA
        % Debug data
        fprintf('Timestamp: %s, RC1: %s, RC2: %s, RC3: %s, RC4: %s, RC5: %s, RC6: %s, RC7: %s, RC8: %s, RC Num: %s, RC Lost: %s, RSSI: %s\n', ...
            num2str(data.timestamp_data.timestamp(PRINT_FRAME_NUM)), ...
            num2str(data.rc_channels_data.rc1(PRINT_FRAME_NUM)), ...
            num2str(data.rc_channels_data.rc2(PRINT_FRAME_NUM)), ...
            num2str(data.rc_channels_data.rc3(PRINT_FRAME_NUM)), ...
            num2str(data.rc_channels_data.rc4(PRINT_FRAME_NUM)), ...
            num2str(data.rc_channels_data.rc5(PRINT_FRAME_NUM)), ...
            num2str(data.rc_channels_data.rc6(PRINT_FRAME_NUM)), ...
            num2str(data.rc_channels_data.rc7(PRINT_FRAME_NUM)), ...
            num2str(data.rc_channels_data.rc8(PRINT_FRAME_NUM)), ...
            num2str(data.rc_channels_data.rc_num(PRINT_FRAME_NUM)), ...
            num2str(data.rc_channels_data.rc_lost(PRINT_FRAME_NUM)), ...
            num2str(data.rc_channels_data.rssi(PRINT_FRAME_NUM)));
    end

    % Plot RC channels fields
    figure('Name', 'Parsed RC Channels Data');
    plot(data.timestamp_data.timestamp, data.rc_channels_data.rc1, 'DisplayName', 'RC1');
    hold on;
    plot(data.timestamp_data.timestamp, data.rc_channels_data.rc2, 'DisplayName', 'RC2');
    plot(data.timestamp_data.timestamp, data.rc_channels_data.rc3, 'DisplayName', 'RC3');
    plot(data.timestamp_data.timestamp, data.rc_channels_data.rc4, 'DisplayName', 'RC4');
    plot(data.timestamp_data.timestamp, data.rc_channels_data.rc5, 'DisplayName', 'RC5');
    plot(data.timestamp_data.timestamp, data.rc_channels_data.rc6, 'DisplayName', 'RC6');
    plot(data.timestamp_data.timestamp, data.rc_channels_data.rc7, 'DisplayName', 'RC7');
    plot(data.timestamp_data.timestamp, data.rc_channels_data.rc8, 'DisplayName', 'RC8');
    plot(data.timestamp_data.timestamp, data.rc_channels_data.rc_num, 'DisplayName', 'RC Num');
    plot(data.timestamp_data.timestamp, data.rc_channels_data.rc_lost, 'DisplayName', 'RC Lost');
    plot(data.timestamp_data.timestamp, data.rc_channels_data.rssi, 'DisplayName', 'RSSI');
    xlabel('Timestamp');
    ylabel('RC Channels');
    legend;
    grid on;

    if SAVE_AS_IMAGE
        % Save the figure as an image
        saveas(gcf, fullfile(output_folder, ['rc_channels_' current_time '.png']));
    end

    if PRINT_FRAME_DATA
        % Debug data
        fprintf('Timestamp: %s, Gyro X: %s, Gyro Y: %s, Gyro Z: %s, Acc X: %s, Acc Y: %s, Acc Z: %s, Mag X: %s, Mag Y: %s, Mag Z: %s, Static Pressure: %s, Baro Alt: %s, Baro Temp: %s, Diff Pressure: %s\n', ...
            num2str(data.timestamp_data.timestamp(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_combined_data.gyro_x(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_combined_data.gyro_y(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_combined_data.gyro_z(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_combined_data.acc_x(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_combined_data.acc_y(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_combined_data.acc_z(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_combined_data.mag_x(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_combined_data.mag_y(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_combined_data.mag_z(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_combined_data.static_pressure(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_combined_data.baro_alt(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_combined_data.baro_temp(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_combined_data.diff_pressure(PRINT_FRAME_NUM)));
    end

    % Plot sensor combined fields in separate subplots
    figure('Name', 'Parsed Sensor Combined Data');

    % Gyro data
    subplot(4, 1, 1);
    plot(data.timestamp_data.timestamp, data.sensor_combined_data.gyro_x, 'DisplayName', 'Gyro X');
    hold on;
    plot(data.timestamp_data.timestamp, data.sensor_combined_data.gyro_y, 'DisplayName', 'Gyro Y');
    plot(data.timestamp_data.timestamp, data.sensor_combined_data.gyro_z, 'DisplayName', 'Gyro Z');
    xlabel('Timestamp');
    ylabel('Gyro');
    legend;
    grid on;

    % Accelerometer data
    subplot(4, 1, 2);
    plot(data.timestamp_data.timestamp, data.sensor_combined_data.acc_x, 'DisplayName', 'Acc X');
    hold on;
    plot(data.timestamp_data.timestamp, data.sensor_combined_data.acc_y, 'DisplayName', 'Acc Y');
    plot(data.timestamp_data.timestamp, data.sensor_combined_data.acc_z, 'DisplayName', 'Acc Z');
    xlabel('Timestamp');
    ylabel('Accelerometer');
    legend;
    grid on;

    % Magnetometer data
    subplot(4, 1, 3);
    plot(data.timestamp_data.timestamp, data.sensor_combined_data.mag_x, 'DisplayName', 'Mag X');
    hold on;
    plot(data.timestamp_data.timestamp, data.sensor_combined_data.mag_y, 'DisplayName', 'Mag Y');
    plot(data.timestamp_data.timestamp, data.sensor_combined_data.mag_z, 'DisplayName', 'Mag Z');
    xlabel('Timestamp');
    ylabel('Magnetometer');
    legend;
    grid on;

    % Pressure and temperature data
    subplot(4, 1, 4);
    plot(data.timestamp_data.timestamp, data.sensor_combined_data.static_pressure, 'DisplayName', 'Static Pressure');
    hold on;
    plot(data.timestamp_data.timestamp, data.sensor_combined_data.baro_alt, 'DisplayName', 'Baro Alt');
    plot(data.timestamp_data.timestamp, data.sensor_combined_data.baro_temp, 'DisplayName', 'Baro Temp');
    plot(data.timestamp_data.timestamp, data.sensor_combined_data.diff_pressure, 'DisplayName', 'Diff Pressure');
    xlabel('Timestamp');
    ylabel('Pressure & Temp');
    legend;
    grid on;

    if SAVE_AS_IMAGE
        % Save the figure as an image
        saveas(gcf, fullfile(output_folder, ['sensor_combined_' current_time '.png']));
    end

    if PRINT_FRAME_DATA
    % Debug data
        fprintf('Timestamp: %s, EKF Roll: %s, EKF Pitch: %s, EKF Yaw: %s, EKF Roll Rate: %s, EKF Pitch Rate: %s, EKF Yaw Rate: %s\n', ...
            num2str(data.timestamp_data.timestamp(PRINT_FRAME_NUM)), ...
            num2str(data.attitude_estimate_data.ekf_roll(PRINT_FRAME_NUM)), ...
            num2str(data.attitude_estimate_data.ekf_pitch(PRINT_FRAME_NUM)), ...
            num2str(data.attitude_estimate_data.ekf_yaw(PRINT_FRAME_NUM)), ...
            num2str(data.attitude_estimate_data.ekf_roll_rate(PRINT_FRAME_NUM)), ...
            num2str(data.attitude_estimate_data.ekf_pitch_rate(PRINT_FRAME_NUM)), ...
            num2str(data.attitude_estimate_data.ekf_yaw_rate(PRINT_FRAME_NUM)));
    end

    % Plot global position estimate fields
    figure('Name', 'Parsed Global Position Estimate Data');

    % Subplot 1: EKF Roll, Pitch, Yaw
    subplot(2, 1, 1);
    plot(data.timestamp_data.timestamp, data.attitude_estimate_data.ekf_roll, 'DisplayName', 'EKF Roll');
    hold on;
    plot(data.timestamp_data.timestamp, data.attitude_estimate_data.ekf_pitch, 'DisplayName', 'EKF Pitch');
    plot(data.timestamp_data.timestamp, data.attitude_estimate_data.ekf_yaw, 'DisplayName', 'EKF Yaw');
    legend;
    title('EKF Roll, Pitch, Yaw');
    xlabel('Timestamp');
    ylabel('Angle (degrees)');
    grid on;

    % Subplot 2: EKF Roll Rate, Pitch Rate, Yaw Rate
    subplot(2, 1, 2);
    plot(data.timestamp_data.timestamp, data.attitude_estimate_data.ekf_roll_rate, 'DisplayName', 'EKF Roll Rate');
    hold on;
    plot(data.timestamp_data.timestamp, data.attitude_estimate_data.ekf_pitch_rate, 'DisplayName', 'EKF Pitch Rate');
    plot(data.timestamp_data.timestamp, data.attitude_estimate_data.ekf_yaw_rate, 'DisplayName', 'EKF Yaw Rate');
    legend;
    title('EKF Roll Rate, Pitch Rate, Yaw Rate');
    xlabel('Timestamp');
    ylabel('Rate (degrees/s)');
    grid on;

    if SAVE_AS_IMAGE
        % Save the figure as an image
        saveas(gcf, fullfile(output_folder, ['attitude_estimate_' current_time '.png']));
    end

    if PRINT_FRAME_DATA
    % Debug data
        fprintf('Timestamp: %s, EKF Lon: %s, EKF Lat: %s, EKF Alt: %s, EKF vel_n: %s, EKF vel_e: %s, EKF vel_d: %s, EKF EPH: %s, EKF EPV: %s\n', ...
            num2str(data.timestamp_data.timestamp(PRINT_FRAME_NUM)), ...
            num2str(data.global_position_estimate_data.ekf_lon(PRINT_FRAME_NUM)), ...
            num2str(data.global_position_estimate_data.ekf_lat(PRINT_FRAME_NUM)), ...
            num2str(data.global_position_estimate_data.ekf_alt(PRINT_FRAME_NUM)), ...
            num2str(data.global_position_estimate_data.ekf_vel_n(PRINT_FRAME_NUM)), ...
            num2str(data.global_position_estimate_data.ekf_vel_e(PRINT_FRAME_NUM)), ...
            num2str(data.global_position_estimate_data.ekf_vel_d(PRINT_FRAME_NUM)), ...
            num2str(data.global_position_estimate_data.ekf_eph(PRINT_FRAME_NUM)), ...
            num2str(data.global_position_estimate_data.ekf_epv(PRINT_FRAME_NUM)));
    end

    % Subplot 3: EKF Position and Velocity
    plot(data.timestamp_data.timestamp, data.global_position_estimate_data.ekf_lon, 'DisplayName', 'EKF Lon');
    hold on;
    plot(data.timestamp_data.timestamp, data.global_position_estimate_data.ekf_lat, 'DisplayName', 'EKF Lat');
    plot(data.timestamp_data.timestamp, data.global_position_estimate_data.ekf_alt, 'DisplayName', 'EKF Alt');
    plot(data.timestamp_data.timestamp, data.global_position_estimate_data.ekf_vel_n, 'DisplayName', 'EKF Velocity North');
    plot(data.timestamp_data.timestamp, data.global_position_estimate_data.ekf_vel_e, 'DisplayName', 'EKF Velocity East');
    plot(data.timestamp_data.timestamp, data.global_position_estimate_data.ekf_vel_d, 'DisplayName', 'EKF Velocity Down');
    plot(data.timestamp_data.timestamp, data.global_position_estimate_data.ekf_eph, 'DisplayName', 'EKF EPH');
    plot(data.timestamp_data.timestamp, data.global_position_estimate_data.ekf_epv, 'DisplayName', 'EKF EPV');
    legend;
    title('EKF Position and Velocity');
    xlabel('Timestamp');
    ylabel('Position (degrees) / Velocity (m/s)');
    grid on;

    if SAVE_AS_IMAGE
        % Save the figure as an image
        saveas(gcf, fullfile(output_folder, ['global_position_estimate_' current_time '.png']));
    end

    if PRINT_FRAME_DATA
        % Debug data
        fprintf('Timestamp: %s, ExtIns Gx Raw: %s, ExtIns Gy Raw: %s, ExtIns Gz Raw: %s, ExtIns Ax Raw: %s, ExtIns Ay Raw: %s, ExtIns Az Raw: %s, ExtIns Temp Raw: %s, ExtIns Fix Status: %s, ExtIns Flags: %s, ExtIns Num SV: %s, ExtIns Year: %s, ExtIns Month: %s, ExtIns Day: %s, ExtIns Hour: %s, ExtIns Min: %s, ExtIns Sec: %s, ExtIns Roll: %s, ExtIns Pitch: %s, ExtIns Yaw: %s, ExtIns Roll Rate: %s, ExtIns Pitch Rate: %s, ExtIns Yaw Rate: %s, ExtIns XAcc: %s, ExtIns YAcc: %s, ExtIns ZAcc: %s, ExtIns Lon: %s, ExtIns Lat: %s, ExtIns Alt: %s, ExtIns vel_n: %s, ExtIns vel_e: %s, ExtIns vel_d: %s, ExtIns GPS true heading: %s, ExtIns Lat Raw: %s, ExtIns Lon Raw: %s ExtIns Alt Raw: %s', ...
            num2str(data.timestamp_data.timestamp(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_Gx_raw(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_Gy_raw(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_Gz_raw(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_Ax_raw(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_Ay_raw(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_Az_raw(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_temp_raw(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_fix_status(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_flags(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_num_SV(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_year(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_month(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_day(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_hour(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_min(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_sec(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_roll(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_pitch(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_yaw(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_roll_rate(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_pitch_rate(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_yaw_rate(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_xAcc(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_yAcc(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_zAcc(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_lon(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_lat(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_alt(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_vel_n(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_vel_e(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_vel_d(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_gps_true_heading_deg(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_lat_raw(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_lon_raw(PRINT_FRAME_NUM)), ...
            num2str(data.sensor_extIns_data.extIns_alt_raw(PRINT_FRAME_NUM)));
    end
%%
    
    % Plot sensor extIns fields
    figure('Name', 'Parsed Sensor ExtIns 1 Data');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_Gx_raw, 'DisplayName', 'Gx Raw');
    hold on;
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_Gy_raw, 'DisplayName', 'Gy Raw');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_Gz_raw, 'DisplayName', 'Gz Raw');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_Ax_raw, 'DisplayName', 'Ax Raw');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_Ay_raw, 'DisplayName', 'Ay Raw');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_Az_raw, 'DisplayName', 'Az Raw');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_temp_raw, 'DisplayName', 'Temp Raw');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_fix_status, 'DisplayName', 'Fix Status');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_flags, 'DisplayName', 'Flags');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_num_SV, 'DisplayName', 'Num SV');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_year, 'DisplayName', 'Year');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_month, 'DisplayName', 'Month');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_day, 'DisplayName', 'Day');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_hour, 'DisplayName', 'Hour');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_min, 'DisplayName', 'Min');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_sec, 'DisplayName', 'Sec');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_roll, 'DisplayName', 'Roll');
    hold on;
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_pitch, 'DisplayName', 'Pitch');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_yaw, 'DisplayName', 'Yaw');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_roll_rate, 'DisplayName', 'Roll Rate');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_pitch_rate, 'DisplayName', 'Pitch Rate');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_yaw_rate, 'DisplayName', 'Yaw Rate');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_xAcc, 'DisplayName', 'XAcc');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_yAcc, 'DisplayName', 'YAcc');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_zAcc, 'DisplayName', 'ZAcc');

    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_lon, 'DisplayName', 'Longitude');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_lat, 'DisplayName', 'Latitude');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_alt, 'DisplayName', 'Altitute');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_vel_n, 'DisplayName', 'Velocity North');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_vel_e, 'DisplayName', 'Velocity East');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_vel_d, 'DisplayName', 'Velocity Down');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_gps_true_heading_deg, 'DisplayName', 'GPS True Heading');
    hold on;
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_lat_raw, 'DisplayName', 'Lat Raw');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_lon_raw, 'DisplayName', 'Lon Raw');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_alt_raw, 'DisplayName', 'Alt Raw');
    legend;
    grid on;
%%
    if SAVE_AS_IMAGE
        % Save the figure as an image
        saveas(gcf, fullfile(output_folder, ['sensor_extIns_' current_time '.png']));
    end

    if PRINT_FRAME_DATA
        % Debug data
        fprintf('Timestamp: %s, Indicated Airspeed Inside: %s, True Airspeed Inside: %s\n', ...
            num2str(data.airspeed_inside_data.timestamp(PRINT_FRAME_NUM)), ...
            num2str(data.airspeed_inside_data.indicated_airspeed_inside(PRINT_FRAME_NUM)), ...
            num2str(data.airspeed_inside_data.true_airspeed_inside(PRINT_FRAME_NUM)));
    end

    % Plot airspeed inside fields
    figure('Name', 'Parsed Airspeed Inside Data');
    plot(data.timestamp_data.timestamp, data.airspeed_inside_data.indicated_airspeed_inside, 'DisplayName', 'Indicated Airspeed Inside');
    hold on;
    plot(data.timestamp_data.timestamp, data.airspeed_inside_data.true_airspeed_inside, 'DisplayName', 'True Airspeed Inside');
    xlabel('Timestamp');
    ylabel('Airspeed Inside');
    legend;
    grid on;

    if SAVE_AS_IMAGE
        % Save the figure as an image
        saveas(gcf, fullfile(output_folder, ['airspeed_inside_' current_time '.png']));
    end

    if PRINT_FRAME_DATA
        % Debug data
        fprintf('Timestamp: %s, Roll: %s, Pitch: %s, Yaw: %s, Roll Rate: %s, Pitch Rate: %s, Yaw Rate: %s\n', ...
            num2str(data.timestamp_data.timestamp(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_attitude_data.roll(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_attitude_data.pitch(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_attitude_data.yaw(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_attitude_data.roll_rate(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_attitude_data.pitch_rate(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_attitude_data.yaw_rate(PRINT_FRAME_NUM)));
    end

    % Plot vehicle attitude fields
    figure('Name', 'Parsed Vehicle Attitude Data');
    plot(data.timestamp_data.timestamp, data.vehicle_attitude_data.roll, 'DisplayName', 'Roll');
    hold on;
    plot(data.timestamp_data.timestamp, data.vehicle_attitude_data.pitch, 'DisplayName', 'Pitch');
    plot(data.timestamp_data.timestamp, data.vehicle_attitude_data.yaw, 'DisplayName', 'Yaw');
    plot(data.timestamp_data.timestamp, data.vehicle_attitude_data.roll_rate, 'DisplayName', 'Roll Rate');
    plot(data.timestamp_data.timestamp, data.vehicle_attitude_data.pitch_rate, 'DisplayName', 'Pitch Rate');
    plot(data.timestamp_data.timestamp, data.vehicle_attitude_data.yaw_rate, 'DisplayName', 'Yaw Rate');
    xlabel('Timestamp');
    ylabel('Vehicle Attitude');
    legend;
    grid on;

    if SAVE_AS_IMAGE
        % Save the figure as an image
        saveas(gcf, fullfile(output_folder, ['vehicle_attitude_' current_time '.png']));
    end

    if PRINT_FRAME_DATA
        % Debug data
        fprintf('Timestamp: %s, Lon: %s, Lat: %s, Alt: %s, vel_n: %s, vel_e: %s, vel_d: %s, EPH: %s, EPV: %s, Vg 2D: %s, Vg 3D: %s\n', ...
            num2str(data.timestamp_data.timestamp(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_global_position_data.lon(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_global_position_data.lat(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_global_position_data.alt(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_global_position_data.vel_n(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_global_position_data.vel_e(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_global_position_data.vel_d(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_global_position_data.eph(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_global_position_data.epv(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_global_position_data.Vg_2d(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_global_position_data.Vg_3d(PRINT_FRAME_NUM)));
    end

    % Plot vehicle global position fields
    figure('Name', 'Parsed Vehicle Global Position Data');
    plot(data.timestamp_data.timestamp, data.vehicle_global_position_data.lon, 'DisplayName', 'Lon');
    hold on;
    plot(data.timestamp_data.timestamp, data.vehicle_global_position_data.lat, 'DisplayName', 'Lat');
    plot(data.timestamp_data.timestamp, data.vehicle_global_position_data.alt, 'DisplayName', 'Alt');
    plot(data.timestamp_data.timestamp, data.vehicle_global_position_data.vel_n, 'DisplayName', 'vel_n');
    plot(data.timestamp_data.timestamp, data.vehicle_global_position_data.vel_e, 'DisplayName', 'vel_e');
    plot(data.timestamp_data.timestamp, data.vehicle_global_position_data.vel_d, 'DisplayName', 'vel_d');
    plot(data.timestamp_data.timestamp, data.vehicle_global_position_data.eph, 'DisplayName', 'EPH');
    plot(data.timestamp_data.timestamp, data.vehicle_global_position_data.epv, 'DisplayName', 'EPV');
    plot(data.timestamp_data.timestamp, data.vehicle_global_position_data.Vg_2d, 'DisplayName', 'Vg 2D');
    plot(data.timestamp_data.timestamp, data.vehicle_global_position_data.Vg_3d, 'DisplayName', 'Vg 3D');
    xlabel('Timestamp');
    ylabel('Vehicle Global Position');
    legend;
    grid on;

    if SAVE_AS_IMAGE
        % Save the figure as an image
        saveas(gcf, fullfile(output_folder, ['vehicle_global_position_' current_time '.png']));
    end

    if PRINT_FRAME_DATA
        % Debug data
        fprintf('Timestamp: %s, Indicated Airspeed: %s, True Airspeed: %s\n', ...
            num2str(data.timestamp(PRINT_FRAME_NUM)), ...
            num2str(data.indicated_airspeed(PRINT_FRAME_NUM)), ...
            num2str(data.true_airspeed(PRINT_FRAME_NUM)));
    end

    % Plot airspeed fields
    figure('Name', 'Parsed Airspeed Data');
    plot(data.timestamp_data.timestamp, data.airspeed_data.indicated_airspeed, 'DisplayName', 'Indicated Airspeed');
    hold on;
    plot(data.timestamp_data.timestamp, data.airspeed_data.true_airspeed, 'DisplayName', 'True Airspeed');
    xlabel('Timestamp');
    ylabel('Airspeed');
    legend;
    grid on;

    if SAVE_AS_IMAGE
        % Save the figure as an image
        saveas(gcf, fullfile(output_folder, ['airspeed_' current_time '.png']));
    end

    if PRINT_FRAME_DATA
    % Debug data
        fprintf('Timestamp: %s, Pos Src: %s, Att Src: %s, Yaw Src: %s, Alt Src: %s, Vg Src: %s, Vi Src: %s, Valid InterINS ATT: %s, Valid InterINS NAV: %s, Valid InterINS Baro Alt: %s, Valid InterINS GNSS: %s, Valid InterINS Vi: %s, Valid InterINS MAG: %s, Valid ExtINS ATT: %s, Valid ExtINS NAV: %s, Valid ExtINS Baro Alt: %s, Valid ExtINS GNSS: %s, Valid ExtINS Vi: %s, Valid ExtINS MAG: %s, Valid ExtINS HDT: %s\n', ...
            num2str(data.timestamp_data.timestamp(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_sensor_manage_data.pos_src(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_sensor_manage_data.att_src(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_sensor_manage_data.yaw_src(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_sensor_manage_data.alt_src(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_sensor_manage_data.Vg_src(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_sensor_manage_data.Vi_src(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_sensor_manage_data.Valid_interINS_ATT(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_sensor_manage_data.Valid_interINS_NAV(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_sensor_manage_data.Valid_interINS_baroAlt(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_sensor_manage_data.Valid_interINS_GNSS(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_sensor_manage_data.Valid_interINS_Vi(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_sensor_manage_data.Valid_interINS_MAG(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_sensor_manage_data.Valid_extINS_ATT(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_sensor_manage_data.Valid_extINS_NAV(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_sensor_manage_data.Valid_extINS_baroAlt(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_sensor_manage_data.Valid_extINS_GNSS(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_sensor_manage_data.Valid_extINS_Vi(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_sensor_manage_data.Valid_extINS_MAG(PRINT_FRAME_NUM)), ...
            num2str(data.vehicle_sensor_manage_data.Valid_extINS_HDT(PRINT_FRAME_NUM)));
    end

    % Plot vehicle sensor manage fields
    figure('Name', 'Parsed Vehicle Sensor Manage Data');
    subplot(3, 1, 1);
    plot(data.timestamp_data.timestamp, data.vehicle_sensor_manage_data.pos_src, 'DisplayName', 'Pos Src');
    hold on;
    plot(data.timestamp_data.timestamp, data.vehicle_sensor_manage_data.att_src, 'DisplayName', 'Att Src');
    plot(data.timestamp_data.timestamp, data.vehicle_sensor_manage_data.yaw_src, 'DisplayName', 'Yaw Src');
    plot(data.timestamp_data.timestamp, data.vehicle_sensor_manage_data.alt_src, 'DisplayName', 'Alt Src');
    plot(data.timestamp_data.timestamp, data.vehicle_sensor_manage_data.Vg_src, 'DisplayName', 'Vg Src');
    plot(data.timestamp_data.timestamp, data.vehicle_sensor_manage_data.Vi_src, 'DisplayName', 'Vi Src');
    xlabel('Timestamp');
    ylabel('Sensor Src');
    legend;
    grid on;

    subplot(3, 1, 2);
    plot(data.timestamp_data.timestamp, data.vehicle_sensor_manage_data.Valid_interINS_ATT, 'DisplayName', 'Valid InterINS ATT');
    hold on;
    plot(data.timestamp_data.timestamp, data.vehicle_sensor_manage_data.Valid_interINS_NAV, 'DisplayName', 'Valid InterINS NAV');
    plot(data.timestamp_data.timestamp, data.vehicle_sensor_manage_data.Valid_interINS_baroAlt, 'DisplayName', 'Valid InterINS Baro Alt');
    plot(data.timestamp_data.timestamp, data.vehicle_sensor_manage_data.Valid_interINS_GNSS, 'DisplayName', 'Valid InterINS GNSS');
    plot(data.timestamp_data.timestamp, data.vehicle_sensor_manage_data.Valid_interINS_Vi, 'DisplayName', 'Valid InterINS Vi');
    plot(data.timestamp_data.timestamp, data.vehicle_sensor_manage_data.Valid_interINS_MAG, 'DisplayName', 'Valid InterINS MAG');
    xlabel('Timestamp');
    ylabel('Valid InterINS');
    legend;
    grid on;

    subplot(3, 1, 3);
    plot(data.timestamp_data.timestamp, data.vehicle_sensor_manage_data.Valid_extINS_ATT, 'DisplayName', 'Valid ExtINS ATT');
    hold on;
    plot(data.timestamp_data.timestamp, data.vehicle_sensor_manage_data.Valid_extINS_NAV, 'DisplayName', 'Valid ExtINS NAV');
    plot(data.timestamp_data.timestamp, data.vehicle_sensor_manage_data.Valid_extINS_baroAlt, 'DisplayName', 'Valid ExtINS Baro Alt');
    plot(data.timestamp_data.timestamp, data.vehicle_sensor_manage_data.Valid_extINS_GNSS, 'DisplayName', 'Valid ExtINS GNSS');
    plot(data.timestamp_data.timestamp, data.vehicle_sensor_manage_data.Valid_extINS_Vi, 'DisplayName', 'Valid ExtINS Vi');
    plot(data.timestamp_data.timestamp, data.vehicle_sensor_manage_data.Valid_extINS_MAG, 'DisplayName', 'Valid ExtINS MAG');
%     plot(data.timestamp_data.timestamp, data.vehicle_ensor_manage_data.Valid_extINS_HDT, 'DisplayName', 'Valid ExtINS HDT');
    xlabel('Timestamp');
    ylabel('Valid ExtINS');
    legend;
    grid on;

    if SAVE_AS_IMAGE
        % Save the figure as an image
        saveas(gcf, fullfile(output_folder, ['vehicle_sensor_manage_' current_time '.png']));
    end

    if data.vehicle_status_data.is_fix_wing(1) || data.vehicle_status_data.is_vtol(1)
        % % Print the vehicle attitude setpoint fields
        % figure('Name', 'Parsed Vehicle Attitude Setpoint Data');
        % subplot(2, 1, 1);
        % plot(data.timestamp_data.timestamp, data.vehicle_attitude_setpoint_data.setpoint_roll, 'DisplayName', 'Setpoint Roll');
        % hold on;
        % plot(data.timestamp_data.timestamp, data.vehicle_attitude_setpoint_data.setpoint_pitch, 'DisplayName', 'Setpoint Pitch');
        % plot(data.timestamp_data.timestamp, data.vehicle_attitude_setpoint_data.setpoint_yaw, 'DisplayName', 'Setpoint Yaw');
        % plot(data.timestamp_data.timestamp, data.vehicle_attitude_setpoint_data.setpoint_thrust, 'DisplayName', 'Setpoint Thrust');
        % plot(data.timestamp_data.timestamp, data.vehicle_attitude_setpoint_data.setpoint_Vi, 'DisplayName', 'Setpoint Vi');
        % plot(data.timestamp_data.timestamp, data.vehicle_attitude_setpoint_data.setpoint_alt, 'DisplayName', 'Setpoint Alt');
        % plot(data.timestamp_data.timestamp, data.vehicle_attitude_setpoint_data.setpoint_hdot, 'DisplayName', 'Setpoint Hdot');
        % plot(data.timestamp_data.timestamp, data.vehicle_attitude_setpoint_data.setpoint_Track_dY, 'DisplayName', 'Setpoint Track dY');
        % plot(data.timestamp_data.timestamp, data.vehicle_attitude_setpoint_data.setpoint_Track_Vy, 'DisplayName', 'Setpoint Track Vy');
        % plot(data.timestamp_data.timestamp, data.vehicle_attitude_setpoint_data.setpoint_brake, 'DisplayName', 'Setpoint Brake');
        % plot(data.timestamp_data.timestamp, data.vehicle_attitude_setpoint_data.LonCtlType, 'DisplayName', 'Lon Ctl Type');
        % plot(data.timestamp_data.timestamp, data.vehicle_attitude_setpoint_data.LatCtlType, 'DisplayName', 'Lat Ctl Type');
        % plot(data.timestamp_data.timestamp, data.vehicle_attitude_setpoint_data.ThrustCtlType, 'DisplayName', 'Thrust Ctl Type');
        % plot(data.timestamp_data.timestamp, data.vehicle_attitude_setpoint_data.TaxiCtlType, 'DisplayName', 'Taxi Ctl Type');
        % xlabel('Timestamp');
        % ylabel('Vehicle Attitude Setpoint1');
        % legend;
        % grid on;

        % subplot(2, 1, 2);
        % plot(data.timestamp_data.timestamp, data.vehicle_attitude_setpoint_data.rollRCdirect, 'DisplayName', 'Roll RC Direct');
        % hold on;
        % plot(data.timestamp_data.timestamp, data.vehicle_attitude_setpoint_data.pitchRCdirect, 'DisplayName', 'Pitch RC Direct');
        % plot(data.timestamp_data.timestamp, data.vehicle_attitude_setpoint_data.yawRCdirect, 'DisplayName', 'Yaw RC Direct');
        % plot(data.timestamp_data.timestamp, data.vehicle_attitude_setpoint_data.actCmd_ail_deg, 'DisplayName', 'Act Cmd Ail Deg');
        % plot(data.timestamp_data.timestamp, data.vehicle_attitude_setpoint_data.actCmd_ele_deg, 'DisplayName', 'Act Cmd Ele Deg');
        % plot(data.timestamp_data.timestamp, data.vehicle_attitude_setpoint_data.actCmd_rud_deg, 'DisplayName', 'Act Cmd Rud Deg');
        % plot(data.timestamp_data.timestamp, data.vehicle_attitude_setpoint_data.actCmd_throttle_percent, 'DisplayName', 'Act Cmd Throttle Percent');
        % plot(data.timestamp_data.timestamp, data.vehicle_attitude_setpoint_data.actCmd_frontWheel_deg, 'DisplayName', 'Act Cmd Front Wheel Deg');
        % plot(data.timestamp_data.timestamp, data.vehicle_attitude_setpoint_data.feedforward_pitch_deg, 'DisplayName', 'Feedforward Pitch Deg');
        % plot(data.timestamp_data.timestamp, data.vehicle_attitude_setpoint_data.feedforward_throttle_norm1, 'DisplayName', 'Feedforward Throttle Norm1');
        % plot(data.timestamp_data.timestamp, data.vehicle_attitude_setpoint_data.was_in_air, 'DisplayName', 'Was In Air');
        % xlabel('Timestamp');
        % ylabel('Vehicle Attitude Setpoint2');
        % legend;
        % grid on;

        % if SAVE_AS_IMAGE
        %     % Save the figure as an image
        %     saveas(gcf, fullfile(output_folder, ['vehicle_attitude_setpoint_' current_time '.png']));
        % end

        if PRINT_FRAME_DATA
            % Debug data
            fprintf('Timestamp: %s, Theta Cmd: %s, Theta Cmd Phi: %s, Theta Var: %s, Theta Integra: %s, Theta: %s, Ele: %s, Q: %s, Ctrl Type Theta: %s\n', ...
                num2str(data.timestamp_data.timestamp(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_theta_data.theta_cmd(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_theta_data.theta_cmd_phi(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_theta_data.theta_var(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_theta_data.theta_integra(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_theta_data.theta(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_theta_data.ele(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_theta_data.Q(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_theta_data.ctrl_type_theta(PRINT_FRAME_NUM)));
        end

        % Print the control law theta fields
        figure('Name', 'Parsed Control Law Theta FW Data');
        plot(data.timestamp_data.timestamp, data.control_law_theta_data.theta_cmd, 'DisplayName', 'Theta Cmd');
        hold on;
        plot(data.timestamp_data.timestamp, data.control_law_theta_data.theta_cmd_phi, 'DisplayName', 'Theta Cmd Phi');
        plot(data.timestamp_data.timestamp, data.control_law_theta_data.theta_var, 'DisplayName', 'Theta Var');
        plot(data.timestamp_data.timestamp, data.control_law_theta_data.theta_integra, 'DisplayName', 'Theta Integra');
        plot(data.timestamp_data.timestamp, data.control_law_theta_data.theta, 'DisplayName', 'Theta');
        plot(data.timestamp_data.timestamp, data.control_law_theta_data.ele, 'DisplayName', 'Ele');
        plot(data.timestamp_data.timestamp, data.control_law_theta_data.Q, 'DisplayName', 'Q');
        plot(data.timestamp_data.timestamp, data.control_law_theta_data.ctrl_type_theta, 'DisplayName', 'Ctrl Type Theta');
        
        if data.vehicle_status_data.is_vtol(1)
            plot(data.timestamp_data.timestamp, data.control_law_vtol_data.fw_pitch_weight, 'DisplayName', 'fw_pitch_weight');
            plot(data.timestamp_data.timestamp, data.vehicle_status_data.vehicle_wing_state, 'DisplayName', 'vehicle_wing_state');
        end
        xlabel('Timestamp');
        ylabel('Control Law Theta FW');
        legend;
        grid on;

        if SAVE_AS_IMAGE
            % Save the figure as an image
            saveas(gcf, fullfile(output_folder, ['control_law_theta_' current_time '.png']));
        end

        if PRINT_FRAME_DATA
            % Debug data
            fprintf('Timestamp: %s, Dyaw: %s, Psi2phicmd Integra: %s, Phi Cmd: %s, Phi Var: %s, Phi Integra: %s, Phi: %s, Ail: %s, P: %s, Ctrl Type Phi: %s\n', ...
                num2str(data.timestamp_data.timestamp(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_phi_data.dyaw(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_phi_data.psi2phicmd_integra(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_phi_data.phi_cmd(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_phi_data.phi_var(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_phi_data.phi_integra(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_phi_data.phi(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_phi_data.ail(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_phi_data.P(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_phi_data.ctrl_type_phi(PRINT_FRAME_NUM)));
        end

        % Print the control law phi fields
        figure('Name', 'Parsed Control Law Phi FW Data');
        plot(data.timestamp_data.timestamp, data.control_law_track_data.track_dy, 'DisplayName', 'Track dY');
        plot(data.timestamp_data.timestamp, data.control_law_phi_data.dyaw, 'DisplayName', 'Dyaw');hold on;
        plot(data.timestamp_data.timestamp, data.control_law_phi_data.psi2phicmd_integra, 'DisplayName', 'Psi2phicmd Integra');
        plot(data.timestamp_data.timestamp, data.control_law_phi_data.phi_cmd, 'DisplayName', 'Phi Cmd');
        plot(data.timestamp_data.timestamp, data.control_law_phi_data.phi_var, 'DisplayName', 'Phi Var');
        plot(data.timestamp_data.timestamp, data.control_law_phi_data.phi_integra, 'DisplayName', 'Phi Integra');
        plot(data.timestamp_data.timestamp, data.control_law_phi_data.phi, 'DisplayName', 'Phi');
        plot(data.timestamp_data.timestamp, data.control_law_phi_data.ail, 'DisplayName', 'Ail');
        plot(data.timestamp_data.timestamp, data.control_law_phi_data.P, 'DisplayName', 'P');
        plot(data.timestamp_data.timestamp, data.control_law_phi_data.ctrl_type_phi, 'DisplayName', 'Ctrl Type Phi');
        
        if data.vehicle_status_data.is_vtol(1)
            plot(data.timestamp_data.timestamp, data.control_law_vtol_data.fw_roll_weight, 'DisplayName', 'fw_roll_weight');
            plot(data.timestamp_data.timestamp, data.vehicle_status_data.vehicle_wing_state, 'DisplayName', 'vehicle_wing_state');
        end
        xlabel('Timestamp');
        ylabel('Control Law Phi FW'); 
        legend;
        grid on;

        if SAVE_AS_IMAGE
            % Save the figure as an image
            saveas(gcf, fullfile(output_folder, ['control_law_phi_' current_time '.png']));
        end

        if PRINT_FRAME_DATA
            % Debug data
            fprintf('Timestamp: %s, Yaw Ctl Mode: %s, Psi Cmd: %s, Yaw Rate Cmd: %s, Yaw Rate Var: %s, R: %s, Yaw Rate Integar: %s, Taxi Rud U Integra dY: %s, Taxi Rud U dY: %s, Taxi Rud U Psi: %s, Rud: %s, psi: %s, Ctrl Type Yaw: %s\n', ...
                num2str(data.timestamp_data.timestamp(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_psi_data.yaw_ctl_mode(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_psi_data.psi_cmd(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_psi_data.yaw_rate_cmd(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_psi_data.yaw_rate_var(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_psi_data.R(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_psi_data.yaw_rate_integar(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_psi_data.taxi_rud_u_integra_dY(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_psi_data.taxi_rud_u_dY(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_psi_data.taxi_rud_u_psi(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_psi_data.Rud(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_psi_data.psi(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_psi_data.ctrl_type_yaw(PRINT_FRAME_NUM)));
        end

        % Print the control law psi fields
        figure('Name', 'Parsed Control Law Psi FW Data');
        plot(data.timestamp_data.timestamp, data.control_law_psi_data.yaw_ctl_mode, 'DisplayName', 'Yaw Ctl Mode');
        hold on;
        plot(data.timestamp_data.timestamp, data.control_law_psi_data.psi_cmd, 'DisplayName', 'Psi Cmd');
        plot(data.timestamp_data.timestamp, data.control_law_psi_data.yaw_rate_cmd, 'DisplayName', 'Yaw Rate Cmd');
        plot(data.timestamp_data.timestamp, data.control_law_psi_data.yaw_rate_var, 'DisplayName', 'Yaw Rate Var');
        plot(data.timestamp_data.timestamp, data.control_law_psi_data.R, 'DisplayName', 'R');
        plot(data.timestamp_data.timestamp, data.control_law_psi_data.yaw_rate_integar, 'DisplayName', 'Yaw Rate Integar');
        plot(data.timestamp_data.timestamp, data.control_law_psi_data.taxi_rud_u_integra_dY, 'DisplayName', 'Taxi Rud U Integra dY');
        plot(data.timestamp_data.timestamp, data.control_law_psi_data.taxi_rud_u_dY, 'DisplayName', 'Taxi Rud U dY');
        plot(data.timestamp_data.timestamp, data.control_law_psi_data.taxi_rud_u_psi, 'DisplayName', 'Taxi Rud U Psi');
        plot(data.timestamp_data.timestamp, data.control_law_psi_data.Rud, 'DisplayName', 'Rud');
        plot(data.timestamp_data.timestamp, data.control_law_psi_data.psi, 'DisplayName', 'psi');
        plot(data.timestamp_data.timestamp, data.control_law_psi_data.ctrl_type_yaw, 'DisplayName', 'Ctrl Type Yaw');
        
        if data.vehicle_status_data.is_vtol(1)
            plot(data.timestamp_data.timestamp, data.control_law_vtol_data.fw_yaw_weight, 'DisplayName', 'fw_yaw_weight');
            plot(data.timestamp_data.timestamp, data.vehicle_status_data.vehicle_wing_state, 'DisplayName', 'vehicle_wing_state'); 
        end
        xlabel('Timestamp');
        ylabel('Control Law Psi FW');
        legend;
        grid on;

        if SAVE_AS_IMAGE
            % Save the figure as an image
            saveas(gcf, fullfile(output_folder, ['control_law_psi_' current_time '.png']));
        end

        if PRINT_FRAME_DATA
            % Debug data
            fprintf('Timestamp: %s, Vx Src: %s, Vx Cmd: %s, Vx Var: %s, Vx Integra: %s, Thrust U: %s, Thrust Var: %s, Ctrl Type Thrust: %s, Vias: %s, Vground: %s\n', ...
                num2str(data.timestamp_data.timestamp(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_thrust_data.vx_src(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_thrust_data.vx_cmd(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_thrust_data.vx_var(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_thrust_data.vx_integra(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_thrust_data.thrust_u(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_thrust_data.thrust_var(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_thrust_data.ctrl_type_thrust(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_thrust_data.vias(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_thrust_data.vground(PRINT_FRAME_NUM)));
        end

        % Print the control law thrust fields
        figure('Name', 'Parsed Control Law Thrust FW Data');
        plot(data.timestamp_data.timestamp, data.control_law_thrust_data.vx_src, 'DisplayName', 'Vx Src');hold on;
        plot(data.timestamp_data.timestamp, data.control_law_thrust_data.vx_cmd, 'DisplayName', 'Vx Cmd');
        plot(data.timestamp_data.timestamp, data.control_law_thrust_data.vx_var, 'DisplayName', 'Vx Var');
        plot(data.timestamp_data.timestamp, data.control_law_thrust_data.vx_integra, 'DisplayName', 'Vx Integra');
        plot(data.timestamp_data.timestamp, data.control_law_thrust_data.thrust_u, 'DisplayName', 'Thrust U');
        plot(data.timestamp_data.timestamp, data.control_law_thrust_data.thrust_var, 'DisplayName', 'Thrust Var');
        plot(data.timestamp_data.timestamp, data.control_law_thrust_data.ctrl_type_thrust, 'DisplayName', 'Ctrl Type Thrust');
        plot(data.timestamp_data.timestamp, data.control_law_thrust_data.vias, 'DisplayName', 'Vias');
        plot(data.timestamp_data.timestamp, data.control_law_thrust_data.vground, 'DisplayName', 'Vground');
        
        if data.vehicle_status_data.is_vtol(1)
            plot(data.timestamp_data.timestamp, data.control_law_vtol_data.fw_thr_weight, 'DisplayName', 'fw_thr_weight');
            plot(data.timestamp_data.timestamp, data.vehicle_status_data.vehicle_wing_state, 'DisplayName', 'vehicle_wing_state'); 
        end
        xlabel('Timestamp');
        ylabel('Control Law Thrust FW');
        legend;
        grid on;

        if SAVE_AS_IMAGE
            % Save the figure as an image
            saveas(gcf, fullfile(output_folder, ['control_law_thrust_' current_time '.png']));
        end

        if PRINT_FRAME_DATA
            % Debug data
            fprintf('Timestamp: %s, Wheel Front U Integra dY: %s, Wheel Front U dY: %s, Wheel Front U Psi: %s, Wheel Front U: %s\n', ...
                num2str(data.timestamp_data.timestamp(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_wheel_data.wheel_front_u_integra_dY(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_wheel_data.wheel_front_u_dY(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_wheel_data.wheel_front_u_psi(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_wheel_data.wheel_front_u(PRINT_FRAME_NUM)));
        end

        % Print the control law wheel fields
        figure('Name', 'Parsed Control Law Wheel FW Data');
        plot(data.timestamp_data.timestamp, data.control_law_wheel_data.wheel_front_u_integra_dY, 'DisplayName', 'Wheel Front U Integra dY');hold on;
        plot(data.timestamp_data.timestamp, data.control_law_wheel_data.wheel_front_u_dY, 'DisplayName', 'Wheel Front U dY');
        plot(data.timestamp_data.timestamp, data.control_law_wheel_data.wheel_front_u_psi, 'DisplayName', 'Wheel Front U Psi');
        plot(data.timestamp_data.timestamp, data.control_law_wheel_data.wheel_front_u, 'DisplayName', 'Wheel Front U');
        xlabel('Timestamp');
        ylabel('Control Law Wheel FW');
        legend;
        grid on;

        if SAVE_AS_IMAGE
            % Save the figure as an image
            saveas(gcf, fullfile(output_folder, ['control_law_wheel_' current_time '.png']));
        end

        if PRINT_FRAME_DATA
            % Debug data
            fprintf('Timestamp: %s, Break Cmd: %s, Break U: %s\n', ...
                num2str(data.timestamp_data.timestamp(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_break_data.break_cmd(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_break_data.break_u(PRINT_FRAME_NUM)));
        end

        % Print the control law break fields
        figure('Name', 'Parsed Control Law Break FW Data');
        plot(data.timestamp_data.timestamp, data.control_law_break_data.break_cmd, 'DisplayName', 'Break Cmd');hold on;        
        plot(data.timestamp_data.timestamp, data.control_law_break_data.break_u, 'DisplayName', 'Break U');
        xlabel('Timestamp');
        ylabel('Control Law Break FW');
        legend;
        grid on;

        if SAVE_AS_IMAGE
            % Save the figure as an image
            saveas(gcf, fullfile(output_folder, ['control_law_break_' current_time '.png']));
        end

        if PRINT_FRAME_DATA
            % Debug data
            fprintf('Timestamp: %s, H Cmd: %s, H: %s, Hdot Cmd: %s, Hdot Cmd H: %s, Hdot Var: %s, Hdot Integra: %s, Hdot: %s, Theta Trim: %s, Theta Cmd: %s, Ctrl Type Lon: %s\n', ...
                num2str(data.timestamp_data.timestamp(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_alt_data.h_cmd(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_alt_data.h(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_alt_data.hdot_cmd(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_alt_data.hdot_cmd_h(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_alt_data.hdot_var(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_alt_data.hdot_integra(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_alt_data.hdot(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_alt_data.theta_trim(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_alt_data.theta_cmd(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_alt_data.ctrl_type_lon(PRINT_FRAME_NUM)));
        end

        % Print the control law alt fields
        figure('Name', 'Parsed Control Law Alt FW Data');
        plot(data.timestamp_data.timestamp, data.control_law_alt_data.h_cmd, 'DisplayName', 'H Cmd');hold on;        
        plot(data.timestamp_data.timestamp, data.control_law_alt_data.h, 'DisplayName', 'H');
        plot(data.timestamp_data.timestamp, data.control_law_alt_data.hdot_cmd, 'DisplayName', 'Hdot Cmd');
        plot(data.timestamp_data.timestamp, data.control_law_alt_data.hdot_cmd_h, 'DisplayName', 'Hdot Cmd H');
        plot(data.timestamp_data.timestamp, data.control_law_alt_data.hdot_var, 'DisplayName', 'Hdot Var');
        plot(data.timestamp_data.timestamp, data.control_law_alt_data.hdot_integra, 'DisplayName', 'Hdot Integra');
        plot(data.timestamp_data.timestamp, data.control_law_alt_data.hdot, 'DisplayName', 'Hdot');
        plot(data.timestamp_data.timestamp, data.control_law_alt_data.theta_trim, 'DisplayName', 'Theta Trim');
        plot(data.timestamp_data.timestamp, data.control_law_alt_data.theta_cmd, 'DisplayName', 'Theta Cmd');
        plot(data.timestamp_data.timestamp, data.control_law_alt_data.ctrl_type_lon, 'DisplayName', 'Ctrl Type Lon');
        xlabel('Timestamp');
        ylabel('Control Law Alt FW');
        legend;
        grid on;
        
        if SAVE_AS_IMAGE
            % Save the figure as an image
            saveas(gcf, fullfile(output_folder, ['control_law_alt_' current_time '.png']));
        end

        if PRINT_FRAME_DATA
            % Debug data
            fprintf('Timestamp: %s, Track Vy: %s, Track dY: %s, Track dL: %s, Track Psi: %s, Phicmd Vy Integra: %s, Phi Cmd Vy: %s, Phi Cmd Psi: %s\n', ...
                num2str(data.timestamp_data.timestamp(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_track_data.track_vy(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_track_data.track_dy(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_track_data.track_dl(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_track_data.track_psi(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_track_data.phicmd_vy_integra(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_track_data.PhiCmd_Vy(PRINT_FRAME_NUM)), ...
                num2str(data.control_law_track_data.PhiCmd_Psi(PRINT_FRAME_NUM)));
        end

        % Print the control law track fields
        figure('Name', 'Control Law Track FW');
        plot(data.timestamp_data.timestamp, data.control_law_track_data.track_vy, 'DisplayName', 'Track Vy');hold on;        
        plot(data.timestamp_data.timestamp, data.control_law_track_data.track_dy, 'DisplayName', 'Track dY');
        plot(data.timestamp_data.timestamp, data.control_law_track_data.track_dl, 'DisplayName', 'Track dL');
        plot(data.timestamp_data.timestamp, data.control_law_track_data.track_psi, 'DisplayName', 'Track Psi');
        plot(data.timestamp_data.timestamp, data.control_law_track_data.track_vycmd, 'DisplayName', 'Track Vy Cmd');
        plot(data.timestamp_data.timestamp, data.control_law_track_data.phicmd_vy_integra, 'DisplayName', 'Phicmd Vy Integra');
        plot(data.timestamp_data.timestamp, data.control_law_track_data.PhiCmd_Vy, 'DisplayName', 'Phi Cmd Vy');
        plot(data.timestamp_data.timestamp, data.control_law_track_data.PhiCmd_Psi, 'DisplayName', 'Phi Cmd Psi');
        xlabel('Timestamp');
        ylabel('Control Law Track FW');
        legend;
        grid on;
    end
%%
    if data.vehicle_status_data.is_rotary_wing(1) || data.vehicle_status_data.is_vtol(1)
%         if PRINT_FRAME_DATA
%             % Debug data
%             fprintf('Timestamp: %s, xy_ctlMode_mc: %s, dL_mc: %s, Vx_cmd_mc: %s, Vx_var_mc: %s,Vx_int_mc: %s, Vx_mc: %s, dY_mc: %s, Vy_cmd_mc: %s, Vy_var_mc: %s, Vy_int_mc: %s, Vy_mc: %s, z_ctlMode_mc: %s, H_cmd_mc: %s, H_mc: %s, Hdot_cmd_mc: %s, Hdot_var_mc: %s, Hdot_int_mc: %s, Hdot_mc: %s, thrust_mc: %s\n', ...
%                 num2str(data.timestamp_data.timestamp(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_track_mc_data.xy_ctlMode_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_track_mc_data.dL_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_track_mc_data.Vx_cmd_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_track_mc_data.Vx_var_mc(PRINT_FRAME_NUM)), ...                
%                 num2str(data.control_law_track_mc_data.Vx_int_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_track_mc_data.Vx_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_track_mc_data.dY_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_track_mc_data.Vy_cmd_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_track_mc_data.Vy_var_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_track_mc_data.Vy_int_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_track_mc_data.Vy_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_track_mc_data.z_ctlMode_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_track_mc_data.H_cmd_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_track_mc_data.H_mc(PRINT_FRAME_NUM)), ...                
%                 num2str(data.control_law_track_mc_data.Hdot_cmd_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_track_mc_data.Hdot_var_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_track_mc_data.Hdot_int_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_track_mc_data.Hdot_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_track_mc_data.thrust_mc(PRINT_FRAME_NUM)));
%           end
%         
%           if PRINT_FRAME_DATA
%             % Debug data
%             fprintf('Timestamp: %s, Phi Cmd MC: %s, Phi Rate Cmd MC: %s, Phi Rate Int MC: %s, M Roll MC: %s, Theta Cmd MC: %s, Theta Rate Cmd MC: %s, Theta Rate Int MC: %s, M Pitch MC: %s, Psi Cmd MC: %s, Psi Rate Cmd MC: %s, Psi Rate SP MC: %s, Psi Rate Int MC: %s, M Yaw MC: %s, H Cmd MC: %s, Hdot Cmd MC: %s, Hdot Int MC: %s, F Thrust MC: %s, CtrlType H MC: %s\n', ...
%                 num2str(data.timestamp_data.timestamp(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_xyz_mc_data.Phi_Cmd_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_xyz_mc_data.PhiRate_Cmd_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_xyz_mc_data.PhiRate_Int_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_xyz_mc_data.M_Roll_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_xyz_mc_data.Theta_Cmd_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_xyz_mc_data.ThetaRate_Cmd_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_xyz_mc_data.ThetaRate_Int_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_xyz_mc_data.M_Pitch_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_xyz_mc_data.Psi_Cmd_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_xyz_mc_data.PsiRate_Cmd_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_xyz_mc_data.PsiRate_sp_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_xyz_mc_data.PsiRate_Int_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_xyz_mc_data.M_Yaw_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_xyz_mc_data.H_Cmd_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_xyz_mc_data.Hdot_Cmd_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_xyz_mc_data.Hdot_Int_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_xyz_mc_data.F_thrust_mc(PRINT_FRAME_NUM)), ...
%                 num2str(data.control_law_xyz_mc_data.CtrlType_H_mc(PRINT_FRAME_NUM)));
%           end
%         
%           if PRINT_FRAME_DATA
%             % Debug data
%             fprintf('Timestamp: %s, Sp Z: %s, Sp Vz: %s, Hdot Int: %s, F Thrust: %s, CtrlType H: %s\n', ...
%                 num2str(data.timestamp_data.timestamp(PRINT_FRAME_NUM)), ...
%                 num2str(data.vehicle_local_position_setpoint_data.Sp_Z(PRINT_FRAME_NUM)), ...
%                 num2str(data.vehicle_local_position_setpoint_data.Sp_Vz(PRINT_FRAME_NUM)), ...
%                 num2str(data.vehicle_local_position_setpoint_data.Hdot_Int(PRINT_FRAME_NUM)), ...
%                 num2str(data.vehicle_local_position_setpoint_data.F_thrust(PRINT_FRAME_NUM)), ...
%                 num2str(data.vehicle_local_position_setpoint_data.CtrlType_H(PRINT_FRAME_NUM)));
%           end
%          
%         if SAVE_AS_IMAGE
%             % Save the figure as an image
%             saveas(gcf, fullfile(output_folder, ['control_law_track_mc_' current_time '.png']));
%         end
%         
%         if SAVE_AS_IMAGE
%             % Save the figure as an image
%             saveas(gcf, fullfile(output_folder, ['control_law_xyz_mc_' current_time '.png']));
%         end    
% 
%         if SAVE_AS_IMAGE
%             % Save the figure as an image
%             saveas(gcf, fullfile(output_folder, ['vehicle_local_position_setpoint_' current_time '.png']));
%         end
        % Plot Control Law X MC        
        figure('Name', 'Control Law X MC');    
        plot(data.timestamp_data.timestamp, data.control_law_track_mc_data.xy_ctlMode_mc, 'DisplayName', 'xy_ctlMode_mc');
        hold on;        
        plot(data.timestamp_data.timestamp, data.control_law_track_mc_data.dL_mc, 'DisplayName', 'dL_mc');
        plot(data.timestamp_data.timestamp, data.control_law_track_mc_data.Vx_cmd_mc, 'DisplayName', 'Vx_cmd_mc');
        plot(data.timestamp_data.timestamp, data.control_law_track_mc_data.Vx_var_mc, 'DisplayName', 'Vx_var_mc');
        plot(data.timestamp_data.timestamp, data.control_law_track_mc_data.Vx_int_mc, 'DisplayName', 'Vx_int_mc');
        plot(data.timestamp_data.timestamp, data.control_law_track_mc_data.Vx_mc, 'DisplayName', 'Vx_mc');
        plot(data.timestamp_data.timestamp, data.control_law_xyz_mc_data.theta_cmd_mc, 'DisplayName', 'theta_cmd_mc');        
        plot(data.timestamp_data.timestamp, data.control_law_xyz_mc_data.theta_mc, 'DisplayName', 'theta_mc');
        plot(data.timestamp_data.timestamp, data.control_law_xyz_mc_data.thetaRate_cmd_mc, 'DisplayName', 'thetaRate_cmd_mc');
        plot(data.timestamp_data.timestamp, data.control_law_xyz_mc_data.thetaRate_int_mc*1000, 'DisplayName', 'thetaRate_int_mc*1000');
        plot(data.timestamp_data.timestamp, data.control_law_xyz_mc_data.thetaRate_mc, 'DisplayName', 'thetaRate_mc');
        plot(data.timestamp_data.timestamp, data.control_law_xyz_mc_data.thetaRate_filter_mc, 'DisplayName', 'thetaRate_filter_mc');
        plot(data.timestamp_data.timestamp, data.control_law_xyz_mc_data.theta_M_mc*100, 'DisplayName', 'theta_M_mc*100');
        
        if data.vehicle_status_data.is_vtol(1)
            plot(data.timestamp_data.timestamp, data.control_law_vtol_data.mc_pitch_weight, 'DisplayName', 'mc_pitch_weight');
            plot(data.timestamp_data.timestamp, data.vehicle_status_data.vehicle_wing_state, 'DisplayName', 'vehicle_wing_state');
        end
        
        xlabel('Timestamp');
        ylabel('Control Law X MC');
        legend;
        grid on;
        
        % Plot Control Law Y MC
        figure('Name', 'Control Law Y MC');
        plot(data.timestamp_data.timestamp, data.control_law_track_mc_data.xy_ctlMode_mc, 'DisplayName', 'xy_ctlMode_mc');
        hold on;        
        plot(data.timestamp_data.timestamp, data.control_law_track_mc_data.dY_mc, 'DisplayName', 'dY_mc');
        plot(data.timestamp_data.timestamp, data.control_law_track_mc_data.Vy_cmd_mc, 'DisplayName', 'Vy_cmd_mc');
        plot(data.timestamp_data.timestamp, data.control_law_track_mc_data.Vy_var_mc, 'DisplayName', 'Vy_var_mc');
        plot(data.timestamp_data.timestamp, data.control_law_track_mc_data.Vy_int_mc, 'DisplayName', 'Vy_int_mc');
        plot(data.timestamp_data.timestamp, data.control_law_track_mc_data.Vy_mc, 'DisplayName', 'Vy_mc');
        plot(data.timestamp_data.timestamp, data.control_law_xyz_mc_data.phi_cmd_mc, 'DisplayName', 'phi_cmd_mc');
        plot(data.timestamp_data.timestamp, data.control_law_xyz_mc_data.phi_mc, 'DisplayName', 'phi_mc');
        plot(data.timestamp_data.timestamp, data.control_law_xyz_mc_data.phiRate_cmd_mc, 'DisplayName', 'phiRate_cmd_mc');
        plot(data.timestamp_data.timestamp, data.control_law_xyz_mc_data.phiRate_int_mc*1000, 'DisplayName', 'phiRate_int_mc*1000');
        plot(data.timestamp_data.timestamp, data.control_law_xyz_mc_data.phiRate_mc, 'DisplayName', 'phiRate_mc');
        plot(data.timestamp_data.timestamp, data.control_law_xyz_mc_data.phiRate_filter_mc, 'DisplayName', 'phiRate_filter_mc');
        plot(data.timestamp_data.timestamp, data.control_law_xyz_mc_data.phi_M_mc*100, 'DisplayName', 'phi_M_mc*100');
        
        if data.vehicle_status_data.is_vtol(1)
            plot(data.timestamp_data.timestamp, data.control_law_vtol_data.mc_roll_weight, 'DisplayName', 'mc_roll_weight');
            plot(data.timestamp_data.timestamp, data.vehicle_status_data.vehicle_wing_state, 'DisplayName', 'vehicle_wing_state');
        end
        xlabel('Timestamp');
        ylabel('Control Law Y MC');
        legend;
        grid on;
        
        % Plot Control Law Psi MC
        figure('Name', 'Control Law Psi MC');  
        plot(data.timestamp_data.timestamp, data.control_law_xyz_mc_data.psi_ctlMod_mc, 'DisplayName', 'psi_ctlMod_mc');
        hold on;        
        plot(data.timestamp_data.timestamp, data.control_law_xyz_mc_data.psi_cmd_mc, 'DisplayName', 'psi_cmd_mc');
        plot(data.timestamp_data.timestamp, data.control_law_xyz_mc_data.psi_mc, 'DisplayName', 'psi_mc');
        plot(data.timestamp_data.timestamp, data.control_law_xyz_mc_data.psiRate_cmd_mc, 'DisplayName', 'psiRate_cmd_mc');
        plot(data.timestamp_data.timestamp, data.control_law_xyz_mc_data.psiRate_int_mc, 'DisplayName', 'psiRate_int_mc');
        plot(data.timestamp_data.timestamp, data.control_law_xyz_mc_data.psiRate_mc, 'DisplayName', 'psiRate_mc');
        plot(data.timestamp_data.timestamp, data.control_law_xyz_mc_data.psiRate_filter_mc, 'DisplayName', 'psiRate_filter_mc');
        plot(data.timestamp_data.timestamp, data.control_law_xyz_mc_data.psi_M_mc, 'DisplayName', 'psi_M_mc');
        
        if data.vehicle_status_data.is_vtol(1)
            plot(data.timestamp_data.timestamp, data.control_law_vtol_data.mc_yaw_weight, 'DisplayName', 'mc_yaw_weight');
            plot(data.timestamp_data.timestamp, data.vehicle_status_data.vehicle_wing_state, 'DisplayName', 'vehicle_wing_state');  
        end
        xlabel('Timestamp');
        ylabel('Control Law Psi MC');
        legend;
        grid on;

        % Plot Control Law H MC
        figure('Name', 'Control Law H MC');
        plot(data.timestamp_data.timestamp, data.control_law_track_mc_data.H_cmd_mc, 'DisplayName', 'H_cmd_mc');
        hold on;
        plot(data.timestamp_data.timestamp, data.control_law_track_mc_data.H_mc, 'DisplayName', 'H_mc');               
        xlabel('Timestamp');
        ylabel('Control Law H MC');
        legend;
        grid on;

        % Plot Control Law Hdot MC
        figure('Name', 'Control Law Hdot MC');  
        plot(data.timestamp_data.timestamp, data.control_law_track_mc_data.z_ctlMode_mc, 'DisplayName', 'z_ctlMode_mc');
        hold on;       
        plot(data.timestamp_data.timestamp, data.control_law_track_mc_data.H_cmd_mc, 'DisplayName', 'H_cmd_mc');
        plot(data.timestamp_data.timestamp, data.control_law_track_mc_data.H_mc, 'DisplayName', 'H_mc');
        plot(data.timestamp_data.timestamp, data.control_law_track_mc_data.Hdot_cmd_mc, 'DisplayName', 'Hdot_cmd_mc');
        plot(data.timestamp_data.timestamp, data.control_law_track_mc_data.Hdot_var_mc, 'DisplayName', 'Hdot_var_mc');
        plot(data.timestamp_data.timestamp, data.control_law_track_mc_data.Hdot_int_mc, 'DisplayName', 'Hdot_int_mc');
        plot(data.timestamp_data.timestamp, data.control_law_track_mc_data.Hdot_mc, 'DisplayName', 'Hdot_mc');
        plot(data.timestamp_data.timestamp, data.control_law_track_mc_data.thrust_mc, 'DisplayName', 'thrust_mc');
        
        if data.vehicle_status_data.is_vtol(1)
            plot(data.timestamp_data.timestamp, data.control_law_vtol_data.mc_thr_weight, 'DisplayName', 'mc_thr_weight');
            plot(data.timestamp_data.timestamp, data.vehicle_status_data.vehicle_wing_state, 'DisplayName', 'vehicle_wing_state');    
        end
        xlabel('Timestamp');
        ylabel('Control Law Hdot MC');
        legend;
        grid on;

        if SAVE_AS_IMAGE
            % Save the figure as an image
            saveas(gcf, fullfile(output_folder, ['control_law_xyz_mc_' current_time '.png']));
        end
    end

    % Plot Control Law vtol
    if data.vehicle_status_data.is_vtol(1)
        figure('Name', 'Control Law vtol');  
        plot(data.timestamp_data.timestamp, data.control_law_vtol_data.fw_thr_weight, 'DisplayName', 'fw_thr_weight');
        hold on;       
        plot(data.timestamp_data.timestamp, data.control_law_vtol_data.fw_roll_weight, 'DisplayName', 'fw_roll_weight');
        plot(data.timestamp_data.timestamp, data.control_law_vtol_data.fw_pitch_weight, 'DisplayName', 'fw_pitch_weight');
        plot(data.timestamp_data.timestamp, data.control_law_vtol_data.fw_yaw_weight, 'DisplayName', 'fw_yaw_weight');
        plot(data.timestamp_data.timestamp, data.control_law_vtol_data.mc_thr_weight, 'DisplayName', 'mc_thr_weight');
        plot(data.timestamp_data.timestamp, data.control_law_vtol_data.mc_roll_weight, 'DisplayName', 'mc_roll_weight');
        plot(data.timestamp_data.timestamp, data.control_law_vtol_data.mc_pitch_weight, 'DisplayName', 'mc_pitch_weight');
        plot(data.timestamp_data.timestamp, data.control_law_vtol_data.mc_yaw_weight, 'DisplayName', 'mc_yaw_weight');
        plot(data.timestamp_data.timestamp, data.control_law_vtol_data.gain_fw, 'DisplayName', 'gain_fw');
        plot(data.timestamp_data.timestamp, data.vehicle_status_data.vehicle_wing_state, 'DisplayName', 'vehicle_wing_state');
        xlabel('Timestamp');
        ylabel('Control Law vtol');
        legend;
        grid on;

        if SAVE_AS_IMAGE
            % Save the figure as an image
            saveas(gcf, fullfile(output_folder, ['control_law_vtol_' current_time '.png']));
        end
    end

    if PRINT_FRAME_DATA
        % Debug data
        fprintf('Timestamp: %s, Actuator Control 1: %s, Actuator Control 2: %s, Actuator Control 3: %s, Actuator Control 4: %s, Actuator Control 5: %s, Actuator Control 6: %s, Actuator Control 7: %s, Actuator Control 8: %s, Actuator Control 9: %s, Actuator Control 10: %s\n', ...
            num2str(data.timestamp_data.timestamp(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_controls_0_data.act_ctl1(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_controls_0_data.act_ctl2(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_controls_0_data.act_ctl3(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_controls_0_data.act_ctl4(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_controls_0_data.act_ctl5(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_controls_0_data.act_ctl6(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_controls_0_data.act_ctl7(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_controls_0_data.act_ctl8(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_controls_0_data.act_ctl9(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_controls_0_data.act_ctl10(PRINT_FRAME_NUM)));
    end

    
    %%
    % Plot actuator controls 0 fields
    figure('Name', 'Parsed Actuator Controls 0 Data');
    plot(data.timestamp_data.timestamp, data.actuator_controls_0_data.act_ctl1, 'DisplayName', 'Actuator Control 1');
    hold on;
    plot(data.timestamp_data.timestamp, data.actuator_controls_0_data.act_ctl2, 'DisplayName', 'Actuator Control 2');
    plot(data.timestamp_data.timestamp, data.actuator_controls_0_data.act_ctl3, 'DisplayName', 'Actuator Control 3');
    plot(data.timestamp_data.timestamp, data.actuator_controls_0_data.act_ctl4, 'DisplayName', 'Actuator Control 4');
    plot(data.timestamp_data.timestamp, data.actuator_controls_0_data.act_ctl5, 'DisplayName', 'Actuator Control 5');
    plot(data.timestamp_data.timestamp, data.actuator_controls_0_data.act_ctl6, 'DisplayName', 'Actuator Control 6');
    plot(data.timestamp_data.timestamp, data.actuator_controls_0_data.act_ctl7, 'DisplayName', 'Actuator Control 7');
    plot(data.timestamp_data.timestamp, data.actuator_controls_0_data.act_ctl8, 'DisplayName', 'Actuator Control 8');
    plot(data.timestamp_data.timestamp, data.actuator_controls_0_data.act_ctl9, 'DisplayName', 'Actuator Control 9');
    plot(data.timestamp_data.timestamp, data.actuator_controls_0_data.act_ctl10, 'DisplayName', 'Actuator Control 10');
   
    plot(data.timestamp_data.timestamp, data.actuator_controls_0_data.act_ctl11, 'DisplayName', 'Actuator Control 11');
    plot(data.timestamp_data.timestamp, data.actuator_controls_0_data.act_ctl12, 'DisplayName', 'Actuator Control 12');
    plot(data.timestamp_data.timestamp, data.actuator_controls_0_data.act_ctl13, 'DisplayName', 'Actuator Control 13');
    plot(data.timestamp_data.timestamp, data.actuator_controls_0_data.act_ctl14, 'DisplayName', 'Actuator Control 14');
    plot(data.timestamp_data.timestamp, data.actuator_controls_0_data.act_ctl15, 'DisplayName', 'Actuator Control 15');
    plot(data.timestamp_data.timestamp, data.actuator_controls_0_data.act_ctl16, 'DisplayName', 'Actuator Control 16');
   
    xlabel('Timestamp');
    ylabel('Actuator Controls 0');
    legend;
    grid on;

    %%
    if SAVE_AS_IMAGE
        % Save the figure as an image
        saveas(gcf, fullfile(output_folder, ['actuator_controls_0_' current_time '.png']));
    end

    if PRINT_FRAME_DATA
        % Debug data
        fprintf('Timestamp: %s, Actuator Output 1: %s, Actuator Output 2: %s, Actuator Output 3: %s, Actuator Output 4: %s, Actuator Output 5: %s, Actuator Output 6: %s, Actuator Output 7: %s, Actuator Output 8: %s, Actuator Output 9: %s, Actuator Output 10: %s\n', ...
            num2str(data.timestamp_data.timestamp(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_outputs_data.act_out1(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_outputs_data.act_out2(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_outputs_data.act_out3(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_outputs_data.act_out4(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_outputs_data.act_out5(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_outputs_data.act_out6(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_outputs_data.act_out7(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_outputs_data.act_out8(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_outputs_data.act_out9(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_outputs_data.act_out10(PRINT_FRAME_NUM)));
    end

    %%
    % Plot actuator outputs fields
    figure('Name', 'Parsed Actuator Outputs Data');
    plot(data.timestamp_data.timestamp, data.actuator_outputs_data.act_out1, 'DisplayName', 'Actuator Output 1');
    hold on;
    plot(data.timestamp_data.timestamp, data.actuator_outputs_data.act_out2, 'DisplayName', 'Actuator Output 2');
    plot(data.timestamp_data.timestamp, data.actuator_outputs_data.act_out3, 'DisplayName', 'Actuator Output 3');
    plot(data.timestamp_data.timestamp, data.actuator_outputs_data.act_out4, 'DisplayName', 'Actuator Output 4');
    plot(data.timestamp_data.timestamp, data.actuator_outputs_data.act_out5, 'DisplayName', 'Actuator Output 5');
    plot(data.timestamp_data.timestamp, data.actuator_outputs_data.act_out6, 'DisplayName', 'Actuator Output 6');
    plot(data.timestamp_data.timestamp, data.actuator_outputs_data.act_out7, 'DisplayName', 'Actuator Output 7');
    plot(data.timestamp_data.timestamp, data.actuator_outputs_data.act_out8, 'DisplayName', 'Actuator Output 8');
    plot(data.timestamp_data.timestamp, data.actuator_outputs_data.act_out9, 'DisplayName', 'Actuator Output 9');
    plot(data.timestamp_data.timestamp, data.actuator_outputs_data.act_out10, 'DisplayName', 'Actuator Output 10');
    plot(data.timestamp_data.timestamp, data.actuator_outputs_data.act_out11, 'DisplayName', 'Actuator Output 11');
    plot(data.timestamp_data.timestamp, data.actuator_outputs_data.act_out12, 'DisplayName', 'Actuator Output 12');
    plot(data.timestamp_data.timestamp, data.actuator_outputs_data.act_out13, 'DisplayName', 'Actuator Output 13');
    plot(data.timestamp_data.timestamp, data.actuator_outputs_data.act_out14, 'DisplayName', 'Actuator Output 14');
    plot(data.timestamp_data.timestamp, data.actuator_outputs_data.act_out15, 'DisplayName', 'Actuator Output 15');
    plot(data.timestamp_data.timestamp, data.actuator_outputs_data.act_out16, 'DisplayName', 'Actuator Output 16');
   
    xlabel('Timestamp');
    ylabel('Actuator Outputs');
    legend;
    grid on;

    %%
    if SAVE_AS_IMAGE
        % Save the figure as an image
        saveas(gcf, fullfile(output_folder, ['actuator_outputs_' current_time '.png']));
    end

    if PRINT_FRAME_DATA
        % Debug data
        fprintf('Timestamp: %s, Actuator Pulse 1: %s, Actuator Pulse 2: %s, Actuator Pulse 3: %s, Actuator Pulse 4: %s, Actuator Pulse 5: %s, Actuator Pulse 6: %s, Actuator Pulse 7: %s, Actuator Pulse 8: %s, Actuator Pulse 9: %s, Actuator Pulse 10: %s\n', ...
            num2str(data.timestamp_data.timestamp(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_inputs_data.act_pulse1(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_inputs_data.act_pulse2(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_inputs_data.act_pulse3(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_inputs_data.act_pulse4(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_inputs_data.act_pulse5(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_inputs_data.act_pulse6(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_inputs_data.act_pulse7(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_inputs_data.act_pulse8(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_inputs_data.act_pulse9(PRINT_FRAME_NUM)), ...
            num2str(data.actuator_inputs_data.act_pulse10(PRINT_FRAME_NUM)));
    end

    % Plot actuator inputs fields
    figure('Name', 'Parsed Actuator Inputs Data');
    plot(data.timestamp_data.timestamp, data.actuator_inputs_data.act_pulse1, 'DisplayName', 'Actuator Pulse 1');
    hold on;
    plot(data.timestamp_data.timestamp, data.actuator_inputs_data.act_pulse2, 'DisplayName', 'Actuator Pulse 2');
    plot(data.timestamp_data.timestamp, data.actuator_inputs_data.act_pulse3, 'DisplayName', 'Actuator Pulse 3');
    plot(data.timestamp_data.timestamp, data.actuator_inputs_data.act_pulse4, 'DisplayName', 'Actuator Pulse 4');
    plot(data.timestamp_data.timestamp, data.actuator_inputs_data.act_pulse5, 'DisplayName', 'Actuator Pulse 5');
    plot(data.timestamp_data.timestamp, data.actuator_inputs_data.act_pulse6, 'DisplayName', 'Actuator Pulse 6');
    plot(data.timestamp_data.timestamp, data.actuator_inputs_data.act_pulse7, 'DisplayName', 'Actuator Pulse 7');
    plot(data.timestamp_data.timestamp, data.actuator_inputs_data.act_pulse8, 'DisplayName', 'Actuator Pulse 8');
    plot(data.timestamp_data.timestamp, data.actuator_inputs_data.act_pulse9, 'DisplayName', 'Actuator Pulse 9');
    plot(data.timestamp_data.timestamp, data.actuator_inputs_data.act_pulse10, 'DisplayName', 'Actuator Pulse 10');
    xlabel('Timestamp');
    ylabel('Actuator Inputs');
    legend;
    grid on;

    if SAVE_AS_IMAGE
        % Save the figure as an image
        saveas(gcf, fullfile(output_folder, ['actuator_inputs_' current_time '.png']));
    end

    if USE_EXTINS_1
        if PRINT_FRAME_DATA
			% Debug data
			fprintf('Timestamp: %s, ExtIns Gx Raw: %s, ExtIns Gy Raw: %s, ExtIns Gz Raw: %s, ExtIns Ax Raw: %s, ExtIns Ay Raw: %s, ExtIns Az Raw: %s, ExtIns Temp Raw: %s, ExtIns Fix Status: %s, ExtIns Flags: %s, ExtIns Num SV: %s, ExtIns Year: %s, ExtIns Month: %s, ExtIns Day: %s, ExtIns Hour: %s, ExtIns Min: %s, ExtIns Sec: %s, ExtIns Roll: %s, ExtIns Pitch: %s, ExtIns Yaw: %s, ExtIns Roll Rate: %s, ExtIns Pitch Rate: %s, ExtIns Yaw Rate: %s, ExtIns XAcc: %s, ExtIns YAcc: %s, ExtIns ZAcc: %s, ExtIns Lon: %s, ExtIns Lat: %s, ExtIns Alt: %s, ExtIns vel_n: %s, ExtIns vel_e: %s, ExtIns vel_d: %s, ExtIns GPS true heading: %s, ExtIns Lat Raw: %s, ExtIns Lon Raw: %s ExtIns Alt Raw: %s', ...
				num2str(data.timestamp_data.timestamp(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_Gx_raw(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_Gy_raw(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_Gz_raw(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_Ax_raw(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_Ay_raw(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_Az_raw(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_temp_raw(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_fix_status(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_flags(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_num_SV(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_year(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_month(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_day(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_hour(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_min(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_sec(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_roll(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_pitch(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_yaw(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_roll_rate(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_pitch_rate(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_yaw_rate(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_xAcc(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_yAcc(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_zAcc(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_lon(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_lat(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_alt(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_vel_n(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_vel_e(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_vel_d(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_gps_true_heading_deg(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_lat_raw(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_lon_raw(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_1_data.extIns_alt_raw(PRINT_FRAME_NUM)));
		end

		% Plot sensor extIns fields
		figure('Name', 'Parsed Sensor ExtIns 2 Data');
		% subplot(5, 1, 1);
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_Gx_raw, 'DisplayName', 'Gx Raw');
		hold on;
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_Gy_raw, 'DisplayName', 'Gy Raw');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_Gz_raw, 'DisplayName', 'Gz Raw');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_Ax_raw, 'DisplayName', 'Ax Raw');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_Ay_raw, 'DisplayName', 'Ay Raw');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_Az_raw, 'DisplayName', 'Az Raw');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_temp_raw, 'DisplayName', 'Temp Raw');
		% xlabel('Timestamp');
		% ylabel('Sensor ExtIns Raw');
		% legend;
		% grid on;

		% subplot(5, 1, 2);
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_fix_status, 'DisplayName', 'Fix Status');
		% hold on;
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_flags, 'DisplayName', 'Flags');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_num_SV, 'DisplayName', 'Num SV');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_year, 'DisplayName', 'Year');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_month, 'DisplayName', 'Month');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_day, 'DisplayName', 'Day');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_hour, 'DisplayName', 'Hour');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_min, 'DisplayName', 'Min');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_sec, 'DisplayName', 'Sec');
		% xlabel('Timestamp');
		% ylabel('Sensor ExtIns Fix');
		% legend;
		% grid on;

		% subplot(5, 1, 3);
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_roll, 'DisplayName', 'Roll');
		% hold on;
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_pitch, 'DisplayName', 'Pitch');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_yaw, 'DisplayName', 'Yaw');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_roll_rate, 'DisplayName', 'Roll Rate');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_pitch_rate, 'DisplayName', 'Pitch Rate');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_yaw_rate, 'DisplayName', 'Yaw Rate');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_xAcc, 'DisplayName', 'XAcc');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_yAcc, 'DisplayName', 'YAcc');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_zAcc, 'DisplayName', 'ZAcc');
		% xlabel('Timestamp');
		% ylabel('Sensor ExtIns Attitude');
		% legend;
		% grid on;

		% subplot(5, 1, 4);
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_lon, 'DisplayName', 'Longitude');
		% hold on;
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_lat, 'DisplayName', 'Latitude');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_alt, 'DisplayName', 'Altitute');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_vel_n, 'DisplayName', 'Velocity North');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_vel_e, 'DisplayName', 'Velocity East');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_vel_d, 'DisplayName', 'Velocity Down');
		% xlabel('Timestamp');
		% ylabel('Sensor ExtIns Position');
		% legend;
		% grid on;

		% subplot(5, 1, 5);
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_gps_true_heading_deg, 'DisplayName', 'GPS True Heading');
		% hold on;
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_lat_raw, 'DisplayName', 'Lat Raw');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_lon_raw, 'DisplayName', 'Lon Raw');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_alt_raw, 'DisplayName', 'Alt Raw');
		xlabel('Timestamp');
		ylabel('Sensor ExtIns Data');
		legend;
		grid on;

        if SAVE_AS_IMAGE
            % Save the figure as an image
            saveas(gcf, fullfile(output_folder, ['sensor_extins_300e_' current_time '.png']));
        end
    end

    if USE_EXTINS_2
        if PRINT_FRAME_DATA
			% Debug data
			fprintf('Timestamp: %s, ExtIns Gx Raw: %s, ExtIns Gy Raw: %s, ExtIns Gz Raw: %s, ExtIns Ax Raw: %s, ExtIns Ay Raw: %s, ExtIns Az Raw: %s, ExtIns Temp Raw: %s, ExtIns Fix Status: %s, ExtIns Flags: %s, ExtIns Num SV: %s, ExtIns Year: %s, ExtIns Month: %s, ExtIns Day: %s, ExtIns Hour: %s, ExtIns Min: %s, ExtIns Sec: %s, ExtIns Roll: %s, ExtIns Pitch: %s, ExtIns Yaw: %s, ExtIns Roll Rate: %s, ExtIns Pitch Rate: %s, ExtIns Yaw Rate: %s, ExtIns XAcc: %s, ExtIns YAcc: %s, ExtIns ZAcc: %s, ExtIns Lon: %s, ExtIns Lat: %s, ExtIns Alt: %s, ExtIns vel_n: %s, ExtIns vel_e: %s, ExtIns vel_d: %s, ExtIns GPS true heading: %s, ExtIns Lat Raw: %s, ExtIns Lon Raw: %s ExtIns Alt Raw: %s', ...
				num2str(data.timestamp_data.timestamp(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_Gx_raw(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_Gy_raw(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_Gz_raw(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_Ax_raw(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_Ay_raw(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_Az_raw(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_temp_raw(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_fix_status(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_flags(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_num_SV(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_year(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_month(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_day(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_hour(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_min(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_sec(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_roll(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_pitch(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_yaw(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_roll_rate(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_pitch_rate(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_yaw_rate(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_xAcc(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_yAcc(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_zAcc(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_lon(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_lat(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_alt(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_vel_n(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_vel_e(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_vel_d(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_gps_true_heading_deg(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_lat_raw(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_lon_raw(PRINT_FRAME_NUM)), ...
				num2str(data.sensor_extIns_2_data.extIns_alt_raw(PRINT_FRAME_NUM)));
		end

		% Plot sensor extIns fields
		figure('Name', 'Parsed Sensor ExtIns Data');
		subplot(5, 1, 1);
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_Gx_raw, 'DisplayName', 'Gx Raw');
		hold on;
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_Gy_raw, 'DisplayName', 'Gy Raw');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_Gz_raw, 'DisplayName', 'Gz Raw');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_Ax_raw, 'DisplayName', 'Ax Raw');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_Ay_raw, 'DisplayName', 'Ay Raw');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_Az_raw, 'DisplayName', 'Az Raw');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_temp_raw, 'DisplayName', 'Temp Raw');
		xlabel('Timestamp');
		ylabel('Sensor ExtIns Raw');
		legend;
		grid on;

		subplot(5, 1, 2);
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_fix_status, 'DisplayName', 'Fix Status');
		hold on;
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_flags, 'DisplayName', 'Flags');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_num_SV, 'DisplayName', 'Num SV');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_year, 'DisplayName', 'Year');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_month, 'DisplayName', 'Month');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_day, 'DisplayName', 'Day');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_hour, 'DisplayName', 'Hour');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_min, 'DisplayName', 'Min');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_sec, 'DisplayName', 'Sec');
		xlabel('Timestamp');
		ylabel('Sensor ExtIns Fix');
		legend;
		grid on;

		subplot(5, 1, 3);
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_roll, 'DisplayName', 'Roll');
		hold on;
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_pitch, 'DisplayName', 'Pitch');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_yaw, 'DisplayName', 'Yaw');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_roll_rate, 'DisplayName', 'Roll Rate');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_pitch_rate, 'DisplayName', 'Pitch Rate');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_yaw_rate, 'DisplayName', 'Yaw Rate');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_xAcc, 'DisplayName', 'XAcc');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_yAcc, 'DisplayName', 'YAcc');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_zAcc, 'DisplayName', 'ZAcc');
		xlabel('Timestamp');
		ylabel('Sensor ExtIns Attitude');
		legend;
		grid on;

		subplot(5, 1, 4);
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_lon, 'DisplayName', 'Longitude');
		hold on;
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_lat, 'DisplayName', 'Latitude');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_alt, 'DisplayName', 'Altitute');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_vel_n, 'DisplayName', 'Velocity North');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_vel_e, 'DisplayName', 'Velocity East');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_vel_d, 'DisplayName', 'Velocity Down');
		xlabel('Timestamp');
		ylabel('Sensor ExtIns Position');
		legend;
		grid on;

		subplot(5, 1, 5);
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_gps_true_heading_deg, 'DisplayName', 'GPS True Heading');
		hold on;
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_lat_raw, 'DisplayName', 'Lat Raw');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_lon_raw, 'DisplayName', 'Lon Raw');
		plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_alt_raw, 'DisplayName', 'Alt Raw');
		xlabel('Timestamp');
		ylabel('Sensor ExtIns HDT');
		legend;
		grid on;

        if SAVE_AS_IMAGE
            % Save the figure as an image
            saveas(gcf, fullfile(output_folder, ['sensor_extins_2_' current_time '.png']));
        end
    end

    if USE_ECU
        if PRINT_FRAME_DATA
            % Debug data
            fprintf('Timestamp: %s, ECU Seq: %s, ECU Engine Status: %s, ECU Run Time Sum: %s, ECU Run Time Current: %s, ECU Oil Consumption Current: %s, ECU Oil Consumption Moment: %s, ECU Throttle Feedback: %s, ECU Engine Speed: %s, ECU Cylinder Temp1: %s, ECU Cylinder Temp2: %s, ECU Cylinder Temp3: %s, ECU Cylinder Temp4: %s, ECU Exhaust Temp1: %s, ECU Exhaust Temp2: %s, ECU Exhaust Temp3: %s, ECU Exhaust Temp4: %s, ECU Oil Low Pressure SP: %s, ECU Oil Low Pressure: %s, ECU Oil Pump Speed: %s, ECU Oil Rail Pressure SP: %s, ECU Oil Rail Pressure: %s, ECU Throttle Angle Offset: %s, ECU Throttle Angle: %s, ECU Throttle Angle Offset2: %s, ECU Throttle Angle2: %s, ECU Voltage Sys: %s, ECU Duty Cycle Cool1: %s, ECU Duty Cycle Cool2: %s, ECU Duty Cycle Cool3: %s, ECU Duty Cycle Cool4: %s, ECU Adjust Coe1: %s, ECU Adjust Coe2: %s, ECU Adjust Coe3: %s, ECU Adjust Coe4: %s, ECU Intake Temp: %s, ECU Env Pressure: %s, ECU Oil Level: %s, ECU Fault Status1: %s, ECU Fault Status2: %s, ECU Fault Status3: %s, ECU Fault Status4: %s, ECU Fault Status5: %s, ECU Fault Status6: %s, ECU Fault Status7: %s, ECU Fault Status8: %s\n', ...
                num2str(data.timestamp_data.timestamp(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.seq(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.engine_status(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.total_runtime(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.run_time_current(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.oil_consume_current(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.oil_consumption_rate(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.throttle_feedback(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.engine_speed(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.cylinder_temp1(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.cylinder_temp2(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.cylinder_temp3(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.cylinder_temp4(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.exhaust_temp1(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.exhaust_temp2(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.exhaust_temp3(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.exhaust_temp4(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.oil_lowPress_sp(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.oil_lowPress(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.oilPump_speed(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.oil_railPress_sp(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.oil_railPress(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.thrAngle_offset(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.thrAngle(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.thrAngle_offset2(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.thrAngle2(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.voltage_sys(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.dutyCycle_cool1(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.dutyCycle_cool2(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.dutyCycle_cool3(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.dutyCycle_cool4(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.adjust_coe1(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.adjust_coe2(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.adjust_coe3(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.adjust_coe4(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.intake_temp(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.env_press(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.oil_level(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.fault_status1(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.fault_status2(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.fault_status3(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.fault_status4(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.fault_status5(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.fault_status6(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.fault_status7(PRINT_FRAME_NUM)), ...
                num2str(data.ecu_data.fault_status8(PRINT_FRAME_NUM)));
        end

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
        %% 
        %% 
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
        plot(data.timestamp_data.timestamp, data.ecu_data.oil_consume_current, 'DisplayName', 'Current Oil Consumption');
        hold on;
        plot(data.timestamp_data.timestamp, data.ecu_data.oil_consumption_rate, 'DisplayName', 'Oil Consumption Rate');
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
    end
end

% Save all fields to .mat files
if SAVE_AS_MAT
    combined_data = struct();
    for i = 1:size(field_groups, 1)
        field_name = field_groups{i, 1};
        field_data = mat_data.(field_name);
        field_data.name = field_name;
        field_data.log_version = log_version;
        field_data.index = data.timestamp_data.index;
        field_data.timestamp = data.timestamp_data.timestamp;
        combined_data.(field_name) = field_data;
    end
    save(fullfile(output_folder, ['mat_data_' current_time '.mat']), '-struct', 'combined_data');
    
    
    file_name_save_mat=strcat(filename,'.mat');
        save(file_name_save_mat);
end

% The following inertial module data comparison will display the following data:

% [x] Gx_raw, Gy_raw, and Gz_raw (ExtIns: ExtIns, ExtIns 1, ExtIns 2)
% [x] Ax_raw, Ay_raw, and Az_raw (ExtIns: ExtIns, ExtIns 1, ExtIns 2)
% [x] lon, lat, and alt (ExtIns: ExtIns, ExtIns 1, ExtIns 2)
% [x] vel_n, vel_e, and vel_d (ExtIns: ExtIns, ExtIns 1, ExtIns 2)
% [x] pitch, roll, and yaw angles (ExtIns: ExtIns, ExtIns 1, ExtIns 2)
% [x] pitch_rate, roll_rate, and yaw_rate (ExtIns: ExtIns, ExtIns 1, ExtIns 2)
% [x] xAcc, yAcc, and zAcc (ExtIns: ExtIns, ExtIns 1, ExtIns 2)


%%
if USE_INERTIAL_MODULE_COMPARISON
    % Create the figure for the raw sensor data
    figure('Name', 'ExtIns Comparison: Raw Sensor Data for Gyroscope and Accelerometer');

    % Subplot 1: Gyroscope raw data
    subplot(2, 1, 1);
    % Initialize the title string
    title_str = 'Gyroscope Raw Data for ExtIns 1';
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_Gx_raw, 'DisplayName', 'ExtIns 1 Gx Raw');
    hold on;
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_Gy_raw, 'DisplayName', 'ExtIns 1 Gy Raw');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_Gz_raw, 'DisplayName', 'ExtIns 1 Gz Raw');
    if USE_EXTINS_2
        plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_Gx_raw, 'DisplayName', 'ExtIns 2 Gx Raw');
        plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_Gy_raw, 'DisplayName', 'ExtIns 2 Gy Raw');
        plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_Gz_raw, 'DisplayName', 'ExtIns 2 Gz Raw');
        title_str = [title_str, ', ExtIns 2'];
    end
    legend;
    title(title_str);
    xlabel('Timestamp');
    ylabel('Gyroscope (deg/s)');
    grid on;

    % Subplot 2: Accelerometer data
    subplot(2, 1, 2);
    % Initialize the title string
    title_str = 'Accelerometer Raw Data for ExtIns 1';
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_Ax_raw, 'DisplayName', 'ExtIns 1 Ax Raw');
    hold on;
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_Ay_raw, 'DisplayName', 'ExtIns 1 Ay Raw');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_Az_raw, 'DisplayName', 'ExtIns 1 Az Raw');
    if USE_EXTINS_2
        plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_Ax_raw, 'DisplayName', 'ExtIns 2 Ax Raw');
        plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_Ay_raw, 'DisplayName', 'ExtIns 2 Ay Raw');
        plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_Az_raw, 'DisplayName', 'ExtIns 2 Az Raw');
        title_str = [title_str, ', ExtIns 2'];
    end
    legend;
    title(title_str);
    xlabel('Timestamp');
    ylabel('Acceleration (m/s^2)');
    grid on;

    if SAVE_AS_IMAGE
        % Save the figure as an image
        saveas(gcf, fullfile(output_folder, ['sensor_extins_comparison_raw_gyroscope_and_accelerometer_data_' current_time '.png']));
    end

    % Create the figure for the position and altitude data
    figure('Name', 'ExtIns Comparison: Longitude, Latitude and Altitude Sensor Data');

    % Subplot 1: Longitude and Latitude data
    subplot(2, 1, 1);
    % TODO:
    % Initialize the title string
    title_str = 'Longitude and Latitude Data for Inner Ins and External Ins';
    plot(data.timestamp_data.timestamp, data.vehicle_global_position_data.lon, 'DisplayName', 'Vehicle Longitude');
    hold on;
    plot(data.timestamp_data.timestamp, data.vehicle_global_position_data.lat, 'DisplayName', 'Vehicle Latitude');
    plot(data.timestamp_data.timestamp, data.vehicle_gps_position_data.gps_lon * 1e-7, 'DisplayName', 'GPS Longitude');
    plot(data.timestamp_data.timestamp, data.vehicle_gps_position_data.gps_lat * 1e-7, 'DisplayName', 'GPS Latitude');
    plot(data.timestamp_data.timestamp, data.global_position_estimate_data.ekf_lon, 'DisplayName', 'Global Position Estimate Longitude');
    plot(data.timestamp_data.timestamp, data.global_position_estimate_data.ekf_lat, 'DisplayName', 'Global Position Estimate Latitude');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_lon, 'DisplayName', 'ExtIns 1 Longitude');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_lat, 'DisplayName', 'ExtIns 1 Latitude');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_lon_raw, 'DisplayName', 'ExtIns 1 Longitude Raw');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_lat_raw, 'DisplayName', 'ExtIns 1 Latitude Raw');
    if USE_EXTINS_1
        plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_lon, 'DisplayName', 'ExtIns 2 Longitude');
        plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_lat, 'DisplayName', 'ExtIns 2 Latitude');
        title_str = [title_str, ', ExtIns 2'];
    end
    if USE_EXTINS_2
        plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_lon, 'DisplayName', 'ExtIns 3 Longitude');
        plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_lat, 'DisplayName', 'ExtIns 3 Latitude');
        title_str = [title_str, ', ExtIns 3'];
    end
    legend;
    title(title_str);
    xlabel('Timestamp');
    ylabel('Position');
    grid on;

    % Subplot 2: Altitude data
    subplot(2, 1, 2);
    % TODO:
    % Initialize the title string
    title_str = 'Altitude Data for ExtIns 1';

    plot(data.timestamp_data.timestamp, data.vehicle_global_position_data.alt, 'DisplayName', 'Vehicle Altitude');
    hold on;
    plot(data.timestamp_data.timestamp, data.vehicle_gps_position_data.gps_alt * 1e-3, 'DisplayName', 'GPS Altitude');
    plot(data.timestamp_data.timestamp, data.global_position_estimate_data.ekf_alt, 'DisplayName', 'Global Position Estimate Altitude');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_alt, 'DisplayName', 'ExtIns 1 Altitude');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_alt_raw, 'DisplayName', 'ExtIns 1 Altitude Raw');
    if USE_EXTINS_1
        plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_alt, 'DisplayName', 'ExtIns 2 Altitude');
        title_str = [title_str, ', ExtIns 2'];
    end
    if USE_EXTINS_2
        plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_alt, 'DisplayName', 'ExtIns 3 Altitude');
        title_str = [title_str, ', ExtIns 3'];
    end
    legend;
    title(title_str);
    xlabel('Timestamp');
    ylabel('Altitude');
    grid on;

    if SAVE_AS_IMAGE
        % Save the figure as an image
        saveas(gcf, fullfile(output_folder, ['sensor_extins_comparison_longitude_latitude_and_altitude_data_' current_time '.png']));
    end

    % Create the figure for the velocity data
    figure('Name', 'ExtIns Comparison: Velocity Sensor Data');

    % Initialize the title string
    title_str = 'Velocity Data for ExtIns 1';
    % Plot 1: Velocity data
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_vel_n, 'DisplayName', 'ExtIns 1 Velocity North');
    hold on;
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_vel_e, 'DisplayName', 'ExtIns 1 Velocity East');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_vel_d, 'DisplayName', 'ExtIns 1 Velocity Down');
    if USE_EXTINS_1
        plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_vel_n, 'DisplayName', 'ExtIns 2 Velocity North');
        plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_vel_e, 'DisplayName', 'ExtIns 2 Velocity East');
        plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_vel_d, 'DisplayName', 'ExtIns 2 Velocity Down');
        title_str = [title_str, ', ExtIns 2'];
    end
    if USE_EXTINS_2
        plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_vel_n, 'DisplayName', 'ExtIns 3 Velocity North');
        plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_vel_e, 'DisplayName', 'ExtIns 3 Velocity East');
        plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_vel_d, 'DisplayName', 'ExtIns 3 Velocity Down');
        title_str = [title_str, ', ExtIns 3'];
    end
    legend;
    title(title_str);
    xlabel('Timestamp');
    ylabel('Velocity');
    grid on;

    if SAVE_AS_IMAGE
        % Save the figure as an image
        saveas(gcf, fullfile(output_folder, ['sensor_extins_comparison_velocity_data_' current_time '.png']));
    end

    % Create the figure for the attitude degree data
    figure('Name', 'ExtIns Comparison: Attitude Degree Sensor Data and Attitude Rate Sensor Data');

    subplot(2, 1, 1);
    % Initialize the title string
    title_str = 'Attitude Data for ExtIns 1';
    % Plot 1: Attitude data
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_roll, 'DisplayName', 'ExtIns 1 Roll');
    hold on;
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_pitch, 'DisplayName', 'ExtIns 1 Pitch');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_yaw, 'DisplayName', 'ExtIns 1 Yaw');
    if USE_EXTINS_1
        plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_roll, 'DisplayName', 'ExtIns 2 Roll');
        plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_pitch, 'DisplayName', 'ExtIns 2 Pitch');
        plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_yaw, 'DisplayName', 'ExtIns 2 Yaw');
        title_str = [title_str, ', ExtIns 2'];
    end
    if USE_EXTINS_2
        plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_roll, 'DisplayName', 'ExtIns 3 Roll');
        plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_pitch, 'DisplayName', 'ExtIns 3 Pitch');
        plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_yaw, 'DisplayName', 'ExtIns 3 Yaw');
        title_str = [title_str, ', ExtIns 3'];
    end
    legend;
    title(title_str);
    xlabel('Timestamp');
    ylabel('Attitude Degrees');
    grid on;

    if SAVE_AS_IMAGE
        % Save the figure as an image
        saveas(gcf, fullfile(output_folder, ['sensor_extins_comparison_attitude_degree_data_' current_time '.png']));
    end

    subplot(2, 1, 2);
    % Initialize the title string
    title_str = 'Attitude Rate Data for ExtIns 1';
    % Plot 1: Attitude rate data
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_roll_rate, 'DisplayName', 'ExtIns 1 Roll Rate');
    hold on;
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_pitch_rate, 'DisplayName', 'ExtIns 1 Pitch Rate');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_yaw_rate, 'DisplayName', 'ExtIns 1 Yaw Rate');
    if USE_EXTINS_1
        plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_roll_rate, 'DisplayName', 'ExtIns 2 Roll Rate');
        plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_pitch_rate, 'DisplayName', 'ExtIns 2 Pitch Rate');
        plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_yaw_rate, 'DisplayName', 'ExtIns 2 Yaw Rate');
        title_str = [title_str, ', ExtIns 2'];
    end
    if USE_EXTINS_2
        plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_roll_rate, 'DisplayName', 'ExtIns 3 Roll Rate');
        plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_pitch_rate, 'DisplayName', 'ExtIns 3 Pitch Rate');
        plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_yaw_rate, 'DisplayName', 'ExtIns 3 Yaw Rate');
        title_str = [title_str, ', ExtIns 3'];
    end
    legend;
    title(title_str);
    xlabel('Timestamp');
    ylabel('Attitude Rate');
    grid on;

    if SAVE_AS_IMAGE
        % Save the figure as an image
        saveas(gcf, fullfile(output_folder, ['sensor_extins_comparison_attitude_rate_data_' current_time '.png']));
    end

    % Create the figure for the acceleration data
    figure('Name', 'ExtIns Comparison: Acceleration Sensor Data');

    % Initialize the title string
    title_str = 'Acceleration Data for ExtIns 1';
    % Plot 1: Acceleration data
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_xAcc, 'DisplayName', 'ExtIns 1 xAcc');
    hold on;
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_yAcc, 'DisplayName', 'ExtIns 1 yAcc');
    plot(data.timestamp_data.timestamp, data.sensor_extIns_data.extIns_zAcc, 'DisplayName', 'ExtIns 1 zAcc');
    if USE_EXTINS_1
        plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_xAcc, 'DisplayName', 'ExtIns 2 xAcc');
        plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_yAcc, 'DisplayName', 'ExtIns 2 yAcc');
        plot(data.timestamp_data.timestamp, data.sensor_extIns_1_data.extIns_zAcc, 'DisplayName', 'ExtIns 2 zAcc');
        title_str = [title_str, ', ExtIns 2'];
    end
    if USE_EXTINS_2
        plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_xAcc, 'DisplayName', 'ExtIns 3 xAcc');
        plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_yAcc, 'DisplayName', 'ExtIns 3 yAcc');
        plot(data.timestamp_data.timestamp, data.sensor_extIns_2_data.extIns_zAcc, 'DisplayName', 'ExtIns 3 zAcc');
        title_str = [title_str, ', ExtIns 3'];
    end
    legend;
    title(title_str);
    xlabel('Timestamp');
    ylabel('Acceleration');
    grid on;

    if SAVE_AS_IMAGE
        % Save the figure as an image
        saveas(gcf, fullfile(output_folder, ['sensor_extins_comparison_acceleration_data_' current_time '.png']));
    end

    if USE_DATA_ANALYSIS
        % Calculate and print indicators for Gyroscope data
        fprintf('Gyroscope Data Indicators:\n');
        fprintf('ExtIns 1 Gyroscope Data:\n');
        fprintf('Mean: %f\n', mean([data.sensor_extIns_data.extIns_Gx_raw, data.sensor_extIns_data.extIns_Gy_raw, data.sensor_extIns_data.extIns_Gz_raw], 'all'));
        fprintf('Standard Deviation: %f\n', std([data.sensor_extIns_data.extIns_Gx_raw, data.sensor_extIns_data.extIns_Gy_raw, data.sensor_extIns_data.extIns_Gz_raw], 0, 'all'));
        fprintf('Maximum: %f\n', max([data.sensor_extIns_data.extIns_Gx_raw, data.sensor_extIns_data.extIns_Gy_raw, data.sensor_extIns_data.extIns_Gz_raw], [], 'all'));
        fprintf('Minimum: %f\n', min([data.sensor_extIns_data.extIns_Gx_raw, data.sensor_extIns_data.extIns_Gy_raw, data.sensor_extIns_data.extIns_Gz_raw], [], 'all'));
        if USE_EXTINS_1
            fprintf('ExtIns 2 Gyroscope Data:\n');
            fprintf('Mean: %f\n', mean([data.sensor_extIns_1_data.extIns_Gx_raw, data.sensor_extIns_1_data.extIns_Gy_raw, data.sensor_extIns_1_data.extIns_Gz_raw], 'all'));
            fprintf('Standard Deviation: %f\n', std([data.sensor_extIns_1_data.extIns_Gx_raw, data.sensor_extIns_1_data.extIns_Gy_raw, data.sensor_extIns_1_data.extIns_Gz_raw], 0, 'all'));
            fprintf('Maximum: %f\n', max([data.sensor_extIns_1_data.extIns_Gx_raw, data.sensor_extIns_1_data.extIns_Gy_raw, data.sensor_extIns_1_data.extIns_Gz_raw], [], 'all'));
            fprintf('Minimum: %f\n', min([data.sensor_extIns_1_data.extIns_Gx_raw, data.sensor_extIns_1_data.extIns_Gy_raw, data.sensor_extIns_1_data.extIns_Gz_raw], [], 'all'));
        end

        % Calculate and print indicators for Accelerometer data
        fprintf('Accelerometer Data Indicators:\n');
        % SBG Accelerometer Data
        fprintf('ExtIns 1 Accelerometer Data:\n');
        fprintf('Mean: %f\n', mean([data.sensor_extIns_data.extIns_Ax_raw, data.sensor_extIns_data.extIns_Ay_raw, data.sensor_extIns_data.extIns_Az_raw], 'all'));
        fprintf('Standard Deviation: %f\n', std([data.sensor_extIns_data.extIns_Ax_raw, data.sensor_extIns_data.extIns_Ay_raw, data.sensor_extIns_data.extIns_Az_raw], 0, 'all'));
        fprintf('Maximum: %f\n', max([data.sensor_extIns_data.extIns_Ax_raw, data.sensor_extIns_data.extIns_Ay_raw, data.sensor_extIns_data.extIns_Az_raw], [], 'all'));
        fprintf('Minimum: %f\n', min([data.sensor_extIns_data.extIns_Ax_raw, data.sensor_extIns_data.extIns_Ay_raw, data.sensor_extIns_data.extIns_Az_raw], [], 'all'));
        if USE_EXTINS_1
            fprintf('ExtIns 2 Accelerometer Data:\n');
            fprintf('Mean: %f\n', mean([data.sensor_extIns_1_data.extIns_Ax_raw, data.sensor_extIns_1_data.extIns_Ay_raw, data.sensor_extIns_1_data.extIns_Az_raw], 'all'));
            fprintf('Standard Deviation: %f\n', std([data.sensor_extIns_1_data.extIns_Ax_raw, data.sensor_extIns_1_data.extIns_Ay_raw, data.sensor_extIns_1_data.extIns_Az_raw], 0, 'all'));
            fprintf('Maximum: %f\n', max([data.sensor_extIns_1_data.extIns_Ax_raw, data.sensor_extIns_1_data.extIns_Ay_raw, data.sensor_extIns_1_data.extIns_Az_raw], [], 'all'));
            fprintf('Minimum: %f\n', min([data.sensor_extIns_1_data.extIns_Ax_raw, data.sensor_extIns_1_data.extIns_Ay_raw, data.sensor_extIns_1_data.extIns_Az_raw], [], 'all'));
        end

        % Calculate and print indicators for Longitude and Latitude data
        fprintf('Longitude and Latitude Data Indicators:\n');
        % SBG Longitude and Latitude Data
        fprintf('ExtIns 1 Longitude and Latitude Data:\n');
        fprintf('Mean Longitude: %f\n', mean(data.sensor_extIns_data.extIns_lon));
        fprintf('Mean Latitude: %f\n', mean(data.sensor_extIns_data.extIns_lat));
        fprintf('Standard Deviation Longitude: %f\n', std(data.sensor_extIns_data.extIns_lon));
        fprintf('Standard Deviation Latitude: %f\n', std(data.sensor_extIns_data.extIns_lat));
        fprintf('Maximum Longitude: %f\n', max(data.sensor_extIns_data.extIns_lon));
        fprintf('Maximum Latitude: %f\n', max(data.sensor_extIns_data.extIns_lat));
        fprintf('Minimum Longitude: %f\n', min(data.sensor_extIns_data.extIns_lon));
        fprintf('Minimum Latitude: %f\n', min(data.sensor_extIns_data.extIns_lat));
        % ExtIns 1 Longitude and Latitude Data
        if USE_EXTINS_1
            fprintf('ExtIns 2 Longitude and Latitude Data:\n');
            fprintf('Mean Longitude: %f\n', mean(data.sensor_extIns_1_data.extIns_lon));
            fprintf('Mean Latitude: %f\n', mean(data.sensor_extIns_1_data.extIns_lat));
            fprintf('Standard Deviation Longitude: %f\n', std(data.sensor_extIns_1_data.extIns_lon));
            fprintf('Standard Deviation Latitude: %f\n', std(data.sensor_extIns_1_data.extIns_lat));
            fprintf('Maximum Longitude: %f\n', max(data.sensor_extIns_1_data.extIns_lon));
            fprintf('Maximum Latitude: %f\n', max(data.sensor_extIns_1_data.extIns_lat));
            fprintf('Minimum Longitude: %f\n', min(data.sensor_extIns_1_data.extIns_lon));
            fprintf('Minimum Latitude: %f\n', min(data.sensor_extIns_1_data.extIns_lat));
        end
        % ExtIns 2 Longitude and Latitude Data
        if USE_EXTINS_2
            fprintf('ExtIns 3 Longitude and Latitude Data:\n');
            fprintf('Mean Longitude: %f\n', mean(data.sensor_extIns_2_data.extIns_lon));
            fprintf('Mean Latitude: %f\n', mean(data.sensor_extIns_2_data.extIns_lat));
            fprintf('Standard Deviation Longitude: %f\n', std(data.sensor_extIns_2_data.extIns_lon));
            fprintf('Standard Deviation Latitude: %f\n', std(data.sensor_extIns_2_data.extIns_lat));
            fprintf('Maximum Longitude: %f\n', max(data.sensor_extIns_2_data.extIns_lon));
            fprintf('Maximum Latitude: %f\n', max(data.sensor_extIns_2_data.extIns_lat));
            fprintf('Minimum Longitude: %f\n', min(data.sensor_extIns_2_data.extIns_lon));
            fprintf('Minimum Latitude: %f\n', min(data.sensor_extIns_2_data.extIns_lat));
        end

        % Calculate and print indicators for Altitude data
        fprintf('Altitude Data Indicators:\n');
        % ExtIns Altitude Data
        fprintf('ExtIns 1 Altitude Data:\n');
        fprintf('Mean: %f\n', mean(data.sensor_extIns_data.extIns_alt));
        fprintf('Standard Deviation: %f\n', std(data.sensor_extIns_data.extIns_alt));
        fprintf('Maximum: %f\n', max(data.sensor_extIns_data.extIns_alt));
        fprintf('Minimum: %f\n', min(data.sensor_extIns_data.extIns_alt));
        % ExtIns 1 Altitude Data
        if USE_EXTINS_1
            fprintf('ExtIns 2 Altitude Data:\n');
            fprintf('Mean: %f\n', mean(data.sensor_extIns_1_data.extIns_alt));
            fprintf('Standard Deviation: %f\n', std(data.sensor_extIns_1_data.extIns_alt));
            fprintf('Maximum: %f\n', max(data.sensor_extIns_1_data.extIns_alt));
            fprintf('Minimum: %f\n', min(data.sensor_extIns_1_data.extIns_alt));
        end
        % ExtIns 2 Altitude Data
        if USE_EXTINS_2
            fprintf('ExtIns 3 Altitude Data:\n');
            fprintf('Mean: %f\n', mean(data.sensor_extIns_2_data.extIns_alt));
            fprintf('Standard Deviation: %f\n', std(data.sensor_extIns_2_data.extIns_alt));
            fprintf('Maximum: %f\n', max(data.sensor_extIns_2_data.extIns_alt));
            fprintf('Minimum: %f\n', min(data.sensor_extIns_2_data.extIns_alt));
        end

        % Calculate and print indicators for Velocity data
        fprintf('Velocity Data Indicators:\n');
        % ExtIns Velocity Data
        fprintf('ExtIns 1 Velocity Data:\n');
        fprintf('Mean: %f\n', mean([data.sensor_extIns_data.extIns_vel_n, data.sensor_extIns_data.extIns_vel_e, data.sensor_extIns_data.extIns_vel_d], 'all'));
        fprintf('Standard Deviation: %f\n', std([data.sensor_extIns_data.extIns_vel_n, data.sensor_extIns_data.extIns_vel_e, data.sensor_extIns_data.extIns_vel_d], 0, 'all'));
        fprintf('Maximum: %f\n', max([data.sensor_extIns_data.extIns_vel_n, data.sensor_extIns_data.extIns_vel_e, data.sensor_extIns_data.extIns_vel_d], [], 'all'));
        fprintf('Minimum: %f\n', min([data.sensor_extIns_data.extIns_vel_n, data.sensor_extIns_data.extIns_vel_e, data.sensor_extIns_data.extIns_vel_d], [], 'all'));
        % ExtIns 1 Velocity Data
        if USE_EXTINS_1
            fprintf('ExtIns 2 Velocity Data:\n');
            fprintf('Mean: %f\n', mean([data.sensor_extIns_1_data.extIns_vel_n, data.sensor_extIns_1_data.extIns_vel_e, data.sensor_extIns_1_data.extIns_vel_d], 'all'));
            fprintf('Standard Deviation: %f\n', std([data.sensor_extIns_1_data.extIns_vel_n, data.sensor_extIns_1_data.extIns_vel_e, data.sensor_extIns_1_data.extIns_vel_d], 0, 'all'));
            fprintf('Maximum: %f\n', max([data.sensor_extIns_1_data.extIns_vel_n, data.sensor_extIns_1_data.extIns_vel_e, data.sensor_extIns_1_data.extIns_vel_d], [], 'all'));
            fprintf('Minimum: %f\n', min([data.sensor_extIns_1_data.extIns_vel_n, data.sensor_extIns_1_data.extIns_vel_e, data.sensor_extIns_1_data.extIns_vel_d], [], 'all'));
        end
        % ExtIns 2 Velocity Data
        if USE_EXTINS_2
            fprintf('ExtIns 3 Velocity Data:\n');
            fprintf('Mean: %f\n', mean([data.sensor_extIns_2_data.extIns_vel_n, data.sensor_extIns_2_data.extIns_vel_e, data.sensor_extIns_2_data.extIns_vel_d], 'all'));
            fprintf('Standard Deviation: %f\n', std([data.sensor_extIns_2_data.extIns_vel_n, data.sensor_extIns_2_data.extIns_vel_e, data.sensor_extIns_2_data.extIns_vel_d], 0, 'all'));
            fprintf('Maximum: %f\n', max([data.sensor_extIns_2_data.extIns_vel_n, data.sensor_extIns_2_data.extIns_vel_e, data.sensor_extIns_2_data.extIns_vel_d], [], 'all'));
            fprintf('Minimum: %f\n', min([data.sensor_extIns_2_data.extIns_vel_n, data.sensor_extIns_2_data.extIns_vel_e, data.sensor_extIns_2_data.extIns_vel_d], [], 'all'));
        end

        % Calculate and print indicators for Attitude data
        fprintf('Attitude Data Indicators:\n');
        % SBG Attitude Data
        fprintf('ExtIns 1 Attitude Data:\n');
        fprintf('Mean: %f\n', mean([data.sensor_extIns_data.extIns_roll, data.sensor_extIns_data.extIns_pitch, data.sensor_extIns_data.extIns_yaw], 'all'));
        fprintf('Standard Deviation: %f\n', std([data.sensor_extIns_data.extIns_roll, data.sensor_extIns_data.extIns_pitch, data.sensor_extIns_data.extIns_yaw], 0, 'all'));
        fprintf('Maximum: %f\n', max([data.sensor_extIns_data.extIns_roll, data.sensor_extIns_data.extIns_pitch, data.sensor_extIns_data.extIns_yaw], [], 'all'));
        fprintf('Minimum: %f\n', min([data.sensor_extIns_data.extIns_roll, data.sensor_extIns_data.extIns_pitch, data.sensor_extIns_data.extIns_yaw], [], 'all'));
        % 300E Attitude Data
        if USE_EXTINS_1
            fprintf('ExtIns 2 Attitude Data:\n');
            fprintf('Mean: %f\n', mean([data.sensor_extIns_1_data.extIns_roll, data.sensor_extIns_1_data.extIns_pitch, data.sensor_extIns_1_data.extIns_yaw], 'all'));
            fprintf('Standard Deviation: %f\n', std([data.sensor_extIns_1_data.extIns_roll, data.sensor_extIns_1_data.extIns_pitch, data.sensor_extIns_1_data.extIns_yaw], 0, 'all'));
            fprintf('Maximum: %f\n', max([data.sensor_extIns_1_data.extIns_roll, data.sensor_extIns_1_data.extIns_pitch, data.sensor_extIns_1_data.extIns_yaw], [], 'all'));
            fprintf('Minimum: %f\n', min([data.sensor_extIns_1_data.extIns_roll, data.sensor_extIns_1_data.extIns_pitch, data.sensor_extIns_1_data.extIns_yaw], [], 'all'));
        end

        % Calculate and print indicators for Longitude and Latitude data
        fprintf('Longitude and Latitude Data Indicators:\n');
        % SBG Longitude and Latitude Data
        fprintf('ExtIns 1 Longitude and Latitude Data:\n');
        fprintf('Mean Longitude: %f\n', mean(data.sensor_extIns_data.extIns_lon));
        fprintf('Mean Latitude: %f\n', mean(data.sensor_extIns_data.extIns_lat));
        fprintf('Standard Deviation Longitude: %f\n', std(data.sensor_extIns_data.extIns_lon));
        fprintf('Standard Deviation Latitude: %f\n', std(data.sensor_extIns_data.extIns_lat));
        fprintf('Maximum Longitude: %f\n', max(data.sensor_extIns_data.extIns_lon));
        fprintf('Maximum Latitude: %f\n', max(data.sensor_extIns_data.extIns_lat));
        fprintf('Minimum Longitude: %f\n', min(data.sensor_extIns_data.extIns_lon));
        fprintf('Minimum Latitude: %f\n', min(data.sensor_extIns_data.extIns_lat));
        % 300E Longitude and Latitude Data
        if USE_EXTINS_1
            fprintf('ExtIns 2 Longitude and Latitude Data:\n');
            fprintf('Mean Longitude: %f\n', mean(data.sensor_extIns_1_data.extIns_lon));
            fprintf('Mean Latitude: %f\n', mean(data.sensor_extIns_1_data.extIns_lat));
            fprintf('Standard Deviation Longitude: %f\n', std(data.sensor_extIns_1_data.extIns_lon));
            fprintf('Standard Deviation Latitude: %f\n', std(data.sensor_extIns_1_data.extIns_lat));
            fprintf('Maximum Longitude: %f\n', max(data.sensor_extIns_1_data.extIns_lon));
            fprintf('Maximum Latitude: %f\n', max(data.sensor_extIns_1_data.extIns_lat));
            fprintf('Minimum Longitude: %f\n', min(data.sensor_extIns_1_data.extIns_lon));
            fprintf('Minimum Latitude: %f\n', min(data.sensor_extIns_1_data.extIns_lat));
        end
        % ExtIns 2 Longitude and Latitude Data
        if USE_EXTINS_2
            fprintf('ExtIns 3 Longitude and Latitude Data:\n');
            fprintf('Mean Longitude: %f\n', mean(data.sensor_extIns_2_data.extIns_lon));
            fprintf('Mean Latitude: %f\n', mean(data.sensor_extIns_2_data.extIns_lat));
            fprintf('Standard Deviation Longitude: %f\n', std(data.sensor_extIns_2_data.extIns_lon));
            fprintf('Standard Deviation Latitude: %f\n', std(data.sensor_extIns_2_data.extIns_lat));
            fprintf('Maximum Longitude: %f\n', max(data.sensor_extIns_2_data.extIns_lon));
            fprintf('Maximum Latitude: %f\n', max(data.sensor_extIns_2_data.extIns_lat));
            fprintf('Minimum Longitude: %f\n', min(data.sensor_extIns_2_data.extIns_lon));
            fprintf('Minimum Latitude: %f\n', min(data.sensor_extIns_2_data.extIns_lat));
        end

        % Calculate and print indicators for Altitude data
        fprintf('Altitude Data Indicators:\n');
        % ExtIns Altitude Data
        fprintf('ExtIns 1 Altitude Data:\n');
        fprintf('Mean: %f\n', mean(data.sensor_extIns_data.extIns_alt));
        fprintf('Standard Deviation: %f\n', std(data.sensor_extIns_data.extIns_alt));
        fprintf('Maximum: %f\n', max(data.sensor_extIns_data.extIns_alt));
        fprintf('Minimum: %f\n', min(data.sensor_extIns_data.extIns_alt));
        % ExtIns 1 Altitude Data
        if USE_EXTINS_1
            fprintf('ExtIns 2 Altitude Data:\n');
            fprintf('Mean: %f\n', mean(data.sensor_extIns_1_data.extIns_alt));
            fprintf('Standard Deviation: %f\n', std(data.sensor_extIns_1_data.extIns_alt));
            fprintf('Maximum: %f\n', max(data.sensor_extIns_1_data.extIns_alt));
            fprintf('Minimum: %f\n', min(data.sensor_extIns_1_data.extIns_alt));
        end
        % ExtIns 2 Altitude Data
        if USE_EXTINS_2
            fprintf('ExtIns 3 Altitude Data:\n');
            fprintf('Mean: %f\n', mean(data.sensor_extIns_2_data.extIns_alt));
            fprintf('Standard Deviation: %f\n', std(data.sensor_extIns_2_data.extIns_alt));
            fprintf('Maximum: %f\n', max(data.sensor_extIns_2_data.extIns_alt));
            fprintf('Minimum: %f\n', min(data.sensor_extIns_2_data.extIns_alt));
        end

        % Calculate and print indicators for Attitude Rate data
        fprintf('Attitude Rate Data Indicators:\n');
        fprintf('ExtIns 1 Attitude Rate Data:\n');
        fprintf('Mean: %f\n', mean([data.sensor_extIns_data.extIns_roll_rate, data.sensor_extIns_data.extIns_pitch_rate, data.sensor_extIns_data.extIns_yaw_rate], 'all'));
        fprintf('Standard Deviation: %f\n', std([data.sensor_extIns_data.extIns_roll_rate, data.sensor_extIns_data.extIns_pitch_rate, data.sensor_extIns_data.extIns_yaw_rate], 0, 'all'));
        fprintf('Maximum: %f\n', max([data.sensor_extIns_data.extIns_roll_rate, data.sensor_extIns_data.extIns_pitch_rate, data.sensor_extIns_data.extIns_yaw_rate], [], 'all'));
        fprintf('Minimum: %f\n', min([data.sensor_extIns_data.extIns_roll_rate, data.sensor_extIns_data.extIns_pitch_rate, data.sensor_extIns_data.extIns_yaw_rate], [], 'all'));
        if USE_EXTINS_1
            fprintf('ExtIns 2 Attitude Rate Data:\n');
            fprintf('Mean: %f\n', mean([data.sensor_extIns_1_data.extIns_roll_rate, data.sensor_extIns_1_data.extIns_pitch_rate, data.sensor_extIns_1_data.extIns_yaw_rate], 'all'));
            fprintf('Standard Deviation: %f\n', std([data.sensor_extIns_1_data.extIns_roll_rate, data.sensor_extIns_1_data.extIns_pitch_rate, data.sensor_extIns_1_data.extIns_yaw_rate], 0, 'all'));
            fprintf('Maximum: %f\n', max([data.sensor_extIns_1_data.extIns_roll_rate, data.sensor_extIns_1_data.extIns_pitch_rate, data.sensor_extIns_1_data.extIns_yaw_rate], [], 'all'));
            fprintf('Minimum: %f\n', min([data.sensor_extIns_1_data.extIns_roll_rate, data.sensor_extIns_1_data.extIns_pitch_rate, data.sensor_extIns_1_data.extIns_yaw_rate], [], 'all'));
        end
        if USE_EXTINS_2
            fprintf('ExtIns 3 Attitude Rate Data:\n');
            fprintf('Mean: %f\n', mean([data.sensor_extIns_2_data.extIns_roll_rate, data.sensor_extIns_2_data.extIns_pitch_rate, data.sensor_extIns_2_data.extIns_yaw_rate], 'all'));
            fprintf('Standard Deviation: %f\n', std([data.sensor_extIns_2_data.extIns_roll_rate, data.sensor_extIns_2_data.extIns_pitch_rate, data.sensor_extIns_2_data.extIns_yaw_rate], 0, 'all'));
            fprintf('Maximum: %f\n', max([data.sensor_extIns_2_data.extIns_roll_rate, data.sensor_extIns_2_data.extIns_pitch_rate, data.sensor_extIns_2_data.extIns_yaw_rate], [], 'all'));
            fprintf('Minimum: %f\n', min([data.sensor_extIns_2_data.extIns_roll_rate, data.sensor_extIns_2_data.extIns_pitch_rate, data.sensor_extIns_2_data.extIns_yaw_rate], [], 'all'));
        end

        % Calculate and print indicators for Accelerometer data
        fprintf('Accelerometer Data Indicators:\n');
        fprintf('ExtIns 1 Accelerometer Data:\n');
        fprintf('Mean: %f\n', mean([data.sensor_extIns_data.extIns_xAcc, data.sensor_extIns_data.extIns_yAcc, data.sensor_extIns_data.extIns_zAcc], 'all'));
        fprintf('Standard Deviation: %f\n', std([data.sensor_extIns_data.extIns_xAcc, data.sensor_extIns_data.extIns_yAcc, data.sensor_extIns_data.extIns_zAcc], 0, 'all'));
        fprintf('Maximum: %f\n', max([data.sensor_extIns_data.extIns_xAcc, data.sensor_extIns_data.extIns_yAcc, data.sensor_extIns_data.extIns_zAcc], [], 'all'));
        fprintf('Minimum: %f\n', min([data.sensor_extIns_data.extIns_xAcc, data.sensor_extIns_data.extIns_yAcc, data.sensor_extIns_data.extIns_zAcc], [], 'all'));
        if USE_EXTINS_1
            fprintf('ExtIns 2 Accelerometer Data:\n');
            fprintf('Mean: %f\n', mean([data.sensor_extIns_1_data.extIns_xAcc, data.sensor_extIns_1_data.extIns_yAcc, data.sensor_extIns_1_data.extIns_zAcc], 'all'));
            fprintf('Standard Deviation: %f\n', std([data.sensor_extIns_1_data.extIns_xAcc, data.sensor_extIns_1_data.extIns_yAcc, data.sensor_extIns_1_data.extIns_zAcc], 0, 'all'));
            fprintf('Maximum: %f\n', max([data.sensor_extIns_1_data.extIns_xAcc, data.sensor_extIns_1_data.extIns_yAcc, data.sensor_extIns_1_data.extIns_zAcc], [], 'all'));
            fprintf('Minimum: %f\n', min([data.sensor_extIns_1_data.extIns_xAcc, data.sensor_extIns_1_data.extIns_yAcc, data.sensor_extIns_1_data.extIns_zAcc], [], 'all'));
        end
        if USE_EXTINS_2
            fprintf('ExtIns 3 Accelerometer Data:\n');
            fprintf('Mean: %f\n', mean([data.sensor_extIns_2_data.extIns_xAcc, data.sensor_extIns_2_data.extIns_yAcc, data.sensor_extIns_2_data.extIns_zAcc], 'all'));
            fprintf('Standard Deviation: %f\n', std([data.sensor_extIns_2_data.extIns_xAcc, data.sensor_extIns_2_data.extIns_yAcc, data.sensor_extIns_2_data.extIns_zAcc], 0, 'all'));
            fprintf('Maximum: %f\n', max([data.sensor_extIns_2_data.extIns_xAcc, data.sensor_extIns_2_data.extIns_yAcc, data.sensor_extIns_2_data.extIns_zAcc], [], 'all'));
            fprintf('Minimum: %f\n', min([data.sensor_extIns_2_data.extIns_xAcc, data.sensor_extIns_2_data.extIns_yAcc, data.sensor_extIns_2_data.extIns_zAcc], [], 'all'));
        end

        if SAVE_DATA_ANALYSIS_TO_EXCEL
            % Initialize cell arrays to store the data
            headers = {'IMU', 'Indicator', 'Value'};
            extIns_data_to_save = {};
            if USE_EXTINS_1
                extIns_1_data_to_save = {};
            end
            if USE_EXTINS_2
                extIns_2_data_to_save = {};
            end
        
            % Calculate and print indicators for Gyroscope data
            fprintf('Gyroscope Data Indicators:\n');
            fprintf('ExtIns 1 Gyroscope Data:\n');
            extIns_data_to_save = [extIns_data_to_save; {'ExtIns 1', 'Gyroscope Mean', mean([data.sensor_extIns_data.extIns_Gx_raw, data.sensor_extIns_data.extIns_Gy_raw, data.sensor_extIns_data.extIns_Gz_raw], 'all')}];
            extIns_data_to_save = [extIns_data_to_save; {'ExtIns 1', 'Gyroscope Std Dev', std([data.sensor_extIns_data.extIns_Gx_raw, data.sensor_extIns_data.extIns_Gy_raw, data.sensor_extIns_data.extIns_Gz_raw], 0, 'all')}];
            extIns_data_to_save = [extIns_data_to_save; {'ExtIns 1', 'Gyroscope Max', max([data.sensor_extIns_data.extIns_Gx_raw, data.sensor_extIns_data.extIns_Gy_raw, data.sensor_extIns_data.extIns_Gz_raw], [], 'all')}];
            extIns_data_to_save = [extIns_data_to_save; {'ExtIns 1', 'Gyroscope Min', min([data.sensor_extIns_data.extIns_Gx_raw, data.sensor_extIns_data.extIns_Gy_raw, data.sensor_extIns_data.extIns_Gz_raw], [], 'all')}];
            if USE_EXTINS_1
                fprintf('ExtIns 2 Gyroscope Data:\n');
                extIns_1_data_to_save = [extIns_1_data_to_save; {'ExtIns 2', 'Gyroscope Mean', mean([data.sensor_extIns_1_data.extIns_Gx_raw, data.sensor_extIns_1_data.extIns_Gy_raw, data.sensor_extIns_1_data.extIns_Gz_raw], 'all')}];
                extIns_1_data_to_save = [extIns_1_data_to_save; {'ExtIns 2', 'Gyroscope Std Dev', std([data.sensor_extIns_1_data.extIns_Gx_raw, data.sensor_extIns_1_data.extIns_Gy_raw, data.sensor_extIns_1_data.extIns_Gz_raw], 0, 'all')}];
                extIns_1_data_to_save = [extIns_1_data_to_save; {'ExtIns 2', 'Gyroscope Max', max([data.sensor_extIns_1_data.extIns_Gx_raw, data.sensor_extIns_1_data.extIns_Gy_raw, data.sensor_extIns_1_data.extIns_Gz_raw], [], 'all')}];
                extIns_1_data_to_save = [extIns_1_data_to_save; {'ExtIns 2', 'Gyroscope Min', min([data.sensor_extIns_1_data.extIns_Gx_raw, data.sensor_extIns_1_data.extIns_Gy_raw, data.sensor_extIns_1_data.extIns_Gz_raw], [], 'all')}];
            end
        
            % Calculate and print indicators for Accelerometer data
            fprintf('Accelerometer Data Indicators:\n');
            fprintf('ExtIns 1 Accelerometer Data:\n');
            extIns_data_to_save = [extIns_data_to_save; {'ExtIns 1', 'Accelerometer Mean', mean([data.sensor_extIns_data.extIns_Ax_raw, data.sensor_extIns_data.extIns_Ay_raw, data.sensor_extIns_data.extIns_Az_raw], 'all')}];
            extIns_data_to_save = [extIns_data_to_save; {'ExtIns 1', 'Accelerometer Std Dev', std([data.sensor_extIns_data.extIns_Ax_raw, data.sensor_extIns_data.extIns_Ay_raw, data.sensor_extIns_data.extIns_Az_raw], 0, 'all')}];
            extIns_data_to_save = [extIns_data_to_save; {'ExtIns 1', 'Accelerometer Max', max([data.sensor_extIns_data.extIns_Ax_raw, data.sensor_extIns_data.extIns_Ay_raw, data.sensor_extIns_data.extIns_Az_raw], [], 'all')}];
            extIns_data_to_save = [extIns_data_to_save; {'ExtIns 1', 'Accelerometer Min', min([data.sensor_extIns_data.extIns_Ax_raw, data.sensor_extIns_data.extIns_Ay_raw, data.sensor_extIns_data.extIns_Az_raw], [], 'all')}];
            if USE_EXTINS_1
                fprintf('ExtIns 2 Accelerometer Data:\n');
                extIns_1_data_to_save = [extIns_1_data_to_save; {'ExtIns 2', 'Accelerometer Mean', mean([data.sensor_extIns_1_data.extIns_Ax_raw, data.sensor_extIns_1_data.extIns_Ay_raw, data.sensor_extIns_1_data.extIns_Az_raw], 'all')}];
                extIns_1_data_to_save = [extIns_1_data_to_save; {'ExtIns 2', 'Accelerometer Std Dev', std([data.sensor_extIns_1_data.extIns_Ax_raw, data.sensor_extIns_1_data.extIns_Ay_raw, data.sensor_extIns_1_data.extIns_Az_raw], 0, 'all')}];
                extIns_1_data_to_save = [extIns_1_data_to_save; {'ExtIns 2', 'Accelerometer Max', max([data.sensor_extIns_1_data.extIns_Ax_raw, data.sensor_extIns_1_data.extIns_Ay_raw, data.sensor_extIns_1_data.extIns_Az_raw], [], 'all')}];
                extIns_1_data_to_save = [extIns_1_data_to_save; {'ExtIns 2', 'Accelerometer Min', min([data.sensor_extIns_1_data.extIns_Ax_raw, data.sensor_extIns_1_data.extIns_Ay_raw, data.sensor_extIns_1_data.extIns_Az_raw], [], 'all')}];
            end
        
            % Calculate and print indicators for Longitude and Latitude data
            fprintf('Longitude and Latitude Data Indicators:\n');
            fprintf('ExtIns 1 Longitude and Latitude Data:\n');
            extIns_data_to_save = [extIns_data_to_save; {'ExtIns 1', 'Longitude Mean', mean(data.sensor_extIns_data.extIns_lon)}];
            extIns_data_to_save = [extIns_data_to_save; {'ExtIns 1', 'Latitude Mean', mean(data.sensor_extIns_data.extIns_lat)}];
            extIns_data_to_save = [extIns_data_to_save; {'ExtIns 1', 'Longitude Std Dev', std(data.sensor_extIns_data.extIns_lon)}];
            extIns_data_to_save = [extIns_data_to_save; {'ExtIns 1', 'Latitude Std Dev', std(data.sensor_extIns_data.extIns_lat)}];
            extIns_data_to_save = [extIns_data_to_save; {'ExtIns 1', 'Longitude Max', max(data.sensor_extIns_data.extIns_lon)}];
            extIns_data_to_save = [extIns_data_to_save; {'ExtIns 1', 'Latitude Max', max(data.sensor_extIns_data.extIns_lat)}];
            extIns_data_to_save = [extIns_data_to_save; {'ExtIns 1', 'Longitude Min', min(data.sensor_extIns_data.extIns_lon)}];
            extIns_data_to_save = [extIns_data_to_save; {'ExtIns 1', 'Latitude Min', min(data.sensor_extIns_data.extIns_lat)}];
            if USE_EXTINS_1
                fprintf('ExtIns 2 Longitude and Latitude Data:\n');
                extIns_1_data_to_save = [extIns_1_data_to_save; {'ExtIns 2', 'Longitude Mean', mean(data.sensor_extIns_1_data.extIns_lon)}];
                extIns_1_data_to_save = [extIns_1_data_to_save; {'ExtIns 2', 'Latitude Mean', mean(data.sensor_extIns_1_data.extIns_lat)}];
                extIns_1_data_to_save = [extIns_1_data_to_save; {'ExtIns 2', 'Longitude Std Dev', std(data.sensor_extIns_1_data.extIns_lon)}];
                extIns_1_data_to_save = [extIns_1_data_to_save; {'ExtIns 2', 'Latitude Std Dev', std(data.sensor_extIns_1_data.extIns_lat)}];
                extIns_1_data_to_save = [extIns_1_data_to_save; {'ExtIns 2', 'Longitude Max', max(data.sensor_extIns_1_data.extIns_lon)}];
                extIns_1_data_to_save = [extIns_1_data_to_save; {'ExtIns 2', 'Latitude Max', max(data.sensor_extIns_1_data.extIns_lat)}];
                extIns_1_data_to_save = [extIns_1_data_to_save; {'ExtIns 2', 'Longitude Min', min(data.sensor_extIns_1_data.extIns_lon)}];
                extIns_1_data_to_save = [extIns_1_data_to_save; {'ExtIns 2', 'Latitude Min', min(data.sensor_extIns_1_data.extIns_lat)}];
            end
            if USE_EXTINS_2
                fprintf('ExtIns 3 Longitude and Latitude Data:\n');
                extIns_2_data_to_save = [extIns_2_data_to_save; {'ExtIns 3', 'Longitude Mean', mean(data.sensor_extIns_2_data.extIns_lon)}];
                extIns_2_data_to_save = [extIns_2_data_to_save; {'ExtIns 3', 'Latitude Mean', mean(data.sensor_extIns_2_data.extIns_lat)}];
                extIns_2_data_to_save = [extIns_2_data_to_save; {'ExtIns 3', 'Longitude Std Dev', std(data.sensor_extIns_2_data.extIns_lon)}];
                extIns_2_data_to_save = [extIns_2_data_to_save; {'ExtIns 3', 'Latitude Std Dev', std(data.sensor_extIns_2_data.extIns_lat)}];
                extIns_2_data_to_save = [extIns_2_data_to_save; {'ExtIns 3', 'Longitude Max', max(data.sensor_extIns_2_data.extIns_lon)}];
                extIns_2_data_to_save = [extIns_2_data_to_save; {'ExtIns 3', 'Latitude Max', max(data.sensor_extIns_2_data.extIns_lat)}];
                extIns_2_data_to_save = [extIns_2_data_to_save; {'ExtIns 3', 'Longitude Min', min(data.sensor_extIns_2_data.extIns_lon)}];
                extIns_2_data_to_save = [extIns_2_data_to_save; {'ExtIns 3', 'Latitude Min', min(data.sensor_extIns_2_data.extIns_lat)}];
            end
        
            % Calculate and print indicators for Altitude data
            fprintf('Altitude Data Indicators:\n');
            fprintf('ExtIns 1 Altitude Data:\n');
            extIns_data_to_save = [extIns_data_to_save; {'ExtIns 1', 'Altitude Mean', mean(data.sensor_extIns_data.extIns_alt)}];
            extIns_data_to_save = [extIns_data_to_save; {'ExtIns 1', 'Altitude Std Dev', std(data.sensor_extIns_data.extIns_alt)}];
            extIns_data_to_save = [extIns_data_to_save; {'ExtIns 1', 'Altitude Max', max(data.sensor_extIns_data.extIns_alt)}];
            extIns_data_to_save = [extIns_data_to_save; {'ExtIns 1', 'Altitude Min', min(data.sensor_extIns_data.extIns_alt)}];
            if USE_EXTINS_1
                fprintf('ExtIns 2 Altitude Data:\n');
                extIns_1_data_to_save = [extIns_1_data_to_save; {'ExtIns 2', 'Altitude Mean', mean(data.sensor_extIns_1_data.extIns_alt)}];
                extIns_1_data_to_save = [extIns_1_data_to_save; {'ExtIns 2', 'Altitude Std Dev', std(data.sensor_extIns_1_data.extIns_alt)}];
                extIns_1_data_to_save = [extIns_1_data_to_save; {'ExtIns 2', 'Altitude Max', max(data.sensor_extIns_1_data.extIns_alt)}];
                extIns_1_data_to_save = [extIns_1_data_to_save; {'ExtIns 2', 'Altitude Min', min(data.sensor_extIns_1_data.extIns_alt)}];
            end
            if USE_EXTINS_2
                fprintf('ExtIns 3 Altitude Data:\n');
                extIns_2_data_to_save = [extIns_2_data_to_save; {'ExtIns 3', 'Altitude Mean', mean(data.sensor_extIns_2_data.extIns_alt)}];
                extIns_2_data_to_save = [extIns_2_data_to_save; {'ExtIns 3', 'Altitude Std Dev', std(data.sensor_extIns_2_data.extIns_alt)}];
                extIns_2_data_to_save = [extIns_2_data_to_save; {'ExtIns 3', 'Altitude Max', max(data.sensor_extIns_2_data.extIns_alt)}];
                extIns_2_data_to_save = [extIns_2_data_to_save; {'ExtIns 3', 'Altitude Min', min(data.sensor_extIns_2_data.extIns_alt)}];
            end
        
            % Calculate and print indicators for Attitude data
            fprintf('Attitude Data Indicators:\n');
            fprintf('ExtIns 1 Attitude Data:\n');
            extIns_data_to_save = [extIns_data_to_save; {'ExtIns 1', 'Attitude Mean', mean([data.sensor_extIns_data.extIns_roll_rate, data.sensor_extIns_data.extIns_pitch_rate, data.sensor_extIns_data.extIns_yaw_rate], 'all')}];
            extIns_data_to_save = [extIns_data_to_save; {'ExtIns 1', 'Attitude Std Dev', std([data.sensor_extIns_data.extIns_roll_rate, data.sensor_extIns_data.extIns_pitch_rate, data.sensor_extIns_data.extIns_yaw_rate], 0, 'all')}];
            extIns_data_to_save = [extIns_data_to_save; {'ExtIns 1', 'Attitude Max', max([data.sensor_extIns_data.extIns_roll_rate, data.sensor_extIns_data.extIns_pitch_rate, data.sensor_extIns_data.extIns_yaw_rate], [], 'all')}];
            extIns_data_to_save = [extIns_data_to_save; {'ExtIns 1', 'Attitude Min', min([data.sensor_extIns_data.extIns_roll_rate, data.sensor_extIns_data.extIns_pitch_rate, data.sensor_extIns_data.extIns_yaw_rate], [], 'all')}];
            if USE_EXTINS_1
                fprintf('ExtIns 2 Attitude Data:\n');
                extIns_1_data_to_save = [extIns_1_data_to_save; {'ExtIns 2', 'Attitude Mean', mean([data.sensor_extIns_1_data.extIns_roll_rate, data.sensor_extIns_1_data.extIns_pitch_rate, data.sensor_extIns_1_data.extIns_yaw_rate], 'all')}];
                extIns_1_data_to_save = [extIns_1_data_to_save; {'ExtIns 2', 'Attitude Std Dev', std([data.sensor_extIns_1_data.extIns_roll_rate, data.sensor_extIns_1_data.extIns_pitch_rate, data.sensor_extIns_1_data.extIns_yaw_rate], 0, 'all')}];
                extIns_1_data_to_save = [extIns_1_data_to_save; {'ExtIns 2', 'Attitude Max', max([data.sensor_extIns_1_data.extIns_roll_rate, data.sensor_extIns_1_data.extIns_pitch_rate, data.sensor_extIns_1_data.extIns_yaw_rate], [], 'all')}];
                extIns_1_data_to_save = [extIns_1_data_to_save; {'ExtIns 2', 'Attitude Min', min([data.sensor_extIns_1_data.extIns_roll_rate, data.sensor_extIns_1_data.extIns_pitch_rate, data.sensor_extIns_1_data.extIns_yaw_rate], [], 'all')}];
            end
            if USE_EXTINS_2
                fprintf('ExtIns 3 Attitude Data:\n');
                extIns_2_data_to_save = [extIns_2_data_to_save; {'ExtIns 3', 'Attitude Mean', mean([data.sensor_extIns_2_data.extIns_roll_rate, data.sensor_extIns_2_data.extIns_pitch_rate, data.sensor_extIns_2_data.extIns_yaw_rate], 'all')}];
                extIns_2_data_to_save = [extIns_2_data_to_save; {'ExtIns 3', 'Attitude Std Dev', std([data.sensor_extIns_2_data.extIns_roll_rate, data.sensor_extIns_2_data.extIns_pitch_rate, data.sensor_extIns_2_data.extIns_yaw_rate], 0, 'all')}];
                extIns_2_data_to_save = [extIns_2_data_to_save; {'ExtIns 3', 'Attitude Max', max([data.sensor_extIns_2_data.extIns_roll_rate, data.sensor_extIns_2_data.extIns_pitch_rate, data.sensor_extIns_2_data.extIns_yaw_rate], [], 'all')}];
                extIns_2_data_to_save = [extIns_2_data_to_save; {'ExtIns 3', 'Attitude Min', min([data.sensor_extIns_2_data.extIns_roll_rate, data.sensor_extIns_2_data.extIns_pitch_rate, data.sensor_extIns_2_data.extIns_yaw_rate], [], 'all')}];
            end

            % Calculate and print indicators for Accelerometer data
            fprintf('Accelerometer Data Indicators:\n');
            fprintf('ExtIns 1 Accelerometer Data:\n');
            extIns_data_to_save = [extIns_data_to_save; {'ExtIns 1', 'Accelerometer Mean', mean([data.sensor_extIns_data.extIns_xAcc, data.sensor_extIns_data.extIns_yAcc, data.sensor_extIns_data.extIns_zAcc], 'all')}];
            extIns_data_to_save = [extIns_data_to_save; {'ExtIns 1', 'Accelerometer Std Dev', std([data.sensor_extIns_data.extIns_xAcc, data.sensor_extIns_data.extIns_yAcc, data.sensor_extIns_data.extIns_zAcc], 0, 'all')}];
            extIns_data_to_save = [extIns_data_to_save; {'ExtIns 1', 'Accelerometer Max', max([data.sensor_extIns_data.extIns_xAcc, data.sensor_extIns_data.extIns_yAcc, data.sensor_extIns_data.extIns_zAcc], [], 'all')}];
            extIns_data_to_save = [extIns_data_to_save; {'ExtIns 1', 'Accelerometer Min', min([data.sensor_extIns_data.extIns_xAcc, data.sensor_extIns_data.extIns_yAcc, data.sensor_extIns_data.extIns_zAcc], [], 'all')}];
            if USE_EXTINS_1
                fprintf('ExtIns 2 Accelerometer Data:\n');
                extIns_1_data_to_save = [extIns_1_data_to_save; {'ExtIns 2', 'Accelerometer Mean', mean([data.sensor_extIns_1_data.extIns_xAcc, data.sensor_extIns_1_data.extIns_yAcc, data.sensor_extIns_1_data.extIns_zAcc], 'all')}];
                extIns_1_data_to_save = [extIns_1_data_to_save; {'ExtIns 2', 'Accelerometer Std Dev', std([data.sensor_extIns_1_data.extIns_xAcc, data.sensor_extIns_1_data.extIns_yAcc, data.sensor_extIns_1_data.extIns_zAcc], 0, 'all')}];
                extIns_1_data_to_save = [extIns_1_data_to_save; {'ExtIns 2', 'Accelerometer Max', max([data.sensor_extIns_1_data.extIns_xAcc, data.sensor_extIns_1_data.extIns_yAcc, data.sensor_extIns_1_data.extIns_zAcc], [], 'all')}];
                extIns_1_data_to_save = [extIns_1_data_to_save; {'ExtIns 2', 'Accelerometer Min', min([data.sensor_extIns_1_data.extIns_xAcc, data.sensor_extIns_1_data.extIns_yAcc, data.sensor_extIns_1_data.extIns_zAcc], [], 'all')}];
            end
            if USE_EXTINS_2
                fprintf('ExtIns 3 Accelerometer Data:\n');
                extIns_2_data_to_save = [extIns_2_data_to_save; {'ExtIns 3', 'Accelerometer Mean', mean([data.sensor_extIns_2_data.extIns_xAcc, data.sensor_extIns_2_data.extIns_yAcc, data.sensor_extIns_2_data.extIns_zAcc], 'all')}];
                extIns_2_data_to_save = [extIns_2_data_to_save; {'ExtIns 3', 'Accelerometer Std Dev', std([data.sensor_extIns_2_data.extIns_xAcc, data.sensor_extIns_2_data.extIns_yAcc, data.sensor_extIns_2_data.extIns_zAcc], 0, 'all')}];
                extIns_2_data_to_save = [extIns_2_data_to_save; {'ExtIns 3', 'Accelerometer Max', max([data.sensor_extIns_2_data.extIns_xAcc, data.sensor_extIns_2_data.extIns_yAcc, data.sensor_extIns_2_data.extIns_zAcc], [], 'all')}];
                extIns_2_data_to_save = [extIns_2_data_to_save; {'ExtIns 3', 'Accelerometer Min', min([data.sensor_extIns_2_data.extIns_xAcc, data.sensor_extIns_2_data.extIns_yAcc, data.sensor_extIns_2_data.extIns_zAcc], [], 'all')}];
            end
        
            % Save the data to an Excel file with different sheets
            output_table_extIns = cell2table(extIns_data_to_save, 'VariableNames', headers);
            if USE_EXTINS_1
                output_table_extIns_1 = cell2table(extIns_1_data_to_save, 'VariableNames', headers);
            end
            if USE_EXTINS_2
                output_table_extIns_2 = cell2table(extIns_2_data_to_save, 'VariableNames', headers);
            end
        
            writetable(output_table_extIns, fullfile(output_folder, ['imu_data_analysis_' current_time '.xlsx']), 'Sheet', 'ExtIns 1');
            if USE_EXTINS_1
                writetable(output_table_extIns_1, fullfile(output_folder, ['imu_data_analysis_' current_time '.xlsx']), 'Sheet', 'ExtIns 2');
            end
            if USE_EXTINS_2
                writetable(output_table_extIns_2, fullfile(output_folder, ['imu_data_analysis_' current_time '.xlsx']), 'Sheet', 'ExtIns 3');
            end
        end
    end
end


%%
% Compare the difference between the attitude_estimate_fields and the vehicle_attitude_fields to calculate the precision
if ENABLE_ESTIMATE_PRECISION_CALCULATION
    % Calculate the difference between the attitude estimate and the vehicle attitude
    diff_roll = data.attitude_estimate_data.ekf_roll - data.vehicle_attitude_data.roll;
    diff_pitch = data.attitude_estimate_data.ekf_pitch - data.vehicle_attitude_data.pitch;
    diff_yaw = data.attitude_estimate_data.ekf_yaw - data.vehicle_attitude_data.yaw;
    diff_roll_rate = data.attitude_estimate_data.ekf_roll_rate - data.vehicle_attitude_data.roll_rate;
    diff_pitch_rate = data.attitude_estimate_data.ekf_pitch_rate - data.vehicle_attitude_data.pitch_rate;
    diff_yaw_rate = data.attitude_estimate_data.ekf_yaw_rate - data.vehicle_attitude_data.yaw_rate;

    % Calculate the mean and standard deviation of the difference
    mean_diff_roll = mean(diff_roll);
    mean_diff_pitch = mean(diff_pitch);
    mean_diff_yaw = mean(diff_yaw);
    mean_diff_roll_rate = mean(diff_roll_rate);
    mean_diff_pitch_rate = mean(diff_pitch_rate);
    mean_diff_yaw_rate = mean(diff_yaw_rate);
    std_diff_roll = std(diff_roll);
    std_diff_pitch = std(diff_pitch);
    std_diff_yaw = std(diff_yaw);
    std_diff_roll_rate = std(diff_roll_rate);
    std_diff_pitch_rate = std(diff_pitch_rate);
    std_diff_yaw_rate = std(diff_yaw_rate);

    % Calculate additional statistics
    median_diff_roll = median(diff_roll);
    median_diff_pitch = median(diff_pitch);
    median_diff_yaw = median(diff_yaw);
    median_diff_roll_rate = median(diff_roll_rate);
    median_diff_pitch_rate = median(diff_pitch_rate);
    median_diff_yaw_rate = median(diff_yaw_rate);
    min_diff_roll = min(diff_roll);
    min_diff_pitch = min(diff_pitch);
    min_diff_yaw = min(diff_yaw);
    min_diff_roll_rate = min(diff_roll_rate);
    min_diff_pitch_rate = min(diff_pitch_rate);
    min_diff_yaw_rate = min(diff_yaw_rate);
    max_diff_roll = max(diff_roll);
    max_diff_pitch = max(diff_pitch);
    max_diff_yaw = max(diff_yaw);
    max_diff_roll_rate = max(diff_roll_rate);
    max_diff_pitch_rate = max(diff_pitch_rate);
    max_diff_yaw_rate = max(diff_yaw_rate);

    % Print the results
    fprintf('Mean Difference Roll: %f\n', mean_diff_roll);
    fprintf('Mean Difference Pitch: %f\n', mean_diff_pitch);
    fprintf('Mean Difference Yaw: %f\n', mean_diff_yaw);
    fprintf('Mean Difference Roll Rate: %f\n', mean_diff_roll_rate);
    fprintf('Mean Difference Pitch Rate: %f\n', mean_diff_pitch_rate);
    fprintf('Mean Difference Yaw Rate: %f\n', mean_diff_yaw_rate);
    fprintf('Standard Deviation Difference Roll: %f\n', std_diff_roll);
    fprintf('Standard Deviation Difference Pitch: %f\n', std_diff_pitch);
    fprintf('Standard Deviation Difference Yaw: %f\n', std_diff_yaw);
    fprintf('Standard Deviation Difference Roll Rate: %f\n', std_diff_roll_rate);
    fprintf('Standard Deviation Difference Pitch Rate: %f\n', std_diff_pitch_rate);
    fprintf('Standard Deviation Difference Yaw Rate: %f\n', std_diff_yaw_rate);
    fprintf('Median Difference Roll: %f\n', median_diff_roll);
    fprintf('Median Difference Pitch: %f\n', median_diff_pitch);
    fprintf('Median Difference Yaw: %f\n', median_diff_yaw);
    fprintf('Median Difference Roll Rate: %f\n', median_diff_roll_rate);
    fprintf('Median Difference Pitch Rate: %f\n', median_diff_pitch_rate);
    fprintf('Median Difference Yaw Rate: %f\n', median_diff_yaw_rate);
    fprintf('Minimum Difference Roll: %f\n', min_diff_roll);
    fprintf('Minimum Difference Pitch: %f\n', min_diff_pitch);
    fprintf('Minimum Difference Yaw: %f\n', min_diff_yaw);
    fprintf('Minimum Difference Roll Rate: %f\n', min_diff_roll_rate);
    fprintf('Minimum Difference Pitch Rate: %f\n', min_diff_pitch_rate);
    fprintf('Minimum Difference Yaw Rate: %f\n', min_diff_yaw_rate);
    fprintf('Maximum Difference Roll: %f\n', max_diff_roll);
    fprintf('Maximum Difference Pitch: %f\n', max_diff_pitch);
    fprintf('Maximum Difference Yaw: %f\n', max_diff_yaw);
    fprintf('Maximum Difference Roll Rate: %f\n', max_diff_roll_rate);
    fprintf('Maximum Difference Pitch Rate: %f\n', max_diff_pitch_rate);
    fprintf('Maximum Difference Yaw Rate: %f\n', max_diff_yaw_rate);

    % Plot the differences
    figure('Name', 'Estimate Difference in Attitude Estimate and Vehicle Attitude');
    subplot(3, 1, 1);
    plot(data.timestamp_data.timestamp, diff_roll);
    title('Difference in Roll');
    xlabel('Timestamp');
    ylabel('Difference (rad)');

    subplot(3, 1, 2);
    plot(data.timestamp_data.timestamp, diff_pitch);
    title('Difference in Pitch');
    xlabel('Timestamp');
    ylabel('Difference (rad)');

    subplot(3, 1, 3);
    plot(data.timestamp_data.timestamp, diff_yaw);
    title('Difference in Yaw');
    xlabel('Timestamp');
    ylabel('Difference (rad)');

    figure('Name', 'Estimate Difference in Attitude Estimate and Vehicle Attitude Rate');
    subplot(3, 1, 1);
    plot(data.timestamp_data.timestamp, diff_roll_rate);
    title('Difference in Roll Rate');
    xlabel('Timestamp');
    ylabel('Difference (rad/s)');

    subplot(3, 1, 2);
    plot(data.timestamp_data.timestamp, diff_pitch_rate);
    title('Difference in Pitch Rate');
    xlabel('Timestamp');
    ylabel('Difference (rad/s)');

    subplot(3, 1, 3);
    plot(data.timestamp_data.timestamp, diff_yaw_rate);
    title('Difference in Yaw Rate');
    xlabel('Timestamp');
    ylabel('Difference (rad/s)');
end

% Compare the difference between the control_law_xyz_mc_fields and the vehicle_attitude_fields to calculate the precision
if ENABLE_CONTROL_PRECISION_CALCULATION
    % Calculate the difference between the attitude estimate and the vehicle attitude
    diff_roll = data.control_law_xyz_mc_data.phi_cmd_mc - data.vehicle_attitude_data.roll;
    diff_pitch = data.control_law_xyz_mc_data.theta_cmd_mc - data.vehicle_attitude_data.pitch;
    diff_yaw = data.control_law_xyz_mc_data.psi_cmd_mc - data.vehicle_attitude_data.yaw;
    diff_roll_rate = data.control_law_xyz_mc_data.phiRate_cmd_mc - data.vehicle_attitude_data.roll_rate;
    diff_pitch_rate = data.control_law_xyz_mc_data.thetaRate_cmd_mc - data.vehicle_attitude_data.pitch_rate;
    diff_yaw_rate = data.control_law_xyz_mc_data.psiRate_cmd_mc - data.vehicle_attitude_data.yaw_rate;

    % Calculate the mean and standard deviation of the difference
    mean_diff_roll = mean(diff_roll);
    mean_diff_pitch = mean(diff_pitch);
    mean_diff_yaw = mean(diff_yaw);
    mean_diff_roll_rate = mean(diff_roll_rate);
    mean_diff_pitch_rate = mean(diff_pitch_rate);
    mean_diff_yaw_rate = mean(diff_yaw_rate);
    std_diff_roll = std(diff_roll);
    std_diff_pitch = std(diff_pitch);
    std_diff_yaw = std(diff_yaw);
    std_diff_roll_rate = std(diff_roll_rate);
    std_diff_pitch_rate = std(diff_pitch_rate);
    std_diff_yaw_rate = std(diff_yaw_rate);

    % Calculate additional statistics
    median_diff_roll = median(diff_roll);
    median_diff_pitch = median(diff_pitch);
    median_diff_yaw = median(diff_yaw);
    median_diff_roll_rate = median(diff_roll_rate);
    median_diff_pitch_rate = median(diff_pitch_rate);
    median_diff_yaw_rate = median(diff_yaw_rate);
    min_diff_roll = min(diff_roll);
    min_diff_pitch = min(diff_pitch);
    min_diff_yaw = min(diff_yaw);
    min_diff_roll_rate = min(diff_roll_rate);
    min_diff_pitch_rate = min(diff_pitch_rate);
    min_diff_yaw_rate = min(diff_yaw_rate);
    max_diff_roll = max(diff_roll);
    max_diff_pitch = max(diff_pitch);
    max_diff_yaw = max(diff_yaw);
    max_diff_roll_rate = max(diff_roll_rate);
    max_diff_pitch_rate = max(diff_pitch_rate);
    max_diff_yaw_rate = max(diff_yaw_rate);

    % Print the results
    fprintf('Mean Difference Roll: %f\n', mean_diff_roll);
    fprintf('Mean Difference Pitch: %f\n', mean_diff_pitch);
    fprintf('Mean Difference Yaw: %f\n', mean_diff_yaw);
    fprintf('Mean Difference Roll Rate: %f\n', mean_diff_roll_rate);
    fprintf('Mean Difference Pitch Rate: %f\n', mean_diff_pitch_rate);
    fprintf('Mean Difference Yaw Rate: %f\n', mean_diff_yaw_rate);
    fprintf('Standard Deviation Difference Roll: %f\n', std_diff_roll);
    fprintf('Standard Deviation Difference Pitch: %f\n', std_diff_pitch);
    fprintf('Standard Deviation Difference Yaw: %f\n', std_diff_yaw);
    fprintf('Standard Deviation Difference Roll Rate: %f\n', std_diff_roll_rate);
    fprintf('Standard Deviation Difference Pitch Rate: %f\n', std_diff_pitch_rate);
    fprintf('Standard Deviation Difference Yaw Rate: %f\n', std_diff_yaw_rate);
    fprintf('Median Difference Roll: %f\n', median_diff_roll);
    fprintf('Median Difference Pitch: %f\n', median_diff_pitch);
    fprintf('Median Difference Yaw: %f\n', median_diff_yaw);
    fprintf('Median Difference Roll Rate: %f\n', median_diff_roll_rate);
    fprintf('Median Difference Pitch Rate: %f\n', median_diff_pitch_rate);
    fprintf('Median Difference Yaw Rate: %f\n', median_diff_yaw_rate);
    fprintf('Minimum Difference Roll: %f\n', min_diff_roll);
    fprintf('Minimum Difference Pitch: %f\n', min_diff_pitch);
    fprintf('Minimum Difference Yaw: %f\n', min_diff_yaw);
    fprintf('Minimum Difference Roll Rate: %f\n', min_diff_roll_rate);
    fprintf('Minimum Difference Pitch Rate: %f\n', min_diff_pitch_rate);
    fprintf('Minimum Difference Yaw Rate: %f\n', min_diff_yaw_rate);
    fprintf('Maximum Difference Roll: %f\n', max_diff_roll);
    fprintf('Maximum Difference Pitch: %f\n', max_diff_pitch);
    fprintf('Maximum Difference Yaw: %f\n', max_diff_yaw);
    fprintf('Maximum Difference Roll Rate: %f\n', max_diff_roll_rate);
    fprintf('Maximum Difference Pitch Rate: %f\n', max_diff_pitch_rate);
    fprintf('Maximum Difference Yaw Rate: %f\n', max_diff_yaw_rate);

    % Plot the differences
    figure('Name', 'Control Difference in Attitude Estimate and Vehicle Attitude');
    subplot(3, 1, 1);
    plot(data.timestamp_data.timestamp, diff_roll);
    title('Difference in Roll');
    xlabel('Timestamp');
    ylabel('Difference (rad)');

    subplot(3, 1, 2);
    plot(data.timestamp_data.timestamp, diff_pitch);
    title('Difference in Pitch');
    xlabel('Timestamp');
    ylabel('Difference (rad)');

    subplot(3, 1, 3);
    plot(data.timestamp_data.timestamp, diff_yaw);
    title('Difference in Yaw');
    xlabel('Timestamp');
    ylabel('Difference (rad)');

    figure('Name', 'Control Difference in Attitude Estimate and Vehicle Attitude Rate');
    subplot(3, 1, 1);
    plot(data.timestamp_data.timestamp, diff_roll_rate);
    title('Difference in Roll Rate');
    xlabel('Timestamp');
    ylabel('Difference (rad/s)');

    subplot(3, 1, 2);
    plot(data.timestamp_data.timestamp, diff_pitch_rate);
    title('Difference in Pitch Rate');
    xlabel('Timestamp');
    ylabel('Difference (rad/s)');

    subplot(3, 1, 3);
    plot(data.timestamp_data.timestamp, diff_yaw_rate);
    title('Difference in Yaw Rate');
    xlabel('Timestamp');
    ylabel('Difference (rad/s)');
end

set(gcf, 'Color', 'w');
set(0, 'DefaultFigureColor', 'w');
set(gca, 'FontSize', 12, 'LineWidth', 1.5);