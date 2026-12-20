module reduction_tree #(
    parameter IDX_W = 9,
    parameter PREFER_HIGH = 1
    // parameter PIPE_EVERY = 1
) (
    input logic clk,
    input logic rst,

    input logic update_tree,
    input logic [IDX_W-1:0] upd_idx_i,
    input logic upd_valid_i,
    output logic best_valid_o,
    output logic [IDX_W-1:0] best_idx_o
);

    localparam int LEAVES = 1 << IDX_W;
    localparam int LEVELS = IDX_W;

    logic node_valid [1:2*LEAVES-1];
    logic [IDX_W-1:0] node_idx [ 1:2*LEAVES-1];
    logic [LEAVES-1:0] leaf_valid;

    always_ff @(posedge clk) begin
        if (rst) begin
            leaf_valid <= '0;
        end else if (update_tree) begin
            leaf_valid[upd_idx_i] <= upd_valid_i;
        end
    end

    genvar i, j, k;
    generate
        for (i=0; i<LEVELS; i++) begin : tree_stage          
            localparam int NODES = 1 << i;
            for (j=0; j<NODES; j++) begin : tree_node_lvl
                localparam int T_IDX = NODES + j;
                tree_node #(
                    .IDX_W(IDX_W),
                    .PREFER_HIGH(PREFER_HIGH)
                    ) u_node (
                    .l_valid(node_valid[2*T_IDX]),
                    .r_valid(node_valid[2*T_IDX+1]),
                    .l_idx(node_idx[2*T_IDX]),
                    .r_idx(node_idx[2*T_IDX+1]),
                    .out_valid(node_valid[T_IDX]),
                    .out_idx(node_idx[T_IDX])
                );
            end
        end
        for (k=0; k<LEAVES; k++) begin : leaves
            assign node_valid[LEAVES + k] = leaf_valid[k];
            assign node_idx[LEAVES + k] = IDX_W'(k);
        end
    endgenerate

    assign best_valid_o = node_valid[1];
    assign best_idx_o = node_idx[1];

    
endmodule  
