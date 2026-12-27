; =====================================================================
;  Shops (v5.9): while you move the cursor down the list, a one-line
;  description of the item under it shows below the list (row 18, or
;  row 19 when a 5th item uses row 18). It is written into the shop
;  window's own tilemap buffer ($7F:B800), which the game keeps on
;  screen, and queued for this frame. (The full description still comes
;  after you choose the item; those texts are rewritten in shoptext.asm
;  to say what the items really do.)
; =====================================================================

pushpc
org $BCA4FF                 ; shop list, every frame: LDA $0095 / BIT #$08
    JSL ShopHover
    NOP
pullpc

!SHATTR = $38               ; palette 6 (EXIT's grey), front
!SHT    = $7FEDA4           ; frame counter (redraw every 4 frames)
!SHIX   = $7FEDA5           ; description index
!SHOFF  = $7FEDA6           ; 2: row offset in the buffer (row*64 + 8)

; bank $BC, D = the shop object ($03: bit 4 = potion shop), DB = $81
ShopHover:
    PHP
    PHB
    SEP #$30
    LDA.b #$7F
    PHA
    PLB
    LDA.l !SHT
    INC A
    STA.l !SHT
    AND.b #$03
    BEQ +
    JMP .out
+   LDA.l $000081           ; the game's VRAM queue: room for one more?
    CMP.b #$E8              ; (D is the shop object here: long addresses)
    BCC +
    JMP .out
+   LDA.l $001DFF           ; cursor 0-4 = items, 5 = EXIT
    CMP.b #$05
    BCC +
    LDA.b #$05
+   STA.l !SHIX
    LDA $03                 ; spells or potions
    AND.b #$10
    BEQ +
    LDA.b #$06
+   CLC
    ADC.l !SHIX
    STA.l !SHIX
    ; the row: 18, or 19 if the game shows a 5th item (on row 18)
    REP #$30
    LDA $03
    AND.w #$001F
    TAX
    LDA.l $81E6F1,x         ; (the game's table of what is for sale)
    AND.w #$00FF
    TAX
    LDA.l $81E704+4,x
    AND.w #$00FF
    BEQ +
    LDA.w #1224              ; row 19, col 4 (x2)
    BRA ++
+   LDA.w #1160              ; row 18, col 4 (x2)
++  STA.l !SHOFF
    ; 17 characters -> the buffer
    LDA.l !SHIX
    AND.w #$00FF
    ASL A
    TAX
    LDA.l ShopDescPtr,x
    TAX
    LDA.l !SHOFF
    TAY
-   LDA.l ShopDescPtr&$FF0000,x    ; (space padded)
    AND.w #$00FF
    CMP.w #$0020
    BNE +
    LDA.w #$0000            ; (space: the blank tile)
    BRA ++
+   ORA.w #!SHATTR<<8
++  PHX
    TYX
    STA.l $7FB800,x
    PLX
    INX
    INY
    INY
    TYA
    SEC
    SBC.l !SHOFF
    CMP.w #34
    BCC -
    ; and queue those 17 words
    SEP #$30
    LDA.l $000081
    TAX
    LDA.b #$80
    STA.l $000500,x
    REP #$20
    LDA.l !SHOFF
    LSR A
    CLC
    ADC.w #!VRAMMAP
    STA.l $000501,x
    LDA.w #34
    STA.l $000503,x
    LDA.l !SHOFF
    CLC
    ADC.w #$B800
    STA.l $000505,x
    SEP #$20
    LDA.b #$7F
    STA.l $000507,x
    TXA
    CLC
    ADC.b #$08
    STA.l $000081
.out:
    PLB
    PLP
    LDA.l $000095           ; (replaced code; its flags are used next)
    BIT.b #$08
    RTL

ShopDescPtr:
    dw ShD_Shadow,ShD_Hold,ShD_Imp,ShD_Shock,ShD_Death,ShD_None
    dw ShD_Mercury,ShD_Sulfur,ShD_Herb,ShD_Elixir,ShD_Ginseng,ShD_None
ShD_Shadow:  db "HURTS FOES NEARBY"
ShD_Hold:    db "FREEZES ENEMIES  "
ShD_Imp:     db "AN IMP HELPS YOU "
ShD_Shock:   db "QUAKE HURTS FOES "
ShD_Death:   db "KILLS ALL ENEMIES"
ShD_Mercury: db "TO STAGE START   "
ShD_Sulfur:  db "TO THE WORLD MAP "
ShD_Herb:    db "RESTORES 5 LIFE  "
ShD_Elixir:  db "REVIVES AT 5 LIFE"
ShD_Ginseng: db "RESTORES ALL LIFE"
ShD_None:    db "                 "
