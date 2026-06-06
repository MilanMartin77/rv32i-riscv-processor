# `sim/` — Simulation Files

## Contents

| File | Description |
|------|-------------|
| `tb_cpu_top.v` | Verilog testbench — instantiates `cpu_top`, drives clock/reset, dumps VCD |
| `program.mem` | Sample program in hex (loaded by `$readmemh` into instruction memory) |

---

## Sample Program (`program.mem`)

The bundled program tests the core pipeline features:

```asm
addi x1, x0,  5      # x1 = 5
addi x2, x0, 10      # x2 = 10
add  x3, x1, x2      # x3 = 15   (tests R-type + forwarding)
sw   x3, 0(x0)       # mem[0] = 15
lw   x4, 0(x0)       # x4 = 15   (tests load-use stall)
beq  x3, x4, +8      # branch taken → skip next instruction
addi x5, x0, 99      # (skipped — tests branch flush)
addi x6, x0, 42      # x6 = 42
jal  x0, 0           # infinite loop (halt)
```

Expected register state after the program completes:

| Register | Value |
|----------|-------|
| x1 | 5 |
| x2 | 10 |
| x3 | 15 |
| x4 | 15 |
| x5 | 0 *(branch skipped this write)* |
| x6 | 42 |

---

## Running with Icarus Verilog

```bash
# From the repo root
iverilog -o sim/cpu_sim \
    sim/tb_cpu_top.v \
    src/cpu_top.v \
    src/pc/pc.v \
    src/instruction_memory/instruction_memory.v \
    src/pipeline_registers/pipeline_registers.v \
    src/control_unit/control_unit.v \
    src/immediate_generator/immediate_generator.v \
    src/hazard_detection/hazard_detection.v \
    src/register_file/register_file.v \
    src/forwarding_unit/forwarding_unit.v \
    src/alu_control/alu_control.v \
    src/alu/alu.v \
    src/data_memory/data_memory.v

# program.mem must be in the working directory when vvp runs
cp sim/program.mem .
vvp sim/cpu_sim

# View waveform
gtkwave cpu_sim.vcd
```

## Running in Xilinx Vivado

1. Create a new RTL project.
2. Add all `src/**/*.v` files as **Design Sources**.
3. Add `sim/tb_cpu_top.v` as a **Simulation Source**.
4. Copy `sim/program.mem` to the xsim working directory:
   `<project>.sim/sim_1/behav/xsim/`
5. Run **Behavioral Simulation**.
