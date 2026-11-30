# Phase 3 plan: content (GDD §10)

The GDD is the law. This file only orders the work and **proposes** content the GDD leaves open. Anything marked **OWNER** is a design choice for Ralph: nobody builds it until he approves it here (edit this file, or tell the coordinating session).

Phase 3 goal (GDD §10): the remaining areas, NPCs, rivals, pogs (60–100 designs), the tournament, the ending and the post-game.

## Waves
Each wave is at most 3–4 agents on separate branches. A wave starts when the previous one is merged.

| Wave | What | Needs the owner? |
|---|---|---|
| **1: engines** (done, merged) | House rules (3 new). Area framework + lighting + the basketball court as the second area. Tournament logic and bracket. | No. All of it is in GDD §3–§7. |
| **2: content** (done, merged) | Pog catalogue to 60–100 designs, with album sets and their rewards (`phase3-pog-catalogue.md`). Rival 2 on the court, plus the real `current_area` save field (`phase3-rival-2.md`). The school yard and rival 3 (`phase3-school-yard.md`). | Approved. Rival names, looks and traits are the agents' choices; the owner may veto them in the PRs. |
| **3: content and finale** (done, merged) | The alley and rival 4 (`phase3-alley.md`). The creek and rival 5 (`phase3-creek.md`). The fiesta plaza, tournament screen, tournament matches and the ending (`phase3-plaza-finale.md`). Core: two PROVISIONAL combined house rules and `SlamOutcome.handed_over`. | No: the owner's autopilot order says to choose provisional rules for rivals 5 and 6 and keep going. |
| **4: last rival and post-game** (done, merged) | The barangay hall and rival 6 (`phase3-hall.md`; gate: rivals 3, 4 and 5 beaten through `AreaData.also_requires`). Stack animation for handed-over pogs (`phase3-handover-anim.md`). Post-game rematches with harder rules (`phase3-postgame.md`; `NpcData.postgame_house_rule` and `postgame_opponent`, PROVISIONAL, owner may veto). | No (provisional rules) |

## Wave 1 (briefs in `docs/tasks/`)
- `feat/house-rules` (`phase3-house-rules.md`): rules, controller and picker UI for `MISS_HANDS_STACK`, `DOUBLE_STACK`, `CHOOSE_TOP`.
- `feat/areas` (`phase3-areas.md`): travel between areas, story-flag gates, the four lighting presets, and the basketball court as a walkable second area.
- `feat/tournament` (`phase3-tournament.md`): pure logic for the 8-player single-elimination bracket, entry fee, no-risk matches, prize and save.

## Design assumptions in wave 1 (flag any you dislike)
- **Double-height stack** means each side stakes twice as many pogs. The player needs 2n pogs for stake n.
- **Miss** means a slam that wins no pog. The other side gets the whole remaining stack and the match ends.
- **Choose top** is the player's choice only. NPC stacks stay as built.
- The court's first version has no rival in it. The rival comes in wave 2 with the content.

## Content proposal for waves 2–4 (APPROVED by the owner as written, 2026-11-30)
The GDD fixes: ~8 areas (street, basketball court, sari-sari store, school yard, plaza, creek, alley, barangay hall); six rivals, each owning an area, each with a surface and one house rule; rivals 1–2 in a fixed order, 3–5 in any order, then 6, then the fiesta; four surfaces suggested (concrete, packed dirt, plywood table, tiled floor); four house rules listed. It does **not** name rivals 2–6, give rivals 5–6 a rule, or say which area each owns. This is my proposal:

| Rival | Area | Surface | House rule | Order | Opens after |
|---|---|---|---|---|---|
| 1. Jun-Jun (done) | Street | Semento | Two slams | fixed | start |
| 2. (name TBD) | Basketball court | Painted semento | Miss hands the stack over | fixed | beat rival 1 |
| 3. (name TBD) | School yard | Packed dirt (lupa) | Double-height stack | open | beat rival 2 |
| 4. (name TBD) | Alley | Plywood table (mesa) | Choose your top pogs | open | beat rival 2 |
| 5. (name TBD) | Creek | Packed dirt, damp | **PROVISIONAL, owner may veto:** `TWO_SLAMS_MISS_HANDS` (two slams a turn, but a miss hands the stack over) | open | beat rival 2 |
| 6. (name TBD) | Barangay hall | Tiled floor | **PROVISIONAL, owner may veto:** `DOUBLE_CHOOSE_TOP` (double-height stack, and the player chooses the top) | last | beat rivals 3, 4 and 5 |
| Fiesta tournament | Plaza, fiesta night | n/a | Staked pogs not at risk | finale | beat rival 6 |

Other open choices:
- **Rival names and personalities.** Rival 1 is a loud "hari ng kalye". I'd give each of the others one clear trait, not a caricature.
- **Album sets** (GDD §5: "themed set gives a reward, e.g. a slammer"). I'd group the 60–100 pogs into about 6 themed sets of 6–10 (for example: transport, food, folk games, nature, fiesta, legends), each rewarding a slammer.
- **Slammers:** GDD says 6–8 total, bought or won. Three are in the shop now.
- **Story beats that open areas** (a gate opens, a friend invites you): one per area, written with the rival's dialogue in wave 2–3.
