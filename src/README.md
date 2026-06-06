# `cpu_top` — Top-Level Processor Module

## Overview

`cpu_top` is the structural top-level that wires together all pipeline stages and submodules. It contains **no logic of its own** — every functional block is instantiated here and connected via internal wires.

## Block Diagram

```
         ┌─────────────────────────────────────────────────────┐
  clk ───►                                                     │
reset ───►   IF      ID      EX      MEM      WB               │
         │  ┌───┐  ┌───┐  ┌───┐   ┌───┐   ┌───┐              │
         │  │ PC│  │ CU│  │FWD│   │ DM│   │MUX│◄─write_back  │
         │  │ IM│  │ RF│  │ALU│   │   │   │   │              │
         │  └─┬─┘  └─┬─┘  └─┬─┘   └─┬─┘   └───┘              │
         │    │IF/ID  │ID/EX │EX/MEM │MEM/WB                  │
         │    │  reg  │ reg  │  reg  │  reg                    │
         └────┴───────┴──────┴───────┴────────────────────────┘
                     ▲            │
                HDU (stall)       │
                Branch/Jump flush ┘
```

## Instantiated Modules

| Instance | Module | Stage |
|----------|--------|-------|
| `PC` | `pc` | IF |
| `IM` | `instruction_memory` | IF |
| `IF_ID_REG` | `IF_ID` | IF→ID |
| `CU` | `control_unit` | ID |
| `IG` | `immediate_generator` | ID |
| `HDU` | `hazard_detection` | ID |
| `RF` | `register_file` | ID / WB |
| `ID_EX_REG` | `ID_EX` | ID→EX |
| `FU` | `forwarding_unit` | EX |
| `ALUCTRL` | `alu_control` | EX |
| `ALU` | `alu` | EX |
| `EX_MEM_REG` | `EX_MEM` | EX→MEM |
| `DM` | `data_memory` | MEM |
| `MEM_WB_REG` | `MEM_WB` | MEM→WB |

## Key Internal Signals

| Signal | Description |
|--------|-------------|
| `stall` | Asserted by HDU; freezes PC and IF/ID, injects NOP into ID/EX |
| `flush` | Asserted on branch taken / JAL / JALR; clears IF/ID and ID/EX |
| `forwardA/B` | 2-bit MUX selects for ALU operands (from forwarding unit) |
| `write_back_data` | Final WB MUX output — mem data, ALU result, or PC+4 |
| `next_pc` | Output of the PC-select MUX — stall / branch / jump / +4 |

## Source

[`cpu_top.v`](cpu_top.v)
