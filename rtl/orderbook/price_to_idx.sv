module price_to_idx #(
    parameter PRICE_W = 32,
    parameter IDX_W = 9,
    parameter MIN_PRICE = 1400000,
    parameter MAX_PRICE = 1450000,
    parameter TICK_S = 100
)(
    input logic [PRICE_W-1:0] price_i,
    output logic [IDX_W-1:0] idx_o,
    output logic idx_in_range
);
    localparam int OFFSET = $clog2(MAX_PRICE-MIN_PRICE + 1);
    
    logic [OFFSET-1:0] offset;

    assign idx_in_range = ((price_i <= MAX_PRICE) && (price_i >= MIN_PRICE)) ? 1 : 0;
    assign offset = OFFSET'(price_i - MIN_PRICE);
    assign idx_o = IDX_W'(offset / TICK_S);


endmodule 