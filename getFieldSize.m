% Helper function to get the size of a field type
function size = getFieldSize(field_type)
    switch field_type
        case {'int8', 'uint8'}
            size = 1;
        case {'int16', 'uint16'}
            size = 2;
        case {'int32', 'uint32', 'single', 'float'}
            size = 4;
        case {'int64', 'uint64', 'double'}
            size = 8;
        otherwise
            error('Unsupported field type: %s', field_type);
    end
end
