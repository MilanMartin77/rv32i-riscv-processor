# `control_unit` — Main Decoder

**Pipeline stage:** ID (Instruction Decode)

## Overview

The control unit is a purely combinational block that inspects the 7-bit **opcode** field of the instruction and asserts the appropriate datapath control signals. All signals are registered into the ID/EX pipeline register on the next clock edge.

## Interface

| Port | Dir | Width | Description |
|------|-----|-------|-------------|
| `opcode` | in | 7 | `instr[6:0]` from the IF/ID register |
| `regwrite` | out | 1 | Write ALU/memory result to destination register |
| `alusrc` | out | 1 | `0` = second ALU operand from register, `1` = immediate |
| `memread` | out | 1 | Enable data memory read |
| `memwrite` | out | 1 | Enable data memory write |
| `branch` | out | 1 | Instruction is a conditional branch (BEQ/BNE) |
| `jump` | out | 1 | Instruction is JAL |
| `jalr` | out | 1 | Instruction is JALR |
| `lui` | out | 1 | Instruction is LUI *(decoded; not yet wired into EX stage)* |
| `auipc` | out | 1 | Instruction is AUIPC *(decoded; not yet wired)* |
| `ALUOp` | out | 2 | ALU operation class (see table below) |

## ALUOp Encoding

| `ALUOp` | Meaning | Used by |
|---------|---------|---------|
| `2'b00` | Force ADD (address calculation) | LW, SW, JAL, JALR, LUI, AUIPC |
| `2'b01` | Force SUB (comparison) | BEQ, BNE |
| `2'b10` | Decode from `funct3`/`funct7` | R-type, I-type ALU |

## Control Signal Truth Table

| Instruction | `regwrite` | `alusrc` | `memread` | `memwrite` | `branch` | `jump` | `jalr` | `ALUOp` |
|-------------|:---------:|:--------:|:---------:|:----------:|:--------:|:------:|:------:|:-------:|
| R-type | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 10 |
| I-type ALU | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 10 |
| LW | 1 | 1 | 1 | 0 | 0 | 0 | 0 | 00 |
| SW | 0 | 1 | 0 | 1 | 0 | 0 | 0 | 00 |
| BEQ / BNE | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 01 |
| JAL | 1 | 0 | 0 | 0 | 0 | 1 | 0 | 00 |
| JALR | 1 | 1 | 0 | 0 | 0 | 0 | 1 | 00 |
| LUI | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 00 |
| AUIPC | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 00 |

## Source

[`control_unit.v`](control_unit.v)
