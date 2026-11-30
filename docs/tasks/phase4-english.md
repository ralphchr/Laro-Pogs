# Task: English text (phase 4): three branches

**Owner's decision (2026-11-30), overriding GDD §2's Taglish:** all text in the game is **English**. Keep a Tagalog word only when it has **no real English equivalent** or is a name. Everything else, including whole Taglish lines, becomes natural English. Characters keep their voice, warmth and humour (Jun-Jun still brags, Nonoy still loves riddles); only the language changes.

## Keep in Tagalog (the allowed list)
- **Names and forms of address used as names:** every character name; Aling, Mang, Kuya, Ate, Tita, Tito, Lola, Lolo; Kagawad.
- **Words with no English equivalent:** barangay, sari-sari (store), magbobote, kariton, jeepney, pamato, bato-bato-pik, piko, patintero, sipa, teks, holen, banderitas, parol, halo-halo, bibingka, sorbetes, bahay kubo, palaro, pogs.
- **Anything else** (Panalo ka, Talo, Tabla, Ulit, Bili, anak, iho/iha, Salamat, sige, naman, ba, po, opo, bugtong, lupa, semento, mesa, baldosa, eskwela, eskinita, purok, bakasyon, and so on) becomes English: "You win!", "You lose.", "It's a tie!", "Again!", "Buy", "kid", "Thanks", "OK", "riddle", "dirt", "concrete", "table", "tiles", "school", "alley", "neighbourhood", "summer vacation".
- **Reputation titles:** Baguhan → "Rookie", Kilala sa kanto → "Known on the Corner", Sikat sa purok → "Famous in the Neighbourhood", Alamat ng barangay → "Legend of the Barangay".
- **Leave all text that is part of the world in Tagalog, untouched** (owner's rule): wall graffiti and vandalism, store labels and signs (sari-sari, BIBINGKA, HALO-HALO), posters, banners ("MALIGAYANG FIYESTA"), notice boards, and the painted exit signs ("ESKWELA", "ESKINITA"). Don't edit the textures or builders that draw them. Only dialogue and interface text (menus, prompts like "To the yard", HUD, results, hints) become English.
- **Tests** that assert old strings are updated in the same branch.

## The three branches (run in parallel)
| Branch | Owns |
|---|---|
| `feat/english-dialogue-a` | `dialogue/` files for the street, court and school yard: `intro`, `aling_bining`, `mang_celso`, `kid_1`, `kid_2`, `rival_1`, `rival_2`, `rival_3`, `court_kid_*`, `yard_kid_*`, and the tests that assert their lines |
| `feat/english-dialogue-b` | `dialogue/` files for the alley, creek, hall and plaza: `rival_4`, `rival_5`, `rival_6`, `alley_kid_*`, `creek_kid_*`, `hall_kid_*`, `plaza_*`, and the tests that assert their lines |
| `feat/english-ui` | Every other player-visible string: scripts (match results, pickers, screens, tournament, ending, title subtitle, safety-net line, reputation titles in `game_state.gd`, album set names and pog names if Tagalog-only), `data/areas/*.tres` closed hints and display names, `data/opponents/*.tres` refusal lines, `scripts/core/opponent_template.gd` default refusals, the floating exit prompts (not the painted signs), and the tests that assert them. Search the whole repo for user-visible strings (`text =`, `"..."` in UI code, `.tres` text fields), not only the files listed. |

**For everyone:**
- Read `CLAUDE.md`, this brief, and only the files you change.
- Every `.dialogue` file must still compile, and every title, condition, mutation and `request_match` id stays exactly the same: change only the spoken text and response labels.
- Keep `{{GameState.player_name}}` and other placeholders.
- Test with `tests/run.sh`.
- Use the **godot-visual-verification** skill to capture at least three changed lines or screens and read them, so text still fits its box.
- Never commit a driver or a modified `project.godot`.
- **Owner's git rules (strict):**
  - Commit in groups: a few meaningful commits (e.g. one per area's dialogue, or one per screen family), with conventional messages; not one per file.
  - **Never add a `Co-Authored-By` line or any Claude/AI attribution**, and no "Generated with Claude Code" in the PR. Never force-push.
  - Rebase onto the latest `origin/main` before the PR, and open the PR with `gh pr create`. Do not merge.
- In the PR, list any Tagalog word you kept that isn't on the allowed list, with a reason.
