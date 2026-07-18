// ============================================================================
// File       : alu_driver.sv
// Description: UVM Driver — loads encoded instructions into IMEM via backdoor
//
//              KEY INTERVIEW CONCEPT: The driver is the bridge between
//              the abstract UVM world (sequence items) and the physical
//              DUT interface. It converts transactions into pin wiggles
//              (or in this case, memory writes).
//
//              "Backdoor" means we write directly to memory arrays instead
//              of using a bus protocol. This is common for instruction loading.
// ============================================================================

class alu_driver extends uvm_driver #(alu_instr_item);
    `uvm_component_utils(alu_driver)

    virtual alu_if vif;   // Handle to the interface
    int instr_count;      // Tracks how many instructions loaded

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual alu_if)::get(this, "", "vif", vif))
            `uvm_fatal("DRV", "Could not get virtual interface from config_db")
    endfunction

    task run_phase(uvm_phase phase);
        alu_instr_item item;
        instr_count = 0;

        // Initialize memory
        vif.init_memory();

        forever begin
            // Get next instruction from sequencer
            seq_item_port.get_next_item(item);

            `uvm_info("DRV", $sformatf("Loading IMEM[%0d] = %08h (%s)",
                      instr_count, item.instr_word, item.kind.name()), UVM_MEDIUM)

            // Write instruction to IMEM
            vif.write_imem(instr_count[`ADDR_W-1:0], item.instr_word);

            // If this is EBREAK, signal program loaded
            if (item.kind == alu_instr_item::EBREAK) begin
                vif.prog_loaded = 1;
                seq_item_port.item_done();
                `uvm_info("DRV", $sformatf("Program loaded: %0d instructions", instr_count+1), UVM_LOW)
                break;
            end

            instr_count++;
            seq_item_port.item_done();
        end
    endtask

endclass
