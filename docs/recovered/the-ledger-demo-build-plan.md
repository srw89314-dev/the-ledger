# The Ledger — Demo Build Plan
*Recovered and compiled master copy — 6 phases, full task list, written as direct briefing material for Claude Code.*

**Status key:** ✅ Done · ⬜ Not started

---

## Phase 1 — Project Setup (Day 1–2)

**1.1 — Create Godot project and folder structure** ✅ *(done, though CC built a broader folder set than originally listed here — fine, it's a superset)*
> Create a new Godot 4 project named 'TheLedgerDemo'. Create every folder listed in the project structure. Do not create any files yet — folders only.
- Verify: Open Godot, confirm all folders exist in FileSystem panel.
- Reference: Godot Technical Foundation document — Project Folder Structure

**1.2 — Create GameData.gd autoload (demo version)** ✅ *(done)*
> Create a MINIMAL GameData.gd — only what the demo needs. No rep levels, no finances, no propositions. Just unit names, current battle state, and demo flags.
- Verify: Project → Settings → Autoloads. GameData is listed. No errors on launch.
- Reference: See demo-specific GameData code in the Code tab

**1.3 — Register autoloads in Project Settings** ⬜
> Register GameData.gd and DialogueManager.gd (minimal version) as autoloads. GameData first, DialogueManager second.
- Verify: Both appear in Project → Settings → Autoloads with no errors.
- Reference: Godot Technical Foundation — build order
- **Note:** DialogueManager.gd doesn't exist yet — it's actually built in Task 5.1. So do 5.1 first (or pull it forward), then come back and register both here.

---

## Phase 2 — Core Battle Scripts (Day 3–5)

**2.1 — Create BattleUnit.gd** ⬜
> Create BattleUnit.gd exactly as specified in the Godot Technical Foundation document. This is the complete version — do not simplify. The demo uses the full BattleUnit class.
- Verify: Script has no parse errors. class_name BattleUnit is declared. All signals defined.
- Reference: Godot Technical Foundation — BattleUnit.gd (complete script)

**2.2 — Create Ability.gd resource class** ⬜
> Create Ability.gd as specified. This is a Resource subclass. Create it in scripts/battle/.
- Verify: class_name Ability, extends Resource. All @export vars present. No errors.
- Reference: Godot Technical Foundation — Ability.gd

**2.3 — Create AbilitySystem.gd (demo version)** ⬜
> Create AbilitySystem.gd. For the demo, SKIP the knockback implementation in _apply_to_target(). Everything else as specified.
- Verify: Static class. execute() method exists. _calc_dmg() and _hit() methods exist.
- Reference: Godot Technical Foundation — AbilitySystem.gd

**2.4 — Create StatusEffect.gd and StatusEffectFactory.gd** ⬜
> Create both files exactly as specified. The demo only uses 'fortified' and 'focused' effects — but create all 13 in the factory so the demo won't error if an ability references others.
- Verify: StatusEffectFactory.create('fortified', 2) returns a valid StatusEffect object with stat_modifiers set.
- Reference: Godot Technical Foundation — StatusEffect.gd

**2.5 — Create BattleGrid.gd (demo version — no elevation)** ⬜
> Create BattleGrid.gd. For the demo, all tiles have elevation = 0. Remove the get_elevation_bonus() calculation from _hit() — it always returns 0 in demo. Everything else as specified.
- Verify: movement_range() returns an Array of Vector2i. cover_value() returns 0.25 for COVER_HALF. apply_knockback() exists but will not be called in demo.
- Reference: Godot Technical Foundation — BattleGrid.gd

**2.6 — Create TurnManager.gd** ⬜
> Create TurnManager.gd. Manages SPD-based turn order for demo.
- Verify: get_turn_order(units) returns units sorted by spd descending. next_turn() advances to next unit. current_unit signal fires when turn changes.
- Reference: Demo code — TurnManager

---

## Phase 3 — Battle Scene (Day 6–9)

**3.1 — Create BattleGrid.tscn — the map** ⬜
> Create BattleGrid.tscn with a TileMap node. Set TileMap tile_shape to TILE_SHAPE_ISOMETRIC and tile_layout to TILE_LAYOUT_DIAMOND_DOWN. Tile size: 64×32 pixels. Build a 12×10 grid. Add cover tiles: 4 COVER_HALF tiles scattered across map. 2 COVER_FULL tiles near enemy spawn. Everything else OPEN.
- Verify: TileMap visible in Godot editor. 12×10 grid is isometric. Cover tiles visually distinct.
- Reference: Godot Technical Foundation — BattleGrid.gd, TileType enum

**3.2 — Create BattleUnit.tscn — unit scene** ⬜
> Create BattleUnit.tscn. Root: Node2D with BattleUnit.gd attached. Children: Sprite2D (placeholder — solid colored rectangle 32×48px), Label (unit name below sprite), HealthBar (ProgressBar), GritBar (ProgressBar). Attach script to root.
- Verify: Scene opens without errors. Sprite visible. Label shows. HealthBar and GritBar visible.
- Reference: Animation states list — IDLE is the only state needed for demo (static sprite)

**3.3 — Create BattleScene.tscn — the main battle scene** ⬜
> Create BattleScene.tscn. Contains: BattleGrid instance, BattleUI (empty panel for now), Camera2D. Attach BattleScene.gd script. On _ready(): instantiate Knox, Vic, Dom at positions (2,4), (2,6), (2,8). Instantiate 6 CSD Agents at positions (8,2), (8,4), (8,6), (9,3), (9,5), (9,7). Set unit colors per DEMO_UNITS spec.
- Verify: Run scene. 9 colored rectangles visible on isometric grid. No errors in Output.
- Reference: Demo Unit Specs — positions and colors

**3.4 — Implement click-to-move for crew units** ⬜
> When it is a crew unit's turn and the player clicks a tile: if the tile is in movement_range(), move the unit there. Highlight movement range tiles in pale yellow when a crew unit's turn begins. Clear highlights after move or when turn ends.
- Verify: Knox's turn → tiles highlight. Click a highlighted tile → Knox moves there. Highlights clear.
- Reference: Godot Technical Foundation — BattleGrid.movement_range()

**3.5 — Implement basic attack** ⬜
> When a crew unit has moved (or skipped movement) and clicks an enemy in basic attack range (1-4 tiles, line of sight required): execute a basic attack using AbilitySystem with the unit's base ATK. Show damage number floating above target. If target HP reaches 0: fade out sprite, mark unit as downed.
- Verify: Click enemy in range → damage number appears → enemy HP bar reduces. Enemy at 0 HP disappears.
- Reference: Godot Technical Foundation — AbilitySystem._apply()

**3.6 — Implement ability selection panel** ⬜
> When player clicks the Abilities button on a crew unit's turn: show a panel with that unit's 2 abilities. Each ability shows: name, GRIT cost, range, brief description. If unit's current GRIT is less than ability cost: button is greyed out. Selecting ability: highlight valid targets. Clicking valid target: execute ability via AbilitySystem.execute().
- Verify: Abilities button appears on crew turn. Panel shows 2 abilities. Greyed when insufficient GRIT. Targeting works.
- Reference: Demo Unit Specs — abilities per character

**3.7 — Implement simplified enemy AI** ⬜
> Enemy AI for demo: 1. Score all crew members: score = (100 - hp_percent*100) * 2 + (10 - distance) * 1. 2. Attack highest score target if in range (1-4 tiles). 3. If no target in range: move toward highest score target. 4. End turn. No morale, no retreat, no special behavior.
- Verify: Enemy turns execute automatically. Enemies move toward crew. Enemies attack when in range.
- Reference: Enemy AI document — simplified version for demo

**3.8 — Implement win and lose conditions** ⬜
> Win: all 6 CSD agents downed → battle_won signal → show 'Mission Complete' panel with Continue button → transition to post-battle scene. Lose: Knox downed AND no crew member is adjacent to him → battle_lost signal → show 'Mission Failed' panel with Retry button → reload battle scene.
- Verify: Defeat all enemies → win screen appears. Knox downed alone → fail screen appears. Retry reloads.
- Reference: Mechanical Specifications — simultaneous defeat, mission failure state

---

## Phase 4 — Battle UI (Day 10–12)

**4.1 — Create turn order indicator** ⬜
> Create a horizontal panel at the top of the screen. Show small portrait rectangles for each unit in SPD order (colored by faction: gold for crew, blue for CSD). Highlight the current unit's portrait. Update when turns change.
- Verify: Turn order panel visible at top. Current unit highlighted. Updates when turns advance.
- Reference: TurnManager.gd — current_unit signal

**4.2 — Create unit info panel** ⬜
> When player clicks any unit (crew or enemy): show a panel on the right side with: unit name, HP bar (current/max), GRIT bar (current/max), ATK, DEF, SPD stats. Panel updates when unit takes damage. Click elsewhere to dismiss.
- Verify: Click Knox → panel shows Knox stats. Click enemy → panel shows enemy stats. Damage updates panel.
- Reference: Demo Unit Specs — all stat values

**4.3 — Create action menu** ⬜
> When a crew unit's turn begins: show action menu panel with buttons: Move (if not moved), Attack (if not acted), Abilities (if not acted), End Turn. Grey out options as they're used. End Turn always available.
- Verify: Action menu appears on crew turns only. Buttons grey after use. End Turn works.
- Reference: Mechanical Specifications — item belt (same pattern for action menu)

**4.4 — Create damage and heal number display** ⬜
> When a unit takes damage: show a red floating number above them that rises and fades over 0.8 seconds. When a unit recovers GRIT: show a gold number. Critical hits: show number in larger red with '!' suffix.
- Verify: Attack enemy → red number floats up and fades. Crit shows differently.
- Reference: Visual design — game feel

---

## Phase 5 — Dialogue Scenes (Day 13–15)

**5.1 — Create minimal DialogueManager.gd for demo** ⬜
> Create a simplified DialogueManager that can: load a JSON dialogue file, display one line at a time with speaker name and text, advance on player input (spacebar or click), end and emit dialogue_ended signal. No portrait system, no choice system, no moral choices for demo.
- Verify: DialogueManager.start_dialogue('demo_pre_battle') plays through all lines and fires dialogue_ended.
- Reference: Dialogue System document — Story Scene type (simplified)
- **Note:** This is the file Task 1.3 needs registered — build this before finishing 1.3.

**5.2 — Create DialogueUI.tscn for demo** ⬜
> Create DialogueUI.tscn: CanvasLayer containing a Panel at bottom of screen. Inside: Label for speaker name (gold text), Label for dialogue text, small arrow indicator that animates when line is complete. Typewriter effect: 40ms per character. Spacebar or click skips to full text, then advances.
- Verify: Text appears letter by letter. Speaker name in gold. Arrow appears when line complete. Click advances.
- Reference: Dialogue System document — visual design

**5.3 — Create pre-battle and post-battle JSON files** ⬜
> Create demo_pre_battle.json and demo_post_battle.json with the exact dialogue lines specified in the Story Scene tab. Use the JSON format from the Dialogue System document. Speaker names: 'Knox', 'Vic', 'NARRATOR'. No portraits for demo — portrait field can be null.
- Verify: JSON files exist and are valid. DialogueManager.start_dialogue() plays them without errors.
- Reference: Story Scene tab — exact lines in order

**5.4 — Create PreBattleScene.tscn and PostBattleScene.tscn** ⬜
> Pre-battle: dark background, DialogueUI visible, dialogue starts automatically on scene load. When dialogue_ended: transition to BattleScene. Post-battle: same structure. When dialogue_ended: show 'End of Demo' screen with two buttons: Play Again and Quit.
- Verify: Pre-battle plays full dialogue then transitions to battle. Post-battle plays then shows end screen.
- Reference: Demo story scenes — lines specified in Story Scene tab

---

## Phase 6 — Main Menu and Polish (Day 16–18)

**6.1 — Create MainMenu.tscn** ⬜
> Simple main menu. Black background. 'THE LEDGER' in large gold text, centered. Subtitle: 'Demo' in smaller white text. One button: 'Play Demo' — transitions to PreBattleScene. No other options needed for demo.
- Verify: Menu displays correctly. Play Demo button transitions to pre-battle scene.
- Reference: Visual tone — everything in The Ledger is clean and deliberate

**6.2 — Set MainMenu as the startup scene** ⬜
> In Project Settings → Application → Run, set Main Scene to MainMenu.tscn. Test full flow: Main Menu → Pre-battle dialogue → Battle → Post-battle dialogue → End screen.
- Verify: Running the project starts at main menu. Full flow works end to end without errors.
- Reference: Demo scope — the complete demo experience

**6.3 — Cover tile visual differentiation** ⬜
> Half cover tiles: slightly darker shade than open ground, small low-barrier sprite or color indicator. Full cover tiles: clearly distinct — taller visual, darker color. Make sure the visual difference is immediately readable.
- Verify: New player can identify cover tiles without explanation.
- Reference: Map document — cover tile types

**6.4 — Final error pass and output cleanup** ⬜
> Run the full demo flow 3 times. Fix any errors in the Godot Output panel.
- Verify: Three consecutive clean runs, no errors or warnings in Output.
- Reference: Demo scope — polish pass before calling Demo 1 complete

---

## Notes on this recovery
- This document was reconstructed from a July 22 conversation where the plan was originally created, after the original save location couldn't be found.
- A couple of task references mention companion documents (e.g. "Godot Technical Foundation," "Demo Unit Specs," "Enemy AI document," "Dialogue System document") — those are separate design docs. If any of those aren't handy when a task needs them, just paste in what you have or ask CC to proceed with reasonable defaults.
- **Recommended fix to task order:** do 5.1 (DialogueManager.gd) before finishing 1.3, since 1.3 needs that file to exist.
