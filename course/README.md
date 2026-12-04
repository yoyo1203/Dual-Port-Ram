# Low-Power Dual-Port RAM

Veda Mouktika Boddanapalli. Advisor: Professor Juzi Zhao.

Two designs live in this repository. They are not interchangeable.

| | 256 x 8 (course design) | 16 x 8 (Tiny Tapeout) |
| --- | --- | --- |
| Ports | Two independent multiplexed buses | One shared `uio` bus; `PORT_SEL` picks the port |
| Simultaneous access and collision | Implemented and checked in UVM | Cannot be driven on the chip pins |
| Clock gating | Latch-style gate; inactive while `sleep_mode` is 0 | Removed (pass-through) |
| Memory init / retention | Cleared, or set to ones, at reset | Array is not reset |
| Where | this folder (`rtl/`, `uvm/`, `testbench/`) | repository root (`src/`, `test/`) |

Tiny Tapeout CI history is on `main` of
https://github.com/yoyo1203/Dual-Port-Ram
(commit `636396b`, shuttle **ttsky26c**, mux **899**, PR **#16**).
Datasheet: https://tinytapeout.com/chips/ttsky26c/tt_um_vedam_dual_port_ram

## What was verified

- **256 x 8, VCS UVM.** `random_test`: 0 scoreboard errors, 93.33% functional coverage (`sim.log`). `collision_test`: 10 collisions, 0 errors (`coll.log`). Line/branch/toggle percentages were collected into a coverage database and were **not** extracted. `sleep_mode` and `retention_mode` stay 0, so those branches are uncovered. `directed_test` is coded; its log is not archived.
- **16 x 8, cocotb.** Four tests: Port A write/read, Port B write/read, sequential independence, idle collision-low. Same tests passed gate-level in CI. Collision, sleep, and retention are not tested on this design.
- **Power.** Low power is a design objective, not a validated result. The OpenLane vectorless total is **9.97 mW** (sequential 3.42 mW, combinational 6.55 mW). On the random-test VCD the gate is off, so sequential and total power are unchanged. An activity-based estimate, not a second power run, scales only the sequential share: chip-select gating on that trace would cut sequential power by about **50%** (to 1.71 mW) and total power by about **17%** (to 8.26 mW).

## Who did what

Joint work submitted in May (with Meghana Nayasinganahalli Madhukumar): 256 x 8 RTL, UVM environment, OpenLane run `RUN_2026.04.01_19.41.06`.

This semester (author only): Vivado synthesis, the 16 x 8 Tiny Tapeout wrapper and cocotb tests, the GDS iterations through `636396b`, the shuttle submission, the clock-activity power comparison, and the revised report and poster.

## Reproduce

UVM (Synopsys VCS, from this `course/` directory):

```
vcs -full64 -sverilog -debug_access+all +define+UVM_NO_DPI -timescale=1ns/1ps ^
    -l compile.log -f scripts/file_list.f -top tb_dual_port_ram ^
    -cm line+cond+fsm+tgl+branch -cm_dir ./reports/coverage.vdb
./simv +UVM_TESTNAME=random_test +UVM_VERBOSITY=UVM_MEDIUM +UVM_NO_RELNOTES -l sim.log
./simv +UVM_TESTNAME=collision_test +UVM_VERBOSITY=UVM_MEDIUM +UVM_NO_RELNOTES -l coll.log
```

Vivado: `synth_design -top dual_port_ram_top -part xc7a200tsbg484-2L` using `synthesis/synth_dual_port_ram.tcl`.

OpenLane: configuration is `layout/config.json` (die `0 0 2000 2000`, clock 20 ns). The archived metrics are in `reports/openlane_metrics.txt`.

Tiny Tapeout cocotb (Linux or WSL):

```
cd tinytapeout/test
python -m venv .venv && . .venv/bin/activate
pip install -r requirements.txt
make
```

## Reports

The revised files are in `deliverables/`:

- `Final_Project_Report.pdf` and `Final_Project_Report.docx`
- `Dual_Port_RAM_Poster.pdf` and `Dual_Port_RAM_Poster.pptx`

Rebuild them from the local `report_build/` directory of the working copy (not uploaded; it is a generator):

```
python build_report.py
python build_poster.py
powershell -File word_export.ps1
powershell -File ppt_export.ps1
```

## Future work (not yet done)

1. Re-run OpenLane twice (gate enabled vs tied off) with one activity file.
2. Fix the clock-gate enable so sleep does not block an active chip select, then add a sleep test.
3. Run `urg` on the coverage database and close code coverage.
4. Write a real SDC and close hold (-6.25 ns), antenna (8 nets), and max-slew/fanout.
5. Board-test mux 899 after the shuttle returns.
