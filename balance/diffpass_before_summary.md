# M7 soak summary (128 runs)

## Policies

| policy | n | win | mean depth | mean level | mean turns |
|---|---|---|---|---|---|
| baseline | 64 | 45.3% | 5.13 | 9.1 | 873 |
| specialist | 64 | 43.8% | 5.11 | 8.7 | 895 |

## Calling x policy (win rate, n)

| calling | baseline | specialist |
|---|---|---|
| assassin | 38% (8) | 12% (8) |
| fallen_knight | 62% (8) | 75% (8) |
| false_light_alchemist | 75% (8) | 75% (8) |
| occultist | 62% (8) | 0% (8) |
| ophite_binder | 25% (8) | 25% (8) |
| preliator_warden | 25% (8) | 50% (8) |
| rite_weaver | 25% (8) | 75% (8) |
| tithe_marksman | 50% (8) | 38% (8) |

## Deaths (non-random)

- d2 The Vault Enumerator: 14
- d3 Choir Cantor Prime: 8
- d7 Preliator Sentinel: 5
- d2 bleeding: 5
- d5 pendulum ward: 4
- d5 Iron Auditor: 4
- d4 Noonday Cantor Vael: 4
- d4 Inquisition Cantor: 2
- d2 ossuary arbalest: 2
- d2 ghoul: 2
- d5 ossuary centurion: 2
- d2 cultist of the false sun: 2
- d3 penance flagellant: 1
- d6 edict herald: 1
- d6 Lord Decreetory Octavius: 1
- d6 Tithe Inquisitor: 1
- d2 armed audit clerk: 1
- d2 Sealed ghoul: 1
- d4 Fleet processional lancer: 1
- d2 confessor hound: 1

Classification: {"attrition":43,"false_light_window":10,"healing_unused_or_too_slow":8,"no_healing_available":7,"underlevelled":1}

Deaths by depth: {"d2":28,"d3":12,"d4":8,"d5":11,"d6":3,"d7":7}

Victories (policy|ending): {"baseline|serpent":15,"baseline|unwritten":14,"specialist|return":2,"specialist|serpent":3,"specialist|unwritten":23}

## Coverage

- talents_learned: 82/104
- talents_used: 46/104
- monsters_killed: 38/86
- floors_visited: 7/28
- threads_accepted: 9/24
- monsters never killed: alley_rat_matriarch, apostate_knight, archivist_severin, ash_reliquary, back_court_rat_king, binder_malakor, blind_mole_brute, blinded_witness, bond_wraith, bone_hoarder, brass_automaton, censer_elemental, chapel_penitent_warden, cistern_eel, commander_voss, crux_halberdier, ember_beetle, forge_warden_cyrus, furnace_drake, garrison_crossbowman, geometry_spider, glare_moth, grate_skitterer, heresy_tracker, jailer_of_the_seventh, kiln_brazen, ledger_wyrm, margin_stalker, marrow_leech, marshal_krell, master_smelter_prosay, miasma_spore, mire_lurker, noonday_echo, oath_debtor, ophite_construct, pact_serpent, prism_lynx, rime_slime, runaway_almoner, seal_golem, sealer_captain, seepage_toad, sepulcher_shade, tithe_homunculus, tomb_siren, unsealed_scribe, void_moth
- active talents never used: defiant_decree, erasure_seal, execution_bolt, flurry, margin_collapse, null_litany, philosophers_loan, pinning_volley, quiet_absolution, shadow_step, siege_breaker, solar_distillate, transmute_pain, unbroken_wall, unmake_record, unyielding_march

Mean level on first entry to each depth (policy|depth): {"baseline|d2":1.5,"baseline|d3":4.1,"baseline|d4":6.1,"baseline|d5":7.9,"baseline|d6":9.8,"baseline|d7":11.4,"specialist|d2":1.5,"specialist|d3":4.1,"specialist|d4":6.0,"specialist|d5":7.8,"specialist|d6":9.6,"specialist|d7":11.1}

Optional-content counters: {"consumable|abyssal_shard_dart":3,"consumable|bone_tincture":10,"consumable|cinder_flask":45,"consumable|dayhouse_broth_phial":7,"consumable|false_sun_prism":9,"consumable|healing_salve":143,"consumable|iron_bark_tonic":1,"consumable|javelin":57,"consumable|lamp_oil_sip":1,"consumable|marrow_cordial":2,"consumable|ossuary_rime_vial":25,"consumable|quicksilver_sip":4,"consumable|sanctuary_poultice":3,"consumable|scroll_of_identify":16,"consumable|sunflare_capsule":2,"consumable|throwing_knife":78,"consumable|vial_of_false_light":58,"consumable|wormwood_salt":4,"contract_fulfilled|the_fast":1,"contract_fulfilled|vow_of_poverty":1,"contract_signed|the_fast":1,"contract_signed|the_taken_name":1,"contract_signed|vow_of_poverty":2,"entangled|depth2":1,"entangled|depth4":1,"entangled|depth5":1,"gate|by_name":526,"gate|given_back":1,"interact|abandoned_rite:dismantle":1,"interact|altar:tithe":9,"interact|challenge:default":1,"interact|contract_lectern:sign":4,"interact|echo_cache:read":9,"interact|merchant:buy":1,"interact|npc:service":20,"interact|npc:talk":21,"interact|ritual_circle:inscribe":4,"interact|rune_puzzle:solve_order":11,"interact|sanctuary_hearth:rest_quiet":3,"interact|shrine:witness":3,"interact|vault_gate:key":3,"relic_transmuted|almoners_purse":2,"relic_transmuted|broken_halo":6,"relic_transmuted|cantors_fork":1,"relic_transmuted|confessors_glass":4,"relic_transmuted|counterfeit_sun_coin":1,"relic_transmuted|ophite_key":18,"relic_transmuted|severed_crown":7,"relic_transmuted|ward_keepers_lamp":2,"relic_transmuted|warden_portcullis_seal":1,"relic_worked|almoners_purse":7,"relic_worked|broken_halo":1,"relic_worked|cantors_fork":10,"relic_worked|confessors_glass":14,"relic_worked|ophite_key":42,"relic_worked|severed_crown":7,"thread_abandoned|cistern_catch_basin":17,"thread_abandoned|hermitage_silent_vow":5,"thread_abandoned|hide_from_procession":2,"thread_abandoned|loose_stitch_back_courts":2,"thread_abandoned|margin_unwritten_scroll":7,"thread_abandoned|night_cart_detour":26,"thread_abandoned|ophite_hollow_vigil":2,"thread_abandoned|velvet_appraiser_seal":2,"thread_settled|tallyman_erased_row:goal":2,"victory|return":2,"victory|serpent":18,"victory|unwritten":37}

## Sphere Identity Telemetry

- turns: {"d1:Moon":9441,"d2:Mercury":18277,"d3:Venus":16157,"d4:Sun":15219,"d5:Mars":22611,"d6:Jupiter":16005,"d7:Saturn":15448}
- damage_taken: {"d1:Moon|cold":66,"d1:Moon|fire":175,"d1:Moon|physical":395,"d2:Mercury|cold":46,"d2:Mercury|fire":53,"d2:Mercury|physical":3288,"d2:Mercury|radiant":247,"d2:Mercury|void":373,"d3:Venus|cold":9,"d3:Venus|fire":145,"d3:Venus|physical":1962,"d3:Venus|radiant":1186,"d3:Venus|void":159,"d4:Sun|cold":209,"d4:Sun|fire":98,"d4:Sun|physical":487,"d4:Sun|radiant":2104,"d4:Sun|void":87,"d5:Mars|cold":114,"d5:Mars|fire":257,"d5:Mars|physical":3136,"d5:Mars|radiant":480,"d5:Mars|void":226,"d6:Jupiter|cold":17,"d6:Jupiter|fire":46,"d6:Jupiter|physical":2085,"d6:Jupiter|radiant":350,"d6:Jupiter|void":286,"d7:Saturn|cold":5,"d7:Saturn|fire":95,"d7:Saturn|physical":2808,"d7:Saturn|radiant":324,"d7:Saturn|void":141}
- actions: {"d1:Moon|consumable":76,"d1:Moon|gate:by_name":128,"d1:Moon|interact:altar":5,"d1:Moon|interact:echo_cache":3,"d1:Moon|interact:npc":8,"d1:Moon|interact:rune_puzzle":2,"d1:Moon|interact:shrine":3,"d1:Moon|melee":208,"d1:Moon|ranged":235,"d1:Moon|relic_transmute":8,"d1:Moon|relic_work":8,"d1:Moon|talent":190,"d2:Mercury|consumable":181,"d2:Mercury|gate:by_name":100,"d2:Mercury|interact:contract_lectern":3,"d2:Mercury|interact:merchant":1,"d2:Mercury|interact:npc":9,"d2:Mercury|interact:rune_puzzle":2,"d2:Mercury|melee":660,"d2:Mercury|ranged":486,"d2:Mercury|relic_transmute":5,"d2:Mercury|relic_work":12,"d2:Mercury|talent":783,"d3:Venus|consumable":67,"d3:Venus|gate:by_name":87,"d3:Venus|interact:altar":4,"d3:Venus|interact:challenge":1,"d3:Venus|interact:echo_cache":3,"d3:Venus|interact:npc":6,"d3:Venus|interact:ritual_circle":3,"d3:Venus|interact:rune_puzzle":2,"d3:Venus|interact:sanctuary_hearth":2,"d3:Venus|melee":412,"d3:Venus|ranged":417,"d3:Venus|relic_transmute":3,"d3:Venus|relic_work":12,"d3:Venus|talent":658,"d4:Sun|consumable":46,"d4:Sun|gate:by_name":79,"d4:Sun|interact:contract_lectern":1,"d4:Sun|interact:echo_cache":2,"d4:Sun|interact:npc":2,"d4:Sun|interact:rune_puzzle":1,"d4:Sun|interact:vault_gate":2,"d4:Sun|melee":525,"d4:Sun|ranged":431,"d4:Sun|relic_transmute":7,"d4:Sun|relic_work":12,"d4:Sun|talent":752,"d5:Mars|consumable":46,"d5:Mars|gate:by_name":68,"d5:Mars|interact:abandoned_rite":1,"d5:Mars|interact:npc":6,"d5:Mars|interact:rune_puzzle":2,"d5:Mars|interact:sanctuary_hearth":1,"d5:Mars|interact:vault_gate":1,"d5:Mars|melee":592,"d5:Mars|ranged":353,"d5:Mars|relic_transmute":13,"d5:Mars|relic_work":13,"d5:Mars|talent":959,"d6:Jupiter|consumable":18,"d6:Jupiter|gate:by_name":64,"d6:Jupiter|gate:given_back":1,"d6:Jupiter|interact:npc":6,"d6:Jupiter|melee":395,"d6:Jupiter|ranged":264,"d6:Jupiter|relic_transmute":3,"d6:Jupiter|relic_work":11,"d6:Jupiter|talent":854,"d7:Saturn|consumable":34,"d7:Saturn|interact:echo_cache":1,"d7:Saturn|interact:npc":4,"d7:Saturn|interact:ritual_circle":1,"d7:Saturn|interact:rune_puzzle":2,"d7:Saturn|melee":222,"d7:Saturn|ranged":268,"d7:Saturn|relic_transmute":3,"d7:Saturn|relic_work":13,"d7:Saturn|talent":841}
- statuses: {"d1:Moon|bleeding":6,"d1:Moon|braced":1,"d1:Moon|burning":15,"d1:Moon|chilled":11,"d1:Moon|confessors_clarity":3,"d1:Moon|demanded":5,"d1:Moon|ophite_insight":8,"d1:Moon|perception_fog":1,"d1:Moon|pinned":7,"d2:Mercury|almoners_grace":1,"d2:Mercury|apostate_focus":6,"d2:Mercury|bleeding":22,"d2:Mercury|boon_fast":1,"d2:Mercury|boon_poverty":1,"d2:Mercury|boon_taken_name":1,"d2:Mercury|braced":30,"d2:Mercury|burning":5,"d2:Mercury|chilled":7,"d2:Mercury|confessors_clarity":1,"d2:Mercury|degradation":46,"d2:Mercury|demanded":116,"d2:Mercury|dread":17,"d2:Mercury|entangled":1,"d2:Mercury|exposure":4,"d2:Mercury|false_light":22,"d2:Mercury|haste_litany":1,"d2:Mercury|isolation":28,"d2:Mercury|ophite_insight":10,"d2:Mercury|perception_fog":5,"d2:Mercury|pinned":32,"d2:Mercury|reckoning":10,"d2:Mercury|serpents_seam":2,"d2:Mercury|sundered":2,"d3:Venus|almoners_grace":2,"d3:Venus|apostate_focus":12,"d3:Venus|bleeding":9,"d3:Venus|braced":13,"d3:Venus|burning":12,"d3:Venus|cantors_tuning_fork_work":2,"d3:Venus|chilled":1,"d3:Venus|confessors_clarity":1,"d3:Venus|demanded":13,"d3:Venus|dread":33,"d3:Venus|exposure":87,"d3:Venus|false_light":40,"d3:Venus|haste_litany":2,"d3:Venus|hexed":3,"d3:Venus|isolation":47,"d3:Venus|ophite_insight":7,"d3:Venus|perception_fog":98,"d3:Venus|pinned":11,"d3:Venus|reckoning":25,"d3:Venus|sundered":2,"d4:Sun|almoners_grace":2,"d4:Sun|apostate_focus":12,"d4:Sun|bleeding":1,"d4:Sun|boon_poverty":1,"d4:Sun|braced":7,"d4:Sun|burning":5,"d4:Sun|cantors_tuning_fork_work":2,"d4:Sun|chilled":10,"d4:Sun|confessors_clarity":3,"d4:Sun|debility":6,"d4:Sun|demanded":13,"d4:Sun|dread":14,"d4:Sun|entangled":1,"d4:Sun|exposure":56,"d4:Sun|false_light":33,"d4:Sun|hexed":2,"d4:Sun|isolation":10,"d4:Sun|ophite_insight":5,"d4:Sun|perception_fog":166,"d4:Sun|pinned":5,"d4:Sun|reckoning":39,"d4:Sun|serpents_seam":1,"d4:Sun|sovereign_mark":1,"d4:Sun|sundered":9,"d5:Mars|almoners_grace":2,"d5:Mars|apostate_focus":14,"d5:Mars|bitter_ward":2,"d5:Mars|bleeding":8,"d5:Mars|braced":24,"d5:Mars|burning":18,"d5:Mars|cantors_tuning_fork_work":2,"d5:Mars|chilled":1,"d5:Mars|confessors_clarity":3,"d5:Mars|crown_decree":2,"d5:Mars|degradation":61,"d5:Mars|demanded":47,"d5:Mars|dread":7,"d5:Mars|entangled":1,"d5:Mars|exposure":46,"d5:Mars|false_light":9,"d5:Mars|haste_litany":1,"d5:Mars|hexed":4,"d5:Mars|iron_skin":1,"d5:Mars|isolation":12,"d5:Mars|ophite_insight":4,"d5:Mars|perception_fog":53,"d5:Mars|pinned":61,"d5:Mars|reckoning":18,"d5:Mars|serpents_seam":4,"d5:Mars|sovereign_mark":7,"d5:Mars|sundered":39,"d5:Mars|veiled":4,"d6:Jupiter|apostate_focus":16,"d6:Jupiter|bitter_ward":2,"d6:Jupiter|bleeding":6,"d6:Jupiter|braced":20,"d6:Jupiter|burning":5,"d6:Jupiter|cantors_tuning_fork_work":2,"d6:Jupiter|chilled":2,"d6:Jupiter|confessors_clarity":3,"d6:Jupiter|crown_decree":2,"d6:Jupiter|degradation":17,"d6:Jupiter|demanded":41,"d6:Jupiter|dread":5,"d6:Jupiter|exposure":46,"d6:Jupiter|false_light":5,"d6:Jupiter|hexed":12,"d6:Jupiter|ophite_insight":4,"d6:Jupiter|perception_fog":53,"d6:Jupiter|pinned":27,"d6:Jupiter|reckoning":7,"d6:Jupiter|serpents_seam":2,"d6:Jupiter|sovereign_mark":3,"d6:Jupiter|sundered":38,"d6:Jupiter|veiled":1,"d7:Saturn|apostate_focus":19,"d7:Saturn|braced":18,"d7:Saturn|burning":1,"d7:Saturn|cantors_tuning_fork_work":2,"d7:Saturn|chilled":2,"d7:Saturn|confessors_clarity":3,"d7:Saturn|crown_decree":3,"d7:Saturn|debility":1,"d7:Saturn|degradation":7,"d7:Saturn|demanded":34,"d7:Saturn|dread":9,"d7:Saturn|exposure":39,"d7:Saturn|false_light":5,"d7:Saturn|halo_aegis":1,"d7:Saturn|hexed":10,"d7:Saturn|isolation":7,"d7:Saturn|lamp_vigil":1,"d7:Saturn|ophite_insight":4,"d7:Saturn|perception_fog":142,"d7:Saturn|pinned":48,"d7:Saturn|reckoning":4,"d7:Saturn|sovereign_mark":3,"d7:Saturn|sundered":44,"d7:Saturn|veiled":13}

## Relic Usage

- work: {"almoners_purse":7,"broken_halo":1,"cantors_fork":10,"confessors_glass":14,"ophite_key":42,"severed_crown":7}
- transmute: {"almoners_purse":2,"broken_halo":6,"cantors_fork":1,"confessors_glass":4,"counterfeit_sun_coin":1,"ophite_key":18,"severed_crown":7,"ward_keepers_lamp":2,"warden_portcullis_seal":1}

Suspect pairs (adaptive sampling): 
