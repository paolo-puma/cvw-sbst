# counters/cnt_64b_diff_restore

## Method
Performs coherent 64-bit reads (`hi -> lo -> hi` retry on upper-half mismatch) and 64-bit subtraction with borrow (`sltu`) on `mcycle`/`minstret` across a branch-and-jump workload, then tests `mhpmcounter3`/`mhpmcounter3h` across a branch sequence initialized near `0xFFFFFFFD` (`-3`) to observe wrap/carry behavior and folds deltas and snapshots into `SBST_SIG`.

## Results

## What remains, and why

## Use of AI tools
