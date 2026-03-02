% This script combines multiple .mat files with the same structure into a single .mat file.

% Prompt the user to select multiple .mat files or specify a folder
choice = questdlg('Would you like to select multiple .mat files or specify a folder?', ...
    'Input Selection', ...
    'Select Files', 'Specify Folder', 'Select Files');

switch choice
    case 'Select Files'
        [filenames, pathname] = uigetfile('*.mat', 'Select the .mat files', 'MultiSelect', 'on');
        if isequal(filenames, 0)
            disp('User selected Cancel');
            return;
        end
        if ischar(filenames)
            filenames = {filenames}; % Ensure filenames is a cell array
        end
        mat_files = fullfile(pathname, filenames);
    case 'Specify Folder'
        input_folder = uigetdir('Select the folder containing .mat files');
        if isequal(input_folder, 0)
            disp('User selected Cancel');
            return;
        end
        mat_files = dir(fullfile(input_folder, '*.mat'));
        mat_files = fullfile(input_folder, {mat_files.name});
    otherwise
        disp('No selection made');
        return;
end

% Display a table for the user to specify the concatenation order
file_order = num2cell((1:length(mat_files))');
file_table = table(file_order, mat_files', 'VariableNames', {'Order', 'FileName'});
f = figure('Position', [100, 100, 600, 400], 'Name', 'Specify Concatenation Order');
uitable('Data', file_table{:,:}, 'ColumnName', file_table.Properties.VariableNames, ...
    'ColumnEditable', [true, false], 'Position', [20, 20, 560, 360], ...
    'ColumnWidth', {50, 'auto'}); % Adjust column widths

% Wait for the user to close the figure
uiwait(f);

% Get the updated order from the table
file_order = cell2mat(file_table.Order);
[~, sorted_idx] = sort(file_order);
mat_files = mat_files(sorted_idx);

% Get the current time and format it as a string
current_time = datestr(now, 'yyyymmdd_HHMMSS');

% Define the output file name
output_file = fullfile(pathname, ['mat_data_combined_' current_time '.mat']);

% Initialize a structure to hold combined data
combined_data = struct();

% Loop through each .mat file and load the data
for i = 1:length(mat_files)
    % Load the current .mat file
    file_path = mat_files{i};
    disp(['Processing file: ', file_path]); % Print the name of the .mat file
    data = load(file_path);
    
    % Assuming the structure in each .mat file is the same
    field_names = fieldnames(data);
    
    for j = 1:length(field_names)
        field_name = field_names{j};
        
        % Check if the field already exists in combined_data
        if isfield(combined_data, field_name)
            % Concatenate the data for each sub-field
            sub_field_names = fieldnames(data.(field_name));
            for k = 1:length(sub_field_names)
                sub_field_name = sub_field_names{k};
                if isfield(combined_data.(field_name), sub_field_name)
                    combined_data.(field_name).(sub_field_name) = [combined_data.(field_name).(sub_field_name); data.(field_name).(sub_field_name)];
                else
                    combined_data.(field_name).(sub_field_name) = data.(field_name).(sub_field_name);
                end
            end
        else
            % Initialize the field in combined_data
            combined_data.(field_name) = data.(field_name);
        end
    end
end

% Save the combined data to a new .mat file
save(output_file, '-struct', 'combined_data');