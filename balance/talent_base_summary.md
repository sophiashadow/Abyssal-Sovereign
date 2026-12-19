# M7 soak summary (256 runs)

## Policies

| policy | n | win | mean depth | mean level | mean turns |
|---|---|---|---|---|---|
| baseline | 128 | 45.3% | 5.20 | 9.4 | 961 |
| specialist | 128 | 52.3% | 5.38 | 9.7 | 854 |

## Calling x policy (win rate, n)

| calling | baseline | specialist |
|---|---|---|
| assassin | 50% (16) | 50% (16) |
| fallen_knight | 31% (16) | 56% (16) |
| false_light_alchemist | 75% (16) | 94% (16) |
| occultist | 88% (16) | 25% (16) |
| ophite_binder | 12% (16) | 38% (16) |
| preliator_warden | 75% (16) | 44% (16) |
| rite_weaver | 6% (16) | 69% (16) |
| tithe_marksman | 25% (16) | 44% (16) |

## Deaths (non-random)

- d3 Choir Cantor Prime: 26
- d5 Iron Auditor: 12
- d4 Noonday Cantor Vael: 10
- d2 The Vault Enumerator: 9
- d3 brass chorister: 6
- d3 ghoul: 4
- d6 Lord Decreetory Octavius: 4
- d7 Preliator Sentinel: 4
- d5 pendulum ward: 3
- d2 confessor hound: 3
- d2 cultist of the false sun: 3
- d2 armed audit clerk: 2
- d2 tithe bailiff: 2
- d4 Ashen gilded idol: 2
- d2 ghoul: 2
- d2 bleeding: 2
- d5 Tithe Inquisitor: 2
- d3 penance flagellant: 2
- d3 Rime-bound penance flagellant: 1
- d7 Ashen Tithe Inquisitor: 1

Classification: {"attrition":65,"false_light_window":24,"healing_unused_or_too_slow":16,"no_healing_available":20,"underlevelled":2}

Deaths by depth: {"d1":1,"d2":29,"d3":42,"d4":20,"d5":22,"d6":7,"d7":6}

Victories (policy|ending): {"baseline|return":1,"baseline|serpent":33,"baseline|unwritten":24,"specialist|by_decree":1,"specialist|return":7,"specialist|serpent":8,"specialist|unwritten":51}

## Coverage

- talents_learned: 88/104
- talents_used: 49/104
- monsters_killed: 38/86
- floors_visited: 7/28
- threads_accepted: 10/24
- monsters never killed: alley_rat_matriarch, apostate_knight, archivist_severin, ash_reliquary, back_court_rat_king, binder_malakor, blind_mole_brute, blinded_witness, bond_wraith, bone_hoarder, brass_automaton, censer_elemental, chapel_penitent_warden, cistern_eel, commander_voss, crux_halberdier, ember_beetle, forge_warden_cyrus, furnace_drake, garrison_crossbowman, geometry_spider, glare_moth, grate_skitterer, heresy_tracker, jailer_of_the_seventh, kiln_brazen, ledger_wyrm, margin_stalker, marrow_leech, marshal_krell, master_smelter_prosay, miasma_spore, mire_lurker, noonday_echo, oath_debtor, ophite_construct, pact_serpent, prism_lynx, rime_slime, runaway_almoner, seal_golem, sealer_captain, seepage_toad, sepulcher_shade, tithe_homunculus, tomb_siren, unsealed_scribe, void_moth
- active talents never used: defiant_decree, execution_bolt, flurry, margin_collapse, philosophers_loan, pinning_volley, quiet_absolution, shadow_step, solar_distillate, transmute_pain, unbroken_wall, unmake_record, unyielding_march

Mean level on first entry to each depth (policy|depth): {"baseline|d2":1.6,"baseline|d3":4.0,"baseline|d4":6.2,"baseline|d5":8.1,"baseline|d6":9.9,"baseline|d7":11.7,"specialist|d2":1.6,"specialist|d3":3.9,"specialist|d4":6.1,"specialist|d5":8.0,"specialist|d6":9.9,"specialist|d7":11.7}

Optional-content counters: {"consumable|abyssal_shard_dart":6,"consumable|apostate_wine":4,"consumable|barbed_dart":6,"consumable|bone_tincture":21,"consumable|cinder_flask":98,"consumable|clarion_drops":3,"consumable|dayhouse_broth_phial":10,"consumable|false_sun_prism":16,"consumable|healing_salve":286,"consumable|iron_bark_tonic":4,"consumable|javelin":120,"consumable|lamp_oil_sip":1,"consumable|marrow_cordial":4,"consumable|ossuary_rime_vial":50,"consumable|quicksilver_sip":3,"consumable|salt_shrapnel_bomb":9,"consumable|sanctuary_poultice":7,"consumable|scroll_of_identify":31,"consumable|scroll_of_unbind":4,"consumable|silver_spike":3,"consumable|sunflare_capsule":5,"consumable|throwing_knife":154,"consumable|vial_of_false_light":119,"consumable|wormwood_salt":5,"contract_broken|the_fast":1,"contract_fulfilled|the_fast":2,"contract_fulfilled|vow_of_poverty":1,"contract_signed|the_fast":4,"contract_signed|vow_of_poverty":2,"entangled|depth3":7,"entangled|depth4":3,"entangled|depth7":2,"gate|by_name":1091,"gate|given_back":7,"interact|abandoned_rite:dismantle":18,"interact|altar:tithe":6,"interact|challenge:default":5,"interact|contract_lectern:sign":6,"interact|echo_cache:read":15,"interact|merchant:buy":6,"interact|npc:service":43,"interact|npc:talk":44,"interact|ritual_circle:inscribe":8,"interact|rune_puzzle:solve_order":19,"interact|sanctuary_hearth:rest_quiet":3,"interact|shrine:witness":20,"interact|vault_gate:key":6,"relic_transmuted|almoners_purse":5,"relic_transmuted|broken_halo":14,"relic_transmuted|cantors_fork":2,"relic_transmuted|confessors_glass":10,"relic_transmuted|counterfeit_sun_coin":6,"relic_transmuted|ophite_key":28,"relic_transmuted|severed_crown":16,"relic_transmuted|ward_keepers_lamp":2,"relic_transmuted|warden_portcullis_seal":4,"relic_worked|almoners_purse":5,"relic_worked|broken_halo":11,"relic_worked|cantors_fork":10,"relic_worked|confessors_glass":15,"relic_worked|counterfeit_sun_coin":4,"relic_worked|ophite_key":100,"relic_worked|severed_crown":10,"relic_worked|ward_keepers_lamp":10,"thread_abandoned|cistern_catch_basin":31,"thread_abandoned|hermitage_silent_vow":5,"thread_abandoned|hide_from_procession":3,"thread_abandoned|loose_stitch_back_courts":3,"thread_abandoned|margin_unwritten_scroll":22,"thread_abandoned|night_cart_detour":50,"thread_abandoned|ophite_hollow_vigil":10,"thread_abandoned|unfiled_census_leaf":3,"thread_settled|tallyman_erased_row:goal":2,"victory|by_decree":1,"victory|return":8,"victory|serpent":41,"victory|unwritten":75}

## Sphere Identity Telemetry

- turns: {"d1:Moon":24491,"d2:Mercury":37086,"d3:Venus":32540,"d4:Sun":38360,"d5:Mars":41981,"d6:Jupiter":34948,"d7:Saturn":22875}
- damage_taken: {"d1:Moon|cold":78,"d1:Moon|fire":302,"d1:Moon|physical":799,"d2:Mercury|cold":293,"d2:Mercury|fire":217,"d2:Mercury|physical":5262,"d2:Mercury|radiant":489,"d2:Mercury|void":611,"d3:Venus|cold":218,"d3:Venus|fire":750,"d3:Venus|physical":5674,"d3:Venus|radiant":2889,"d3:Venus|void":376,"d4:Sun|cold":977,"d4:Sun|fire":454,"d4:Sun|physical":769,"d4:Sun|radiant":6243,"d4:Sun|void":285,"d5:Mars|cold":553,"d5:Mars|fire":406,"d5:Mars|physical":6603,"d5:Mars|radiant":1008,"d5:Mars|void":466,"d6:Jupiter|cold":114,"d6:Jupiter|fire":193,"d6:Jupiter|physical":3643,"d6:Jupiter|radiant":742,"d6:Jupiter|void":291,"d7:Saturn|cold":109,"d7:Saturn|fire":347,"d7:Saturn|physical":4097,"d7:Saturn|radiant":663,"d7:Saturn|void":445}
- actions: {"d1:Moon|consumable":154,"d1:Moon|gate:by_name":254,"d1:Moon|interact:abandoned_rite":2,"d1:Moon|interact:altar":3,"d1:Moon|interact:echo_cache":2,"d1:Moon|interact:npc":32,"d1:Moon|interact:rune_puzzle":6,"d1:Moon|interact:shrine":9,"d1:Moon|melee":453,"d1:Moon|ranged":442,"d1:Moon|relic_transmute":16,"d1:Moon|relic_work":16,"d1:Moon|talent":433,"d2:Mercury|consumable":327,"d2:Mercury|gate:by_name":225,"d2:Mercury|interact:abandoned_rite":4,"d2:Mercury|interact:contract_lectern":5,"d2:Mercury|interact:echo_cache":5,"d2:Mercury|interact:merchant":2,"d2:Mercury|interact:npc":10,"d2:Mercury|interact:vault_gate":1,"d2:Mercury|melee":1330,"d2:Mercury|ranged":903,"d2:Mercury|relic_transmute":9,"d2:Mercury|relic_work":20,"d2:Mercury|talent":1427,"d3:Venus|consumable":207,"d3:Venus|gate:by_name":183,"d3:Venus|interact:abandoned_rite":2,"d3:Venus|interact:altar":2,"d3:Venus|interact:challenge":4,"d3:Venus|interact:echo_cache":2,"d3:Venus|interact:npc":18,"d3:Venus|interact:ritual_circle":5,"d3:Venus|interact:rune_puzzle":3,"d3:Venus|melee":1189,"d3:Venus|ranged":806,"d3:Venus|relic_transmute":5,"d3:Venus|relic_work":24,"d3:Venus|talent":1788,"d4:Sun|consumable":98,"d4:Sun|gate:by_name":162,"d4:Sun|gate:given_back":1,"d4:Sun|interact:abandoned_rite":6,"d4:Sun|interact:echo_cache":4,"d4:Sun|interact:merchant":2,"d4:Sun|interact:npc":8,"d4:Sun|interact:sanctuary_hearth":1,"d4:Sun|interact:shrine":5,"d4:Sun|interact:vault_gate":3,"d4:Sun|melee":1062,"d4:Sun|ranged":741,"d4:Sun|relic_transmute":14,"d4:Sun|relic_work":22,"d4:Sun|talent":1747,"d5:Mars|consumable":91,"d5:Mars|gate:by_name":140,"d5:Mars|gate:given_back":1,"d5:Mars|interact:abandoned_rite":1,"d5:Mars|interact:echo_cache":2,"d5:Mars|interact:npc":13,"d5:Mars|interact:ritual_circle":2,"d5:Mars|interact:rune_puzzle":4,"d5:Mars|interact:sanctuary_hearth":1,"d5:Mars|interact:vault_gate":1,"d5:Mars|melee":1235,"d5:Mars|ranged":636,"d5:Mars|relic_transmute":20,"d5:Mars|relic_work":27,"d5:Mars|talent":2006,"d6:Jupiter|consumable":51,"d6:Jupiter|gate:by_name":127,"d6:Jupiter|gate:given_back":5,"d6:Jupiter|interact:abandoned_rite":3,"d6:Jupiter|interact:altar":1,"d6:Jupiter|interact:contract_lectern":1,"d6:Jupiter|interact:merchant":2,"d6:Jupiter|interact:rune_puzzle":2,"d6:Jupiter|interact:sanctuary_hearth":1,"d6:Jupiter|interact:vault_gate":1,"d6:Jupiter|melee":1074,"d6:Jupiter|ranged":697,"d6:Jupiter|relic_transmute":13,"d6:Jupiter|relic_work":28,"d6:Jupiter|talent":1835,"d7:Saturn|consumable":41,"d7:Saturn|interact:challenge":1,"d7:Saturn|interact:npc":6,"d7:Saturn|interact:ritual_circle":1,"d7:Saturn|interact:rune_puzzle":4,"d7:Saturn|interact:shrine":6,"d7:Saturn|melee":613,"d7:Saturn|ranged":685,"d7:Saturn|relic_transmute":10,"d7:Saturn|relic_work":28,"d7:Saturn|talent":1806}
- statuses: {"d1:Moon|bleeding":6,"d1:Moon|braced":3,"d1:Moon|burning":27,"d1:Moon|chilled":19,"d1:Moon|confessors_clarity":9,"d1:Moon|demanded":6,"d1:Moon|ophite_insight":16,"d1:Moon|pinned":17,"d2:Mercury|almoners_grace":1,"d2:Mercury|apostate_focus":10,"d2:Mercury|bleeding":38,"d2:Mercury|boon_fast":4,"d2:Mercury|boon_poverty":1,"d2:Mercury|braced":77,"d2:Mercury|burning":11,"d2:Mercury|chilled":32,"d2:Mercury|confessors_clarity":1,"d2:Mercury|degradation":87,"d2:Mercury|demanded":200,"d2:Mercury|dread":34,"d2:Mercury|exposure":10,"d2:Mercury|false_light":48,"d2:Mercury|haste_litany":2,"d2:Mercury|hexed":3,"d2:Mercury|isolation":34,"d2:Mercury|ophite_insight":18,"d2:Mercury|perception_fog":12,"d2:Mercury|pinned":74,"d2:Mercury|reckoning":19,"d2:Mercury|serpents_seam":2,"d2:Mercury|sundered":2,"d3:Venus|almoners_grace":2,"d3:Venus|apostate_focus":23,"d3:Venus|bleeding":39,"d3:Venus|braced":47,"d3:Venus|burning":54,"d3:Venus|cantors_tuning_fork_work":2,"d3:Venus|chilled":2,"d3:Venus|confessors_clarity":2,"d3:Venus|demanded":34,"d3:Venus|dread":98,"d3:Venus|entangled":7,"d3:Venus|exposure":211,"d3:Venus|false_light":115,"d3:Venus|forsworn":1,"d3:Venus|hexed":6,"d3:Venus|isolation":111,"d3:Venus|lamp_vigil":2,"d3:Venus|ophite_insight":16,"d3:Venus|perception_fog":222,"d3:Venus|pinned":13,"d3:Venus|reckoning":76,"d3:Venus|sovereign_mark":2,"d3:Venus|sundered":1,"d4:Sun|almoners_grace":1,"d4:Sun|apostate_focus":28,"d4:Sun|bleeding":3,"d4:Sun|braced":40,"d4:Sun|burning":22,"d4:Sun|cantors_tuning_fork_work":2,"d4:Sun|chilled":32,"d4:Sun|confessors_clarity":10,"d4:Sun|crown_decree":1,"d4:Sun|debility":19,"d4:Sun|demanded":32,"d4:Sun|dread":20,"d4:Sun|entangled":3,"d4:Sun|exposure":132,"d4:Sun|false_light":59,"d4:Sun|haste_litany":1,"d4:Sun|hexed":1,"d4:Sun|isolation":23,"d4:Sun|lamp_vigil":2,"d4:Sun|ophite_insight":12,"d4:Sun|perception_fog":308,"d4:Sun|pinned":7,"d4:Sun|reckoning":83,"d4:Sun|serpents_seam":3,"d4:Sun|sovereign_mark":4,"d4:Sun|sun_coin_work":1,"d4:Sun|sundered":76,"d5:Mars|almoners_grace":1,"d5:Mars|apostate_focus":34,"d5:Mars|bitter_ward":2,"d5:Mars|bleeding":21,"d5:Mars|braced":47,"d5:Mars|burning":28,"d5:Mars|cantors_tuning_fork_work":2,"d5:Mars|chilled":6,"d5:Mars|confessors_clarity":4,"d5:Mars|crown_decree":2,"d5:Mars|degradation":110,"d5:Mars|demanded":101,"d5:Mars|dread":3,"d5:Mars|exposure":107,"d5:Mars|false_light":24,"d5:Mars|halo_aegis":3,"d5:Mars|hexed":3,"d5:Mars|iron_skin":4,"d5:Mars|isolation":16,"d5:Mars|lamp_vigil":2,"d5:Mars|ophite_insight":12,"d5:Mars|perception_fog":75,"d5:Mars|pinned":120,"d5:Mars|reckoning":27,"d5:Mars|serpents_seam":2,"d5:Mars|sovereign_mark":8,"d5:Mars|sun_coin_work":1,"d5:Mars|sundered":134,"d5:Mars|veiled":5,"d6:Jupiter|apostate_focus":9,"d6:Jupiter|bitter_ward":3,"d6:Jupiter|bleeding":14,"d6:Jupiter|boon_poverty":1,"d6:Jupiter|braced":13,"d6:Jupiter|burning":10,"d6:Jupiter|cantors_tuning_fork_work":2,"d6:Jupiter|chilled":15,"d6:Jupiter|confessors_clarity":3,"d6:Jupiter|crown_decree":3,"d6:Jupiter|degradation":36,"d6:Jupiter|demanded":75,"d6:Jupiter|dread":6,"d6:Jupiter|exposure":101,"d6:Jupiter|false_light":18,"d6:Jupiter|halo_aegis":4,"d6:Jupiter|hexed":22,"d6:Jupiter|lamp_vigil":2,"d6:Jupiter|ophite_insight":14,"d6:Jupiter|perception_fog":60,"d6:Jupiter|pinned":66,"d6:Jupiter|reckoning":20,"d6:Jupiter|serpents_seam":4,"d6:Jupiter|sovereign_mark":6,"d6:Jupiter|sun_coin_work":1,"d6:Jupiter|sundered":58,"d6:Jupiter|veiled":6,"d7:Saturn|apostate_focus":28,"d7:Saturn|bleeding":9,"d7:Saturn|braced":24,"d7:Saturn|burning":6,"d7:Saturn|cantors_tuning_fork_work":2,"d7:Saturn|chilled":8,"d7:Saturn|confessors_clarity":9,"d7:Saturn|crown_decree":4,"d7:Saturn|debility":29,"d7:Saturn|degradation":14,"d7:Saturn|demanded":61,"d7:Saturn|dread":4,"d7:Saturn|entangled":2,"d7:Saturn|exposure":89,"d7:Saturn|false_light":11,"d7:Saturn|halo_aegis":4,"d7:Saturn|hexed":29,"d7:Saturn|isolation":13,"d7:Saturn|lamp_vigil":3,"d7:Saturn|ophite_insight":12,"d7:Saturn|perception_fog":234,"d7:Saturn|pinned":134,"d7:Saturn|reckoning":12,"d7:Saturn|serpents_seam":3,"d7:Saturn|sovereign_mark":8,"d7:Saturn|sun_coin_work":1,"d7:Saturn|sundered":88,"d7:Saturn|veiled":15}

## Relic Usage

- work: {"almoners_purse":5,"broken_halo":11,"cantors_fork":10,"confessors_glass":15,"counterfeit_sun_coin":4,"ophite_key":100,"severed_crown":10,"ward_keepers_lamp":10}
- transmute: {"almoners_purse":5,"broken_halo":14,"cantors_fork":2,"confessors_glass":10,"counterfeit_sun_coin":6,"ophite_key":28,"severed_crown":16,"ward_keepers_lamp":2,"warden_portcullis_seal":4}

Suspect pairs (adaptive sampling): cambion/ophite_binder, human/assassin, human/false_light_alchemist, human/occultist, penitent/false_light_alchemist, revenant/assassin, unrecorded/false_light_alchemist, unrecorded/tithe_marksman, veilkin/tithe_marksman
