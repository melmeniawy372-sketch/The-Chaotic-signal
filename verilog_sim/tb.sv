module tb;
    reg clk;
    reg reset;
    
    // Signals
    wire        ack_wire;
    wire        ready_wire;
    wire [63:0] data_bus;
    wire [31:0] decrypted_output;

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
        .decrypted_data(decrypted_output)
    );

    // Clock generation
    initial clk = 0;
    always #5 clk = ~clk; // 10ns period = 100 MHz

    // Stimulus
    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb);

        reset = 1;
        #20 reset = 0;

        // Run for a while to see multiple transfers
        #1000000;

        #10 $finish;
    end
endmodule
