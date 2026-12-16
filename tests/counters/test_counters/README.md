# counters/test_counters

## Method
Exercises the `counters` module (`Zicntr` and `Zihpm` on `cnt` / `syn_polito_rv32icnt`) by configuring `mhpmevent3`-`6`, clearing/writing low and high halves of `mhpmcounter3`-`6`, reading 64-bit `cycle` and `instret` with carry checks, recording only differences in `SBST_SIG`, testing `mcountinhibit` inhibition, and restoring saved registers and CSRs.

## Results
To be recorded from the reference netlist (`make report` and `make fault` with `faults/counters.sff`) once compilation with `zicntr` support is available.

## What remains, and why
To be filled with the remaining undetected faults (`ND`) classes and hand-inspected fault examples once `make fault` output is available.

## Use of AI tools
Drafted with AI assistance to structure the assembly routine and README template; every line, register/CSR restoration, and simulation result will be verified directly on the testbench and fault simulator.
