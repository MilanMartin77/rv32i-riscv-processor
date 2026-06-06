# `pipeline_registers` — IF/ID · ID/EX · EX/MEM · MEM/WB

All four inter-stage pipeline registers live in this file. Each is an independent module instantiated in `cpu_top`.

---

## `IF_ID` — Instruction Fetch / Instruction Decode

Latches the PC and raw instruction word at the end of the IF stage.

| Port | Dir | Width | Description |
|------|-----|-------|-------------|
| `clk` | in | 1 | System clock |
| `reset` | in | 1 | Clears register (NOP bubble) |
| `write_enable` | in | 1 | De-asserted by HDU on a load-use stall |
| `flush` | in | 1 | Asserted by branch/jump logic to discard speculative fetch |
| `pc_in / pc_out` | in/out | 32 | Program counter |
| `instr_in / instr_out` | in/out | 32 | Fetched instruction |

**Priority:** `reset` = `flush` > `write_enable` (hold when 0).

---

## `ID_EX` — Instruction Decode / Execute

Latches register values, the sign-extended immediate, source/destination register addresses, `funct3/7`, and all control signals. The control inputs are **externally zeroed** by `cpu_top` when a stall or flush is in progress, injecting a NOP bubble.

| Group | Ports |
|-------|-------|
| Datapath | `pc`, `reg_data1`, `reg_data2`, `imm`, `rs1`, `rs2`, `rd`, `funct3`, `funct7` |
| Control | `regwrite`, `memread`, `memwrite`, `branch`, `jump`, `jalr`, `alusrc`, `ALUOp` |

---

## `EX_MEM` — Execute / Memory Access

Latches the ALU result, the (forwarded) `rs2` value for stores, the destination register, and memory/writeback control signals.

| Port | Dir | Width | Description |
|------|-----|-------|-------------|
| `alu_result` | in/out | 32 | ALU output (address for LW/SW, result for R/I-type) |
| `reg_data2` | in/out | 32 | Forwarded `rs2` — data to write for SW |
| `rd` | in/out | 5 | Destination register |
| `regwrite` | in/out | 1 | Write-back enable |
| `memread` | in/out | 1 | Data memory read enable |
| `memwrite` | in/out | 1 | Data memory write enable |

---

## `MEM_WB` — Memory Access / Write-Back

Latches memory read data, the ALU result pass-through, and the write-back control signals.

| Port | Dir | Width | Description |
|------|-----|-------|-------------|
| `mem_data` | in/out | 32 | Data read from data memory (LW) |
| `alu_result` | in/out | 32 | Pass-through ALU result (R/I-type, SW addr) |
| `rd` | in/out | 5 | Destination register |
| `regwrite` | in/out | 1 | Write-back enable |
| `memread` | in/out | 1 | Selects `mem_data` vs `alu_result` in write-back MUX |

---

## Bubble Injection Summary

| Register | How a NOP is injected |
|----------|----------------------|
| IF/ID | `flush=1` or `reset=1` clears `instr_out` to `0x00000000` |
| ID/EX | `cpu_top` zeros all control inputs before clocking when `stall\|flush` |
| EX/MEM | No explicit flush needed — stale instruction carries `regwrite=0`, `memwrite=0` |
| MEM/WB | Same — harmless once control signals are cleared upstream |

## Source

[`pipeline_registers.v`](pipeline_registers.v)
