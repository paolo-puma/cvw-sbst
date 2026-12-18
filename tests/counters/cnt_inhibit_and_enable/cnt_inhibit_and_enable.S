/* cnt_inhibit_and_enable.S
 * Test mcountinhibit bit masks and mhpmevent3..6 enable/disable (0 vs !=0)
 * on mcycle, minstret, and mhpmcounter3..6.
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

    /* Save current CSRs before modifying them */
    csrr   t0, mcountinhibit
    sw     t0,   28(sp)

    csrr   t0, mhpmevent3
    sw     t0,   32(sp)
    csrr   t0, mhpmevent4
    sw     t0,   36(sp)
    csrr   t0, mhpmevent5
    sw     t0,   40(sp)
    csrr   t0, mhpmevent6
    sw     t0,   44(sp)

    csrr   t0, mhpmcounter3
    sw     t0,   48(sp)
    csrr   t0, mhpmcounter3h
    sw     t0,   52(sp)
    csrr   t0, mhpmcounter4
    sw     t0,   56(sp)
    csrr   t0, mhpmcounter4h
    sw     t0,   60(sp)
    csrr   t0, mhpmcounter5
    sw     t0,   64(sp)
    csrr   t0, mhpmcounter5h
    sw     t0,   68(sp)
    csrr   t0, mhpmcounter6
    sw     t0,   72(sp)
    csrr   t0, mhpmcounter6h
    sw     t0,   76(sp)

    /* ------------------------------------------------------------
     * Phase 1: mhpmevent3..6 == 0 (disabled) even when uninhibited
     * ------------------------------------------------------------ */
    csrw   mhpmevent3, zero
    csrw   mhpmevent4, zero
    csrw   mhpmevent5, zero
    csrw   mhpmevent6, zero

    csrw   mhpmcounter3, zero
    csrw   mhpmcounter4, zero
    csrw   mhpmcounter5, zero
    csrw   mhpmcounter6, zero

    /* Uninhibit bits 3..6 (0x78) while mhpmevent3..6 are 0 */
    li     t1, 0x78
    csrc   mcountinhibit, t1

    csrr   s0, mhpmcounter3
    csrr   s1, mhpmcounter4
    csrr   s2, mhpmcounter5
    csrr   s3, mhpmcounter6

    /* Execute branches, jump, and call/ret */
    li     t2, 2
1:  beq    t2, zero, 2f
    addi   t2, t2, -1
    jal    t3, 3f
3:  jal    ra, 4f
    j      1b
4:  ret
2:
    csrr   s4, mhpmcounter3
    sub    s4, s4, s0
    SBST_SIG s4

    csrr   s4, mhpmcounter4
    sub    s4, s4, s1
    SBST_SIG s4

    csrr   s4, mhpmcounter5
    sub    s4, s4, s2
    SBST_SIG s4

    csrr   s4, mhpmcounter6
    sub    s4, s4, s3
    SBST_SIG s4

    /* ------------------------------------------------------------
     * Phase 2: Enable mhpmevent3..6 != 0, test selective inhibition
     * ------------------------------------------------------------ */
    li     t0, 1
    csrw   mhpmevent3, t0
    csrw   mhpmevent4, t0
    csrw   mhpmevent5, t0
    csrw   mhpmevent6, t0

    /* Case 2a: Inhibit ONLY counter 3 (bit 3 = 0x08), allow 4..6 */
    csrw   mhpmcounter3, zero
    csrw   mhpmcounter4, zero
    csrw   mhpmcounter5, zero
    csrw   mhpmcounter6, zero

    li     t1, 0x78
    csrc   mcountinhibit, t1
    li     t1, 0x08
    csrs   mcountinhibit, t1

    csrr   s0, mhpmcounter3
    csrr   s1, mhpmcounter4

    jal    t3, 5f
5:  jal    ra, 6f
    j      7f
6:  ret
7:
    csrs   mcountinhibit, t1      /* re-inhibit bit 3 */

    csrr   s2, mhpmcounter3
    sub    s2, s2, s0
    SBST_SIG s2

    csrr   s3, mhpmcounter4
    sub    s3, s3, s1
    SBST_SIG s3

    /* Case 2b: Inhibit mcycle (bit 0 = 0x01) and minstret (bit 2 = 0x04)
     * together (0x05), uninhibit HPM3..6 (0x78)
     */
    li     t1, 0x78
    csrc   mcountinhibit, t1
    li     t1, 0x05
    csrs   mcountinhibit, t1

    csrr   s0, mcycle
    csrr   s1, minstret
    csrr   s2, mhpmcounter5

    jal    ra, 8f
    j      9f
8:  ret
9:
    csrr   s3, mcycle
    sub    s3, s3, s0
    SBST_SIG s3

    csrr   s3, minstret
    sub    s3, s3, s1
    SBST_SIG s3

    csrr   s3, mhpmcounter5
    sub    s3, s3, s2
    SBST_SIG s3

    /* Re-enable mcycle and minstret (clear bits 0 and 2 = 0x05) */
    li     t1, 0x05
    csrc   mcountinhibit, t1

    /* Case 2c: Inhibit all HPM3..6 (0x78) while mcycle/minstret run */
    li     t1, 0x78
    csrs   mcountinhibit, t1

    csrr   s0, mhpmcounter3
    csrr   s1, mhpmcounter4
    csrr   s2, mhpmcounter5
    csrr   s3, mhpmcounter6

    jal    t3, 10f
10: jal    ra, 11f
    j      12f
11: ret
12:
    csrr   s4, mhpmcounter3
    sub    s4, s4, s0
    SBST_SIG s4

    csrr   s4, mhpmcounter4
    sub    s4, s4, s1
    SBST_SIG s4

    csrr   s4, mhpmcounter5
    sub    s4, s4, s2
    SBST_SIG s4

    csrr   s4, mhpmcounter6
    sub    s4, s4, s3
    SBST_SIG s4

    /* ------------------------------------------------------------
     * Phase 3: Restore counters, mhpmevent3..6, mcountinhibit (last),
     * and callee-saved registers
     * ------------------------------------------------------------ */
    lw     t0,   48(sp)
    csrw   mhpmcounter3, t0
    lw     t0,   52(sp)
    csrw   mhpmcounter3h, t0
    lw     t0,   56(sp)
    csrw   mhpmcounter4, t0
    lw     t0,   60(sp)
    csrw   mhpmcounter4h, t0
    lw     t0,   64(sp)
    csrw   mhpmcounter5, t0
    lw     t0,   68(sp)
    csrw   mhpmcounter5h, t0
    lw     t0,   72(sp)
    csrw   mhpmcounter6, t0
    lw     t0,   76(sp)
    csrw   mhpmcounter6h, t0

    lw     t0,   32(sp)
    csrw   mhpmevent3, t0
    lw     t0,   36(sp)
    csrw   mhpmevent4, t0
    lw     t0,   40(sp)
    csrw   mhpmevent5, t0
    lw     t0,   44(sp)
    csrw   mhpmevent6, t0

    lw     t0,   28(sp)
    csrw   mcountinhibit, t0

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
