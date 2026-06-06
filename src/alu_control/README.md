# `alu_control` — ALU Control Decoder

**Pipeline stage:** EX (Execute)

## Overview

The ALU control module acts as a second-level decoder. The main `control_unit` produces a coarse 2-bit `ALUOp` signal; this module refines it using the `funct3` and `funct7` fields to produce the exact 4-bit operation code the ALU requires.

## Interface

| Port | Dir | Width | Description |
|------|-----|-------|-------------|
| `ALUOp` | in | 2 | Coarse operation class from `control_unit` |
| `funct3` | in | 3 | `instr[14:12]` from ID/EX register |
| `funct7` | in | 7 | `instr[31:25]` from ID/EX register |
| `alu_control` | out | 4 | Exact operation code for the ALU |

## Decoding Logic

```
ALUOp = 00  →  alu_control = 0000 (ADD) — used for loads/stores/jumps
ALUOp = 01  →  alu_control = 0001 (SUB) — used for branch comparison
ALUOp = 10  →  decode from funct3/funct7 (R-type and I-type ALU ops)
```

### `ALUOp = 10` detail

| `funct3` | `funct7` | `alu_control` | Instruction(s) |
|:--------:|:--------:|:---:|---|
| `000` | `0000000` | `0000` | ADD, ADDI |
| `000` | `0100000` | `0001` | SUB |
| `111` | — | `0010` | AND, ANDI |
| `110` | — | `0011` | OR, ORI |
| `100` | — | `0100` | XOR, XORI |
| `001` | — | `0101` | SLL, SLLI |
| `101` | `0000000` | `0110` | SRL, SRLI |
| `101` | `0100000` | `0111` | SRA, SRAI |
| `010` | — | `1000` | SLT, SLTI |
| `011` | — | `1001` | SLTU, SLTIU |

## Source

[`alu_control.v`](alu_control.v)
