; RAM and constants for autosave.asm
!SRAM    = $700000
!DLEN    = 488              ; bytes covered by the checksum
!LASTRM  = $E848            ; room seen last frame ($FF = not in a stage)
!PWFLAG  = $E849            ; 1 = menu answered on this password screen
!SVKIND  = $E84A            ; 0 checkpoint, 1 main progress
!SVBASE  = $E84C            ; word: SRAM offset of the copy in use
!SVSEQ   = $E84E            ; word: sequence number
!SVSEQ2  = $E850            ; word
!SVSUM   = $E852            ; word: checksum accumulator
!EVIDX   = $E854            ; rotating index for the event-flag compare
!MSEL    = $E855            ; menu: selected line
!MCNT    = $E856            ; menu: number of lines
!MOPT    = $E857            ; menu: 3 bytes, what each line does
!LASTPG  = $E85A            ; 9 bytes: $1E50-$1E58 last frame
!CHI     = $E863            ; text attribute byte for PutChar
!SAVAE   = $E864            ; saved $AE on the menu
!BEST    = $E866            ; word: SRAM offset of the best copy
!EVSH    = $EA00            ; 128 bytes: copy of the event flags $7F:E000
!BG3BAK  = $7E6000          ; 1792 bytes: password screen BG3 backup

!MLINE   = $E865            ; menu: line being drawn
!TINIT   = $E868            ; 1 = title menu needs setting up
!TSEL    = $E869            ; title word: 0 START 1 CONTINUE 2 PASSWORD 3 OPTIONS
!TPICK   = $E86A            ; the word last chosen
!HASSV   = $E86B            ; 1 = a save exists
!PWMODE  = $E86C            ; password screen as: 1 CONTINUE, 2 PASSWORD, 3 NEW GAME
!MKIND   = $E86D            ; menu being shown (1 or 3)
!MROW0   = $E86E            ; menu: first option row
!AUTONEW = $E86F            ; $A5 = start a new game on the title
!SAVBUF  = $ED00            ; SAVING...: 9 tilemap words
!SAVT    = $ED20            ; SAVING...: frames left on screen
!SAVP    = $ED21            ; SAVING...: 1 show / 2 clear still to queue
!NEWLD   = $ED72            ; an area (re)loaded (mode 4)
!TACT    = $ED73            ; title words active (AnimHook)
!BSEEN   = $ED74            ; a boss bar was shown in this area
!INGAME  = $ED75            ; 1 = a game chosen on the title (not the demo)
!INTRO   = $ED76            ; 1 = new game, Somulo's head not beaten yet
!TWLAST  = $ED77            ; word whose metasprite is in !MSBUF ($FF = none)
!DIMPAL  = $ED78            ; 1 = our dim palette is in sprite palette 7
!MWF     = $ED7A            ; menu flames: half-frame counter
!MWI     = $ED7B            ;              step (0-23)
!JUSTLD  = $ED7C            ; 1 = just loaded from AUTOSAVE: skip the next save
!WSAVT   = $ED7D            ; SAVING on the world map: frames left (v7.5)
!WSFONT  = $ED7E            ; 1 = its letters are queued to VRAM

!FROMWM  = $ED80            ; v8.0: 1 = the next area is a stage's first (from the world map)
