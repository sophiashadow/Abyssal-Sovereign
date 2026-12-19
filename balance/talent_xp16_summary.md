# M7 soak summary (256 runs)

## Policies

| policy | n | win | mean depth | mean level | mean turns |
|---|---|---|---|---|---|
| baseline | 128 | 27.3% | 4.46 | 7.6 | 716 |
| specialist | 128 | 31.3% | 4.88 | 8.3 | 755 |

## Calling x policy (win rate, n)

| calling | baseline | specialist |
|---|---|---|
| assassin | 25% (16) | 38% (16) |
| fallen_knight | 12% (16) | 6% (16) |
| false_light_alchemist | 75% (16) | 88% (16) |
| occultist | 69% (16) | 0% (16) |
| ophite_binder | 6% (16) | 31% (16) |
| preliator_warden | 31% (16) | 12% (16) |
| rite_weaver | 0% (16) | 56% (16) |
| tithe_marksman | 0% (16) | 19% (16) |

## Deaths (non-random)

- d3 Choir Cantor Prime: 33
- d5 Iron Auditor: 18
- d4 gilded idol: 12
- d4 Noonday Cantor Vael: 11
- d2 The Vault Enumerator: 7
- d6 Lord Decreetory Octavius: 7
- d2 ghoul: 5
- d5 pendulum ward: 5
- d3 ghoul: 4
- d4 processional lancer: 4
- d2 confessor hound: 4
- d7 Preliator Sentinel: 3
- d3 bleeding: 3
- d3 brass chorister: 3
- d4 ossuary wight: 3
- d2 bleeding: 3
- d3 penance flagellant: 2
- d2 Apostate confessor hound: 2
- d4 Crimson gilded idol: 2
- d2 tithe bailiff: 2

Classification: {"attrition":91,"entangled":2,"false_light_window":41,"healing_unused_or_too_slow":15,"no_healing_available":28,"underlevelled":2}

Deaths by depth: {"d1":1,"d2":35,"d3":54,"d4":40,"d5":30,"d6":13,"d7":6}

Victories (policy|ending): {"baseline|return":1,"baseline|serpent":19,"baseline|unwritten":15,"specialist|return":5,"specialist|serpent":6,"specialist|unwritten":29}

## Coverage

- talents_learned: 69/104
- talents_used: 41/104
- monsters_killed: 38/86
- floors_visited: 7/28
- threads_accepted: 10/24
- monsters never killed: alley_rat_matriarch, apostate_knight, archivist_severin, ash_reliquary, back_court_rat_king, binder_malakor, blind_mole_brute, blinded_witness, bond_wraith, bone_hoarder, brass_automaton, censer_elemental, chapel_penitent_warden, cistern_eel, commander_voss, crux_halberdier, ember_beetle, forge_warden_cyrus, furnace_drake, garrison_crossbowman, geometry_spider, glare_moth, grate_skitterer, heresy_tracker, jailer_of_the_seventh, kiln_brazen, ledger_wyrm, margin_stalker, marrow_leech, marshal_krell, master_smelter_prosay, miasma_spore, mire_lurker, noonday_echo, oath_debtor, ophite_construct, pact_serpent, prism_lynx, rime_slime, runaway_almoner, seal_golem, sealer_captain, seepage_toad, sepulcher_shade, tithe_homunculus, tomb_siren, unsealed_scribe, void_moth
- active talents never used: defiant_decree, erasure_seal, execution_bolt, fade_to_ash, flurry, margin_collapse, null_litany, philosophers_loan, pinning_volley, quiet_absolution, rite_blink, shadow_step, siege_breaker, solar_distillate, transmute_pain, unbroken_wall, unmake_record, unwork_chains, unyielding_march, vault_step, void_tether

Mean level on first entry to each depth (policy|depth): {"baseline|d2":1.6,"baseline|d3":3.8,"baseline|d4":5.9,"baseline|d5":7.8,"baseline|d6":9.5,"baseline|d7":11.2,"specialist|d2":1.6,"specialist|d3":3.8,"specialist|d4":5.9,"specialist|d5":7.7,"specialist|d6":9.5,"specialist|d7":11.2}

Optional-content counters: {"consumable|abyssal_shard_dart":4,"consumable|apostate_wine":2,"consumable|barbed_dart":6,"consumable|bone_tincture":38,"consumable|cinder_flask":92,"consumable|clarion_drops":2,"consumable|dayhouse_broth_phial":15,"consumable|false_sun_prism":13,"consumable|healing_salve":331,"consumable|iron_bark_tonic":4,"consumable|javelin":118,"consumable|lamp_oil_sip":1,"consumable|marrow_cordial":2,"consumable|ossuary_rime_vial":42,"consumable|quicksilver_sip":7,"consumable|salt_shrapnel_bomb":8,"consumable|sanctuary_poultice":8,"consumable|scroll_of_identify":26,"consumable|scroll_of_unbind":3,"consumable|silver_spike":6,"consumable|sunflare_capsule":4,"consumable|throwing_knife":150,"consumable|vial_of_false_light":102,"consumable|wormwood_salt":4,"contract_broken|the_fast":1,"contract_fulfilled|the_fast":3,"contract_fulfilled|vow_of_poverty":1,"contract_signed|the_crown_taken":1,"contract_signed|the_fast":4,"contract_signed|vow_of_poverty":2,"entangled|depth3":7,"entangled|depth4":1,"entangled|depth5":1,"gate|by_name":936,"gate|given_back":3,"interact|abandoned_rite:dismantle":12,"interact|altar:tithe":8,"interact|challenge:default":6,"interact|contract_lectern:sign":7,"interact|echo_cache:read":16,"interact|merchant:buy":6,"interact|npc:service":41,"interact|npc:talk":41,"interact|ritual_circle:drain":1,"interact|ritual_circle:inscribe":9,"interact|rune_puzzle:solve_order":14,"interact|sanctuary_hearth:rest_quiet":2,"interact|shrine:witness":21,"interact|vault_gate:key":8,"relic_transmuted|almoners_purse":3,"relic_transmuted|broken_halo":6,"relic_transmuted|cantors_fork":2,"relic_transmuted|confessors_glass":11,"relic_transmuted|counterfeit_sun_coin":5,"relic_transmuted|ophite_key":21,"relic_transmuted|severed_crown":15,"relic_transmuted|ward_keepers_lamp":6,"relic_transmuted|warden_portcullis_seal":4,"relic_worked|almoners_purse":6,"relic_worked|broken_halo":12,"relic_worked|cantors_fork":8,"relic_worked|confessors_glass":12,"relic_worked|counterfeit_sun_coin":4,"relic_worked|ophite_key":102,"relic_worked|severed_crown":4,"relic_worked|ward_keepers_lamp":10,"relic_worked|warden_portcullis_seal":3,"thread_abandoned|cistern_catch_basin":10,"thread_abandoned|hermitage_silent_vow":3,"thread_abandoned|hide_from_procession":3,"thread_abandoned|loose_stitch_back_courts":2,"thread_abandoned|margin_unwritten_scroll":9,"thread_abandoned|night_cart_detour":44,"thread_abandoned|ophite_hollow_vigil":8,"thread_settled|tallyman_erased_row:goal":2,"victory|return":6,"victory|serpent":25,"victory|unwritten":44}

## Sphere Identity Telemetry

- turns: {"d1:Moon":24474,"d2:Mercury":35698,"d3:Venus":32480,"d4:Sun":33255,"d5:Mars":27589,"d6:Jupiter":23100,"d7:Saturn":11792}
- damage_taken: {"d1:Moon|cold":78,"d1:Moon|fire":294,"d1:Moon|physical":810,"d2:Mercury|cold":306,"d2:Mercury|fire":216,"d2:Mercury|physical":5572,"d2:Mercury|radiant":507,"d2:Mercury|void":641,"d3:Venus|cold":208,"d3:Venus|fire":726,"d3:Venus|physical":6726,"d3:Venus|radiant":3170,"d3:Venus|void":411,"d4:Sun|cold":971,"d4:Sun|fire":360,"d4:Sun|physical":1023,"d4:Sun|radiant":6608,"d4:Sun|void":277,"d5:Mars|cold":213,"d5:Mars|fire":222,"d5:Mars|physical":5872,"d5:Mars|radiant":696,"d5:Mars|void":201,"d6:Jupiter|cold":81,"d6:Jupiter|fire":255,"d6:Jupiter|physical":3285,"d6:Jupiter|radiant":440,"d6:Jupiter|void":282,"d7:Saturn|cold":57,"d7:Saturn|fire":71,"d7:Saturn|physical":2411,"d7:Saturn|radiant":369,"d7:Saturn|void":221}
- actions: {"d1:Moon|consumable":155,"d1:Moon|gate:by_name":254,"d1:Moon|interact:abandoned_rite":2,"d1:Moon|interact:altar":3,"d1:Moon|interact:echo_cache":2,"d1:Moon|interact:npc":32,"d1:Moon|interact:rune_puzzle":6,"d1:Moon|interact:shrine":9,"d1:Moon|melee":459,"d1:Moon|ranged":439,"d1:Moon|relic_transmute":16,"d1:Moon|relic_work":16,"d1:Moon|talent":437,"d2:Mercury|consumable":335,"d2:Mercury|gate:by_name":219,"d2:Mercury|interact:abandoned_rite":4,"d2:Mercury|interact:contract_lectern":5,"d2:Mercury|interact:echo_cache":6,"d2:Mercury|interact:merchant":2,"d2:Mercury|interact:npc":6,"d2:Mercury|interact:vault_gate":1,"d2:Mercury|melee":1491,"d2:Mercury|ranged":880,"d2:Mercury|relic_transmute":8,"d2:Mercury|relic_work":20,"d2:Mercury|talent":1371,"d3:Venus|consumable":237,"d3:Venus|gate:by_name":165,"d3:Venus|interact:abandoned_rite":2,"d3:Venus|interact:altar":3,"d3:Venus|interact:challenge":4,"d3:Venus|interact:echo_cache":4,"d3:Venus|interact:npc":16,"d3:Venus|interact:ritual_circle":7,"d3:Venus|interact:rune_puzzle":3,"d3:Venus|melee":1348,"d3:Venus|ranged":775,"d3:Venus|relic_transmute":5,"d3:Venus|relic_work":23,"d3:Venus|talent":1914,"d4:Sun|consumable":117,"d4:Sun|gate:by_name":124,"d4:Sun|gate:given_back":1,"d4:Sun|interact:abandoned_rite":1,"d4:Sun|interact:contract_lectern":1,"d4:Sun|interact:echo_cache":2,"d4:Sun|interact:merchant":2,"d4:Sun|interact:npc":10,"d4:Sun|interact:sanctuary_hearth":2,"d4:Sun|interact:shrine":6,"d4:Sun|interact:vault_gate":4,"d4:Sun|melee":1238,"d4:Sun|ranged":695,"d4:Sun|relic_transmute":16,"d4:Sun|relic_work":22,"d4:Sun|talent":1503,"d5:Mars|consumable":64,"d5:Mars|gate:by_name":94,"d5:Mars|gate:given_back":1,"d5:Mars|interact:abandoned_rite":1,"d5:Mars|interact:challenge":1,"d5:Mars|interact:echo_cache":2,"d5:Mars|interact:npc":10,"d5:Mars|interact:ritual_circle":2,"d5:Mars|interact:rune_puzzle":4,"d5:Mars|interact:vault_gate":1,"d5:Mars|melee":1013,"d5:Mars|ranged":672,"d5:Mars|relic_transmute":15,"d5:Mars|relic_work":28,"d5:Mars|talent":1335,"d6:Jupiter|consumable":47,"d6:Jupiter|gate:by_name":80,"d6:Jupiter|gate:given_back":1,"d6:Jupiter|interact:abandoned_rite":2,"d6:Jupiter|interact:altar":2,"d6:Jupiter|interact:contract_lectern":1,"d6:Jupiter|interact:merchant":2,"d6:Jupiter|interact:vault_gate":2,"d6:Jupiter|melee":694,"d6:Jupiter|ranged":532,"d6:Jupiter|relic_transmute":8,"d6:Jupiter|relic_work":27,"d6:Jupiter|talent":1000,"d7:Saturn|consumable":33,"d7:Saturn|interact:challenge":1,"d7:Saturn|interact:npc":8,"d7:Saturn|interact:ritual_circle":1,"d7:Saturn|interact:rune_puzzle":1,"d7:Saturn|interact:shrine":6,"d7:Saturn|melee":376,"d7:Saturn|ranged":497,"d7:Saturn|relic_transmute":5,"d7:Saturn|relic_work":25,"d7:Saturn|talent":855}
- statuses: {"d1:Moon|apostate_focus":1,"d1:Moon|bleeding":6,"d1:Moon|braced":3,"d1:Moon|burning":26,"d1:Moon|chilled":19,"d1:Moon|confessors_clarity":9,"d1:Moon|demanded":6,"d1:Moon|ophite_insight":16,"d1:Moon|pinned":17,"d1:Moon|veiled":1,"d2:Mercury|almoners_grace":1,"d2:Mercury|apostate_focus":35,"d2:Mercury|bleeding":34,"d2:Mercury|boon_fast":4,"d2:Mercury|boon_poverty":1,"d2:Mercury|braced":87,"d2:Mercury|burning":9,"d2:Mercury|chilled":36,"d2:Mercury|confessors_clarity":1,"d2:Mercury|degradation":90,"d2:Mercury|demanded":218,"d2:Mercury|dread":40,"d2:Mercury|exposure":11,"d2:Mercury|false_light":59,"d2:Mercury|haste_litany":2,"d2:Mercury|hexed":3,"d2:Mercury|isolation":38,"d2:Mercury|ophite_insight":18,"d2:Mercury|perception_fog":13,"d2:Mercury|pinned":67,"d2:Mercury|reckoning":21,"d2:Mercury|sundered":2,"d2:Mercury|veiled":9,"d3:Venus|almoners_grace":1,"d3:Venus|apostate_focus":59,"d3:Venus|bleeding":42,"d3:Venus|braced":76,"d3:Venus|burning":55,"d3:Venus|cantors_tuning_fork_work":2,"d3:Venus|chilled":1,"d3:Venus|confessors_clarity":2,"d3:Venus|demanded":42,"d3:Venus|dread":105,"d3:Venus|entangled":7,"d3:Venus|exposure":227,"d3:Venus|false_light":103,"d3:Venus|forsworn":1,"d3:Venus|haste_litany":3,"d3:Venus|hexed":7,"d3:Venus|isolation":119,"d3:Venus|lamp_vigil":1,"d3:Venus|ophite_insight":17,"d3:Venus|perception_fog":218,"d3:Venus|pinned":14,"d3:Venus|reckoning":84,"d3:Venus|sundered":2,"d3:Venus|veiled":19,"d4:Sun|almoners_grace":1,"d4:Sun|apostate_focus":39,"d4:Sun|bleeding":3,"d4:Sun|boon_crown_taken":1,"d4:Sun|braced":47,"d4:Sun|burning":15,"d4:Sun|cantors_tuning_fork_work":3,"d4:Sun|chilled":25,"d4:Sun|confessors_clarity":9,"d4:Sun|debility":15,"d4:Sun|demanded":29,"d4:Sun|dread":17,"d4:Sun|entangled":1,"d4:Sun|exposure":139,"d4:Sun|false_light":63,"d4:Sun|haste_litany":1,"d4:Sun|hexed":2,"d4:Sun|iron_skin":2,"d4:Sun|isolation":27,"d4:Sun|lamp_vigil":1,"d4:Sun|ophite_insight":14,"d4:Sun|perception_fog":275,"d4:Sun|pinned":5,"d4:Sun|reckoning":68,"d4:Sun|serpents_seam":4,"d4:Sun|sovereign_mark":5,"d4:Sun|sun_coin_work":1,"d4:Sun|sundered":88,"d4:Sun|veiled":21,"d5:Mars|almoners_grace":1,"d5:Mars|apostate_focus":21,"d5:Mars|bitter_ward":1,"d5:Mars|bleeding":13,"d5:Mars|braced":28,"d5:Mars|burning":16,"d5:Mars|cantors_tuning_fork_work":1,"d5:Mars|chilled":2,"d5:Mars|confessors_clarity":3,"d5:Mars|crown_decree":1,"d5:Mars|degradation":91,"d5:Mars|demanded":75,"d5:Mars|dread":4,"d5:Mars|entangled":1,"d5:Mars|exposure":80,"d5:Mars|false_light":14,"d5:Mars|halo_aegis":4,"d5:Mars|hexed":4,"d5:Mars|iron_skin":1,"d5:Mars|isolation":11,"d5:Mars|lamp_vigil":2,"d5:Mars|ophite_insight":14,"d5:Mars|perception_fog":51,"d5:Mars|pinned":93,"d5:Mars|reckoning":24,"d5:Mars|serpents_seam":4,"d5:Mars|sovereign_mark":6,"d5:Mars|sun_coin_work":1,"d5:Mars|sundered":111,"d5:Mars|veiled":24,"d5:Mars|warden_seal_work":1,"d6:Jupiter|almoners_grace":1,"d6:Jupiter|apostate_focus":6,"d6:Jupiter|bitter_ward":3,"d6:Jupiter|bleeding":16,"d6:Jupiter|boon_poverty":1,"d6:Jupiter|braced":15,"d6:Jupiter|burning":12,"d6:Jupiter|cantors_tuning_fork_work":1,"d6:Jupiter|chilled":9,"d6:Jupiter|confessors_clarity":2,"d6:Jupiter|crown_decree":1,"d6:Jupiter|degradation":27,"d6:Jupiter|demanded":65,"d6:Jupiter|dread":4,"d6:Jupiter|exposure":61,"d6:Jupiter|false_light":12,"d6:Jupiter|halo_aegis":4,"d6:Jupiter|hexed":14,"d6:Jupiter|iron_skin":1,"d6:Jupiter|lamp_vigil":3,"d6:Jupiter|ophite_insight":13,"d6:Jupiter|perception_fog":51,"d6:Jupiter|pinned":45,"d6:Jupiter|reckoning":13,"d6:Jupiter|serpents_seam":2,"d6:Jupiter|sovereign_mark":4,"d6:Jupiter|sun_coin_work":1,"d6:Jupiter|sundered":46,"d6:Jupiter|veiled":11,"d6:Jupiter|warden_seal_work":1,"d7:Saturn|almoners_grace":1,"d7:Saturn|apostate_focus":9,"d7:Saturn|bleeding":5,"d7:Saturn|braced":11,"d7:Saturn|burning":4,"d7:Saturn|cantors_tuning_fork_work":1,"d7:Saturn|chilled":8,"d7:Saturn|confessors_clarity":9,"d7:Saturn|crown_decree":2,"d7:Saturn|debility":15,"d7:Saturn|degradation":5,"d7:Saturn|demanded":36,"d7:Saturn|dread":5,"d7:Saturn|exposure":47,"d7:Saturn|false_light":7,"d7:Saturn|halo_aegis":4,"d7:Saturn|haste_litany":1,"d7:Saturn|hexed":11,"d7:Saturn|isolation":4,"d7:Saturn|lamp_vigil":4,"d7:Saturn|ophite_insight":10,"d7:Saturn|perception_fog":135,"d7:Saturn|pinned":87,"d7:Saturn|reckoning":3,"d7:Saturn|serpents_seam":3,"d7:Saturn|sovereign_mark":3,"d7:Saturn|sun_coin_work":1,"d7:Saturn|sundered":38,"d7:Saturn|veiled":10,"d7:Saturn|warden_seal_work":1}

## Relic Usage

- work: {"almoners_purse":6,"broken_halo":12,"cantors_fork":8,"confessors_glass":12,"counterfeit_sun_coin":4,"ophite_key":102,"severed_crown":4,"ward_keepers_lamp":10,"warden_portcullis_seal":3}
- transmute: {"almoners_purse":3,"broken_halo":6,"cantors_fork":2,"confessors_glass":11,"counterfeit_sun_coin":5,"ophite_key":21,"severed_crown":15,"ward_keepers_lamp":6,"warden_portcullis_seal":4}

Suspect pairs (adaptive sampling): ashborn/fallen_knight, ashborn/false_light_alchemist, ashborn/preliator_warden, cambion/false_light_alchemist, cambion/tithe_marksman, human/fallen_knight, human/false_light_alchemist, ironbound_ward/fallen_knight, ironbound_ward/false_light_alchemist, ironbound_ward/ophite_binder, ironbound_ward/rite_weaver, penitent/assassin, penitent/fallen_knight, penitent/false_light_alchemist, penitent/ophite_binder, penitent/tithe_marksman, revenant/assassin, revenant/fallen_knight, revenant/false_light_alchemist, revenant/ophite_binder, revenant/tithe_marksman, unrecorded/fallen_knight, unrecorded/false_light_alchemist, unrecorded/ophite_binder, unrecorded/preliator_warden, unrecorded/tithe_marksman, veilkin/false_light_alchemist, veilkin/preliator_warden, veilkin/tithe_marksman
