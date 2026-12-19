module id_table #(
    parameter ID_W = 64,
    parameter ADDR_W = 12,
    parameter SIZE = 1 << ADDR_W,
    parameter IDX_W = 9,
    parameter QTY_W = 32
)(
    input logic clk,
    input logic rst,

    input logic [ID_W-1:0] id_i, // one input so cant read and write in the same cycle 
    input logic [IDX_W-1:0] idx_i,

    input logic rd_en,
    output logic valid_o,
    output logic b_s_o,
    output logic [QTY_W-1:0] qty_o,
    output logic [IDX_W-1:0] idx_o,

    input logic w_en,
    input logic [QTY_W-1:0] qty_i,
    input logic b_s_i,
    output logic update_tree
);

    typedef struct packed {
        logic valid;
        logic b_s;
        logic [IDX_W-1:0] idx;
        logic [QTY_W-1:0] qty;
    } entry_t;

    entry_t order_table [SIZE-1:0];

    initial begin
        for (int i = 0; i < SIZE; i++) begin
            order_table[i] = '0;
        end
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            valid_o <= 'b0;
            qty_o <= 'b0;
            idx_o <= 'b0;
            update_tree <= 'b0;
        end else begin
            if (rd_en) begin
                {valid_o, b_s_o, idx_o, qty_o} <= order_table[idx_i];
            end else if (w_en) begin
                order_table[idx_i] <= '{
                    valid: 1'b1,
                    b_s: b_s_i,
                    idx: idx_i,
                    qty: qty_i
                };
                if (order_table[idx_i].valid == '0) begin
                    update_tree <= 1'b1;
                end else if (order_table[idx_i].qty + qty_i == '0) begin
                    update_tree <= 1'b1;
                end else begin
                    update_tree <= '0;
                end
            end
        end
    end

endmodule