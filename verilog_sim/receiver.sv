module receiver(
    input  wire        clk,
    input  wire        reset,
    input  wire        ready_in,       // From sender
    input  wire [63:0] data_in,        // Data from sender
    output reg         ack_out,        // Goes to sender
    output reg [63:0]  received_data,
    output reg         data_valid
);

    parameter [1:0] WAIT_READY = 2'd0;
    parameter [1:0] READ_DATA = 2'd1;
    parameter [1:0] SEND_ACK = 2'd2;

    reg [1:0] state;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state         <= WAIT_READY;
            ack_out       <= 0;
            data_valid    <= 0;
        end else begin
            case (state)

                WAIT_READY: begin
                    data_valid <= 0;
                    ack_out    <= 0;
                    if (ready_in == 1)
                        state <= READ_DATA;
                end

                READ_DATA: begin
                    received_data <= data_in;
                    data_valid    <= 1;
                    ack_out       <= 1;   // Acknowledge
                    state         <= SEND_ACK;
                end

                SEND_ACK: begin
                    if (ready_in == 0) begin
                        ack_out <= 0;
                        state   <= WAIT_READY;
                    end
                end

            endcase
        end
    end

endmodule
