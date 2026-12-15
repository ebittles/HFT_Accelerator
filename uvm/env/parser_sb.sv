`uvm_analysis_imp_decl(_parser_item)

class parser_sb extends uvm_scoreboard;

    uvm_analysis_imp_parser_item #(parser_seq_item, parser_sb) sb_parser_collected_port;

    `uvm_component_utils(parser_sb)

    function new (string name, uvm_component parent);
        super.new(name, parent);
        sb_parser_collected_port = new("sb_parser_collected_port", this);
    endfunction

    int num_in, num_correct, num_incorrect;

    localparam int ADD_ORDER_LEN = 36;

    // Reads len bytes as big endian int
    function automatic bit [63:0] be_field(byte unsigned raw_bytes[], int offset, int len);
        bit [63:0] v = '0;
        for (int i = 0; i < len; i++)
            v = {v[55:0], raw_bytes[offset + i]};
        return v;
    endfunction : be_field

    function automatic void check_field(string name, bit [63:0] got, bit [63:0] exp, ref bit ok);
        if (got !== exp) begin
            `uvm_error(get_type_name(), $sformatf("%s mismatch: got 0x%0h, expected 0x%0h", name, got, exp))
            ok = 0;
        end
    endfunction : check_field

    function automatic bit compare_parser_golden(byte unsigned raw_bytes[], parser_seq_item tr);
        bit ok = 1;
        bit exp_complete;

        // pulse msg complete for add orders only right now
        exp_complete = (raw_bytes.size() == ADD_ORDER_LEN) && (raw_bytes[0] == "A");

        if (tr.msg_complete != exp_complete) begin
            if (raw_bytes.size() == 0)
                `uvm_error(get_type_name(), "msg_complete fired with no message on the input")
            else
                `uvm_error(get_type_name(), $sformatf("msg_complete=%0b but expected %0b for type '%s' (len %0d)",
                           tr.msg_complete, exp_complete, raw_bytes[0], raw_bytes.size()))
            return 0;
        end

        // Message DUT is supposed to skip
        if (!exp_complete) return 1;

        // Offsets from ITCH 5.0 Add Order table.
        check_field("stock_locate",  tr.stock_locate,  be_field(raw_bytes,  1, 2), ok);
        check_field("tracking_num",  tr.tracking_num,  be_field(raw_bytes,  3, 2), ok);
        check_field("timestamp",     tr.timestamp,     be_field(raw_bytes,  5, 6), ok);
        check_field("order_ref_num", tr.order_ref_num, be_field(raw_bytes, 11, 8), ok);
        check_field("buy_sell",      tr.buy_sell,      (raw_bytes[19] == "B"),    ok);
        check_field("shares",        tr.shares,        be_field(raw_bytes, 20, 4), ok);
        check_field("stock",         tr.stock,         be_field(raw_bytes, 24, 8), ok);
        check_field("price",         tr.price,         be_field(raw_bytes, 32, 4), ok);

        return ok;
    endfunction : compare_parser_golden

    virtual function void write_parser_item(parser_seq_item tr);
        num_in++;
        if (compare_parser_golden(tr.raw_bytes, tr)) begin
            num_correct++;
            `uvm_info(get_type_name(), $sformatf("PASS msg #%0d type '%s'", num_in,
                      (tr.raw_bytes.size() > 0) ? tr.raw_bytes[0] : 8'h3F), UVM_HIGH)
        end else begin
            num_incorrect++;
        end
    endfunction : write_parser_item

    virtual function void report_phase(uvm_phase phase);
        `uvm_info(get_type_name(), $sformatf("Report:\n\n   Scoreboard: Simulation Statistics \n     Num In:   %0d     Num Correct: %0d\n     Num Incorrect: %0d\n", num_in, num_correct, num_incorrect), UVM_LOW)
        if (num_incorrect > 0)
            `uvm_error(get_type_name(), "Status:\n\nSimulation FAILED\n")
        else
            `uvm_info(get_type_name(), "Status:\n\nSimulation PASSED\n", UVM_NONE)
    endfunction : report_phase

endclass : parser_sb
