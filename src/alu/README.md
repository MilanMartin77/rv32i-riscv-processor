# `alu` — Arithmetic Logic Unit

**Pipeline stage:** EX (Execute)

## Overview

The 32-bit ALU performs all arithmetic, logical, and shift operations required by the RV32I instruction set. It is purely combinational — the result is available in the same cycle as the inputs.

## Interface

| Port | Dir | Width | Description |
|------|-----|-------|-------------|
| `a` | in | 32 | Operand A — forwarded `rs1` value (or PC for some instructions) |
| `b` | in | 32 | Operand B — forwarded `rs2` value **or** sign-extended immediate |
| `alu_control` | in | 4 | Operation select (from `alu_control` module) |
| `result` | out | 32 | Computed result |

## Operation Table

| `alu_control` | Operation | Instruction(s) |
|:---:|---|---|
| `0000` | `a + b` | ADD, ADDI, LW, SW, AUIPC |
| `0001` | `a − b` | SUB, BEQ/BNE comparison |
| `0010` | `a & b` | AND, ANDI |
| `0011` | `a \| b` | OR, ORI |
| `0100` | `a ^ b` | XOR, XORI |
| `0101` | `a << b[4:0]` | SLL, SLLI |
| `0110` | `a >> b[4:0]` (logical) | SRL, SRLI |
| `0111` | `a >>> b[4:0]` (arithmetic) | SRA, SRAI |
| `1000` | `($signed(a) < $signed(b)) ? 1 : 0` | SLT, SLTI |
| `1001` | `(a < b) ? 1 : 0` (unsigned) | SLTU, SLTIU |

## Notes

- Shift amount uses only `b[4:0]` (lower 5 bits), matching the RV32I specification.
- SLT/SLTU write `1` or `0` to the full 32-bit result word.
- No overflow / carry flags are exposed — branch decisions are based on equality comparisons done in `cpu_top`, not on ALU flags.

## Source

[`alu.v`](alu.v)
