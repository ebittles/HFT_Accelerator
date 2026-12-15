interface parser_if(input logic clk_i);
timeunit 1ns;
timeprecision 100ps;

    logic[7:0] byte_in;
    logic byte_in_vld;

    logic msg_complete;
    
    logic[15:0] stock_locate;
    logic[15:0] tracking_num;
    logic[47:0] timestamp;
    logic[63:0] order_ref_num;

    // add order
    logic buy_sell;
    logic[31:0] shares;
    logic[63:0] stock;
    logic[31:0] price;

    // cancel order
    logic[31:0] canceled_shares;


endinterface : parser_if