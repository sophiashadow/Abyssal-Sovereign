# M7 soak summary (128 runs)

## Policies

| policy | n | win | mean depth | mean level | mean turns |
|---|---|---|---|---|---|
| baseline | 64 | 39.1% | 5.14 | 9.2 | 810 |
| specialist | 64 | 53.1% | 5.41 | 9.7 | 778 |

## Calling x policy (win rate, n)

| calling | baseline | specialist |
|---|---|---|
| assassin | 38% (8) | 50% (8) |
| fallen_knight | 12% (8) | 0% (8) |
| false_light_alchemist | 62% (8) | 100% (8) |
| occultist | 88% (8) | 0% (8) |
| ophite_binder | 12% (8) | 50% (8) |
| preliator_warden | 62% (8) | 38% (8) |
| rite_weaver | 25% (8) | 100% (8) |
| tithe_marksman | 12% (8) | 88% (8) |

## Deaths (non-random)

- d3 Choir Cantor Prime: 11
- d5 Iron Auditor: 7
- d2 The Vault Enumerator: 5
- d4 gilded idol: 4
- d2 confessor hound: 3
- d3 ghoul: 2
- d4 Ashen gilded idol: 2
- d3 Ashen ghoul: 2
- d2 bleeding: 2
- d5 Fleet quill interrogator: 2
- d5 Tithe Inquisitor: 2
- d4 processional lancer: 2
- d6 Lord Decreetory Octavius: 2
- d7 Preliator Sentinel: 2
- d2 cultist of the false sun: 1
- d2 Crimson ossuary arbalest: 1
- d4 Inquisition Cantor: 1
- d3 brass chorister: 1
- d2 ghoul: 1
- d3 Fleet cultist of the false sun: 1

Classification: {"attrition":34,"entangled":1,"false_light_window":13,"healing_unused_or_too_slow":11,"no_healing_available":8,"underlevelled":1}

Deaths by depth: {"d2":15,"d3":19,"d4":12,"d5":14,"d6":6,"d7":2}

Victories (policy|ending): {"baseline|serpent":15,"baseline|unwritten":10,"specialist|return":2,"specialist|serpent":7,"specialist|unwritten":25}

## Coverage

- talents_learned: 85/104
- talents_used: 47/104
- monsters_killed: 38/86
- floors_visited: 7/28
- threads_accepted: 9/24
- monsters never killed: alley_rat_matriarch, apostate_knight, archivist_severin, ash_reliquary, back_court_rat_king, binder_malakor, blind_mole_brute, blinded_witness, bond_wraith, bone_hoarder, brass_automaton, censer_elemental, chapel_penitent_warden, cistern_eel, commander_voss, crux_halberdier, ember_beetle, forge_warden_cyrus, furnace_drake, garrison_crossbowman, geometry_spider, glare_moth, grate_skitterer, heresy_tracker, jailer_of_the_seventh, kiln_brazen, ledger_wyrm, margin_stalker, marrow_leech, marshal_krell, master_smelter_prosay, miasma_spore, mire_lurker, noonday_echo, oath_debtor, ophite_construct, pact_serpent, prism_lynx, rime_slime, runaway_almoner, seal_golem, sealer_captain, seepage_toad, sepulcher_shade, tithe_homunculus, tomb_siren, unsealed_scribe, void_moth
- active talents never used: defiant_decree, execution_bolt, fade_to_ash, flurry, null_litany, philosophers_loan, pinning_volley, quiet_absolution, shadow_step, siege_breaker, solar_distillate, transmute_pain, unbroken_wall, unmake_record, unyielding_march

Mean level on first entry to each depth (policy|depth): {"baseline|d2":1.6,"baseline|d3":4.2,"baseline|d4":6.2,"baseline|d5":8.1,"baseline|d6":10.0,"baseline|d7":11.9,"specialist|d2":1.6,"specialist|d3":4.1,"specialist|d4":6.1,"specialist|d5":8.2,"specialist|d6":10.0,"specialist|d7":11.9}

Optional-content counters: {"consumable|abyssal_shard_dart":3,"consumable|apostate_wine":2,"consumable|barbed_dart":2,"consumable|bone_tincture":12,"consumable|cinder_flask":51,"consumable|clarion_drops":1,"consumable|false_sun_prism":18,"consumable|healing_salve":126,"consumable|iron_bark_tonic":1,"consumable|javelin":60,"consumable|marrow_cordial":1,"consumable|ossuary_rime_vial":20,"consumable|quicksilver_sip":1,"consumable|salt_shrapnel_bomb":2,"consumable|sanctuary_poultice":3,"consumable|scroll_of_identify":18,"consumable|scroll_of_unbind":2,"consumable|silver_spike":3,"consumable|sunflare_capsule":3,"consumable|throwing_knife":86,"consumable|vial_of_false_light":62,"consumable|wormwood_salt":1,"contract_fulfilled|the_fast":1,"contract_signed|the_fast":1,"contract_signed|vow_of_poverty":2,"entangled|depth3":2,"entangled|depth4":2,"entangled|depth7":1,"gate|by_name":546,"gate|given_back":1,"interact|abandoned_rite:dismantle":13,"interact|altar:cleanse":1,"interact|altar:tithe":6,"interact|challenge:default":5,"interact|contract_lectern:sign":3,"interact|echo_cache:read":4,"interact|merchant:buy":5,"interact|npc:service":21,"interact|npc:talk":21,"interact|ritual_circle:inscribe":3,"interact|rune_puzzle:solve_order":5,"interact|shrine:witness":14,"interact|vault_gate:key":1,"relic_transmuted|almoners_purse":5,"relic_transmuted|broken_halo":8,"relic_transmuted|cantors_fork":2,"relic_transmuted|confessors_glass":8,"relic_transmuted|counterfeit_sun_coin":2,"relic_transmuted|ophite_key":16,"relic_transmuted|severed_crown":5,"relic_transmuted|ward_keepers_lamp":6,"relic_transmuted|warden_portcullis_seal":4,"relic_worked|almoners_purse":21,"relic_worked|broken_halo":7,"relic_worked|cantors_fork":3,"relic_worked|confessors_glass":14,"relic_worked|ophite_key":48,"relic_worked|severed_crown":2,"relic_worked|warden_portcullis_seal":9,"thread_abandoned|cistern_catch_basin":10,"thread_abandoned|hermitage_silent_vow":2,"thread_abandoned|margin_unwritten_scroll":3,"thread_abandoned|night_cart_detour":17,"thread_abandoned|ophite_hollow_vigil":1,"thread_abandoned|unfiled_census_leaf":1,"thread_abandoned|velvet_appraiser_seal":1,"thread_settled|tallyman_erased_row:goal":2,"victory|return":2,"victory|serpent":22,"victory|unwritten":35}

## Sphere Identity Telemetry

- turns: {"d1:Moon":10576,"d2:Mercury":18655,"d3:Venus":13756,"d4:Sun":19370,"d5:Mars":16323,"d6:Jupiter":12423,"d7:Saturn":10532}
- damage_taken: {"d1:Moon|cold":47,"d1:Moon|fire":142,"d1:Moon|physical":401,"d2:Mercury|cold":222,"d2:Mercury|fire":30,"d2:Mercury|physical":2536,"d2:Mercury|radiant":203,"d2:Mercury|void":364,"d3:Venus|cold":73,"d3:Venus|fire":249,"d3:Venus|physical":2515,"d3:Venus|radiant":1285,"d3:Venus|void":177,"d4:Sun|cold":375,"d4:Sun|fire":360,"d4:Sun|physical":526,"d4:Sun|radiant":2784,"d4:Sun|void":140,"d5:Mars|cold":17,"d5:Mars|fire":160,"d5:Mars|physical":2838,"d5:Mars|radiant":481,"d5:Mars|void":142,"d6:Jupiter|cold":67,"d6:Jupiter|fire":215,"d6:Jupiter|physical":2025,"d6:Jupiter|radiant":277,"d6:Jupiter|void":115,"d7:Saturn|cold":86,"d7:Saturn|fire":40,"d7:Saturn|physical":1583,"d7:Saturn|radiant":216,"d7:Saturn|void":94}
- actions: {"d1:Moon|consumable":75,"d1:Moon|gate:by_name":128,"d1:Moon|interact:abandoned_rite":4,"d1:Moon|interact:altar":6,"d1:Moon|interact:echo_cache":2,"d1:Moon|interact:npc":8,"d1:Moon|interact:rune_puzzle":2,"d1:Moon|interact:shrine":10,"d1:Moon|melee":281,"d1:Moon|ranged":269,"d1:Moon|relic_transmute":8,"d1:Moon|relic_work":7,"d1:Moon|talent":211,"d2:Mercury|consumable":171,"d2:Mercury|gate:by_name":113,"d2:Mercury|interact:abandoned_rite":2,"d2:Mercury|interact:contract_lectern":2,"d2:Mercury|interact:echo_cache":1,"d2:Mercury|interact:merchant":3,"d2:Mercury|interact:npc":8,"d2:Mercury|interact:rune_puzzle":2,"d2:Mercury|melee":669,"d2:Mercury|ranged":467,"d2:Mercury|relic_transmute":11,"d2:Mercury|relic_work":13,"d2:Mercury|talent":785,"d3:Venus|consumable":87,"d3:Venus|gate:by_name":94,"d3:Venus|interact:abandoned_rite":4,"d3:Venus|interact:challenge":4,"d3:Venus|interact:echo_cache":1,"d3:Venus|interact:npc":10,"d3:Venus|interact:ritual_circle":1,"d3:Venus|melee":484,"d3:Venus|ranged":435,"d3:Venus|relic_transmute":4,"d3:Venus|relic_work":14,"d3:Venus|talent":847,"d4:Sun|consumable":52,"d4:Sun|gate:by_name":82,"d4:Sun|interact:merchant":1,"d4:Sun|interact:npc":6,"d4:Sun|interact:shrine":3,"d4:Sun|melee":531,"d4:Sun|ranged":417,"d4:Sun|relic_transmute":6,"d4:Sun|relic_work":15,"d4:Sun|talent":907,"d5:Mars|consumable":37,"d5:Mars|gate:by_name":67,"d5:Mars|gate:given_back":1,"d5:Mars|interact:abandoned_rite":1,"d5:Mars|interact:npc":4,"d5:Mars|interact:vault_gate":1,"d5:Mars|melee":411,"d5:Mars|ranged":426,"d5:Mars|relic_transmute":14,"d5:Mars|relic_work":17,"d5:Mars|talent":963,"d6:Jupiter|consumable":39,"d6:Jupiter|gate:by_name":62,"d6:Jupiter|interact:abandoned_rite":2,"d6:Jupiter|interact:altar":1,"d6:Jupiter|interact:contract_lectern":1,"d6:Jupiter|interact:merchant":1,"d6:Jupiter|interact:npc":6,"d6:Jupiter|interact:rune_puzzle":1,"d6:Jupiter|melee":383,"d6:Jupiter|ranged":280,"d6:Jupiter|relic_transmute":5,"d6:Jupiter|relic_work":19,"d6:Jupiter|talent":1025,"d7:Saturn|consumable":17,"d7:Saturn|interact:challenge":1,"d7:Saturn|interact:ritual_circle":2,"d7:Saturn|interact:shrine":1,"d7:Saturn|melee":276,"d7:Saturn|ranged":265,"d7:Saturn|relic_transmute":8,"d7:Saturn|relic_work":19,"d7:Saturn|talent":813}
- statuses: {"d1:Moon|bleeding":1,"d1:Moon|braced":2,"d1:Moon|burning":13,"d1:Moon|chilled":9,"d1:Moon|confessors_clarity":10,"d1:Moon|demanded":10,"d1:Moon|ophite_insight":7,"d1:Moon|pinned":14,"d2:Mercury|almoners_grace":2,"d2:Mercury|apostate_focus":6,"d2:Mercury|bleeding":19,"d2:Mercury|boon_fast":1,"d2:Mercury|boon_poverty":1,"d2:Mercury|braced":34,"d2:Mercury|burning":3,"d2:Mercury|chilled":11,"d2:Mercury|confessors_clarity":2,"d2:Mercury|degradation":33,"d2:Mercury|demanded":96,"d2:Mercury|dread":21,"d2:Mercury|exposure":3,"d2:Mercury|false_light":28,"d2:Mercury|haste_litany":1,"d2:Mercury|hexed":5,"d2:Mercury|isolation":12,"d2:Mercury|ophite_insight":9,"d2:Mercury|perception_fog":14,"d2:Mercury|pinned":22,"d2:Mercury|reckoning":10,"d2:Mercury|serpents_seam":1,"d2:Mercury|sovereign_mark":2,"d2:Mercury|sundered":1,"d3:Venus|almoners_grace":3,"d3:Venus|apostate_focus":13,"d3:Venus|bleeding":24,"d3:Venus|braced":19,"d3:Venus|burning":16,"d3:Venus|cantors_tuning_fork_work":1,"d3:Venus|chilled":4,"d3:Venus|confessors_clarity":3,"d3:Venus|demanded":11,"d3:Venus|dread":46,"d3:Venus|entangled":2,"d3:Venus|exposure":86,"d3:Venus|false_light":48,"d3:Venus|hexed":4,"d3:Venus|isolation":54,"d3:Venus|ophite_insight":7,"d3:Venus|perception_fog":102,"d3:Venus|pinned":6,"d3:Venus|reckoning":41,"d3:Venus|serpents_seam":1,"d3:Venus|sundered":1,"d4:Sun|almoners_grace":4,"d4:Sun|apostate_focus":10,"d4:Sun|braced":17,"d4:Sun|burning":22,"d4:Sun|cantors_tuning_fork_work":1,"d4:Sun|chilled":14,"d4:Sun|confessors_clarity":6,"d4:Sun|debility":6,"d4:Sun|demanded":18,"d4:Sun|dread":7,"d4:Sun|entangled":2,"d4:Sun|exposure":76,"d4:Sun|false_light":32,"d4:Sun|hexed":1,"d4:Sun|isolation":6,"d4:Sun|ophite_insight":7,"d4:Sun|perception_fog":136,"d4:Sun|pinned":4,"d4:Sun|reckoning":34,"d4:Sun|serpents_seam":1,"d4:Sun|sovereign_mark":2,"d4:Sun|sundered":38,"d4:Sun|veiled":2,"d5:Mars|almoners_grace":4,"d5:Mars|apostate_focus":12,"d5:Mars|bleeding":6,"d5:Mars|braced":24,"d5:Mars|burning":14,"d5:Mars|cantors_tuning_fork_work":1,"d5:Mars|confessors_clarity":3,"d5:Mars|degradation":39,"d5:Mars|demanded":31,"d5:Mars|dread":3,"d5:Mars|exposure":40,"d5:Mars|false_light":3,"d5:Mars|halo_aegis":1,"d5:Mars|hexed":3,"d5:Mars|iron_skin":1,"d5:Mars|isolation":11,"d5:Mars|ophite_insight":6,"d5:Mars|perception_fog":29,"d5:Mars|pinned":68,"d5:Mars|reckoning":16,"d5:Mars|serpents_seam":3,"d5:Mars|sovereign_mark":3,"d5:Mars|sundered":59,"d5:Mars|veiled":4,"d5:Mars|warden_seal_work":3,"d6:Jupiter|almoners_grace":4,"d6:Jupiter|apostate_focus":4,"d6:Jupiter|bitter_ward":1,"d6:Jupiter|bleeding":13,"d6:Jupiter|boon_poverty":1,"d6:Jupiter|braced":8,"d6:Jupiter|burning":8,"d6:Jupiter|chilled":7,"d6:Jupiter|confessors_clarity":2,"d6:Jupiter|crown_decree":1,"d6:Jupiter|degradation":20,"d6:Jupiter|demanded":44,"d6:Jupiter|dread":9,"d6:Jupiter|exposure":44,"d6:Jupiter|false_light":11,"d6:Jupiter|halo_aegis":3,"d6:Jupiter|hexed":11,"d6:Jupiter|ophite_insight":6,"d6:Jupiter|perception_fog":31,"d6:Jupiter|pinned":22,"d6:Jupiter|reckoning":8,"d6:Jupiter|serpents_seam":2,"d6:Jupiter|sovereign_mark":5,"d6:Jupiter|sundered":29,"d6:Jupiter|veiled":6,"d6:Jupiter|warden_seal_work":3,"d7:Saturn|almoners_grace":4,"d7:Saturn|apostate_focus":1,"d7:Saturn|bleeding":1,"d7:Saturn|braced":1,"d7:Saturn|burning":2,"d7:Saturn|chilled":11,"d7:Saturn|confessors_clarity":3,"d7:Saturn|crown_decree":1,"d7:Saturn|debility":15,"d7:Saturn|degradation":4,"d7:Saturn|demanded":18,"d7:Saturn|dread":4,"d7:Saturn|entangled":1,"d7:Saturn|exposure":35,"d7:Saturn|false_light":9,"d7:Saturn|halo_aegis":3,"d7:Saturn|hexed":9,"d7:Saturn|isolation":5,"d7:Saturn|ophite_insight":6,"d7:Saturn|perception_fog":90,"d7:Saturn|pinned":63,"d7:Saturn|reckoning":6,"d7:Saturn|serpents_seam":5,"d7:Saturn|sovereign_mark":3,"d7:Saturn|sundered":33,"d7:Saturn|veiled":7,"d7:Saturn|warden_seal_work":3}

## Relic Usage

- work: {"almoners_purse":21,"broken_halo":7,"cantors_fork":3,"confessors_glass":14,"ophite_key":48,"severed_crown":2,"warden_portcullis_seal":9}
- transmute: {"almoners_purse":5,"broken_halo":8,"cantors_fork":2,"confessors_glass":8,"counterfeit_sun_coin":2,"ophite_key":16,"severed_crown":5,"ward_keepers_lamp":6,"warden_portcullis_seal":4}

Suspect pairs (adaptive sampling): 
