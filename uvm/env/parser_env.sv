class parser_env extends uvm_env;

    `uvm_component_utils(parser_env);

    parser_agent agent;
    parser_sb sb;
    virtual_sequencer vseq;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent = parser_agent::type_id::create("agent", this);
        sb = parser_sb::type_id::create("sb", this);
        vseq = virtual_sequencer::type_id::create("vseq", this);
    endfunction : build_phase

    function void connect_phase(uvm_phase phase);
        agent.monitor.item_collected_port.connect(sb.sb_parser_collected_port);
        vseq.p_seq = agent.sequencer;
    endfunction : connect_phase


endclass : parser_env