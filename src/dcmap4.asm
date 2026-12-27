; =====================================================================
;  Demon's Crest (USA) - Area Map, Item Tracker & Autosave  v4.4
;  Assemble with Asar onto a clean, headerless 2 MB ROM.
;
;  Press SELECT during a stage: the game pauses, the playfield dims and
;  a map of the area you're in appears (Symphony of the Night style).
;  SELECT, START or B closes it.
;   * The area's screens, with arrows/doors at every exit labelled with
;     the name of the area it leads to.
;     outlined box = not visited yet, blue = visited, bright = you.
;     red diamond = item still there, skull = a boss holds an item.
;   * "STILL TO FIND": each missing item of this stage by name, with the
;     name of the area it's in (small diamond = overworld bonus game).
;   * Totals: life-ups, crests, spells, potions, talismans.
;  SELECT is ignored if an action has been remapped onto it in OPTIONS.
; =====================================================================
lorom

; ----------------------------- RAM (bank $7F, unused by the game) ----
!SIG    = $E800     ; word "DM" once initialised
!CROOM  = $E802     ; canonical room this frame ($FF = none)
!STG    = $E803     ; stage shown on the map (1-8)
!CX     = $E804     ; player screen column in room
!CY     = $E805     ; player screen row in room
!CUR    = $E806     ; player cell index, $FF = none
!BASE   = $E808     ; word
!TMPB   = $E80A
!CNT    = $E80B
!TMPHI  = $E80C
!IDX    = $E80D
!SROOM  = $E80E     ; room being scanned/drawn
!RW     = $E80F
!RH     = $E810
!RX     = $E811
!RY     = $E812
!LX     = $E813     ; loop x
!LY     = $E814     ; loop y
!SCX    = $E815     ; scroll x
!SCY    = $E816
!OFFX   = $E817     ; centring offsets
!OFFY   = $E818
!MW     = $E819     ; stage map width
!MH     = $E81A
!NR     = $E81B     ; rooms in stage
!REPT   = $E81C     ; d-pad repeat timer
!LINES  = $E81D
!PX     = $E81E     ; player position on stage map
!PY     = $E81F
!MPTR   = $E820     ; word: pointer to stage map data
!EPTR   = $E822     ; word: pointer to current room entry
!WTMP   = $E824     ; word scratch
!WTMP2  = $E826     ; word scratch
!ITM    = $E830     ; 4 bytes: cells of !SROOM with an item left
!BOS    = $E834     ; 4 bytes: ... held by a boss
!SAV    = $E838     ; 5 bytes: saved colour-math shadows $B2-$B6
!SAVTM  = $E83D     ; saved main-screen layers ($AE)
!SAVHD  = $E83E     ; saved HDMA enable ($B7)
!SAVHD2 = $E83F     ; saved HDMA enable used below the HUD ($0EE6)
!MAPON  = $E840     ; non-zero while the map screen is open
!GBS    = $E844     ; 4 bytes: cells with a boss (grey skull)
!BITS   = $E870     ; bit table copy
!VIS    = $E880     ; 4 bytes per room (rooms $00-$9E)
!SCR    = $E100     ; 28 rows x 64 bytes BG3 tilemap image (1792 bytes, $7FE100-$7FE7FF; $7FD000-$7FDFFF holds the game's animated BG tiles)
!HUDSV  = $EE00     ; BG3 rows 0-5 saved from VRAM (384 bytes)

!SCRLEN  = 28*64
    incsrc "autosave_defs.asm"
!VRAMMAP = $5800
!VRAMCHR = $5000+($F0*8)
!HI      = $3C      ; palette 7 (HUD grey/blue), priority
!HI_ITEM = $28      ; palette 2 (HUD red), priority

!T_SLASH = $F0
!T_UNVIS = $F1
!T_VIS   = $F2
!T_CUR   = $F3
!T_DASH  = $F4
!T_ITEM  = $F5
!T_CURIT = $F6
!T_BOSS  = $F7
!T_CURBS = $F8
!T_SHOP  = $F9
!T_RIGHT = $FA
!T_LEFT  = $FB
!T_UP    = $FC
!T_DOWN  = $FD
!T_DOOR  = $FE

!VIEWW  = 30        ; map viewport: columns 1-30
!VIEWH  = 9         ;               rows 4-12
!VIEWX  = 1
!VIEWY  = 4

; ---------------------------------------------------------------------
org $00FFD7
    db $0C          ; 4 MB

; v8.1: the internal name in capitals. Snes9x 2005 (and other old
; Snes9x builds) recognise "demon's crest" and map the ROM with the
; Capcom copy-protection layout, which mirrors banks $C0-$FF onto the
; first 2 MB: the patch's code at $C0:8000 was never reached (black
; screen after the first one). The protection check itself is already
; switched off by the patch, so the plain LoROM map is the right one.
org $00FFC0
    db "DEMON'S CREST"

org $80B903         ; end of the stage main loop (was JSL $BC904B)
    JSL MapHook

org $8084E3         ; NMI: fixed colour upload (was LDA $B4 ... STA $2132 x3)
    JSL FixedColour
    BRA NmiColourDone
    padbyte $EA
    pad $8084FE
NmiColourDone:

org $C08000
; NMI: while the map is open, the dim colour wins over room effects
; (torch flicker etc.) that animate the fixed-colour shadows.
FixedColour:
    LDA.l $7F0000|!MAPON    ; exactly $A5 = the map is open (v7.1: before,
    CMP.b #$A5              ; any non-zero power-on garbage greyed the
    BNE .game               ; CAPCOM screen, the title and the story)
    LDA.b #$2C
    STA $2132
    LDA.b #$4C
    STA $2132
    LDA.b #$8C
    STA $2132
    RTL
.game:
    LDA $B4
    AND.b #$1F
    ORA.b #$20
    STA $2132
    LDA $B5
    AND.b #$1F
    ORA.b #$40
    STA $2132
    LDA $B6
    AND.b #$1F
    ORA.b #$80
    STA $2132
    RTL

MapHook:
    JSL $BC904B
    PHP
    REP #$30
    PHA
    PHX
    PHY
    PHB
    PHD
    LDA.w #$0000
    TCD
    SEP #$20
    LDA.b #$7F
    PHA
    PLB
    JSR Main
    REP #$30
    PLD
    PLB
    PLY
    PLX
    PLA
    PLP
    RTL

; ---------------------------------------------------------------------
Main:
    SEP #$20
    STZ !MAPON              ; map closed while the game runs
    REP #$30
    LDA !SIG
    CMP.w #$4D44
    BEQ .inited
    LDX.w #$01FE
-   STZ !SIG,x
    DEX
    DEX
    BPL -
    LDA.w #$4D44
    STA !SIG
    SEP #$20
    LDA.b #$FF
    STA !LASTRM
.inited:
    SEP #$30
    LDX.b #$07
-   LDA.l BitTbl,x
    STA !BITS,x
    DEX
    BPL -
    ; canonical room (variants of a room share its map and items)
    LDA $8D
    LSR A
    TAX
    LDA.l CanonTbl,x
    STA !CROOM
    LDA !INGAME             ; the attract demo: no autosave, no map
    BNE +                   ; marks
    RTS
+   JSR AutoSave
    SEP #$30
    LDA.b #$FF
    STA !CUR
    LDA !CROOM
    CMP.b #$A0
    BCC +
    RTS                     ; (not a stage room)
+   JSR MarkVisited         ; (v8.0: no boss bar)
    SEP #$30
    ; SELECT opens the map
    LDA $95
    AND.b #$20
    BEQ .done
    LDA $A0                 ; not while the screen is fading
    CMP.b #$0F
    BNE .done
    JSR SelectFree
    BCC .done
    JSR CanPause            ; only while the player has control
    BCC .done
    LDA !CROOM
    LSR A
    TAX
    LDA.l StageOfRoom,x
    BEQ .done
    STA !STG
    JSR MapScreen
.done:
    RTS

; C=1 when the game itself would allow its pause screen now: the
; player has control (no cutscene, door, boss intro/death, dying, ...).
; Same tests as the game's START handler at $84:8A2A.
CanPause:
    LDA $8D
    BEQ .no
    CMP.b #$22
    BEQ .no
    LDA.l $000EAC
    BNE .no
    LDA.l $0009EA
    CMP.b #$02
    BEQ .no
    LDA.l $000EA8
    BNE .no
    LDA.l $001062
    ORA.l $001061
    BEQ .no
    LDA.l $001042
    BNE .no
    LDA $50
    BNE .no
    LDA $FF
    BNE .no
    SEC
    RTS
.no:
    CLC
    RTS

; C=1 if no action is mapped to SELECT in the OPTIONS button map
SelectFree:
    REP #$20
    LDX.b #$00
-   LDA.l $7E1E46,x
    CMP.w #$2000
    BEQ .used
    INX
    INX
    CPX.b #$0A
    BCC -
    SEP #$20
    SEC
    RTS
.used:
    SEP #$20
    CLC
    RTS

; Mark the player's screen in this room as visited (m=8, x=8)
MarkVisited:
    LDA.l $7E101D
    CMP $79
    BCS .out
    STA !CX
    LDA.l $7E101F
    CMP $7A
    BCS .out
    STA !CY
    LDA.b #$00
    LDX !CY
    BEQ +
-   CLC
    ADC $79
    DEX
    BNE -
+   CLC
    ADC !CX
    CMP.b #$20
    BCS .out
    STA !CUR
    REP #$30
    LDA !CROOM
    AND.w #$00FE
    ASL A
    STA !BASE
    LDA !CUR
    AND.w #$00FF
    LSR A
    LSR A
    LSR A
    CLC
    ADC !BASE
    TAY
    LDA !CUR
    AND.w #$0007
    TAX
    SEP #$20
    LDA !BITS,x
    ORA !VIS,y
    STA !VIS,y
    SEP #$30
.out:
    RTS

; =====================================================================
;  The map screen (modal: the game is paused while we loop here)
; =====================================================================
MapScreen:
    SEP #$30
    STZ !SAVT               ; (the map redraws BG3: no SAVING... after)
    STZ !SAVP
    LDX.b #$04
-   LDA $B2,x               ; save colour-math shadows
    STA !SAV,x
    DEX
    BPL -
    LDA.b #$01              ; let the current frame finish
    JSL $80821E
    SEP #$30
    JSR SaveHUD
    LDA $B7                 ; pause HDMA effects (sky gradients would
    STA !SAVHD              ; otherwise undo the dimming line by line)
    STZ $B7
    LDA.l $000EE6
    STA !SAVHD2
    LDA.b #$00
    STA.l $000EE6
    LDA $AE                 ; hide sprites (HUD item slots, enemies)
    STA !SAVTM
    AND.b #$EF
    STA $AE
    LDA.b #$A5              ; (a value power-on RAM is unlikely to hold:
    STA !MAPON              ; the NMI's FixedColour checks for it)
    STZ $B2                 ; dim: (playfield - grey) / 2, BG3 untouched
    LDA.b #$E3              ; subtract+half on BG1, BG2, backdrop
    STA $B3
    LDA.b #$0C
    STA $B4
    STA $B5
    STA $B6
    JSR BuildScreen
    JSR QueueTiles
    JSR QueueScreen
.loop:
    SEP #$30
    LDA.b #$01
    JSL $80821E
    SEP #$30
    LDA.b #$0C              ; some rooms animate the fixed colour
    STA $B4                 ; (torch flicker): keep ours every frame
    STA $B5
    STA $B6
    LDA $95
    AND.b #$B0              ; B, SELECT or START closes
    BEQ .loop
.close:
    SEP #$30
    STZ !MAPON
    LDA !SAVHD
    STA $B7
    LDA !SAVHD2
    STA.l $000EE6
    LDA !SAVTM
    STA $AE
    LDX.b #$04
-   LDA !SAV,x
    STA $B2,x
    DEX
    BPL -
    JSR RestoreScreen
    JSR QueueScreen
    LDA.b #$01
    JSL $80821E
    SEP #$30
    RTS

; Read BG3 rows 0-5 (the HUD) from VRAM so we can put them back later
SaveHUD:
    PHB
    LDA.b #$00
    PHA
    PLB
    LDA.b #$80
    STA $2100               ; forced blank while we read VRAM
    STA $2115
    REP #$20
    LDA.w #!VRAMMAP
    STA $2116
    SEP #$20
    LDA $2139               ; dummy word read: the PPU's read latch lags
    LDA $213A               ; one word behind after setting the address
    LDA.b #$81              ; B bus -> A bus, two registers
    STA $4300
    LDA.b #$39
    STA $4301
    REP #$20
    LDA.w #!HUDSV
    STA $4302
    LDA.w #6*64
    STA $4305
    SEP #$20
    LDA.b #$7F
    STA $4304
    LDA.b #$01              ; (DMA channel 0: the game's HDMA uses 1-7)
    STA $420B
    LDA $A0
    STA $2100
    PLB
    RTS

; Buffer = saved HUD rows + empty rows
RestoreScreen:
    JSR ClearScr
    REP #$30
    LDX.w #6*64-2
-   LDA !HUDSV,x
    STA !SCR,x
    DEX
    DEX
    BPL -
    SEP #$30
    RTS

ClearScr:
    REP #$30
    LDX.w #!SCRLEN-2
-   STZ !SCR,x
    DEX
    DEX
    BPL -
    SEP #$30
    RTS

; =====================================================================
BuildScreen:
    SEP #$20
    LDA.b #!HI
    STA !CHI
    JSR ClearScr
    JSR DrawHeader
    JSR DrawArea
    JSR DrawItemList
    JSR DrawProgress
    SEP #$30
    RTS

; ---- text helpers (16-bit X/Y, 8-bit A) ----------------------------
PutChar:
    STA !SCR,y
    LDA !CHI
    STA !SCR+1,y
    INY
    INY
    RTS

; X = string address in bank $C0, Y = buffer offset
PutStr:
-   LDA.l $C00000,x
    BEQ +
    JSR PutChar
    INX
    BRA -
+   RTS

; string length of X -> A
StrLen:
    PHX
    STZ !CNT
-   LDA.l $C00000,x
    BEQ +
    INC !CNT
    INX
    BRA -
+   PLX
    LDA !CNT
    RTS

; A = 0..99
PutNum:
    LDX.w #$0000
-   CMP.b #10
    BCC +
    SBC.b #10
    INX
    BRA -
+   PHA
    TXA
    BEQ +
    CLC
    ADC.b #$30
    JSR PutChar
+   PLA
    CLC
    ADC.b #$30
    JMP PutChar

; Y = buffer offset of (row, col)
macro at(row, col)
    LDY.w #((<row>*32)+<col>)*2
endmacro

; ---- header: area name left, stage name right ----------------------
DrawHeader:
    REP #$10
    SEP #$20
    %at(2, 1)
    LDA !CROOM
    REP #$20
    AND.w #$00FE
    TAX
    LDA.l RoomNamePtr,x
    STA !WTMP               ; keep the area name for the comparison below
    BEQ +
    TAX
    SEP #$20
    JSR PutStr
+   SEP #$20
    LDA !STG
    DEC A
    ASL A
    REP #$20
    AND.w #$00FF
    TAX
    LDA.l StageNamePtr,x
    TAX
    SEP #$20
    JSR SameName            ; area called like the stage: name it once
    BCC +
    RTS
+   JSR StrLen
    STA !TMPB
    LDA.b #31
    SEC
    SBC !TMPB
    REP #$20
    AND.w #$00FF
    CLC
    ADC.w #2*32
    ASL A
    TAY
    SEP #$20
    JMP PutStr

; ---- is item entry X (16-bit offset into ItemTable) uncollected? C=1 yes
ItemLeft:
    PHX
    LDA.l ItemTable+2,x
    STA !TMPB
    LDA.l ItemTable+3,x
    PHA
    REP #$20
    LDA !TMPB
    AND.w #$00FF
    TAX
    SEP #$20
    PLA
    AND.l $7E1E50,x
    PLX
    CMP.b #$00
    BEQ +
    CLC
    RTS
+   SEC
    RTS

; ---- cells of room !SROOM holding items still out there -> !ITM / !BOS
ScanRoom:
    REP #$10
    SEP #$20
    STZ !ITM
    STZ !ITM+1
    STZ !ITM+2
    STZ !ITM+3
    STZ !BOS
    STZ !BOS+1
    STZ !BOS+2
    STZ !BOS+3
    STZ !GBS
    STZ !GBS+1
    STZ !GBS+2
    STZ !GBS+3
    LDX.w #$0000            ; every boss of this area -> !GBS
.bloop:
    LDA.l BossCells,x
    CMP.b #$FF
    BEQ .bdone
    CMP !SROOM
    BNE .bnext
    PHX
    LDA.l BossCells+1,x     ; cell
    PHA
    LSR A
    LSR A
    LSR A
    REP #$20
    AND.w #$0003
    TAY
    SEP #$20
    PLA
    AND.b #$07
    REP #$20
    AND.w #$00FF
    TAX
    SEP #$20
    LDA !BITS,x
    ORA !GBS,y
    STA !GBS,y
    PLX
.bnext:
    INX
    INX
    BRA .bloop
.bdone:
    LDX.w #$0000
.loop:
    LDA.l ItemTable,x
    CMP.b #$FF
    BEQ .done
    CMP !SROOM
    BNE .next
    JSR ItemLeft
    BCC .next
    PHX
    LDA.l ItemTable+5,x
    STA !TMPHI              ; kind
    LDA.l ItemTable+1,x     ; cell
    PHA
    LSR A
    LSR A
    LSR A
    REP #$20
    AND.w #$0003
    TAY
    SEP #$20
    PLA
    AND.b #$07
    REP #$20
    AND.w #$00FF
    TAX
    SEP #$20
    LDA !BITS,x
    STA !CNT                ; this cell's bit
    ORA !ITM,y
    STA !ITM,y
    LDA !TMPHI
    CMP.b #$01
    BNE +
    LDA !CNT
    ORA !BOS,y
    STA !BOS,y
+   PLX
.next:
    REP #$20
    TXA
    CLC
    ADC.w #$0007
    TAX
    SEP #$20
    BRA .loop
.done:
    RTS

; ---- carry set if the string at X equals the area name at !WTMP ----
SameName:
    REP #$30
    LDA !WTMP
    BNE +
    SEP #$20
    CLC
    RTS
+   PHX
    STA !WTMP2
.cmp:
    SEP #$20
    LDA.l $C00000,x         ; stage name char
    STA !TMPB
    PHX
    LDX !WTMP2
    LDA.l $C00000,x         ; area name char
    INX
    STX !WTMP2
    PLX
    INX
    CMP !TMPB
    BNE .diff
    CMP.b #$00
    BNE .cmp
    PLX
    SEC
    RTS
.diff:
    PLX
    CLC
    RTS

; ---- the area you're in, with labelled exits ------------------------
DrawArea:
    REP #$30
    LDA !CROOM
    AND.w #$00FE
    TAX
    LDA.l AreaScreenPtr,x
    BNE +
    SEP #$30
    RTS
+   TAX
    SEP #$20
    LDA.l $C00000,x
    STA !RW
    LDA.l $C00001,x
    STA !RH
    LDA.l $C00002,x
    STA !RX                 ; grid column
    LDA.l $C00003,x
    STA !RY                 ; grid row
    INX
    INX
    INX
    INX
    STX !EPTR
    LDA !CROOM
    STA !SROOM
    JSR ScanRoom
    REP #$20
    LDA !SROOM
    AND.w #$00FE
    ASL A
    STA !BASE
    SEP #$20
    STZ !LY
.row:
    LDA !LY
    CMP !RH
    BCS .ops
    STZ !LX
.col:
    LDA !LX
    CMP !RW
    BCS .nextrow
    LDA !RY
    CLC
    ADC !LY
    REP #$20
    AND.w #$00FF
    ASL A
    ASL A
    ASL A
    ASL A
    ASL A
    STA !WTMP2
    LDA !RX
    AND.w #$00FF
    CLC
    ADC !LX
    AND.w #$00FF
    CLC
    ADC !WTMP2
    ASL A
    TAY
    SEP #$20
    JSR CellTile
    INC !LX
    BRA .col
.nextrow:
    INC !LY
    BRA .row
.ops:                       ; arrows, doors and destination names
    LDX !EPTR
.op:
    LDA.l $C00000,x
    CMP.b #$FF
    BNE +
    RTS
+   REP #$20
    AND.w #$00FF
    ASL A
    ASL A
    ASL A
    ASL A
    ASL A
    STA !WTMP2
    LDA.l $C00001,x
    AND.w #$00FF
    CLC
    ADC !WTMP2
    ASL A
    TAY
    SEP #$20
    LDA.l $C00002,x
    INX
    INX
    INX
    CMP.b #$00
    BNE .str
    LDA.l $C00000,x
    JSR PutChar
    INX
    BRA .op
.str:
    JSR PutStr
    INX
    BRA .op

; Write the tile for cell (LX, LY) of room SROOM at buffer offset Y
CellTile:
    ; cell index = LY*RW + LX
    LDA !LY
    STA !CNT
    LDA.b #$00
.mul:
    DEC !CNT
    BMI .mdone
    CLC
    ADC !RW
    BRA .mul
.mdone:
    CLC
    ADC !LX
    STA !CNT                ; cell index
    ; byte (0-3) and bit of this cell
    LSR A
    LSR A
    LSR A
    REP #$20
    AND.w #$0003
    STA !WTMP2              ; byte index
    CLC
    ADC !BASE
    TAX
    SEP #$20
    LDA !VIS,x
    STA !TMPB               ; visited bits
    LDA !CNT
    AND.b #$07
    REP #$20
    AND.w #$00FF
    TAX
    SEP #$20
    LDA !BITS,x
    STA !WTMP               ; this cell's bit
    LDX !WTMP2              ; X = byte index (high byte of WTMP2 is 0)
    LDA.b #!HI
    STA !TMPHI
    LDA !TMPB
    AND !WTMP
    BEQ +
    LDA.b #!T_VIS
    BRA ++
+   LDA.b #!T_UNVIS
++  STA !TMPB
    ; you are here?
    STZ !WTMP+1
    LDA !SROOM
    CMP !CROOM
    BNE +
    LDA !CNT
    CMP !CUR
    BNE +
    INC !WTMP+1
    LDA.b #!T_CUR
    STA !TMPB
+   ; item / boss?
    LDA !ITM,x
    AND !WTMP
    BNE .item
    LDA !GBS,x              ; a boss with nothing (left) to win: grey skull
    AND !WTMP
    BEQ .put
    LDA !WTMP+1
    BEQ +
    LDA.b #!T_CURBS
    BRA ++
+   LDA.b #!T_BOSS
++  STA !TMPB
    BRA .put
.item:
    LDA.b #!HI_ITEM
    STA !TMPHI
    LDA !BOS,x
    AND !WTMP
    BEQ .plain
    LDA !WTMP+1
    BEQ +
    LDA.b #!T_CURBS
    BRA ++
+   LDA.b #!T_BOSS
++  STA !TMPB
    BRA .put
.plain:
    LDA !WTMP+1
    BEQ +
    LDA.b #!T_CURIT
    BRA ++
+   LDA.b #!T_ITEM
++  STA !TMPB
.put:
    LDA !TMPB               ; a screen that doesn't exist in the level
    CMP.b #!T_CUR           ; (e.g. the empty sky above most of
    BCS .draw               ; Outside 2) is left blank, unless you're
                            ; in it or it has an item or a boss
    REP #$20
    LDA !SROOM
    AND.w #$00FE
    ASL A
    CLC
    ADC !WTMP2              ; + byte index
    TAX
    SEP #$20
    LDA.l AreaMask,x
    AND !WTMP
    BNE .draw
    RTS
.draw:
    LDA !TMPB
    STA !SCR,y
    LDA !TMPHI
    STA !SCR+1,y
    RTS

; ---- "STILL TO FIND": missing items of this stage, by name ------------
DrawItemList:
    REP #$10
    SEP #$20
    STZ !LINES
    LDX.w #$0000
.loop:
    LDA.l ItemTable,x
    CMP.b #$FF
    BNE +
    JMP .done
+   LDA.l ItemTable+4,x
    CMP !STG
    BNE .skip
    JSR ItemLeft
    BCC .skip
    LDA !LINES
    CMP.b #8
    BCC +
.skip:
    JMP .next
+
    STX !EPTR
    ; row = 15 + LINES
    CLC
    ADC.b #15
    REP #$20
    AND.w #$00FF
    ASL A
    ASL A
    ASL A
    ASL A
    ASL A
    STA !WTMP2              ; row*32
    CLC
    ADC.w #1
    ASL A
    TAY
    SEP #$20
    ; icon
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
    LDA.b #!HI_ITEM
    STA !SCR+1,y
    ; item name at col 3
    REP #$20
    LDA !WTMP2
    CLC
    ADC.w #3
    ASL A
    TAY
    LDX !EPTR
    LDA.l ItemTable+6,x
    AND.w #$00FF
    ASL A
    TAX
    LDA.l ItemNamePtr,x
    TAX
    SEP #$20
    JSR PutStr
    ; area name at col 18
    REP #$20
    LDA !WTMP2
    CLC
    ADC.w #18
    ASL A
    TAY
    LDX !EPTR
    LDA.l ItemTable,x
    AND.w #$00FF
    CMP.w #$00FE
    BNE +
    LDA.w #RmNShop
    BRA ++
+   TAX
    LDA.l RoomNamePtr,x
++  TAX
    SEP #$20
    JSR PutStr
    INC !LINES
    LDX !EPTR
.next:
    REP #$20
    TXA
    CLC
    ADC.w #$0007
    TAX
    SEP #$20
    JMP .loop
.done:
    %at(14, 1)
    LDA !LINES
    BEQ +
    LDX.w #StrToFind
    JMP PutStr
+   LDX.w #StrAllFound
    JMP PutStr

; ---- totals ---------------------------------------------------------
Pop:
    STZ !CNT
-   ASL A
    BCC +
    INC !CNT
+   CMP.b #$00
    BNE -
    LDA !CNT
    RTS

; X = label, A = n, !TMPB = total, Y = buffer offset
Stat:
    PHA
    JSR PutStr
    PLA
    JSR PutNum
    LDA.b #!T_SLASH
    JSR PutChar
    LDA !TMPB
    JMP PutNum

DrawProgress:
    REP #$10
    SEP #$20
    LDA.l $7E1E50           ; each life-up adds 1 max HP (4 -> 20)
    SEC
    SBC.b #$04
    BCS +
    LDA.b #$00
+   PHA
    LDA.b #16
    STA !TMPB
    PLA
    %at(24, 1)
    LDX.w #StrLife
    JSR Stat
    LDA.l $7E1E51           ; fire/crest powers: start Fire + 8 + Heaven
    JSR Pop
    STA !IDX
    LDA.l $7E1E52
    AND.b #$01
    SEC
    ADC !IDX
    PHA
    LDA.b #10
    STA !TMPB
    PLA
    %at(24, 17)
    LDX.w #StrCrest
    JSR Stat
    LDA.l $7E1E52           ; spells: $1E52 bits 1-5
    AND.b #$3E
    JSR Pop
    PHA
    LDA.b #5
    STA !TMPB
    PLA
    %at(25, 1)
    LDX.w #StrSpell
    JSR Stat
    LDA.l $7E1E52           ; potions: $1E52 bits 6-7 + $1E53 bits 0-2
    AND.b #$C0
    JSR Pop
    STA !IDX
    LDA.l $7E1E53
    AND.b #$07
    JSR Pop
    CLC
    ADC !IDX
    PHA
    LDA.b #5
    STA !TMPB
    PLA
    %at(25, 17)
    LDX.w #StrPotion
    JSR Stat
    LDA.l $7E1E53           ; talismans: $1E53 bits 3-7
    AND.b #$F8
    JSR Pop
    PHA
    LDA.b #5
    STA !TMPB
    PLA
    %at(26, 1)
    LDX.w #StrTalis
    JMP Stat

; ---- add to the game's VRAM DMA list ($0500, 8-byte entries, end=$81)
QueueTiles:
    SEP #$30
    LDX $81
    CPX.b #$E8
    BCS +
    LDA.b #$80
    STA.l $000500,x
    REP #$20
    LDA.w #!VRAMCHR
    STA.l $000501,x
    LDA.w #15*16
    STA.l $000503,x
    LDA.w #TileData
    STA.l $000505,x
    SEP #$20
    LDA.b #TileData>>16
    STA.l $000507,x
    TXA
    CLC
    ADC.b #$08
    STA $81
+   RTS

QueueScreen:
    SEP #$30
    LDX $81
    CPX.b #$E8
    BCS +
    LDA.b #$80
    STA.l $000500,x
    REP #$20
    LDA.w #!VRAMMAP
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

; ---------------------------------------------------------------------
BitTbl:
    db $01,$02,$04,$08,$10,$20,$40,$80
StrToFind:   db "STILL TO FIND",0
StrAllFound: db "ALL ITEMS FOUND IN THIS STAGE",0
StrLife:     db "LIFE ",0
StrCrest:    db "CREST ",0
StrSpell:    db "SPELL ",0
StrPotion:   db "POTION ",0
StrTalis:    db "TALISMAN ",0
TileData:
    incbin "tiles.bin"

    incsrc "autosave.asm"
    incsrc "data_v2.asm"
    incsrc "worldmap.asm"
    incsrc "identify.asm"
    incsrc "shoptext.asm"
    incsrc "shophover.asm"
    incsrc "speed.asm"

; pad the image to the full 4 MB the header declares
org $FFFFFF
    db $00
