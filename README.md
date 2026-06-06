# RV32I — 5-Stage Pipelined RISC-V Processor

> 🏆 **Consolation Prize Winner — Electrothon Hackathon · ₹5,000**

A fully functional **32-bit RISC-V (RV32I)** processor implemented in Verilog, featuring a classic 5-stage pipeline with load-use hazard detection and full data forwarding.

---

## Pipeline Architecture

```
  ┌──────┐   ┌──────┐   ┌──────┐   ┌──────┐   ┌──────┐
  │  IF  │──▶│  ID  │──▶│  EX  │──▶│  MEM │──▶│  WB  │
  └──────┘   └──────┘   └──────┘   └──────┘   └──────┘
      PC         CU        ALU       D-Mem     Reg-WB
      I-Mem      RF        FWD
              Imm-Gen    Br/Jmp
               HDU
   IF/ID ──── ID/EX ──── EX/MEM ──── MEM/WB
```

---

## Features

| Feature | Details |
|---|---|
| ISA | RV32I (base integer instruction set) |
| Pipeline depth | 5 stages |
| Hazard detection | Load-use stall — 1 cycle bubble (HDU) |
| Data forwarding | EX/MEM → EX and MEM/WB → EX paths |
| Control hazards | Branch/jump resolved in EX; 2-cycle flush |
| Branch support | BEQ, BNE |
| Jump support | JAL, JALR |
| Instruction memory | 256 × 32-bit words — loaded from `program.mem` |
| Data memory | 256 × 32-bit words |
| Register file | 32 × 32-bit; x0 hardwired to zero |

### Supported Instructions

| Type | Instructions |
|---|---|
| R-type | ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT, SLTU |
| I-type ALU | ADDI, ANDI, ORI, XORI, SLLI, SRLI, SRAI, SLTI, SLTIU |
| Load | LW |
| Store | SW |
| Branch | BEQ, BNE |
| Jump | JAL, JALR |
| Upper-imm | LUI, AUIPC |

---

## Repository Structure

```
rv32i-riscv-processor/
│
├── README.md                          ← You are here
├── .gitignore
│
├── src/                               ← All RTL source files
│   ├── README.md                      ← cpu_top overview & module map
│   ├── cpu_top.v                      ← Top-level structural module
│   │
│   ├── pc/
│   │   ├── pc.v                       ← Program counter register
│   │   └── README.md
│   │
│   ├── instruction_memory/
│   │   ├── instruction_memory.v       ← 1 KB instruction ROM
│   │   └── README.md
│   │
│   ├── pipeline_registers/
│   │   ├── pipeline_registers.v       ← IF/ID · ID/EX · EX/MEM · MEM/WB
│   │   └── README.md
│   │
│   ├── control_unit/
│   │   ├── control_unit.v             ← Main opcode decoder
│   │   └── README.md
│   │
│   ├── immediate_generator/
│   │   ├── immediate_generator.v      ← I/S/B/U/J immediate extractor
│   │   └── README.md
│   │
│   ├── hazard_detection/
│   │   ├── hazard_detection.v         ← Load-use stall detector
│   │   └── README.md
│   │
│   ├── register_file/
│   │   ├── register_file.v            ← 32 × 32-bit register bank
│   │   └── README.md
│   │
│   ├── forwarding_unit/
│   │   ├── forwarding_unit.v          ← EX/MEM and MEM/WB forwarding
│   │   └── README.md
│   │
│   ├── alu_control/
│   │   ├── alu_control.v              ← ALUOp + funct3/7 → 4-bit op
│   │   └── README.md
│   │
│   ├── alu/
│   │   ├── alu.v                      ← 32-bit ALU (10 operations)
│   │   └── README.md
│   │
│   └── data_memory/
│       ├── data_memory.v              ← 1 KB data RAM
│       └── README.md
│
├── sim/
│   ├── README.md                      ← Simulation instructions
│   ├── tb_cpu_top.v                   ← Testbench (clock, reset, VCD dump)
│   └── program.mem                    ← Sample hex program
│
├── docs/
│   └── README.md                     
│
└── waveforms/
    └── README.md                      
```

---

## Quick Start

### Icarus Verilog (free, cross-platform)

```bash
# Compile all sources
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

# Run (program.mem must be in the working directory)
cp sim/program.mem .
vvp sim/cpu_sim

# Open waveform
gtkwave cpu_sim.vcd
```

### Xilinx Vivado

1. Create a new RTL project.
2. Add all `src/**/*.v` files as **Design Sources**.
3. Add `sim/tb_cpu_top.v` as a **Simulation Source**.
4. Copy `sim/program.mem` into the xsim working directory:  
   `<project>.sim/sim_1/behav/xsim/`
5. Run **Behavioral Simulation**.

---

## Hazard Handling

### Load-Use Stall (1 cycle)
```
lw  x1, 0(x2)      ← EX: memread=1, rd=x1
add x3, x1, x4     ← ID: rs1=x1  →  HDU asserts stall
                              ↓
              NOP bubble injected into ID/EX
              PC and IF/ID register held for 1 cycle
```

### Data Forwarding (no stall)
```
add x1, x2, x3     ← EX/MEM: result available
sub x4, x1, x5     ← EX: forwardA=10 (EX/MEM → ALU input A)
and x6, x1, x7     ← EX: forwardA=01 (MEM/WB → ALU input A)
```

### Branch / Jump Flush (2 cycles)
```
beq x1, x2, label  ← EX: branch resolved here
<instr A>          ← IF: fetched speculatively → flushed
<instr B>          ← ID: fetched speculatively → flushed
```

---

## Writing Your Own Program

Assemble RISC-V programs using:
- [**RARS**](https://github.com/TheThirdOne/rars) — RISC-V Assembler and Runtime Simulator (recommended)
- [**Venus**](https://venus.kvakil.me/) — browser-based online assembler

Export the machine code as plain hex (one 32-bit word per line, no `0x` prefix) and save it as `program.mem` in the directory where you run simulation.

---

## Authors

Built for the **Electrothon 2026 Hackathon** at [Rajagiri School Of Engineering and Technology].

---

## License

MIT License — free to use, modify, and distribute with attribution.
