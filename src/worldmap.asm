;=====================================================================
;  World map (v8.0)
;    * START shows the game's own map, as in the original (v7.2's names
;      on it are gone).
;    * SELECT (while Firebrand flies freely) opens STILL TO FIND: the
;      items you haven't got yet, stage by stage, with the area each is
;      in. UP/DOWN scroll; SELECT, START or B returns.
;    * SAVING in the lower right corner after the world-map autosave
;      (v7.5).
;  The list screen is modal (the game waits, like the stage map). It
;  switches the PPU from mode 7 to mode 1 with BG3 only: BG3 characters
;  at VRAM $5000-$57FF and its tilemap at $5C00, both unused (empty) on
;  the world map, and colours 0-31, which are kept and put back.
; =====================================================================

pushpc
org $80B001                 ; world map loop (was JSL $BC904B)
    JSL WorldHook
org $80B008                 ; world map loop, after the game has built
    JSL WorldPost           ; its sprites (was INC $0073 / JSL $849C04)
    NOP
    NOP
    NOP
pullpc

!WMCHR  = $7A00             ; VRAM word address of sprite tiles $1A0-$1BF
!WMX    = $ED31             ; label pen x
!WGATTR  = $33              ; priority 3, palette 1 (the game's numerals),
                            ; second name table

!WLSV   = $EE00             ; 24: $A0-$B7 kept (the stage map's HUD
                            ; buffer, free on the world map)
!WLSV2  = $EE18             ; 4: $0EE6, $0E57, $0E58, $0E5B
!WLPAL  = $EE20             ; 64: colours 0-31 kept
!WLL    = $EE60             ; 64: the list's lines ($80|stage, or item no.)
!WLN    = $EEA0             ; lines in the list
!WLTOP  = $EEA1             ; first line shown
!WLREP  = $EEA2             ; UP/DOWN repeat timer
!WLCNT  = $EEA3             ; scratch
!WLROWS = 22                ; list rows on screen (rows 4-25)
!WLMAP  = $5C00             ; BG3 tilemap (VRAM words)
!WLCHR  = $5000             ; BG3 characters

WorldPost:
    PHP
    SEP #$20
    LDA.l $000073           ; (the two instructions this replaces)
    INC A
    STA.l $000073
    PLP
    JSL $849C04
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
    JSR WGSaving
    REP #$30
    PLD
    PLB
    PLY
    PLX
    PLA
    PLP
    RTL

; v7.5: SAVING in the bottom right corner for 2 seconds after the
; world-map autosave (the stages show SAVING... in the HUD; the world
; map has no BG3). Same letters and palette as the names.
WGSaving:
    SEP #$30
    LDA !WSAVT
    BEQ .rts
    LDA !INGAME
    BEQ .rts
    LDA !WSFONT
    BNE .draw
    LDX $81                 ; first: queue the letters
    CPX.b #$E8
    BCS .rts
    LDA.b #$80
    STA.l $000500,x
    REP #$20
    LDA.w #!WMCHR
    STA.l $000501,x
    LDA.w #1024
    STA.l $000503,x
    LDA.w #WGFont
    STA.l $000505,x
    SEP #$20
    LDA.b #WGFont>>16
    STA.l $000507,x
    TXA
    CLC
    ADC.b #$08
    STA $81
    INC !WSFONT
.rts:
    RTS
.draw:
    DEC !WSAVT
    REP #$10
    LDX.w #$0000            ; the first hidden OAM entry
-   LDA.l $000701,x
    CMP.b #$E0
    BCS +
    INX
    INX
    INX
    INX
    CPX.w #$0200
    BCC -
    RTS
+   LDA.b #200
    STA !WMX
    LDY.w #$0000
-   PHX
    TYX
    LDA.l WGSavTxt,x
    PLX
    CMP.b #$00
    BEQ .rts
    CPX.w #$0200            ; OAM full
    BCS .rts
    CLC
    ADC.b #$5F              ; 'A' ($41) -> tile $1A0
    STA.l $000702,x
    LDA !WMX
    STA.l $000700,x
    CLC
    ADC.b #$08
    STA !WMX
    LDA.b #200
    STA.l $000701,x
    LDA.b #!WGATTR
    STA.l $000703,x
    JSR WGSmall
    INX
    INX
    INX
    INX
    INY
    BRA -
WGSavTxt:
    db "SAVING",0

; OAM entry at byte offset X: small, x < 256 (its 2 bits in the high
; table). m=8 x=16, keeps X Y
WGSmall:
    PHX
    PHY
    REP #$20
    TXA
    LSR A
    LSR A                   ; entry
    PHA
    LSR A
    LSR A
    TAY                     ; its byte in the high table
    PLA
    AND.w #$0003
    TAX                     ; its 2 bits
    SEP #$20
    LDA.l WGHiMask,x
    TYX
    AND.l $000900,x
    STA.l $000900,x
    PLY
    PLX
    RTS
WGHiMask:
    db $FC,$F3,$CF,$3F

WorldHook:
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
    JSR WorldMain
    REP #$30
    PLD
    PLB
    PLY
    PLX
    PLA
    PLP
    RTL

WorldMain:
    SEP #$30
    LDA $95                 ; SELECT
    AND.b #$20
    BEQ .out
    LDA.l $7F0000|!INGAME   ; a game in progress (not the demo)
    BEQ .out
    LDA $A0                 ; screen fully lit
    CMP.b #$0F
    BNE .out
    LDA.l $00134F           ; Firebrand flying freely (not landing)
    BNE .out
    JSR SelectFree
    BCC .out
    JSR WorldList
.out:
    RTS

; one frame (m=8 x=8 on return)
WMFrame:
    SEP #$30
    LDA.b #$01
    JSL $80821E
    SEP #$30
    RTS

WMFadeOut:
-   JSR WMFrame
    LDA $A0
    AND.b #$0F
    BEQ +
    DEC A
    STA $A0
    BRA -
+   RTS


WGFont:                     ; letters for the game's palette 1 (SAVING)
    incbin "wmfont_p1.bin"
    incsrc "worldlist.asm"
