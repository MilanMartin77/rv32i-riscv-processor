# `forwarding_unit` — Data Forwarding Unit

**Pipeline stage:** EX (drives MUXes at ALU inputs)

## Overview

The forwarding unit eliminates most data hazards **without stalling** by routing results from later pipeline stages back to the ALU inputs of the EX stage. It covers two forwarding paths:

- **EX/MEM → EX** — forward the result of an instruction that just completed the EX stage.
- **MEM/WB → EX** — forward the result of an instruction that just completed the MEM stage (or a load result after it exits MEM/WB).

EX/MEM forwarding always takes priority over MEM/WB forwarding.

## Interface

| Port | Dir | Width | Description |
|------|-----|-------|-------------|
| `EXMEM_regwrite` | in | 1 | EX/MEM register has a pending write |
| `MEMWB_regwrite` | in | 1 | MEM/WB register has a pending write |
| `EXMEM_rd` | in | 5 | Destination register in EX/MEM stage |
| `MEMWB_rd` | in | 5 | Destination register in MEM/WB stage |
| `IDEX_rs1` | in | 5 | Source register 1 of current EX instruction |
| `IDEX_rs2` | in | 5 | Source register 2 of current EX instruction |
| `forwardA` | out | 2 | MUX select for ALU operand A |
| `forwardB` | out | 2 | MUX select for ALU operand B |

## `forwardA` / `forwardB` Encoding

| Value | Source |
|-------|--------|
| `2'b00` | Register file read (no hazard) |
| `2'b10` | EX/MEM ALU result |
| `2'b01` | MEM/WB write-back data (ALU result or load data) |

## Forwarding Example

```asm
add  x1, x2, x3   # Cycle N   — result in EX/MEM at N+1
sub  x4, x1, x5   # Cycle N+1 — forwardA = 10 (EX/MEM → EX)
and  x6, x1, x7   # Cycle N+2 — forwardA = 01 (MEM/WB → EX)
```

## Forwarding Diagram

```
                    ┌─────────────┐
  EX/MEM.alu_result ┤ forwardA=10 ├──▶ ALU input A MUX
                    └─────────────┘
                    ┌─────────────┐
  MEM/WB.wb_data    ┤ forwardA=01 ├──▶ ALU input A MUX
                    └─────────────┘
  ID/EX.reg_data1   → (default, forwardA=00)
```

*(Same structure for ALU input B / `forwardB`)*

## Source

[`forwarding_unit.v`](forwarding_unit.v)
