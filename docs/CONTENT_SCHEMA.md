# Content schema (version 1)

All game content is JSON under a pack directory. The core pack is `content/core/`. The authoritative definition is `src/content/schema.gd`. `tests/test_content.gd` fails if this document stops naming any field or trait listed there.

## File shape

```json
{"schema": "<kind>", "version": 1, "entries": [ { "id": "...", ... } ]}
```

- `schema` is one of the kinds below. `version` must be `1`.
- Ids are lowercase snake_case, unique within a file, and stable: saves and other content refer to them.
- Packs load in order (core first). A later pack that reuses an id replaces the earlier entry, with a warning.
- Unknown fields are ignored with a warning. Every error names the file, entry and field, and validation reports all of them in one pass.
- Packs are data only. There is no scripting in content. A behaviour that needs code is a trait (see below).

## Field types

| Type | Meaning |
|---|---|
| id | lowercase snake_case |
| string | non-empty string |
| text | any string |
| int / number / bool | whole number / any number / true or false |
| dice | `NdS`, `NdS+B`, `NdS-B` or a flat `B` (for example `1d6+1`) |
| glyph | exactly one character |
| color | `#rrggbb` |
| enum | one of the listed values |
| ref:kind | an id defined in that kind |
| list:type | array of that type |
| mods | object of modifier stat → int. Stats: might, agility, will, max_hp, accuracy, evasion, defense, damage, crit, speed, sight |
| attrs | object of attribute → int. Attributes: might, agility, will |
| resists | object of damage type → int (`-100..100`). Types: physical, fire, cold, radiant, void |
| table:kind | non-empty array of `{"id": ref, "weight": int > 0}` |
| trait | a trait implemented in `src/sim/traits.gd` |

## statuses

| Field | Type | Req | Notes |
|---|---|---|---|
| `id` | id | yes | |
| `name` | string | yes | |
| `description` | text | yes | |
| `duration` | int ≥ 1 | yes | turns of the bearer |
| `mods` | mods | no | applied while active |
| `resists` | resists | no | percentage resistances/vulnerabilities while active |
| `regen` | int | no | HP healed or drained at the start of each of the bearer's turns |
| `damage_type` | enum: physical, fire, cold, radiant, void | no | damage type used by negative `regen` ticks |
| `on_expire` | ref:statuses | no | status applied when this one ends |
| `color` | color | no | UI tint |

## items

| Field | Type | Req | Notes |
|---|---|---|---|
| `id` | id | yes | |
| `name` | string | yes | |
| `glyph` | glyph | yes | |
| `color` | color | yes | |
| `kind` | enum: weapon, ranged, armor, amulet, consumable, relic, key | yes | slot or use |
| `description` | text | yes | |
| `damage` | dice | weapon / ranged / projectile | damage dice |
| `range` | int ≥ 1 | ranged / projectile / scroll | targeting range in tiles |
| `damage_type` | enum: physical, fire, cold, radiant, void | no | damage type dealt |
| `aoe_radius` | int ≥ 0 | no | splash radius for thrown flasks |
| `accuracy` | int | no | weapon/ranged accuracy bonus |
| `crit` | int | no | weapon/ranged crit chance bonus, % |
| `defense` | int | armor | |
| `evasion` | int | no | armor evasion bonus (may be negative) |
| `mods` | mods | amulet | applied while equipped |
| `resists` | resists | no | percentage resistances while equipped |
| `rarity` | enum: common, uncommon, rare, artifact | no | item rarity tier (default `common`) |
| `set_id` | string | no | equipment set identifier |
| `effect` | enum: heal, status, projectile, scroll | consumable | |
| `heal` | dice | if effect heal | |
| `status` | ref:statuses | if effect status / optional on weapon/projectile | |
| `spell` | string | if effect scroll | scroll spell effect key |
| `stackable` | bool | no | identical items share one inventory slot |
| `work_status` | ref:statuses | relic | status granted when worked |
| `work_cost_hp` | int ≥ 0 | no | HP paid to work the relic |
| `work_desc` | text | relic | summary of the work effect |
| `transmute_mods` | mods | relic | permanent stat changes when transmuted |
| `transmute_desc` | text | relic | summary of the transmute effect |

## species

| Field | Type | Req | Notes |
|---|---|---|---|
| `id`, `name`, `description` | | yes | |
| `attributes` | attrs | yes | added to the class's |
| `hp` | int | yes | added to the class's starting HP |
| `hp_per_level` | int | yes | added to the class's per-level HP |
| `xp_mult` | number | no | multiplier on XP gained (default 1) |
| `heal_mult` | number | no | multiplier on healing from items (default 1) |
| `mods` | mods | no | permanent |
| `resists` | resists | no | innate elemental/metaphysical resistances |
| `traits` | list:trait | no | |

## classes

| Field | Type | Req | Notes |
|---|---|---|---|
| `id`, `name`, `description` | | yes | |
| `attributes` | attrs | yes | |
| `hp` | int ≥ 1 | yes | |
| `hp_per_level` | int ≥ 0 | yes | |
| `accuracy`, `evasion` | int | no | base bonuses |
| `starting_equipment` | list:ref:items | yes | equipped at start |
| `starting_items` | list:ref:items | no | carried at start |
| `resource` | enum: stamina, resonance, poise | no | class ability resource |
| `traits` | list:trait | no | |
| `signature_tree` | string | no | the talent tree the calling is built around; must match a tree of this calling's talents; drives the first-talent hint |

## talents

| Field | Type | Req | Notes |
|---|---|---|---|
| `id` | id | yes | |
| `name` | string | yes | |
| `class_id` | ref:classes | yes | calling that owns this talent |
| `tree` | string | yes | talent tree name |
| `tier` | int ≥ 1 | yes | 1..3 (tier 2 requires level 3+, tier 3 requires level 6+) |
| `kind` | enum: passive, active | yes | |
| `max_rank` | int ≥ 1 | yes | |
| `prereq` | ref:talents | no | prerequisite talent |
| `cost` | int ≥ 0 | no | resource cost for active abilities |
| `cooldown` | int ≥ 0 | no | cooldown in turns |
| `range` | int ≥ 0 | no | target range in tiles |
| `damage_type` | enum: physical, fire, cold, radiant, void | no | damage type dealt |
| `targeting` | enum: self, enemy, tile | no | UI targeting mode |
| `description` | text | yes | |
| `mods` | mods | no | passive stat modifiers per rank |
| `effect` | string | no | active/passive rule key |

## difficulty

Run profiles (M7.8). A profile changes encounter and resource generation only: it never scales a creature's or the player's stats, and permadeath is identical in every profile. `exile` is the current balance and must exist; its values are neutral, so an Exile run generates exactly what earlier versions generated. The chosen profile id is stored in the save (`SAVE_VERSION` 12) and in the run history. Profile names are provisional pending owner review.

| Field | Type | Req | Notes |
|---|---|---|---|
| `id`, `name`, `description` | | yes | |
| `order` | int ≥ 0 | yes | display order, easiest first |
| `monsters_delta` | int | no | added to both ends of each floor's monster count (floor minimum 1) |
| `group_pct` | int ≥ 0 | no | percent chance a spawn joins the previous room's squad (neutral 75) |
| `elite_delta` | int | no | added to the elite count on floors of depth 2 and deeper (never below 0) |
| `items_delta` | int | no | added to both ends of each floor's item count (floor minimum 1) |
| `heal_weight_pct` | int ≥ 1 | no | percent scaling of healing-item weights in floor loot tables (neutral 100) |
| `start_salves` | int | no | healing salves added to (or removed from) the starting pack |

## contracts

Divine contracts (rites of the Two Ways). One may be held at a time; the oath is enforced by code (`src/sim/world.gd`).

| Field | Type | Req | Notes |
|---|---|---|---|
| `id`, `name`, `description` | | yes | |
| `way` | enum: serpent, return | yes | which Way's tally rises when the contract is fulfilled |
| `oath` | enum: no_healing_items, light_pack, no_return_rites, no_by_name | yes | the restriction; breaking it voids the contract |
| `oath_text` | text | yes | player-facing oath summary |
| `boon_status` | ref:statuses | yes | status held while the contract is active |
| `reward_mods` | mods | yes | permanent stat changes on fulfilment |
| `floors` | int ≥ 1 | yes | new floors descended with the oath intact to fulfil it |
| `apotheosis` | int | no | change to Apotheosis when signed |

## factions

| Field | Type | Req | Notes |
|---|---|---|---|
| `id`, `name`, `description` | | yes | |
| `pole_a`, `pole_a_label` | id, string | yes | first internal division within the institution |
| `pole_b`, `pole_b_label` | id, string | yes | competing internal division within the institution |
| `provenance` | enum: canon, canon_derived, interpretation, proposed | yes | canon status tag |

## npcs

| Field | Type | Req | Notes |
|---|---|---|---|
| `id`, `name` | | yes | |
| `role` | string | yes | title or calling (e.g. Stitcher, Marshal) |
| `faction` | ref:factions | yes | institution the character navigates |
| `faction_pole` | id | yes | matches `pole_a` or `pole_b` of `faction` |
| `floors` | list:ref:floors | yes | Spine or branch floors where they may appear |
| `greeting` | text | yes | contextual dialogue line |
| `service` | enum: repair_curse, bless_gear, identify_rumor, barter_gear, heal_shelter, reduce_chains, contract_aid, attest_way | yes | deterministic encounter service |
| `provenance` | enum: canon, canon_derived, interpretation, proposed | yes | canon status tag |

## threads

| Field | Type | Req | Notes |
|---|---|---|---|
| `id`, `name`, `description` | | yes | |
| `lead_text` | text | yes | prompt shown when the thread surfaces |
| `trigger_kind` | enum: npc, floor, boss, relic, contract | yes | what surfaces the thread in play |
| `trigger_ref` | string | yes | triggering entity id or `"any"` |
| `faction` | ref:factions | yes | institution entangled in the thread |
| `npc_id` | ref:npcs | yes | recurring figure tied to the thread |
| `goal_kind` | enum: visit_floor, kill_monster, npc_talk, work_relic, transmute_relic, attest_contract, sacrifice_hp | yes | resolution condition (or barter/sacrifice/refusal alternative) |
| `goal_ref` | string | yes | target id or `"any"` |
| `delay_turns` | int ≥ 0 | yes | turns before delayed aftermath fires |
| `reward_kind` | enum: stat_point, talent_point, heal_vigor, loot_magic, reduce_chains, way_return, way_serpent, faction_pole | yes | reward when fulfilled |
| `refusal_effect` | enum: standing_drop, subjugation_spike, faction_shift, ambush_alert, curse_mark | yes | consequence on refusal or abandonment |
| `provenance` | enum: canon, canon_derived, interpretation, proposed | yes | canon status tag |

## monsters

Monster `tags` that drive the Eight Chains grammar: `chain_isolation`, `chain_fog`, `chain_debility`, `chain_threat`, `chain_indulgence`, `chain_omnipotence`, `chain_degradation`, `chain_trivial`. Each hit on the player may apply that chain; every chain advances the Subjugation clock.

| Field | Type | Req | Notes |
|---|---|---|---|
| `id`, `name`, `description` | | yes | |
| `glyph`, `color` | | yes | |
| `hp` | int ≥ 1 | yes | |
| `damage` | dice | yes | |
| `damage_type` | enum: physical, fire, cold, radiant, void | no | melee damage type |
| `ranged_damage` | dice | no | ranged/special attack damage dice |
| `ranged_range` | int ≥ 1 | no | ranged/special attack max range |
| `accuracy`, `evasion`, `defense` | int | yes | |
| `speed` | int ≥ 10 | yes | 100 is normal; higher acts more often |
| `xp` | int ≥ 0 | yes | awarded on kill |
| `perception` | int ≥ 1 | yes | distance at which it can notice a visible player |
| `resists` | resists | no | percentage resistances/vulnerabilities |
| `specials` | list:string | no | special ability keys |
| `tags` | list:string | no | free-form (for example `undead`, `guardian`, `boss`) |
| `unique` | bool | no | at most one per floor plan |

## floors

| Field | Type | Req | Notes |
|---|---|---|---|
| `id`, `name`, `description` | | yes | |
| `depth` | int ≥ 1 | yes | Sphere depth (`1..N`); spine floors form an unbroken `1..N` sequence |
| `sphere` | string | no | Sphere name (Moon..Saturn) |
| `region_kind` | enum: spine, branch, sanctuary, vault, stronghold, settlement | no | defaults to `spine` |
| `branch` | string | no | optional branch family display name |
| `hazard` | enum: none, ash_ember, rime_ice, miasma, solar_glare | no | regional hazard tile override |
| `terrain` | enum: standard, water, sanctuary, iron_grate | no | regional floor terrain feature |
| `parent` | ref:floors | no | parent floor id (required for non-spine branches) |
| `alt_down` | ref:floors | no | optional deeper alternate route floor id |
| `sites` | list:string | no | optional ecology site keys (`altar`, `shrine`, `ritual_circle`, `vault_gate`, `merchant`, `contract_lectern`, `challenge`) |
| `provenance` | enum: canon, canon_derived, interpretation, proposed | no | lore provenance tag |
| `width` ≥ 20, `height` ≥ 15 | int | yes | map size |
| `rooms_min`, `rooms_max` | int ≥ 2 | yes | |
| `monsters_min`, `monsters_max` | int ≥ 0 | yes | |
| `items_min`, `items_max` | int ≥ 0 | yes | |
| `monster_table` | table:monsters | yes | |
| `item_table` | table:items | yes | |
| `exit` | enum: stairs, sealed_door, branch_end | yes | the deepest spine floor must be `sealed_door` |
| `guardian` | ref:monsters | if sealed_door | killing it opens the door; stepping through wins |
| `boss` | ref:monsters | no | optional Sphere/regional boss spawned near exit |

## entities

| Field | Type | Req | Notes |
|---|---|---|---|
| `id`, `name` | | yes | unique lowercase snake_case id and display name |
| `titles` | list:string | yes | epithets and historical titles |
| `tradition` | string | yes | documented public-domain tradition or original game tradition |
| `category` | enum: primordial, god, archon, demigod, titan, legendary, civilization | yes | cosmological classification (not a strict combat rank) |
| `domain` | string | yes | primary sphere of influence |
| `alignment_note` | text | no | nuanced disposition/tension note |
| `personality` | string | yes | demeanor and interaction register |
| `intelligence` | enum: alien, ancient, cunning, calculating, serene, wrathful, collective | yes | reasoning style |
| `powers` | list:string | yes | thematic and mechanical abilities |
| `resists` | resists | no | elemental/metaphysical resistances |
| `relationships` | list:string | no | structured `kind:entity_id` links (`rival:...`, `ally:...`, `kin:...`, `bound_by:...`) |
| `goals` | list:string | yes | autonomous agendas |
| `history` | text | yes | lore and origin record |
| `status` | enum: active, dormant, sealed, imprisoned, wandering, mythic, slain, ascended | yes | starting cosmological state |
| `location` | string | yes | cosmological or regional location |
| `faction` | string | no | linked divine faction id |
| `artifacts` | list:string | no | linked legendary artifact ids |
| `encounter_mode` | enum: direct, manifestation, mythic, vision | yes | how players may encounter this entity |
| `spheres` | list:int | no | Spheres where signs/manifestations appear |
| `boon_status` | ref:statuses | no | status granted by high favor/blessing |
| `curse_status` | ref:statuses | no | status inflicted by disfavor/taboo violation |
| `provenance` | enum: public_domain_myth, canon, canon_derived, interpretation, proposed | yes | source classification |
| `source_note` | text | yes | attribution distinguishing historical tradition from game interpretation |

## super_mobs

| Field | Type | Req | Notes |
|---|---|---|---|
| `id`, `name`, `title`, `description` | | yes | unique world-entity identity |
| `glyph`, `color` | | yes | ASCII/tile presentation marker |
| `category` | enum: dragon, civilization, fungal_intelligence, giant, lich_sovereign, machine, elemental_mountain, serpent, leviathan, hydra | yes | ecological archetype |
| `omen_text` | text | yes | indirect evidence shown before meeting the entity |
| `spheres` | list:int | yes | Spheres where territory/migration occurs |
| `initial_state` | enum: dormant, roaming, hunting, building, assimilating, feuding, sealed | yes | starting autonomous behavioral state |
| `goal` | string | yes | long-term drive |
| `rival_id` | string | no | competing super-mob or entity id |
| `offspring_monster` | ref:monsters | no | monster spawned as retinue/descendants |
| `aura_hazard` | enum: none, ash_ember, rime_ice, miasma, solar_glare | no | regional terrain evidence |
| `powers` | list:string | yes | notable world-level abilities |
| `artifact_id` | string | no | associated legendary artifact id |
| `encounter_modes` | list:string | yes | supported interaction modes (`negotiate`, `bargain`, `investigate`, `ritual`, `retreat`, `challenge`, `worship`) |
| `avatar_monster` | ref:monsters | no | combat manifestation template if challenged |
| `provenance` | enum: public_domain_myth, canon, canon_derived, interpretation, proposed | yes | source classification |

## divine_factions

| Field | Type | Req | Notes |
|---|---|---|---|
| `id`, `name`, `description` | | yes | supernatural order, cult, or archonic court |
| `deity_ids` | list:string | yes | patron or central entity ids |
| `rival_factions` | list:string | no | opposing divine faction ids |
| `domains` | list:string | yes | theological/cosmic focus |
| `tenets` | list:string | yes | core beliefs or practices |
| `temple_spheres` | list:int | yes | Spheres hosting temples/shrines |
| `interpretation_note` | text | yes | how this cult interprets (or diverges around) its patron |
| `provenance` | enum: public_domain_myth, canon, canon_derived, interpretation, proposed | yes | source classification |

## legendary_artifacts

| Field | Type | Req | Notes |
|---|---|---|---|
| `id`, `name`, `description`, `history` | | yes | unique relic identity and historical record |
| `glyph`, `color` | | yes | ASCII/tile presentation marker |
| `entity_id` | string | no | associated entity or civilization id |
| `item_template` | ref:items | no | playable item template granted when acquired |
| `unique_in_world` | bool | yes | whether only one exists per world |
| `domain_effect` | string | yes | special systemic/regional effect tag |
| `cost_desc` | text | yes | price, curse, or obligation of holding it |
| `mods` | mods | no | bonus stat modifiers when awakened/claimed |
| `favor_delta` | int | no | favor shift with the associated entity |
| `faction_shift` | string | no | faction influence shift tag |
| `initial_status` | enum: lost, held_entity, sealed, rumored | yes | starting world possession status |
| `spheres` | list:int | yes | Spheres linked to recovery/rumors |
| `provenance` | enum: public_domain_myth, canon, canon_derived, interpretation, proposed | yes | source classification |

## Traits

Traits are behaviour implemented in code. Content may only name these:

- `sneak_attack`: attacks on an unaware monster always hit, with +50% crit chance.
- `iron_oath`: +2 defense while below half HP.
- `soul_siphon`: heal 1 + half Will on each kill.
- `deathless`: once per floor, a killing blow leaves you at 1 HP.
- `infernal_blood`: your blows ignore 1 point of defense.
- `mask_stances`: wear the Masks as stances (Bare Face, Nyx, Eris, Lilith), switching for 1 turn.
- `adaptable`: starts with +1 attribute point and gains a bonus talent point at levels 4 and 7.
- `cinder_born`: immune to embers; burning mends +1 HP/turn and fire blows deal +1 damage.
- `liminal_sight`: immune to Monopolized Sight and passively spots hidden traps and secret doors.
- `ledger_forged`: immune to Pinned and +1 Subjugation threshold.
- `unfiled`: hostile attacks lose 10% hit chance and unaware foes notice 20% less easily.
- `penance_vigor`: working a Relic or taking a Chain restores +2 resource and +1 HP.
- `bulwark_stance`: reduces ranged/special damage by 25% while Braced or waiting and adds +1 defense while Braced.
- `steady_aim`: ranged weapons and thrown projectiles gain +2 accuracy, +1 range, and pierce 2 defense.
- `ritual_cadence`: scrolls and dungeon rites restore +4 Resonance and grant Braced.
- `alchemical_potency`: healing items and thrown flasks gain +10% potency and Reckoning fades 4 turns sooner.
- `chain_binder`: debuffing active talents reduce Subjugation by 1.
