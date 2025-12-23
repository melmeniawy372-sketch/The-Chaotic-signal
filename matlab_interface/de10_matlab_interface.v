module de10_matlab_interface(
    // DE10 Board Clock and Reset
    input  wire        FPGA_CLK1_50,     // 50MHz clock
    input  wire        KEY[1],           // KEY[0] for reset
    
    // UART Output to Computer
    output wire        GPIO_0[0],        // GPIO_0[0] for UART TX
    
    // Debug LEDs (optional)
    output wire        LEDR[3]           // LEDR[0:3] for debugging
);

    // Internal signals
    wire clk = FPGA_CLK1_50;
    wire reset_n = KEY[0];
    wire tx_serial = GPIO_0[0];
    
    // Connect to your existing sender module
    sender_top_uart u_sender (
        .clk(clk),
        .reset_n(reset_n),
        .tx_serial(tx_serial)
    );
    
    // Optional: Connect debug signals to LEDs
    assign LEDR[0] = reset_n;           // Show reset state
    assign LEDR[1] = tx_serial;          // Show UART activity
    assign LEDR[2] = 1'b1;               // Power indicator
    assign LEDR[3] = 1'b0;               // Reserved

endmodule
