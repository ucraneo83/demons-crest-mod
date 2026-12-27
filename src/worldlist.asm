; =====================================================================
;  STILL TO FIND on the world map (v8.0): SELECT
;  Every item not picked up yet, grouped by stage: a gold line with the
;  stage's name, then one line per item - its mark (red diamond: lying
;  in the area, skull: a boss's reward, small diamond: Pago's games),
;  its name and the area it is in. UP/DOWN scroll when the list is
;  longer than the screen; SELECT, START or B goes back to the map.
;  Uses the stage map's tables (ItemTable, ItemLeft, names) and text
;  routines (PutChar/PutStr/PutNum into !SCR).
; =====================================================================

; m=8 x=8, DB=$7F, D=0 (from WorldMain)
WorldList:
    LDA.b #$1E              ; the menu "tick"
    JSL $80BD51
    JSR WMFadeOut
    ; ---- keep what we change ----
    REP #$10
    SEP #$20
    LDX.w #$0017            ; $A0-$B7
-   LDA $A0,x
    STA !WLSV,x
    DEX
    BPL -
    LDA.l $000EE6
    STA !WLSV2
    LDA.l $000E57
    STA !WLSV2+1
    LDA.l $000E58
    STA !WLSV2+2
    LDA.l $000E5B
    STA !WLSV2+3
    ; ---- mode 1, BG3 only, nothing else on ----
    LDA.b #$81              ; no IRQ (the map's split), NMI + joypad
    STA.l $004200
    LDA.b #$01
    STA $A1                 ; (the NMI leaves mode 7's matrix alone)
    LDA.b #$04              ; BG3 only
    STA $AE
    STZ $AF
    STZ $B0
    STZ $B1
    STZ $B2
    STZ $B3
    STZ $B4
    STZ $B5
    STZ $B6
    STZ $B7                 ; no HDMA
    LDA.b #$00
    STA.l $000EE6
    STA.l $000E57
    STA.l $000E58
    STA.l $000E5B
    REP #$20
    STZ $AA                 ; BG3 scroll
    LDA.w #$00FF
    STA $AC
    SEP #$20
    JSR WLSetup             ; VRAM, colours, PPU mode
    ; ---- the list ----
    JSR WLBuild
    STZ !WLTOP
    STZ !WLREP
    JSR WLDraw
    JSR WLQueue
    JSR WLFrame
    ; ---- fade in ----
-   JSR WLFrame
    LDA $A0
    CMP.b #$0F
    BCS .loop
    INC A
    STA $A0
    BRA -
.loop:
    JSR WLFrame
    LDA $95
    AND.b #$B0              ; B, SELECT or START
    BNE .close
    JSR WLInput
    BCC .loop
    JSR WLDraw
    JSR WLQueue
    BRA .loop
.close:
    LDA.b #$1E
    JSL $80BD51
-   JSR WLFrame             ; fade out (still the list)
    LDA $A0
    AND.b #$0F
    BEQ +
    DEC A
    STA $A0
    BRA -
+
    ; ---- put everything back ----
    JSR WLRestore           ; VRAM, colours, mode 7
    REP #$10
    SEP #$20
    LDX.w #$0017
-   LDA !WLSV,x
    STA $A0,x
    DEX
    BPL -
    LDA !WLSV2
    STA.l $000EE6
    LDA !WLSV2+1
    STA.l $000E57
    LDA !WLSV2+2
    STA.l $000E58
    LDA !WLSV2+3
    STA.l $000E5B
    STZ $A0                 ; (dark while the game takes over again)
    JSR WMFrame
    REP #$10
    SEP #$20
    LDA.b #$B1              ; the game's interrupts again
    STA.l $004200
-   LDA $A0                 ; and back to full brightness
    CMP.b #$0F
    BCS +
    INC A
    STA $A0
    JSR WMFrame
    BRA -
+   SEP #$30
    RTS

; one frame; mode 1 again right after the NMI (something on the world
; map puts mode 7 back every frame)
WLFrame:
    JSR WMFrame
    LDA.b #$01
    STA.l $002105
    RTS

; UP/DOWN: C=1 when the first line shown changed (m=8 x=16)
WLInput:
    SEP #$20
    REP #$10
    LDA $95                 ; new presses
    AND.b #$0C
    BEQ .held
    PHA
    LDA.b #16               ; first repeat after 16 frames
    STA !WLREP
    PLA
    BRA .move
.held:
    LDA $91                 ; held
    AND.b #$0C
    BNE +
    CLC
    RTS
+   DEC !WLREP
    BEQ +
    CLC
    RTS
+   PHA
    LDA.b #4                ; then every 4 frames
    STA !WLREP
    PLA
.move:
    AND.b #$08
    BNE .up
    LDA !WLN                ; down: while lines are left below
    SEC
    SBC !WLTOP
    CMP.b #!WLROWS+1
    BCC .no
    INC !WLTOP
    SEC
    RTS
.up:
    LDA !WLTOP
    BEQ .no
    DEC !WLTOP
    SEC
    RTS
.no:
    CLC
    RTS

; ---- the list: !WLL = $80|stage (a stage with items left) or the
;      item's number in ItemTable; !WLCNT = items in all
WLBuild:
    SEP #$20
    REP #$10
    STZ !WLN
    STZ !WLCNT
    LDA.b #$01
    STA !STG
.stage:
    LDY.w #$0000            ; this stage's items left
    LDX.w #$0000
-   LDA.l ItemTable,x
    CMP.b #$FF
    BEQ +
    LDA.l ItemTable+4,x
    CMP !STG
    BNE ++
    JSR ItemLeft
    BCC ++
    INY
++  REP #$20
    TXA
    CLC
    ADC.w #7
    TAX
    SEP #$20
    BRA -
+   CPY.w #$0000
    BEQ .nextstg
    LDA !STG                ; the stage's line
    ORA.b #$80
    JSR .add
    LDX.w #$0000            ; then its items
    STZ !IDX
-   LDA.l ItemTable,x
    CMP.b #$FF
    BEQ .nextstg
    LDA.l ItemTable+4,x
    CMP !STG
    BNE ++
    JSR ItemLeft
    BCC ++
    LDA !IDX
    JSR .add
    INC !WLCNT
++  INC !IDX
    REP #$20
    TXA
    CLC
    ADC.w #7
    TAX
    SEP #$20
    BRA -
.nextstg:
    LDA !STG
    INC A
    STA !STG
    CMP.b #$0A              ; stages 1-8, then 9: the world map (Pago)
    BCC .stage
    RTS
.add:                       ; A -> next line (at most 64)
    PHX
    PHA
    LDA !WLN
    CMP.b #64
    BCS +
    REP #$20
    AND.w #$00FF
    TAX
    SEP #$20
    PLA
    STA !WLL,x
    INC !WLN
    PLX
    RTS
+   PLA
    PLX
    RTS

; ---- the screen into !SCR -------------------------------------------
WLDraw:
    JSR ClearScr
    REP #$10
    SEP #$20
    LDA.b #$24              ; gold
    STA !CHI
    %at(1, 1)
    LDX.w #StrToFind
    JSR PutStr
    LDA !WLN
    BNE +
    LDA.b #$20
    STA !CHI
    %at(4, 1)
    LDX.w #StrWlAll
    JMP PutStr
+   LDA.b #$2C              ; how many, on the right
    STA !CHI
    %at(1, 22)
    LDA !WLCNT
    CMP.b #10
    BCS +
    INY
    INY
+   JSR PutNum
    LDX.w #StrWlLeft
    JSR PutStr
    STZ !LINES
.line:
    LDA !LINES
    CMP.b #!WLROWS
    BCC +
    JMP .arrows
+   CLC
    ADC !WLTOP
    CMP !WLN
    BCC +
    JMP .arrows
+   REP #$20
    AND.w #$00FF
    TAX
    LDA !LINES              ; row*32 (rows 4-25)
    AND.w #$00FF
    CLC
    ADC.w #4
    ASL A
    ASL A
    ASL A
    ASL A
    ASL A
    STA !WTMP2
    SEP #$20
    LDA !WLL,x
    BPL .item
    AND.b #$0F              ; a stage
    DEC A
    ASL A
    REP #$20
    AND.w #$00FF
    TAX
    LDA !WTMP2
    CLC
    ADC.w #1
    ASL A
    TAY
    LDA.l StageNamePtr,x
    TAX
    SEP #$20
    LDA.b #$24
    STA !CHI
    JSR PutStr
    JMP .next
.item:
    REP #$20                ; X = its entry (n*7)
    AND.w #$00FF
    STA !WTMP
    ASL A
    ASL A
    ASL A
    SEC
    SBC !WTMP
    STA !EPTR
    TAX
    LDA !WTMP2              ; mark at col 2
    CLC
    ADC.w #2
    ASL A
    TAY
    SEP #$20
    LDA.l ItemTable+5,x
    BNE +
    LDA.b #!T_ITEM
    BRA ++
+   CMP.b #$01
    BNE +
    LDA.b #!T_BOSS
    BRA ++
+   LDA.b #!T_SHOP
++  STA !SCR,y
    LDA.b #$28              ; red
    STA !SCR+1,y
    REP #$20                ; name at col 4
    LDA !WTMP2
    CLC
    ADC.w #4
    ASL A
    TAY
    LDA.l ItemTable+6,x
    AND.w #$00FF
    ASL A
    TAX
    LDA.l ItemNamePtr,x
    TAX
    SEP #$20
    LDA.b #$20              ; white
    STA !CHI
    JSR PutStr
    LDX !EPTR               ; its area, right-aligned (ends at col 30)
    LDA.l ItemTable,x
    REP #$20
    AND.w #$00FF
    CMP.w #$00FE
    BNE +
    LDA.w #RmNShop
    BRA ++
+   TAX
    LDA.l RoomNamePtr,x
++  TAX
    SEP #$20
    JSR StrLen
    STA !WTMP
    LDA.b #31
    SEC
    SBC !WTMP
    REP #$20
    AND.w #$00FF
    CLC
    ADC !WTMP2
    ASL A
    TAY
    SEP #$20
+   LDA.b #$2C              ; grey
    STA !CHI
    JSR PutStr
.next:
    INC !LINES
    JMP .line
.arrows:
    LDA !WLTOP              ; more above / below
    BEQ +
    %at(3, 30)
    LDA.b #!T_UP
    STA !SCR,y
    LDA.b #$20
    STA !SCR+1,y
+   LDA !WLN
    SEC
    SBC !WLTOP
    CMP.b #!WLROWS+1
    BCC +
    %at(26, 30)
    LDA.b #!T_DOWN
    STA !SCR,y
    LDA.b #$20
    STA !SCR+1,y
+   RTS

; !SCR -> the BG3 tilemap, in the next NMI
WLQueue:
    SEP #$30
    LDX $81
    CPX.b #$E8
    BCS +
    LDA.b #$80
    STA.l $000500,x
    REP #$20
    LDA.w #!WLMAP
    STA.l $000501,x
    LDA.w #!SCRLEN
    STA.l $000503,x
    LDA.w #!SCR
    STA.l $000505,x
    SEP #$20
    LDA.b #$7F
    STA.l $000507,x
    TXA
    CLC
    ADC.b #$08
    STA $81
+   RTS

; ---- PPU: with NMI off and the screen blanked (the screen is dark) ---
macro wldma(mode, reg, src, len)
    LDA.b #<mode>
    STA $4300
    LDA.b #<reg>
    STA $4301
    REP #$20
    LDA.w #(<src>)&$FFFF
    STA $4302
    LDA.w #<len>
    STA $4305
    SEP #$20
    LDA.b #(<src>)>>16
    STA $4304
    LDA.b #$01              ; (DMA channel 0: the game's HDMA uses 1-7)
    STA $420B
endmacro

WLSetup:
    SEP #$20
    REP #$10
    PHB
    LDA.b #$00
    PHA
    PLB
    LDA.b #$01              ; no NMI while we do this
    STA $4200
    LDA.b #$80
    STA $2100
    JSR WLClearVram
    LDA.b #$80              ; the font and the map's marks
    STA $2115
    LDX.w #!WLCHR+($20*8)
    STX $2116
    %wldma($01, $18, WLFont, 1024)
    LDX.w #!WLCHR+($F0*8)
    STX $2116
    %wldma($01, $18, TileData, 15*16)
    STZ $2121               ; colours 0-31: keep, then ours
    %wldma($80, $3B, $7F0000|!WLPAL, 64)
    STZ $2121
    %wldma($02, $22, WLPalData, 64)
    STZ $2106               ; no mosaic, no windows, plain screen
    STZ $2123
    STZ $2124
    STZ $2125
    STZ $2133
    LDA.b #$01              ; mode 1, BG3 map $5C00, characters $5000
    STA $2105
    LDA.b #(!WLMAP>>8)&$FC
    STA $2109
    LDA.b #(!WLCHR>>12)
    STA $210C
    LDA.b #$81
    STA $4200
    PLB
    RTS

WLRestore:
    SEP #$20
    REP #$10
    PHB
    LDA.b #$00
    PHA
    PLB
    LDA.b #$01
    STA $4200
    LDA.b #$80
    STA $2100
    JSR WLClearVram         ; (both were empty)
    STZ $2121
    %wldma($02, $22, $7F0000|!WLPAL, 64)
    LDA.l $7F0000|!WLSV+1   ; the world map's mode (7)
    STA $2105
    LDA.b #$81
    STA $4200
    PLB
    RTS

; VRAM $5000-$57FF and $5C00-$5FFF = 0 (DB=0, m=8 x=16, blanked)
WLClearVram:
    LDA.b #$80
    STA $2115
    LDX.w #!WLCHR
    STX $2116
    %wldma($09, $18, WLZero, $1000)
    LDX.w #!WLMAP
    STX $2116
    %wldma($09, $18, WLZero, $0800)
    RTS

WLZero:
    dw $0000
StrWlAll:  db "ALL ITEMS FOUND",0
StrWlLeft: db " LEFT",0
WLPalData:                  ; BG3 palettes 0-7 (4 colours each)
    dw $0000,$7FFF,$5AD6,$1CE7  ; 0 white text (colour 0: black screen)
    dw $0000,$03FF,$01BD,$0C63  ; 1 gold: stages, title
    dw $0000,$5AD6,$4198,$104A  ; 2 red: marks (the HUD's)
    dw $0000,$56B5,$3DEF,$14A5  ; 3 grey: areas
    dw $0000,$0000,$0000,$0000
    dw $0000,$0000,$0000,$0000
    dw $0000,$0000,$0000,$0000
    dw $0000,$0000,$0000,$0000
WLFont:                     ; the game's BG3 letters (characters $20-$5F)
    incbin "wlfont.bin"
