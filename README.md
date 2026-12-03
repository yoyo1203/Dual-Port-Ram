# Dual-Port RAM

Veda Mouktika Boddanapalli. Advisor: Professor Juzi Zhao.

This repository has two designs. They are not the same memory.

| | 256 x 8 course design | 16 x 8 Tiny Tapeout |
| --- | --- | --- |
| Ports | Two independent multiplexed buses | One shared `uio` bus; `PORT_SEL` selects the port |
| Simultaneous access and collision | Yes, checked in UVM | Cannot be driven on the chip pins |
| Clock gating | Latch-style gate; off while `sleep_mode` is 0 | Removed |
| Memory init | Cleared, or set to ones, at reset | Array is not reset |
| Files | [`course/`](course/) | [`src/`](src/), [`test/`](test/), [`info.yaml`](info.yaml) |

The chip datasheet is in [`docs/info.md`](docs/info.md).

**Shuttle:** Tiny Tapeout SKY 26c, mux address 899, pull request 16, commit `636396b` on `main`.
https://tinytapeout.com/chips/ttsky26c/tt_um_vedam_dual_port_ram

Passing CI is not the same thing as that submission. `main` at `636396b` is the commit that was merged. This branch adds the course sources and the revised report without changing `src/`.

## Revised report and poster

- [Final project report (PDF)](course/deliverables/Final_Project_Report.pdf)
- [Final project report (Word)](course/deliverables/Final_Project_Report.docx)
- [Poster (PDF)](course/deliverables/Dual_Port_RAM_Poster.pdf)
- [Poster (PowerPoint)](course/deliverables/Dual_Port_RAM_Poster.pptx)

How to rebuild and how to rerun VCS, Vivado, OpenLane, and cocotb is in [`course/README.md`](course/README.md).

## This semester

Joint May delivery (with Meghana Nayasinganahalli Madhukumar): 256 x 8 RTL, UVM, OpenLane.

Added after that, by the author: Vivado synthesis, the 16 x 8 wrapper and cocotb tests, the GDS iterations on `main`, the shuttle submission, the clock-gating power comparison, and the revised report and poster.
