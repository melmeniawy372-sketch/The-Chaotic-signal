module receiver_top(
    input  wire        clk,      // 50MHz
    input  wire        reset_n,  // Active low reset
    // Synchronization bus from Sender
    input  wire        ready_in,
    input  wire [63:0] data_in,
    output wire        ack_out,
    // Debug Outputs
    output wire [31:0] decrypted_data
);

    wire reset = !reset_n;
    wire [63:0] received_packet;
    wire        data_valid;
    
    // Unpack the packet
    wire [31:0] encrypted_message = received_packet[63:32];
    wire [31:0] sync_signal_x     = received_packet[31:0];
    wire [31:0] local_lorenz_x;

    // 1. Instantiate Communication Receiver
    receiver u_receiver (
        .clk(clk),
        .reset(reset),
        .ready_in(ready_in),
        .data_in(data_in),
        .ack_out(ack_out),
        .received_data(received_packet),
        .data_valid(data_valid)
    );

    // 2. Instantiate Lorenz System in Slave mode
    // It syncs to the received X signal, recreating the Key locally
    Lorenz3D u_lorenz_slave (
        .clk(clk),
        .reset(reset),
        .enable(data_valid),
        .is_receiver(1'b1),
        .x_in_sync(sync_signal_x), // Sync using clean X
        .x_out(local_lorenz_x),    // This should match Sender's X
        .y_out(),
        .z_out()
    );

    // 3. Chaos Decryption Logic (XOR)
    // Decrypted = Encrypted ^ Local_Key
    assign decrypted_data = encrypted_message ^ local_lorenz_x;

endmodule
