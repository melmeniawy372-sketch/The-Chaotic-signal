# DE10 Board Pin Assignments for MATLAB Interface Project
# This TCL file contains the pin mappings for the DE10-Standard board

# Clock Input
set_location_assignment PIN_AF14 -to FPGA_CLK1_50
set_instance_assignment -name IO_STANDARD "3.3-V LVTTL" -to FPGA_CLK1_50

# Reset Button (KEY0 - Active Low)
set_location_assignment PIN_AA14 -to KEY[0]
set_instance_assignment -name IO_STANDARD "3.3-V LVTTL" -to KEY[0]

# UART TX Output (GPIO_0[0] - Arduino Header Pin D0)
set_location_assignment PIN_AF10 -to GPIO_0[0]
set_instance_assignment -name IO_STANDARD "3.3-V LVTTL" -to GPIO_0[0]

# Debug LEDs
set_location_assignment PIN_V16 -to LEDR[0]
set_location_assignment PIN_W16 -to LEDR[1]
set_location_assignment PIN_V15 -to LEDR[2]
set_location_assignment PIN_W15 -to LEDR[3]
set_instance_assignment -name IO_STANDARD "3.3-V LVTTL" -to LEDR

# Additional unused pins (reserved for future expansion)
# GPIO_0[1] - Arduino Header Pin D1 (RX)
# GPIO_0[2] - Arduino Header Pin D2
# GPIO_0[3] - Arduino Header Pin D3
