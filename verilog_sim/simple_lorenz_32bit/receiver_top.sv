module receiver_top(
    input  wire        clk,      // 50MHz
    input  wire        reset_n,  // Active low reset
    // Synchronization bus from Sender
    input  wire        ready_in,
    input  wire [31:0] data_in,
    output wire        ack_out,
    // Final Synchronized output (for monitoring)
    output wire [31:0] synced_x
);

    wire reset = !reset_n;
    wire [31:0] received_x;
    wire        data_valid;

    // Instantiate Communication Receiver
    receiver u_receiver (
        .clk(clk),
        .reset(reset),
        .ready_in(ready_in),
        .data_in(data_in),
        .ack_out(ack_out),
        .received_data(received_x),
        .data_valid(data_valid)
    );

    // Instantiate Lorenz System in Slave mode
    // It will synchronize to the received_x when data_valid is high
    Lorenz3D u_lorenz_slave (
        .clk(clk),
        .reset(reset),
        .enable(data_valid), // Update only when new data is received
        .is_receiver(1'b1),
        .x_in_sync(received_x),
        .x_out(synced_x),
        .y_out(),
        .z_out()
    );

endmodule
