module price_to_index (
    input logic valid,
    input logic[31:0] price,

    output logic[31:0] index // check size
)