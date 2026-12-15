class parser_monitor extends uvm_monitor;

    `uvm_component_utils(parser_monitor)

    virtual interface parser_if vif;
    virtual interface rst_if rst_vif;
    parser_seq_item collected_data;

    uvm_analysis_port #(parser_seq_item) item_collected_port;

    typedef enum {MON_LEN_H, MON_LEN_L, MON_BODY} mon_state_t;

    function new (string name, uvm_component parent);
      super.new(name, parent);
    endfunction : new

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        item_collected_port = new("item_collected_port", this);
    endfunction : build_phase

    function void connect_phase(uvm_phase phase);
        if(!uvm_config_db#(virtual parser_if)::get(this, "", "vif", vif)) begin
            `uvm_error(get_type_name(), "Didn't get handle to parser vif");
        end
        if(!uvm_config_db#(virtual rst_if)::get(this, "", "rst_vif", rst_vif)) begin
            `uvm_error(get_type_name(), "Didn't get handle to rst vif");
        end
    endfunction : connect_phase

    function void sample_outputs(parser_seq_item item);
        item.msg_complete  = vif.msg_complete;
        item.stock_locate  = vif.stock_locate;
        item.tracking_num  = vif.tracking_num;
        item.timestamp     = vif.timestamp;
        item.order_ref_num = vif.order_ref_num;
        item.buy_sell      = vif.buy_sell;
        item.shares        = vif.shares;
        item.stock         = vif.stock;
        item.price         = vif.price;
    endfunction : sample_outputs

    virtual task run_phase(uvm_phase phase);
        mon_state_t state   = MON_LEN_H;
        bit [15:0] msg_len;
        int idx;
        parser_seq_item pending = null;   // message whose last byte was seen last clock

        @(negedge rst_vif.rst_i);
        `uvm_info(get_type_name(), "Reset deasserted, monitoring", UVM_LOW);

        forever begin
            @(posedge vif.clk_i);

            if (rst_vif.rst_i) begin
                state   = MON_LEN_H;
                pending = null;
                continue;
            end

            // output
            if (pending != null) begin
                sample_outputs(pending);
                item_collected_port.write(pending);
                pending = null;
            end else if (vif.msg_complete) begin
                parser_seq_item spurious = parser_seq_item::type_id::create("spurious", this);
                spurious.raw_bytes = new[0];
                sample_outputs(spurious);
                item_collected_port.write(spurious);
            end

            // input
            if (vif.byte_in_vld) begin
                case (state)
                    MON_LEN_H: begin
                        msg_len[15:8] = vif.byte_in;
                        state = MON_LEN_L;
                    end
                    MON_LEN_L: begin
                        msg_len[7:0] = vif.byte_in;
                        collected_data = parser_seq_item::type_id::create("collected_data", this);
                        collected_data.raw_bytes = new[msg_len];
                        idx = 0;
                        state = (msg_len == 0) ? MON_LEN_H : MON_BODY;
                    end
                    MON_BODY: begin
                        collected_data.raw_bytes[idx] = vif.byte_in;
                        idx++;
                        if (idx == msg_len) begin
                            collected_data.msg_type = collected_data.raw_bytes[0];
                            pending = collected_data;
                            state = MON_LEN_H;
                        end
                    end
                endcase
            end
        end
    endtask : run_phase

endclass : parser_monitor
