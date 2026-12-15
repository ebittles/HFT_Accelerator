class virtual_sequencer extends uvm_sequencer;

    `uvm_component_utils(virtual_sequencer);

    parser_sequencer p_seq;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

endclass : virtual_sequencer