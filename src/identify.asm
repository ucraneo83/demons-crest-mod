; generated: the pause screen's IDENTIFY box (4 rows x 9) for each item:
; the name, then what it does (the US release only showed the name)
pushpc
org $BD8024
    db "  FIRE    LIGHTS   TORCHES          "   ; FIRE
org $BD8048
    db " BUSTER   BREAKS    BRICK    WALLS  "   ; BUSTER
org $BD806C
    db " TORNADO   MAKES  PLATFORMS         "   ; TORNADO
org $BD8090
    db "  CLAW    CLIMBS    WALLS           "   ; CLAW
org $BD80B4
    db "  DEMON    FIRE    HIGHEST  DAMAGE  "   ; DEMON
org $BD80D8
    db " GROUND   SMASHES   STONE  NO FLIGHT"   ; GROUND
org $BD80FC
    db " AERIAL    FREE    FLIGHT           "   ; AERIAL
org $BD8120
    db "  TIDAL    SWIMS    UNDER    WATER  "   ; TIDAL
org $BD8144
    db "LEGENDARY  HALF    DAMAGE    TAKEN  "   ; LEGENDARY
org $BD8168
    db "ULTIMATE ALL FORMS  HALF    DAMAGE  "   ; ULTIMATE
org $BD818C
    db "  HOLD    FREEZES  ENEMIES NO BOSSES"   ; HOLD
org $BD81B0
    db "  DEATH  KILLS ALL   ON     SCREEN  "   ; DEATH
org $BD81D4
    db "  SHOCK    QUAKE  HITS FOESON GROUND"   ; SHOCK
org $BD81F8
    db "   IMP    SUMMONS  AN IMP   TO HELP "   ; IMP
org $BD821C
    db " SHADOW  HITS NEAR  WEAK    ENEMIES "   ; SHADOW
org $BD8240
    db "  HERB   RESTORES  5 LIFE           "   ; HERB
org $BD8264
    db " GINSENG RESTORES ALL LIFE          "   ; GINSENG
org $BD8288
    db " MERCURY  BACK TO   STAGE    START  "   ; MERCURY
org $BD82AC
    db " SULFUR   BACK TO WORLD MAP         "   ; SULFUR
org $BD82D0
    db " ELIXIR   REVIVES YOU WITH  5 LIFE  "   ; ELIXIR
org $BD82F4
    db "  CROWN  MORE G]P]  DROPS           "   ; CROWN
org $BD8318
    db "  SKULL  MORE LIFE  DROPS           "   ; SKULL
org $BD833C
    db "  ARMOR   HALVES   DAMAGE    TAKEN  "   ; ARMOR
org $BD8360
    db "  FANG    DOUBLES  DAMAGE    DEALT  "   ; FANG
org $BD8384
    db "  HAND    SHOOTS   FASTER           "   ; HAND
org $BD83A8
    db " VELLUM   HOLDS A   SPELL           "   ; VELLUM
org $BD83CC
    db "   URN    HOLDS A  POTION           "   ; URN
pullpc
