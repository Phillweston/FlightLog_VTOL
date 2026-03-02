function is_valid = verifyChecksum(data, received_checksum)
    % Calculate the checksum
    checksum = uint8(0);
    for i = 1:length(data)
        checksum = bitxor(checksum, uint8(data(i)));
    end
    
    if 0
        % Debug information
        buffer_hex = sprintf('%02x ', data);
        disp(['Buffer: ', buffer_hex]);
        disp(['Checksum: ', sprintf('%02x', received_checksum)]);
    end
        
    % Verify the checksum
    is_valid = (checksum == received_checksum);
end
