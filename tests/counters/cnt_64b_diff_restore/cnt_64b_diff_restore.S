/* cnt_64b_diff_restore.S
 * Coherent 64-bit counter reads (hi -> lo -> hi), 64-bit delta with borrow,
 * and clean CSR/GPR restoration.
 */
#include "sbst.inc"

SBST_BEGIN
    SBST_SIG_INIT

    /* Allocate 128-byte stack frame (16-byte aligned) */
    addi   sp, sp, -128
    sw     ra,    0(sp)
    sw     s0,    4(sp)
    sw     s1,    8(sp)
    sw     s2,   12(sp)
    sw     s3,   16(sp)
    sw     s4,   20(sp)
    sw     s5,   24(sp)
    sw     s6,   28(sp)
    sw     s7,   32(sp)

    /* Save CSRs before test */
    csrr   t0, mcountinhibit
    sw     t0,   36(sp)

    csrr   t0, mhpmevent3
    sw     t0,   40(sp)
    csrr   t0, mhpmevent4
    sw     t0,   44(sp)
    csrr   t0, mhpmevent5
    sw     t0,   48(sp)
    csrr   t0, mhpmevent6
    sw     t0,   52(sp)

    csrr   t0, mhpmcounter3
    sw     t0,   56(sp)
    csrr   t0, mhpmcounter3h
    sw     t0,   60(sp)
    csrr   t0, mhpmcounter4
    sw     t0,   64(sp)
    csrr   t0, mhpmcounter4h
    sw     t0,   68(sp)
    csrr   t0, mhpmcounter5
    sw     t0,   72(sp)
    csrr   t0, mhpmcounter5h
    sw     t0,   76(sp)
    csrr   t0, mhpmcounter6
    sw     t0,   80(sp)
    csrr   t0, mhpmcounter6h
    sw     t0,   84(sp)

    /* ------------------------------------------------------------
     * Part 1: Coherent 64-bit read (hi -> lo -> hi) on mcycle & minstret
     * Snapshot 1 -> small execution window -> Snapshot 2 -> 64-bit diff
     * ------------------------------------------------------------ */
read_mcycle_snap1:
    csrr   s0, mcycleh            /* hi1 */
    csrr   s1, mcycle             /* lo1 */
    csrr   t0, mcycleh            /* hi2 */
    bne    s0, t0, read_mcycle_snap1

    csrr   s2, minstreth          /* instret hi1 */
    csrr   s3, minstret           /* instret lo1 */
    csrr   t0, minstreth          /* instret hi2 */
    bne    s2, t0, read_mcycle_snap1

    /* Workload window */
    li     t1, 8
win_loop:
    beq    t1, zero, win_done
    addi   t1, t1, -1
    jal    t2, win_step
win_step:
    j      win_loop
win_done:

read_mcycle_snap2:
    csrr   s4, mcycleh            /* hi1 */
    csrr   s5, mcycle             /* lo1 */
    csrr   t0, mcycleh            /* hi2 */
    bne    s4, t0, read_mcycle_snap2

    csrr   s6, minstreth          /* instret hi1 */
    csrr   s7, minstret           /* instret lo1 */
    csrr   t0, minstreth          /* instret hi2 */
    bne    s6, t0, read_mcycle_snap2

    /* 64-bit difference for mcycle: (s4:s5) - (s0:s1) */
    sub    t2, s5, s1             /* diff_lo */
    sltu   t3, s5, s1             /* borrow = 1 if lo2 < lo1 */
    sub    t4, s4, s0             /* diff_hi_raw */
    sub    t4, t4, t3             /* diff_hi */
    SBST_SIG t2
    SBST_SIG t4
    SBST_SIG t3

    /* 64-bit difference for minstret: (s6:s7) - (s2:s3) */
    sub    t2, s7, s3             /* diff_lo */
    sltu   t3, s7, s3             /* borrow */
    sub    t4, s6, s2             /* diff_hi_raw */
    sub    t4, t4, t3             /* diff_hi */
    SBST_SIG t2
    SBST_SIG t4
    SBST_SIG t3

    /* ------------------------------------------------------------
     * Part 2: 64-bit snapshot & wrap/carry check on mhpmcounter3
     * ------------------------------------------------------------ */
    li     t0, 0x08               /* bit 3 = counter 3 */
    csrs   mcountinhibit, t0

    li     t1, 1
    csrw   mhpmevent3, t1
    csrw   mhpmcounter3h, t1
    li     t2, 5
    csrw   mhpmcounter3, t2

read_hpm3_s1:
    csrr   s0, mhpmcounter3h
    csrr   s1, mhpmcounter3
    csrr   t0, mhpmcounter3h
    bne    s0, t0, read_hpm3_s1

    /* Force lo to 0xFFFFFFFD (-3) so branches wrap lo past 0xFFFFFFFF */
    li     t2, -3
    csrw   mhpmcounter3, t2
    csrw   mhpmcounter3h, t1

read_hpm3_s2:
    csrr   s2, mhpmcounter3h
    csrr   s3, mhpmcounter3
    csrr   t0, mhpmcounter3h
    bne    s2, t0, read_hpm3_s2

    li     t0, 0x08
    csrc   mcountinhibit, t0
    beq    zero, zero, b_wrap1
b_wrap1:
    beq    zero, zero, b_wrap2
b_wrap2:
    beq    zero, zero, b_wrap3
b_wrap3:
    csrs   mcountinhibit, t0

read_hpm3_s3:
    csrr   s4, mhpmcounter3h
    csrr   s5, mhpmcounter3
    csrr   t0, mhpmcounter3h
    bne    s4, t0, read_hpm3_s3

    /* Compare s5:s4 against s3:s2 (with borrow check) */
    sub    t2, s5, s3
    sltu   t3, s5, s3
    sub    t4, s4, s2
    sub    t4, t4, t3
    SBST_SIG t2
    SBST_SIG t4
    SBST_SIG t3

    /* Also fold snapshot values to tie state to signature */
    SBST_SIG s0
    SBST_SIG s1
    SBST_SIG s4
    SBST_SIG s5

    /* ------------------------------------------------------------
     * Part 3: Restore counters, mhpmevent3..6, mcountinhibit (last),
     * and callee-saved registers
     * ------------------------------------------------------------ */
    lw     t0,   56(sp)
    csrw   mhpmcounter3, t0
    lw     t0,   60(sp)
    csrw   mhpmcounter3h, t0
    lw     t0,   64(sp)
    csrw   mhpmcounter4, t0
    lw     t0,   68(sp)
    csrw   mhpmcounter4h, t0
    lw     t0,   72(sp)
    csrw   mhpmcounter5, t0
    lw     t0,   76(sp)
    csrw   mhpmcounter5h, t0
    lw     t0,   80(sp)
    csrw   mhpmcounter6, t0
    lw     t0,   84(sp)
    csrw   mhpmcounter6h, t0

    lw     t0,   40(sp)
    csrw   mhpmevent3, t0
    lw     t0,   44(sp)
    csrw   mhpmevent4, t0
    lw     t0,   48(sp)
    csrw   mhpmevent5, t0
    lw     t0,   52(sp)
    csrw   mhpmevent6, t0

    lw     t0,   36(sp)
    csrw   mcountinhibit, t0

    lw     s7,   32(sp)
    lw     s6,   28(sp)
    lw     s5,   24(sp)
    lw     s4,   20(sp)
    lw     s3,   16(sp)
    lw     s2,   12(sp)
    lw     s1,    8(sp)
    lw     s0,    4(sp)
    lw     ra,    0(sp)
    addi   sp, sp, 128
    ret
SBST_END
