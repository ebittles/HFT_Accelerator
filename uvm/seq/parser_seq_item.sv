class parser_seq_item extends uvm_sequence_item;

    rand byte unsigned msg_type;
    rand bit [15:0] stock_locate;
    rand bit [15:0] tracking_num;
    rand bit [47:0] timestamp;
    rand bit [63:0] order_ref_num;
    rand byte unsigned packet[];

    byte unsigned raw_bytes[];

    bit msg_complete;
    bit buy_sell;
    bit [31:0] shares;
    bit [63:0] stock;
    bit [31:0] price;

    `uvm_object_utils_begin(parser_seq_item)
        `uvm_field_int(msg_type, UVM_ALL_ON)
        `uvm_field_int(stock_locate, UVM_ALL_ON)
        `uvm_field_int(tracking_num, UVM_ALL_ON)
        `uvm_field_int(timestamp, UVM_ALL_ON)
        `uvm_field_int(order_ref_num, UVM_ALL_ON)
        `uvm_field_array_int(raw_bytes, UVM_ALL_ON)
    `uvm_object_utils_end

    constraint msg_format {
        msg_type inside {"S", "A", "E", "X"};

        if (msg_type == "S") packet.size() == 1; 
        if (msg_type == "A") packet.size() == 25;
        if (msg_type == "E") packet.size() == 20;
        if (msg_type == "X") packet.size() == 12;
    }

    function void randomize_pack();
        bit [15:0] msg_len = 16'(11 + packet.size());
        raw_bytes = new[2 + msg_len];

        {raw_bytes[0], raw_bytes[1]} = msg_len;

        raw_bytes[2] = msg_type;
        {raw_bytes[3], raw_bytes[4]} = stock_locate;
        {raw_bytes[5], raw_bytes[6]} = tracking_num;
        {raw_bytes[7], raw_bytes[8], raw_bytes[9], raw_bytes[10], raw_bytes[11], raw_bytes[12]} = timestamp;

        foreach (packet[i]) begin
            raw_bytes[13 + i] = packet[i];
        end
    endfunction : randomize_pack


    function void post_randomize();
        randomize_pack();
    endfunction : post_randomize

    // add contraints for order reference num, buy/sell, shares, stock, and price and order_ref_number

endclass : parser_seq_item