// ============================================================================
// File       : alu_sequence.sv
// Description: Sequences that generate instruction streams
//              3 sequences: random, directed (known results), corner cases
//
//              KEY INTERVIEW CONCEPT: Sequences define WHAT stimulus to send.
//              The driver defines HOW to send it to the DUT.
// ============================================================================

// ---------- Base Random Sequence ----------
// Generates 50 random ALU instructions + EBREAK to terminate
class alu_random_seq extends uvm_sequence #(alu_instr_item);
    `uvm_object_utils(alu_random_seq)

    int num_instrs = 50;

    function new(string name = "alu_random_seq");
        super.new(name);
    endfunction

    task body();
        alu_instr_item item;

        // First: load some registers with known values using ADDI
        // This ensures R-type instructions have non-zero operands
        for (int i = 1; i <= 8; i++) begin
            item = alu_instr_item::type_id::create($sformatf("init_%0d", i));
            start_item(item);
            // Force ADDI to load register i with value (i * 10)
            item.kind  = alu_instr_item::ADDI;
            item.rd    = i[4:0];
            item.rs1   = 5'd0;          // x0 = 0
            item.imm12 = i * 10;
            item.post_randomize();       // Re-encode
            finish_item(item);
        end

        // Then: random ALU instructions
        for (int i = 0; i < num_instrs; i++) begin
            item = alu_instr_item::type_id::create($sformatf("rand_%0d", i));
            start_item(item);
            if (!item.randomize() with {
                kind != alu_instr_item::EBREAK;   // Don't halt early
                kind != alu_instr_item::LUI;      // Focus on ALU ops
            }) `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end

        // End with EBREAK
        item = alu_instr_item::type_id::create("ebreak");
        start_item(item);
        item.kind = alu_instr_item::EBREAK;
        item.post_randomize();
        finish_item(item);
    endtask

endclass


// ---------- Directed Sequence ----------
// Hand-crafted instructions with known expected results
// PERFECT for interview explanation: "I wrote directed tests to verify
// specific ALU operations with predictable outcomes"
class alu_directed_seq extends uvm_sequence #(alu_instr_item);
    `uvm_object_utils(alu_directed_seq)

    function new(string name = "alu_directed_seq");
        super.new(name);
    endfunction

    task body();
        alu_instr_item item;

        // === Instruction 0: ADDI x1, x0, 42     → x1 = 42 ===
        send_addi(1, 0, 42);

        // === Instruction 1: ADDI x2, x0, 18     → x2 = 18 ===
        send_addi(2, 0, 18);

        // === Instruction 2: ADD  x3, x1, x2     → x3 = 42 + 18 = 60 ===
        send_rtype(alu_instr_item::ADD, 3, 1, 2);

        // === Instruction 3: SUB  x4, x1, x2     → x4 = 42 - 18 = 24 ===
        send_rtype(alu_instr_item::SUB, 4, 1, 2);

        // === Instruction 4: AND  x5, x1, x2     → x5 = 42 & 18 = 2 ===
        send_rtype(alu_instr_item::AND_OP, 5, 1, 2);

        // === Instruction 5: OR   x6, x1, x2     → x6 = 42 | 18 = 58 ===
        send_rtype(alu_instr_item::OR_OP, 6, 1, 2);

        // === Instruction 6: XOR  x7, x1, x2     → x7 = 42 ^ 18 = 56 ===
        send_rtype(alu_instr_item::XOR_OP, 7, 1, 2);

        // === Instruction 7: SLLI x8, x1, 2      → x8 = 42 << 2 = 168 ===
        send_shift_imm(alu_instr_item::SLLI, 8, 1, 2);

        // === Instruction 8: SLT  x9, x2, x1     → x9 = (18 < 42) = 1 ===
        send_rtype(alu_instr_item::SLT, 9, 2, 1);

        // === Instruction 9: LUI  x10, 0xDEADB   → x10 = 0xDEADB000 ===
        send_lui(10, 20'hDEADB);

        // === Instruction 10: ADDI x0, x1, 100   → x0 stays 0 (hardwired) ===
        send_addi(0, 1, 100);

        // === EBREAK: halt ===
        item = alu_instr_item::type_id::create("ebreak");
        start_item(item);
        item.kind = alu_instr_item::EBREAK;
        item.post_randomize();
        finish_item(item);
    endtask

    // Helper: send ADDI rd, rs1, imm
    task send_addi(int rd, int rs1, int imm);
        alu_instr_item item = alu_instr_item::type_id::create("addi");
        start_item(item);
        item.kind  = alu_instr_item::ADDI;
        item.rd    = rd[4:0];
        item.rs1   = rs1[4:0];
        item.imm12 = imm[11:0];
        item.post_randomize();
        finish_item(item);
    endtask

    // Helper: send R-type instruction
    task send_rtype(alu_instr_item::instr_kind_e k, int rd, int rs1, int rs2);
        alu_instr_item item = alu_instr_item::type_id::create("rtype");
        start_item(item);
        item.kind = k;
        item.rd   = rd[4:0];
        item.rs1  = rs1[4:0];
        item.rs2  = rs2[4:0];
        item.post_randomize();
        finish_item(item);
    endtask

    // Helper: send shift-immediate instruction
    task send_shift_imm(alu_instr_item::instr_kind_e k, int rd, int rs1, int shamt);
        alu_instr_item item = alu_instr_item::type_id::create("shift");
        start_item(item);
        item.kind  = k;
        item.rd    = rd[4:0];
        item.rs1   = rs1[4:0];
        item.shamt = shamt[4:0];
        item.post_randomize();
        finish_item(item);
    endtask

    // Helper: send LUI
    task send_lui(int rd, logic [19:0] imm20);
        alu_instr_item item = alu_instr_item::type_id::create("lui");
        start_item(item);
        item.kind  = alu_instr_item::LUI;
        item.rd    = rd[4:0];
        item.imm20 = imm20;
        item.post_randomize();
        finish_item(item);
    endtask

endclass


// ---------- Corner Case Sequence ----------
// Tests edge conditions: x0 writes, max/min values, shift by 0/31
class alu_corner_seq extends uvm_sequence #(alu_instr_item);
    `uvm_object_utils(alu_corner_seq)

    function new(string name = "alu_corner_seq");
        super.new(name);
    endfunction

    task body();
        alu_instr_item item;

        // Load max positive value: ADDI x1, x0, 0x7FF (2047)
        send_addi(1, 0, 12'h7FF);

        // Load -1: ADDI x2, x0, -1 (0xFFF sign-extended = 0xFFFFFFFF)
        send_addi(2, 0, 12'hFFF);

        // ADD overflow: x3 = x1 + x1 (2047 + 2047 = 4094, no overflow in unsigned)
        send_rtype(alu_instr_item::ADD, 3, 1, 1);

        // SUB producing negative: x4 = x0 - x1 (0 - 2047 = -2047)
        send_rtype(alu_instr_item::SUB, 4, 0, 1);

        // Shift by 0: x5 = x1 << 0 (should stay 2047)
        send_shift_imm(alu_instr_item::SLLI, 5, 1, 0);

        // Shift by 31: x6 = 1 << 31 (should be 0x80000000)
        send_addi(6, 0, 1);
        send_shift_imm(alu_instr_item::SLLI, 6, 6, 31);

        // SRA by 31 on negative: x7 = (-1) >>> 31 = 0xFFFFFFFF
        send_shift_imm(alu_instr_item::SRAI, 7, 2, 31);

        // SRL by 31 on negative: x8 = 0xFFFFFFFF >> 31 = 0x00000001
        send_shift_imm(alu_instr_item::SRLI, 8, 2, 31);

        // Write to x0 (should be ignored): ADDI x0, x1, 5
        send_addi(0, 1, 5);

        // SLT with equal values: x9 = (x1 < x1) = 0
        send_rtype(alu_instr_item::SLT, 9, 1, 1);

        // SLTU: unsigned comparison: x10 = (0xFFFFFFFF < 0x7FF) unsigned = 0
        send_rtype(alu_instr_item::SLTU, 10, 2, 1);

        // LUI with all ones: x11 = 0xFFFFF000
        send_lui(11, 20'hFFFFF);

        // EBREAK
        item = alu_instr_item::type_id::create("ebreak");
        start_item(item);
        item.kind = alu_instr_item::EBREAK;
        item.post_randomize();
        finish_item(item);
    endtask

    // Reuse the same helper tasks
    task send_addi(int rd, int rs1, int imm);
        alu_instr_item item = alu_instr_item::type_id::create("addi");
        start_item(item);
        item.kind  = alu_instr_item::ADDI;
        item.rd    = rd[4:0];
        item.rs1   = rs1[4:0];
        item.imm12 = imm[11:0];
        item.post_randomize();
        finish_item(item);
    endtask

    task send_rtype(alu_instr_item::instr_kind_e k, int rd, int rs1, int rs2);
        alu_instr_item item = alu_instr_item::type_id::create("rtype");
        start_item(item);
        item.kind = k;
        item.rd   = rd[4:0];
        item.rs1  = rs1[4:0];
        item.rs2  = rs2[4:0];
        item.post_randomize();
        finish_item(item);
    endtask

    task send_shift_imm(alu_instr_item::instr_kind_e k, int rd, int rs1, int shamt);
        alu_instr_item item = alu_instr_item::type_id::create("shift");
        start_item(item);
        item.kind  = k;
        item.rd    = rd[4:0];
        item.rs1   = rs1[4:0];
        item.shamt = shamt[4:0];
        item.post_randomize();
        finish_item(item);
    endtask

    task send_lui(int rd, logic [19:0] imm20);
        alu_instr_item item = alu_instr_item::type_id::create("lui");
        start_item(item);
        item.kind  = alu_instr_item::LUI;
        item.rd    = rd[4:0];
        item.imm20 = imm20;
        item.post_randomize();
        finish_item(item);
    endtask

endclass
