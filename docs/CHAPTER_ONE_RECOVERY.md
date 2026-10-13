# Chapter One recovery — October 13, 2026

## Evidence recovered

GitHub default branch remains `master` at `5ecbc251b6e45d3fb24c4969f236a81a51a8ed4c`.
`playable-v01` at `f980ce7e7e41264d59abc2fb6b65afba0b6a0e8f` is 127 commits ahead of master.
`chapter-one/operation` at `c5de8e38eff23ce7ff1a5e135bd5f31fd985a38c` is one commit ahead of master.
They share the master ancestor and have diverged.

The accessible workspace `/workspace/scratch/f2f282d6bad9` initially contained no Ledger checkout, engine, test logs, or uncommitted chapter code. A search of accessible `/workspace`, `/tmp`, `/opt`, and `/root` found older Ledger reference documents but no interrupted chapter checkout. Personal Context retrieved prior assistant statements, not the underlying implementation or logs. The earlier reported campaign/UI work and passing tests therefore remain unsubstantiated by recovered artifacts. This does not establish that the files never existed; it establishes that they were not recoverable here.

No execution trace establishes why the previous sessions stopped. Do not attribute the interruption to a timeout, model failure, engine hang, or network fault without evidence.

## Foundation decision and preservation

Use playable-v01, which actually contains a battle scene, six units, command HUD, enemy turns, evidence/extraction, environment vectors, briefing, dossiers and supplier state. The operation branch only changed four core scripts. Its changes do not contain the reported three-mission campaign.

Created `chapter-one/recovery` from the exact playable-v01 head. Checkpoint `1aec0223758b0eb1333c3ed1128f4ed27898d0aa` has both branch heads as parents and a selectively reconciled tree:

- BattleUnit: port healing/downed, GRIT boundaries, bounded revive, null status and safe iteration repairs.
- TurnManager: port removal-index and final-current-unit round repairs.
- BattleGrid: preserve playable explicit typing; use `maxi(absi(dx), absi(dy))`.
- AbilitySystem: playable-v01 already contains the operation integer parser repairs; preserve its later typing, knockback and damage logic.

No source branch was reset, rewritten or deleted. master remains unchanged pending validation.

## Retrieval and local history

Authenticated shell clone was unavailable: both git.chatgpt-team.site and github.com clones returned `could not read Username`. The GitHub connector successfully fetched all 115 tracked UTF-8 files through their blob URLs. Local Git is a snapshot repository for diffs/checkpoints, not a clone of the complete original history. Remote commits are created through GitHub's tree/commit APIs against the original branch heads so original history is preserved. Do not push the local root snapshot over an existing remote branch.

## Definition of completion

Chapter One is not complete until the actual connected tactical route, saving/loading and finale are engine-validated. Simulated mission results establish campaign transitions only. Vector graphics remain development art; the 60–120 minute target and Windows export require separate validation.
