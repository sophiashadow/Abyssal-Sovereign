# M7 soak summary (256 runs)

## Policies

| policy | n | win | mean depth | mean level | mean turns |
|---|---|---|---|---|---|
| baseline | 128 | 25.0% | 4.50 | 7.2 | 739 |
| specialist | 128 | 25.8% | 4.70 | 7.4 | 742 |

## Calling x policy (win rate, n)

| calling | baseline | specialist |
|---|---|---|
| assassin | 19% (16) | 31% (16) |
| fallen_knight | 12% (16) | 6% (16) |
| false_light_alchemist | 62% (16) | 81% (16) |
| occultist | 75% (16) | 0% (16) |
| ophite_binder | 6% (16) | 19% (16) |
| preliator_warden | 19% (16) | 12% (16) |
| rite_weaver | 6% (16) | 38% (16) |
| tithe_marksman | 0% (16) | 19% (16) |

## Deaths (non-random)

- d3 Choir Cantor Prime: 37
- d4 Noonday Cantor Vael: 16
- d5 Iron Auditor: 16
- d6 Lord Decreetory Octavius: 8
- d2 The Vault Enumerator: 8
- d4 gilded idol: 7
- d7 Preliator Sentinel: 6
- d5 ossuary centurion: 6
- d5 pendulum ward: 6
- d2 ghoul: 4
- d3 ghoul: 4
- d2 bleeding: 3
- d2 confessor hound: 3
- d4 ossuary wight: 3
- d2 tithe bailiff: 3
- d4 processional lancer: 3
- d3 brass chorister: 2
- d3 false-sun wisp: 2
- d3 cultist of the false sun: 2
- d2 armed audit clerk: 2

Classification: {"attrition":102,"false_light_window":36,"healing_unused_or_too_slow":18,"no_healing_available":31,"underlevelled":2}

Deaths by depth: {"d1":1,"d2":34,"d3":56,"d4":41,"d5":38,"d6":9,"d7":10}

Victories (policy|ending): {"baseline|serpent":15,"baseline|unwritten":17,"specialist|return":3,"specialist|serpent":4,"specialist|unwritten":26}

## Coverage

- talents_learned: 65/104
- talents_used: 39/104
- monsters_killed: 38/86
- floors_visited: 7/28
- threads_accepted: 9/24
- monsters never killed: alley_rat_matriarch, apostate_knight, archivist_severin, ash_reliquary, back_court_rat_king, binder_malakor, blind_mole_brute, blinded_witness, bond_wraith, bone_hoarder, brass_automaton, censer_elemental, chapel_penitent_warden, cistern_eel, commander_voss, crux_halberdier, ember_beetle, forge_warden_cyrus, furnace_drake, garrison_crossbowman, geometry_spider, glare_moth, grate_skitterer, heresy_tracker, jailer_of_the_seventh, kiln_brazen, ledger_wyrm, margin_stalker, marrow_leech, marshal_krell, master_smelter_prosay, miasma_spore, mire_lurker, noonday_echo, oath_debtor, ophite_construct, pact_serpent, prism_lynx, rime_slime, runaway_almoner, seal_golem, sealer_captain, seepage_toad, sepulcher_shade, tithe_homunculus, tomb_siren, unsealed_scribe, void_moth
- active talents never used: defiant_decree, erasure_seal, execution_bolt, fade_to_ash, flurry, margin_collapse, null_litany, ophite_ward, philosophers_loan, pinning_volley, quiet_absolution, rite_blink, shadow_step, siege_breaker, slip_the_margin, solar_distillate, transmute_pain, unbroken_wall, unmake_record, unwork_chains, unyielding_march, vault_step, void_tether

Mean level on first entry to each depth (policy|depth): {"baseline|d2":1.5,"baseline|d3":3.6,"baseline|d4":5.6,"baseline|d5":7.4,"baseline|d6":8.8,"baseline|d7":10.5,"specialist|d2":1.5,"specialist|d3":3.6,"specialist|d4":5.5,"specialist|d5":7.3,"specialist|d6":8.9,"specialist|d7":10.6}

Optional-content counters: {"consumable|abyssal_shard_dart":5,"consumable|barbed_dart":6,"consumable|bone_tincture":32,"consumable|cinder_flask":90,"consumable|clarion_drops":3,"consumable|dayhouse_broth_phial":10,"consumable|false_sun_prism":12,"consumable|healing_salve":347,"consumable|iron_bark_tonic":4,"consumable|javelin":120,"consumable|lamp_oil_sip":1,"consumable|marrow_cordial":4,"consumable|ossuary_rime_vial":46,"consumable|quicksilver_sip":5,"consumable|salt_shrapnel_bomb":7,"consumable|sanctuary_poultice":9,"consumable|scroll_of_identify":27,"consumable|scroll_of_unbind":2,"consumable|silver_spike":7,"consumable|sunflare_capsule":5,"consumable|throwing_knife":150,"consumable|vial_of_false_light":100,"consumable|wormwood_salt":6,"contract_broken|the_fast":2,"contract_fulfilled|the_crown_taken":1,"contract_fulfilled|the_fast":2,"contract_signed|the_crown_taken":2,"contract_signed|the_fast":4,"contract_signed|vow_of_poverty":1,"entangled|depth3":6,"entangled|depth4":2,"gate|by_name":921,"interact|abandoned_rite:dismantle":12,"interact|altar:tithe":7,"interact|challenge:default":2,"interact|contract_lectern:sign":7,"interact|echo_cache:read":15,"interact|merchant:buy":3,"interact|npc:service":35,"interact|npc:talk":36,"interact|ritual_circle:attest":1,"interact|ritual_circle:drain":1,"interact|ritual_circle:inscribe":9,"interact|rune_puzzle:solve_order":14,"interact|sanctuary_hearth:rest_quiet":1,"interact|shrine:witness":19,"interact|vault_gate:key":5,"relic_transmuted|almoners_purse":3,"relic_transmuted|broken_halo":5,"relic_transmuted|cantors_fork":3,"relic_transmuted|confessors_glass":10,"relic_transmuted|counterfeit_sun_coin":4,"relic_transmuted|ophite_key":24,"relic_transmuted|severed_crown":11,"relic_transmuted|ward_keepers_lamp":3,"relic_transmuted|warden_portcullis_seal":2,"relic_worked|almoners_purse":9,"relic_worked|broken_halo":11,"relic_worked|cantors_fork":6,"relic_worked|confessors_glass":13,"relic_worked|counterfeit_sun_coin":4,"relic_worked|ophite_key":87,"relic_worked|severed_crown":7,"relic_worked|ward_keepers_lamp":2,"relic_worked|warden_portcullis_seal":5,"thread_abandoned|cistern_catch_basin":14,"thread_abandoned|hermitage_silent_vow":2,"thread_abandoned|hide_from_procession":4,"thread_abandoned|loose_stitch_back_courts":2,"thread_abandoned|margin_unwritten_scroll":7,"thread_abandoned|night_cart_detour":40,"thread_abandoned|ophite_hollow_vigil":7,"thread_settled|tallyman_erased_row:goal":3,"victory|return":3,"victory|serpent":19,"victory|unwritten":43}

## Sphere Identity Telemetry

- turns: {"d1:Moon":24535,"d2:Mercury":36014,"d3:Venus":32289,"d4:Sun":34335,"d5:Mars":29996,"d6:Jupiter":22314,"d7:Saturn":10121}
- damage_taken: {"d1:Moon|cold":78,"d1:Moon|fire":294,"d1:Moon|physical":818,"d2:Mercury|cold":328,"d2:Mercury|fire":202,"d2:Mercury|physical":5632,"d2:Mercury|radiant":523,"d2:Mercury|void":617,"d3:Venus|cold":81,"d3:Venus|fire":717,"d3:Venus|physical":6715,"d3:Venus|radiant":3312,"d3:Venus|void":412,"d4:Sun|cold":1030,"d4:Sun|fire":295,"d4:Sun|physical":1035,"d4:Sun|radiant":6693,"d4:Sun|void":235,"d5:Mars|cold":414,"d5:Mars|fire":292,"d5:Mars|physical":6528,"d5:Mars|radiant":823,"d5:Mars|void":269,"d6:Jupiter|cold":53,"d6:Jupiter|fire":129,"d6:Jupiter|physical":3383,"d6:Jupiter|radiant":422,"d6:Jupiter|void":181,"d7:Saturn|cold":59,"d7:Saturn|fire":90,"d7:Saturn|physical":3134,"d7:Saturn|radiant":419,"d7:Saturn|void":240}
- actions: {"d1:Moon|consumable":155,"d1:Moon|gate:by_name":254,"d1:Moon|interact:abandoned_rite":2,"d1:Moon|interact:altar":3,"d1:Moon|interact:echo_cache":2,"d1:Moon|interact:npc":32,"d1:Moon|interact:rune_puzzle":6,"d1:Moon|interact:shrine":9,"d1:Moon|melee":463,"d1:Moon|ranged":442,"d1:Moon|relic_transmute":16,"d1:Moon|relic_work":16,"d1:Moon|talent":431,"d2:Mercury|consumable":348,"d2:Mercury|gate:by_name":220,"d2:Mercury|interact:abandoned_rite":4,"d2:Mercury|interact:contract_lectern":5,"d2:Mercury|interact:echo_cache":6,"d2:Mercury|interact:merchant":2,"d2:Mercury|interact:npc":4,"d2:Mercury|interact:vault_gate":1,"d2:Mercury|melee":1492,"d2:Mercury|ranged":892,"d2:Mercury|relic_transmute":9,"d2:Mercury|relic_work":20,"d2:Mercury|talent":1342,"d3:Venus|consumable":227,"d3:Venus|gate:by_name":164,"d3:Venus|interact:abandoned_rite":2,"d3:Venus|interact:altar":3,"d3:Venus|interact:challenge":2,"d3:Venus|interact:echo_cache":4,"d3:Venus|interact:npc":14,"d3:Venus|interact:ritual_circle":8,"d3:Venus|interact:rune_puzzle":3,"d3:Venus|melee":1353,"d3:Venus|ranged":833,"d3:Venus|relic_transmute":7,"d3:Venus|relic_work":23,"d3:Venus|talent":1879,"d4:Sun|consumable":110,"d4:Sun|gate:by_name":123,"d4:Sun|interact:abandoned_rite":1,"d4:Sun|interact:contract_lectern":2,"d4:Sun|interact:merchant":1,"d4:Sun|interact:npc":6,"d4:Sun|interact:sanctuary_hearth":1,"d4:Sun|interact:shrine":5,"d4:Sun|interact:vault_gate":1,"d4:Sun|melee":1192,"d4:Sun|ranged":671,"d4:Sun|relic_transmute":12,"d4:Sun|relic_work":22,"d4:Sun|talent":1450,"d5:Mars|consumable":78,"d5:Mars|gate:by_name":85,"d5:Mars|interact:abandoned_rite":1,"d5:Mars|interact:echo_cache":2,"d5:Mars|interact:npc":9,"d5:Mars|interact:ritual_circle":3,"d5:Mars|interact:rune_puzzle":2,"d5:Mars|interact:vault_gate":2,"d5:Mars|melee":1015,"d5:Mars|ranged":569,"d5:Mars|relic_transmute":14,"d5:Mars|relic_work":23,"d5:Mars|talent":1309,"d6:Jupiter|consumable":43,"d6:Jupiter|gate:by_name":75,"d6:Jupiter|interact:abandoned_rite":2,"d6:Jupiter|interact:altar":1,"d6:Jupiter|interact:npc":2,"d6:Jupiter|interact:rune_puzzle":3,"d6:Jupiter|interact:vault_gate":1,"d6:Jupiter|melee":604,"d6:Jupiter|ranged":502,"d6:Jupiter|relic_transmute":4,"d6:Jupiter|relic_work":21,"d6:Jupiter|talent":923,"d7:Saturn|consumable":37,"d7:Saturn|interact:echo_cache":1,"d7:Saturn|interact:npc":4,"d7:Saturn|interact:shrine":5,"d7:Saturn|melee":444,"d7:Saturn|ranged":442,"d7:Saturn|relic_transmute":3,"d7:Saturn|relic_work":19,"d7:Saturn|talent":820}
- statuses: {"d1:Moon|apostate_focus":1,"d1:Moon|bleeding":6,"d1:Moon|braced":3,"d1:Moon|burning":26,"d1:Moon|chilled":19,"d1:Moon|confessors_clarity":9,"d1:Moon|demanded":6,"d1:Moon|ophite_insight":16,"d1:Moon|pinned":17,"d2:Mercury|almoners_grace":1,"d2:Mercury|apostate_focus":36,"d2:Mercury|bleeding":35,"d2:Mercury|boon_fast":4,"d2:Mercury|boon_poverty":1,"d2:Mercury|braced":94,"d2:Mercury|burning":7,"d2:Mercury|chilled":33,"d2:Mercury|confessors_clarity":1,"d2:Mercury|degradation":96,"d2:Mercury|demanded":219,"d2:Mercury|dread":41,"d2:Mercury|exposure":14,"d2:Mercury|false_light":58,"d2:Mercury|haste_litany":2,"d2:Mercury|hexed":3,"d2:Mercury|isolation":39,"d2:Mercury|ophite_insight":18,"d2:Mercury|perception_fog":12,"d2:Mercury|pinned":73,"d2:Mercury|reckoning":23,"d2:Mercury|sundered":2,"d2:Mercury|veiled":10,"d3:Venus|almoners_grace":2,"d3:Venus|apostate_focus":53,"d3:Venus|bleeding":37,"d3:Venus|braced":82,"d3:Venus|burning":50,"d3:Venus|cantors_tuning_fork_work":1,"d3:Venus|confessors_clarity":3,"d3:Venus|demanded":36,"d3:Venus|dread":98,"d3:Venus|entangled":6,"d3:Venus|exposure":230,"d3:Venus|false_light":110,"d3:Venus|forsworn":2,"d3:Venus|hexed":10,"d3:Venus|isolation":117,"d3:Venus|ophite_insight":17,"d3:Venus|perception_fog":220,"d3:Venus|pinned":13,"d3:Venus|reckoning":87,"d3:Venus|serpents_seam":1,"d3:Venus|sundered":3,"d3:Venus|veiled":25,"d4:Sun|almoners_grace":2,"d4:Sun|apostate_focus":46,"d4:Sun|bleeding":5,"d4:Sun|boon_crown_taken":2,"d4:Sun|braced":50,"d4:Sun|burning":17,"d4:Sun|cantors_tuning_fork_work":2,"d4:Sun|chilled":25,"d4:Sun|confessors_clarity":9,"d4:Sun|debility":16,"d4:Sun|demanded":27,"d4:Sun|dread":18,"d4:Sun|entangled":2,"d4:Sun|exposure":140,"d4:Sun|false_light":70,"d4:Sun|haste_litany":3,"d4:Sun|hexed":1,"d4:Sun|iron_skin":2,"d4:Sun|isolation":29,"d4:Sun|ophite_insight":13,"d4:Sun|perception_fog":286,"d4:Sun|pinned":6,"d4:Sun|reckoning":78,"d4:Sun|serpents_seam":3,"d4:Sun|sovereign_mark":5,"d4:Sun|sun_coin_work":1,"d4:Sun|sundered":84,"d4:Sun|veiled":31,"d5:Mars|almoners_grace":2,"d5:Mars|apostate_focus":28,"d5:Mars|bitter_ward":2,"d5:Mars|bleeding":15,"d5:Mars|braced":52,"d5:Mars|burning":22,"d5:Mars|cantors_tuning_fork_work":1,"d5:Mars|chilled":6,"d5:Mars|confessors_clarity":5,"d5:Mars|crown_decree":2,"d5:Mars|degradation":107,"d5:Mars|demanded":84,"d5:Mars|dread":4,"d5:Mars|exposure":80,"d5:Mars|false_light":11,"d5:Mars|halo_aegis":3,"d5:Mars|hexed":5,"d5:Mars|iron_skin":1,"d5:Mars|isolation":11,"d5:Mars|ophite_insight":10,"d5:Mars|perception_fog":54,"d5:Mars|pinned":80,"d5:Mars|reckoning":25,"d5:Mars|serpents_seam":3,"d5:Mars|sovereign_mark":6,"d5:Mars|sun_coin_work":1,"d5:Mars|sundered":128,"d5:Mars|veiled":31,"d5:Mars|warden_seal_work":1,"d6:Jupiter|almoners_grace":1,"d6:Jupiter|apostate_focus":13,"d6:Jupiter|bitter_ward":4,"d6:Jupiter|bleeding":14,"d6:Jupiter|braced":10,"d6:Jupiter|burning":9,"d6:Jupiter|cantors_tuning_fork_work":1,"d6:Jupiter|chilled":8,"d6:Jupiter|confessors_clarity":2,"d6:Jupiter|crown_decree":3,"d6:Jupiter|degradation":18,"d6:Jupiter|demanded":56,"d6:Jupiter|dread":6,"d6:Jupiter|exposure":61,"d6:Jupiter|false_light":8,"d6:Jupiter|halo_aegis":4,"d6:Jupiter|hexed":20,"d6:Jupiter|iron_skin":1,"d6:Jupiter|lamp_vigil":2,"d6:Jupiter|ophite_insight":7,"d6:Jupiter|perception_fog":42,"d6:Jupiter|pinned":40,"d6:Jupiter|reckoning":8,"d6:Jupiter|serpents_seam":2,"d6:Jupiter|sovereign_mark":5,"d6:Jupiter|sun_coin_work":1,"d6:Jupiter|sundered":44,"d6:Jupiter|veiled":10,"d6:Jupiter|warden_seal_work":2,"d7:Saturn|almoners_grace":1,"d7:Saturn|apostate_focus":20,"d7:Saturn|bleeding":6,"d7:Saturn|braced":8,"d7:Saturn|burning":2,"d7:Saturn|cantors_tuning_fork_work":1,"d7:Saturn|chilled":6,"d7:Saturn|confessors_clarity":6,"d7:Saturn|crown_decree":2,"d7:Saturn|debility":19,"d7:Saturn|degradation":13,"d7:Saturn|demanded":35,"d7:Saturn|dread":10,"d7:Saturn|exposure":54,"d7:Saturn|false_light":9,"d7:Saturn|halo_aegis":4,"d7:Saturn|hexed":14,"d7:Saturn|isolation":9,"d7:Saturn|lamp_vigil":1,"d7:Saturn|ophite_insight":6,"d7:Saturn|perception_fog":145,"d7:Saturn|pinned":79,"d7:Saturn|reckoning":5,"d7:Saturn|serpents_seam":1,"d7:Saturn|sovereign_mark":2,"d7:Saturn|sun_coin_work":1,"d7:Saturn|sundered":44,"d7:Saturn|veiled":13,"d7:Saturn|warden_seal_work":2}

## Relic Usage

- work: {"almoners_purse":9,"broken_halo":11,"cantors_fork":6,"confessors_glass":13,"counterfeit_sun_coin":4,"ophite_key":87,"severed_crown":7,"ward_keepers_lamp":2,"warden_portcullis_seal":5}
- transmute: {"almoners_purse":3,"broken_halo":5,"cantors_fork":3,"confessors_glass":10,"counterfeit_sun_coin":4,"ophite_key":24,"severed_crown":11,"ward_keepers_lamp":3,"warden_portcullis_seal":2}

Suspect pairs (adaptive sampling): ashborn/false_light_alchemist, ashborn/preliator_warden, cambion/false_light_alchemist, cambion/ophite_binder, cambion/preliator_warden, cambion/tithe_marksman, human/assassin, human/fallen_knight, human/false_light_alchemist, human/tithe_marksman, ironbound_ward/fallen_knight, ironbound_ward/false_light_alchemist, ironbound_ward/ophite_binder, ironbound_ward/preliator_warden, ironbound_ward/rite_weaver, penitent/assassin, penitent/fallen_knight, penitent/preliator_warden, penitent/tithe_marksman, revenant/assassin, revenant/false_light_alchemist, revenant/preliator_warden, unrecorded/assassin, unrecorded/fallen_knight, unrecorded/false_light_alchemist, unrecorded/ophite_binder, unrecorded/preliator_warden, unrecorded/tithe_marksman, veilkin/fallen_knight, veilkin/ophite_binder, veilkin/preliator_warden, veilkin/rite_weaver, veilkin/tithe_marksman
