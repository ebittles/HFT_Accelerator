module price_ladder #(
    parameter SIZE = 512,
    parameter IDX_W = 9,
    parameter QTY_W = 32
)(
    input logic clk,
    input logic rst,

    input logic rd_en,
    input logic [IDX_W-1:0] rd_idx,
    output logic [QTY_W-1:0] rd_qty,

    input logic w_en,
    input logic [IDX_W-1:0] w_idx,
    input logic [QTY_W-1:0] w_qty
);

    logic [QTY_W-1:0] ladder [SIZE];

    // synthesis translate_off
    initial begin
        for (int i = 0; i < SIZE; i++) begin
            ladder[i] = '0;
        end
    end
    // synthesis translate_on

    always_ff @(posedge clk) begin
        if (rd_en) rd_qty <= ladder[rd_idx];
        if (w_en) ladder[w_idx] <= w_qty;
    end

endmodule