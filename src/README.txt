DEMON'S CREST - AREA MAP, ITEM TRACKER & AUTOSAVE  v8.4
=======================================================

VERSION HISTORY (patched-ROM CRC32; always patch the clean ROM)
  v8.4  77755386  Trio the Pago's LIFE UP under WORLD MAP, not FOREST
  v8.3  C0B77595  Every area change saves again, bosses or not (only the
                  first area after landing doesn't)
  v8.2  1D7FC800  Big areas with a boss at the far end (Boneyard...) save
                  on entry again; only boss arenas don't
  v8.1  E86EB9E3  Works in Snes9x 2005 / 2005 Plus (black screen after
                  the first screen before)
  v8.0  5A7381D6  Boss bars gone; RETRY and boss areas as in the original
                  (no save there); no save on the stage's first area;
                  START map as in the original; SELECT on the world
                  map: STILL TO FIND list; map screens the flying
                  gargoyle can reach shown again
  v7.9  7A961DFD  No disk icon beside SAVING... in stages
  v7.8  6FB04B4B  RETRY near the boss in areas where he waits at the far
                  end (Belth, Scula...), not at the area's start
  v7.7  31D0BE01  Small speed-ups (boss bar, Ovnunu's wobble, object loop)
  v7.6  75457D38  No "X n" count beside the boss bar
  v7.5  BA6F0E68  Boss bar no longer cuts the crest rings; Arma, Fliers,
                  Holothurion and Phalanx found; life shown in the
                  intro; SAVING on the world map; rock-only screens
                  hidden on the map
  v7.4  3CF9648B  No save right after loading the AUTOSAVE; NEW GAME's
                  YES goes straight into the game
  v7.3  69F93CCD  CONTINUE and the NEW GAME warning on the OPTIONS
                  screen's moving flames
  v7.2  D195D0CF  World map: names on the game's own map (START) after
                  its Roman numerals; SELECT no longer opens a map there
  v7.1  DB568C73  Title, CAPCOM screen and intro story like the original
                  again (no grey, no lag, menu only after START)
  v7.0  99531541  Bar = hits of the starting fireball, up to 20 bulbs,
                  layered colours above 20; saves only on area changes
                  and the world map; none until Somulo's head is beaten
  v6.5  FFE33A54  Boss bar from the first game on (intro, stage 1);
                  Somulo's 2nd form; one bulb per hit for small bosses;
                  the attract demo no longer overwrites the AUTOSAVE
  v6.4  D4B29C43  Boss bar for the Hippogriff/Arma anywhere; no save on
                  a boss's death (saved on leaving the area)
  v6.3  6ED9D770  NEW GAME warning: overwrite AUTOSAVE? CONTINUE YES/NO
  v6.2  826334A0  Speed-ups: sprite sort, sprite building, Ovnunu
  v6.1  E68A2BC3  No one-frame flicker when choosing on the title
  v6.0  19AEA81D  Boss bar ignores pots and Ovnunu's pods
  v5.9  C3E71128  Shops: description under the cursor; accurate texts
  v5.8  B147B1CA  Item descriptions in the pause screen (IDENTIFY)
  v5.7  23D49423  World map hides stages you can't land on yet
  v5.6  A2AA0DE5  RETRY returns to the transition before the boss
  v5.5  3436FCB8  Boss bar labelled; shows whatever you last hit
  v5.4  1298F272  Boss bar follows the part with the most life
  v5.3  ED6D2514  Boss bar drawn as purple life bulbs
  v5.2  A710AC2B  Boss health bar under Firebrand's life
  v5.1  E0A250B6  World map: SELECT shows the whole world, labelled
  v5.0  94B9BA3A  One AUTOSAVE slot, SAVING... icon, cleaner CONTINUE,
                  map only while you have control
  v4.5  5E0F4762  Fixed scrambled wall/water tiles after closing the map
  v4.4  6907FA0B  CONTINUE shown dimmed while there is no save
  v4.3  9347EE2E  Bosses/enemies no longer turn invincible (all of the
                  game's copy-protection checks disabled)
  v4.2  1B75CE68  Title menu START/CONTINUE/PASSWORD/OPTIONS; asks before
                  a new game erases your save
  v4.1  93195E6B  Pause screen works with save memory; money saved;
                  tested in bsnes
  v4.0  0484DB19  Autosave: CHECKPOINT and MAIN PROGRESS slots
  v3.4  540E1600  Grey skulls for every boss
  v3.3  BA1BE8D2  HUD restored exactly after closing the map
  v3.2  EB886CB7  Missing screens hidden; one-way exits not labelled
  v3.1  EE693C2D  Area name shown once when it matches the stage
  v3.0  2EAA39AD  Map of the current area with labelled exits
  v2.1  3D44553C  Header moved below overscan; Colosseum layout fixed
  v2.0  A9AD61BE  Pause-screen map of the whole stage (SELECT)
  v1.2  A69579ED  All 40 items marked; boss skull and shop markers
  v1.1  2E78D0A0  Item markers; LIFE out of 16
  v1.0  CE9EC9EF  First release: always-on minimap and progress counts
  (v1.x were released as Demons_Crest_Minimap_v1.x)

CHANGES IN v8.4
  * The LIFE UP from Trio the Pago (the bonus game on the world map)
    was filed under the FOREST stage - an arbitrary choice from v1.2,
    when the item list only existed on the stage maps and every item
    needed a stage. It isn't in any stage, so now:
      - STILL TO FIND on the world map lists it in its own group at
        the end, WORLD MAP;
      - the Forest's stage map no longer lists it (the Forest reads
        ALL ITEMS FOUND IN THIS STAGE once its own items are taken).
    The LIFE x/16 count still includes it.

CHANGES IN v8.3
  * Autosave: no boss exceptions at all any more. "No save before a
    boss" meant the RETRY: that is the original game's since v8.0
    (it restarts the area from its start). So the save happens:
      - on every change of area in a stage, boss areas and boss
        transitions included, except the first area you land on from
        the world map (the save is from the first transition on);
      - when you reach the world map (from a stage or a shop).
    (v8.0 and v8.2 skipped the save in boss areas; that's gone.)

CHANGES IN v8.2
  * Autosave and bosses: v8.0 skipped the save on entering ANY area
    with a boss, so the Boneyard (Belth waits at its far end) didn't
    save. Now only the save right before a boss is skipped:
      - the slow transitions into a boss (boss prelude or lair music:
        Ovnunu's lair, the Hidden Tower's Hippogriff),
      - a boss's own arena, an area at most 2 screens wide: the
        Colosseum arena, Arma's room (Ice Palace 3), the Tower Summit
        before Phalanx and Phalanx's lair.
    Every other area saves on entry again, boss or not: Outside 1 and
    3, Boneyard, Tidal Cavern 2, Forest 3, the Hidden Towers, Upper
    Atlantis, Submerged 2, Ice Palace 2, Mountain Peak, Tower Part 1,
    Tower Part 5 and the Tower Summit over the lava.
    Still no save on a stage's first area when landing from the world
    map (v8.0).
  * Speed in Snes9x 2005 Plus (frame rate 30-40 in Outside 2 and the
    Reservoir): measured with the same core - the patch costs the
    emulator the same time per frame as the original ROM (Outside 2
    0.46 vs 0.47 ms, Reservoir 0.70 vs 0.71 ms on a PC), and the game
    itself hardly slows down there (1.5% and 2.2% of frames late, less
    than the original's 1.5% and 3.5%). The drop comes from the device
    running the emulator, and the original ROM drops the same way.

CHANGES IN v8.1
  * Snes9x 2005 and Snes9x 2005 Plus (RetroArch cores): the game now
    starts. Before, only the first screen showed, then a black screen
    with sound where the Capcom logo should be.
    Why: those cores recognise Demon's Crest by the name inside the ROM
    ("demon's crest") and give it a special memory layout that
    imitates Capcom's copy protection. In that layout the upper 2 MB
    of the ROM, where all of the patch's code lives, is never seen:
    the game jumped into the wrong code.
    Fix: the name inside the ROM is now "DEMON'S CREST" (capitals), so
    those cores use the normal layout, as every other emulator does.
    The patch already switches off the copy-protection check, so the
    special layout isn't needed. Nothing else changed: same game, same
    saves (your .srm keeps working).
  * Tested in Snes9x 2005 Plus: title, new game, CONTINUE from a save,
    autosave on area changes, the area map (HUD put back exactly) and
    STILL TO FIND on the world map. Still the same in current Snes9x.

CHANGES IN v8.0
  * Boss health bar: removed for every boss. The HUD is the original's
    again (also in the Colosseum intro, where the game hides it).
  * RETRY: as in the original - it restarts the area you died in from
    its start. Both RETRY checkpoints are gone (v5.6: the transition
    before a boss; v7.8: the spot near a boss).
  * Autosave:
      - no save when you enter an area with a boss: the slow transition
        into a boss (boss prelude or lair music) and every area where a
        boss is fought (Outside 1 and 3, Ovnunu's lair, Boneyard, Tidal
        Cavern 2, Forest 3, the Towers' Hippogriff/Arma/Flier areas,
        Upper Atlantis, Submerged 2, Ice Palace 2, Arma room, Mountain
        Peak, Phalanx's tower and lair...);
      - no save on the first area of a stage when you land on it from
        the world map (the world map's save already holds that
        progress). The next area you go into saves, as before.
    The world map still saves on arrival (shops too), and SAVING... in
    the stages has no disk (v7.9).
  * World map, START: the game's own map exactly as in the original
    (v7.2's names after the Roman numerals are gone).
  * World map, SELECT (while flying freely): STILL TO FIND, the items
    you don't have yet, stage by stage: a gold line with the stage's
    name, then each item with its mark (red diamond: lying in the
    area; skull: a boss's reward; small diamond: one of Pago's games)
    and the area it's in. "n LEFT" on the top line. UP/DOWN scroll
    (arrows show when there's more above or below); SELECT, START or
    B goes back to the map. With everything found it says ALL ITEMS
    FOUND.
  * Area map: screens hidden since v3.2 because the level has no
    screen there, but where Firebrand can still be - open air joined
    to the rest of the area, e.g. flying as the Aerial Gargoyle - are
    shown again: the sky over the left part of Outside 2, the left
    column of Outside 3's shaft, the sky of Mountains and Mountain
    Peak, the left part of Ice Palace 2 and one screen of the Tower
    Summit. Checked with the collision map of every area: what stays
    hidden is solid rock (v7.5: under Outside 3's clifftop, Forest 3,
    Tower Part 3, Chamber), Mountain Peak's underground row, and the
    closed-off right half of Hidden Tower 3.

CHANGES IN v7.9
  * SAVING... in a stage (lower right corner, when you enter an area)
    no longer has the disk icon in front of it: just the text, in the
    same place.

CHANGES IN v7.8
  * RETRY near the boss: v5.6 only covered bosses behind the slow
    transition with the boss prelude music. Bosses that wait at the
    far end of a big area with no such transition (Belth at the end
    of the Boneyard, Scula, ...) sent you back to the area's start.
    Now, in an area with a boss, the patch keeps the last spot where
    Firebrand stood on solid ground near the boss (in the boss's
    column of screens or the one next to it) until the boss's bar
    comes up; if you die in that fight, RETRY puts you there, with
    the camera, the enemies and the boss loaded by the game itself
    from that spot, as it does for an area's entrance.
    Dying earlier in the area still RETRYs from its start, and a new
    area forgets the spot. Nothing is written to the save: it only
    lasts until you leave the area.
  * Belth's bar after a RETRY: checked, and unchanged. Both in the
    first fight and after a RETRY he starts at full life: 32 hits of
    the starting fireball (12 green bulbs over 20 purple). The bar
    shows the hits he has left, so it is shorter only once he has
    taken damage.

CHANGES IN v7.7
  * Speed, without changing anything on screen (checked by comparing all
    of the game's memory at the end of each frame with v7.6, from the
    same 192 situations in 8 areas: identical):
      - the boss bar's own work: hits left are now worked out with an
        8-step division instead of subtracting once per hit (up to 127
        times, twice a frame). The bar now costs about half as much in
        Ovnunu's lair and less than half in Holothurion's arena;
      - Ovnunu's wobbling background table: built run by run (the lines
        between two steps of the ramp only add, then the run is written
        with an unrolled block of stores);
      - the object loop: the 48-bit "this object" mask is set from a
        table for each object that runs instead of being shifted three
        bytes at a time for all 40 slots;
      - sprite pieces: a cheaper on-screen test for their height.
    Measured CPU work per game frame: -1% in Ovnunu's lair, -3% in
    Holothurion's arena. Those two arenas still run at about half speed
    at times: they need far more than a frame's work, and what is left
    is mostly the game's own enemy code (see the SA-1 fork).

CHANGES IN v7.6
  * Boss bar: the "X n" count of full bars left (beside the bulbs of
    bosses with more than 20 hits) is gone. The layers still show by
    colour: the current bar's colour over the next one's, and the
    last 20 hits in purple.

CHANGES IN v7.5
  * Boss bar and the crest rings: the bar used HUD columns 3-22, and
    the bottoms of the first crest rings (top right) are in columns
    18-22 of the same rows, so every boss with a bar erased them. The
    bar now stays in columns 3-17; "X n" (layered bars) moved next to
    the second row of bulbs.
  * Boss bar for Arma: the game's object types are a full byte, and
    Arma is $A5 - a different object from $25, which is a door. The
    patch had read the spawn lists without that top bit since v5.2,
    so Arma (cliff, towers and his room), both Fliers, Holothurion's
    parts, Phalanx's first two forms and the boss in Phalanx's lair
    were never recognised. All of them now get their bar.
  * New game: the original hides Firebrand's life in the Colosseum
    intro (room $00), while the patch's Somulo bar did show - so only
    the bar and the name appeared. Firebrand's life is now drawn there
    too, in a real game (the attract demo stays as it was).
  * NEW GAME's YES also clears the two flags the title's own START
    clears ($0EB8, $0EE8: the second one hides the HUD).
  * World map: the autosave already happened every time you reach it,
    shops included (EXIT in a shop goes straight to the world map),
    but silently. SAVING now shows in the lower right corner for two
    seconds once the map is on screen, in the world-map names' colours.
  * Map: screens that are solid rock in the level (no open space at
    all in the game's collision map) are hidden like the screens that
    don't exist. Checked in every area: OUTSIDE 3 (the two columns
    under the clifftop; only the top row, where Arma is, is open),
    FOREST 3 (the bottom right screen), TOWER PART 3 (one screen
    under the floor) and CHAMBER (the bottom left screen).

CHANGES IN v7.4
  * CONTINUE no longer saves again as soon as you're back in the game:
    the area (or world map) it puts you in is what the save already
    holds. The next area or world map saves as usual.
  * NEW GAME warning: YES (NEW GAME) now fades out and goes straight
    into the new game (the Colosseum), instead of showing the title
    menu for a moment first.

CHANGES IN v7.3
  * CONTINUE and the NEW GAME warning now use the OPTIONS screen's
    background - the blue flames with the logo's silhouette, moving
    the same way - instead of the password screen's still one.
    PASSWORD keeps its own screen, as in the original.

CHANGES IN v7.2
  * World map: START (the game's own map, with stages I-VI) now shows
    the names too - after each Roman numeral (I COLOSSEUM, II TOWN,
    III FOREST, IV TOWERS, V ATLANTIS, VI MOUNTAINS), under PHALANX
    TOWER's mark, and next to the small marks of the SPELL SHOP, the
    POTION SHOP and the three PAGO games. Stages you can't land on yet
    stay hidden. The names use the colours of the game's numerals.
  * SELECT no longer opens a second world map: START does it all.

CHANGES IN v7.1
  Fixes to the CAPCOM screen, the title and the intro story (most of
  these go back to v5.x):
  * Grey story screens, darker title logo, odd CAPCOM fade: the map's
    grey "dim" colour was switched on by whatever the console's memory
    held at power-on. It now only turns on with the map open.
  * Title running choppy (up to half the frames lost): the menu
    rebuilt its sprites every frame. It now does it only when the
    selection changes - the title runs at full speed, like the
    original.
  * The menu showed up over the flames, before the logo, and the
    CAPCOM logo could end up on top of it; input didn't behave. Now it
    works like the original: no words during the animation, START
    skips to the full logo and brings up START / CONTINUE / PASSWORD /
    OPTIONS (they replace CAPCOM); left alone, the story plays.
  * The stray one-frame menu during the flames is gone (the title
    words' switch also started from power-on garbage).
  * CONTINUE dimmed (no save): its grey palette is put back when the
    title ends, so the story screens keep their colours.
  * Checked against the original: 8000 frames from power-on with no
    input (CAPCOM, title, story, demo) look the same.

CHANGES IN v7.0
  * Boss bar counts hits: one bulb is one shot of the starting
    fireball, using the game's own damage table for each boss and the
    life at which it dies. Somulo now shows 6 (his code kills him at 1
    life, so 7 life = 6 hits), his head 3, Grewon 16 (64 life, the
    fireball takes 4).
  * Up to 20 bulbs in two rows of 10, like Firebrand's life. More than
    20 hits: layered bars (Final Fight style) - the current bar's
    colour (green, blue, gold, ...) over the next one's, "X n" after
    the name for the full bars left; the last 20 are purple.
  * Autosave only on area changes (each part of a stage) and on the
    world map. No more saves on items or events.
  * A new game saves nothing until Somulo's head is beaten (the
    Colosseum and the area after it).

CHANGES IN v6.5
  * Boss bar in a game started with NEW GAME: until now it was only
    shown once the game had reached the world map (or after CONTINUE),
    so Somulo, the Hippogriff and Arma in the intro and stage 1 had no
    bar on a first play. The bar used a game variable to tell the
    attract demo apart, and that variable is only set later; the patch
    now marks the game itself when you choose START, CONTINUE or
    PASSWORD on the title.
  * Fixed: left on the title long enough, the attract demo (the
    Somulo fight) wrote the AUTOSAVE, replacing your save. The demo no
    longer saves, marks the map or shows the bar.
  * Somulo's second form (the head that comes out of the wall after
    the Colosseum) has its bar, with Somulo's name.
  * Bosses with up to 10 life: one bulb per point, only that many
    bulbs drawn (Somulo 7, his second form 4), so each hit takes one
    bulb. Before, 10 bulbs were scaled to 7 life and hits took one or
    two bulbs unevenly.
  * Bosses that chase you across their area (Somulo in the Colosseum)
    get their bar as soon as they're on screen, not only in the
    boss's own screen.

CHANGES IN v6.4
  * Boss bar: the Hippogriff and Arma get their bar wherever they're
    fought, as soon as they're on screen. Before, the bar only latched
    on while Firebrand was in the exact map screen where the game
    spawns them, and some of their fights happen elsewhere (e.g. the
    Hippogriff on the cliffs, Arma coming down from above).
  * Autosave: no extra save when a boss dies or drops its crest. In an
    area where a boss's bar has been shown, item/event changes wait for
    the save made on leaving the area (the next area or the world map).
    Entering the boss's area still saves, as before.

CHANGES IN v6.3
  * START (new game) with a save present now shows a clear warning:
    WARNING! STARTING A NEW GAME WILL OVERWRITE YOUR AUTOSAVE.
    CONTINUE? with NO (MAIN MENU), the default, and YES (NEW GAME).
    NO or B goes back to the title menu and keeps the save.

CHANGES IN v6.2
  * Less slowdown. Three of the game's busiest routines rewritten to do
    exactly the same work in less CPU time (checked frame by frame:
    the sprites on screen are identical to the original's):
      - the sprite priority sort, every frame (an exchange sort that
        always did n*(n-1)/2 compares, now an insertion sort);
      - building the OAM from each object's sprite pieces (no per-piece
        flip test or high-table counting);
      - the wobble of Ovnunu's lair background (a 50-line table every
        frame; built run by run since v7.7).
    Measured with the same play in the heaviest rooms: CPU work per
    game frame -6% in Ovnunu's lair, -8% in Holothurion's arena. Most
    of the game already ran at full speed; those two arenas still drop
    to half speed at times, because they need more than a frame's work.

CHANGES IN v6.1
  * Title screen: choosing a word (START, CONTINUE, PASSWORD, OPTIONS)
    no longer flashes the game's original one-row menu for a frame. The
    game re-animates its word sprites on confirm; they now keep ours.

CHANGES IN v6.0
  * Breaking a pot (or one of the pods on Ovnunu's body) during a boss
    fight no longer brings up a bar: they hold items, they are not
    enemies. Ovnunu's bar is now only Ovnunu itself.

CHANGES IN v5.9
  * Shops ("The Wise Man", "The Black Lotus"): moving the cursor down
    the list shows a one-line description of that item under the list,
    e.g. SHADOW - HURTS FOES NEARBY, MERCURY - TO STAGE START, ELIXIR -
    REVIVES AT 5 LIFE.
  * The longer description you get after choosing an item now says
    what the item really does: SHADOW (a dark barrier that hurts weak
    foes close by), HOLD (freezes nearby enemies; bosses are immune),
    DEATH (also works on some bosses), MERCURY (back to the stage's
    start - it said "escape from an enemy"), SULFUR (back to the world
    map), HERB (5 points of life), ELIXIR (revives you once with 5
    life). IMP, SHOCK and GINSENG were already right.

CHANGES IN v5.8
  * Pause screen: the IDENTIFY box now says what the selected item
    does, under its name (the Japanese release had descriptions there;
    the US release only showed the name). E.g. BUSTER - BREAKS BRICK
    WALLS, HOLD - FREEZES ENEMIES NO BOSSES, HERB - RESTORES 5 LIFE,
    FANG - DOUBLES DAMAGE DEALT, VELLUM - HOLDS A SPELL.

CHANGES IN v5.7
  * World map (SELECT): stages the game doesn't let you land on yet
    (ATLANTIS, MOUNTAINS and PHALANX TOWER early on) are not labelled
    until they open. It uses the game's own landing rule. Shops and
    Pago's games are always open, so they are always shown.

CHANGES IN v5.6
  * RETRY before the boss: the slow transition into a boss (the one
    with the boss prelude music) takes you into the boss's version of
    the area. If you die there, RETRY now starts you again at that
    transition - the entrance you came in by - with the game's own
    fade-in, instead of the area's first entrance. The same applies to
    any area with a boss, and to a warp inside the same area. The
    AUTOSAVE is also made at that transition, so CONTINUE puts you
    there too.

CHANGES IN v5.5
  * The boss bar has a name under it (SOMULO, HIPPOGRIFF, ARMA, OVNUNU,
    BELTH, SCULA, FLAME LORD, FLIER, CRAWLER, HOLOTHURION, GREWON,
    GOLD HIPPOGRIFF, PHALANX; BOSS in Phalanx's lair).
  * Like Final Fight: hit something else during a boss fight - a part
    of the boss or an enemy around it - and the bar shows that one's
    own life for 3 seconds (named after the boss for its parts, ENEMY
    otherwise), then goes back to the boss. Hits are taken from the
    game's own enemy-damage routine.

CHANGES IN v5.4
  * Bosses made of several parts: the bulbs always follow the part with
    the most life. If a bigger part shows up after a smaller one (e.g.
    the main body after an eye or a limb), the bar switches to it.

CHANGES IN v5.3
  * The boss bar now looks like Firebrand's life: 10 bulbs (the HUD's
    own full and empty bulbs) in purple instead of red, lined up under
    his. Each bulb is a tenth of the boss's life, rounded up, so the
    last bulb goes out only when the boss is beaten.

CHANGES IN v5.2
  * Boss health bar: during a boss fight a skull and a red bar appear
    under Firebrand's life, full when the boss shows up and empty when
    it is beaten; it goes away a second after the boss is gone.

CHANGES IN v5.1
  * World map: press SELECT while flying to see the whole world from
    above, with every stage, shop and Pago's bonus games labelled and
    Firebrand's position blinking. SELECT, START or B returns.
  * Our screen-reading DMA now uses channel 0 (it used channel 7, which
    the game can use for HDMA effects).

CHANGES IN v5.0
  * One save, AUTOSAVE, instead of CHECKPOINT + MAIN PROGRESS. It is
    written on every area change, item, boss and on the world map, and
    CONTINUE shows where it was made (area name or WORLD MAP).
  * A disk icon and SAVING... appear in the lower right while saving.
  * CONTINUE no longer shows the password screen for a moment before
    the menu, and no longer flickers: the menu fades in on its own and
    fades out before the game loads.
  * SELECT opens the map only when the game would allow its own pause
    (not during cutscenes, doors, boss intros, dying, etc.).

CHANGES IN v4.5
  * Fixed: after closing the map, some background tiles (walls, water,
    other animated scenery) could come back scrambled, e.g. the cave at
    the end of Outside 2. The map screen was built in WRAM $7F:D800,
    which is where the game keeps the source of its animated background
    tiles ($7F:D000-$7F:DFFF). The map now uses $7F:E100-$7F:E7FF, which
    the game never touches. This bug has been there since the map was
    added (v2.0); it is not emulator-specific.
  * If you use a save state made with an older version where the tiles
    were already scrambled, leave the room once to reload them.

CHANGES IN v4.4
  * CONTINUE is drawn in a dimmed colour while there is no save, so
    it reads as unavailable on a first run.

CHANGES IN v4.3
  * Fixed: bosses (and enemies) could stop taking damage. The game has
    four copy-protection checks, not one:
      $80:875A  save RAM present  -> pause screen off   (fixed in v4.1)
      $80:E561  save RAM present  -> enemies take no damage
      $82:9B33  ROM mirror differs -> pause screen off
      $BE:E356  ROM mirror differs -> enemies take no damage
    The last two compare the header at $80:FFC0 with its mirror at
    $40:FFC0, which the 4 MB expansion changed (so they could fire in
    any version since v1.0). All four are now skipped, and the mirror
    copy of the header is restored too.

CHANGES IN v4.2
  * Title menu: START / CONTINUE / PASSWORD / OPTIONS, in the title's
    own lettering (W and D drawn to match).
  * CONTINUE menu: CHECKPOINT / MAIN PROGRESS / BACK.
  * START asks before erasing an existing save.

CHANGES IN v4.1
  * Fixed: with save memory present, the game's own anti-copier check
    turned off the pause/item screen (START). The check is now skipped.
  * Money (G.P.) is saved too.
  * Tested in bsnes as well (fast and accurate PPU).

CHANGES IN v4.0
  * Autosave with CHECKPOINT and MAIN PROGRESS slots and a CONTINUE
    menu (see AUTOSAVE above). Passwords still work.

CHANGES IN v3.4
  * Every boss is marked: grey skull for bosses with nothing left to
    win, red skull while a boss still holds an item. Bosses without an
    item: Somulo (Colosseum), Hippogriff (Hidden Tower 1), Golden
    Hippogriff (Tower Part 1), Flier (Ice Palace 2), Grewon (Tower
    Part 5), Phalanx's first forms (Summit) and the lava fight (Roof).
    The game doesn't record beating those, so their skull stays grey.

CHANGES IN v3.3
  * Fixed: after closing the map, the HUD (health and item slots) came
    back shifted one tile to the right until the game redrew it. The
    HUD now comes back exactly as it was (checked in all 46 areas).

CHANGES IN v3.2
  * Screens that don't exist in the level are no longer drawn as empty
    boxes (Outside 2, Outside 3, Hidden Tower 3, Mountains, Mountain
    Peak, Ice Palace 2, Roof).
  * One-way passages: the area you came from is no longer shown as an
    exit when you can't go back there.
  * The dimming behind the map holds steady in rooms whose lighting
    flickers (e.g. Catacombs 2).

CHANGES IN v3.1
  * The name is shown only once when the area and the stage share it
    (e.g. COLOSSEUM, TOWN).

CHANGES IN v3.0
  * The map now shows only the area you're in, bigger and with no
    scrolling, and each exit says where it goes, instead of the whole
    stage pieced together.
  * Rooms with sky gradients or flickering torches (Towers, Forest,
    Atlantis, Catacombs...) now dim properly behind the map.
  * Some area names shortened or made unique so labels fit:
    ARENA (Somulo's arena), ICE PASSAGE, ARMA ROOM, SUMMIT, ROOF;
    long names are abbreviated in labels (TWR, CAV, PAL, ATL, SUBM).

CHANGES IN v2.1
  * Header moved down: emulators and TVs crop the top of the picture
    (overscan), which cut the stage/area names in half.
  * Layout follows exits first. "Continue" links that skip a room
    (e.g. the Colosseum's shortcut to Outside 1 after Somulo) no longer
    push rooms out of place, so the Colosseum, Somulo's arena and
    Outside 1 now sit left to right as you travel.

CHANGES IN v2.0
  * The always-on minimap under the HUD is gone; the map is now a
    pause screen that covers the whole stage.
  * Items are listed by name with the area name instead of area
    numbers.
  * No cost during normal play (the map only works while it's open).

CHANGES IN v1.2
  * Every collectible is marked (was 28 of 40).
  * Skull icon for boss-held items; small diamond + SHOP for the
    bonus-game life-up (Trio the Pago).

CHANGES IN v1.1
  * Item markers and the "ITEMS IN" stage hint.
  * LIFE now counts out of 16: each life-up adds 1 max HP (4 -> 20).
    v1.0 wrongly showed x/8.
  * Area numbers follow the real room connections, so the Colosseum
    and the dragon arena count as stage 1.

v1.0 (first release)
  * Always-on minimap of the current area in the top band of the
    screen during stages (visited / unvisited / current screen).
  * Progress counts: LIFE, CREST, SPELL, POTION, TALISMAN.
  * SELECT cycled map -> map + progress -> off.
  * ROM expanded to 4 MB to hold the new code.

=======================================================
HOW IT WORKS (current version)
=======================================================

AUTOSAVE (v5.0: one slot)
  The game saves by itself (battery save; your emulator keeps it in a
  .srm file next to the ROM). There is one save, AUTOSAVE, updated:
    * every time you go into another area of a stage (boss areas
      too), except the stage's first area when you land on it from
      the world map (since v8.0),
    * when you reach the world map.
  Nothing else saves (since v7.0): items, crests and beaten bosses go
  into the save at the next area or the world map. Loading the save
  with CONTINUE doesn't save again on arrival (since v7.4).
  A new game saves nothing in the Colosseum and the area after it
  until Somulo's head is beaten: the first save is the next area.
  While it saves in a stage, SAVING... shows in the
  lower right corner for about a second and a half; on the world map,
  SAVING shows there for two seconds (since v7.5).
  Title screen: as in the original, press START (during the flames or
  once the logo is up) to bring up START, CONTINUE, PASSWORD and
  OPTIONS (left/right or up/down to choose).
    CONTINUE  (on the OPTIONS screen's moving flames, since v7.3)
              shows AUTOSAVE with where it was made (the area's name,
              or WORLD MAP); BACK (or B) returns to the title. With no
              save it is shown dimmed and the cursor skips it.
    PASSWORD  the original password screen, unchanged.
    START     with a save present, warns first that a new game will
              overwrite your AUTOSAVE and asks CONTINUE?: NO (MAIN
              MENU), selected by default, or B returns to the title
              with the save untouched; YES (NEW GAME) erases the save
              and goes straight into a new game.
  When you die, RETRY works as in the original: it restarts the area
  you're in from its start (since v8.0).
  Things to know:
    * A save made with v4.x still loads: its CHECKPOINT is used, or
      its MAIN PROGRESS when there is no checkpoint.
    * The save is stored twice with a checksum, so a save interrupted
      by switching off falls back to the previous one.
    * Saved: items, life, equipped items, money (G.P.), the game's
      event flags (e.g. bosses beaten) and the map's visited screens.

WORLD MAP
  START shows the game's own map, as in the original (since v8.0).
  SELECT, while Firebrand flies freely, opens STILL TO FIND (v8.0):
  every item you don't have yet, grouped by stage (gold line; Pago's
  LIFE UP last, under WORLD MAP), each with its mark and the area
  it's in:
      (diamond)  HAND TALISMAN          RESERVOIR
      (skull)    BUSTER              OVUNUNU LAIR   <- a boss's reward
      (small)    LIFE UP            TRIO THE PAGO   <- Pago's game
  The top line counts them ("12 LEFT"). UP/DOWN scroll; arrows on the
  right show there is more above or below. SELECT, START or B goes
  back to the world map. The map, the list and the autosave only run
  in a game you chose on the title, never in the attract demo.

HOW THE MAP WORKS
  During a stage, press SELECT (whenever the game would let you pause
  with START, i.e. while you control Firebrand). The game pauses, the playfield dims and
  a map of the area you're in appears (in the spirit of Symphony of the
  Night's map). SELECT, START or B returns to the game.

  Top line:  area you're in (left) and stage name (right). When the
             area has the same name as the stage, it's shown once.

  The map:   the screens of this area, with every way out labelled.
    Only the screens that really exist are drawn, so an area keeps
    its true shape (Outside 2 is a long ground floor with a short
    upper ledge at the far right, not two full rows). Screens that are
    solid rock are left out too (since v7.5; e.g. under Outside 3's
    clifftop). Screens with no level in them but open air you can
    reach (flying high over Outside 2, say) are shown (since v8.0).
      outlined box = a screen you haven't visited
      blue box     = a screen you've visited
      bright box   = where you are
      red diamond  = an item is still on that screen
      red skull    = a boss on that screen holds an item you don't
                     have yet
      grey skull   = a boss fight on that screen (its item is already
                     yours, or it gives no item)
      > < ^ v      = exit through the edge of the screen
      small door   = door or passage inside the screen
    Next to each exit is the name of the area it leads to (WORLD MAP
    for the way out of the stage). Only ways you can actually take are
    shown: the passage you came in through isn't labelled when the game
    doesn't let you go back that way (e.g. Outside 2 back to Outside 1).
    Boss rooms with no way onward show no exits. Several exits on the same side that
    go to the same place share one label.
    Visited screens are remembered until you power off.

  STILL TO FIND: every item of this stage you don't have yet, by name,
    with the area it's in, e.g.
      (skull)    BUSTER          OVUNUNU LAIR
      (diamond)  HAND TALISMAN   RESERVOIR
    When the stage is done it says ALL ITEMS FOUND IN THIS STAGE.
    (Trio the Pago's LIFE UP is on the world map, not in a stage: it's
    in the world map's STILL TO FIND, since v8.4.)

  Bottom: totals - LIFE x/16, CREST x/10, SPELL x/5, POTION x/5,
    TALISMAN x/5 (same categories as the item screen).

  If you've remapped an action onto SELECT in OPTIONS, SELECT is left
  to the game and the map won't open.

ABOUT THE NAMES AND LAYOUT
  * Area names follow TheNintenGenius's GameFAQs walkthrough (Outside 1-3,
    Reservoir, Catacombs, Boneyard, Forest, Tidal Cavern, Hidden Tower,
    Atlantis, Submerged, Ice Palace, Phalanx's Tower...). A few rooms
    the guide doesn't name got descriptive names of mine: STATUE ROOM,
    FOREST CAVE, FROZEN ROOM, MOUNTAIN PEAK, SUMMIT, ROOF, ARENA,
    ICE PASSAGE, ARMA ROOM, CHAMBER.
  * Item names: LIFE UP, VELLUM (spell), URN (potion), the five
    talismans (CROWN, SKULL, ARMOR, FANG, HAND), the fire powers
    (BUSTER, TORNADO, CLAW, DEMON FIRE) and the crests (EARTH, AIR,
    WATER, TIME, HEAVEN).
  * Exits and their destinations come from the game's own exit, door
    and "continue" data, so every label is where that exit really is.
  * Stage names are the ones I used for the 8 overworld locations:
    COLOSSEUM, TOWN, FOREST, TOWERS, ATLANTIS, MOUNTAINS,
    PHALANX TOWER, PHALANX.

HOW TO APPLY
  Your own ROM of Demon's Crest (USA), headerless, 2,097,152 bytes,
  CRC32 E8236AD2. Apply with Floating IPS (Flips), beat, or ROM Patcher JS:
    Demons_Crest_Map_v8.4.bps   <- recommended (checks your ROM)
    Demons_Crest_Map_v8.4.ips
  Patch the clean ROM, not an older patched one. Result: 4 MB,
  CRC32 77755386. Passwords work as before. Works in current Snes9x,
  Snes9x 2005 / 2005 Plus.

NOTES
  * Autosave tested in the Snes9x core: saving on area changes, item
    pickups and the world map; loading CHECKPOINT in all 46 areas after
    a power cycle; MAIN PROGRESS; PASSWORD; a damaged save falling back
    to the older copy; the title attract demo leaving saves alone.
  * Also tested in bsnes (v115 libretro core), with both the fast PPU
    (default) and the accurate PPU: map open/close with the HUD restored
    exactly, autosave writes, CONTINUE after a power cycle with
    CHECKPOINT loading in every area tested (43 of 46; the other 3
    couldn't be reached the way the test enters areas, and were checked
    in Snes9x), MAIN PROGRESS, PASSWORD, and the pause screen after
    loading.
    The ROM header now declares 2 KB of battery SRAM: emulators and
    flash carts (FXPak, EverDrive) handle it; a reproduction cart needs
    a board with SRAM.
  * Tested in the Snes9x core: the map opened and closed in every one of
    the game's 46 areas, HUD and colours restored, new game, all-items
    save.
    Not yet tested on real hardware or a flash cart.
  * Opening the map reads the HUD out of video memory with the screen
    briefly blanked, so there may be a one-frame flicker on open. The
    read includes the PPU's one-word read delay; if the HUD ever comes
    back shifted on your emulator or console, please tell me which.
  * The Crest of Heaven marker (Phalanx) couldn't be tested clearing,
    because no password I found includes that crest.

SOURCE
  dcmap4.asm, autosave.asm, autosave_defs.asm, title_data.asm, data_v2.asm,
  worldmap.asm, worldlist.asm, identify.asm,
  shoptext.asm, shophover.asm, speed.asm, tiles.bin, wlfont.bin,
  wmfont_p1.bin, dimpal.bin, savechr.bin. Assemble with Asar onto the clean
  ROM:  asar --fix-checksum=on dcmap4.asm rom.sfc

Technical notes
  Hooks  : $80:875A, $80:E561, $82:9B3B, $BE:E35E (copy protection off;
           header mirrored at $C0:FFC0)
           $80:B903 (stage main loop, was JSL $BC904B)
           $80:829B (game mode change: world map -> MAIN PROGRESS)
           $84:C074 (password screen: CONTINUE menu / NEW GAME prompt)
           $80:AA29 (title menu: 4 words, drawn by redirecting the
                    game's word sprites to our metasprite; a dimmed
                    copy of the menu palette goes into the unused
                    sprite palette 7 for CONTINUE when there's no save)
  Saves  : SRAM $70:0000, 4 x 512 bytes (checkpoint copies 0/1, main
           copies 0/1): "DCSV", sequence, room/previous room/entrance,
           $1E50-$1E58, money $1063, $1E30-$1E3F, $7F:E000-E07F, visited screens,
           16-bit checksum + complement
  Loading: replays the game's own password-accepted path, then mode 4
           (into the saved room/entrance) or mode $10 (world map)
           $80:84E3 (NMI fixed-colour upload; holds the dim colour
           while the map is open)
  Code   : $C0:8000 (ROM expanded to 4 MB, header $FFD7 = $0C)
  RAM    : $7F:D800-$7F:DEFF screen image, $7F:E800-$7F:EF7F state
  Pause  : modal loop yielding through the game's JSL $80821E
  Dim    : colour-math shadows $B2-$B6 (subtract grey, half) on BG1/BG2/
           backdrop, re-applied every frame; HDMA paused ($B7, $0EE6);
           sprites hidden via $AE; all restored on close
  Draws  : full BG3 tilemap (28 rows) through the game's VRAM DMA list
           ($0500/$81); HUD rows saved from VRAM (DMA ch7) and restored
  Data   : rooms $81:A6D8, objects $81:C874, exits $81:981A, doors
           $81:D263, entrances $81:A1A9, hidden items $81:B477,
           breakable drops $81:B5C3/$B507, item flags $1E50-$1E57
