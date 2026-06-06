# `register_file` — General-Purpose Register Bank

**Pipeline stage:** ID (read) / WB (write)

## Overview

The register file contains 32 general-purpose 32-bit registers (`x0`–`x31`) following the RISC-V ABI. Register `x0` is permanently zero — any write to it is silently dropped.

Reads are **asynchronous** (result is available combinationally), while writes are **synchronous** (latched on the rising clock edge from the WB stage).

## Interface

| Port | Dir | Width | Description |
|------|-----|-------|-------------|
| `clk` | in | 1 | System clock |
| `regwrite` | in | 1 | Write-enable signal from WB stage |
| `rs1` | in | 5 | Source register 1 address |
| `rs2` | in | 5 | Source register 2 address |
| `rd` | in | 5 | Destination register address (WB stage) |
| `write_data` | in | 32 | Data to write into `rd` |
| `read_data1` | out | 32 | Value of register `rs1` (combinational) |
| `read_data2` | out | 32 | Value of register `rs2` (combinational) |

## Read-During-Write Behaviour

Because reads are asynchronous and writes are synchronous, a read of the same register being written in the same cycle will return the **old** value. The forwarding unit in the EX stage handles this by forwarding `write_back_data` from the WB stage when needed (`forwardA/B == 2'b01`).

## RISC-V Register Conventions

| Register | ABI Name | Conventional Use |
|----------|----------|-----------------|
| x0 | zero | Hardwired 0 |
| x1 | ra | Return address |
| x2 | sp | Stack pointer |
| x5–x7, x28–x31 | t0–t6 | Temporaries |
| x10–x17 | a0–a7 | Function arguments / return values |
| x18–x27 | s0–s11 | Saved registers |

## Source

[`register_file.v`](register_file.v)
