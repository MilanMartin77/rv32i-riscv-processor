# `hazard_detection` — Hazard Detection Unit (HDU)

**Pipeline stage:** ID (signal affects IF and ID)

## Overview

The HDU detects **load-use data hazards** — the only hazard that cannot be resolved by forwarding alone. It occurs when a `LW` instruction is in the EX stage and the very next instruction needs the loaded value as a source operand.

When detected, the HDU asserts `stall` for one cycle:
- The IF/ID register is **frozen** (write-enable de-asserted).
- The PC is **held** (no increment).
- The ID/EX register is **flushed** (a NOP bubble is injected).

## Interface

| Port | Dir | Width | Description |
|------|-----|-------|-------------|
| `IDEX_memread` | in | 1 | High when EX-stage instruction is a load (`LW`) |
| `IDEX_rd` | in | 5 | Destination register of the EX-stage load |
| `IFID_rs1` | in | 5 | Source register 1 of the ID-stage instruction |
| `IFID_rs2` | in | 5 | Source register 2 of the ID-stage instruction |
| `stall` | out | 1 | Assert to freeze IF/ID and inject NOP into ID/EX |

## Hazard Example

```asm
lw  x1, 0(x2)     # EX stage  ← IDEX_memread=1, IDEX_rd=1
add x3, x1, x4    # ID stage  ← IFID_rs1=1   → STALL detected
```

**Timeline with stall:**
```
Cycle:    1     2     3     4     5     6
LW:       IF    ID    EX    MEM   WB
ADD:      IF    ID   [NOP]  EX    MEM   WB
                      ↑ bubble inserted
```

After the one-cycle stall, the forwarding unit handles the EX→EX path for the remaining cycle gap.

## Detection Condition

```
stall = IDEX_memread
      ∧ (IDEX_rd ≠ x0)
      ∧ (IDEX_rd = IFID_rs1  ∨  IDEX_rd = IFID_rs2)
```

`x0` is excluded because it is hardwired to zero and can never be a real destination.

## Source

[`hazard_detection.v`](hazard_detection.v)
