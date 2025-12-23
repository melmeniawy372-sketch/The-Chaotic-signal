module tb;
    reg clk;
    reg reset;
    reg [7:0] data_to_send;
    wire ready_out;
    wire [7:0] data_out;
    wire ack_out;
    wire [7:0] received_data;
    wire data_valid;

    wire        ack_wire;
    wire        ready_wire;
    wire [31:0] data_bus;
    wire [31:0] synced_x;

    // Instantiate sender top
    sender_top u_sender_top (
        .clk(clk),
        .reset_n(!reset),
        .ack_in(ack_wire),
        .ready_out(ready_wire),
        .data_out(data_bus)
    );

    // Instantiate receiver top
    receiver_top u_receiver_top (
        .clk(clk),
        .reset_n(!reset),
        .ready_in(ready_wire),
        .data_in(data_bus),
        .ack_out(ack_wire),
        .synced_x(synced_x)
    );

    // Clock generation
    initial clk = 0;
    always #5 clk = ~clk; // 10ns period = 100 MHz

    // Stimulus
    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb);

        reset = 1;
        data_to_send = 8'hA5; // example data
        #20 reset = 0;

        // Run for a while to see multiple transfers
        #1000000;

        #10 $finish;
    end
endmodule