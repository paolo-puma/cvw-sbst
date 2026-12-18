/* cnt_events_stim.S
 * Targeted stimulus of hardware events wired to mcycle, minstret,
 * and mhpmcounter3..6.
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

    /* Save CSRs before test */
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

    /* Inhibit HPM3-6 (0x78) while configuring event enables and counters */
    li     t1, 0x78
    csrs   mcountinhibit, t1

    /* Enable mhpmevent3..6 (!= 0) and zero HPM3-6 counters */
    li     t0, 1
    csrw   mhpmevent3, t0
    csrw   mhpmevent4, t0
    csrw   mhpmevent5, t0
    csrw   mhpmevent6, t0

    csrw   mhpmcounter3, zero
    csrw   mhpmcounter3h, zero
    csrw   mhpmcounter4, zero
    csrw   mhpmcounter4h, zero
    csrw   mhpmcounter5, zero
    csrw   mhpmcounter5h, zero
    csrw   mhpmcounter6, zero
    csrw   mhpmcounter6h, zero

    /* Uninhibit HPM3-6 (clear bits 3..6 = 0x78) */
    csrc   mcountinhibit, t1

    /* Snapshot initial counters before stimulus */
    csrr   s0, mhpmcounter3
    csrr   s1, mhpmcounter4
    csrr   s2, mhpmcounter5
    csrr   s3, mhpmcounter6
    csrr   s4, minstret

    /* ------------------------------------------------------------
     * Stimulus 1: Branch instructions & alternating branch outcomes
     * ------------------------------------------------------------ */
    li     t2, 6
    li     t3, 0

branch_loop:
    beq    t2, zero, branch_done
    addi   t2, t2, -1
    andi   t4, t3, 1
    addi   t3, t3, 1
    beq    t4, zero, br_taken_path
    bne    t4, zero, br_nottaken_path

br_taken_path:
    jal    t5, br_join
br_nottaken_path:
    nop
br_join:
    j      branch_loop

branch_done:
    /* ------------------------------------------------------------
     * Stimulus 2: Non-return jumps and returns
     * ------------------------------------------------------------ */
    jal    t5, jump_target_1
jump_target_1:
    jal    ra, call_ret_sub_1
    jal    ra, call_ret_sub_2
    j      after_calls

call_ret_sub_1:
    addi   t5, t5, 1
    ret

call_ret_sub_2:
    addi   t5, t5, 2
    ret

after_calls:
    /* Re-inhibit HPM3-6 (0x78) to freeze counts during readout */
    li     t1, 0x78
    csrs   mcountinhibit, t1

    /* Capture deltas and fold into signature */
    csrr   t0, mhpmcounter3
    sub    s0, t0, s0
    SBST_SIG s0

    csrr   t0, mhpmcounter4
    sub    s1, t0, s1
    SBST_SIG s1

    csrr   t0, mhpmcounter5
    sub    s2, t0, s2
    SBST_SIG s2

    csrr   t0, mhpmcounter6
    sub    s3, t0, s3
    SBST_SIG s3

    csrr   t0, minstret
    sub    s4, t0, s4
    SBST_SIG s4

    /* ------------------------------------------------------------
     * Restore counters, mhpmevent3..6, mcountinhibit (last),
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
