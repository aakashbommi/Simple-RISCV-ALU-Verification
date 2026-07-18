// ============================================================================
// File       : alu_monitor.sv
// Description: UVM Monitor — observes DUT commit interface every clock cycle
//              Creates alu_commit_item transactions and broadcasts them
//
//              KEY INTERVIEW CONCEPT: The monitor is PASSIVE — it only
//              observes, never drives. It samples the commit interface
//              and sends observed transactions to the scoreboard and
//              coverage collector via analysis ports.
// ============================================================================

class alu_monitor extends uvm_monitor;
    `uvm_component_utils(alu_monitor)

    virtual alu_if vif;

    // Analysis port: broadcasts commit items to scoreboard + coverage
    uvm_analysis_port #(alu_commit_item) ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap = new("ap", this);
        if (!uvm_config_db #(virtual alu_if)::get(this, "", "vif", vif))
            `uvm_fatal("MON", "Could not get virtual interface from config_db")
    endfunction

    task run_phase(uvm_phase phase);
        alu_commit_item item;

        // Wait for program to be loaded and reset released
        @(posedge vif.prog_loaded);
        @(posedge vif.clk);

        forever begin
            @(posedge vif.clk);

            if (vif.commit_valid) begin
                item = alu_commit_item::type_id::create("commit");
                item.pc       = vif.commit_pc;
                item.instr    = vif.commit_instr;
                item.rd_we    = vif.commit_rd_we;
                item.rd_addr  = vif.commit_rd_addr;
                item.rd_wdata = vif.commit_rd_data;
                item.next_pc  = vif.commit_next_pc;
                item.halt     = vif.commit_halt;

                `uvm_info("MON", $sformatf("Commit: %s", item.convert2string()), UVM_HIGH)

                // Broadcast to scoreboard and coverage
                ap.write(item);

                // Stop monitoring when halted
                if (item.halt) begin
                    `uvm_info("MON", "Core halted — stopping monitor", UVM_LOW)
                    break;
                end
            end
        end
    endtask

endclass
