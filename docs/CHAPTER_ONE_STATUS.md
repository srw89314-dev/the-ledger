# Chapter One — implemented build and continuation handoff

Updated October 13, 2026. Functional development build validated end to end in Godot **4.7.1.stable.official.a13da4feb**. Production completion and Windows human acceptance remain pending.

## Recovery

See [CHAPTER_ONE_RECOVERY.md](CHAPTER_ONE_RECOVERY.md). Previous campaign/UI files and test logs were not recoverable from the available workspace. Only the four-script operation repair commit was present in GitHub. The exact interruption cause remains unknown.

The safe foundation is `playable-v01` (127 commits beyond master), reconciled with `chapter-one/operation`. Both histories are parents of recovery checkpoint `1aec0223758b0eb1333c3ed1128f4ed27898d0aa`. Connected implementation checkpoint: `33f3098bff88571bb1a3c691b6d3c474f1c3c961`. Later commits add independent-review fixes and evidence. No history was overwritten.

## Actual implementation

| Area | Implemented behavior |
| --- | --- |
| Opening | Knox/Vic/Dom at the South Wharf records annex; crew-protection/evidence priority dialogue choice |
| Mission 1 | First Contact: retrieve freight manifest and extract from the Records Annex |
| Crew interlude | Safehouse dialogue, money, supplier purchases, equipment transfers, roles, dossiers |
| Mission 2 | The Evidence Trail: routing ledger, optional payroll archive, marksman opposition and delayed response |
| Consequences | Optional intelligence and crew losses reflected in dialogue, trust, Heat, money and preparation |
| Mission 3 | Transfer yard: authorization, optional board minutes and dispatcher rescue; Silas Vane and ranged detail; reinforcement pressure |
| Finale | Publish / private Reyes route; rescued/missed witness outcome; crew XP and money; ending save and Chapter Two hook |
| Combat | Initiative, weighted movement, legal target/range/LOS/cover, role skills, GRIT/statuses, automatic enemy turns, trauma kits, downing, failure/retry |
| Persistence | Atomic boundary saves; interrupted missions resume at briefing; ownership/equipment/XP/money/results/flags/dossiers/settings persist |
| UX | New Game/Continue, mission results and transitions, pause/resume, dossier pause, fullscreen/volume, viewport-separated HUD |
| Presentation | Existing crew vectors preserved; role-tinted enemies; distinct Vane development portrait; data-derived cover props; damage numbers; original synthesized step/impact/evidence cues |

CSD's full name and Nolan Cross's unknown recovered biography remain unassigned. Chapter One authors a new lieutenant, Silas Vane, rather than replacing that unknown canon.

## Runtime evidence

Command from repository root:

```bash
python tests/run_headless.py --godot /path/to/Godot_v4.7.1-stable_linux.x86_64 --output /tmp/ledger-validation --timeout 120
```

Windows equivalent: pass the matching `Godot_v4.7.1-stable_win64_console.exe` path to `--godot`.

Final verified run: import plus **13 suites passed** with no engine errors, missing pass markers or timeouts. [Machine-readable report](validation/2026-10-13/report.json) and full logs are checked in. `git diff --check` also passed.

- Actual connected acceptance: New Game UI → opening choice → three legal tactical battles → both interludes → witness/Reyes ending → Save ending → menu → Continue. No injected positions, combat stats or mission victories. 90 legal moves, 39 attacks, six interactions, 47 actual enemy turns; mission rounds 8 / 15 / 25; final cash $6,250; 450 XP per crew member.
- Separate legal objective route wins Mission 1 with a guard still alive. No kill-all victory requirement.
- Failure/retry resets the mission while retaining the starting campaign checkpoint.
- Campaign tests cover simulated outcomes for both finale branches and missed/rescued witness, economy/equipment transfers, duplicate reward rejection and invalid transition guards.
- Damaged saves reject malformed JSON and invalid typed-list, volume, inventory, equipment and XP values before mutating live state.
- UI tests exercise actual button signals, shops, equipment, dossier open/close, pause cleanup, map/HUD bounds, finale navigation and Vane outcome records.
- Occupancy regression verifies a guard downed on evidence cannot permanently block its retrieval. Core tests cover statuses, unit resource limits, path/cover/abilities and turn removal.

Headless tests use the actual engine and production gameplay commands; they do not establish mouse hit-testing quality, audible mix quality, final artwork, native Windows compatibility or human playtime. Enemy delays are accelerated in automated tests while production pacing remains enabled.

## Quality fixes established in this recovery

- Preserved newer playable knockback and explicit type repairs instead of replacing whole combat scripts with older operation files.
- Fixed negative/zero damage, downed healing, GRIT bounds, revival bounds and unsafe status iteration.
- Fixed initiative when an earlier/current unit is removed and when a status downs the active unit.
- Enforced current-turn authority for player commands.
- Cleared fallen units' grid occupancy, retaining rendered positions.
- Replaced test false-pass behavior with a fail-closed runner; cleaned leaked fixtures.
- Guarded campaign transitions and duplicate payouts; validated save snapshots before assignment.
- Prevented finale management screens from exposing deployment or overwriting the saved ending.

## Windows development package

Matching Godot 4.7.1 Windows x64 debug template exported successfully. `export_presets.cfg` includes bundled mission/dialogue/dossier/shop JSON and excludes test/documentation sources. The exported pack boots and instantiates all three maps under Linux Godot. Export and pack-check logs are preserved beside the test logs.

Package: `TheLedger-ChapterOne-Windows.zip` (34,568,999 bytes), containing `TheLedger.exe`, `TheLedger.pck`, and `README.txt`.
SHA-256: `590731341dadbfc0156d6c8daaff2229ea61f00cad49a2156d23a3c67486cc7e`.

To test: extract the ZIP to a folder on Windows; keep the EXE and PCK together; open `TheLedger.exe`; click New Game. Godot installation is not required for this package. No Windows execution was performed in this Linux environment. This unsigned development package has not been commercially released.

Reproduce after installing the matching export templates:

```bash
godot --headless --path . --export-debug "Windows Desktop" build/windows/TheLedger.exe
```

## Current acceptance limits

This is a complete connected **playable development build**, with functional chapter content and automated end-to-end validation. It is not final production art or a commercial release.

Remaining acceptance work:

1. Run the Windows development build on Sean's Dell: New Game, mouse commands, medical kits, pause/dossiers, all missions, ending and Continue after closing the game.
2. Human balance/pacing pass, including publishing and missed-witness runs. Automated solver is not an entertainment/playtime assessment; **60–120 minutes is unverified**.
3. Replace temporary vector portraits, battlefield sprites and environment props with approved production assets; add animation/cinematic storytelling and finished ambience/music. Synthesized cues are a first audio layer.
4. Expand role progression and equipment slot constraints beyond chapter XP/stat bonuses and basic ownership. No controller support or remapping acceptance yet.

Save scope is intentionally **mission-boundary checkpoints**, not exact mid-turn persistence. Retry does not consume campaign medical stock; successful continuation commits kits actually used.

## Exact next development work

Prioritize Windows playtest bugs and readable tactical/tutorial presentation first. Then tune the third mission and reinforcement pressure using human feedback, strengthen mission-specific dialogue and introduce approved production art/animation. Keep the legal-command and connected-route tests passing after every change. Do not spend the next session recreating recovery analysis or rebuilding from master before this branch's integration.
