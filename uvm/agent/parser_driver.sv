class parser_driver extends uvm_driver #(parser_seq_item);
    
    `uvm_component_utils(parser_driver);

    virtual interface parser_if vif;
    virtual interface rst_if rst_vif;
    
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        if(!uvm_config_db#(virtual parser_if)::get(this, "", "vif", vif)) begin
            `uvm_error(get_type_name(), "Didn't get handle to parser vif");
        end
        if(!uvm_config_db#(virtual rst_if)::get(this, "", "rst_vif", rst_vif)) begin
            `uvm_error(get_type_name(), "Didn't get handle to rst vif");
        end
    endfunction : connect_phase

    virtual task run_phase(uvm_phase phase);
        parser_seq_item packet;
        super.run_phase(phase);

        vif.byte_in_vld <= 1'b0;
        vif.byte_in <= '0;

        @(negedge rst_vif.rst_i);
        @(posedge vif.clk_i);

        forever begin
            seq_item_port.try_next_item(packet);

            if (packet == null) begin
                // idle
                vif.byte_in_vld <= 1'b0;
                @(posedge vif.clk_i);
            end else begin
                drive_parser(packet);
                seq_item_port.item_done();
            end
        end
    endtask : run_phase

    task drive_parser(parser_seq_item drive_packet);
        foreach (drive_packet.raw_bytes[i]) begin
            vif.byte_in_vld <= 1'b1;
            vif.byte_in <= drive_packet.raw_bytes[i];
            @(posedge vif.clk_i);
        end
    endtask : drive_parser

endclass : parser_driver