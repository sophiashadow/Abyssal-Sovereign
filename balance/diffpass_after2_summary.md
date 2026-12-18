# M7 soak summary (128 runs)

## Policies

| policy | n | win | mean depth | mean level | mean turns |
|---|---|---|---|---|---|
| baseline | 64 | 45.3% | 5.25 | 9.3 | 846 |
| specialist | 64 | 53.1% | 5.39 | 9.5 | 786 |

## Calling x policy (win rate, n)

| calling | baseline | specialist |
|---|---|---|
| assassin | 50% (8) | 38% (8) |
| fallen_knight | 12% (8) | 62% (8) |
| false_light_alchemist | 100% (8) | 88% (8) |
| occultist | 38% (8) | 0% (8) |
| ophite_binder | 25% (8) | 38% (8) |
| preliator_warden | 38% (8) | 25% (8) |
| rite_weaver | 38% (8) | 100% (8) |
| tithe_marksman | 62% (8) | 75% (8) |

## Deaths (non-random)

- d2 The Vault Enumerator: 7
- d2 bleeding: 6
- d3 Choir Cantor Prime: 5
- d3 ghoul: 4
- d2 armed audit clerk: 3
- d7 Preliator Sentinel: 3
- d4 gilded idol: 3
- d3 penance flagellant: 3
- d4 Fleet gilded idol: 3
- d5 Iron Auditor: 3
- d6 Lord Decreetory Octavius: 3
- d2 Ironbound confessor hound: 2
- d2 ghoul: 2
- d6 echo jackal: 1
- d7 Sphere gate warden: 1
- d7 Apostate Sphere gate warden: 1
- d7 Gilded Sphere gate warden: 1
- d4 Fleet processional lancer: 1
- d2 cultist of the false sun: 1
- d3 bleeding: 1

Classification: {"attrition":37,"false_light_window":5,"healing_unused_or_too_slow":10,"no_healing_available":10,"underlevelled":1}

Deaths by depth: {"d2":22,"d3":15,"d4":11,"d5":4,"d6":4,"d7":7}

Victories (policy|ending): {"baseline|serpent":19,"baseline|unwritten":10,"specialist|return":6,"specialist|serpent":5,"specialist|unwritten":23}

## Coverage

- talents_learned: 88/104
- talents_used: 47/104
- monsters_killed: 38/86
- floors_visited: 7/28
- threads_accepted: 9/24
- monsters never killed: alley_rat_matriarch, apostate_knight, archivist_severin, ash_reliquary, back_court_rat_king, binder_malakor, blind_mole_brute, blinded_witness, bond_wraith, bone_hoarder, brass_automaton, censer_elemental, chapel_penitent_warden, cistern_eel, commander_voss, crux_halberdier, ember_beetle, forge_warden_cyrus, furnace_drake, garrison_crossbowman, geometry_spider, glare_moth, grate_skitterer, heresy_tracker, jailer_of_the_seventh, kiln_brazen, ledger_wyrm, margin_stalker, marrow_leech, marshal_krell, master_smelter_prosay, miasma_spore, mire_lurker, noonday_echo, oath_debtor, ophite_construct, pact_serpent, prism_lynx, rime_slime, runaway_almoner, seal_golem, sealer_captain, seepage_toad, sepulcher_shade, tithe_homunculus, tomb_siren, unsealed_scribe, void_moth
- active talents never used: defiant_decree, flurry, margin_collapse, null_litany, philosophers_loan, pinning_volley, quiet_absolution, shadow_step, siege_breaker, slip_the_margin, solar_distillate, transmute_pain, unbroken_wall, unmake_record, unyielding_march

Mean level on first entry to each depth (policy|depth): {"baseline|d2":1.5,"baseline|d3":4.1,"baseline|d4":6.1,"baseline|d5":8.2,"baseline|d6":9.9,"baseline|d7":11.5,"specialist|d2":1.5,"specialist|d3":4.0,"specialist|d4":6.1,"specialist|d5":8.2,"specialist|d6":9.8,"specialist|d7":11.2}

Optional-content counters: {"consumable|apostate_wine":1,"consumable|bone_tincture":12,"consumable|cinder_flask":45,"consumable|dayhouse_broth_phial":5,"consumable|false_sun_prism":13,"consumable|healing_salve":128,"consumable|javelin":60,"consumable|marrow_cordial":1,"consumable|ossuary_rime_vial":26,"consumable|quicksilver_sip":4,"consumable|sanctuary_poultice":1,"consumable|scroll_of_identify":15,"consumable|scroll_of_unbind":2,"consumable|silver_spike":3,"consumable|throwing_knife":80,"consumable|vial_of_false_light":57,"consumable|wormwood_salt":5,"contract_fulfilled|the_fast":1,"contract_fulfilled|vow_of_poverty":2,"contract_signed|the_fast":1,"contract_signed|the_taken_name":1,"contract_signed|vow_of_poverty":4,"entangled|depth3":1,"entangled|depth4":1,"entangled|depth5":1,"entangled|depth7":1,"gate|by_name":553,"interact|abandoned_rite:dismantle":2,"interact|altar:tithe":6,"interact|contract_lectern:sign":6,"interact|echo_cache:read":5,"interact|merchant:buy":5,"interact|npc:service":22,"interact|npc:talk":23,"interact|ritual_circle:inscribe":7,"interact|rune_puzzle:solve_order":11,"interact|shrine:witness":6,"relic_transmuted|almoners_purse":2,"relic_transmuted|broken_halo":8,"relic_transmuted|confessors_glass":4,"relic_transmuted|counterfeit_sun_coin":1,"relic_transmuted|ophite_key":17,"relic_transmuted|severed_crown":15,"relic_transmuted|ward_keepers_lamp":4,"relic_transmuted|warden_portcullis_seal":2,"relic_worked|almoners_purse":9,"relic_worked|broken_halo":6,"relic_worked|confessors_glass":8,"relic_worked|ophite_key":51,"relic_worked|severed_crown":3,"relic_worked|ward_keepers_lamp":2,"relic_worked|warden_portcullis_seal":3,"thread_abandoned|cistern_catch_basin":18,"thread_abandoned|hermitage_silent_vow":1,"thread_abandoned|hide_from_procession":2,"thread_abandoned|loose_stitch_back_courts":1,"thread_abandoned|margin_unwritten_scroll":7,"thread_abandoned|night_cart_detour":25,"thread_abandoned|ophite_hollow_vigil":6,"thread_abandoned|velvet_appraiser_seal":2,"thread_settled|tallyman_erased_row:goal":2,"victory|return":6,"victory|serpent":24,"victory|unwritten":33}

## Sphere Identity Telemetry

- turns: {"d1:Moon":9454,"d2:Mercury":17215,"d3:Venus":12350,"d4:Sun":16506,"d5:Mars":19238,"d6:Jupiter":12757,"d7:Saturn":16945}
- damage_taken: {"d1:Moon|cold":66,"d1:Moon|fire":175,"d1:Moon|physical":399,"d2:Mercury|cold":54,"d2:Mercury|fire":37,"d2:Mercury|physical":2921,"d2:Mercury|radiant":252,"d2:Mercury|void":298,"d3:Venus|cold":128,"d3:Venus|fire":147,"d3:Venus|physical":1907,"d3:Venus|radiant":1198,"d3:Venus|void":147,"d4:Sun|cold":362,"d4:Sun|fire":86,"d4:Sun|physical":407,"d4:Sun|radiant":3261,"d4:Sun|void":160,"d5:Mars|cold":130,"d5:Mars|fire":261,"d5:Mars|physical":2210,"d5:Mars|radiant":469,"d5:Mars|void":189,"d6:Jupiter|cold":147,"d6:Jupiter|fire":166,"d6:Jupiter|physical":1542,"d6:Jupiter|radiant":348,"d6:Jupiter|void":178,"d7:Saturn|cold":113,"d7:Saturn|fire":27,"d7:Saturn|physical":2848,"d7:Saturn|radiant":372,"d7:Saturn|void":387}
- actions: {"d1:Moon|consumable":76,"d1:Moon|gate:by_name":128,"d1:Moon|interact:altar":5,"d1:Moon|interact:echo_cache":3,"d1:Moon|interact:npc":8,"d1:Moon|interact:rune_puzzle":2,"d1:Moon|interact:shrine":3,"d1:Moon|melee":217,"d1:Moon|ranged":230,"d1:Moon|relic_transmute":8,"d1:Moon|relic_work":8,"d1:Moon|talent":187,"d2:Mercury|consumable":172,"d2:Mercury|gate:by_name":106,"d2:Mercury|interact:contract_lectern":3,"d2:Mercury|interact:merchant":1,"d2:Mercury|interact:npc":9,"d2:Mercury|interact:rune_puzzle":2,"d2:Mercury|melee":632,"d2:Mercury|ranged":472,"d2:Mercury|relic_transmute":9,"d2:Mercury|relic_work":10,"d2:Mercury|talent":781,"d3:Venus|consumable":60,"d3:Venus|gate:by_name":91,"d3:Venus|interact:abandoned_rite":1,"d3:Venus|interact:altar":1,"d3:Venus|interact:npc":8,"d3:Venus|interact:ritual_circle":2,"d3:Venus|interact:rune_puzzle":4,"d3:Venus|melee":485,"d3:Venus|ranged":409,"d3:Venus|relic_transmute":2,"d3:Venus|relic_work":9,"d3:Venus|talent":759,"d4:Sun|consumable":51,"d4:Sun|gate:by_name":80,"d4:Sun|interact:contract_lectern":2,"d4:Sun|interact:echo_cache":2,"d4:Sun|interact:npc":2,"d4:Sun|interact:rune_puzzle":1,"d4:Sun|melee":542,"d4:Sun|ranged":364,"d4:Sun|relic_transmute":7,"d4:Sun|relic_work":11,"d4:Sun|talent":895,"d5:Mars|consumable":33,"d5:Mars|gate:by_name":76,"d5:Mars|interact:npc":4,"d5:Mars|interact:ritual_circle":3,"d5:Mars|melee":528,"d5:Mars|ranged":335,"d5:Mars|relic_transmute":12,"d5:Mars|relic_work":14,"d5:Mars|talent":873,"d6:Jupiter|consumable":32,"d6:Jupiter|gate:by_name":72,"d6:Jupiter|interact:abandoned_rite":1,"d6:Jupiter|interact:contract_lectern":1,"d6:Jupiter|interact:merchant":4,"d6:Jupiter|interact:npc":8,"d6:Jupiter|interact:rune_puzzle":1,"d6:Jupiter|melee":441,"d6:Jupiter|ranged":257,"d6:Jupiter|relic_transmute":5,"d6:Jupiter|relic_work":15,"d6:Jupiter|talent":854,"d7:Saturn|consumable":34,"d7:Saturn|interact:npc":6,"d7:Saturn|interact:ritual_circle":2,"d7:Saturn|interact:rune_puzzle":1,"d7:Saturn|interact:shrine":3,"d7:Saturn|melee":521,"d7:Saturn|ranged":230,"d7:Saturn|relic_transmute":10,"d7:Saturn|relic_work":15,"d7:Saturn|talent":1038}
- statuses: {"d1:Moon|bleeding":6,"d1:Moon|braced":1,"d1:Moon|burning":15,"d1:Moon|chilled":12,"d1:Moon|confessors_clarity":3,"d1:Moon|demanded":4,"d1:Moon|ophite_insight":8,"d1:Moon|perception_fog":1,"d1:Moon|pinned":8,"d2:Mercury|almoners_grace":1,"d2:Mercury|apostate_focus":8,"d2:Mercury|bleeding":24,"d2:Mercury|boon_fast":1,"d2:Mercury|boon_poverty":1,"d2:Mercury|boon_taken_name":1,"d2:Mercury|braced":32,"d2:Mercury|burning":4,"d2:Mercury|chilled":10,"d2:Mercury|degradation":43,"d2:Mercury|demanded":99,"d2:Mercury|dread":17,"d2:Mercury|exposure":4,"d2:Mercury|false_light":23,"d2:Mercury|haste_litany":1,"d2:Mercury|isolation":25,"d2:Mercury|ophite_insight":9,"d2:Mercury|perception_fog":6,"d2:Mercury|pinned":29,"d2:Mercury|reckoning":12,"d2:Mercury|serpents_seam":3,"d2:Mercury|sovereign_mark":1,"d2:Mercury|sundered":3,"d3:Venus|almoners_grace":2,"d3:Venus|apostate_focus":15,"d3:Venus|bleeding":15,"d3:Venus|braced":14,"d3:Venus|burning":18,"d3:Venus|chilled":5,"d3:Venus|confessors_clarity":1,"d3:Venus|demanded":17,"d3:Venus|dread":29,"d3:Venus|entangled":1,"d3:Venus|exposure":92,"d3:Venus|false_light":37,"d3:Venus|haste_litany":1,"d3:Venus|hexed":3,"d3:Venus|isolation":39,"d3:Venus|ophite_insight":6,"d3:Venus|perception_fog":91,"d3:Venus|pinned":10,"d3:Venus|reckoning":27,"d3:Venus|sovereign_mark":1,"d4:Sun|almoners_grace":2,"d4:Sun|apostate_focus":6,"d4:Sun|boon_poverty":2,"d4:Sun|braced":26,"d4:Sun|burning":6,"d4:Sun|chilled":14,"d4:Sun|confessors_clarity":1,"d4:Sun|crown_decree":2,"d4:Sun|debility":9,"d4:Sun|demanded":14,"d4:Sun|dread":4,"d4:Sun|entangled":1,"d4:Sun|exposure":83,"d4:Sun|false_light":30,"d4:Sun|haste_litany":1,"d4:Sun|hexed":2,"d4:Sun|isolation":5,"d4:Sun|ophite_insight":6,"d4:Sun|perception_fog":138,"d4:Sun|pinned":4,"d4:Sun|reckoning":32,"d4:Sun|serpents_seam":1,"d4:Sun|sovereign_mark":2,"d4:Sun|sundered":38,"d4:Sun|veiled":1,"d5:Mars|almoners_grace":2,"d5:Mars|apostate_focus":10,"d5:Mars|bitter_ward":2,"d5:Mars|bleeding":8,"d5:Mars|braced":13,"d5:Mars|burning":20,"d5:Mars|chilled":3,"d5:Mars|confessors_clarity":2,"d5:Mars|degradation":39,"d5:Mars|demanded":39,"d5:Mars|dread":4,"d5:Mars|entangled":1,"d5:Mars|exposure":44,"d5:Mars|false_light":7,"d5:Mars|halo_aegis":1,"d5:Mars|haste_litany":1,"d5:Mars|hexed":4,"d5:Mars|isolation":6,"d5:Mars|ophite_insight":8,"d5:Mars|perception_fog":39,"d5:Mars|pinned":49,"d5:Mars|reckoning":20,"d5:Mars|serpents_seam":4,"d5:Mars|sovereign_mark":4,"d5:Mars|sundered":48,"d5:Mars|veiled":2,"d5:Mars|warden_seal_work":1,"d6:Jupiter|almoners_grace":1,"d6:Jupiter|apostate_focus":7,"d6:Jupiter|bitter_ward":2,"d6:Jupiter|bleeding":8,"d6:Jupiter|boon_poverty":1,"d6:Jupiter|braced":13,"d6:Jupiter|burning":4,"d6:Jupiter|chilled":4,"d6:Jupiter|confessors_clarity":2,"d6:Jupiter|degradation":17,"d6:Jupiter|demanded":46,"d6:Jupiter|dread":5,"d6:Jupiter|exposure":42,"d6:Jupiter|false_light":8,"d6:Jupiter|halo_aegis":2,"d6:Jupiter|hexed":6,"d6:Jupiter|lamp_vigil":1,"d6:Jupiter|ophite_insight":8,"d6:Jupiter|perception_fog":35,"d6:Jupiter|pinned":23,"d6:Jupiter|reckoning":7,"d6:Jupiter|serpents_seam":2,"d6:Jupiter|sovereign_mark":2,"d6:Jupiter|sundered":33,"d6:Jupiter|veiled":2,"d6:Jupiter|warden_seal_work":1,"d7:Saturn|almoners_grace":1,"d7:Saturn|apostate_focus":15,"d7:Saturn|bitter_ward":1,"d7:Saturn|bleeding":9,"d7:Saturn|braced":14,"d7:Saturn|burning":1,"d7:Saturn|chilled":13,"d7:Saturn|confessors_clarity":5,"d7:Saturn|crown_decree":1,"d7:Saturn|debility":19,"d7:Saturn|degradation":2,"d7:Saturn|demanded":39,"d7:Saturn|dread":8,"d7:Saturn|entangled":1,"d7:Saturn|exposure":38,"d7:Saturn|false_light":8,"d7:Saturn|halo_aegis":3,"d7:Saturn|hexed":6,"d7:Saturn|isolation":5,"d7:Saturn|lamp_vigil":1,"d7:Saturn|ophite_insight":6,"d7:Saturn|perception_fog":134,"d7:Saturn|pinned":63,"d7:Saturn|reckoning":7,"d7:Saturn|serpents_seam":5,"d7:Saturn|sovereign_mark":5,"d7:Saturn|sundered":75,"d7:Saturn|veiled":19,"d7:Saturn|warden_seal_work":1}

## Relic Usage

- work: {"almoners_purse":9,"broken_halo":6,"confessors_glass":8,"ophite_key":51,"severed_crown":3,"ward_keepers_lamp":2,"warden_portcullis_seal":3}
- transmute: {"almoners_purse":2,"broken_halo":8,"confessors_glass":4,"counterfeit_sun_coin":1,"ophite_key":17,"severed_crown":15,"ward_keepers_lamp":4,"warden_portcullis_seal":2}

Suspect pairs (adaptive sampling): 
