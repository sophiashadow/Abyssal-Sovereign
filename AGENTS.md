# Agent instructions

Canonical for this repository. Current assignment/status: docs/HANDOFF.md; update it at task handoff.

## Execution
- This repository is independent. Do not modify FALSE LIGHT, Sovereign-Ops, or any other repository. FALSE LIGHT material is read-only source material.
- Check branch, git status, handoff, and relevant files first. Preserve unrelated work.
- Make the smallest reversible change. Conserve tokens: targeted searches/reads; no broad tours, repeated searches, subagents, web research, or full test/soak runs unless warranted.
- Bug fixes start with a failing regression test. Test changed behavior first; never claim checks that did not run.
- No push, merge, release, publish, or remote creation without explicit owner authorization. No force-push/history rewrite.
- No credentials, signing keys, personal/biographical information, or private data in tracked files.
- Keep implemented, tested, built, device-tested, merged, and published distinct; report exact commit, commands/results, skipped checks, blockers.

## Game invariants
- src/core, src/content, src/gen, src/sim, and src/persistence stay free of Nodes, input, and rendering. UI talks only to World.
- Use typed GDScript. Content belongs in JSON; behavior belongs in named traits plus Traits.KNOWN and docs/CONTENT_SCHEMA.md.
- All randomness uses the run Rng or derived seed. No frame-time randomness or unordered iteration; preserve deterministic replay.
- Save-shape changes bump World.SAVE_VERSION, add migration, and add tests. Preserve old-save compatibility.
- Every new lore element gets a row in docs/LORE.md, tagged Canon (with source), Interpretation, or Proposed. Never invent source certainty.
- Balance changes use tools/soak.gd, a held-out --salt, and the DESIGN.md balance table.

## Validation
- tools/test.sh is the primary test entry point.
- Run held-out soak/UI smoke tests only when the change affects balance/UI.
- Godot 4.7.2; executable lookup is $GODOT, godot, then ./.tools/godot.
- A headless test is not a Windows/browser/Android device test. State what was and was not tested.
