// JHoldToPause.asm
if !{defined __J_HOLD_TO_PAUSE__} {
define __J_HOLD_TO_PAUSE__()
print "included JHoldToPause.asm\n"

// @ Description
// Japanese-version hold-to-pause port. This hooks the same two-instruction
// START tap check as original 19XX, adjusted to the JP overlay runtime address.

include "OS.asm"

scope JHoldToPause {
    constant NUM_FRAMES(30)

    scope hold_: {
        // JP if/ifcommon text maps ROM 0x089E30 to RAM 0x8010C2A0.
        // The original 19XX START check site is ROM 0x08F82C, so it runs at 0x80111C9C.
        OS.patch_start(0x0008F82C, 0x80111C9C)
        j       JHoldToPause.hold_
        nop
        _hold_return:
        OS.patch_end()

        // s1 points at the controller struct, s3 is the player index, and t7 is
        // the START result consumed by the original pause branch.
        lhu     t6, 0x0002(s1)              // original button_tap load
        andi    t7, t6, 0x1000              // original START_BUTTON mask

        addiu   sp, sp,-0x0010
        sw      t0, 0x0004(sp)
        sw      t1, 0x0008(sp)
        sw      t2, 0x000C(sp)

        li      t0, input_table
        addu    t0, t0, s3
        lhu     t6, 0x0000(s1)              // button_hold
        andi    t7, t6, 0x1000
        beqz    t7, _end
        or      t1, r0, r0

        _held:
        lb      t1, 0x0000(t0)
        addiu   t1, t1, 0x0001
        li      t2, NUM_FRAMES
        slt     t7, t2, t1
        bnel    t7, r0, _end
        or      t1, r0, r0

        _end:
        sb      t1, 0x0000(t0)
        lw      t0, 0x0004(sp)
        lw      t1, 0x0008(sp)
        lw      t2, 0x000C(sp)
        addiu   sp, sp, 0x0010
        j       _hold_return
        nop

        input_table:
        db      0x00
        db      0x00
        db      0x00
        db      0x00
    }
}

} // __J_HOLD_TO_PAUSE__
