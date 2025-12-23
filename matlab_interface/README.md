# MATLAB Interface for DE10 Board

## Overview
This project implements a data transmission system from a DE10 board to MATLAB via UART. The system generates encrypted data using Lorenz chaos and LFSR, then sends it to a computer running MATLAB for reception and analysis.

## Project Structure
- `de10_matlab_interface.v` - Top-level module for DE10 board
- `sender_top_uart.v` - Main sender logic with encryption
- `uart_tx.v` - UART transmitter module
- `Lorenz3D.v` - Lorenz chaos generator
- `lfsr.v` - Linear feedback shift register (random data)
- `matlab_receiver.m` - MATLAB receiver script
- `matlab_interface.qpf/.qsf` - Quartus project files

## Hardware Setup
### DE10 Board Connections:
- **Clock**: FPGA_CLK1_50 (50MHz built-in)
- **Reset**: KEY0 (active low reset button)
- **UART TX**: GPIO_0[0] (Arduino header pin D0)
- **Debug LEDs**: LEDR[0:3] (optional status indicators)

### Computer Connection:
1. Connect USB-to-TTL adapter to computer
2. Connect adapter TX to DE10 GPIO_0[0]
3. Connect GND between adapter and DE10
4. Set baud rate to 115200

## Quartus Setup
1. Open `matlab_interface.qpf` in Quartus Prime
2. Target device: Cyclone V 5CSEMA5F31C6 (DE10-Standard)
3. Compile the project
4. Program the FPGA

## Testing Procedure
1. Program the DE10 board with the compiled bitstream
2. Run `matlab_receiver.m` in MATLAB
3. Press KEY0 to reset the system
4. Data transmission should start automatically

## Data Format
- **Header**: 0xAA (1 byte)
- **Payload**: 8 bytes total
  - Encrypted random data (4 bytes)
  - Lorenz X-coordinate (4 bytes)
- **Update Rate**: 200Hz (every 5ms)

## Troubleshooting
- **No data received**: Check UART connections and baud rate
- **Garbled data**: Verify ground connection between DE10 and adapter
- **Compilation errors**: Ensure all Verilog files are in project directory

## Dependencies
- Quartus Prime 18.1+ (Lite Edition works)
- MATLAB with Instrument Control Toolbox
- USB-to-TTL serial adapter (3.3V logic level)
