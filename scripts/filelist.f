// Compile order for Simple RISC-V ALU Verification
// Usage: vlog -f filelist.f

// RTL
../rtl/alu_defines.svh
../rtl/alu_unit.sv
../rtl/regfile.sv
../rtl/decoder.sv
../rtl/simple_riscv_core.sv

// Interface
../tb/alu_if.sv

// SVA
../sva/alu_assertions.sv

// UVM Package (includes all TB classes)
../tb/alu_pkg.sv

// Top-level testbench
../tb/top_tb.sv
