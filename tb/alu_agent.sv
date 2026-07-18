// ============================================================================
// File       : alu_agent.sv
// Description: UVM Agent — bundles driver + sequencer + monitor
//
//              KEY INTERVIEW CONCEPT: The agent is a reusable container.
//              Active agent = has driver + sequencer (can drive stimulus)
//              Passive agent = only monitor (observe-only mode)
// ============================================================================

class alu_agent extends uvm_agent;
    `uvm_component_utils(alu_agent)

    alu_driver    drv;
    alu_sequencer sqr;
    alu_monitor   mon;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        // Active agent: create all three
        drv = alu_driver::type_id::create("drv", this);
        sqr = alu_sequencer::type_id::create("sqr", this);
        mon = alu_monitor::type_id::create("mon", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        // Connect driver's port to sequencer's export
        drv.seq_item_port.connect(sqr.seq_item_export);
    endfunction

endclass
