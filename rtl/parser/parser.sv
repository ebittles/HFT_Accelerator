module parser (
    input logic clk,
    input logic rst,

    input logic[7:0] byte_in,
    input logic byte_in_vld,

    output logic msg_complete,

    output logic[15:0] stock_locate,
    output logic[15:0] tracking_num,
    output logic[47:0] timestamp,
    output logic[63:0] order_ref_num,
    output logic [7:0] msg_type_o,

    output logic buy_sell,
    output logic[31:0] shares,
    output logic[63:0] stock,
    output logic[31:0] price,
);

    localparam MAX_ORDER_SIZE = 35;

    logic[15:0] msg_len;
    logic[MAX_ORDER_SIZE*8-1:0] order;   
    logic[15:0] count;
    logic [7:0] msg_type;

    typedef enum logic[1:0] {LEN_H, LEN_L, BODY} state_t;
    state_t state;

    assign msg_type_o = msg_type;

    always_ff @(posedge clk) begin
        msg_complete <= 1'b0;
        if (rst) begin
            msg_complete <= 'b0;
            msg_len <= 'b0;
            order <= 'b0;
            count <= 'b0;
            msg_type <= 'b0;
            state <= LEN_H;
        end else begin
            if (byte_in_vld) begin
                case (state)
                    LEN_H: begin msg_len[15:8] <= byte_in; state <= LEN_L; end
                    LEN_L: begin msg_len[7:0] <= byte_in; state <= BODY; end
                    BODY: begin
                        if(count == 'b0) begin
                            msg_type <= byte_in;
                            count <= count + 1'b1;
                        end else begin
                            order <= {order[(MAX_ORDER_SIZE-1)*8-1:0], byte_in};
                            count <= count + 1'b1;
                            if (count == msg_len - 1) begin
                                state <= LEN_H;
                                count <= 'b0;
                                case (msg_type)
                                    "A": begin
                                        if (msg_len == 16'd36) begin
                                            msg_complete <= 1'b1;
                                        end
                                    end
                                    "E": begin
                                        if (msg_len == 16'd31) begin
                                            msg_complete <= 1'b1;
                                        end
                                    end
                                    "X": begin
                                        if (msg_len == 16'd23) begin
                                            msg_complete <= 1'b1;
                                        end
                                    end
                                    "D": begin
                                        if (msg_len == 16'd19) begin
                                            msg_complete <= 1'b1;
                                        end
                                    end
                                    default: msg_complete <= 'b0;
                                endcase
                            end
                        end
                    end
                    default: state <= LEN_H;
                endcase
            end
        end
    end

    always_comb begin
        stock_locate = '0; 
        tracking_num = '0;
        timestamp = '0;
        order_ref_num = '0;
        buy_sell = 1'b0;
        shares = '0;
        stock = '0;
        price = '0;

        case (msg_type)
            "A": begin  // N = 35
                stock_locate  = order[279:264];
                tracking_num  = order[263:248];
                timestamp     = order[247:200];
                order_ref_num = order[199:136];
                buy_sell      = (order[135:128] == "B");
                shares        = order[127:96];
                stock         = order[95:32];
                price         = order[31:0];
            end
            "E": begin  // N = 30
                stock_locate  = order[239:224];
                tracking_num  = order[223:208];
                timestamp     = order[207:160];
                order_ref_num = order[159:96];
                shares        = order[95:64];     // executed shares
                // match number = order[63:0] (not needed by the book)
            end
            "X": begin  // N = 22
                stock_locate    = order[175:160];
                tracking_num    = order[159:144];
                timestamp       = order[143:96];
                order_ref_num   = order[95:32];
                shares = order[31:0];
            end
            "D": begin  // N = 18
                stock_locate  = order[143:128];
                tracking_num  = order[127:112];
                timestamp     = order[111:64];
                order_ref_num = order[63:0];
            end
            default: begin
                stock_locate = '0; 
                tracking_num = '0;
                timestamp = '0;
                order_ref_num = '0;
                buy_sell = 1'b0;
                shares = '0;
                stock = '0;
                price = '0;
            end
        endcase
    end

endmodule
