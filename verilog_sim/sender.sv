module sender(
    input  wire        clk,
    input  wire        reset,
    input  wire [63:0] data_to_send,
    input  wire        send_en,         // Trigger for new transmission
    input  wire        ack_in,          // From receiver
    output reg         ready_out,       // Goes to receiver
    output reg [63:0]  data_out
);

    parameter [1:0] IDLE = 2'd0;
    parameter [1:0] SEND = 2'd1;
    parameter [1:0] WAIT_ACK = 2'd2;

    reg [1:0] state;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state     <= IDLE;
            ready_out <= 0;
            data_out  <= 64'd0;
        end else begin
            case (state)

                IDLE: begin
                    if (send_en) begin
                        data_out  <= data_to_send; 
                        ready_out <= 1;
                        state     <= SEND;
                    end
                end

                SEND: begin
                    if (ack_in == 1) begin
                        ready_out <= 0;   // Drop ready immediately
                        state     <= WAIT_ACK;
                    end
                end
                
                WAIT_ACK: begin
                    if (ack_in == 0) begin
                        state     <= IDLE; // Ready for next transfer
                    end
                end

            endcase
        end
    end

endmodule
