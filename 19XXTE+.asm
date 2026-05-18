// 19XXTE+.asm
define __TE__()
define __TE_PLUS__() // bass warns on the original __TE+__ symbol name.

origin  0x00000000
insert  "roms/All-Star! Dairantou Smash Brothers (J) [!].z64"

origin  0x00000020
db      "19XXTE+J 1.0"
fill    0x34 - origin(), 0x20

origin  0x01000000
base    0x80380000
include "src/Boot.asm"
include "src/Cheats.asm"
include "src/Settings.asm"
include "src/TimedStock.asm"
include "src/JDreamSpawn.asm"
include "src/JHoldToPause.asm"

scope BootToCSS {
    // The JP title/intro flow differs from US 19XX. This hook catches the first
    // observed transition into the title path, applies defaults once, and routes
    // directly to the VS character select screen.
    OS.patch_start(0x00166404, 0x801322E4)
    j       hook_
    nop
    OS.patch_end()

    hook_:
    lli     at, 0x000A
    bne     v0, at, _end
    nop
    addiu   sp, sp,-0x0008
    sw      t8, 0x0000(sp)
    sw      t9, 0x0004(sp)
    li      t8, booted_flag
    lbu     t9, 0x0000(t8)
    bnez    t9, _restore_end
    nop
    lli     t9, 0x0001
    sb      t9, 0x0000(t8)
    lw      t8, 0x0000(sp)
    lw      t9, 0x0004(sp)
    addiu   sp, sp, 0x0008
    jal     Settings.apply_
    nop
    lui     at, 0x8013
    lli     t9, 0x0001
    sw      t9, 0x2974(at)
    lui     v0, 0x800A
    addiu   v0, v0, 0x2A90
    lli     t8, 0x0010
    sb      t8, 0x0000(v0)
    lli     t7, 0x0009
    jal     0x80005A34                      // request screen transition
    sb      t7, 0x0001(v0)

    _end:
    j       0x80132308
    nop

    _restore_end:
    lw      t8, 0x0000(sp)
    lw      t9, 0x0004(sp)
    addiu   sp, sp, 0x0008
    j       0x80132308
    nop

    booted_flag:
    db      0x00
}

origin  0x1FFFFFF
db      0x00
