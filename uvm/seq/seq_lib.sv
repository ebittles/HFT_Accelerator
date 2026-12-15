class add_seq extends base_seq;

    `uvm_object_utils(add_seq);

    function new(string name = "add_seq");
        super.new(name);
    endfunction : new

    virtual task body();
        `uvm_info(get_type_name(), "Executing add sequence", UVM_LOW);
        `uvm_do_with(req, {msg_type == "A"})
    endtask : body

endclass : add_seq