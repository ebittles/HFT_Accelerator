module price_to_idx #(
    parameter PRICE_W = 32,
    parameter IDX_W = 9,
    parameter MIN_PRICE = 1400000,
    parameter MAX_PRICE = 1450000,
    parameter TICK_S = 100
)(
    input logic [PRICE_W-1:0] price_i,
    output logic [IDX_W-1:0] idx_o,
    output logic below_order,
    output logic above_order,
    output logic idx_in_range
);
    localparam int OFFSET = $clog2(MAX_PRICE-MIN_PRICE + 1);
    
    logic [OFFSET-1:0] offset;
    logic [39:0] temp;

    assign below_order = price_i < MIN_PRICE;
    assign above_order = price_i > MAX_PRICE;
    assign idx_in_range = !below_order && !above_order;
    assign offset = OFFSET'(price_i - MIN_PRICE);
    assign temp = offset * 18'd167773;
    assign idx_o = IDX_W'(temp >> 24); // hardwared in TICK_S does nothing as of now


endmodule 