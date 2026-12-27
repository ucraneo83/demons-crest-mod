; =====================================================================
;  Autosave (v4.0)
;
;  Two save slots in battery-backed SRAM ($70:0000, 2 KB):
;    CHECKPOINT    - written every time you enter an area of a stage, and
;                    whenever your items or the game's event flags change.
;                    Loading it puts you at the entrance of that area.
;    MAIN PROGRESS - written when you enter a stage, when you reach the
;                    world map, and whenever your items or event flags
;                    change (every boss reward). Loading it puts you on
;                    the world map.
;  Each slot is kept twice (alternating copies with a sequence number and
;  a checksum), so a save cut off by a power loss falls back to the
;  previous one.
;
;  Title screen: CONTINUE now opens a small menu (CHECKPOINT / MAIN
;  PROGRESS / PASSWORD) when a save exists. Passwords work as before.
;  When you die, the game's own RETRY already restarts the area you're in,
;  which is the checkpoint.
; =====================================================================

; ---------------------------------------------------------------------
;  hooks
; ---------------------------------------------------------------------
pushpc
org $00FFD6
    db $02                  ; ROM + RAM + battery
org $00FFD8
    db $01                  ; 2 KB SRAM
org $80829B                 ; every change of game mode
    JML ModeHook
org $84C074                 ; password screen, every frame
    JML PwHook
org $848061                 ; OPTIONS screen, every frame (its flames)
    JSL OptHook
org $80AA29                 ; title menu, every frame
    JML TitleHook
org $80F87B                 ; objects: new animation frame
    JSL AnimHook            ; (ADC $7F1000,x / STA $16; $80:F881 is a
    NOP                     ;  branch target, so it stays as it was)
    NOP
; ---- the game's other copy protection ------------------------------
; A second save-RAM check (sets $0EEC) and two ROM-mirror checks that
; compare the header at $80:FFC0 with $40:FFC0 (set $0EED / $0EEE; the
; 4 MB expansion makes them differ). $0EEC/$0EEE stop enemies and
; bosses from taking damage, $0EED turns off the pause screen.
org $80E561                 ; save-RAM check -> skip to $80:E576
    db $80,$13
org $829B3B                 ; mirror check (pause): always "equal"
    db $80
org $BEE35E                 ; mirror check (damage): always "equal"
    db $80
org $C0FFC0                 ; and keep the mirror itself identical
    db "demon's crest        "
org $80875A                 ; the game's copier check (at boot).
    JSL BootInit            ; (our title variables start clean)
    db $80,$0F              ; BRA $80876F. It writes to $70:1FFF and, if the byte sticks (i.e.
                            ; there is save RAM), sets $0EEB, which turns
                            ; off the pause/item screen. Skip it.
pullpc

; ---------------------------------------------------------------------
;  game mode change: A = new mode. The world map ($10) writes MAIN
;  PROGRESS; it and the title/menus (2) make the next stage frame count
;  as entering a stage.
; ---------------------------------------------------------------------
ModeHook:
    SEP #$30
    PHA
    LDA.b #$00              ; (leaving the title: AnimHook off)
    STA.l $7F0000|!TACT
    PHB
    PHD
    PEA $0000
    PLD
    LDA.b #$7F
    PHA
    PLB
    LDA !DIMPAL             ; leaving the title with CONTINUE dimmed:
    BEQ +                   ; give colours 241-255 back their 0 (the
    STZ !DIMPAL             ; intro's story screens use them: gray
    LDX.b #$1F              ; background, unreadable text otherwise)
    LDA.b #$00
-   STA.l $7E04E0,x
    DEX
    BPL -
+   LDA $04,s               ; the mode
    CMP.b #$04              ; an area (re)loads: look at its entrance
    BNE +                   ; on its first frame (a warp inside the
    LDA.b #$01              ; same area counts too)
    STA !NEWLD
    STZ !WSAVT              ; (no world-map SAVING left over)
    BRA .out
+   CMP.b #$02              ; title / menus: whatever comes next is a
    BNE +                   ; fresh start in a stage
    LDA.b #$FF
    STA !LASTRM
    STZ !FROMWM
    LDA.b #$01              ; and the title menu sets itself up again
    STA !TINIT
    BRA .out
+   CMP.b #$10              ; (areas inside a stage switch to mode 4)
    BNE .out
    LDA.b #$FF
    STA !LASTRM
    LDA.b #$01              ; (v8.0) the stage you land on: no save in
    STA !FROMWM             ; its first area
    LDA.l $7F0000|!INGAME   ; a game in progress (not the attract demo,
    BEQ .out                ; which also flies over the world map)
    LDA.l $7E1E50           ; only a real game state (max life >= 4)
    CMP.b #$04
    BCC .out
    CMP.b #$15
    BCS .out
    LDA !JUSTLD             ; the world map CONTINUE just put you on: it
    BEQ +                   ; is already the save
    STZ !JUSTLD
    BRA .out
+   LDA.b #$01              ; autosave, kind 1: on the world map
    JSR WriteSlot
    SEP #$30                ; (v7.5) and SAVING in a corner (worldmap.asm)
    LDA.b #120
    STA !WSAVT
    STZ !WSFONT
.out:
    SEP #$30
    PLD
    PLB
    LDA.b #$81              ; replaced code: (SEP #$30, PHA,) LDA #$81
    JML $8082A0

; ---------------------------------------------------------------------
;  per stage frame (from Main): area changes, item/event changes
;  in: m=8 x=8, DB=$7F, D=0, !CROOM set
; ---------------------------------------------------------------------
AutoSave:
    JSR SavingTick
    SEP #$30
    LDA !CROOM
    CMP.b #$A0
    BCS .out
    LSR A
    TAX
    LDA.l StageOfRoom,x
    BEQ .out
    LDA $8D
    CMP !LASTRM
    BEQ .same
    STA !LASTRM
    STZ !NEWLD
    STZ !BSEEN
    LDA !INTRO              ; a new game: no save in the Colosseum and
    BEQ +                   ; the arena after it, until Somulo's head is
    LDA !CROOM              ; beaten (the next area)
    BEQ .out
    CMP.b #$22
    BEQ .out
    STZ !INTRO
+   LDA !JUSTLD             ; the area CONTINUE just put you in: it is
    BEQ +                   ; already the save
    STZ !JUSTLD
    BRA .out
+   LDA !FROMWM             ; (v8.0) the first area of a stage, from the
    BEQ +                   ; world map: no save (the world map's is
    STZ !FROMWM             ; the same progress); the next areas save
    BRA .out
+   LDA.b #$00              ; new area: autosave (kind 0: this area)
    JSR WriteSlot           ; (v7.0: only here and on the world map -
    JMP SavingOn            ; not on items or events)
.same:
    STZ !NEWLD              ; same area reloaded (warp / RETRY)
.out:
    SEP #$30
    RTS

SnapProg:
    SEP #$30
    LDX.b #$08
-   LDA.l $7E1E50,x
    STA !LASTPG,x
    DEX
    BPL -
    LDX.b #$7F
-   LDA.l $7FE000,x
    STA !EVSH,x
    DEX
    BPL -
    RTS

; ---------------------------------------------------------------------
;  RETRY is the game's own (since v8.0: v5.6 and v7.8 removed): it
;  restarts the area you died in from its first entrance. Every area
;  change saves (v8.3: bosses or not), except a stage's first area
;  when landing from the world map.
; ---------------------------------------------------------------------

; ---------------------------------------------------------------------
;  "SAVING..." in the lower right corner (BG3, the HUD layer) for about
;  1.5 seconds after each autosave in a stage. Uses BG3 characters
;  $EE/$EF (unused Japanese font slots) and the font's own letters.
; ---------------------------------------------------------------------
!SAVPOS  = !VRAMMAP+(25*32)+21
!SAVCHR  = $5000+($EE*8)

SavingOn:
    SEP #$30
    LDA.b #90
    STA !SAVT
    LDA.b #$01
    STA !SAVP
    LDX.b #$11
-   LDA.l SavingMap,x
    STA !SAVBUF,x
    DEX
    BPL -
    RTS

; every stage frame (m=8 x=8, DB=$7F)
SavingTick:
    SEP #$30
    LDA !SAVP
    BNE +
    JMP .count
+
    LDX $81                 ; two queue entries needed
    CPX.b #$E0
    BCS .out                ; full: next frame
    CMP.b #$02
    BEQ .clear
    LDA.b #$80              ; the two characters
    STA.l $000500,x
    STA.l $000508,x
    REP #$20
    LDA.w #!SAVCHR
    STA.l $000501,x
    LDA.w #32
    STA.l $000503,x
    LDA.w #SavingChr
    STA.l $000505,x
    LDA.w #!SAVPOS          ; and the words on screen
    STA.l $000509,x
    LDA.w #18
    STA.l $00050B,x
    LDA.w #!SAVBUF
    STA.l $00050D,x
    SEP #$20
    LDA.b #SavingChr>>16
    STA.l $000507,x
    LDA.b #$7F
    STA.l $00050F,x
    TXA
    CLC
    ADC.b #$10
    STA $81
    STZ !SAVP
.out:
    RTS
.clear:
    LDA.b #$80
    STA.l $000500,x
    REP #$20
    LDA.w #!SAVPOS
    STA.l $000501,x
    LDA.w #18
    STA.l $000503,x
    LDA.w #SavingBlank
    STA.l $000505,x
    SEP #$20
    LDA.b #SavingBlank>>16
    STA.l $000507,x
    TXA
    CLC
    ADC.b #$08
    STA $81
    STZ !SAVP
    RTS
.count:
    LDA !SAVT
    BEQ .out
    LDA $A0                 ; (count only while the screen is fully lit)
    CMP.b #$0F
    BNE .out
    DEC !SAVT
    BNE .out
    LDA.b #$02
    STA !SAVP
    RTS

SavingMap:                  ; 2 blanks (no disk since v7.9), SAVING, dots (palette 7, front)
    dw $0000,$0000,$3C53,$3C41,$3C56,$3C49,$3C4E,$3C47,$3CEE
SavingBlank:
    dw 0,0,0,0,0,0,0,0,0
SavingChr:
    incbin "savechr.bin"

; ---------------------------------------------------------------------
;  SRAM copies. kind k uses offsets k*$400 and k*$400+$200.
; ---------------------------------------------------------------------
; Validate the copy at X (16-bit). C=1 valid, !SVSEQ = its sequence.
; returns with m=16 x=16
Validate:
    REP #$30
    STX !SVBASE
    LDA.l !SRAM,x
    CMP.w #$4344            ; "DC"
    BNE .bad
    LDA.l !SRAM+2,x
    CMP.w #$5653            ; "SV"
    BNE .bad
    STZ !SVSUM
    LDY.w #!DLEN
-   LDA.l !SRAM,x
    AND.w #$00FF
    CLC
    ADC !SVSUM
    STA !SVSUM
    INX
    DEY
    BNE -
    LDA.l !SRAM,x
    CMP !SVSUM
    BNE .bad
    EOR.w #$FFFF
    CMP.l !SRAM+2,x
    BNE .bad
    LDX !SVBASE
    LDA.l !SRAM+4,x
    STA !SVSEQ
    SEC
    RTS
.bad:
    LDX !SVBASE
    CLC
    RTS

; Best copy of kind A (8-bit). C=1 if any valid, !BEST = its offset,
; !SVSEQ = its sequence. m=16 x=16 on return.
BestCopy:
    REP #$30
    AND.w #$0001
    XBA
    ASL A
    ASL A                   ; k*$400
    STA !BEST
    TAX
    JSR Validate
    BCC .second
    LDA !SVSEQ
    STA !SVSEQ2
    LDA !BEST
    CLC
    ADC.w #$0200
    TAX
    JSR Validate
    BCC .first
    LDA !SVSEQ              ; both valid: the newer one
    SEC
    SBC !SVSEQ2
    BMI .first
    BEQ .first
    TXA
    STA !BEST
    SEC
    RTS
.first:
    LDA !SVSEQ2
    STA !SVSEQ
    SEC
    RTS
.second:
    LDA !BEST
    CLC
    ADC.w #$0200
    TAX
    JSR Validate
    BCC .none
    STX !BEST
    SEC
    RTS
.none:
    CLC
    RTS

; one byte to SRAM at X, added to the checksum (m=8 x=16)
Emit:
    STA.l !SRAM,x
    REP #$20
    AND.w #$00FF
    CLC
    ADC !SVSUM
    STA !SVSUM
    SEP #$20
    INX
    RTS

; Write slot kind A (8-bit). Any register sizes in, preserved P.
WriteSlot:
    PHP
    SEP #$20
    REP #$10
    PHA
    JSR MapInitIfNeeded     ; (first, it clears our variables)
    SEP #$20
    PLA
    STA !SVKIND
    LDA.b #$00              ; v5.0: one slot (copies $000/$200)
    JSR BestCopy            ; m=16 x=16
    BCS +
    LDA.w #$0000            ; nothing valid yet: copy 0, sequence 1
    STA !SVSEQ
    STA !BEST
    BRA ++
+   LDA !BEST               ; overwrite the other (older) copy
    EOR.w #$0200
    STA !BEST
++  LDA !SVSEQ
    INC A
    STA !SVSEQ
    STZ !SVSUM
    LDX !BEST
    SEP #$20
    LDA.b #$44 : JSR Emit   ; "DCSV"
    LDA.b #$43 : JSR Emit
    LDA.b #$53 : JSR Emit
    LDA.b #$56 : JSR Emit
    LDA !SVSEQ : JSR Emit
    LDA !SVSEQ+1 : JSR Emit
    LDA !SVKIND : JSR Emit  ; 6: 0 = in an area, 1 = on the world map
    LDA.b #$01 : JSR Emit   ; format version
    LDA.l $7E008D : JSR Emit        ; 8: room
    LDA.l $7E0E56 : JSR Emit        ; 9: previous room
    LDA.l $7E0EA7 : JSR Emit        ; 10: entrance
    LDA.l $7E0026 : JSR Emit        ; 11: world map location
    LDY.w #$0000
-   PHX                               ; 12-20: items, life, ...
    TYX
    LDA.l $7E1E50,x
    PLX
    JSR Emit
    INY
    CPY.w #$0009
    BNE -
    LDA.l $7E1063 : JSR Emit         ; 21-22: money (G.P.)
    LDA.l $7E1064 : JSR Emit
    LDA.b #$00 : JSR Emit            ; 23
    LDY.w #$0000
-   PHX                               ; 24-39: equipped items etc.
    TYX
    LDA.l $7E1E30,x
    PLX
    JSR Emit
    INY
    CPY.w #$0010
    BNE -
    LDY.w #$0000
-   PHX                               ; 40-167: event flags
    TYX
    LDA.l $7FE000,x
    PLX
    JSR Emit
    INY
    CPY.w #$0080
    BNE -
    LDY.w #$0000
-   PHX                               ; 168-487: map: visited screens
    TYX
    LDA.l $7F0000|!VIS,x
    PLX
    JSR Emit
    INY
    CPY.w #320
    BNE -
    REP #$20                          ; 488: checksum, 490: complement
    LDA !SVSUM
    STA.l !SRAM,x
    EOR.w #$FFFF
    STA.l !SRAM+2,x
    PLP
    RTS

; The map's RAM is set up on the first stage frame; make sure it is
; before saving or loading the visited screens.
MapInitIfNeeded:
    PHP
    REP #$30
    LDA.l $7F0000|!SIG
    CMP.w #$4D44
    BEQ +
    LDX.w #$01FE
-   LDA.w #$0000
    STA.l $7F0000|!SIG,x
    DEX
    DEX
    BPL -
    LDA.w #$4D44
    STA.l $7F0000|!SIG
    SEP #$20
    LDA.b #$FF
    STA.l $7F0000|!LASTRM
+   PLP
    RTS

; ---------------------------------------------------------------------
;  Load the best copy of kind A and start the game from it. No return.
;  Called with DB=$7F, D=0.
; ---------------------------------------------------------------------
!STG     = $7FEB00          ; 512-byte staging copy of the save

LoadGo:
    SEP #$30
    PHA
    JSR MapInitIfNeeded     ; (first, it clears our variables)
    SEP #$30
    PLA
    JSR BestCopy            ; m=16 x=16, !BEST = offset (A = slot)
    LDX !BEST
    LDY.w #$0000
    SEP #$20
-   LDA.l !SRAM,x           ; SRAM -> staging
    PHX
    TYX
    STA.l !STG,x
    PLX
    INX
    INY
    CPY.w #$0200
    BNE -
    LDA.l !STG+6            ; kind of save: 0 area, 1 world map
    AND.b #$01
    STA !SVKIND
    REP #$10
    LDX.w #$0000            ; items, life: $1E50-$1E58
-   LDA.l !STG+12,x
    STA.l $7E1E50,x
    INX
    CPX.w #$0009
    BNE -
    LDX.w #$0000            ; visited screens
-   LDA.l !STG+168,x
    STA.l $7F0000|!VIS,x
    INX
    CPX.w #320
    BNE -
    ; ---- what the game does after a correct password ----
    SEP #$30
    LDA.b #$84              ; (the password code runs with DB=$84)
    PHA
    PLB
    SEP #$30
    LDA.b #$00
    STA.l $7E0EA6
    STA.l $7E09F7
    STA.l $7E008D
    STA.l $7E0EA4
    STA.l $7E0EA7
    LDA.b #$1C
    STA.l $7E00F9
    JSL $848938
    SEP #$30
    LDX.b #$00
    LDA.b #$00
-   STA.l $7E1E30,x
    INX
    CPX.b #$0A
    BNE -
    LDX.b #$00
-   STA.l $7E1000,x
    INX
    CPX.b #$80
    BNE -
    LDA.l $7E1E50
    STA.l $7E1062
    JSL $809A5A
    SEP #$30
    LDA.l !STG+21           ; money (the password path would zero it)
    STA.l $7E1063
    LDA.l !STG+22
    STA.l $7E1064
    LDX.b #$7F              ; event flags from the save
-   LDA.l !STG+40,x
    STA.l $7FE000,x
    DEX
    BPL -
    JSL $8088F4
    SEP #$30
    LDA.b #$FF
    STA.l $7F0000|!LASTRM
    LDA.b #$01              ; (v7.4) the area or world map it puts you in
    STA.l $7F0000|!JUSTLD   ; is what the save already holds: no save there
    LDA.l $7F0000|!SVKIND
    BNE .main
    ; ---- checkpoint: equipped items, then straight into the area ----
    LDX.b #$0F
-   LDA.l !STG+24,x
    STA.l $7E1E30,x
    DEX
    BPL -
    LDA.l !STG+8
    STA.l $7E008D
    LDA.l !STG+9
    STA.l $7E0E56
    LDA.l !STG+10
    STA.l $7E0EA7
    LDA.l !STG+11
    STA.l $7E0026
    LDA.l $7E1E50
    STA.l $7E1062
    LDA.b #$80
    STA.l $7E00A0
    JSL $BE86E6
    SEP #$30
    LDA.b #$04              ; stage mode
    JML $80829B
.main:                      ; world map (or the Colosseum on a new game)
    LDA.l $7E1E54
    AND.b #$01
    BNE +
    LDA.b #$04
    BRA ++
+   LDA.b #$10
++  JML $80829B

; ---------------------------------------------------------------------
;  Title menu: START / CONTINUE / PASSWORD / OPTIONS (2 x 2)
;  Replaces the game's handler at $80:AA29 (same structure). The game's
;  three word sprites are kept but redirected: the START word object
;  draws all four words from our metasprite, the other two draw nothing.
;  Game menu index $0EA9: 1 START, 0 CONTINUE (password screen), 2 OPTIONS
; ---------------------------------------------------------------------
!MSBUF   = $7FF800          ; our metasprite (offset $E800 from $7F1000)
!MSHID   = $7FFC00          ; an empty one       ($EC00)

BootInit:
    PHP
    SEP #$20
    LDA.b #$00
    STA.l $7F0000|!AUTONEW
    STA.l $7F0000|!PWMODE
    STA.l $7F0000|!TPICK
    STA.l $7F0000|!SAVT     ; (no SAVING... from power-on RAM garbage)
    STA.l $7F0000|!SAVP
    STA.l $7F0000|!BSEEN
    STA.l $7F0000|!INGAME
    STA.l $7F0000|!INTRO
    STA.l $7F0000|!JUSTLD
    STA.l $7F0000|!WSAVT
    STA.l $7F0000|!MAPON    ; (v7.1: all of these start from power-on RAM
    STA.l $7F0000|!TACT     ; garbage otherwise - MAPON turned on the
    STA.l $7F0000|!DIMPAL   ; map's grey fixed colour in the CAPCOM
    STA.l $7F0000|!NEWLD    ; screen, the title and the story)
    STA.l $7FED45           ; boss bar (bossbar.asm): BBON, BBTIME,
    STA.l $7FED46           ; BBHTIM, HITNEW, BBSLOT
    STA.l $7FED54
    STA.l $7FED6B
    STA.l $7FED40
    STA.l $7FED41
    STA.l $7FED79           ; names on the world map (worldmap.asm)
    STA.l $7F0000|!FROMWM
    DEC A
    STA.l $7F0000|!TWLAST
    LDA.b #$01
    STA.l $7F0000|!TINIT
    PLP
    RTL

macro texit(addr)
    PLB
    PLP
    JML <addr>
endmacro

TitleHook:                  ; m=8, D=0
    PHP
    PHB
    SEP #$30
    LDA.b #$7F
    PHA
    PLB
    LDA $33                 ; the game's own menu not up yet (the title
    BNE .menu               ; animation, CAPCOM): our words stay hidden
    LDA $2C                 ; and the game runs as is - START there
    BNE .menu               ; brings the menu up, as in the original
    STZ !TACT               ; (v7.1)
    %texit($80AA28)
.menu:
    LDA.b #$01              ; (our title words are on screen)
    STA !TACT
    PHD                     ; (our routines use the zero page as
    PEA $0000               ; usual; the title's own code doesn't)
    PLD
    LDA !TINIT
    BEQ +
    JSR TitleInit
+   JSR TitleWords
    PLD
    LDA $33                 ; confirmed: fade out, then dispatch
    BEQ +
    %texit($80AA84)
+   LDA $2C
    BNE +
    %texit($80AA28)
+   LDA.l $0000A0
    AND.b #$0F
    CMP.b #$0F
    BEQ +
    %texit($80AA28)
+   LDA !AUTONEW            ; "erase and start" was chosen
    CMP.b #$A5
    BNE +
    STZ !AUTONEW
    LDA.b #$01
    STA !INGAME
    STA !INTRO
    LDA.b #$01              ; START
    STA.l $7E0EA9
    LDA.b #$10
    %texit($80AA6B)
+   LDA.l $000095
    BIT.b #$03              ; left / right: previous / next word
    BEQ .ud
    BIT.b #$01
    BNE .next
    JSR TPrev
    BRA .moved
.next:
    JSR TNext
    BRA .moved
.ud:
    BIT.b #$0C              ; up / down: the other row
    BEQ .ok
    JSR TRow
.moved:
    LDA.b #$58              ; (the game's idle timer before the demo)
    STA $36
    LDA.b #$02
    STA $37
    LDA.b #$1E
    JSL $80BD51
    SEP #$30
    %texit($80AA28)
.ok:
    LDA.l $000095
    BIT.b #$50              ; START / Y, as before
    BNE +
    %texit($80AA28)
+   PHA
    LDA.b #$01              ; a game is chosen (OPTIONS comes back here)
    STA !INGAME
    STZ !INTRO
    STZ !JUSTLD
    LDA !TSEL
    STA !TPICK
    BEQ .start
    CMP.b #$03
    BEQ .options
    STA !PWMODE             ; 1 continue, 2 password
    CMP.b #$02
    BEQ +
    LDA.b #$02              ; CONTINUE: on the OPTIONS screen's moving
    BRA .go                 ; flames (v7.3)
+   LDA.b #$00              ; PASSWORD: its own screen
    BRA .go
.options:
    LDA.b #$02
    BRA .go
.start:
    LDA !HASSV
    BEQ .newgame
    LDA.b #$03              ; saves exist: ask first (on the OPTIONS
    STA !PWMODE             ; screen's background, v7.3)
    LDA.b #$02
    BRA .go
.newgame:
    LDA.b #$01
    STA !INTRO
.go:
    STA.l $7E0EA9
    PLA
    %texit($80AA6B)         ; the game's confirm: fade out, dispatch

; next / previous / other row, skipping CONTINUE without saves
TNext:
    LDA !TSEL
-   INC A
    AND.b #$03
    JSR TValid
    BCC -
    STA !TSEL
    RTS
TPrev:
    LDA !TSEL
-   DEC A
    AND.b #$03
    JSR TValid
    BCC -
    STA !TSEL
    RTS
TRow:
    LDA !TSEL
    EOR.b #$02
    JSR TValid
    BCC +                   ; (OPTIONS stays put when CONTINUE is off)
    STA !TSEL
+   RTS
TValid:                     ; C=1 if word A can be selected
    CMP.b #$01
    BNE +
    PHA
    LDA !HASSV
    LSR A
    PLA
    RTS
+   SEC
    RTS

; An object starts a new animation frame (any object, any screen; D =
; the object, m=16). On the title the game re-animates its three word
; sprites when a word is confirmed, which put the original 3-word
; layout on screen for one frame: keep ours on them.
AnimHook:
    ADC.l $7F1000,x         ; (replaced code)
    STA $16
    SEP #$30
    LDA.l $7F0000|!TACT
    BEQ .out
    LDA $12                 ; a title word: y = 198
    CMP.b #198
    BNE .out
    LDA $13
    ORA $11
    BNE .out
    LDA $10                 ; x 72: draws all four words; 128, 204: none
    CMP.b #72
    BEQ .mine
    CMP.b #128
    BEQ .hide
    CMP.b #204
    BNE .out
.hide:
    REP #$20
    LDA.w #!MSHID-$7F1000
    STA $16
    SEP #$20
    BRA .out
.mine:
    REP #$20
    LDA.w #!MSBUF-$7F1000
    STA $16
    SEP #$20
.out:
    RTL                     ; (the game does SEP #$30 next)

; first frame of the title: saves present?, which word, glyphs
TitleInit:
    STZ !TINIT
    LDA.b #$FF              ; (TitleWords: copy the metasprite)
    STA !TWLAST
    STZ !INGAME             ; (what follows the title by itself is the
                            ; attract demo, until a word is chosen)
    JSR AnySave
    LDA.b #$00
    ROL A
    STA !HASSV
    LDA !TPICK              ; the word last chosen, else START
    CMP.b #$04
    BCC +
    LDA.b #$00
+   JSR TValid
    BCS +
    LDA.b #$00
+   STA !TSEL
    STZ !PWMODE
    LDX.b #$08              ; the empty metasprite
-   LDA.l TitleHidden,x
    STA.l !MSHID,x
    DEX
    BPL -
    JMP QueueGlyphs

; C=1 if either slot has a valid save (m=8 on return)
AnySave:
    LDA.b #$00
    JSR BestCopy
    SEP #$30
    BCS +
    LDA.b #$01
    JSR BestCopy
    SEP #$30
+   RTS

; copy the metasprite for the selected word, point the word objects at
; it (START object) or at nothing (CONTINUE, OPTIONS objects)
TitleWords:
    SEP #$20
    LDA !TSEL               ; the selected word's metasprite: copied only
    CMP !TWLAST             ; when the selection changes (449 bytes)
    BNE +
    REP #$30
    JMP .copied
+   STA !TWLAST
    REP #$30
    LDA !TSEL
    AND.w #$0003
    ASL A
    TAX
    LDA.l TitleWordPtr,x
    STA !WTMP
    LDY.w #$0000
    SEP #$20
-   PHY
    TYX
    TXA
    REP #$20
    TYA
    CLC
    ADC !WTMP
    TAX
    SEP #$20
    LDA.l $C00000,x
    PLY
    TYX
    STA.l !MSBUF,x
    INY
    CPY.w #449
    BNE -
.copied:
    SEP #$20
    LDA !HASSV              ; no save yet: CONTINUE in a dimmed palette
    BNE .objs               ; (sprite palette 7, unused on the title)
    LDX.w #88                ; its 16 entries follow START's 10
-   LDA.b #$0F
    STA.l !MSBUF,x
    REP #$20
    TXA
    CLC
    ADC.w #8
    TAX
    SEP #$20
    CPX.w #216
    BCC -
    LDX.w #$001E
-   LDA.l TitleDimPal,x
    STA.l $7E04E0,x         ; (the game's CGRAM shadow, uploaded per frame)
    DEX
    BPL -
    LDA.b #$01              ; (ModeHook puts colours 241-255 back)
    STA !DIMPAL
.objs:
    LDX.w #$1300            ; word objects: y = 198, x = 72/128/204
-   LDA.l $7E0012,x
    CMP.b #198
    BNE .nx
    LDA.l $7E0013,x
    BNE .nx
    LDA.l $7E0011,x
    BNE .nx
    LDA.l $7E0010,x
    CMP.b #72
    BEQ .mine
    CMP.b #128
    BEQ .hide
    CMP.b #204
    BNE .nx
.hide:
    REP #$20
    LDA.w #!MSHID-$7F1000
    STA.l $7E0016,x
    SEP #$20
    BRA .nx
.mine:
    REP #$20
    LDA.w #!MSBUF-$7F1000
    STA.l $7E0016,x
    SEP #$20
.nx:
    REP #$20
    TXA
    CLC
    ADC.w #$0050
    TAX
    SEP #$20
    CPX.w #$1800
    BCC -
    SEP #$30
    RTS

TitleDimPal:
    incbin "dimpal.bin"

TitleWordPtr:
    dw TitleWords0,TitleWords1,TitleWords2,TitleWords3

; W and D for "PASSWORD" (white and teal) into free sprite tiles
; $1C6-$1C9 / $1D6-$1D9
QueueGlyphs:
    SEP #$30
    LDX $81
    CPX.b #$E0
    BCS +
    LDA.b #$80
    STA.l $000500,x
    STA.l $000508,x
    REP #$20
    LDA.w #$7C60
    STA.l $000501,x
    LDA.w #$7D60
    STA.l $000509,x
    LDA.w #128
    STA.l $000503,x
    STA.l $00050B,x
    LDA.w #TitleGlyphTop
    STA.l $000505,x
    LDA.w #TitleGlyphBot
    STA.l $00050D,x
    SEP #$20
    LDA.b #TitleGlyphTop>>16
    STA.l $000507,x
    STA.l $00050F,x
    TXA
    CLC
    ADC.b #$10
    STA $81
+   RTS

    incsrc "title_data.asm"

; ---------------------------------------------------------------------
;  The password screen as a menu background: CONTINUE (the saves) and
;  the NEW GAME confirmation. PASSWORD shows the screen untouched.
; ---------------------------------------------------------------------
PwHook:
    PHP
    PHB
    PHD
    SEP #$30
    LDA.b #$00              ; (not the title any more: AnimHook off)
    STA.l $7F0000|!TACT
    PEA $0000
    PLD
    LDA.b #$7F
    PHA
    PLB
    LDA !PWMODE             ; first frame of the screen, still dark:
    STZ !PWMODE             ; the menu takes over before anything of
                            ; the password screen can be seen
    CMP.b #$01
    BEQ .menu
    CMP.b #$03
    BNE .pass
.menu:
    STA !MKIND
    JSR BuildMenuOpts
    BCC .pass
    JSR ContinueMenu        ; does not return
.pass:
    SEP #$30
    PLD
    PLB
    PLP
    LDA.w $00A0             ; replaced code
    AND.b #$0F
    JML $84C079

; The flames behind CONTINUE and the NEW GAME warning: the password
; screen already scrolls BG1 line by line by HDMA (channel 1, $210E)
; from the table at $7F:F000, but only the OPTIONS screen keeps that
; table moving ($84:8190). Same here: every 2 frames, the next of 24
; steps of the game's wave ($84:97A2). m=8 x=8, DB=$7F
MenuWave:
    SEP #$30
    LDA !MWF
    CLC
    ADC.b #$80
    STA !MWF
    BCC .out
    LDA !MWI
    INC A
    CMP.b #$18
    BCC +
    LDA.b #$00
+   STA !MWI
    JMP MenuWaveFill
.out:
    RTS
MenuWaveFill:               ; A = step
    SEP #$30
    PHB
    PHA
    LDA.b #$7F
    PHA
    PLB
    PLA
    ASL A
    TAX
    LDY.b #$00
    REP #$20
-   LDA.l $8497A2,x
    STA $F000,y
    INX
    INX
    CPX.b #$30
    BNE +
    LDX.b #$00
+   INY
    INY
    CPY.b #$30
    BNE -
    SEP #$30
    PLB
    RTS

; The OPTIONS screen, every frame (where it moves its flames): CONTINUE
; and the NEW GAME warning take it over from its first frame (v7.3; they
; used the password screen's still background before). Called by JSL.
OptHook:
    PHP
    SEP #$30
    LDA.l $7F0000|!PWMODE
    CMP.b #$01
    BEQ .menu
    CMP.b #$03
    BEQ .menu
    PLP
    JML $848190             ; (as before: its RTL returns to OPTIONS)
.menu:
    PHB
    PHD
    PEA $0000
    PLD
    LDA.b #$7F
    PHA
    PLB
    LDA !PWMODE
    STZ !PWMODE
    STA !MKIND
    JSR BuildMenuOpts
    BCC +
    JSR ContinueMenu        ; does not return
+   SEP #$30
    PLD
    PLB
    PLP
    JML $848190

; lines of the menu (codes: 0 checkpoint, 1 main, 3 back, 4 keep, 5 erase)
BuildMenuOpts:
    SEP #$30
    STZ !MCNT
    LDA !MKIND
    CMP.b #$03
    BNE .cont
    LDA.b #$04
    STA !MOPT
    LDA.b #$05
    STA !MOPT+1
    LDA.b #$02
    STA !MCNT
    SEC
    RTS
.cont:                      ; the autosave (slot 0; else an old
    LDA.b #$00              ; v4 MAIN PROGRESS save in slot 1)
    JSR BestCopy
    SEP #$30
    LDA.b #$00
    BCS +
    LDA.b #$01
    JSR BestCopy
    SEP #$30
    BCC ++
    LDA.b #$01
+   STA !MOPT
    INC !MCNT
++  LDA !MCNT
    BEQ .none
    TAX
    LDA.b #$03
    STA !MOPT,x
    INC !MCNT
    SEC
    RTS
.none:
    CLC
    RTS

ContinueMenu:
    SEP #$30
    STZ !MSEL
    JSR SaveBG3
    SEP #$30
    LDA $AE                 ; hide the password grid (BG2) and its
    AND.b #$ED              ; cursor (sprite)
    STA $AE
    STZ !MWF                ; the flames move like the OPTIONS screen's
    LDA.b #$00              ; (v7.3): their wave table filled now
    STA !MWI
    JSR MenuWaveFill
    JSR QueueTiles
.redraw:
    JSR DrawMenu
    JSR QueueScreen
.loop:
    SEP #$30
    LDA.b #$01
    JSL $80821E
    SEP #$30
    JSR MenuWave
    LDA $A0                 ; the screen's fade-in task is running:
    AND.b #$0F              ; no input until it is done
    CMP.b #$0F
    BNE .loop
    LDA $95
    BIT.b #$08
    BNE .up
    BIT.b #$04
    BNE .down
    BIT.b #$80              ; B: back
    BEQ +
    JMP .back
+   BIT.b #$10              ; START
    BNE .ok
    LDA $94
    BIT.b #$80              ; A
    BNE .ok
    BRA .loop
.up:
    LDA !MSEL
    BEQ .loop
    DEC !MSEL
    JSR Beep
    BRA .redraw
.down:
    LDA !MSEL
    INC A
    CMP !MCNT
    BCS .loop
    STA !MSEL
    JSR Beep
    BRA .redraw
.ok:
    LDX !MSEL
    LDA !MOPT,x
    CMP.b #$02
    BCS +
    PHA                     ; 0/1: the autosave in slot 0/1.
    LDA.b #$1B              ; fade out first
    JSL $80BD51
-   SEP #$30
    LDA.b #$01
    JSL $80821E
    SEP #$30
    LDA $A0
    AND.b #$0F
    BEQ ++
    DEC A
    STA $A0
    BRA -
++  PLA
    JMP LoadGo
+   CMP.b #$05
    BEQ +
    JMP .back
+   JSR EraseSaves          ; erase and start a new game: straight to it
    LDA.b #$01              ; (v7.4: not through the title any more)
    STA !INGAME
    STA !INTRO
    STZ !JUSTLD
    LDA.b #$00              ; what the title's own START clears ($80:AA6D)
    STA.l $000EB8
    STA.l $000EE8
    LDA.b #$1B              ; fade out
    JSL $80BD51
-   SEP #$30
    LDA.b #$01
    JSL $80821E
    SEP #$30
    LDA $A0
    AND.b #$0F
    BEQ +
    DEC A
    STA $A0
    BRA -
+   SEP #$30
    LDA.b #$81              ; then what the title does after START (its
    PHA                     ; DB $81 and object $1DCE): menu index 1 ->
    PLB                     ; the new game (mode 4, the Colosseum)
    PEA $1DCE
    PLD
    LDA.b #$01
    STA.l $000EA9
    JML $80AA8B
.back:                      ; back to the title, like the OPTIONS
    SEP #$30                ; screen's own EXIT ($84:8116, without
    LDA.b #$84              ; applying its settings)
    PHA
    PLB
    PEA $1DCE               ; (its object)
    PLD
    LDA.b #$01
    STA.l $000EA9
    LDA.b #$06
    JSL $80BD51
    SEP #$30
    LDA.b #$06
    STA.l $0000F9
    LDX.b #$20
    LDA.b #$14
    JSL $8081E0
    SEP #$30
    JSL $80BD2F
    SEP #$30
    JSL $BE86E6
    SEP #$30
    LDA.b #$02
    JML $80829B

Beep:
    LDA.b #$1E
    JSL $80BD51
    SEP #$30
    RTS

; invalidate all four copies
EraseSaves:
    REP #$30
    LDA.w #$0000
    STA.l !SRAM
    STA.l !SRAM+$200
    STA.l !SRAM+$400
    STA.l !SRAM+$600
    SEP #$30
    RTS

; BG3 tilemap (28 rows) -> !BG3BAK, through DMA with the screen blanked
SaveBG3:
    SEP #$30
    PHB
    LDA.b #$00
    PHA
    PLB
    LDA.b #$80
    STA $2100
    STA $2115
    REP #$20
    LDA.w #!VRAMMAP
    STA $2116
    SEP #$20
    LDA $2139               ; dummy word read (read latch lags one word)
    LDA $213A
    LDA.b #$81
    STA $4300
    LDA.b #$39
    STA $4301
    REP #$20
    LDA.w #!BG3BAK
    STA $4302
    LDA.w #!SCRLEN
    STA $4305
    SEP #$20
    LDA.b #!BG3BAK>>16
    STA $4304
    LDA.b #$01              ; (DMA channel 0: the game's HDMA uses 1-7)
    STA $420B
    LDA $A0
    STA $2100
    PLB
    RTS

macro mrow(row, col)
    LDY.w #((<row>*32)+<col>)*2
endmacro

DrawMenu:
    SEP #$20
    REP #$10
    LDA.b #$34              ; the password screen's text colours
    STA !CHI
    JSR ClearScr
    REP #$10
    SEP #$20
    LDA !MKIND
    CMP.b #$03
    BEQ .ng
    %mrow(6, 12)
    LDX.w #StrMenuTitle
    JSR PutStr
    LDA.b #10               ; first option row
    BRA .lines
.ng:
    %mrow(6, 12)
    LDX.w #StrNgTitle
    JSR PutStr
    %mrow(9, 4)
    LDX.w #StrNg1
    JSR PutStr
    %mrow(10, 4)
    LDX.w #StrNg2
    JSR PutStr
    %mrow(12, 4)
    LDX.w #StrNg3
    JSR PutStr
    LDA.b #14
.lines:
    STA !MROW0
    STZ !MLINE
.line:
    LDA !MLINE
    CMP !MCNT
    BCC +
    RTS
+   ; Y = ((row0 + 3*line)*32 + 6)*2
    STA !TMPB
    ASL A
    CLC
    ADC !TMPB
    CLC
    ADC !MROW0
    REP #$20
    AND.w #$00FF
    ASL A
    ASL A
    ASL A
    ASL A
    ASL A
    CLC
    ADC.w #6
    ASL A
    TAY
    SEP #$20
    LDA !MLINE
    CMP !MSEL
    BNE +
    LDA.b #!T_RIGHT
    JSR PutChar
    BRA ++
+   INY
    INY
++  INY                     ; text starts two columns after the arrow
    INY
    LDX !MLINE
    LDA !MOPT,x
    CMP.b #$02
    BCC .auto
    REP #$20
    AND.w #$00FF
    ASL A
    TAX
    LDA.l StrMenuTbl-6,x    ; codes 3-5
    TAX
    SEP #$20
    JSR PutStr
    BRA .next
.auto:                      ; 0/1: the autosave in slot 0/1
    PHA
    LDX.w #StrMenuCp
    JSR PutStr
    REP #$20
    TYA
    AND.w #$FFC0
    CLC
    ADC.w #64+20
    STA !WTMP2              ; second line: where it was made
    SEP #$20
    PLA
    JSR BestCopy
    SEP #$20
    LDX !BEST
    LDA.l !SRAM+6,x         ; kind 1: on the world map
    LSR A
    BCS .world
    LDA.l !SRAM+8,x         ; saved room -> canonical -> name
    LSR A
    REP #$20
    AND.w #$007F
    TAX
    SEP #$20
    LDA.l CanonTbl,x
    CMP.b #$A0
    BCS .next
    REP #$20
    AND.w #$00FE
    TAX
    LDA.l RoomNamePtr,x
    BEQ .next0
    TAX
    LDY !WTMP2
    SEP #$20
    JSR PutStr
    BRA .next
.world:
    LDX.w #StrMenuWorld
    LDY !WTMP2
    JSR PutStr
    BRA .next
.next0:
    SEP #$20
.next:
    SEP #$20
    REP #$10
    INC !MLINE
    JMP .line

StrMenuTbl:  dw StrMenuBack,StrNgKeep,StrNgErase
StrMenuTitle: db "CONTINUE",0
StrMenuCp:    db "AUTOSAVE",0
StrMenuWorld: db "WORLD MAP",0
StrMenuBack:  db "BACK",0
StrNgTitle:   db "WARNING!",0
StrNg1:       db "STARTING A NEW GAME WILL",0
StrNg2:       db "OVERWRITE YOUR AUTOSAVE",0
StrNg3:       db "CONTINUE?",0
StrNgKeep:    db "NO  (MAIN MENU)",0
StrNgErase:   db "YES (NEW GAME)",0

