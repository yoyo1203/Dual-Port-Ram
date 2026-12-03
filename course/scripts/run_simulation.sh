#!/bin/bash

# ============================================
# Dual-Port RAM UVM Simulation Script
# ============================================

# Clean previous runs
echo "Cleaning previous runs..."
rm -rf work
rm -rf reports
rm -f *.log *.vcd *.fsdb
rm -f transcript vcs.key

# Create directories
mkdir -p work
mkdir -p reports

# Compile with VCS
echo "Compiling with VCS..."
vcs -full64 -sverilog \
    -debug_access+all \
    +define+UVM_NO_DPI \
    +define+SVA_ON \
    -timescale=1ns/1ps \
    -l compile.log \
    -f file_list.f \
    -top tb_dual_port_ram \
    +vcs+vcdpluson \
    +vcs+fsdbon \
    -cm line+cond+fsm+tgl+branch \
    -cm_dir ./reports/coverage.vdb

# Check if compilation succeeded
if [ $? -ne 0 ]; then
    echo "Compilation failed! Check compile.log"
    exit 1
fi

echo "Compilation successful!"

# Run simulation
echo "Running simulation..."
./simv \
    +UVM_TESTNAME=random_test \
    +UVM_VERBOSITY=UVM_MEDIUM \
    +UVM_OBJECTION_TRACE \
    -l simulation.log \
    -cm line+cond+fsm+tgl+branch \
    -cm_name dual_port_ram_sim \
    -cm_dir ./reports/coverage.vdb

# Run directed test
echo "Running directed test..."
./simv \
    +UVM_TESTNAME=directed_test \
    +UVM_VERBOSITY=UVM_MEDIUM \
    -l directed_simulation.log \
    -cm line+cond+fsm+tgl+branch \
    -cm_name dual_port_ram_directed \
    -cm_dir ./reports/coverage.vdb

# Merge coverage
echo "Merging coverage..."
urg -full64 -dir ./reports/coverage.vdb \
    -report ./reports/coverage_report \
    -format both \
    -metric line+cond+fsm+tgl+branch

# Generate coverage report
echo "Generating coverage reports..."
coverage_percentage=$(grep -oP 'Coverage:\s+\K\d+\.\d+' reports/coverage_report/hierarchy.txt 2>/dev/null | head -1)

if [ -n "$coverage_percentage" ]; then
    echo "============================================"
    echo "COVERAGE SUMMARY"
    echo "============================================"
    echo "Overall Coverage: ${coverage_percentage}%"

    if (( $(echo "$coverage_percentage >= 75" | bc -l) )); then
        echo "COVERAGE TARGET ACHIEVED! (>= 75%)"
        echo "PASS"
    else
        echo "COVERAGE TARGET NOT MET! (< 75%)"
        echo "FAIL"
    fi
    echo "============================================"
fi

# Generate waveform if requested
if [ "$1" = "wave" ]; then
    echo "Opening waveform..."
    verdi -dbdir ./reports/coverage.vdb -ssf dual_port_ram.fsdb &
fi

echo "Simulation completed!"

