module id_table #(
    parameter ID_W = 64,
    parameter ADDR_W = 12,
    parameter SIZE = 1 << ADDR_W,
    parameter IDX_W = 9,
    parameter QTY_W = 32
)(
    input logic clk,
    input logic rst,

    input logic [ID_W-1:0] id_i, // one input so cant read and write in the same cycle for now
    input logic [IDX_W-1:0] idx_i, // move ts

    input logic rd_en,
    output logic valid_o,
    output logic b_s_o,
    output logic [QTY_W-1:0] qty_o,
    output logic [IDX_W-1:0] idx_o,

    input logic w_en,
    input logic [QTY_W-1:0] qty_i,
    input logic b_s_i,
    input logic delete_i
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
            b_s_o <= 'b0;
        end else begin
            if (rd_en) begin
                {valid_o, b_s_o, idx_o, qty_o} <= order_table[id_i[ADDR_W-1:0]];
            end else begin
                valid_o <= 'b0;
                if (w_en) begin
                    order_table[id_i[ADDR_W-1:0]] <= '{
                        valid: delete_i ? '0 : 1'b1,
                        b_s: b_s_i,
                        idx: idx_i,
                        qty: qty_i
                    };
                end
            end
        end
    end

endmodule