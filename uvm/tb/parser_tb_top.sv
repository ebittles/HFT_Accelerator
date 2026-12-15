module parser_tb_top;

timeunit 1ns;
timeprecision 100ps;

    import uvm_pkg::*;
    import parser_pkg::*;
    `include "uvm_macros.svh";

    logic clk = 0;
    always #5ns clk = ~clk;

    parser_if if_p(clk);
    rst_if if_r(clk);
    parser dut(
        .clk(clk),
        .rst(if_r.rst_i),
        .byte_in(if_p.byte_in),
        .byte_in_vld(if_p.byte_in_vld),
        .msg_complete(if_p.msg_complete),

        .stock_locate(if_p.stock_locate),
        .tracking_num(if_p.tracking_num),
        .timestamp(if_p.timestamp),
        .order_ref_num(if_p.order_ref_num),
        
        .buy_sell(if_p.buy_sell),
        .shares(if_p.shares),
        .stock(if_p.stock),
        .price(if_p.price),
        
        .canceled_shares(if_p.canceled_shares)
    );

    initial begin
        uvm_config_db #(virtual parser_if)::set(uvm_root::get(), "*", "vif", if_p);
        uvm_config_db #(virtual rst_if)::set(uvm_root::get(), "*", "rst_vif", if_r);
        run_test();
    end

    initial begin
        if_r.rst_i = 1'b1;
        repeat (5) @(posedge clk);
        if_r.rst_i = 1'b0;
    end

endmodule : parser_tb_top