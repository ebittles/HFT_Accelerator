module tree_node #(
    parameter IDX_W = 9,
    parameter PREFER_HIGH = 1
)(
    input logic l_valid,
    input logic r_valid,
    input logic [IDX_W-1:0] l_idx,
    input logic [IDX_W-1:0] r_idx,
    output logic out_valid,
    output logic [IDX_W-1:0] out_idx
);

    assign out_valid = l_valid | r_valid;
    assign out_idx = PREFER_HIGH ? (r_valid ? r_idx : l_idx) : (l_valid ? l_idx : r_idx);

endmodule
