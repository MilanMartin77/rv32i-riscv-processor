# `pc` — Program Counter

**Pipeline stage:** IF (Instruction Fetch)

## Overview

The program counter is a 32-bit register that holds the address of the instruction currently being fetched from instruction memory. Every clock cycle it is updated with the value computed by the PC-select multiplexer in `cpu_top`.

## Interface

| Port | Direction | Width | Description |
|------|-----------|-------|-------------|
| `clk` | input | 1 | System clock (rising-edge triggered) |
| `reset` | input | 1 | Synchronous active-high reset — sets PC to `0x00000000` |
| `next_pc` | input | 32 | Next address selected by the PC-select logic |
| `pc` | output | 32 | Current program counter value |

## Behaviour

| Condition | Action |
|-----------|--------|
| `reset == 1` | `pc ← 0x00000000` |
| `next_pc` contains X bits | `pc` holds its current value (prevents X propagation) |
| Normal operation | `pc ← next_pc` |

## PC-Select priority (resolved in `cpu_top`)

```
stall       → pc  (hold)
take_branch → branch_target  (PC + imm)
take_jump   → jump_target    (PC + imm, JAL)
take_jalr   → jalr_target    ((rs1 + imm) & ~1)
default     → pc + 4
```

## Source

[`pc.v`](pc.v)
