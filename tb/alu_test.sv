// ============================================================================
// File       : alu_test.sv
// Description: UVM Test classes — each test runs a different sequence
//
//              KEY INTERVIEW CONCEPT: Tests select WHICH sequence to run.
//              This is the top of the UVM hierarchy that the user controls.
//              "I created 3 test scenarios: random ALU ops, directed tests
//               with known results, and corner case tests."
// ============================================================================

// ---------- Base Test ----------
class alu_base_test extends uvm_test;
    `uvm_component_utils(alu_base_test)

    alu_env env;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = alu_env::type_id::create("env", this);
    endfunction

    // Override this in derived tests to choose different sequence
    virtual function uvm_sequence_base get_seq();
        alu_random_seq seq = alu_random_seq::type_id::create("seq");
        return seq;
    endfunction

    task run_phase(uvm_phase phase);
        uvm_sequence_base seq;
        phase.raise_objection(this);

        seq = get_seq();
        seq.start(env.agent.sqr);

        // Wait for DUT to finish executing
        #1000;
        
        phase.drop_objection(this);
    endtask

endclass


// ---------- Directed Test ----------
// Runs hand-crafted instructions with predictable results
class alu_directed_test extends alu_base_test;
    `uvm_component_utils(alu_directed_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function uvm_sequence_base get_seq();
        alu_directed_seq seq = alu_directed_seq::type_id::create("seq");
        return seq;
    endfunction
endclass


// ---------- Corner Case Test ----------
// Tests edge conditions: x0 writes, max values, shift by 0/31
class alu_corner_test extends alu_base_test;
    `uvm_component_utils(alu_corner_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function uvm_sequence_base get_seq();
        alu_corner_seq seq = alu_corner_seq::type_id::create("seq");
        return seq;
    endfunction
endclass
