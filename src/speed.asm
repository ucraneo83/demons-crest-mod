; =====================================================================
;  Speed-ups (v6.2). The game's own logic is unchanged: same results,
;  less CPU time, so fewer frames run at half speed.
; =====================================================================

; ---------------------------------------------------------------------
;  1. Sprite priority sort ($80:F6D6). Every frame the game sorts its
;     three sprite lists ($0A00/$0B00/$0C00, 4-byte entries: priority
;     word, object word) with an exchange sort that always does
;     n*(n-1)/2 compares. The order is total (priority high to low, then
;     object address low to high), so any correct sort gives exactly the
;     same list. Insertion sort does the same job in about n compares
;     when the list is already almost in order - which it is, frame to
;     frame.
; ---------------------------------------------------------------------
pushpc
org $80F6D6
    JSL SortFast
    JMP $F719               ; the game's OAM building, as before
pullpc

; in: A = end (exclusive), Y = start; m=16 x=16, D=0 (as the original)
SortFast:
    STA $0C
    STY $0E
    TYA
    CLC
    ADC.w #$0004
    TAX                     ; X = i (the element to insert)
.outer:
    CPX $0C
    BCS .done
    LDA $0000,x             ; key = a[i]
    STA $0008
    LDA $0002,x
    STA $000A
    TXY                     ; Y = hole
.inner:
    CPY $0E
    BEQ .place
    DEY
    DEY
    DEY
    DEY                     ; Y = previous element
    LDA $0008               ; key before it? (higher priority, or the
    CMP $0000,y             ;  same priority and a lower object word)
    BCC .back
    BNE .shift
    LDA $000A
    CMP $0002,y
    BCS .back
.shift:
    LDA $0000,y             ; move it up one place
    STA $0004,y
    LDA $0002,y
    STA $0006,y
    BRA .inner
.back:
    INY
    INY
    INY
    INY
.place:
    LDA $0008
    STA $0000,y
    LDA $000A
    STA $0002,y
    INX
    INX
    INX
    INX
    BRA .outer
.done:
    RTL

; ---------------------------------------------------------------------
;  2. Ovnunu's lair: the wobble of the background ($83:BE08) is a
;     per-line table (about 50 lines, every frame) built with memory
;     operands only. Same table, same leftovers in $0000-$0004, with the
;     running values kept in registers.
; ---------------------------------------------------------------------
pushpc
org $83BE08
    JSL Wobble
    JMP $BE6E
pullpc

; in: D = the object ($39 start, $3B end), DB = $81, m=16 x=16
; v7.7: same table, same leftovers ($00 events, $02 step, $04 fraction,
; A = Y = the last value, X = end), built run by run: the lines between
; two steps of the ramp only add the fraction (no store), then the run is
; written by an unrolled block of stores. About half the time.
pushpc
org $C18000
Wobble:
    LDA $1DF2               ; step = 0 (slope 0 or $8000): the plain
    ASL A                   ; loop (every line a step / never a step)
    BNE +
    JML WobbleSlow
+   LDX $39                 ; start index
    LDA $3B
    PHA                     ; end
    PHD
    PEA $0000
    PLD                     ; D = 0
    LDA $06
    PHA
    LDA $08
    PHA
    LDA $0A
    PHA
    LDA $0C
    PHA
    LDA $0E
    PHA
    LDA $10
    PHA                     ; (stack: $10 $0E $0C $0A $08 $06 D end)
    TXA
    SEC
    SBC $0F,s               ; lines = (start - end) / 2
    LSR A
    STA $06
    LDA $C6
    STA $08                 ; the line value
    LDA $1DF2
    ASL A
    STA $02                 ; step
    EOR.w #$FFFF
    INC A
    STA $0A                 ; d = -step: fraction + step carries
    STZ $00                 ;   exactly when fraction >= d
    LDA $1DF2               ; (sign, before DB changes)
    PHB
    PEA $7F7F
    PLB
    PLB                     ; DB = $7F: the table at $7F:F010
    CMP.w #$8000
    BCC +
    JMP .neg
+   LDA $0A                 ; slope up: a step (value - 1) when the
    BPL +                   ; fraction does NOT carry: rare if d < $8000
    JMP .pfreq
+   LDA.w #$0000            ; fraction
.prun:
    LDY $06
    BNE +
    JMP .done
+   SEC
.prun_run:
    STX $0C                 ; the run starts here
-   SBC $0A
    BCC .prun_end
    DEX
    DEX
    DEY
    BNE -
    STA $04                 ; to the end: the run reaches the last line
    JSR WobFillC
    JMP .done
.prun_end:
    STA $04
    JSR WobFillC              ; the run above this line
    DEC $08
    LDA $08
    STA $F010,x             ; this line
    DEX
    DEX
    DEY
    BNE +
    JMP .done
+   LDA $04
    SEC
    BRA .prun_run

.pfreq:
    LDA.w #$0000
.pfrun:
    LDY $06
    BNE +
    JMP .done
+   CLC
.pfrun_run:
    STX $0C                 ; the run starts here
-   ADC $02
    BCS .pfrun_end
    DEX
    DEX
    DEY
    BNE -
    STA $04                 ; to the end: the run reaches the last line
    JSR WobFillD
    JMP .done
.pfrun_end:
    STA $04
    JSR WobFillD              ; the run above this line
    LDA $08
    STA $F010,x             ; this line
    DEX
    DEX
    DEY
    BNE +
    JMP .done
+   LDA $04
    CLC
    BRA .pfrun_run

.neg:                       ; slope down: a step (value + 1) when it
    LDA $0A                 ; carries: rare if d > $8000
    BMI +
    JMP .nfreq
+   LDA.w #$0000
.nrun:
    LDY $06
    BNE +
    JMP .done
+   CLC
.nrun_run:
    STX $0C                 ; the run starts here
-   ADC $02
    BCS .nrun_end
    DEX
    DEX
    DEY
    BNE -
    STA $04                 ; to the end: the run reaches the last line
    JSR WobFillC
    JMP .done
.nrun_end:
    STA $04
    JSR WobFillC              ; the run above this line
    INC $08
    LDA $08
    STA $F010,x             ; this line
    DEX
    DEX
    DEY
    BNE +
    JMP .done
+   LDA $04
    CLC
    BRA .nrun_run

.nfreq:
    LDA.w #$0000
.nfrun:
    LDY $06
    BNE +
    JMP .done
+   SEC
.nfrun_run:
    STX $0C                 ; the run starts here
-   SBC $0A
    BCC .nfrun_end
    DEX
    DEX
    DEY
    BNE -
    STA $04                 ; to the end: the run reaches the last line
    JSR WobFillI
    JMP .done
.nfrun_end:
    STA $04
    JSR WobFillI              ; the run above this line
    LDA $08
    STA $F010,x             ; this line
    DEX
    DEX
    DEY
    BNE +
    JMP .done
+   LDA $04
    SEC
    BRA .nfrun_run

.done:
    PLB
    LDA $1DF2
    CMP.w #$8000
    BCS +
    LDA $C6                 ; integer, as the game leaves it
    SEC
    SBC $08
    STA $00
    BRA ++
+   LDA $08
    SEC
    SBC $C6
    STA $00
++  LDY $08                 ; A at the end: the last value, as before
    PLA
    STA $10
    PLA
    STA $0E
    PLA
    STA $0C
    PLA
    STA $0A
    PLA
    STA $08
    PLA
    STA $06
    PLD
    PLA                     ; (end)
    TYA
    RTL

; the lines above X up to the run's start ($0C): equal values ($08) /
; each one less / each one more, top line first; then $08 = the last
; value. DB = $7F. Unrolled stores entered n from the end (fixed offsets
; from X, the line under the run). Keeps X, Y.
macro wobfill(name, op, size)
<name>:
    TXA
    EOR.w #$FFFF
    SEC
    ADC $0C                 ; 2n
    BEQ .none
    STA $0E
    if <size> == 3
        LSR A
        CLC
        ADC $0E             ; 3n
    else
        ASL A               ; 4n
    endif
    EOR.w #$FFFF
    SEC
    ADC.w #<name>End
    STA $10
    LDA $08
    JMP ($0010)
.none:
    RTS
    !wk = 224
    while !wk >= 1
        <op>
        STA $F010+(2*!wk),x
        !wk #= !wk-1
    endwhile
<name>End:
    STA $08
    RTS
endmacro
    %wobfill(WobFillC, "", 3)
    %wobfill(WobFillD, "DEC A", 4)
    %wobfill(WobFillI, "INC A", 4)
pullpc

WobbleSlow:
    LDX $39                 ; start index
    LDA $3B
    PHA                     ; end index
    PHD
    PEA $0000
    PLD                     ; D = 0: $00/$02/$04 are the game's own
    LDA $06                 ; scratch ($0000-$0004); keep $06/$08
    PHA
    LDA $08
    PHA
    LDA $07,s               ; (stack: $08, $06, D, end)
    STA $06                 ; end
    LDA $C6
    STA $08                 ; the line value
    LDA $1DF2               ; slope: step = slope * 2 (16-bit)
    CMP.w #$8000
    BCS .neg
    ASL A
    STA $02
    STZ $00
    LDA.w #$0000            ; fraction
-   CLC
    ADC $02
    BCS +                   ; (the game counts +1 when there is NO carry
    DEC $08                 ;  here; value = C6 - count)
+   TAY
    LDA $08
    STA $7FF010,x
    TYA
    DEX
    DEX
    CPX $06
    BNE -
    STA $04                 ; fraction
    LDA $C6
    SEC
    SBC $08
    STA $00                 ; integer
    BRA .exit
.neg:
    ASL A
    STA $02
    STZ $00
    LDA.w #$0000
-   CLC
    ADC $02
    BCC +
    INC $08                 ; (value = C6 + integer)
+   TAY
    LDA $08
    STA $7FF010,x
    TYA
    DEX
    DEX
    CPX $06
    BNE -
    STA $04
    LDA $08
    SEC
    SBC $C6
    STA $00
.exit:
    LDY $08                 ; A at the end: the last value, as before
    PLA
    STA $08
    PLA
    STA $06
    PLD
    PLA                     ; (end)
    TYA
    RTL

; ---------------------------------------------------------------------
;  3. Sprite pieces -> OAM ($80:F740-$80:F7FB), the game's busiest
;     routine when the screen is full of sprites. Same OAM, written
;     with less bookkeeping per piece:
;       * flipped / not flipped objects get their own loop (the game
;         tested the flip for every piece);
;       * the high-table position ($0002 byte, $0004 bit pair) is not
;         counted piece by piece: it always equals what the OAM index
;         gives (index/16 even, and (index/2) & $E), so it is worked out
;         only when a piece needs a high-table bit, and stored on exit;
;       * the OAM index is stored on exit instead of after every piece.
;     In: X = piece data (+$7F1000), Y = OAM index, $0006 = pieces,
;     $0008 = flip ($4000), $000A = priority, D = the object ($10 x,
;     $12 y). m=16 x=16.
; ---------------------------------------------------------------------
pushpc
org $80F740
    JML BuildFast
pullpc

BuildFast:
    LDA $0008
    BEQ .plain
    JMP BuildFlip
.plain:
    LDA $7F1000,x           ; x
    CLC
    ADC $10
    STA $0700,y
    BIT.w #$0100
    BNE .xhigh
.y:
    LDA $7F1004,x           ; y
    CLC
    ADC $12
    STA $0701,y
    CMP.w #$00E0            ; shown: y < $E0 or y >= -$20
    BCC +
    CMP.w #$FFE0
    BCC .hide
+
    LDA $7F1006,x           ; tile, attributes
    BIT.w #$1000
    BNE .big
    AND.w #$CFFF
    ORA $000A
    EOR $0008
    STA $0702,y
.next:
    INY
    INY
    INY
    INY
    CPY.w #$0200
    BNE .adv
    JMP BuildFull
.adv:
    TXA
    CLC
    ADC.w #$0008
    TAX
    DEC $0006
    BNE .plain
    JMP BuildDone
.xhigh:
    AND.w #$00FF            ; just left of the screen: high x bit
    CMP.w #$00F3            ; further left: not shown
    BCC .hide
    JSR BuildHiOr           ; ($B7C9 mask)
    BRA .y
.big:
    PHA
    AND.w #$CFFF
    ORA $000A
    EOR $0008
    STA $0702,y
    PLA
    JSR BuildHiSize         ; size bit
    BRA .next
.hide:
    LDA.w #$00E0
    STA $0701,y
    JSR BuildHiAnd          ; clear its bits ($B7D9 mask)
    BRA .adv

BuildFlip:                  ; the same, x from the flipped column
.loop:
    LDA $7F1002,x
    CLC
    ADC $10
    STA $0700,y
    BIT.w #$0100
    BNE .xhigh
.y:
    LDA $7F1004,x
    CLC
    ADC $12
    STA $0701,y
    CMP.w #$00E0            ; shown: y < $E0 or y >= -$20
    BCC +
    CMP.w #$FFE0
    BCC .hide
+
    LDA $7F1006,x
    BIT.w #$1000
    BNE .big
    AND.w #$CFFF
    ORA $000A
    EOR $0008
    STA $0702,y
.next:
    INY
    INY
    INY
    INY
    CPY.w #$0200
    BNE .adv
    JMP BuildFull
.adv:
    TXA
    CLC
    ADC.w #$0008
    TAX
    DEC $0006
    BNE .loop
    JMP BuildDone
.xhigh:
    AND.w #$00FF
    CMP.w #$00F3
    BCC .hide
    JSR BuildHiOr
    BRA .y
.big:
    PHA
    AND.w #$CFFF
    ORA $000A
    EOR $0008
    STA $0702,y
    PLA
    JSR BuildHiSize
    BRA .next
.hide:
    LDA.w #$00E0
    STA $0701,y
    JSR BuildHiAnd
    BRA .adv

; the piece's place in the OAM high table, from the OAM index Y:
; X = byte (Y/16, even), Y = bit pair ((Y/2) & $E). Keeps X, Y.
macro hipos()
    PHY
    PHX
    TYA
    LSR A
    LSR A
    LSR A
    LSR A
    AND.w #$FFFE
    TAX
    TYA
    LSR A
    AND.w #$000E
    TAY
endmacro
BuildHiOr:                  ; x high bit (the game's $B7C9 masks)
    %hipos()
    LDA $B7C9,y
    ORA $0900,x
    STA $0900,x
    PLX
    PLY
    RTS
BuildHiSize:                ; large sprite ($B7B9 masks)
    %hipos()
    LDA $B7B9,y
    ORA $0900,x
    STA $0900,x
    PLX
    PLY
    RTS
BuildHiAnd:                 ; hidden piece: clear both ($B7D9 masks)
    %hipos()
    LDA $B7D9,y
    AND $0900,x
    STA $0900,x
    PLX
    PLY
    RTS

; OAM full: like the game ($80:F815), with the position of the last
; piece written
BuildFull:
    STY $0000
    DEY                     ; ($0002/$0004 stay at the last piece, as
    DEY                     ;  the game stops before advancing them)
    DEY
    DEY
    JSR BuildPos
    JML $80F815

BuildDone:
    STY $0000
    JSR BuildPos
    JML $80F7FE

BuildPos:                   ; $0002/$0004 for OAM index Y
    TYA
    LSR A
    LSR A
    LSR A
    LSR A
    AND.w #$FFFE
    STA $0002
    TYA
    LSR A
    AND.w #$000E
    STA $0004
    RTS

; ---------------------------------------------------------------------
;  4. The object loop ($82:8600, every frame, 40 slots). v7.7: the
;     48-bit "this object" mask at $0E9E-$0EA3 (read by the hit code:
;     $0EA0/$0EA2) was shifted one place per slot - three slow
;     read-modify-writes, 40 times. Now it is set from a table only for
;     the objects that run, and cleared at the end (as 40 shifts leave
;     it). The object's own code, copied byte for byte, is unchanged.
; ---------------------------------------------------------------------
pushpc
org $828600
ObjLoop:
    REP #$30
    LDY.w #$1080
.loop:
    LDA $00FF               ; (frozen: only objects with $2C = 0 run)
    AND.w #$00FF
    BEQ +
    LDA $002C,y
    BNE .next
+   LDA $0000,y
    AND.w #$00FF
    BNE .live
.next:
    TYA
    CLC
    ADC.w #$0050
    TAY
    CPY.w #$1D50
    BCC .loop
    JML ObjLoopEnd
.live:
    TYX
    LDA.l ObjMask-$1080,x
    STA $0E9E
    LDA.l ObjMask-$1080+2,x
    STA $0EA0
    LDA.l ObjMask-$1080+4,x
    STA $0EA2
    db $5A,$98,$5B,$A9,$FF,$00,$14,$1A,$A5,$02,$29,$FF,$00,$0A,$AA,$A5,$00,$89,$06,$00,$F0,$28,$89,$02,$00,$F0,$0C,$89,$20,$00,$D0,$13,$DA,$FC,$00,$80,$C2,$30,$FA,$A5,$00,$89,$04,$00,$F0,$2A,$FC,$80,$81,$80,$25,$C6,$2C,$D0,$F0,$A9,$20,$00,$14,$00,$80,$E9,$89,$01,$00,$F0,$0D,$49,$01,$00,$09,$06,$00,$85,$00,$FC,$00,$83,$80,$08,$89,$08,$00,$F0,$03,$FC,$80,$84,$C2,$30,$A5,$00,$29,$FF,$00,$F0,$08,$A5,$31,$85,$1C,$A5,$34,$85,$1E,$7A               ; PHY / D = object / ... / PLY ($82:8626-868F)
    JMP .next
warnpc $8286AE
pullpc

pushpc
org $C1A000
ObjLoopEnd:                 ; after 40 shifts the mask is 0
    STZ $0E9E
    STZ $0EA0
    STZ $0EA2
    LDA.w #$0000
    TCD
    SEP #$30
    RTL
ObjMask:                    ; at +($50 * slot): 1 << (8 + slot), 48 bits
    !k = 0
    while !k < 40
        org ObjMask+($50*!k)
        if !k < 8
            dw $0100<<!k,$0000,$0000
        elseif !k < 24
            dw $0000,1<<(!k-8),$0000
        else
            dw $0000,$0000,1<<(!k-24)
        endif
        !k #= !k+1
    endwhile
pullpc
