module book_top #(
    parameter int ID_W = 64, ADDR_W = 12, IDX_W = 9, QTY_W = 32, PRICE_W = 32,
    parameter int MIN_PRICE = 1400000, MAX_PRICE = 1450000, TICK_S = 100,
    parameter logic [15:0] TARGET_LOCATE = 16'd1,
    parameter int MAX_SWEEP = 5
)(
    input logic clk,
    input logic rst,

    input logic msg_valid,
    input logic [7:0] msg_type,
    input logic [15:0] stock_locate,
    input logic [ID_W-1:0] order_ref_num,
    input logic buy_sell,
    input logic [QTY_W-1:0] shares,
    input logic [PRICE_W-1:0] price,

    output logic best_bid_valid, best_ask_valid,
    output logic [PRICE_W-1:0] best_bid_price, best_ask_price,

    // order entry: IOC limit order 
    input logic oe_valid,
    input logic oe_buy_sell,
    input logic [QTY_W-1:0] oe_qty,
    input logic [PRICE_W-1:0] oe_limit,
    output logic oe_rdy,
    output logic fill_valid,
    output logic [PRICE_W-1:0] fill_price,
    output logic [QTY_W-1:0] fill_qty,
    output logic match_done,
    output logic [QTY_W-1:0] match_unfilled
);
    // curent regs
    logic [7:0] msg_type_r;
    reg [15:0] stock_locate_r;
    logic [ID_W-1:0] order_ref_num_r;
    logic buy_sell_r;
    logic [QTY_W-1:0] shares_r;
    logic [PRICE_W-1:0] price_r;
    logic [IDX_W-1:0] idx_r;
    logic [QTY_W-1:0] order_qty_r;
    logic [QTY_W-1:0] removed_r;

    // pending regs 
    logic itch_pend;
    logic [7:0] p_type;
    logic [15:0] p_stock;
    logic [ID_W-1:0] p_ref;
    logic p_bs;
    logic [QTY_W-1:0] p_shares;
    logic [PRICE_W-1:0] p_price;
    logic [IDX_W-1:0] p_idx;
    logic p_idx_in_rg;
    logic itch_overflow;

    // order regs
    logic oe_pend;
    logic oe_bs_r;
    logic [QTY_W-1:0] oe_qty_r;
    logic [IDX_W-1:0] oe_limit_idx_r;
    logic oe_never_r;          
    logic [IDX_W-1:0] oe_lm_idx;
    logic oe_below;
    logic oe_above;

    localparam logic [IDX_W-1:0] LAST_IDX = IDX_W'((MAX_PRICE - MIN_PRICE) / TICK_S);
    logic [7:0] levels_r;        

    // matching conditions
    logic m_cross;                  
    logic m_go;                     
    logic [QTY_W-1:0] m_lvl;       
    logic [QTY_W-1:0] m_fill;     

    logic best_bid_v_r;
    logic best_ask_v_r;
    logic [IDX_W-1:0] best_bid_idx_r;
    logic [IDX_W-1:0] best_ask_idx_r;

    assign best_bid_valid = best_bid_v_r;
    assign best_ask_valid = best_ask_v_r;
    assign best_bid_price = MIN_PRICE + best_bid_idx_r*TICK_S;
    assign best_ask_price = MIN_PRICE + best_ask_idx_r*TICK_S;


    price_to_idx #(
        .PRICE_W (PRICE_W),
        .IDX_W (IDX_W),
        .MIN_PRICE(MIN_PRICE),
        .MAX_PRICE(MAX_PRICE),
        .TICK_S (TICK_S)
    ) pti (
        .price_i(p_price),
        .idx_o(p_idx),
        .below_order(),
        .above_order(),
        .idx_in_range(p_idx_in_rg)
    );

    price_to_idx #(
        .PRICE_W (PRICE_W),
        .IDX_W (IDX_W),
        .MIN_PRICE(MIN_PRICE),
        .MAX_PRICE(MAX_PRICE),
        .TICK_S (TICK_S)
    ) pti_oe (
        .price_i(oe_limit),
        .idx_o(oe_lm_idx),
        .below_order(oe_below),
        .above_order(oe_above),
        .idx_in_range()
    );

    logic id_table_rd_en;
    logic id_table_valid_o;
    logic id_table_b_s_o;
    logic [QTY_W-1:0] id_table_qty_o;
    logic [IDX_W-1:0] id_table_idx_o;
    logic id_table_w_en;
    logic id_table_del_i;
    logic [QTY_W-1:0] id_table_shares_i;
    logic [ID_W-1:0] id_table_id_i;

    id_table #(
        .ID_W (ID_W),
        .ADDR_W(ADDR_W),
        .IDX_W (IDX_W),
        .QTY_W (QTY_W)
    ) idt (
        .clk(clk),
        .rst(rst),
        .id_i(id_table_id_i),
        .idx_i(idx_r),
        .rd_en(id_table_rd_en),
        .valid_o(id_table_valid_o),
        .b_s_o(id_table_b_s_o),
        .qty_o(id_table_qty_o),
        .idx_o(id_table_idx_o),
        .w_en(id_table_w_en),
        .qty_i(id_table_shares_i),
        .b_s_i(buy_sell_r),
        .delete_i(id_table_del_i)
    );

    logic bid_lad_rd_en;
    logic [IDX_W-1:0] bid_lad_idx;
    logic [QTY_W-1:0] bid_lad_qty_rd_o;
    logic bid_lad_w_en;
    logic [QTY_W-1:0] bid_lad_qty_w_i;


    price_ladder #(
        .SIZE(1 << IDX_W),
        .IDX_W(IDX_W),
        .QTY_W(QTY_W)
    ) bid_lad (
        .clk(clk),
        .rst(rst),
        .rd_en(bid_lad_rd_en),
        .rd_idx(idx_r),
        .rd_qty(bid_lad_qty_rd_o),
        .w_en(bid_lad_w_en),
        .w_idx(idx_r),
        .w_qty(bid_lad_qty_w_i)
    );

    logic bt_update;
    logic bt_upd_valid_i;

    reduction_tree #(
        .IDX_W(IDX_W),
        .PREFER_HIGH(1)
    ) bid_tree (
        .clk(clk),
        .rst(rst),
        .update_tree(bt_update),
        .upd_idx_i(idx_r),
        .upd_valid_i(bt_upd_valid_i),
        .best_valid_o(best_bid_v_r),
        .best_idx_o(best_bid_idx_r)
    );

    logic ask_lad_rd_en;
    logic [QTY_W-1:0] ask_lad_qty_rd_o;
    logic ask_lad_w_en;
    logic [QTY_W-1:0] ask_lad_qty_w_i;

    price_ladder #(
        .SIZE (1 << IDX_W),
        .IDX_W(IDX_W),
        .QTY_W(QTY_W)
    ) ask_lad (
        .clk(clk),
        .rst(rst),
        .rd_en(ask_lad_rd_en),
        .rd_idx(idx_r),
        .rd_qty(ask_lad_qty_rd_o),
        .w_en(ask_lad_w_en),
        .w_idx(idx_r),
        .w_qty(ask_lad_qty_w_i)
    );  


    logic at_update;
    logic at_upd_valid_i;

    reduction_tree #(
        .IDX_W      (IDX_W),
        .PREFER_HIGH(0)
    ) ask_tree (
        .clk(clk),
        .rst(rst),
        .update_tree(at_update),
        .upd_idx_i(idx_r),
        .upd_valid_i(at_upd_valid_i),
        .best_valid_o(best_ask_v_r),
        .best_idx_o(best_ask_idx_r)
    );

    typedef enum logic[2:0] {IDLE, LOOKUP, READ_BOOK, WRITE_BOOK, M_CHECK, M_READ, M_WRITE} state_t;
    state_t state;


    assign m_cross = !oe_never_r &&
                     (oe_bs_r ? (best_ask_v_r && best_ask_idx_r <= oe_limit_idx_r)
                              : (best_bid_v_r && best_bid_idx_r >= oe_limit_idx_r));
    assign m_go = m_cross && (oe_qty_r != 0) && (levels_r < MAX_SWEEP);

    assign m_lvl = oe_bs_r ? ask_lad_qty_rd_o : bid_lad_qty_rd_o;
    assign m_fill = (oe_qty_r < m_lvl) ? oe_qty_r : m_lvl;

    assign oe_rdy = !oe_pend;
    assign fill_valid = (state == M_WRITE);
    assign fill_price = PRICE_W'(MIN_PRICE + idx_r*TICK_S);
    assign fill_qty = m_fill;
    assign match_done = (state == M_CHECK) && !m_go;
    assign match_unfilled = oe_qty_r;

    always_ff @(posedge clk) begin
        if (rst) begin
            oe_pend <= 1'b0;
            oe_bs_r <= 1'b0;
            oe_qty_r <= '0;
            oe_limit_idx_r <= '0;
            oe_never_r <= 1'b0;
        end else begin
            if (oe_valid && oe_rdy) begin
                oe_pend <= 1'b1;
                oe_bs_r <= oe_buy_sell;
                oe_qty_r <= oe_qty;
                // limit outside the window:
                //   buy  above MAX -> every ask reachable (LAST_IDX)   buy  below MIN -> never
                //   sell below MIN -> every bid reachable (0)          sell above MAX -> never
                oe_limit_idx_r <= oe_above ? LAST_IDX :
                                  oe_below ? '0       : oe_lm_idx;
                oe_never_r <= oe_buy_sell ? oe_below : oe_above;
            end else if (match_done) begin
                oe_pend <= 1'b0;
            end else if (state == M_WRITE) begin
                oe_qty_r <= oe_qty_r - m_fill;
            end
        end
    end

    assign id_table_id_i = (state == IDLE) ? p_ref : order_ref_num_r;

    logic is_removal;
    assign is_removal = itch_pend && (p_type == "E" || p_type == "X" || p_type == "D");

    always_ff @(posedge clk) begin
        if (rst) begin
            itch_pend <= '0; 
            itch_overflow <= '0;
        end 
        else begin
            if (msg_valid && stock_locate == TARGET_LOCATE) begin
                itch_pend <= 1'b1;
                p_type <= msg_type;
                p_stock <= stock_locate;
                p_ref <= order_ref_num;
                p_bs <= buy_sell;
                p_shares <= shares;
                p_price <= price;
                if (itch_pend) itch_overflow <= 1'b1;
            end else if (state == IDLE && itch_pend) itch_pend <= '0;
        end
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            state <= IDLE;

            msg_type_r <= '0;
            stock_locate_r <= '0;
            order_ref_num_r <= '0;
            buy_sell_r <= '0;
            shares_r <= '0;
            price_r <= '0;
            idx_r <= '0;
            order_qty_r <= '0;
            removed_r <= '0;
            levels_r <= '0;
        end else begin
            case (state)
                IDLE: begin
                    if (itch_pend) begin
                        msg_type_r <= p_type;
                        stock_locate_r <= p_stock;
                        order_ref_num_r <= p_ref;
                        if (p_type == "A" && p_idx_in_rg) begin
                            buy_sell_r <= p_bs;
                            shares_r <= p_shares;
                            price_r <= p_price;
                            idx_r <= p_idx;
                            state <= READ_BOOK;
                        end else if (is_removal) begin
                            shares_r <= p_shares;
                            state <= LOOKUP;
                        end
                    end else if (oe_pend) begin    
                        levels_r <= '0;
                        state <= M_CHECK;
                    end else state <= IDLE;
                end
                M_CHECK: begin
                    if (m_go) begin
                        idx_r <= oe_bs_r ? best_ask_idx_r : best_bid_idx_r;
                        state <= M_READ;
                    end else begin
                        state <= IDLE;            
                    end
                end
                M_READ: begin
                    state <= M_WRITE;
                end
                M_WRITE: begin
                    levels_r <= levels_r + 1'b1;
                    state <= M_CHECK;             
                end
                LOOKUP: begin
                    if (!id_table_valid_o) begin
                        state <= IDLE;
                    end else begin
                        idx_r <= id_table_idx_o; 
                        buy_sell_r <= id_table_b_s_o;
                        order_qty_r <= id_table_qty_o;
                        if (msg_type_r == "D" || shares_r >= id_table_qty_o)
                            removed_r <= id_table_qty_o;
                        else
                            removed_r <= shares_r;
                        state <= READ_BOOK;
                    end
                end
                READ_BOOK: begin
                    state <= WRITE_BOOK;
                end
                WRITE_BOOK: begin
                    state <= IDLE;
                end
                default: state <= IDLE;
            endcase
        end
    end

    always_comb begin
        id_table_rd_en = 1'b0;
        id_table_w_en = 1'b0;
        id_table_del_i = 1'b0;
        id_table_shares_i = '0;

        bid_lad_rd_en = 1'b0;
        bid_lad_w_en = 1'b0;
        bid_lad_qty_w_i = '0;
        ask_lad_rd_en = 1'b0;
        ask_lad_w_en = 1'b0;
        ask_lad_qty_w_i = '0;

        bt_update = 1'b0;
        bt_upd_valid_i = 1'b0;
        at_update = 1'b0;
        at_upd_valid_i = 1'b0;

        case (state)
            IDLE: begin
                id_table_rd_en = is_removal;
            end
            READ_BOOK: begin
                if (buy_sell_r == 1) bid_lad_rd_en = 1'b1;
                else ask_lad_rd_en = 1'b1;
            end
            WRITE_BOOK: begin
                if (msg_type_r == "A") begin
                    id_table_w_en = 1'b1;
                    id_table_shares_i = shares_r;
                    id_table_del_i = 1'b0;
                    if (buy_sell_r == 1) begin
                        bid_lad_w_en = 1'b1;
                        bid_lad_qty_w_i = bid_lad_qty_rd_o + shares_r;
                        if (bid_lad_qty_rd_o == 0) begin
                            bt_update = 1'b1;
                            bt_upd_valid_i = 1'b1;
                        end
                    end else begin
                        ask_lad_w_en = 1'b1;
                        ask_lad_qty_w_i = ask_lad_qty_rd_o + shares_r;
                        if (ask_lad_qty_rd_o == 0) begin
                            at_update = 1'b1;
                            at_upd_valid_i = 1'b1;
                        end
                    end
                end else begin
                    id_table_w_en = 1'b1;
                    id_table_shares_i = order_qty_r - removed_r;
                    id_table_del_i = (order_qty_r == removed_r);
                    if (buy_sell_r == 1) begin
                        bid_lad_w_en = 1'b1;
                        bid_lad_qty_w_i = (bid_lad_qty_rd_o > removed_r) ? bid_lad_qty_rd_o - removed_r : '0;
                        if (bid_lad_qty_rd_o <= removed_r) begin
                            bt_update = 1'b1;
                            bt_upd_valid_i = 1'b0;
                        end
                    end else begin
                        ask_lad_w_en = 1'b1;
                        ask_lad_qty_w_i = (ask_lad_qty_rd_o > removed_r) ? ask_lad_qty_rd_o - removed_r : '0;
                        if (ask_lad_qty_rd_o <= removed_r) begin
                            at_update = 1'b1;
                            at_upd_valid_i = 1'b0;
                        end
                    end
                end
            end
            M_READ: begin
                if (oe_bs_r) ask_lad_rd_en = 1'b1;
                else bid_lad_rd_en = 1'b1;
            end
            M_WRITE: begin
                if (oe_bs_r) begin
                    ask_lad_w_en = 1'b1;
                    ask_lad_qty_w_i = m_lvl - m_fill;
                    if (m_lvl == m_fill) begin
                        at_update = 1'b1;
                        at_upd_valid_i = 1'b0;
                    end
                end else begin
                    bid_lad_w_en = 1'b1;
                    bid_lad_qty_w_i = m_lvl - m_fill;
                    if (m_lvl == m_fill) begin
                        bt_update = 1'b1;
                        bt_upd_valid_i = 1'b0;
                    end
                end
            end
            default: ;
        endcase
    end


endmodule