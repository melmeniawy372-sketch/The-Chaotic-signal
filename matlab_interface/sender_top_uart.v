module sender_top_uart(
    input  wire        clk,      // 50MHz
    input  wire        reset_n,  // Active low reset
    output wire        tx_serial // Connect to GPIO/USB-TTL
);

    wire reset = !reset_n;
    wire [31:0] lorenz_x;
    wire [31:0] prime_data;
    
    // Timer: Update every 5ms (250,000 cycles at 50MHz)
    reg [31:0] timer;
    wire update_en = (timer == 32'd250000);
    
    always @(posedge clk or posedge reset) begin
        if (reset) timer <= 0;
        else if (update_en) timer <= 0;
        else timer <= timer + 1;
    end

    // 1. Math Modules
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

    lfsr u_rng (
        .clk(clk),
        .reset(reset),
        .enable(update_en),
        .data(prime_data)
    );

    // 2. Encryption
    wire [31:0] encrypted_data = prime_data ^ lorenz_x;
    wire [63:0] packet = {encrypted_data, lorenz_x}; 

    // 3. Serialization Logic
    reg [3:0] byte_index;
    reg       tx_start;
    reg [7:0] tx_byte;
    wire      tx_done;
    wire      tx_active;

    // Standard Verilog Parameters for State
    localparam IDLE             = 3'd0;
    localparam SEND_HEADER      = 3'd1;
    localparam WAIT_HEADER      = 3'd2;
    localparam SEND_PAYLOAD     = 3'd3;
    localparam WAIT_PAYLOAD     = 3'd4;
    
    reg [2:0] state;
    
    uart_tx u_uart (
        .clk(clk),
        .reset(reset),
        .tx_start(tx_start),
        .tx_data(tx_byte),
        .tx_active(tx_active),
        .tx_serial(tx_serial),
        .tx_done(tx_done)
    );

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state      <= IDLE;
            tx_start   <= 0;
            byte_index <= 0;
            tx_byte    <= 0;
        end else begin
            case (state)
                IDLE: begin
                    if (update_en) begin
                        state <= SEND_HEADER;
                    end
                end
                
                // --- 1. Send 0xAA Header ---
                SEND_HEADER: begin
                    tx_byte  <= 8'hAA;
                    tx_start <= 1;
                    state    <= WAIT_HEADER;
                end
                
                WAIT_HEADER: begin
                    tx_start <= 0;
                    if (tx_done) begin
                        byte_index <= 0;
                        state      <= SEND_PAYLOAD;
                    end
                end
                
                // --- 2. Send 8 Bytes of Packet ---
                SEND_PAYLOAD: begin
                    tx_start <= 1;
                    case (byte_index)
                        4'd0: tx_byte <= packet[63:56];
                        4'd1: tx_byte <= packet[55:48];
                        4'd2: tx_byte <= packet[47:40];
                        4'd3: tx_byte <= packet[39:32];
                        4'd4: tx_byte <= packet[31:24];
                        4'd5: tx_byte <= packet[23:16];
                        4'd6: tx_byte <= packet[15:8];
                        4'd7: tx_byte <= packet[7:0];
                        default: tx_byte <= 8'h00;
                    endcase
                    state <= WAIT_PAYLOAD;
                end
                
                WAIT_PAYLOAD: begin
                    tx_start <= 0;
                    if (tx_done) begin
                        if (byte_index < 7) begin
                            byte_index <= byte_index + 1;
                            state      <= SEND_PAYLOAD;
                        end else begin
                            state      <= IDLE; // Done sending all 8 bytes
                        end
                    end
                end
                
                default: state <= IDLE;
            endcase
        end
    end

endmodule
