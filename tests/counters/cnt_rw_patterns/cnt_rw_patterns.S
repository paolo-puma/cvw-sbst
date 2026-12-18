/* cnt_rw_patterns.S
 * Test read/write bit patterns on counters (low/high) and carry into upper halves.
 */
#include "sbst.inc"

SBST_RODATA
rw_patterns:
    .word 0x00000000
    .word 0xffffffff
    .word 0x55555555
    .word 0xaaaaaaaa
    .word 0x00000001
    .word 0x80000000
rw_patterns_end:

SBST_BEGIN
    SBST_SIG_INIT

    /* Save callee-saved registers & CSRs on stack */
    addi   sp, sp, -128
    sw     ra,   0(sp)
    sw     s0,   4(sp)
    sw     s1,   8(sp)
    sw     s2,  12(sp)
    sw     s3,  16(sp)
    sw     s4,  20(sp)
    sw     s5,  24(sp)

    csrr   t0, mcountinhibit
    sw     t0,  28(sp)

    /* Inhibit HPM3-6 (bits 3..6 = 0x78) while writing/reading patterns */
    li     t1, 0x78
    csrs   mcountinhibit, t1

    csrr   t0, mhpmevent3
    sw     t0,  32(sp)
    csrr   t0, mhpmevent4
    sw     t0,  36(sp)
    csrr   t0, mhpmevent5
    sw     t0,  40(sp)
    csrr   t0, mhpmevent6
    sw     t0,  44(sp)

    csrr   t0, mhpmcounter3
    sw     t0,  48(sp)
    csrr   t0, mhpmcounter3h
    sw     t0,  52(sp)
    csrr   t0, mhpmcounter4
    sw     t0,  56(sp)
    csrr   t0, mhpmcounter4h
    sw     t0,  60(sp)
    csrr   t0, mhpmcounter5
    sw     t0,  64(sp)
    csrr   t0, mhpmcounter5h
    sw     t0,  68(sp)
    csrr   t0, mhpmcounter6
    sw     t0,  72(sp)
    csrr   t0, mhpmcounter6h
    sw     t0,  76(sp)

    /* 1) Bit-pattern R/W on mhpmcounter3..6 and mhpmcounter3h..6h */
    la     s0, rw_patterns
    la     s1, rw_patterns_end

1:
    beq    s0, s1, 2f
    lw     s2, 0(s0)              /* pattern */

    /* Counter 3 (lo & hi) */
    csrw   mhpmcounter3, s2
    csrr   s3, mhpmcounter3
    xor    s4, s3, s2
    SBST_SIG s4

    csrw   mhpmcounter3h, s2
    csrr   s3, mhpmcounter3h
    xor    s4, s3, s2
    SBST_SIG s4

    /* Counter 4 (lo & hi) */
    csrw   mhpmcounter4, s2
    csrr   s3, mhpmcounter4
    xor    s4, s3, s2
    SBST_SIG s4

    csrw   mhpmcounter4h, s2
    csrr   s3, mhpmcounter4h
    xor    s4, s3, s2
    SBST_SIG s4

    /* Counter 5 (lo & hi) */
    csrw   mhpmcounter5, s2
    csrr   s3, mhpmcounter5
    xor    s4, s3, s2
    SBST_SIG s4

    csrw   mhpmcounter5h, s2
    csrr   s3, mhpmcounter5h
    xor    s4, s3, s2
    SBST_SIG s4

    /* Counter 6 (lo & hi) */
    csrw   mhpmcounter6, s2
    csrr   s3, mhpmcounter6
    xor    s4, s3, s2
    SBST_SIG s4

    csrw   mhpmcounter6h, s2
    csrr   s3, mhpmcounter6h
    xor    s4, s3, s2
    SBST_SIG s4

    addi   s0, s0, 4
    j      1b

2:
    /* 2) Carry test into upper half (*h) for counters 3..6:
     * Set mhpmevent3..6 != 0, counterXh = 0, counterX = 0xFFFFFFFF,
     * uninhibit X, execute instructions to trigger events, then re-inhibit.
     */
    li     t2, 1
    csrw   mhpmevent3, t2
    csrw   mhpmevent4, t2
    csrw   mhpmevent5, t2
    csrw   mhpmevent6, t2

    li     s5, 0xffffffff

    /* --- Carry on counter 3 --- */
    csrw   mhpmcounter3h, zero
    csrw   mhpmcounter3, s5
    li     t3, 0x08               /* bit 3 = counter 3 */
    csrc   mcountinhibit, t3
    beq    zero, zero, 3f         /* branch instruction */
3:  nop
    csrs   mcountinhibit, t3
    csrr   s3, mhpmcounter3h
    csrr   s4, mhpmcounter3
    SBST_SIG s3
    SBST_SIG s4

    /* --- Carry on counter 4 --- */
    csrw   mhpmcounter4h, zero
    csrw   mhpmcounter4, s5
    li     t3, 0x10               /* bit 4 = counter 4 */
    csrc   mcountinhibit, t3
    jal    t4, 4f                 /* jump instruction */
4:  nop
    csrs   mcountinhibit, t3
    csrr   s3, mhpmcounter4h
    csrr   s4, mhpmcounter4
    SBST_SIG s3
    SBST_SIG s4

    /* --- Carry on counters 5 & 6 --- */
    csrw   mhpmcounter5h, zero
    csrw   mhpmcounter5, s5
    csrw   mhpmcounter6h, zero
    csrw   mhpmcounter6, s5
    li     t3, 0x60               /* bits 5..6 = counters 5..6 */
    csrc   mcountinhibit, t3
    jal    ra, 5f                 /* sets ra, then ret triggers return event */
    j      6f
5:  ret
6:  csrs   mcountinhibit, t3
    csrr   s3, mhpmcounter5h
    csrr   s4, mhpmcounter5
    SBST_SIG s3
    SBST_SIG s4
    csrr   s3, mhpmcounter6h
    csrr   s4, mhpmcounter6
    SBST_SIG s3
    SBST_SIG s4

    /* Restore counters, mhpmevent3..6, and mcountinhibit (last) */
    lw     t0,  48(sp)
    csrw   mhpmcounter3, t0
    lw     t0,  52(sp)
    csrw   mhpmcounter3h, t0
    lw     t0,  56(sp)
    csrw   mhpmcounter4, t0
    lw     t0,  60(sp)
    csrw   mhpmcounter4h, t0
    lw     t0,  64(sp)
    csrw   mhpmcounter5, t0
    lw     t0,  68(sp)
    csrw   mhpmcounter5h, t0
    lw     t0,  72(sp)
    csrw   mhpmcounter6, t0
    lw     t0,  76(sp)
    csrw   mhpmcounter6h, t0

    lw     t0,  32(sp)
    csrw   mhpmevent3, t0
    lw     t0,  36(sp)
    csrw   mhpmevent4, t0
    lw     t0,  40(sp)
    csrw   mhpmevent5, t0
    lw     t0,  44(sp)
    csrw   mhpmevent6, t0

    lw     t0,  28(sp)
    csrw   mcountinhibit, t0

    lw     s5,  24(sp)
    lw     s4,  20(sp)
    lw     s3,  16(sp)
    lw     s2,  12(sp)
    lw     s1,   8(sp)
    lw     s0,   4(sp)
    lw     ra,   0(sp)
    addi   sp, sp, 128
    ret
SBST_END
