# M7 soak summary (128 runs)

## Policies

| policy | n | win | mean depth | mean level | mean turns |
|---|---|---|---|---|---|
| baseline | 64 | 62.5% | 5.72 | 10.4 | 934 |
| specialist | 64 | 64.1% | 5.77 | 10.3 | 852 |

## Calling x policy (win rate, n)

| calling | baseline | specialist |
|---|---|---|
| assassin | 75% (8) | 88% (8) |
| fallen_knight | 50% (8) | 62% (8) |
| false_light_alchemist | 88% (8) | 100% (8) |
| occultist | 75% (8) | 25% (8) |
| ophite_binder | 25% (8) | 12% (8) |
| preliator_warden | 88% (8) | 50% (8) |
| rite_weaver | 25% (8) | 88% (8) |
| tithe_marksman | 75% (8) | 88% (8) |

## Deaths (non-random)

- d2 The Vault Enumerator: 6
- d2 bleeding: 4
- d5 Ashen ossuary centurion: 3
- d3 Choir Cantor Prime: 3
- d2 ghoul: 3
- d4 processional lancer: 2
- d3 brass chorister: 2
- d5 Iron Auditor: 2
- d3 Fleet penance flagellant: 1
- d5 Ironbound pendulum ward: 1
- d4 Noonday Cantor Vael: 1
- d2 cultist of the false sun: 1
- d7 Sealed Sphere gate warden: 1
- d2 Gilded ghoul: 1
- d7 forsworn shade: 1
- d2 Ashen tithe bailiff: 1
- d2 confessor hound: 1
- d3 penance flagellant: 1
- d5 smoldering embers: 1
- d3 broken cantor: 1

Classification: {"attrition":27,"false_light_window":6,"healing_unused_or_too_slow":2,"no_healing_available":9,"underlevelled":1}

Deaths by depth: {"d2":17,"d3":9,"d4":4,"d5":10,"d6":3,"d7":2}

Victories (policy|ending): {"baseline|return":2,"baseline|serpent":21,"baseline|unwritten":17,"specialist|return":4,"specialist|serpent":4,"specialist|unwritten":33}

## Coverage

- talents_learned: 88/104
- talents_used: 45/104
- monsters_killed: 38/86
- floors_visited: 7/28
- threads_accepted: 9/24
- monsters never killed: alley_rat_matriarch, apostate_knight, archivist_severin, ash_reliquary, back_court_rat_king, binder_malakor, blind_mole_brute, blinded_witness, bond_wraith, bone_hoarder, brass_automaton, censer_elemental, chapel_penitent_warden, cistern_eel, commander_voss, crux_halberdier, ember_beetle, forge_warden_cyrus, furnace_drake, garrison_crossbowman, geometry_spider, glare_moth, grate_skitterer, heresy_tracker, jailer_of_the_seventh, kiln_brazen, ledger_wyrm, margin_stalker, marrow_leech, marshal_krell, master_smelter_prosay, miasma_spore, mire_lurker, noonday_echo, oath_debtor, ophite_construct, pact_serpent, prism_lynx, rime_slime, runaway_almoner, seal_golem, sealer_captain, seepage_toad, sepulcher_shade, tithe_homunculus, tomb_siren, unsealed_scribe, void_moth
- active talents never used: defiant_decree, erasure_seal, execution_bolt, fade_to_ash, flurry, margin_collapse, null_litany, philosophers_loan, pinning_volley, quiet_absolution, shadow_step, solar_distillate, transmute_pain, unbroken_wall, unmake_record, unwork_chains, unyielding_march

Mean level on first entry to each depth (policy|depth): {"baseline|d2":1.5,"baseline|d3":4.1,"baseline|d4":6.0,"baseline|d5":8.0,"baseline|d6":9.8,"baseline|d7":11.5,"specialist|d2":1.5,"specialist|d3":4.0,"specialist|d4":6.0,"specialist|d5":7.9,"specialist|d6":9.6,"specialist|d7":11.4}

Optional-content counters: {"consumable|apostate_wine":2,"consumable|bone_tincture":9,"consumable|cinder_flask":50,"consumable|clarion_drops":1,"consumable|dayhouse_broth_phial":4,"consumable|false_sun_prism":17,"consumable|healing_salve":101,"consumable|javelin":59,"consumable|lamp_oil_sip":1,"consumable|ossuary_rime_vial":26,"consumable|quicksilver_sip":4,"consumable|sanctuary_poultice":1,"consumable|scroll_of_identify":14,"consumable|scroll_of_unbind":2,"consumable|silver_spike":3,"consumable|sunflare_capsule":2,"consumable|throwing_knife":86,"consumable|vial_of_false_light":65,"consumable|wormwood_salt":2,"contract_broken|the_fast":1,"contract_fulfilled|the_fast":1,"contract_fulfilled|vow_of_poverty":1,"contract_signed|the_crown_taken":1,"contract_signed|the_fast":2,"contract_signed|vow_of_poverty":3,"entangled|depth2":1,"entangled|depth4":2,"entangled|depth6":1,"gate|by_name":604,"gate|given_back":3,"interact|abandoned_rite:dismantle":2,"interact|altar:tithe":8,"interact|challenge:default":4,"interact|contract_lectern:sign":6,"interact|echo_cache:read":8,"interact|merchant:buy":1,"interact|npc:service":22,"interact|npc:talk":23,"interact|ritual_circle:inscribe":3,"interact|rune_puzzle:solve_order":12,"interact|sanctuary_hearth:rest_quiet":2,"interact|shrine:witness":7,"relic_transmuted|almoners_purse":1,"relic_transmuted|broken_halo":11,"relic_transmuted|cantors_fork":2,"relic_transmuted|confessors_glass":4,"relic_transmuted|counterfeit_sun_coin":1,"relic_transmuted|ophite_key":20,"relic_transmuted|severed_crown":10,"relic_transmuted|ward_keepers_lamp":3,"relic_worked|almoners_purse":24,"relic_worked|broken_halo":3,"relic_worked|cantors_fork":9,"relic_worked|confessors_glass":9,"relic_worked|ophite_key":36,"relic_worked|severed_crown":2,"relic_worked|ward_keepers_lamp":14,"thread_abandoned|cistern_catch_basin":27,"thread_abandoned|hermitage_silent_vow":1,"thread_abandoned|hide_from_procession":2,"thread_abandoned|loose_stitch_back_courts":2,"thread_abandoned|margin_unwritten_scroll":8,"thread_abandoned|night_cart_detour":28,"thread_abandoned|ophite_hollow_vigil":4,"thread_abandoned|velvet_appraiser_seal":2,"thread_settled|tallyman_erased_row:goal":1,"victory|return":6,"victory|serpent":25,"victory|unwritten":50}

## Sphere Identity Telemetry

- turns: {"d1:Moon":9441,"d2:Mercury":18661,"d3:Venus":16265,"d4:Sun":16835,"d5:Mars":21955,"d6:Jupiter":21275,"d7:Saturn":9829}
- damage_taken: {"d1:Moon|cold":66,"d1:Moon|fire":175,"d1:Moon|physical":395,"d2:Mercury|cold":45,"d2:Mercury|fire":64,"d2:Mercury|physical":2770,"d2:Mercury|radiant":223,"d2:Mercury|void":308,"d3:Venus|cold":26,"d3:Venus|fire":186,"d3:Venus|physical":1803,"d3:Venus|radiant":1027,"d3:Venus|void":199,"d4:Sun|cold":248,"d4:Sun|fire":115,"d4:Sun|physical":655,"d4:Sun|radiant":1820,"d4:Sun|void":105,"d5:Mars|cold":85,"d5:Mars|fire":491,"d5:Mars|physical":3096,"d5:Mars|radiant":380,"d5:Mars|void":233,"d6:Jupiter|cold":31,"d6:Jupiter|fire":149,"d6:Jupiter|physical":2088,"d6:Jupiter|radiant":449,"d6:Jupiter|void":170,"d7:Saturn|cold":35,"d7:Saturn|fire":59,"d7:Saturn|physical":1958,"d7:Saturn|radiant":222,"d7:Saturn|void":225}
- actions: {"d1:Moon|consumable":76,"d1:Moon|gate:by_name":128,"d1:Moon|interact:altar":5,"d1:Moon|interact:echo_cache":3,"d1:Moon|interact:npc":8,"d1:Moon|interact:rune_puzzle":2,"d1:Moon|interact:shrine":3,"d1:Moon|melee":208,"d1:Moon|ranged":235,"d1:Moon|relic_transmute":8,"d1:Moon|relic_work":8,"d1:Moon|talent":190,"d2:Mercury|consumable":172,"d2:Mercury|gate:by_name":111,"d2:Mercury|interact:contract_lectern":2,"d2:Mercury|interact:merchant":1,"d2:Mercury|interact:npc":9,"d2:Mercury|interact:rune_puzzle":2,"d2:Mercury|melee":625,"d2:Mercury|ranged":488,"d2:Mercury|relic_transmute":10,"d2:Mercury|relic_work":10,"d2:Mercury|talent":780,"d3:Venus|consumable":64,"d3:Venus|gate:by_name":101,"d3:Venus|interact:altar":3,"d3:Venus|interact:challenge":2,"d3:Venus|interact:echo_cache":3,"d3:Venus|interact:npc":12,"d3:Venus|interact:ritual_circle":3,"d3:Venus|interact:rune_puzzle":2,"d3:Venus|interact:sanctuary_hearth":2,"d3:Venus|melee":491,"d3:Venus|ranged":435,"d3:Venus|relic_transmute":3,"d3:Venus|relic_work":14,"d3:Venus|talent":742,"d4:Sun|consumable":34,"d4:Sun|gate:by_name":97,"d4:Sun|interact:contract_lectern":1,"d4:Sun|interact:echo_cache":2,"d4:Sun|interact:npc":4,"d4:Sun|interact:rune_puzzle":1,"d4:Sun|interact:shrine":2,"d4:Sun|melee":495,"d4:Sun|ranged":515,"d4:Sun|relic_transmute":5,"d4:Sun|relic_work":16,"d4:Sun|talent":902,"d5:Mars|consumable":57,"d5:Mars|gate:by_name":87,"d5:Mars|interact:abandoned_rite":2,"d5:Mars|interact:challenge":1,"d5:Mars|interact:npc":2,"d5:Mars|interact:rune_puzzle":2,"d5:Mars|melee":651,"d5:Mars|ranged":515,"d5:Mars|relic_transmute":14,"d5:Mars|relic_work":16,"d5:Mars|talent":1119,"d6:Jupiter|consumable":24,"d6:Jupiter|gate:by_name":80,"d6:Jupiter|gate:given_back":3,"d6:Jupiter|interact:contract_lectern":3,"d6:Jupiter|interact:npc":6,"d6:Jupiter|interact:rune_puzzle":1,"d6:Jupiter|melee":590,"d6:Jupiter|ranged":407,"d6:Jupiter|relic_transmute":6,"d6:Jupiter|relic_work":15,"d6:Jupiter|talent":1047,"d7:Saturn|consumable":22,"d7:Saturn|interact:challenge":1,"d7:Saturn|interact:npc":4,"d7:Saturn|interact:rune_puzzle":2,"d7:Saturn|interact:shrine":2,"d7:Saturn|melee":318,"d7:Saturn|ranged":369,"d7:Saturn|relic_transmute":6,"d7:Saturn|relic_work":18,"d7:Saturn|talent":1031}
- statuses: {"d1:Moon|bleeding":6,"d1:Moon|braced":1,"d1:Moon|burning":15,"d1:Moon|chilled":11,"d1:Moon|confessors_clarity":3,"d1:Moon|demanded":5,"d1:Moon|ophite_insight":8,"d1:Moon|perception_fog":1,"d1:Moon|pinned":7,"d2:Mercury|almoners_grace":1,"d2:Mercury|apostate_focus":8,"d2:Mercury|bleeding":25,"d2:Mercury|boon_fast":1,"d2:Mercury|boon_poverty":1,"d2:Mercury|braced":21,"d2:Mercury|burning":5,"d2:Mercury|chilled":7,"d2:Mercury|degradation":41,"d2:Mercury|demanded":107,"d2:Mercury|dread":15,"d2:Mercury|entangled":1,"d2:Mercury|exposure":1,"d2:Mercury|false_light":24,"d2:Mercury|haste_litany":1,"d2:Mercury|isolation":27,"d2:Mercury|lamp_vigil":1,"d2:Mercury|ophite_insight":8,"d2:Mercury|pinned":35,"d2:Mercury|reckoning":12,"d2:Mercury|serpents_seam":3,"d2:Mercury|sovereign_mark":1,"d3:Venus|almoners_grace":5,"d3:Venus|apostate_focus":11,"d3:Venus|bleeding":10,"d3:Venus|braced":11,"d3:Venus|burning":14,"d3:Venus|cantors_tuning_fork_work":1,"d3:Venus|chilled":3,"d3:Venus|confessors_clarity":1,"d3:Venus|demanded":14,"d3:Venus|dread":29,"d3:Venus|exposure":83,"d3:Venus|false_light":45,"d3:Venus|haste_litany":2,"d3:Venus|hexed":6,"d3:Venus|isolation":54,"d3:Venus|lamp_vigil":2,"d3:Venus|ophite_insight":5,"d3:Venus|perception_fog":99,"d3:Venus|pinned":12,"d3:Venus|reckoning":26,"d4:Sun|almoners_grace":5,"d4:Sun|apostate_focus":11,"d4:Sun|bleeding":2,"d4:Sun|boon_poverty":1,"d4:Sun|braced":8,"d4:Sun|burning":9,"d4:Sun|cantors_tuning_fork_work":2,"d4:Sun|chilled":15,"d4:Sun|confessors_clarity":4,"d4:Sun|debility":5,"d4:Sun|demanded":17,"d4:Sun|dread":7,"d4:Sun|entangled":2,"d4:Sun|exposure":69,"d4:Sun|false_light":26,"d4:Sun|haste_litany":1,"d4:Sun|isolation":13,"d4:Sun|lamp_vigil":2,"d4:Sun|ophite_insight":5,"d4:Sun|perception_fog":168,"d4:Sun|pinned":6,"d4:Sun|reckoning":40,"d4:Sun|serpents_seam":1,"d4:Sun|sovereign_mark":1,"d4:Sun|sundered":9,"d5:Mars|almoners_grace":5,"d5:Mars|apostate_focus":13,"d5:Mars|bitter_ward":1,"d5:Mars|bleeding":13,"d5:Mars|braced":23,"d5:Mars|burning":25,"d5:Mars|cantors_tuning_fork_work":2,"d5:Mars|chilled":3,"d5:Mars|confessors_clarity":3,"d5:Mars|degradation":60,"d5:Mars|demanded":48,"d5:Mars|dread":4,"d5:Mars|exposure":52,"d5:Mars|false_light":11,"d5:Mars|hexed":6,"d5:Mars|isolation":16,"d5:Mars|lamp_vigil":3,"d5:Mars|ophite_insight":4,"d5:Mars|perception_fog":42,"d5:Mars|pinned":65,"d5:Mars|reckoning":21,"d5:Mars|serpents_seam":4,"d5:Mars|sovereign_mark":6,"d5:Mars|sundered":61,"d5:Mars|veiled":7,"d6:Jupiter|almoners_grace":4,"d6:Jupiter|apostate_focus":9,"d6:Jupiter|bitter_ward":1,"d6:Jupiter|bleeding":6,"d6:Jupiter|boon_crown_taken":1,"d6:Jupiter|boon_fast":1,"d6:Jupiter|boon_poverty":1,"d6:Jupiter|braced":11,"d6:Jupiter|burning":12,"d6:Jupiter|cantors_tuning_fork_work":2,"d6:Jupiter|chilled":2,"d6:Jupiter|confessors_clarity":2,"d6:Jupiter|degradation":12,"d6:Jupiter|demanded":37,"d6:Jupiter|dread":6,"d6:Jupiter|entangled":1,"d6:Jupiter|exposure":59,"d6:Jupiter|false_light":11,"d6:Jupiter|halo_aegis":1,"d6:Jupiter|hexed":13,"d6:Jupiter|lamp_vigil":3,"d6:Jupiter|ophite_insight":3,"d6:Jupiter|perception_fog":39,"d6:Jupiter|pinned":27,"d6:Jupiter|reckoning":10,"d6:Jupiter|serpents_seam":2,"d6:Jupiter|sovereign_mark":4,"d6:Jupiter|sundered":48,"d6:Jupiter|veiled":4,"d7:Saturn|almoners_grace":4,"d7:Saturn|apostate_focus":11,"d7:Saturn|bleeding":2,"d7:Saturn|braced":2,"d7:Saturn|burning":1,"d7:Saturn|cantors_tuning_fork_work":2,"d7:Saturn|chilled":4,"d7:Saturn|confessors_clarity":4,"d7:Saturn|crown_decree":2,"d7:Saturn|debility":6,"d7:Saturn|degradation":14,"d7:Saturn|demanded":36,"d7:Saturn|dread":2,"d7:Saturn|exposure":39,"d7:Saturn|false_light":8,"d7:Saturn|forsworn":1,"d7:Saturn|halo_aegis":2,"d7:Saturn|hexed":14,"d7:Saturn|isolation":8,"d7:Saturn|lamp_vigil":4,"d7:Saturn|ophite_insight":3,"d7:Saturn|perception_fog":137,"d7:Saturn|pinned":56,"d7:Saturn|reckoning":5,"d7:Saturn|serpents_seam":2,"d7:Saturn|sovereign_mark":3,"d7:Saturn|sundered":44,"d7:Saturn|veiled":8}

## Relic Usage

- work: {"almoners_purse":24,"broken_halo":3,"cantors_fork":9,"confessors_glass":9,"ophite_key":36,"severed_crown":2,"ward_keepers_lamp":14}
- transmute: {"almoners_purse":1,"broken_halo":11,"cantors_fork":2,"confessors_glass":4,"counterfeit_sun_coin":1,"ophite_key":20,"severed_crown":10,"ward_keepers_lamp":3}

Suspect pairs (adaptive sampling): 
