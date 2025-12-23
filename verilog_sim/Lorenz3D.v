module Lorenz3D(
    input  wire        clk,
    input  wire        reset,
    input  wire        enable,
    input  wire        is_receiver,    // 0 = Master, 1 = Slave (synchronized)
    input  wire signed [31:0] x_in_sync,
    output wire signed [31:0] x_out,
    output wire signed [31:0] y_out,
    output wire signed [31:0] z_out
);

    reg signed [31:0] x, y, z;
    
    assign x_out = x;
    assign y_out = y;
    assign z_out = z;

    // Q8.24 fixed point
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
            fp_mult = product[55:24]; 
        end
    endfunction

    // Effective X to use in equations
    wire signed [31:0] effective_x = is_receiver ? x_in_sync : x;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            x <= X0;
            y <= Y0;
            z <= Z0;
        end else if (enable) begin
            // dx = sigma * (y - x)
            // dy = x * (rho - z) - y
            // dz = x * y - beta * z
            
            // Note: in receiver mode, x just follows x_in_sync
            if (is_receiver) begin
                x <= x_in_sync;
            end else begin
                x <= x + fp_mult(DT, fp_mult(SIGMA, y - x));
            end
            
            y <= y + fp_mult(DT, fp_mult(effective_x, RHO - z) - y);
            z <= z + fp_mult(DT, fp_mult(effective_x, y) - fp_mult(BETA, z));
        end
    end

endmodule
