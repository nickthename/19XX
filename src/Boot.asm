// Boot.asm
if !{defined __BOOT__} {
define __BOOT__()
print "included Boot.asm\n"

// @ Description
// Japanese 19XXTE+ payload loader and heap reservation.

include "OS.asm"
include "Global.asm"

scope Boot {
    constant PAYLOAD_RAM(0x80380000)

    // @ Description
    // The boot DMA hook mirrors the original 19XX loader, adjusted for the JP ROM.
    // It copies the injected 0x01000000 ROM payload to 0x80380000 before returning
    // to the normal boot flow.
    scope load_: {
        OS.patch_start(0x00001234, 0x80000634)
        j       0x80000438
        nop
        OS.patch_end()

        OS.patch_start(0x00001038, 0x80000438)
        jal     Global.dma_copy_            // original line 1
        addiu   a2, r0, 0x0100              // original line 2
        lui     a0, 0x0100                  // ROM source: 0x01000000
        lui     a1, PAYLOAD_RAM >> 16       // RAM destination: 0x80380000
        jal     Global.dma_copy_
        lui     a2, 0x0001                  // length: 0x10000
        j       load_
        nop
        OS.patch_end()

        j       0x80000638                  // return to the original boot flow
        nop
    }

    // @ Description
    // Reserve the injected payload by capping the main heap at 0x80380000.
    // The JP heap initializer uses this inline block earlier than the US hook point,
    // which avoids jumping into custom code before the boot DMA has copied it.
    scope shrink_heap_: {
        OS.patch_start(0x000076F4, 0x80006AF4)
        lui     t6, PAYLOAD_RAM >> 16       // t6 = new heap end
        sw      a1, 0x0000(a0)              // original line 2
        sw      a2, 0x000C(a0)              // original line 3
        sw      a2, 0x0004(a0)              // original line 4
        jr      ra
        sw      t6, 0x0008(a0)              // original line 6
        OS.patch_end()
    }
}

} // __BOOT__
