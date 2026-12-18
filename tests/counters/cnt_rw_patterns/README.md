# counters/cnt_rw_patterns

## Method
Writes and reads back a table of six 32-bit bit patterns (`0x00000000`, `0xFFFFFFFF`, `0x55555555`, `0xAAAAAAAA`, `0x00000001`, `0x80000000`) stored in `SBST_RODATA` across both low and high halves of `mhpmcounter3`-`6`, XORing readback mismatches into `SBST_SIG`. Then initializes `mhpmcounter3`-`6` to `0xFFFFFFFF` with zeroed upper halves (`*h`) and executes branches, jumps, and call/return instructions with `mhpmevent3`-`6` enabled to exercise carry/overflow into the upper counter halves.

## Results

## What remains, and why

## Use of AI tools
