module Lorenz(
    input  wire        clk,
    input  wire        reset,
    input  wire        enable,
    output reg signed [31:0] x,
    output reg signed [31:0] y,
    output reg signed [31:0] z
);

    // Q8.24 fixed point
    // 1 sign bit, 7 integer bits, 24 fractional bits
    
    parameter signed [31:0] SIGMA = 32'sd167772160;   // 10.0
    parameter signed [31:0] RHO   = 32'sd469762048;   // 28.0
    parameter signed [31:0] BETA  = 32'sd44739243;    // 2.6666... (8/3)
    parameter signed [31:0] DT    = 32'sd16777;       // 0.001
    
    // Initial conditions
    parameter signed [31:0] X0 = 32'sd16777216;      // 1.0
    parameter signed [31:0] Y0 = 32'sd16777216;      // 1.0
    parameter signed [31:0] Z0 = 32'sd16777216;      // 1.0

    function signed [31:0] fp_mult(input signed [31:0] a, input signed [31:0] b);
        reg signed [63:0] product;
        begin
            product = a * b;
            fp_mult = product[55:24]; // Keep sign and correct fraction
        end
    endfunction

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            x <= X0;
            y <= Y0;
            z <= Z0;
        end else if (enable) begin
            // dx = sigma * (y - x)
            // dy = x * (rho - z) - y
            // dz = x * y - beta * z
            
            x <= x + fp_mult(DT, fp_mult(SIGMA, y - x));
            y <= y + fp_mult(DT, fp_mult(x, RHO - z) - y);
            z <= z + fp_mult(DT, fp_mult(x, y) - fp_mult(BETA, z));
        end
    end

endmodule
