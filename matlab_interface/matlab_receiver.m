% Secure Chaotic Receiver in MATLAB % Decrypts data from DE10 -
    Lite FPGA via UART

        clear;
clc;
close all;

%% 1. Configuration
% CHECK DEVICE MANAGER for your actual COM port!
SERIAL_PORT = 'COM3';
BAUD_RATE = 115200;

% Clear existing ports if any (prevents
                               "Port unavailable" errors) if ~isempty(instrfind)
        fclose(instrfind);
delete (instrfind);
end

    % % 2. Lorenz Parameters % Q8.24 Fixed Point Constants BIT_SHIFT = 24;
ONE_FP = bitshift(int64(1), BIT_SHIFT);
% 1.0 in fixed point SIGMA = int64(10 * ONE_FP);
RHO = int64(28 * ONE_FP);
BETA = int64(floor(2.666666 * ONE_FP));
% approx 8 / 3 DT = int64(floor(0.1 * ONE_FP));
% Match Verilog DT

    % Initial State(Slave Mode) x = int64(ONE_FP);
y = int64(ONE_FP);
z = int64(ONE_FP);

% % 3. Open Serial Port disp(['Connecting to ' SERIAL_PORT '...']);
try % Use 'serialport'(Modern MATLAB)s = serialport(SERIAL_PORT, BAUD_RATE);
flush(s);
disp('Connected! Waiting for data...');
catch ME disp('[ERROR] Could not open port.');
disp(
    'Make sure the DE10-Lite is plugged in and you know the correct COM number.');
rethrow(ME);
end

    % % 4. Main Loop max_samples = 500;
data_log = zeros(max_samples, 2);
% [ Original_Encrypted, Decrypted ] idx = 1;

hFig = figure;
hPlot = plot(data_log);
title('Live Decryption: Encrypted (Blue) vs Decrypted (Red)');
legend('Encrypted Noise', 'Decrypted Message');
grid on;
ylim([-2e9 2e9]);
% 32 - bit Integer range

           %
           Fixed Point Multiply Helper(Arithmetic Shift Right) fp_mult = @(a, b)
    bitsra(a * b, 24);

while isvalid(hFig)
    % A. Sync to Header (0xAA)
    % Wait for enough data
    if s.NumBytesAvailable < 9
        pause(0.005);
continue;
end

    % Peek byte to check alignment header = read(s, 1, "uint8");
if header
  ~= 170 % 0xAA % Misaligned.Loop continues,
  reading the next byte as potential header.continue;
end

    % B.Read Packet(8 bytes) % Bytes[1 - 4] =
    Encrypted Message(Big Endian) % Bytes[5 - 8] = Sync Signal
    X(Big Endian) raw_bytes = read(s, 8, "uint8");

% Reconstruct 32 - bit Integers(Big Endian) enc_msg_int =
    typecast(uint8(flip(raw_bytes(1 : 4))), 'int32');
sync_x_int = typecast(uint8(flip(raw_bytes(5 : 8))), 'int32');

% C.Execute Slave Lorenz Math(Decryption) %
    1. Force Local X to follow Sync X x = int64(sync_x_int);

% 2. Update Y and Z using Fixed Point Math dy = fp_mult(x, RHO - z) - y;
dz = fp_mult(x, y) - fp_mult(BETA, z);

y = y + fp_mult(DT, dy);
z = z + fp_mult(DT, dz);

% D.Decrypt % Decrypted = Encrypted XOR LocalKey(X) decrypted_val =
    bitxor(enc_msg_int, int32(x));

% E.Visualize / Verify data_log(idx, 1) = double(enc_msg_int);
data_log(idx, 2) = double(decrypted_val);
idx = idx + 1;

if idx
  > max_samples idx = 1;
% Loop buffer set(hPlot(1), 'YData', data_log( :, 1));
set(hPlot(2), 'YData', data_log( :, 2));
drawnow limitrate;
end end

    clear s;
