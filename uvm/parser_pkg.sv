package parser_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    `include "seq/parser_seq_item.sv"
    `include "seq/base_seq.svh"
    `include "seq/seq_lib.sv"
    `include "agent/parser_sequencer.sv"
    `include "agent/parser_driver.sv"
    `include "agent/parser_monitor.sv"
    `include "agent/parser_agent.sv"
    `include "env/parser_sb.sv"
    `include "env/virtual_sequencer.sv"
    `include "env/parser_env.sv"
    `include "tests/base_test.svh"
    `include "tests/test_lib.sv"
endpackage : parser_pkg
