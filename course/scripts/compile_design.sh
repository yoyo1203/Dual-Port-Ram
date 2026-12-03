#!/bin/bash
# VCS compile only — creates simv and project-root compile.log (does not run simulation).

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

if [ -f "$SCRIPT_DIR/vcs_lab_env.sh" ]; then
    # shellcheck source=/dev/null
    source "$SCRIPT_DIR/vcs_lab_env.sh"
fi

VCS_EXE=""
if command -v vcs >/dev/null 2>&1; then
    VCS_EXE="vcs"
elif [ -x "$PROJECT_ROOT/sv_vcs" ]; then
    VCS_EXE="$PROJECT_ROOT/sv_vcs"
    echo "Using lab VCS wrapper: $VCS_EXE"
else
    echo "ERROR: Neither 'vcs' nor ./sv_vcs is available from this shell."
    echo ""
    echo "Synopsys VCS must be on PATH before compiling. Typical fixes:"
    echo "  1) Ask your TA where VCS is installed, then module load ... or source their setup script."
    echo "  2) Copy scripts/vcs_lab_env.sh.example to scripts/vcs_lab_env.sh — uncomment/fix lines"
    echo "     there (same commands you run when VCS worked with ./sv_vcs.csh). compile_design.sh"
    echo "     sources vcs_lab_env.sh automatically."
    echo "  3) After setup, verify:    command -v vcs"
    echo ""
    exit 1
fi

cd "$PROJECT_ROOT" || exit 1
export VCS_ARCH_OVERRIDE="${VCS_ARCH_OVERRIDE:-linux}"

mkdir -p work reports

FILE_LIST="$SCRIPT_DIR/file_list.f"
if [ ! -f "$FILE_LIST" ]; then
    echo "ERROR: Missing file list: $FILE_LIST"
    exit 1
fi

COMPILE_LOG="$PROJECT_ROOT/compile.log"
echo "Project root: $PROJECT_ROOT"
echo "Writing VCS log to: $COMPILE_LOG"

# +vcs+fsdbon needs Verdi/VERDI_HOME on many sites; omit when unset (VCD/+WAVE still works).
FSDB_CPPFLAGS=""
if [ -n "${VERDI_HOME:-}" ]; then
    FSDB_CPPFLAGS="+define+VERDI_FSDB +vcs+fsdbon"
else
    echo "Note: VERDI_HOME unset — building without FSDB (fine for GTKWave VCD)."
fi

"$VCS_EXE" -full64 -sverilog \
    -ntb_opts uvm \
    +incdir+uvm \
    -debug_access+all \
    +define+UVM_NO_DPI \
    +define+SVA_ON \
    -timescale=1ns/1ps \
    -l "$COMPILE_LOG" \
    -f "$FILE_LIST" \
    -top tb_dual_port_ram \
    $FSDB_CPPFLAGS \
    -cm line+cond+fsm+tgl+branch \
    -cm_dir ./reports/coverage.vdb

echo "Compilation successful. See: $COMPILE_LOG"

