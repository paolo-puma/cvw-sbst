# counters/cnt_inhibit_and_enable

## Method
Evaluates counter enable gating across `mcycle` (bit 0), `minstret` (bit 2), and `mhpmcounter3`-`6` (bits 3-6) under two controls: event selectors (`mhpmevent3`-`6` set to `0` versus `1`) and `mcountinhibit` bit masks (`0x08`, `0x05`, `0x78`). Across branches, jumps, and call/return sequences, counter deltas before and after each window are folded into `SBST_SIG`.

## Results

## What remains, and why

## Use of AI tools
