module sender_top(
    input  wire        clk,      // 50MHz
    input  wire        reset_n,  // Active low reset
    // Synchronization bus to Receiver
    input  wire        ack_in,
    output wire        ready_out,
    output wire [31:0] data_out
);

    wire reset = !reset_n;
    wire [31:0] lorenz_x;
    
    // Timer to slow down Lorenz update (e.g., 1kHz)
    reg [15:0] timer;
    wire lorenz_en = (timer == 16'd100);
    
    always @(posedge clk or posedge reset) begin
        if (reset) timer <= 0;
        else if (lorenz_en) timer <= 0;
        else timer <= timer + 1;
    end

    // Instantiate Lorenz System
    Lorenz3D u_lorenz (
        .clk(clk),
        .reset(reset),
        .enable(lorenz_en),
        .is_receiver(1'b0),
        .x_in_sync(32'sd0),
        .x_out(lorenz_x),
        .y_out(),
        .z_out()
    );

    // Instantiate Communication Sender
    sender u_sender (
        .clk(clk),
        .reset(reset),
        .data_to_send(lorenz_x),
        .send_en(lorenz_en), // Trigger send only on update
        .ack_in(ack_in),
        .ready_out(ready_out),
        .data_out(data_out)
    );

endmodule
