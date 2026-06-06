# `instruction_memory` — Instruction ROM

**Pipeline stage:** IF (Instruction Fetch)

## Overview

A 256-word (1 KB) read-only memory that stores the program to be executed. It is initialised at simulation start by reading a plain-text hex file (`program.mem`). The memory is purely combinational on the read path — the instruction is available in the same cycle as the address.

## Interface

| Port | Direction | Width | Description |
|------|-----------|-------|-------------|
| `addr` | input | 32 | Byte address from the program counter |
| `instr` | output | 32 | 32-bit instruction word at that address |

## Addressing

The processor uses **word-aligned** addressing. Bits `[1:0]` of the byte address are always `00` for valid RISC-V instructions and are ignored internally. The effective word index is `addr[9:2]`, giving access to words `0–255`.

```
addr[31:10]  addr[9:2]   addr[1:0]
 (ignored)   word index  (always 00)
```

## Loading a Program

Place a `program.mem` file in the simulator working directory before running. Each line should contain one 32-bit hex word (no `0x` prefix):

```
00500093   // addi x1, x0, 5
00A00113   // addi x2, x0, 10
00208133   // add  x3, x1, x2
...
```

Use [RARS](https://github.com/TheThirdOne/rars) or the [Venus online assembler](https://venus.kvakil.me/) to assemble RISC-V assembly into this format.

## Source

[`instruction_memory.v`](instruction_memory.v)
