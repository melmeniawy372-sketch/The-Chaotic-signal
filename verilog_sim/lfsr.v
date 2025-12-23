module lfsr(
    input  wire        clk,
    input  wire        reset,
    input  wire        enable,
    output reg [31:0]  data
);

    // Initial Seed (Must not be 0)
    parameter [31:0] SEED = 32'hDEADBEEF;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            data <= SEED;
        end else if (enable) begin
            // LFSR Taps for 32-bit: x^32 + x^22 + x^2 + x^1 + 1
            // Taps at bit indices: 31, 21, 1, 0
            
            data <= {data[30:0], (data[31] ^ data[21] ^ data[1] ^ data[0])};
        end
    end

endmodule
