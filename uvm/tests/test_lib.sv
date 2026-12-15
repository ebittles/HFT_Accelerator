class simple_test extends base_test;

    `uvm_component_utils(simple_test);

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
    endfunction : build_phase

    virtual task run_phase(uvm_phase phase);
        super.run_phase(phase);
        add_seq aseq;

        phase.raise_objection(this);
        aseq = add_seq::type_id::create("aseq");
        aseq.start(env.agent.sequencer);
        phase.drop_objection(this);
    endtask : run_phase

endclass : simple_test