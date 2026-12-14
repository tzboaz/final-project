%% MATLAB UART interface to the FPGA (ADC path)
clear; clc; close all;

%% 1. Serial port settings
comPort = 'COM12';          % <-- change to the FPGA's COM port on your PC
baudRate = 115200;         % matches BAUD_DIV = 87 at a 10 MHz clock
targetSamples = 10000;     % number of samples to read from BRAM

fprintf('--- FPGA data acquisition ---\n');

%% 2. Open the serial connection
try
    fpgaSerial = serialport(comPort, baudRate, 'Timeout', 5);
    flush(fpgaSerial); 
    fprintf('Port %s opened successfully.\n', comPort);
catch
    error('Could not open the serial port. Check that the board is connected and the COM port is correct.');
end

%% 3. Send the start command
fprintf('\nPress ''S'' and then Enter to request the samples from the FPGA:\n');
userInput = input('', 's');

if strcmpi(userInput, 's')
    fprintf('Sending start command (''S'' / 0x53) to the UART controller...\n');
    write(fpgaSerial, 'S', 'char'); % the VHDL controller waits for 'S'
else
    delete(fpgaSerial);
    error('Cancelled: ''S'' was not entered.');
end

%% 4. Receive the samples (byte order as sent by uart_controller.vhd)
fprintf('Waiting for %d samples...\n', targetSamples);
samples = zeros(targetSamples, 1); 

tic; 
for i = 1:targetSamples
    try
        % read the 2 bytes of the current sample
        data_bytes = read(fpgaSerial, 2, "uint8");
        
        if length(data_bytes) < 2
            error('Communication interrupted mid-stream.');
        end
        
        % byte order, matching the VHDL:
        % byte 1 = LSB (bits 7 downto 0)
        % byte 2 = MSB (bits 11 downto 8, zero-padded to 8 bits)
        lsb_byte  = double(data_bytes(1));
        msb_byte  = double(data_bytes(2));
        
        % rebuild the 12-bit sample
        samples(i) = bitshift(msb_byte, 8) + lsb_byte;
        
    catch
        fprintf('Error or timeout while reading sample %d.\n', i);
        break;
    end
end
elapsedTime = toc;
fprintf('Done. Transfer time: %.2f s.\n', elapsedTime);

% close and release the port
delete(fpgaSerial);

%% 5. Save the samples to Excel
excelFileName = 'FPGA_Test_Pattern_Results.xlsx';
fprintf('Saving samples to %s...\n', excelFileName);
outputTable = table((1:targetSamples)', samples, 'VariableNames', {'Sample_Index', 'ADC_Value'});
writetable(outputTable, excelFileName);
fprintf('File saved in the working folder.\n');

%% 6. Quick plot (e.g. to check a sawtooth test pattern)
figure;
plot(samples, 'LineWidth', 1.5, 'Color', [0.85 0.33 0.1]);
grid on;
title('Captured ADC samples');
xlabel('Sample index');
ylabel('ADC code (12-bit)');