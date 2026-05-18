// JDreamSpawn.asm
if !{defined __J_DREAM_SPAWN__} {
define __J_DREAM_SPAWN__()
print "included JDreamSpawn.asm\n"

include "OS.asm"
include "Global.asm"

scope JDreamSpawn {
    // JP mpCollisionGetPlayerMapObjPosition. The original fallback path proved
    // unsafe after hooking, so standard VS spawns come from a copied table and
    // Dream Land gets the 19XX neutral spawn table with team-aware slot remaps.
    OS.patch_start(0x00076714, 0x800FAF14)
    j       hook_
    nop
    OS.patch_end()

    hook_:
    sltiu   t0, a0, 0x0004
    bnez    t0, _valid_player
    nop
    lli     a0, 0x0000

    _valid_player:
    move    t8, a0
    lui     t9, 0x800A
    lbu     t9, 0x2CC9(t9)                  // Global.vs.stage
    sltiu   t0, t9, 0x0011                  // copied table covers stage IDs 0x00..0x10
    bnez    t0, _stage_ok
    nop
    lli     t9, 0x0000

    _stage_ok:
    lli     t0, 0x0006                      // Dream Land
    bne     t9, t0, _load_original_table
    nop

    lui     t0, 0x800A
    lbu     t0, 0x2CCA(t0)                  // Global.vs.teams
    beqz    t0, _load_neutral_table
    nop

    lui     t0, 0x800A
    lbu     t1, 0x2CEC(t0)                  // p1 team
    lbu     t2, 0x2D60(t0)                  // p2 team
    lbu     t3, 0x2DD4(t0)                  // p3 team
    lbu     t4, 0x2E48(t0)                  // p4 team
    sll     t1, t1, 0x0018
    sll     t2, t2, 0x0010
    sll     t3, t3, 0x0008
    or      t1, t1, t2
    or      t1, t1, t3
    or      t1, t1, t4

    li      t0, valid_teams
    _teams_loop:
    lw      t2, 0x0000(t0)
    beqz    t2, _load_neutral_table
    nop
    beq     t1, t2, _teams_match
    nop
    b       _teams_loop
    addiu   t0, t0, 0x0008

    _teams_match:
    addu    t0, t0, t8
    lbu     a0, 0x0004(t0)

    _load_neutral_table:
    li      t0, neutral_table
    b       _set_spawn
    nop

    _load_original_table:
    li      t0, original_table
    sll     t1, t9, 0x0005
    addu    t0, t0, t1

    _set_spawn:
    sll     t1, a0, 0x0003
    addu    t0, t0, t1
    lw      t1, 0x0000(t0)
    sw      t1, 0x0000(a1)
    lw      t1, 0x0004(t0)
    jr      ra
    sw      t1, 0x0004(a1)

    valid_teams:
    dw 0x00000101, 0x00020103
    dw 0x00010001, 0x00010203
    dw 0x00010100, 0x00010302
    dw 0x01010000, 0x00020103
    dw 0x01000100, 0x00010203
    dw 0x01000001, 0x00010302
    dw 0x00000202, 0x00020103
    dw 0x00020002, 0x00010203
    dw 0x00020200, 0x00010302
    dw 0x02020000, 0x00020103
    dw 0x02000200, 0x00010203
    dw 0x02000002, 0x00010302
    dw 0x01010202, 0x00020103
    dw 0x01020102, 0x00010203
    dw 0x01020201, 0x00010302
    dw 0x02020101, 0x00020103
    dw 0x02000201, 0x00010203
    dw 0x02010102, 0x00010302
    dw 0x00000000, 0x00000000

    original_table:
    float32 -0210,  1574
    float32  0765,  1563
    float32  0300,  1515
    float32 -0840,  1526
    float32 -3301,  1869
    float32 -2094,  1708
    float32 -0898,  1593
    float32  0296,  1739
    float32 -1739,  0002
    float32 -0630, -0210
    float32  0630, -0210
    float32  1739,  0002
    float32 -2556,  0572
    float32 -1137,  0011
    float32  0000,  0314
    float32  1745, -0262
    float32 -2400,  1042
    float32 -1110,  1039
    float32  0240,  1042
    float32  1500,  1042
    float32  0629, -0096
    float32  0090,  2409
    float32  0756,  1513
    float32 -0990,  1032
    float32  0000,  0006
    float32 -1397,  0906
    float32  0001,  1545
    float32  1421,  0909
    float32  1200,  0810
    float32 -0660, -0270
    float32  0510,  0090
    float32 -1200, -0270
    float32 -1800,  1318
    float32  1500,  0962
    float32 -1500,  0152
    float32  1800,  1807
    float32  0954,  0150
    float32  1006,  0930
    float32 -0892,  0927
    float32 -0912,  0150
    float32 -0450,  0150
    float32  0450,  0150
    float32  0000,  1701
    float32  1522,  0930
    float32  0660,  0000
    float32  1440,  0000
    float32 -0660,  0000
    float32 -1440,  0000
    float32  0629, -0180
    float32  0090,  2085
    float32  0900,  1140
    float32 -0990,  0828
    float32 -0960,  0135
    float32 -0330,  0045
    float32  0525,  0030
    float32  1545,  0315
    float32  0000,  0003
    float32  0000,  1803
    float32 -1170,  1022
    float32  1200,  1022
    float32  0000,  0000
    float32  0000,  0000
    float32  0000,  0000
    float32  0000,  0000
    float32 -0900,  0001
    float32  0900,  0001
    float32 -0600,  0001
    float32  0600,  0001

    neutral_table:
    float32 -1400,  0910
    float32  1400,  0910
    float32 -1400,  0005
    float32  1400,  0005
}

} // __J_DREAM_SPAWN__
