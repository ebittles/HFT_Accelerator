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

    // add order
    output logic buy_sell,
    output logic[31:0] shares,
    output logic[63:0] stock,
    output logic[31:0] price,

    // cancel order
    output logic[31:0] canceled_shares
);

    localparam ADD_ORDER_LEN = 35;

    logic[15:0] msg_len;
    logic[ADD_ORDER_LEN*8-1:0] add_order;
    logic[15:0] count;
    logic[7:0] msg_type;

    typedef enum logic[1:0] {LEN_H, LEN_L, BODY} state_t;
    state_t state;

    assign price = add_order[31:0];
    assign stock = add_order[95:32];
    assign shares = add_order[127:96];
    assign buy_sell = (add_order[135:128] == "B");
    assign order_ref_num = add_order[199:136];
    assign timestamp = add_order[247:200];
    assign tracking_num = add_order[263:248];
    assign stock_locate = add_order[279:264];

    always_ff @(posedge clk) begin
        msg_complete <= 1'b0;
        if (rst) begin
            msg_complete <= 'b0;
            canceled_shares <= 'b0;
            msg_len <= 'b0;
            add_order <= 'b0;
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
                            add_order <= {add_order[(ADD_ORDER_LEN-1)*8-1:0], byte_in};
                            count <= count + 1'b1;
                            if (count == msg_len - 1) begin
                                state <= LEN_H;
                                count <= 'b0;
                                if (msg_type == "A" && msg_len == 16'd36) begin
                                    msg_complete <= 1'b1;
                                end
                            end
                        end
                    end
                    default: state <= LEN_H;
                endcase
            end
        end
    end
endmodule