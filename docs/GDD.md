# Laro, Pogs! — Game Design Document

Single source of truth for what the game is. If a feature is not in this file, it is not in the game.
Changes to this file are design decisions: only the owner (Ralph) makes them.

---

## 1. Pitch

A single-player, 3–5 hour game about a kid's 1990s summer vacation (*bakasyon*) in a Filipino barangay.
You walk the neighborhood, talk to residents, and challenge kids to pogs matches **for keeps**.
Beat six rivals, build your collection, and win the barangay fiesta tournament.

**Pillars**
1. **The slam is the game.** Every other system exists to give slams stakes and meaning.
2. **Every match risks something.** You play with your own pogs and can lose them.
3. **Nostalgic, not stereotyped.** Specific, lived-in details of a 90s barangay, never caricature.
4. **Small and polished over big and thin.**

---

## 2. Setting and tone

- **When:** one 1990s summer vacation, ending at the barangay fiesta.
- **Where:** one barangay, ~8 areas: street, basketball court, sari-sari store, school yard, plaza, creek, alley, barangay hall.
- **Language:** English base. NPCs speak natural Taglish where a real kid or tita would. No language toggle in v1.
- **Protagonist:** one fixed kid; the player chooses their name.
- **Time:** no clock and no calendar. The story advances through story beats. Each area or scene picks a lighting preset (morning, golden hour, rainy afternoon, fiesta night).
- **Other street games** (teks, holen, piko, patintero, sipa) appear only as background ambient animation. They are not playable.

---

## 3. The match (core mechanic)

### 3.1 Flow
1. **Challenge.** Talk to an NPC and challenge them.
2. **Stake.** The player chooses **n** (pogs per side) and which pogs from their Playing bag (or "auto-pick commons").
   The opponent **accepts or refuses** based on its stake range (`min_stake`..`max_stake`), with a refusal line.
3. **Bato-bato-pik** (rock-paper-scissors) decides who slams first. Ties replay.
4. **Stack.** Both sides' pogs form one shared stack of **2n**, face-down, shuffled (unless a house rule says otherwise).
5. **Turns.** Players alternate, **one slam per turn** (house rules may change this).
6. **Resolve.** Every pog that ends **not face-down** goes to whoever slammed: face-up, on its edge, or knocked away from the stack. Face-down pogs are restacked.
7. **End.** The match ends when the stack is empty. Each side keeps what it won.

### 3.2 The slam (input)
Two presses, 3–5 seconds total:
1. A target circle drifts over the stack. **Press** to lock the aim. → `aim_accuracy` 0..1 (1 = dead center).
2. A power meter swings. **Press** to stop it. Hitting the sweet spot is the "snap". → `power_accuracy` 0..1 (1 = center of the sweet spot).

Works with mouse, keyboard and controller. Designed so touch could be added later (not built in v1).

### 3.3 Outcome rule
Skill sets the odds, luck decides within them. Each pog in the stack independently ends **not face-down** with probability:

```
skill = aim_accuracy * power_accuracy
p = base_p + skill * skill_weight + slammer_bonus + surface_bonus + top_bonus(position)
p = clamp(p, min_p, max_p)
```

- `top_bonus` is larger for pogs near the top of the stack and fades toward the bottom.
- The slammer's **bigat** (weight) raises flip strength but narrows the power sweet spot. **Gilid** (edge) widens the sweet spot but lowers flip strength.
- Physics is **faked**: the rule decides the outcome, animations show it. No physics engine decides results.
- All numbers live in one tuning resource (`MatchTuning`), editable live from a debug panel.
- **Targets:** 4–8 slams per match, 1–2 minutes per match. Start `base_p` low (~0.10), since the win rule is generous.

### 3.4 Presentation
The match is a 3D close-up of a real stack of pogs (thin textured cylinders). Pogs scatter and flip by animation.

---

## 4. Opponents

- **Regular NPCs** use one of 4 templates: **newbie, steady, risky, sharp**. A template sets accuracy (mean and spread), stake range and slammer. Each NPC brings its own pogs.
- **Rivals (6)** are hand-tuned. Each rival's area has its own **surface** (concrete, packed dirt, plywood table, tiled floor, …) that changes the odds, and each rival plays by one **house rule**, for example:
  - two slams per turn
  - a missed slam hands the stack to the opponent
  - double-height stack
  - you choose which pogs go on top
- **AI play:** the opponent's `aim_accuracy` and `power_accuracy` are sampled from its accuracy mean and spread.

---

## 5. Economy

- **Pogs are the only currency.** No coins.
- **4 rarity tiers:** common, uncommon, rare, legendary.
- **Pogs have no stats.** Their value is rarity and album sets.
- **Album** (safe collection) vs **Playing bag** (what you stake). Only Playing-bag pogs can be staked.
- **Lost rares stay with the winner.** That NPC puts the pog into its future stacks, so a rematch can win it back.
- **Safety net:** if the Playing bag drops below the minimum stake, a kuya or the sari-sari store gives a handful of commons.
- **Sinks:** sari-sari store blind packs, slammers (6–8 total, bought or won), tournament entry fee.
- **Junk trade-in:** junk found in the world (bote, dyaryo, tansan, old teks) trades at one **magbobote** NPC for common pogs. Nothing else converts.
- **Album sets:** completing a themed set gives a reward (e.g. a slammer).

---

## 6. Progression

- **Reputation titles** rise as rivals fall (e.g. *baguhan* → *kilala sa kanto* → *alamat ng barangay*).
- Each rival "owns" an area.
  - **Early (linear):** rivals 1–2 in a fixed order, which also teach the game.
  - **Mid (open):** rivals 3–5 in any order.
  - **Late:** rival 6, then the fiesta tournament.
- **Areas unlock through story beats** (a gate opens, a friend invites you), never by grinding pogs.
- **Fiesta tournament:** single elimination, 8 players (3 matches). Pogs entry fee. **Staked pogs are not at risk** in the tournament. Prize: a unique legendary pog, a unique slammer, and the ending.
- **Post-game:** free roam continues. Rivals can be rematched with harder versions of their house rules. Finish the album. No new areas.
- **Saving:** one slot, plain JSON. Autosave after every match and on every area transition. No manual save.

---

## 7. Look

- **Overworld:** a 3D diorama of blocky geometry with **code-generated pixel textures**, plus 2D billboard characters (`Sprite3D`) with 4 facing directions.
- **Camera:** fixed angle, light zoom. No rotation.
- **Post-processing:** tilt-shift depth of field, glow, light particles (fireflies, dust).
- **Assets:** environment textures generated in code. A few landmark props (jeepney, sari-sari store) may be modeled in MagicaVoxel. Characters and pog faces are AI-generated and then curated and cleaned. One shared palette.
- **Filipino specifics to build:** jeepney, sari-sari store with grille, corrugated (yero) roofs, hollow-block walls, tangled power lines, poso (hand water pump), basketball ring nailed to a post, capiz windows.

## 8. Audio

- Music: royalty-free or AI-generated for now. Possibly one commissioned theme later.
- **SFX recorded from real pogs and cardboard.** The slam's *thwack* is the most important sound in the game.

---

## 9. Technology

- **Engine:** Godot **4.6.2**, Forward+ renderer.
- **Language:** GDScript, statically typed (untyped declarations are errors).
- **Dialogue:** Dialogue Manager plugin; conversations are plain-text `.dialogue` files.
- **Story state:** one dictionary of boolean flags (e.g. `beat_rival_2`).
- **Platform:** PC (Windows first). Keyboard, mouse and controller. Distribute on itch.io, then Steam.

---

## 10. Production plan

Target: the full game. Phases are strictly ordered; each moves on as soon as it passes.

1. **Match prototype** (grey-box, placeholder shapes). Contents: two-press slam, outcome rule, choosing n and refusals, bato-bato-pik, one opponent per template (4), cylinder pogs, tuning panel.
   **Gate — all must hold:**
   - 3 playtesters ask for another match unprompted
   - median match length 1–2 minutes
   - a practiced player beats the *steady* template ~70% of the time (not 100%)

   If it fails, change the rules, not the art.
2. **Vertical slice:** the street area, one rival, the sari-sari store, the magbobote, real art and post-processing. Tests the art pipeline.
3. **Content:** the remaining areas, NPCs, rivals, pogs (60–100 designs), tournament, ending, post-game.
4. **Polish and release.**

---

## 11. Not in v1 (cut list)

Agents must not add any of these. Each is a deliberate cut.

- Camera rotation, photo mode, weather or time-of-day toggles
- Clock, calendar, day/night cycle, NPC schedules
- A second currency (coins)
- Stats or abilities on pogs
- Playable side games (teks, holen, piko, patintero, sipa)
- Tournaments other than the fiesta finale
- Character creation or customization; a gender choice
- Language toggle or localization
- Manual saves or multiple save slots
- Crafting or any conversion besides junk → commons at the magbobote
- Multiplayer, online features, microtransactions
- Mobile or touch controls
- A real physics simulation deciding match outcomes
- A second barangay (possible post-launch expansion only)
