class parser_sequencer extends uvm_sequencer #(parser_seq_item);

    `uvm_component_utils(parser_sequencer)

    function new (string name, uvm_component parent);
      super.new(name, parent);
    endfunction : new

endclass : parser_sequencer