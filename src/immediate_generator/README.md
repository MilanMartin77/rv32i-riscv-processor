# `immediate_generator` — Immediate Extractor & Sign-Extender

**Pipeline stage:** ID (Instruction Decode)

## Overview

RISC-V scatters immediate bits across the instruction word differently for each encoding format. This module reassembles those bits in the correct order and sign-extends the result to 32 bits.

## Interface

| Port | Dir | Width | Description |
|------|-----|-------|-------------|
| `instr` | in | 32 | Raw instruction word from the IF/ID register |
| `imm` | out | 32 | Sign-extended 32-bit immediate |

## Encoding Formats

### I-type  *(ADDI, LW, JALR, …)*
```
[31:20] → imm[11:0], sign-extended from bit 31
```

### S-type  *(SW)*
```
[31:25] → imm[11:5]
[11:7]  → imm[4:0]
sign-extended from bit 31
```

### B-type  *(BEQ, BNE)*
```
[31]    → imm[12]  (sign bit)
[7]     → imm[11]
[30:25] → imm[10:5]
[11:8]  → imm[4:1]
         imm[0] = 0  (always word-aligned target)
sign-extended from bit 31
```

### U-type  *(LUI, AUIPC)*
```
[31:12] → imm[31:12]
          imm[11:0] = 0
```

### J-type  *(JAL)*
```
[31]    → imm[20]  (sign bit)
[19:12] → imm[19:12]
[20]    → imm[11]
[30:21] → imm[10:1]
          imm[0] = 0  (always instruction-aligned)
sign-extended from bit 31
```

## Source

[`immediate_generator.v`](immediate_generator.v)
