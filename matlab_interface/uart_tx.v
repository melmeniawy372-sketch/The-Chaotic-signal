module uart_tx #(
    parameter CLK_FREQ = 50000000,
    parameter BAUD_RATE = 115200
)(
    input  wire       clk,
    input  wire       reset,
    input  wire       tx_start,
    input  wire [7:0] tx_data,
    output reg        tx_active,
    output reg        tx_serial,
    output reg        tx_done
);

    localparam CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;
    
    // States
    localparam IDLE      = 3'd0;
    localparam START_BIT = 3'd1;
    localparam DATA_BITS = 3'd2;
    localparam STOP_BIT  = 3'd3;
    localparam CLEANUP   = 3'd4;
    
    reg [2:0]  state;
    reg [15:0] clk_count;
    reg [2:0]  bit_index;
    reg [7:0]  data_byte;
    
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state     <= IDLE;
            tx_active <= 0;
            tx_serial <= 1; // Idle High
            tx_done   <= 0;
            clk_count <= 16'd0;
            bit_index <= 3'd0;
        end else begin
            case (state)
                IDLE: begin
                    tx_active <= 0;
                    tx_serial <= 1;
                    tx_done   <= 0;
                    clk_count <= 16'd0;
                    bit_index <= 3'd0;
                    
                    if (tx_start) begin
                        state     <= START_BIT;
                        tx_active <= 1;
                        data_byte <= tx_data;
                    end
                end
                
                START_BIT: begin
                    tx_serial <= 0; // Start bit is Low
                    
                    if (clk_count < CLKS_PER_BIT - 1) begin
                        clk_count <= clk_count + 1'b1;
                    end else begin
                        clk_count <= 16'd0;
                        state     <= DATA_BITS;
                    end
                end
                
                DATA_BITS: begin
                    tx_serial <= data_byte[bit_index];
                    
                    if (clk_count < CLKS_PER_BIT - 1) begin
                        clk_count <= clk_count + 1'b1;
                    end else begin
                        clk_count <= 16'd0;
                        if (bit_index < 7) begin
                            bit_index <= bit_index + 1'b1;
                        end else begin
                            bit_index <= 3'd0;
                            state     <= STOP_BIT;
                        end
                    end
                end
                
                STOP_BIT: begin
                    tx_serial <= 1; // Stop bit is High
                    
                    if (clk_count < CLKS_PER_BIT - 1) begin
                        clk_count <= clk_count + 1'b1;
                    end else begin
                        clk_count <= 16'd0;
                        state     <= CLEANUP;
                        tx_done   <= 1;
                    end
                end
                
                CLEANUP: begin
                    tx_done <= 1;
                    state   <= IDLE;
                end
                
                default: 
                    state <= IDLE;
            endcase
        end
    end
endmodule
