/* SBST test for counters (Zicntr and Zihpm): exercises mcycle, minstret,
 * mhpmcounter3-6 (low/high), mhpmevent3-6, mcountinhibit, and 64-bit diffs. */
#include "sbst.inc"

SBST_BEGIN
    SBST_SIG_INIT
    addi   sp, sp, -112
    sw     ra, 0(sp)
    sw     s0, 4(sp)
    sw     s1, 8(sp)
    sw     s2, 12(sp)
    sw     s3, 16(sp)
    sw     s4, 20(sp)
    sw     s5, 24(sp)
    sw     s6, 28(sp)
    sw     s7, 32(sp)
    sw     s8, 36(sp)
    sw     s9, 40(sp)
    sw     s10, 44(sp)
    sw     s11, 48(sp)

    csrr   t0, mcountinhibit
    sw     t0, 52(sp)
    li     t1, 0x78
    csrs   mcountinhibit, t1

    csrr   t0, mhpmevent3
    sw     t0, 56(sp)
    csrr   t0, mhpmevent4
    sw     t0, 60(sp)
    csrr   t0, mhpmevent5
    sw     t0, 64(sp)
    csrr   t0, mhpmevent6
    sw     t0, 68(sp)

    csrr   t0, mhpmcounter3
    sw     t0, 72(sp)
    csrr   t0, mhpmcounter3h
    sw     t0, 76(sp)
    csrr   t0, mhpmcounter4
    sw     t0, 80(sp)
    csrr   t0, mhpmcounter4h
    sw     t0, 84(sp)
    csrr   t0, mhpmcounter5
    sw     t0, 88(sp)
    csrr   t0, mhpmcounter5h
    sw     t0, 92(sp)
    csrr   t0, mhpmcounter6
    sw     t0, 96(sp)
    csrr   t0, mhpmcounter6h
    sw     t0, 100(sp)

    li     t1, 0x7d
    csrc   mcountinhibit, t1
    li     t0, 1
    csrw   mhpmevent3, t0
    li     t0, 2
    csrw   mhpmevent4, t0
    li     t0, 3
    csrw   mhpmevent5, t0
    li     t0, 4
    csrw   mhpmevent6, t0

    csrw   mhpmcounter3, zero
    csrw   mhpmcounter3h, zero
    csrw   mhpmcounter4, zero
    csrw   mhpmcounter4h, zero
    csrw   mhpmcounter5, zero
    csrw   mhpmcounter5h, zero
    csrw   mhpmcounter6, zero
    csrw   mhpmcounter6h, zero

10: csrr   a4, cycleh
    csrr   a1, cycle
    csrr   t2, cycleh
    bne    a4, t2, 10b

11: csrr   a5, instreth
    csrr   a2, instret
    csrr   t2, instreth
    bne    a5, t2, 11b

    li     s0, 4
12: beq    s0, zero, 14f
    addi   s0, s0, -1
    jal    t1, 13f
13: call   15f
    j      12b
15: ret

14: csrr   t2, instreth
    csrr   a3, instret
    csrr   t0, instreth
    bne    t2, t0, 14b
    sub    t0, a3, a2
    sltu   a3, a3, a2
    sub    t2, t2, a5
    sub    t2, t2, a3
    SBST_SIG t0
    SBST_SIG t2

16: csrr   t2, cycleh
    csrr   a3, cycle
    csrr   t0, cycleh
    bne    t2, t0, 16b
    sub    t0, a3, a1
    sltu   a3, a3, a1
    sub    t2, t2, a4
    sub    t2, t2, a3
    SBST_SIG t0
    SBST_SIG t2

    csrr   a3, hpmcounter3
    SBST_SIG a3
    csrr   a3, hpmcounter4
    SBST_SIG a3
    csrr   a3, hpmcounter5
    SBST_SIG a3
    csrr   a3, hpmcounter6
    SBST_SIG a3

    csrsi  mcountinhibit, 5
    csrr   a1, mcycle
    csrr   a2, minstret
    csrr   a3, mcycle
    sub    a3, a3, a1
    SBST_SIG a3
    csrr   a3, minstret
    sub    a3, a3, a2
    SBST_SIG a3

    li     t0, 0x5a5a
    csrw   mhpmcounter3, t0
    csrr   a3, mhpmcounter3
    SBST_SIG a3
    li     t0, 0x1
    csrw   mhpmcounter3h, t0
    csrr   a3, mhpmcounter3h
    SBST_SIG a3

    li     t1, 0x78
    csrs   mcountinhibit, t1

    lw     t0, 72(sp)
    csrw   mhpmcounter3, t0
    lw     t0, 76(sp)
    csrw   mhpmcounter3h, t0
    lw     t0, 80(sp)
    csrw   mhpmcounter4, t0
    lw     t0, 84(sp)
    csrw   mhpmcounter4h, t0
    lw     t0, 88(sp)
    csrw   mhpmcounter5, t0
    lw     t0, 92(sp)
    csrw   mhpmcounter5h, t0
    lw     t0, 96(sp)
    csrw   mhpmcounter6, t0
    lw     t0, 100(sp)
    csrw   mhpmcounter6h, t0

    lw     t0, 68(sp)
    csrw   mhpmevent6, t0
    lw     t0, 64(sp)
    csrw   mhpmevent5, t0
    lw     t0, 60(sp)
    csrw   mhpmevent4, t0
    lw     t0, 56(sp)
    csrw   mhpmevent3, t0

    lw     t0, 52(sp)
    csrw   mcountinhibit, t0

    lw     s11, 48(sp)
    lw     s10, 44(sp)
    lw     s9, 40(sp)
    lw     s8, 36(sp)
    lw     s7, 32(sp)
    lw     s6, 28(sp)
    lw     s5, 24(sp)
    lw     s4, 20(sp)
    lw     s3, 16(sp)
    lw     s2, 12(sp)
    lw     s1, 8(sp)
    lw     s0, 4(sp)
    lw     ra, 0(sp)
    addi   sp, sp, 112
    ret
SBST_END
