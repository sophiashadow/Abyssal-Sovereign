# Design

## Pillars

1. **A traditional roguelike.** Turn-based on a grid, with permadeath, procedural floors, and readable deterministic rules. Every number the player meets is in the content files or this document.
2. **Escape, not conquest.** "You do not clear Terra Tenebrae. You survive it, unwork it, and get free of it." (FALSE LIGHT rulebook §1). A win is a way *out*.
3. **Metaphysics as mechanism.** Relief that collects later, power that turns on its holder, a record that catalogues you. These are trades with costs, never alignment points.
4. **Ambiguity is preserved.** Mechanics never settle what the sources leave open. See [docs/LORE.md](docs/LORE.md).
5. **Phone-first, keyboard-complete.** Every action is reachable by tap and by key. Nothing depends on hover. Text and tiles scale.

## Implemented rules (Milestones 1–4)

- **Turns.** Time-based. A normal action costs 100. Speed scales the cost (`cost × 100 / speed`). The lowest `(next_time, id)` acts next, and the player wins ties. Statuses tick at the start of the bearer's turn.
- **Combat.**
  - Hit chance: `70 + 5 × (accuracy − evasion)`, clamped to 5–95%.
  - Crit chance: 5% plus weapon and modifiers. A crit rolls the damage dice twice.
  - Damage: `dice + might + damage mods − defense`, minimum 1.
- **Awareness & Pursuit.** An unaware monster that can see you notices with 60% chance per turn (30% while wearing Nyx, +2 perception range while wearing Lilith). Awake monsters pursue your last-known position and lose pursuit if you are no longer visible when they arrive.
- **Progression.** The XP needed to reach level *L* is `15 · n(n+1)/2`, where *n* = *L* − 1. Each level adds class plus species HP. Odd levels add +1 accuracy. If `apotheosis >= 8` (the **Apotheosis Guard**), XP gain stops.
- **Recovery.** 1 HP every 6 turns (Revenants every 12), paused while wearing Eris or afflicted by `isolation`. Rest waits until full, isolated, or an enemy comes into view.
- **Inventory & Relics.** 16 slots; stackables share a slot. Equipment slots are weapon, armor and amulet. **Relics** (*Confessor's Glass*, *Ophite Key*, *Broken Halo*) can be **Worked** for temporary status buffs at an HP cost or **Transmuted** (consumed) for permanent stats.
- **Masks as stances.** Occultists (`mask_stances`) switch between **Bare Face**, **Nyx**, **Eris**, and **Lilith** for 1 turn. Active Masks build `mask_risk` toward `12`, triggering **Dissolution**, **Isolation**, or **Exposure**; only Bare Face cools risk.
- **Eight Chains.** Dominion cultists and cantors can inflict `isolation` on hit; the Preliator Sentinel and Inquisition Cantors can cast `perception_fog` (`sight -4`).
- **Seven Spheres & Sphere Gates.** Seven persisted floors (`Moon` through `Saturn`), with bidirectional stairs and a **Sphere Gate** choice (`Stormed`, `Serpent's Key`, `Given Back`, `By Name`) on first descent into each deeper Sphere.
- **Endings.**
  - **Victories:** Killing the Preliator Sentinel on depth 7 opens the Unwritten Door; stepping through yields **Victory: By Decree** (if `apotheosis >= 8`), **The Serpent's Way**, **The Way of Return**, or the balanced **Unwritten Door** escape.
  - **Named losses:** Deaths classify as **Gilded** (under False Light / Reckoning), **Fluent** (under Mask seizure or Eight Chains status), or **Catalogued**.
- **Saves.** One slot (`save_version` 8 in M5; now `12` with `v1 → v2 → ... → v12` migration), written atomically. It is deleted on death or victory.

### Origins and callings

| | Gift | Cost |
|---|---|---|
| Human | +25% XP | none |
| Revenant | *deathless*: once per floor, a killing blow leaves 1 HP | half healing, half regeneration |
| Cambion | *infernal blood*: blows ignore 1 defense | lowest base HP |
| Fallen Knight | *iron oath*: +2 defense below half HP; longsword, mail | |
| Occultist | *soul siphon*: heal 1 + half will per kill; two vials of false light | fragile |
| Assassin | *sneak attack*: unaware targets are always hit, +50% crit | light armor |

### False Light

A vial gives 20 turns of +2 accuracy, +2 damage and +2 HP per turn. It is then followed by 40 turns of the Reckoning: −3 accuracy, −3 evasion, −1 damage. Drinking it is right when the fight is decisive now. It is wrong when the fight might continue afterwards. That trade is the point (rulebook §7).

## Balance (measured, not felt)

`tools/soak.gd` runs the test bot. The bot knows where the exit is, rests only when no enemy is in view, and drinks False Light against a guardian. The results measure the bot, not people. Balance targets are set on the default seed salt and confirmed on a held-out salt.

| Date | Change | Bot wins (tuning salt) | Bot wins (held-out) |
|---|---|---|---|
| 2026-11-26 | Before: no regeneration, Sentinel 60 HP 2d6+1 def 3 | 0–2% | n/a |
| 2026-11-26 | Regeneration and rest; Sentinel 45 HP 1d10+1 def 2; 1d6 for stiletto and knife; Occultist HP 12 (+4/level) | 44% (90 runs) | **33% (180 runs)** |
| 2026-11-26 | M2.1 Masks as stances (`mask_stances` on Occultist: Bare Face, Nyx, Eris, Lilith) | n/a | **37% (180 runs; Occultist 15/60 vs. 8/60 prior)** |
| 2026-11-26 | M2.2 Eight Chains enemy abilities (`chain_isolation` on cultist, `chain_fog` on Sentinel) | n/a | **35% (180 runs)** |
| 2026-11-26 | M2.3–M2.4 Relics (Work or Transmute) and Named losses (Catalogued, Fluent, Gilded) | n/a | **39% (180 runs)** |
| 2026-11-26 | M4 Seven Spheres (depths 1–7), Sphere Gates, Two Ways, Apotheosis Guard, Cantor & Inquisitor | 18% (135 runs, pre-tune) | **40% (180 runs, post-tune)** |
| 2026-12-20 | Outlier tune: `human` `xp_mult` 1.25→1.12; `veilkin` `hp_per_level` 1→2, drop `radiant: -10`, `+1 evasion`; `preliator_warden` `accuracy` 0→1; `soul_siphon` `1 + will/2 + rank`; `choir_cantor_prime` HP 54→46 / acc 4→3; `gilded_idol` HP 34→28 / def 4→3. Added opt-in `AutoPlayer.tactical` (`--tactical`: kiting, Nyx stealth, offensive/escape scrolls, proactive wards/snares). | 20% (128 default runs, pre-tune, `playtest1`) | **42% (128 tactical runs, `heldout`; veilkin 0/16→4/16, warden 2/16→6/16, binder 2/16→11/16, cantor 16→7 deaths)** |
| 2026-12-20 | Assassin tactical bot wiring (`fade_to_ash`, `backstep`, unaware ranged ambush `<=4`, low-HP kiting) + `--class=<id>` filter in `tools/soak.gd`. No Assassin stat buff needed. | 19% (3/16 default) / 25% (4/16 tactical v1) | **53% (17/32, `assassin_check`; 18/32 reached d7, `veilkin/assassin` 3/4)** |
| 2026-12-20 | Upgraded `tools/soak.gd` (Telemetry observer, Wilson 95% CIs, multi-policy, damage-by-type, boss HP%-on-kill, pacing, death triage, dead talents, JSON export), fixed `PolicyPlayer` `specialist` (`0/8`→`2/8`), fixed Marksman unconditional `dist<=3` kite loop (`0/6`→`1/6`). | 33%→42% (`sim_smoke`, 24 runs) | **53% CI 47–59% (256 runs, `balance_v2` tactical; origins 41–59% balanced; `ophite_binder` 91% / `occultist` 88% vs `fallen_knight` 22% / `tithe_marksman` 31%)** |
| 2026-12-20 | Void/Physical rebalance & talent pacing: `gaze_of_lilith` `2/4 + 3*will/4`, `hex_sigil` `2 + 3*will/4`, `abyssal_rod` `1d6+1`; `steady_aim` pierces `2` def, `dominion_arbalest` `1d9+1` / acc `1`; `fallen_knight` HP `18` + 2 salves; talent points on 2/3 levels (`level % 3 != 1`), `adaptable` bonuses moved to `4, 7`. | 53% (`balance_v2`, void 133k vs phys 93k, avg_talents 4.62) | **55% CI 46–63% (128 runs, `balance_v3` tactical; void 61k vs phys 57k, marksman 31%→50%, warden 38%→50%, occultist 88%→69%, binder 91%→81%, avg_talents 5.48)** |
| 2026-12-20 | Final parity pass & vertical talent climbing: `fallen_knight` HP `18`→`20` / acc `1`→`2`; `ophite_binder` HP `13`→`11`; `alchemical_potency` `+35%`→`+20%` & Reckoning `-10`→`-6`; `AutoPlayer.tactical` climbs one tree `T1→T2→T3`. | 55% (`balance_v3`, knight 19%, alchemist 94%, binder 81%) | **53% CI 45–62% (128 runs, `balance_v4` tactical; origins 44–62%, knight 19%→62%, alchemist 94%→50%, binder 81%→75%, warden 50%, weaver 44%, all 4 endings hit, T2/T3 actives exercised)** |
| 2026-12-20 | DCSS/NetHack lethality pass: `Combat` evasion soft-cap above 8 (`8 + (eva-8)/2`) & `MIN_HIT` `5%→15%`; `REGEN_TURNS` `6→10`; 60 regular `d2–d7` mobs scaled (`+2..+7` acc, `+1..+4` dmg, `+1..+3` rdmg); all 15 bosses trimmed ~10–12% HP with higher acc & heavier dice. | 53% (`balance_v4`, bosses killed at 77–83% HP) | **30% CI 23–39% (128 runs, `lethality_v1` tactical; max_burst 42%, `no_healing_available` 8→17, bosses 69–75% HP, deaths spread d2–d7)** |

Known imbalance: in the 7-sphere soak (`180 runs`, `72 wins / 40%`), Fallen Knight still leads (`49/60`) over Assassin (`17/60`) and Occultist (`6/60`), because the simple bot does not kite, exploit Nyx/Lilith stealth/sight, or work relics tactically.

## Where the mythology goes next

Milestones 1–5 implemented Masks as stances, the Seven Spheres with Sphere Gates, the two Ways as victory families, all Eight Chains abilities with the Subjugation clock, Divine Contracts with Lecterns of Rites, item identification/BUC/sets/artifacts, the Apotheosis guard ("By Decree"), all six EXODUS Relics (Work or Transmute), and Named losses. Milestone 6 (The Breadth Pass: The Unrecorded World) expands the Atlas, bestiary, origins/callings, armory, recurring people/institutions, procedural threads, codex, and portable worldbuilding manifest (see `docs/M6_SPEC.md`).

## M5.1 — Character Development

M5.1 expands character building without changing the core turn loop or headless determinism:

- **Talent trees & points:** Each calling now has 3 talent trees (`9` trees total, `27` talents in `content/core/talents.json`) combining active abilities, multi-rank passives, prerequisites (`prereq`), and tier/level gates (tier 2 requires level `3`, tier 3 requires level `6`). Players gain `+1` talent point on even levels (`2, 4, 6, ...`), plus `+1` attribute point (`Might`, `Agility`, `Will`) every level, and XP follows a `16 x triangular` curve (raised from `15` in the progression pacing pass so levels — and the points they carry — arrive slower). See `balance/CHANGES.md`.
- **Class resources & cooldowns:** Each calling uses a distinct resource (`classes.resource`, pool `10`): **Fallen Knight** uses `Stamina` (`+1` when taking a hit, `+1` every `3` turns), **Occultist** uses `Resonance` (`+2` on kill, `+1` every `3` turns), and **Assassin** uses `Poise` (`+1` on crit or sneak strike, `+1` every `2` turns). Active abilities spend resource and enter per-talent cooldowns.
- **Attribute scaling & species interactions:** Every positive point of `Might` also adds `+2` max HP for the player, and `Agility` adds `+2%` crit chance. **Humans** gain the `adaptable` trait (`+1` extra attribute point at levels `2` and `5`, `+1` extra talent point at levels `3` and `6`). **Revenants** are immune to `bleeding` and gain `Braced` when `deathless` triggers. **Cambions** pay `-1` HP when working Relics and deal `+2` damage with active talents while at `>= 2` `infernal_blood`.

### Measured Balance (M5.1 held-out soak, `tools/soak.gd --seeds=15 --salt=heldout`, `135` runs)

| Scope | Wins / Runs | Mean Turns | Notes |
|---|---:|---:|---|
| Overall | `101 / 135` (`75%`) | `795` | Deaths: Spheres 2–7 (`warren` -> `preliator`) |
| `human` | `36 / 45` (`80%`) | — | `fallen_knight` 14/15, `assassin` 14/15, `occultist` 8/15 |
| `cambion` | `34 / 45` (`76%`) | — | `fallen_knight` 14/15, `assassin` 14/15, `occultist` 6/15 |
| `revenant` | `31 / 45` (`69%`) | — | `fallen_knight` 14/15, `assassin` 10/15, `occultist` 7/15 |

*(Occultist lags behind Knight and Assassin under deterministic bot play due to Mask risk management; upcoming M5.2 combat depth and enemy special attacks will further re-balance depth progression.)*

## M5.2 — Combat Depth

M5.2 deepens moment-to-moment tactical combat across ranged positioning, elemental/metaphysical resistances, status synergies, and elite encounters:

- **Ranged weapons, projectiles & occult scrolls:** Added dedicated `ranged` gear slot (`ashwood_shortbow`, `eye_focus`, `dominion_arbalest`, `sun_censer_sling`, `abyssal_rod`), thrown `projectile` consumables (`throwing_knife`, `javelin`, `cinder_flask` AoE, `ossuary_rime_vial`, `false_sun_prism`), and occult `scroll` spells (`scroll_of_phase_step`, `scroll_of_abyssal_lance` piercing line, `scroll_of_cinder_ward` fire nova). Line-of-fire uses Bresenham traces (`Grid.line`) blocked by walls and intervening actors.
- **Damage types & resistances:** Five damage types (`physical`, `fire`, `cold`, `radiant`, `void`). Armor `defense` mitigates `physical` blows; non-physical attacks bypass armor and scale by actor `resist(type)` (`-100..100%`) summed from innate species traits, equipped gear, active statuses, and Occultist Masks.
- **Tactical movement & ranged talents:** Added `Vanguard Charge` (rush + knockback + wall slam), `Veil Step` (blink + clear `pinned` + cool risk), and `Crippling Shot` (`chilled` / unaware `pinned`), bringing the total to `30` talents.
- **Status interactions & enemy specials:** `fire` + `chilled` triggers *Thermal Shock* (`+4` + `sundered`); `cold` + `burning` triggers *Scalding Steam* (`+3` + `perception_fog`); `fire` + `bleeding` triggers *Cauterize* (`+2`, removes bleed); `bleeding` + `sundered` triggers *Hemorrhage* (`+3`); `void` + `false_light` fractures the loan (`+3`, `-3` turns). Monsters deploy `warren_pounce`, `ranged_shot`, `solar_bolt`, `cinder_bolt`, `grave_chill`, `void_bolt`, `iron_shackle` (`pinned`), `leech_bite`, and `judgment_nova`.
- **Elites & Sphere Mid-Bosses:** Depth `>= 2` spawns deterministic mutated elites (`Ashen`, `Rime-bound`, `Apostate`, `Ironbound`); Sphere 3 (`The Gilded Choir`) and Sphere 5 (`The Iron Scriptorium`) place `Choir Cantor Prime` and `Iron Auditor` near the descent gate. Elites and bosses drop floor loot on death.

### Measured Balance (M5.2 held-out soak, `tools/soak.gd --seeds=15 --salt=heldout`, `135` runs)

| Scope | Wins / Runs | Mean Turns | Notes |
|---|---:|---:|---|
| Overall | `112 / 135` (`83%`) | `711` | Balanced callings (`Knight 30/45`, `Occultist 40/45`, `Assassin 42/45`) |
| `human` | `40 / 45` (`89%`) | — | `assassin` 15/15, `occultist` 13/15, `fallen_knight` 12/15 |
| `cambion` | `36 / 45` (`80%`) | — | `assassin` 15/15, `occultist` 13/15, `fallen_knight` 8/15 |
| `revenant` | `36 / 45` (`80%`) | — | `occultist` 14/15, `assassin` 12/15, `fallen_knight` 10/15 |

## M5.3 — Equipment & Discovery

M5.3 turns loot into run-defining builds and discovery decisions:

- **Procedural affixes & rarity:** `Affixes` (`src/sim/affixes.gd`) rolls `common`, `uncommon`, `rare`, and unique `artifact` drops across depth-scaled magic odds. Prefixes (`Keen`, `Brutal`, `Ashen`, `Rimed`, `Abyssal`, `Gilded`, `Warded`, `Swift`, `Stout`, `Occult`) and suffixes (`of the Eye`, `of Cinders`, `of Hoarfrost`, `of the Oath`, `of Venom`, `of False Light`) grant stat mods, elemental/void damage types, on-hit statuses, and resistances.
- **Unidentified consumables & gear:** Every run deterministically shuffles disguise names (`cloudy phial`, `parchment inked 'TITHE'`, etc.) for unseen consumables and scrolls; starting items begin known. Unidentified magical/blessed/cursed gear conceals affixes until equipped or identified by a `scroll of witness`, `Confessor's Glass`, or `Ward-Keeper's Lamp`.
- **Blessed & Cursed (`BUC`):** Floor drops can be `blessed` (`+1` combat/armor mods, `+10%` Void/Radiant resist) or `cursed` (`-1` combat/armor mods, locked into its equipment slot until freed by a `scroll of unbinding`, `Break the Chain`, `Transmute Pain`, or transmuting a relic).
- **Equipment Sets & Unique Artifacts:** `ItemSets` (`src/sim/item_sets.gd`) grants 2-piece and 3-piece build bonuses for *Inquisitor's Audit*, *The Eye Unblinking* (including `+3` Mask risk cap), and *Cinder & Oath*. Four non-duplicating unique artifacts (*Unwritten Edge*, *Cowl of the First Witness*, *Serpent's Recurver*, *Chainbreaker Seal*) spawn deterministically at depth `>= 3` or on boss kills.
- **Additional EXODUS Relics:** Added *Severed Crown*, *Ward-Keeper's Lamp* (identifies pack + clears fog), and *Almoner's Purse* (regen + evasion + restores `+4` class resource).

### Measured Balance (M5.3 held-out soak, `tools/soak.gd --seeds=15 --salt=heldout`, `135` runs)

| Scope | Wins / Runs | Mean Turns | Notes |
|---|---:|---:|---|
| Overall | `121 / 135` (`90%`) | `728` | Affixes/sets boosted late-floor durability; M5.4 hazards will tighten depth pressure |
| `human` | `43 / 45` (`96%`) | — | `assassin` 15/15, `fallen_knight` 14/15, `occultist` 14/15 |
| `cambion` | `39 / 45` (`87%`) | — | `assassin` 15/15, `occultist` 14/15, `fallen_knight` 10/15 |
| `revenant` | `39 / 45` (`87%`) | — | `occultist` 14/15, `assassin` 13/15, `fallen_knight` 12/15 |

## M5.4 — Dungeon Ecology

M5.4 transforms every Sphere into a distinct mechanical ecology rather than bare rooms:

- **Traps & Secret Doors:** Concealed `spike`, `cinder`, `rime`, and `shackle` traps fire on entry (`revealed` + `used` once triggered). Passive sight checks (`20 + sight * 5%`, or guaranteed while wearing *Eye of Lilith*, *Confessor's Clarity*, *Keeper's Vigil*, or *Lilith*) and `Search` (`s`, radius `3`) uncover hidden traps and `secret_door` caches; searching within `1` tile disarms revealed traps (`+5 XP`). Bumping or interacting with a revealed secret door opens the alcove and drops guaranteed magical loot.
- **Environmental Hazards:** Walkable Sphere terrain (`ASH_EMBER`, `RIME_ICE`, `MIASMA`, `SOLAR_GLARE`) deals mitigated elemental/metaphysical damage to any actor entering the tile and can ignite/chill/hex/expose—triggering M5.2 combos such as *Thermal Shock* and *Scalding Steam* for both players and monsters.
- **Altars, Shrines & Ritual Circles:** Interactive sites create tactical resource/apotheosis trade-offs: *Altar of Unbinding* (`Cleanse` curses + `-apotheosis` + `+Way of Return`, or blood `Tithe` for `+2 max HP`), *Shrine of the Unblinking Eye* (`Witness` reveals entire floor + identifies pack, or `Steal` `+1 Will` / `+2 apotheosis`), and *Geometric Ritual Circle* (`Inscribe` affix onto weapon/armor, or `Drain` `50%` heal + clear cooldowns & Mask risk).
- **Locked Vaults, Debt-Brokers & Trial Bells:** Audit vaults open with a consumable `vault_key` or reusable `ophite_key` relic (or `Force` for HP + apotheosis + alarm) for high-tier loot; wandering *Debt-Brokers* trade identified stock for blood (`HP`) or surplus goods (`barter`); *Trial Bell Monoliths* summon an elite-led ambush for guaranteed high loot and `+1` attribute point.
- **Signature Sphere Ecology:** Each Sphere (`1–7`, Moon–Saturn) selects its signature hazard tiles, trap mix, and guaranteed encounter sites (`Ecology.SPHERE_PROFILES`).

### Measured Balance (M5.4 held-out soak, `tools/soak.gd --seeds=15 --salt=heldout`, `135` runs)

| Scope | Wins / Runs | Mean Turns | Notes |
|---|---:|---:|---|
| Overall | `120 / 135` (`89%`) | `786` | Balanced across origins (`41 / 40 / 39` of 45) & callings (`37 / 42 / 41` of 45) |
| `human` | `41 / 45` (`91%`) | — | `assassin` 15/15, `occultist` 14/15, `fallen_knight` 12/15 |
| `cambion` | `40 / 45` (`89%`) | — | `assassin` 15/15, `occultist` 14/15, `fallen_knight` 11/15 |
| `revenant` | `39 / 45` (`87%`) | — | `fallen_knight` 14/15, `occultist` 14/15, `assassin` 11/15 |

## M5.5 — Metaphysical Depth

M5.5 weaves the cosmology directly into tactical play across every enemy family, ritual site, relic, Mask, and path out:

- **Complete Eight Chains Grammar & Subjugation Clock:** Every Dominion and grave-chain ability maps into `World.CHAIN_TAGS` (`chain_isolation` → `isolation`, `chain_fog` → `perception_fog`, `chain_debility` → `debility`, `chain_threat` → `dread`, `chain_indulgence` → `false_light`, `chain_omnipotence` → `exposure`, `chain_degradation` → `degradation`, `chain_trivial` → `demanded`, which halts passive resource recovery). Landing a chain advances `subjugation` toward `chain_limit()` (`SUBJUGATION_LIMIT := 6`), culminating in `entangled` (speed, evasion, and accuracy penalty) before stepping the clock back to half limit.
- **Metaphysical Interactions (Masks, Relics, False Light, Apotheosis, Two Ways):**
  - *Masks:* `nyx` cushions chain `subjugation` gain (`-1`), `lilith` blocks `chain_fog` (`perception_fog`), and `eris` prevents passive `subjugation` decay every `10` turns.
  - *Relics:* *Broken Halo*'s `halo_aegis` turns incoming chain statuses aside; *Severed Crown*'s `crown_decree` refuses `entangled`, and working the Crown clears existing `entangled` and resets `subjugation` to `0`.
  - *False Light & Apotheosis:* Active `false_light` cushions `subjugation` gain (`-1`), whereas `reckoning` (`+1`) and mid-to-high `apotheosis` (`4..7`, granting `sovereign_mark`: `+2` damage, `+1` accuracy, and `+1` chain gain) accelerate the Subjugation clock.
  - *Two Ways:* Sustained leaning (`|way_return - way_serpent| >= 2`) bestows `return_oriented` (`+2` `chain_limit()`, `+1` defense, `+4` max HP, `+15%` Radiant resist) or `serpents_seam` (`+8%` crit, `+1` evasion, `+15%` Void resist).
- **Divine Contracts & Lectern of Rites:** *Lecterns of Rites* (`contract_lectern`) in Spheres `2`, `4`, and `6` offer four oath-bound contracts (`contracts.json`: *The Fast*, *Vow of Poverty*, *The Taken Name*, *The Crown Taken*). Signing grants an active boon (`boon_*`) until the required `floors` are kept (or attested at a *Geometric Ritual Circle* for `-3` HP) to win permanent `reward_mods` and a Way increment; breaking the oath or forsaking strips the boon and inflicts `forsworn`.

### Measured Balance (M5.5 held-out soak, `tools/soak.gd --seeds=15 --salt=heldout`, `135` runs)

| Scope | Wins / Runs | Mean Turns | Notes |
|---|---:|---:|---|
| Overall | `110 / 135` (`81%`) | `718` | Eight Chains & Subjugation pressure tightened win rate (`Knight 29/45`, `Occultist 40/45`, `Assassin 41/45`) |
| `human` | `39 / 45` (`87%`) | — | `assassin` 14/15, `occultist` 14/15, `fallen_knight` 11/15 |
| `cambion` | `34 / 45` (`76%`) | — | `assassin` 14/15, `occultist` 13/15, `fallen_knight` 7/15 |
| `revenant` | `37 / 45` (`82%`) | — | `assassin` 13/15, `occultist` 13/15, `fallen_knight` 11/15 |

## M6.1 — The Atlas of Terra Tenebrae

M6.1 expands the seven linear Sphere floors into a 28-floor multi-region Atlas (`7` spine + `21` regional branches, sanctuaries, vaults, strongholds, and settlements; `2` branches per Sphere active per run via deterministic seed selection) plus bidirectional portals, `alt_down` cross-Sphere routes with Sphere Gates, and three regional terrain rules (`WATER_SHALLOW`, `SANCTUARY_FLOOR`, `IRON_GRATE`).

### Measured Balance (M6.1 held-out soak, `tools/soak.gd --seeds=15 --salt=heldout`, `135` runs)

| Scope | Wins / Runs | Mean Turns | Notes |
|---|---:|---:|---|
| Overall | `111 / 135` (`82%`) | `742` | Callings: `Knight 33/45`, `Occultist 40/45`, `Assassin 38/45` |
| `human` | `41 / 45` (`91%`) | — | `assassin` 15/15, `occultist` 14/15, `fallen_knight` 12/15 |
| `cambion` | `31 / 45` (`69%`) | — | `assassin` 10/15, `occultist` 12/15, `fallen_knight` 9/15 |
| `revenant` | `39 / 45` (`87%`) | — | `assassin` 13/15, `occultist` 14/15, `fallen_knight` 12/15 |

## M6.2 — The Inhabitants

M6.2 expands the bestiary to `76` archetypes across `10` families including `15` named bosses/guardians (`12` new regional bosses across spine and branch floors), `9` new tactical AI behaviors (`telegraph_slam`, `kite_ranged`, `ambusher`, `support_ward`, `support_rally`, `drain_resource`, `lay_hazard`, `pull_chain`, `protect_ally`, `exploit_status`), `4` additional elite mutations (`radiant`, `swift`, `vampiric`, `warded`), and multi-role room squad generation.

### Measured Balance (M6.2 held-out soak, `tools/soak.gd --seeds=15 --salt=heldout`, `135` runs)

| Scope | Wins / Runs | Mean Turns | Notes |
|---|---:|---:|---|
| Overall | `104 / 135` (`77%`) | `717` | Callings: `Knight 28/45`, `Occultist 40/45`, `Assassin 36/45` |
| `human` | `40 / 45` (`89%`) | — | `assassin` 14/15, `occultist` 15/15, `fallen_knight` 11/15 |
| `cambion` | `31 / 45` (`69%`) | — | `assassin` 12/15, `occultist` 12/15, `fallen_knight` 7/15 |
| `revenant` | `33 / 45` (`73%`) | — | `assassin` 10/15, `occultist` 13/15, `fallen_knight` 10/15 |

## M6.3 — Origins and Callings

M6.3 expands character creation to `8` origins (adding `ashborn`, `veilkin`, `ironbound_ward`, `unrecorded`, `penitent`) and `8` callings (adding `preliator_warden`, `tithe_marksman`, `rite_weaver`, `false_light_alchemist`, `ophite_binder`), `10` new traits, `104` talents across `24` trees (`13` per calling), `ward_sigil` + `snare` tactical features, and compact Android-readable origin/calling pills while reusing `stamina`/`resonance`/`poise`.

### Measured Balance (M6.3 held-out soak, `tools/soak.gd --seeds=2 --salt=heldout`, `128` runs)

| Scope | Wins / Runs | Mean Turns | Notes |
|---|---:|---:|---|
| Overall | `88 / 128` (`69%`) | `918` | All `64` origin×calling pairs sampled (`2` seeds each) |
| Callings | — | — | `Alchemist 15/16`, `Warden 14/16`, `Knight 12/16`, `Assassin 12/16`, `Arbalester 12/16`, `Occultist 11/16`, `Ophite Binder 9/16`, `Rite Cantor 3/16` |
| Origins | — | — | `human 13/16`, `ironbound_ward 12/16`, `unrecorded 12/16`, `ashborn 11/16`, `penitent 11/16`, `cambion 10/16`, `revenant 10/16`, `veilkin 9/16` |

## M6.4 — The Armory and Treasury

M6.4 expands equipment and utility breadth to `165` base items (`26` unique artifacts, `16` Work-vs-Transmute relics, `20` scrolls, `14` projectiles/bombs, `18` potions/poultices, `27` melee, `23` ranged/implements, `22` armor, `22` amulets, `3` keys), `46` procedural affixes, and `12` equipment sets (`subjugation_cap` + `mask_risk` build levers) while keeping existing rarity/BUC/identification rules intact and avoiding save-schema churn.

## M6.5 — People, Institutions and Allegiances

M6.5 populates Terra Tenebrae with `18` recurring characters across `8` two-minded institutions (no single good-versus-evil meter; backing one internal pole shifts standing with opposing members of that institution and alters service access, barter, healing, identification, Way attestations, and Subjugation relief).

## M6.6 — Threads Beneath the Record

M6.6 introduces `24` organic multi-stage threads (`8` drawn deterministically per run matching that seed's active Atlas branches). Threads emerge through NPC dialogue, regional thresholds, Relic draws, and Contracts—offering fulfillment, blood/barter sacrifice, explicit refusal (queuing delayed aftermath events), and abandonment consequences without a forced completionist quest log.

## M6.7 — Dungeon Variety and Emergent Encounters

M6.7 layers `10` composable interior room archetypes onto dungeon chambers (`pillared_hall`, `cross_vault`, `sanctuary_alcove`, `ambush_choke`, `ritual_chamber`, `flooded_cistern`, `archive_stacks`, `gauntlet_corridor`, `settlement_court`, `broken_cloister`) while preserving `100%` flood-fill connectivity, and seeds `4` emergent interactive encounter features (`rune_puzzle`, `abandoned_rite`, `sanctuary_hearth`, `echo_cache`) presenting resource, stealth, Subjugation, and knowledge trade-offs.

## M6.8 — Discovery, Codex and Run History

M6.8 tracks cross-run discovery and run outcomes offline in `user://codex.json` strictly separated from permadeath run saves (`user://run.save.json`). The Codex confers zero gameplay stats or RNG influence and never spoils unseen creatures, branches, items, or threads.

## M6.10 — Final M6 Validation & Telemetry (`--salt=m6_final_validation`)

M6.10 adds `tests/test_reachability.gd` (445 checks verifying zero dead content across all `28` floors, `76` monsters, `104` talents, `165` items, `12` sets, `18` NPCs, `8` factions, and `24` threads), wires `blind_mole_brute` into `tithe_road_tunnels`, adds `FloorMap.set_explored()`, documents `AutoPlayer` heuristics (fixed policy, never tuned to held-out salts), and records fresh held-out balance telemetry (`192` runs across all `64` origin×calling pairs × `3` seeds, `elapsed 497.6s`):

| Scope | Wins / Runs | Mean Turns | Notes |
|---|---:|---:|---|
| Overall | `144 / 192` (`75%`) | `870` | Telemetry: `avg_talents=7.16`, `avg_npcs=0.22`, `avg_threads_seen=0.64`, `branch_visits=0` (spine-direct bot pathing) |
| Origins (`24` each) | — | — | `ashborn 22/24`, `human 19/24`, `ironbound_ward 19/24`, `cambion 18/24`, `penitent 18/24`, `revenant 17/24`, `unrecorded 16/24`, `veilkin 15/24` |
| Callings (`24` each) | — | — | `Alchemist 22/24`, `Occultist 21/24`, `Warden 21/24`, `Assassin 19/24`, `Knight 18/24`, `Arbalester 17/24`, `Ophite Binder 16/24`, `Rite Cantor 10/24` |
| Top Mortalities | — | — | `d2 The Vault Enumerator` (`11`), `d4 ossuary wight` (`4`), `d3 Choir Cantor Prime` (`3`) |

## M7 — The Refinement Pass

Principle: complexity earns its place through meaningful decisions. Evidence is bot play on dev seeds (salt `m7dev`) plus one fresh validation salt; it is not human play. Every change and every no-change verdict is in `balance/CHANGES.md`.

| Change | Value | Evidence |
|---|---|---|
| Veil-Touched base HP, radiant resist | 3 to 5, -25 to -10 | same-seed A/B 56% to 61%; controls identical |
| Unrecorded base HP | 3 to 4 | 66% to 68% (within noise) |

Descent profiles (`content/core/difficulty.json`, names provisional). They change encounter and resource generation only: no stat multipliers, permadeath identical, Exile is neutral and generates what earlier versions did.

| Profile | Foes | Group % | Elites | Items | Healing weight | Start salves |
|---|---:|---:|---:|---:|---:|---:|
| Initiate | -1 | 55 | -1 | +1 | 160% | +1 |
| Exile | 0 | 75 | 0 | 0 | 100% | 0 |
| Adversary | +1 | 85 | +1 | 0 | 100% | 0 |
| Sovereign | +2 | 90 | +1 | -1 | 70% | -1 |

Same seeds (192 runs each, bot play): Initiate 81%, Exile 75%, Adversary 70%, Sovereign 67%; deaths 19, 18, 26, 34. Only the ends are separated from each other.

Fresh validation (`m7_final_validation`, Exile, 512 runs, four policies): 369 won (72.1%), 52 died, 91 hit the action cap. Lowest origin Veil-Touched 35/64; lowest callings Occultist and Assassin, mostly from capped runs rather than deaths. Not comparable with the M6.10 75% (different policy mix). The salt is spent and nothing was tuned against it. See `docs/M7_REPORT.md`.

## M8 — The Incarnation Pass

M8 transforms the M7 alpha into an offline, accessible, visually coherent occult-medieval roguelike while keeping gameplay rules, probabilities, and `SAVE_VERSION := 12` untouched:

- **Visual Identity & Dual Presentation (`docs/ART_DIRECTION.md`, `src/ui/map_view.gd`):** Establishes the Gnostic subterranean aesthetic across all Seven Spheres (`32x32` environmental tilesets, entity silhouettes, emblems, and 16×16 icons) in full parity with Classic Glyph mode. Non-color signifiers (hostile brackets, NPC diamond, elite crown, boss aureole, HP micro-bars, hazard tiling) and Deuteranopia/Protanopia/Tritanopia + High-Contrast transforms preserve tactical readability without color reliance.
- **Bot Resolution & Pure Identity Telemetry (`m8_final_check`, dev salt, 32 runs):** Resolving M7 bot navigation stalls and adding Relic Work coverage in `PolicyPlayer` yielded `0` unfinished runs on `explorer` (`8/8`), `narrative` (`8/8`), and `specialist` (`8/8`), with `baseline` (`AutoPlayer`) at `6/8` won (`1` death, `1` action-capped). Sphere identity telemetry confirmed distinct elemental, pressure, and tactical signatures across Spheres 1–7 (`Sun` radiant peak `432`, `Mars` fire + `sundered`, `Jupiter` `hexed` + decrees, `Saturn` cold/void), alongside `229` Relic Work + `32` Transmute events.
- **Audio, Motion & Narrative Framing:** Adds restrained VFX (`VfxLayer`), 6-bus offline SFX + Sphere ambience (`AudioManager`), 16 placeholder liturgical soundtrack contexts ready for VENEFICA LUX stem swap, and non-blocking `loc_key`-indexed narrative banners respecting Canon/Proposed tags. Human playtest rounds (`docs/PLAYTEST.md`) and balance profile finalization remain open prior to release. See `docs/M8_REPORT.md`.



## M9.6 — Final Gameplay Integrity (`m9dev_*`, `m9_rc1_validation`)

Without altering M7 gameplay math or `SAVE_VERSION := 12`, M9.6 verified M8.0's pathing/Relic-Work fixes and profile separation across `384` dev runs (`m9dev_prof_{initiate,exile,adversary,sovereign}` and `m9dev_matrix`) and a fresh `256`-run held-out validation soak (`salt=m9_rc1_validation`, `v9_rc1_exile`):

- **Profile separation (`m9dev_profiles`, 32 runs each):** Initiate `24/32` (`75.0%`, 8 dead, 0 capped) -> Exile `22/32` (`68.8%`, 9 dead, 1 capped) -> Adversary `21/32` (`65.6%`, 11 dead, 0 capped) -> Sovereign `18/32` (`56.2%`, 11 dead, 3 capped).
- **Held-out validation (`m9_rc1_validation`, Exile, 256 runs):** `219` won (`85.5%`), `35` died (`13.7%`), `2` hit action cap (`0.8%`, both on `baseline`; `0` capped across all `192` `explorer`/`narrative`/`specialist` runs). Veil-Touched won `25/32` (`78.1%`) vs Human `26/32` (`81.2%`); all `86/86` monsters killed, `28/28` floors visited, `24/24` threads accepted, all four victory endings reached, `1,534` Relic Work + `246` Transmute uses.
- **No tuning without human playtest:** No speculative numerical rebalance was applied against validation seeds; Depth 2 `The Vault Enumerator` spikes in dev (`10` kills) and early `occultist`/`ophite_binder` vulnerability remain flagged for human playtesting in `docs/PLAYTEST.md`. See `balance/CHANGES.md`.

## Difficulty Pass — Enemy Intelligence & Encounter Composition (2026-12-17)

No stat inflation: no monster HP/damage/accuracy tables changed, no save-shape change (`SAVE_VERSION` untouched; new AI state lives in existing actor `flags`). Pressure comes from decisions. Bot-play evidence only (Exile, dev salt `diffpass_dev`, 128 runs: 64 pairs x `baseline`/`specialist` x 1 seed; held-out confirmation on claimed salt `diffpass_validation`, same shape). Details and every verdict in `balance/CHANGES.md` section 7.

| Run set | Wins | Specialist | Baseline | D2 Vault Enumerator deaths |
|---|---:|---:|---:|---:|
| HEAD `1f99395` (dev) | 81/128 (63.3%) | 64.1% | 62.5% | 6 |
| Pre-existing uncommitted AI draft (dev) | 57/128 (44.5%) | 43.8% | 45.3% | 14 |
| This pass (dev) | 63/128 (49.2%) | 53.1% | 45.3% | 7 |
| This pass (held-out `diffpass_validation`) | 59/128 (46.1%) | 53.1% | 39.1% | 5 |

Changes: boss phase 2 at <=50% HP for named bosses at depth >= 3 (telegraphed log/event, cleanses sundered/bleeding/chilled, +10 speed, +1 damage, specials ready sooner); adaptive ward on those bosses only (2 adaptations max, +25% resist per 3rd consecutive same-type hit, cap 75, type-switch resets); kiting prefers firing lanes (LOS-weighted retreat) and ranged foes sidestep around pillars to open a shot; fast/pounce/ambush foes break equal-distance approach ties away from allies (flanking); support ward/rally pick the neediest ally (boss > elite > injured, cleanses one negative status); elemental combos prioritised (cinder vs chilled, grave-chill vs burning); elite mutations gain a second synergistic special; same-room squads from depth 3 compose complementary roles (ranged screened by frontline, support guarded, frontline backed by ranged — weights preserved within role, counts unchanged); elite distribution ramps 1 (D2-D3) / 2 (D4-D6) / 3 (D7) plus profile delta. The Serpent's Recurver is unchanged: its answers are LOS denial/sidestepping, frontline screens, and the capped, logged adaptive ward — not immunity.

## RC2 — Usability, Audio & Stability Pass (`v1.0.0-rc.2`)

Following initial human smoke testing on `v1.0.0-rc.1`, RC2 addressed player-facing usability, audio fatigue, and layout reliability defects while leaving M7/M9.6 simulation rules, RNG determinism, and `SAVE_VERSION := 12` completely untouched:

- **Quiet-by-Default Exploration Audio (`RC2-P1-1`, `RC2-P1-2`):** Disabled ordinary movement footsteps by default (`GameSettings.footstep_sounds := false`) with an independent persistent toggle in Settings (`-6.0 dB`, silenced during rest/travel/auto-explore) and a `MAX_SFX_PER_BATCH := 3` cap, preserving combat, discovery, Relic, UI, ambience, and narrative feedback.
- **Permanent Movement-Control Accessibility (`RC2-P0-1`, `RC2-P1-5`..`RC2-P1-8`):** Prevented HUD overflow and scroll push-off on Android/mobile viewports via logical safe-area scaling, rotation-aware layout rebuilds (`_on_viewport_resized`), floating portrait `Stats ▾` drawer, landscape `ScrollContainer` above a pinned 3×3 D-pad verified up to `1.75×` text scale (`480x800`–`2340x1080`), mobile `1.5×` default zoom + `Fit` non-destructive recenter, focus-loss press/auto-travel cancellation, 2-row wrapping Inventory, and fixed `[▲]`/`[▼]` mixed-tradeoff comparison indicators.
- **Adversarial & Regression Proof:** Backed by `tests/test_rc2_stability.gd` and `tools/ui_rc2_adversarial.gd` inside `./tools/verify.sh` (`221/221` tests passing; `docs/RC2_DEFECT_REGISTER.md`, `docs/RC2_REPORT.md`).

## Post-RC2 UX, Controls, Explainability & Soundtrack (`main`)

- **DCSS & Modern WASD Ergonomics (`Assist`, `GameSettings`):** Added switchable `DCSS / Vi` and `Modern WASD` control presets alongside `Tab` cautious Auto-Fight (`<35%` HP and impairment guardrails), `Shift+Dir` corridor running, `Q` Quick-Use healing, `D` Quick-Drop, `Shift+O` Atlas (`O` Explore), `?` Controls & Legend Help, `Ctrl+L` log filter cycling, `Look` target cycling/travel, `a`–`p` overlay list hotkeys, and live keycap badges on tactical and modal buttons.
- **Universal "Explain Everything" Policy (`Explain`, `TooltipLayer`):** Every interactive widget, vital bar, stat/resistance chip, Visible Threats row, explored map tile, creation choice, Setting, Pack item, and Talent surfaces concrete mechanical descriptions and bound keycaps via hover tooltip or keyboard-focus bar.
- **Docked Desktop Hierarchy & Sanctuary Soundtrack:** Docked the click-to-travel minimap in the desktop right sidebar alongside a live Visible Threats roster and log filter pills while preserving RC2's mobile touch docks; integrated all `16` owner-generated Google Flow Music (Lyria 4) liturgical context stems (`approved_flow_lyria`) with Sanctuary region music transitions (`231/231` tests, `5149` checks).

## Cosmology Expansion & Alchemist/Assassin Tuning (`SAVE_VERSION := 13`, 2026-12-20)

- **Living Mythology Expansion:** Added data-driven `entities` (46), `super_mobs` (12), `divine_factions` (8), and `legendary_artifacts` (18) in `content/core/`, deterministic epoch simulation in `src/sim/cosmology.gd`, divine favor/disfavor/rivals/miracles, active floor threat mutations, boss-tagged super-mob aspects dropping linked artifacts, and zero-spoiler `Codex` tabs (`Pantheon`, `World`, `Artifacts`).
- **Balance Adjustments (`classes.json`, `world.gd`, `traits.gd`):**
  - `false_light_alchemist`: `hp 13 → 11`, removed 1 starting `cinder_flask`, `alchemical_potency` `+20% / -6 Reckoning → +10% / -4 Reckoning`.
  - `assassin`: `hp 12 → 14`, `accuracy 1 → 2`, `evasion 1 → 2`, added starting `scroll_of_phase_step`.
- **Held-out Tactical Soak (`heldout_cosmo_v1`, 128 runs, `baseline+tactical`, 2 seeds × 64 pairs):**

| Run set | Overall wins | `false_light_alchemist` | `assassin` | `ophite_binder` | `occultist` | `rite_weaver` | `fallen_knight` | `preliator_warden` | `tithe_marksman` |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Prior `lethality_v1` (post-`0ad24e0`) | 39/128 (30%) | 12/16 (75%) | 0/16 (0%) | 6/16 (38%) | 6/16 (38%) | 5/16 (31%) | 4/16 (25%) | 4/16 (25%) | 2/16 (12%) |
| `heldout_cosmo_v1` (this pass) | 31/128 (24%, CI 18–32%) | 7/16 (44%) | 0/16 (0%) | 9/16 (56%) | 5/16 (31%) | 4/16 (25%) | 2/16 (12%) | 2/16 (12%) | 2/16 (12%) |

- **Follow-up note:** `false_light_alchemist` settled into a healthy band (`75% → 44%`). `assassin` stayed `0/16` primarily due to `AutoPlayer.tactical` casting only `12` total talents across 16 runs (leaving `flurry`, `shadow_step`, `fade_to_ash`, and `crippling_shot` unused) and `void` damage bypassing armor (`40,089` dealt vs `25,653` physical). Recommended follow-up: teach `AutoPlayer.tactical` to use melee/assassin active talents before making further Assassin stat changes.
