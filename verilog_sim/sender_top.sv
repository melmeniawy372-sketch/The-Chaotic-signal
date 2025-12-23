module sender_top(
    input  wire        clk,      // 50MHz
    input  wire        reset_n,  // Active low reset
    // Synchronization bus to Receiver
    input  wire        ack_in,
    output wire        ready_out,
    output wire [63:0] data_out // [63:32] = Encrypted Message, [31:0] = Sync Signal
);

    wire reset = !reset_n;
    wire [31:0] lorenz_x;
    wire [31:0] prime_data;
    
    // Timer to slow down Lorenz update
    reg [15:0] timer;
    wire update_en = (timer == 16'd100);
    
    always @(posedge clk or posedge reset) begin
        if (reset) timer <= 0;
        else if (update_en) timer <= 0;
        else timer <= timer + 1;
    end

    // 1. Instantiate Lorenz System (Generates key X)
    Lorenz3D u_lorenz (
        .clk(clk),
        .reset(reset),
        .enable(update_en),
        .is_receiver(1'b0),
        .x_in_sync(32'sd0),
        .x_out(lorenz_x),
        .y_out(),
        .z_out()
    );

    // 2. Instantiate Random Number Generator (The Prime Data)
    lfsr u_rng (
        .clk(clk),
        .reset(reset),
        .enable(update_en), // Generate new data at same rate as key
        .data(prime_data)
    );

    // 3. Chaos Encryption Logic (XOR)
    wire [31:0] encrypted_data = prime_data ^ lorenz_x;
    
    // Pack into 64-bit bus:
    // Upper 32: Encrypted Data
    // Lower 32: Lorenz X (Sync Signal)
    wire [63:0] packet_to_send = {encrypted_data, lorenz_x};

    // 4. Instantiate Communication Sender
    sender u_sender (
        .clk(clk),
        .reset(reset),
        .data_to_send(packet_to_send),
        .send_en(update_en),
        .ack_in(ack_in),
        .ready_out(ready_out),
        .data_out(data_out)
    );

endmodule
