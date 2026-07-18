# ============================================================================
# Compile Script for Questa/ModelSim
# Usage: do compile.do
# ============================================================================

# Detect UVM
if {[info exists env(UVM_HOME)]} {
    set uvm_home $env(UVM_HOME)
} else {
    set uvm_home $env(QUESTA_HOME)/verilog_src/uvm-1.2
}

# Create work library
vlib work
vmap work work

# Compile RTL
vlog +incdir+../rtl ../rtl/alu_unit.sv
vlog +incdir+../rtl ../rtl/regfile.sv
vlog +incdir+../rtl ../rtl/decoder.sv
vlog +incdir+../rtl ../rtl/simple_riscv_core.sv

# Compile Interface
vlog +incdir+../rtl ../tb/alu_if.sv

# Compile SVA
vlog +incdir+../rtl ../sva/alu_assertions.sv

# Compile UVM Package + Top TB
vlog +incdir+../rtl +incdir+../tb +incdir+$uvm_home/src \
     $uvm_home/src/uvm_pkg.sv \
     ../tb/alu_pkg.sv \
     ../tb/top_tb.sv

puts "=== Compilation Complete ==="
