# counters/cnt_events_stim

## Method
Configures `mhpmevent3`-`6` and clears `mhpmcounter3`-`6` while inhibited (`0x78`), uninhibits HPM counters, and runs a directed control-flow workload mixing alternating branch outcomes (`beq`/`bne`), unconditional jumps (`jal`/`j`), and subroutine calls/returns (`jal ra`/`ret`). Re-inhibits HPM counters and folds the deltas of `mhpmcounter3`-`6` and `minstret` into `SBST_SIG`.

## Results

## What remains, and why

## Use of AI tools
