# M7 soak summary (256 runs)

## Policies

| policy | n | win | mean depth | mean level | mean turns |
|---|---|---|---|---|---|
| baseline | 128 | 12.5% | 3.77 | 4.9 | 587 |
| specialist | 128 | 18.8% | 4.25 | 5.5 | 563 |

## Calling x policy (win rate, n)

| calling | baseline | specialist |
|---|---|---|
| assassin | 19% (16) | 12% (16) |
| fallen_knight | 0% (16) | 0% (16) |
| false_light_alchemist | 31% (16) | 88% (16) |
| occultist | 25% (16) | 0% (16) |
| ophite_binder | 6% (16) | 12% (16) |
| preliator_warden | 12% (16) | 0% (16) |
| rite_weaver | 0% (16) | 25% (16) |
| tithe_marksman | 6% (16) | 12% (16) |

## Deaths (non-random)

- d3 Choir Cantor Prime: 35
- d2 The Vault Enumerator: 26
- d5 Iron Auditor: 19
- d4 gilded idol: 14
- d4 Noonday Cantor Vael: 12
- d5 pendulum ward: 8
- d2 confessor hound: 7
- d4 processional lancer: 6
- d2 bleeding: 5
- d3 ghoul: 4
- d7 Preliator Sentinel: 4
- d3 penance flagellant: 4
- d6 Lord Decreetory Octavius: 3
- d4 ossuary wight: 3
- d3 brass chorister: 3
- d3 false-sun wisp: 3
- d6 Tithe Inquisitor: 2
- d3 bleeding: 2
- d4 Apostate gilded idol: 2
- d5 Tithe Inquisitor: 2

Classification: {"attrition":94,"false_light_window":38,"healing_unused_or_too_slow":29,"no_healing_available":45,"underlevelled":7}

Deaths by depth: {"d1":1,"d2":57,"d3":60,"d4":48,"d5":33,"d6":8,"d7":6}

Victories (policy|ending): {"baseline|serpent":12,"baseline|unwritten":4,"specialist|return":3,"specialist|serpent":4,"specialist|unwritten":17}

## Coverage

- talents_learned: 58/104
- talents_used: 36/104
- monsters_killed: 38/86
- floors_visited: 7/28
- threads_accepted: 10/24
- monsters never killed: alley_rat_matriarch, apostate_knight, archivist_severin, ash_reliquary, back_court_rat_king, binder_malakor, blind_mole_brute, blinded_witness, bond_wraith, bone_hoarder, brass_automaton, censer_elemental, chapel_penitent_warden, cistern_eel, commander_voss, crux_halberdier, ember_beetle, forge_warden_cyrus, furnace_drake, garrison_crossbowman, geometry_spider, glare_moth, grate_skitterer, heresy_tracker, jailer_of_the_seventh, kiln_brazen, ledger_wyrm, margin_stalker, marrow_leech, marshal_krell, master_smelter_prosay, miasma_spore, mire_lurker, noonday_echo, oath_debtor, ophite_construct, pact_serpent, prism_lynx, rime_slime, runaway_almoner, seal_golem, sealer_captain, seepage_toad, sepulcher_shade, tithe_homunculus, tomb_siren, unsealed_scribe, void_moth
- active talents never used: cleanse_vapor, defiant_decree, erasure_seal, execution_bolt, fade_to_ash, flurry, margin_collapse, null_litany, ophite_ward, philosophers_loan, pinning_volley, quiet_absolution, radiant_rebuke, rite_blink, shadow_step, siege_breaker, slip_the_margin, solar_distillate, transmute_pain, twin_quarrel, unbroken_wall, unmake_record, unwork_chains, unyielding_march, vault_step, void_tether

Mean level on first entry to each depth (policy|depth): {"baseline|d2":1.2,"baseline|d3":3.1,"baseline|d4":4.7,"baseline|d5":6.2,"baseline|d6":7.6,"baseline|d7":9.1,"specialist|d2":1.2,"specialist|d3":3.1,"specialist|d4":4.6,"specialist|d5":6.2,"specialist|d6":7.5,"specialist|d7":8.9}

Optional-content counters: {"consumable|abyssal_shard_dart":2,"consumable|barbed_dart":6,"consumable|bone_tincture":24,"consumable|cinder_flask":84,"consumable|clarion_drops":1,"consumable|dayhouse_broth_phial":11,"consumable|false_sun_prism":13,"consumable|healing_salve":337,"consumable|iron_bark_tonic":2,"consumable|javelin":111,"consumable|marrow_cordial":1,"consumable|ossuary_rime_vial":40,"consumable|quicksilver_sip":4,"consumable|salt_shrapnel_bomb":6,"consumable|sanctuary_poultice":14,"consumable|scroll_of_identify":23,"consumable|silver_spike":2,"consumable|sunflare_capsule":2,"consumable|throwing_knife":148,"consumable|vial_of_false_light":90,"consumable|wormwood_salt":2,"contract_broken|the_fast":2,"contract_fulfilled|the_fast":2,"contract_fulfilled|vow_of_poverty":1,"contract_signed|the_crown_taken":1,"contract_signed|the_fast":4,"contract_signed|vow_of_poverty":1,"entangled|depth2":1,"entangled|depth3":4,"entangled|depth6":1,"gate|by_name":771,"interact|abandoned_rite:dismantle":14,"interact|altar:tithe":5,"interact|challenge:default":2,"interact|contract_lectern:sign":6,"interact|echo_cache:read":14,"interact|merchant:buy":7,"interact|npc:service":30,"interact|npc:talk":31,"interact|ritual_circle:attest":1,"interact|ritual_circle:drain":1,"interact|ritual_circle:inscribe":8,"interact|rune_puzzle:solve_order":11,"interact|sanctuary_hearth:rest_quiet":1,"interact|shrine:witness":14,"interact|vault_gate:key":3,"relic_transmuted|almoners_purse":2,"relic_transmuted|broken_halo":6,"relic_transmuted|cantors_fork":3,"relic_transmuted|confessors_glass":7,"relic_transmuted|counterfeit_sun_coin":5,"relic_transmuted|ophite_key":27,"relic_transmuted|severed_crown":4,"relic_transmuted|ward_keepers_lamp":4,"relic_worked|almoners_purse":10,"relic_worked|broken_halo":9,"relic_worked|cantors_fork":4,"relic_worked|confessors_glass":7,"relic_worked|ophite_key":89,"relic_worked|severed_crown":12,"relic_worked|ward_keepers_lamp":2,"thread_abandoned|cistern_catch_basin":5,"thread_abandoned|hermitage_silent_vow":2,"thread_abandoned|hide_from_procession":4,"thread_abandoned|loose_stitch_back_courts":2,"thread_abandoned|margin_unwritten_scroll":6,"thread_abandoned|night_cart_detour":31,"thread_abandoned|ophite_hollow_vigil":9,"thread_abandoned|unfiled_census_leaf":1,"thread_settled|tallyman_erased_row:goal":3,"victory|return":3,"victory|serpent":16,"victory|unwritten":21}

## Sphere Identity Telemetry

- turns: {"d1:Moon":28625,"d2:Mercury":32791,"d3:Venus":29743,"d4:Sun":23556,"d5:Mars":15807,"d6:Jupiter":9992,"d7:Saturn":6852}
- damage_taken: {"d1:Moon|cold":75,"d1:Moon|fire":286,"d1:Moon|physical":846,"d2:Mercury|cold":287,"d2:Mercury|fire":269,"d2:Mercury|physical":5737,"d2:Mercury|radiant":551,"d2:Mercury|void":554,"d3:Venus|cold":115,"d3:Venus|fire":605,"d3:Venus|physical":5888,"d3:Venus|radiant":2963,"d3:Venus|void":315,"d4:Sun|cold":607,"d4:Sun|fire":273,"d4:Sun|physical":1108,"d4:Sun|radiant":4517,"d4:Sun|void":222,"d5:Mars|cold":181,"d5:Mars|fire":226,"d5:Mars|physical":3907,"d5:Mars|radiant":556,"d5:Mars|void":216,"d6:Jupiter|cold":24,"d6:Jupiter|fire":128,"d6:Jupiter|physical":2062,"d6:Jupiter|radiant":269,"d6:Jupiter|void":132,"d7:Saturn|cold":61,"d7:Saturn|fire":60,"d7:Saturn|physical":1647,"d7:Saturn|radiant":226,"d7:Saturn|void":68}
- actions: {"d1:Moon|consumable":155,"d1:Moon|gate:by_name":253,"d1:Moon|interact:abandoned_rite":2,"d1:Moon|interact:altar":3,"d1:Moon|interact:echo_cache":2,"d1:Moon|interact:npc":32,"d1:Moon|interact:rune_puzzle":6,"d1:Moon|interact:shrine":9,"d1:Moon|melee":484,"d1:Moon|ranged":464,"d1:Moon|relic_transmute":16,"d1:Moon|relic_work":16,"d1:Moon|talent":401,"d2:Mercury|consumable":350,"d2:Mercury|gate:by_name":196,"d2:Mercury|interact:abandoned_rite":4,"d2:Mercury|interact:contract_lectern":5,"d2:Mercury|interact:echo_cache":7,"d2:Mercury|interact:merchant":2,"d2:Mercury|interact:npc":6,"d2:Mercury|interact:vault_gate":1,"d2:Mercury|melee":1537,"d2:Mercury|ranged":925,"d2:Mercury|relic_transmute":14,"d2:Mercury|relic_work":20,"d2:Mercury|talent":1250,"d3:Venus|consumable":218,"d3:Venus|gate:by_name":135,"d3:Venus|interact:abandoned_rite":2,"d3:Venus|interact:altar":2,"d3:Venus|interact:challenge":2,"d3:Venus|interact:echo_cache":3,"d3:Venus|interact:npc":8,"d3:Venus|interact:ritual_circle":7,"d3:Venus|interact:rune_puzzle":3,"d3:Venus|melee":1137,"d3:Venus|ranged":803,"d3:Venus|relic_transmute":5,"d3:Venus|relic_work":22,"d3:Venus|talent":1496,"d4:Sun|consumable":76,"d4:Sun|gate:by_name":87,"d4:Sun|interact:abandoned_rite":1,"d4:Sun|interact:contract_lectern":1,"d4:Sun|interact:merchant":2,"d4:Sun|interact:npc":8,"d4:Sun|interact:sanctuary_hearth":1,"d4:Sun|interact:shrine":3,"d4:Sun|interact:vault_gate":2,"d4:Sun|melee":910,"d4:Sun|ranged":573,"d4:Sun|relic_transmute":11,"d4:Sun|relic_work":22,"d4:Sun|talent":1193,"d5:Mars|consumable":61,"d5:Mars|gate:by_name":54,"d5:Mars|interact:abandoned_rite":1,"d5:Mars|interact:echo_cache":2,"d5:Mars|interact:npc":5,"d5:Mars|interact:ritual_circle":3,"d5:Mars|melee":619,"d5:Mars|ranged":475,"d5:Mars|relic_transmute":8,"d5:Mars|relic_work":22,"d5:Mars|talent":904,"d6:Jupiter|consumable":36,"d6:Jupiter|gate:by_name":46,"d6:Jupiter|interact:abandoned_rite":2,"d6:Jupiter|interact:merchant":3,"d6:Jupiter|interact:rune_puzzle":1,"d6:Jupiter|melee":357,"d6:Jupiter|ranged":330,"d6:Jupiter|relic_transmute":2,"d6:Jupiter|relic_work":16,"d6:Jupiter|talent":579,"d7:Saturn|consumable":27,"d7:Saturn|interact:abandoned_rite":2,"d7:Saturn|interact:npc":2,"d7:Saturn|interact:rune_puzzle":1,"d7:Saturn|interact:shrine":2,"d7:Saturn|melee":210,"d7:Saturn|ranged":333,"d7:Saturn|relic_transmute":2,"d7:Saturn|relic_work":15,"d7:Saturn|talent":552}
- statuses: {"d1:Moon|apostate_focus":1,"d1:Moon|bleeding":6,"d1:Moon|braced":5,"d1:Moon|burning":25,"d1:Moon|chilled":20,"d1:Moon|confessors_clarity":9,"d1:Moon|demanded":6,"d1:Moon|ophite_insight":16,"d1:Moon|pinned":17,"d2:Mercury|apostate_focus":34,"d2:Mercury|bleeding":30,"d2:Mercury|boon_fast":4,"d2:Mercury|boon_poverty":1,"d2:Mercury|braced":81,"d2:Mercury|burning":10,"d2:Mercury|chilled":41,"d2:Mercury|confessors_clarity":1,"d2:Mercury|degradation":97,"d2:Mercury|demanded":234,"d2:Mercury|dread":41,"d2:Mercury|entangled":1,"d2:Mercury|exposure":14,"d2:Mercury|false_light":51,"d2:Mercury|haste_litany":2,"d2:Mercury|hexed":6,"d2:Mercury|isolation":40,"d2:Mercury|ophite_insight":19,"d2:Mercury|perception_fog":11,"d2:Mercury|pinned":76,"d2:Mercury|reckoning":18,"d2:Mercury|serpents_seam":2,"d2:Mercury|sovereign_mark":2,"d2:Mercury|sundered":3,"d2:Mercury|veiled":13,"d3:Venus|almoners_grace":2,"d3:Venus|apostate_focus":43,"d3:Venus|bleeding":40,"d3:Venus|braced":74,"d3:Venus|burning":41,"d3:Venus|cantors_tuning_fork_work":2,"d3:Venus|confessors_clarity":2,"d3:Venus|demanded":37,"d3:Venus|dread":86,"d3:Venus|entangled":4,"d3:Venus|exposure":188,"d3:Venus|false_light":103,"d3:Venus|forsworn":2,"d3:Venus|haste_litany":1,"d3:Venus|hexed":7,"d3:Venus|isolation":107,"d3:Venus|lamp_vigil":1,"d3:Venus|ophite_insight":15,"d3:Venus|perception_fog":193,"d3:Venus|pinned":16,"d3:Venus|reckoning":69,"d3:Venus|sovereign_mark":1,"d3:Venus|sundered":3,"d3:Venus|veiled":20,"d4:Sun|almoners_grace":2,"d4:Sun|apostate_focus":30,"d4:Sun|bleeding":3,"d4:Sun|boon_crown_taken":1,"d4:Sun|braced":39,"d4:Sun|burning":14,"d4:Sun|cantors_tuning_fork_work":2,"d4:Sun|chilled":14,"d4:Sun|confessors_clarity":5,"d4:Sun|crown_decree":2,"d4:Sun|debility":13,"d4:Sun|demanded":21,"d4:Sun|dread":17,"d4:Sun|exposure":115,"d4:Sun|false_light":36,"d4:Sun|hexed":3,"d4:Sun|iron_skin":1,"d4:Sun|isolation":18,"d4:Sun|lamp_vigil":1,"d4:Sun|ophite_insight":13,"d4:Sun|perception_fog":221,"d4:Sun|pinned":8,"d4:Sun|reckoning":52,"d4:Sun|serpents_seam":1,"d4:Sun|sovereign_mark":3,"d4:Sun|sundered":50,"d4:Sun|veiled":25,"d5:Mars|almoners_grace":2,"d5:Mars|apostate_focus":9,"d5:Mars|bleeding":11,"d5:Mars|braced":24,"d5:Mars|burning":17,"d5:Mars|chilled":3,"d5:Mars|confessors_clarity":2,"d5:Mars|crown_decree":3,"d5:Mars|degradation":66,"d5:Mars|demanded":47,"d5:Mars|dread":2,"d5:Mars|exposure":59,"d5:Mars|false_light":13,"d5:Mars|halo_aegis":3,"d5:Mars|haste_litany":1,"d5:Mars|hexed":3,"d5:Mars|iron_skin":1,"d5:Mars|isolation":8,"d5:Mars|ophite_insight":12,"d5:Mars|perception_fog":32,"d5:Mars|pinned":61,"d5:Mars|reckoning":18,"d5:Mars|serpents_seam":3,"d5:Mars|sovereign_mark":8,"d5:Mars|sundered":62,"d5:Mars|veiled":11,"d6:Jupiter|almoners_grace":2,"d6:Jupiter|apostate_focus":4,"d6:Jupiter|bitter_ward":2,"d6:Jupiter|bleeding":9,"d6:Jupiter|braced":5,"d6:Jupiter|burning":3,"d6:Jupiter|chilled":3,"d6:Jupiter|confessors_clarity":1,"d6:Jupiter|crown_decree":3,"d6:Jupiter|degradation":12,"d6:Jupiter|demanded":40,"d6:Jupiter|dread":3,"d6:Jupiter|entangled":1,"d6:Jupiter|exposure":36,"d6:Jupiter|false_light":6,"d6:Jupiter|halo_aegis":3,"d6:Jupiter|hexed":11,"d6:Jupiter|ophite_insight":8,"d6:Jupiter|perception_fog":26,"d6:Jupiter|pinned":22,"d6:Jupiter|reckoning":10,"d6:Jupiter|sovereign_mark":6,"d6:Jupiter|sundered":23,"d6:Jupiter|veiled":5,"d7:Saturn|almoners_grace":2,"d7:Saturn|apostate_focus":5,"d7:Saturn|bleeding":3,"d7:Saturn|braced":1,"d7:Saturn|burning":3,"d7:Saturn|chilled":10,"d7:Saturn|confessors_clarity":2,"d7:Saturn|crown_decree":4,"d7:Saturn|debility":11,"d7:Saturn|degradation":4,"d7:Saturn|demanded":19,"d7:Saturn|dread":3,"d7:Saturn|exposure":27,"d7:Saturn|false_light":6,"d7:Saturn|halo_aegis":3,"d7:Saturn|hexed":10,"d7:Saturn|isolation":3,"d7:Saturn|ophite_insight":6,"d7:Saturn|perception_fog":81,"d7:Saturn|pinned":60,"d7:Saturn|reckoning":3,"d7:Saturn|serpents_seam":1,"d7:Saturn|sovereign_mark":4,"d7:Saturn|sundered":24,"d7:Saturn|veiled":17}

## Relic Usage

- work: {"almoners_purse":10,"broken_halo":9,"cantors_fork":4,"confessors_glass":7,"ophite_key":89,"severed_crown":12,"ward_keepers_lamp":2}
- transmute: {"almoners_purse":2,"broken_halo":6,"cantors_fork":3,"confessors_glass":7,"counterfeit_sun_coin":5,"ophite_key":27,"severed_crown":4,"ward_keepers_lamp":4}

Suspect pairs (adaptive sampling): ashborn/fallen_knight, ashborn/false_light_alchemist, ashborn/occultist, ashborn/preliator_warden, ashborn/rite_weaver, cambion/assassin, cambion/fallen_knight, cambion/occultist, cambion/rite_weaver, human/fallen_knight, human/false_light_alchemist, human/ophite_binder, human/tithe_marksman, ironbound_ward/assassin, ironbound_ward/fallen_knight, ironbound_ward/ophite_binder, ironbound_ward/preliator_warden, ironbound_ward/rite_weaver, ironbound_ward/tithe_marksman, penitent/fallen_knight, penitent/false_light_alchemist, penitent/occultist, penitent/ophite_binder, penitent/preliator_warden, penitent/tithe_marksman, revenant/assassin, revenant/fallen_knight, revenant/preliator_warden, unrecorded/assassin, unrecorded/fallen_knight, unrecorded/false_light_alchemist, unrecorded/ophite_binder, unrecorded/preliator_warden, unrecorded/rite_weaver, unrecorded/tithe_marksman, veilkin/fallen_knight, veilkin/occultist, veilkin/ophite_binder, veilkin/preliator_warden, veilkin/tithe_marksman
