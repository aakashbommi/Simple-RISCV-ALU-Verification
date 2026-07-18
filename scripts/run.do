# ============================================================================
# Run Script for Questa/ModelSim
# Usage: do run.do
#   or:  do run.do +UVM_TESTNAME=alu_directed_test
# ============================================================================

# Default test
if {![info exists ::env(UVM_TESTNAME)]} {
    set testname "alu_directed_test"
} else {
    set testname $::env(UVM_TESTNAME)
}

# Elaborate
vsim -novopt work.top_tb +UVM_TESTNAME=$testname +UVM_VERBOSITY=UVM_MEDIUM

# Add waves
add wave -r /*

# Run
run -all

puts "=== Simulation Complete ==="
