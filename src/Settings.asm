// Settings.asm
if !{defined __SETTINGS__} {
define __SETTINGS__()
print "included Settings.asm\n"

// @ Description
// Writes the default tournament VS settings used by 19XXTE+J.

include "OS.asm"
include "Global.asm"

scope Settings {
    constant GAME_MODE(0x03)                // timed stock
    constant TIME(0x08)                     // 8 minutes
    constant STOCKS(0x03)                   // displayed as 4 stocks
    constant TEAM_ATTACK(0x01)              // on
    constant ITEM_FREQUENCY(0x00)           // off

    // @ Description
    // Applies defaults once during the boot-to-CSS transition. This intentionally
    // does not hook menu writes, so players can still change the timer and return
    // to stock mode without having their choice overwritten.
    scope apply_: {
        addiu   sp, sp,-0x0010
        sw      t0, 0x0004(sp)
        sw      t1, 0x0008(sp)

        li      t0, Global.vs.game_mode
        lli     t1, GAME_MODE
        sb      t1, 0x0000(t0)

        li      t0, Global.vs.time
        lli     t1, TIME
        sb      t1, 0x0000(t0)

        li      t0, Global.vs.stocks
        lli     t1, STOCKS
        sb      t1, 0x0000(t0)

        li      t0, Global.vs.team_attack
        lli     t1, TEAM_ATTACK
        sb      t1, 0x0000(t0)

        li      t0, Global.vs.item_frequency
        lli     t1, ITEM_FREQUENCY
        sb      t1, 0x0000(t0)

        lw      t0, 0x0004(sp)
        lw      t1, 0x0008(sp)
        addiu   sp, sp, 0x0010
        jr      ra
        nop
    }
}

} // __SETTINGS__
