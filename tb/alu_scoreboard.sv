// ============================================================================
// File       : alu_scoreboard.sv
// Description: UVM Scoreboard — compares DUT output vs reference model
//              Lockstep comparison: for each DUT commit, call ref_model.step()
//              and compare every field.
//
//              KEY INTERVIEW CONCEPT: "The scoreboard performs lockstep
//              comparison. Every instruction retired by the DUT is compared
//              field-by-field against the golden reference model. Any
//              mismatch is flagged as a UVM_ERROR."
// ============================================================================

class alu_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(alu_scoreboard)

    // TLM analysis port — receives commit items from monitor
    uvm_analysis_imp #(alu_commit_item, alu_scoreboard) ap;

    // Reference model
    alu_ref_model ref_model;

    // Virtual interface (to copy IMEM into ref model)
    virtual alu_if vif;

    // Statistics
    int pass_count = 0;
    int fail_count = 0;
    bit imem_loaded = 0;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap = new("ap", this);
        ref_model = alu_ref_model::type_id::create("ref_model");
        ref_model.reset();

        if (!uvm_config_db #(virtual alu_if)::get(this, "", "vif", vif))
            `uvm_fatal("SB", "Could not get virtual interface from config_db")
    endfunction

    // Called every time monitor writes a commit item
    function void write(alu_commit_item dut);
        alu_commit_item exp;

        // Load IMEM into ref model on first commit
        if (!imem_loaded) begin
            ref_model.load_imem(vif);
            imem_loaded = 1;
        end

        // Get expected result from reference model
        exp = ref_model.step();

        // ---- Compare every field ----
        if (dut.pc !== exp.pc) begin
            `uvm_error("SB", $sformatf("PC MISMATCH: DUT=%08h EXP=%08h", dut.pc, exp.pc))
            fail_count++;
            return;
        end

        if (dut.rd_we !== exp.rd_we) begin
            `uvm_error("SB", $sformatf("PC=%08h RD_WE MISMATCH: DUT=%0b EXP=%0b",
                       dut.pc, dut.rd_we, exp.rd_we))
            fail_count++;
            return;
        end

        if (dut.rd_we) begin
            if (dut.rd_addr !== exp.rd_addr) begin
                `uvm_error("SB", $sformatf("PC=%08h RD_ADDR MISMATCH: DUT=x%0d EXP=x%0d",
                           dut.pc, dut.rd_addr, exp.rd_addr))
                fail_count++;
                return;
            end
            if (dut.rd_wdata !== exp.rd_wdata) begin
                `uvm_error("SB", $sformatf("PC=%08h RD_DATA MISMATCH: DUT=%08h EXP=%08h (instr=%08h)",
                           dut.pc, dut.rd_wdata, exp.rd_wdata, dut.instr))
                fail_count++;
                return;
            end
        end

        if (dut.next_pc !== exp.next_pc) begin
            `uvm_error("SB", $sformatf("PC=%08h NEXT_PC MISMATCH: DUT=%08h EXP=%08h",
                       dut.pc, dut.next_pc, exp.next_pc))
            fail_count++;
            return;
        end

        if (dut.halt !== exp.halt) begin
            `uvm_error("SB", $sformatf("PC=%08h HALT MISMATCH: DUT=%0b EXP=%0b",
                       dut.pc, dut.halt, exp.halt))
            fail_count++;
            return;
        end

        // All fields match!
        pass_count++;
        `uvm_info("SB", $sformatf("PASS [%0d] PC=%08h instr=%08h rd=x%0d data=%08h",
                  pass_count, dut.pc, dut.instr, dut.rd_addr, dut.rd_wdata), UVM_MEDIUM)
    endfunction

    // Report final results
    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("SB", "========================================", UVM_LOW)
        `uvm_info("SB", $sformatf("  SCOREBOARD RESULTS"), UVM_LOW)
        `uvm_info("SB", $sformatf("  PASS: %0d", pass_count), UVM_LOW)
        `uvm_info("SB", $sformatf("  FAIL: %0d", fail_count), UVM_LOW)
        `uvm_info("SB", "========================================", UVM_LOW)
        if (fail_count > 0)
            `uvm_error("SB", "*** TEST FAILED ***")
        else
            `uvm_info("SB", "*** TEST PASSED ***", UVM_LOW)
    endfunction

endclass
