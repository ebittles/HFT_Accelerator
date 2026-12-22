module id_table #(
    parameter ID_W = 64,
    parameter ADDR_W = 12,
    parameter SIZE = 1 << ADDR_W,
    parameter IDX_W = 9,
    parameter QTY_W = 32
)(
    input logic clk,
    input logic rst,    // unused 

    input logic [ID_W-1:0] id_i,    // one address for read and write so can't do both in one cycle
    input logic [IDX_W-1:0] idx_i,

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

    logic [ADDR_W-1:0] addr;
    entry_t wr_entry;
    entry_t rd_q;

    assign addr = id_i[ADDR_W-1:0];

    assign wr_entry.valid = !delete_i;
    assign wr_entry.b_s   = b_s_i;
    assign wr_entry.idx   = idx_i;
    assign wr_entry.qty   = qty_i;

    // synthesis translate_off
    initial begin
        for (int i = 0; i < SIZE; i++) begin
            order_table[i] = '0;
        end
    end
    // synthesis translate_on


    always_ff @(posedge clk) begin
        if (w_en && !rd_en) order_table[addr] <= wr_entry;
        if (rd_en) rd_q <= order_table[addr];
    end

    assign valid_o = rd_q.valid;
    assign b_s_o = rd_q.b_s;
    assign idx_o = rd_q.idx;
    assign qty_o = rd_q.qty;

endmodule
