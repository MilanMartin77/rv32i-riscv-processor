# `data_memory` — Data RAM

**Pipeline stage:** MEM (Memory Access)

## Overview

A 256-word (1 KB) read/write data memory. Stores and loads use word-aligned addressing identical to the instruction memory. Writes are clocked; reads are combinational so the result is available within the same pipeline cycle.

## Interface

| Port | Dir | Width | Description |
|------|-----|-------|-------------|
| `clk` | in | 1 | System clock |
| `memread` | in | 1 | Assert to read; result appears on `read_data` |
| `memwrite` | in | 1 | Assert to write `write_data` to `addr` on rising edge |
| `addr` | in | 32 | Byte address (from ALU result in EX/MEM register) |
| `write_data` | in | 32 | Data to store (forwarded `rs2` value) |
| `read_data` | out | 32 | Loaded data word |

## Addressing

Word-aligned: `addr[1:0]` are ignored; word index = `addr[9:2]`.  
Valid byte address range: `0x000` – `0x3FC` (256 words).

## Behaviour

| `memread` | `memwrite` | Action |
|:---------:|:----------:|--------|
| 0 | 0 | `read_data = 0` (no operation) |
| 1 | 0 | `read_data = memory[addr[9:2]]` (combinational) |
| 0 | 1 | `memory[addr[9:2]] ← write_data` (on rising clock edge) |

Simultaneous `memread` and `memwrite` is never asserted by the control unit (LW and SW use separate opcodes).

Both operations are guarded: if `addr` contains any X bits the memory is not accessed, preventing X propagation during startup.

## Source

[`data_memory.v`](data_memory.v)
