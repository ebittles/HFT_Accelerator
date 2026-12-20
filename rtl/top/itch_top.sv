module itch_top #(
    parameter int ID_W = 64, ADDR_W = 12, IDX_W = 9, QTY_W = 32, PRICE_W = 32,
    parameter int MIN_PRICE = 1400000, MAX_PRICE = 1450000, TICK_S = 100,
    parameter logic [15:0] TARGET_LOCATE = 16'd1,
    parameter int MAX_SWEEP = 5
)(
    input logic clk,
    input logic rst,

    input logic [7:0] byte_in,
    input logic byte_in_valid,

    output logic best_bid_valid, best_ask_valid,
    output logic [PRICE_W-1:0] best_bid_price, best_ask_price,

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

    logic msg_complete;
    logic [7:0] msg_type;
    logic [15:0] stock_locate;
    logic [63:0] order_ref_num;
    logic buy_sell;
    logic [31:0] shares;
    logic [31:0] price;

    logic [15:0] tracking_num;
    logic [47:0] timestamp;
    logic [63:0] stock;

    parser u_parser (
        .clk(clk),
        .rst(rst),
        .byte_in(byte_in),
        .byte_in_vld(byte_in_valid),
        .msg_complete(msg_complete),
        .stock_locate(stock_locate),
        .tracking_num(tracking_num),
        .timestamp(timestamp),
        .order_ref_num(order_ref_num),
        .msg_type_o(msg_type),
        .buy_sell(buy_sell),
        .shares(shares),
        .stock(stock),
        .price(price)
    );

    book_top #(
        .ID_W(ID_W), .ADDR_W(ADDR_W), .IDX_W(IDX_W), .QTY_W(QTY_W), .PRICE_W(PRICE_W),
        .MIN_PRICE(MIN_PRICE), .MAX_PRICE(MAX_PRICE), .TICK_S(TICK_S),
        .TARGET_LOCATE(TARGET_LOCATE), .MAX_SWEEP(MAX_SWEEP)
    ) u_book (
        .clk(clk),
        .rst(rst),

        .msg_valid(msg_complete),
        .msg_type(msg_type),
        .stock_locate(stock_locate),
        .order_ref_num(ID_W'(order_ref_num)),
        .buy_sell(buy_sell),
        .shares(QTY_W'(shares)),
        .price(PRICE_W'(price)),

        .best_bid_valid(best_bid_valid),
        .best_ask_valid(best_ask_valid),
        .best_bid_price(best_bid_price),
        .best_ask_price(best_ask_price),

        .oe_valid(oe_valid),
        .oe_buy_sell(oe_buy_sell),
        .oe_qty(oe_qty),
        .oe_limit(oe_limit),
        .oe_rdy(oe_rdy),
        .fill_valid(fill_valid),
        .fill_price(fill_price),
        .fill_qty(fill_qty),
        .match_done(match_done),
        .match_unfilled(match_unfilled)
    );

endmodule
