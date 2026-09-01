module parser (
    input logic clk,
    input logic rst,

    input logic[7:0] byte_in,
    input logic byte_valid,

    output logic msg_complete,
    
    output logic[13:0] stock_locate,
    output logic[13:0] tracking_num,
    output logic[41:0] timestamp,
    output logic[63:0] order_ref_num,

    // add order
    output logic buy_sell,
    output logic[31:0] shares,
    output logic[63:0] stock,
    output logic[31:0] price,

    // cancel order
    output logic[31:0] canceled_shares
);

    typedef enum logic { 
        IDLE,
        COLLECT
    } state_t;

    state_t state;

    localparam int MAX_FRAME_SIZE = 36; // add order currently

    logic[7:0] frame[MAX_FRAME_SIZE];
    logic[7:0] frame_index;


    always_ff @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            msg_complete <= '0;
            stock_locate <= '0;
            tracking_num <= '0;
            timestamp <= '0;
            order_ref_num <= '0;
            buy_sell <= '0;
            shares <= '0;
            stock <= '0;
            price <= '0;
            canceled_shares <= '0;
            frame <= '0;
        end else begin
            msg_complete <= 0;

            case (state)
                IDLE: begin
                    if (byte_valid) begin
                        if (byte_in == "A") begin
                            state <= COLLECT;
                            frame[0] <= byte_in;
                            frame_index <= frame_index + 1;
                        end
                    end 
                end

                COLLECT: begin
                    if (byte_valid) begin
                        if (frame_index < MAX_FRAME_SIZE) begin
                            frame[frame_index] <= byte_in;
                            frame_index <= frame_index + 1;
                        end
                        else begin
                            msg_complete <= 1;
                            state <= IDLE;
                        end
                    end
                end
            endcase
        end
    end
endmodule