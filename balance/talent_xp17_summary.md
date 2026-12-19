# M7 soak summary (256 runs)

## Policies

| policy | n | win | mean depth | mean level | mean turns |
|---|---|---|---|---|---|
| baseline | 128 | 21.9% | 4.41 | 7.2 | 708 |
| specialist | 128 | 30.5% | 4.88 | 8.0 | 776 |

## Calling x policy (win rate, n)

| calling | baseline | specialist |
|---|---|---|
| assassin | 12% (16) | 31% (16) |
| fallen_knight | 0% (16) | 6% (16) |
| false_light_alchemist | 69% (16) | 88% (16) |
| occultist | 62% (16) | 0% (16) |
| ophite_binder | 6% (16) | 31% (16) |
| preliator_warden | 25% (16) | 6% (16) |
| rite_weaver | 0% (16) | 56% (16) |
| tithe_marksman | 0% (16) | 25% (16) |

## Deaths (non-random)

- d3 Choir Cantor Prime: 35
- d5 Iron Auditor: 17
- d4 Noonday Cantor Vael: 13
- d4 gilded idol: 9
- d5 pendulum ward: 9
- d7 Preliator Sentinel: 8
- d2 The Vault Enumerator: 8
- d6 Lord Decreetory Octavius: 5
- d3 ghoul: 4
- d2 ghoul: 4
- d3 brass chorister: 3
- d2 bleeding: 3
- d2 tithe bailiff: 3
- d2 confessor hound: 3
- d4 Crimson gilded idol: 3
- d5 Rime-bound ossuary centurion: 2
- d2 armed audit clerk: 2
- d3 cultist of the false sun: 2
- d5 Rime-bound pendulum ward: 2
- d5 quill interrogator: 2

Classification: {"attrition":99,"false_light_window":35,"healing_unused_or_too_slow":17,"no_healing_available":34,"underlevelled":2}

Deaths by depth: {"d1":1,"d2":34,"d3":56,"d4":37,"d5":37,"d6":12,"d7":10}

Victories (policy|ending): {"baseline|serpent":15,"baseline|unwritten":13,"specialist|return":4,"specialist|serpent":8,"specialist|unwritten":27}

## Coverage

- talents_learned: 68/104
- talents_used: 41/104
- monsters_killed: 38/86
- floors_visited: 7/28
- threads_accepted: 9/24
- monsters never killed: alley_rat_matriarch, apostate_knight, archivist_severin, ash_reliquary, back_court_rat_king, binder_malakor, blind_mole_brute, blinded_witness, bond_wraith, bone_hoarder, brass_automaton, censer_elemental, chapel_penitent_warden, cistern_eel, commander_voss, crux_halberdier, ember_beetle, forge_warden_cyrus, furnace_drake, garrison_crossbowman, geometry_spider, glare_moth, grate_skitterer, heresy_tracker, jailer_of_the_seventh, kiln_brazen, ledger_wyrm, margin_stalker, marrow_leech, marshal_krell, master_smelter_prosay, miasma_spore, mire_lurker, noonday_echo, oath_debtor, ophite_construct, pact_serpent, prism_lynx, rime_slime, runaway_almoner, seal_golem, sealer_captain, seepage_toad, sepulcher_shade, tithe_homunculus, tomb_siren, unsealed_scribe, void_moth
- active talents never used: defiant_decree, erasure_seal, execution_bolt, fade_to_ash, flurry, margin_collapse, null_litany, philosophers_loan, pinning_volley, quiet_absolution, rite_blink, shadow_step, siege_breaker, slip_the_margin, solar_distillate, transmute_pain, unbroken_wall, unmake_record, unwork_chains, unyielding_march, void_tether

Mean level on first entry to each depth (policy|depth): {"baseline|d2":1.5,"baseline|d3":3.7,"baseline|d4":5.7,"baseline|d5":7.6,"baseline|d6":9.2,"baseline|d7":10.8,"specialist|d2":1.5,"specialist|d3":3.7,"specialist|d4":5.7,"specialist|d5":7.5,"specialist|d6":9.2,"specialist|d7":11.0}

Optional-content counters: {"consumable|abyssal_shard_dart":4,"consumable|apostate_wine":1,"consumable|barbed_dart":6,"consumable|bone_tincture":35,"consumable|cinder_flask":91,"consumable|clarion_drops":4,"consumable|dayhouse_broth_phial":10,"consumable|false_sun_prism":20,"consumable|healing_salve":331,"consumable|iron_bark_tonic":4,"consumable|javelin":120,"consumable|lamp_oil_sip":1,"consumable|marrow_cordial":1,"consumable|ossuary_rime_vial":43,"consumable|quicksilver_sip":6,"consumable|salt_shrapnel_bomb":7,"consumable|sanctuary_poultice":12,"consumable|scroll_of_identify":28,"consumable|scroll_of_unbind":3,"consumable|silver_spike":5,"consumable|sunflare_capsule":5,"consumable|throwing_knife":150,"consumable|vial_of_false_light":98,"consumable|wormwood_salt":3,"contract_broken|the_fast":2,"contract_fulfilled|the_crown_taken":1,"contract_fulfilled|the_fast":2,"contract_fulfilled|vow_of_poverty":1,"contract_signed|the_crown_taken":2,"contract_signed|the_fast":4,"contract_signed|vow_of_poverty":2,"entangled|depth3":5,"entangled|depth4":1,"gate|by_name":930,"gate|given_back":2,"interact|abandoned_rite:dismantle":12,"interact|altar:tithe":9,"interact|challenge:default":3,"interact|contract_lectern:sign":8,"interact|echo_cache:read":15,"interact|merchant:buy":4,"interact|npc:service":40,"interact|npc:talk":41,"interact|ritual_circle:attest":1,"interact|ritual_circle:drain":1,"interact|ritual_circle:inscribe":11,"interact|rune_puzzle:solve_order":16,"interact|sanctuary_hearth:rest_quiet":1,"interact|shrine:witness":20,"interact|vault_gate:key":7,"relic_transmuted|almoners_purse":2,"relic_transmuted|broken_halo":7,"relic_transmuted|cantors_fork":3,"relic_transmuted|confessors_glass":12,"relic_transmuted|counterfeit_sun_coin":5,"relic_transmuted|ophite_key":26,"relic_transmuted|severed_crown":13,"relic_transmuted|ward_keepers_lamp":5,"relic_transmuted|warden_portcullis_seal":2,"relic_worked|almoners_purse":10,"relic_worked|broken_halo":10,"relic_worked|cantors_fork":6,"relic_worked|confessors_glass":13,"relic_worked|counterfeit_sun_coin":4,"relic_worked|ophite_key":97,"relic_worked|severed_crown":7,"relic_worked|ward_keepers_lamp":8,"relic_worked|warden_portcullis_seal":3,"thread_abandoned|cistern_catch_basin":12,"thread_abandoned|hermitage_silent_vow":1,"thread_abandoned|hide_from_procession":4,"thread_abandoned|loose_stitch_back_courts":2,"thread_abandoned|margin_unwritten_scroll":10,"thread_abandoned|night_cart_detour":46,"thread_abandoned|ophite_hollow_vigil":7,"thread_abandoned|velvet_appraiser_seal":1,"thread_settled|tallyman_erased_row:goal":3,"victory|return":4,"victory|serpent":23,"victory|unwritten":40}

## Sphere Identity Telemetry

- turns: {"d1:Moon":24532,"d2:Mercury":35819,"d3:Venus":33717,"d4:Sun":34307,"d5:Mars":29162,"d6:Jupiter":21797,"d7:Saturn":10720}
- damage_taken: {"d1:Moon|cold":78,"d1:Moon|fire":294,"d1:Moon|physical":818,"d2:Mercury|cold":328,"d2:Mercury|fire":210,"d2:Mercury|physical":5534,"d2:Mercury|radiant":515,"d2:Mercury|void":604,"d3:Venus|cold":174,"d3:Venus|fire":694,"d3:Venus|physical":6730,"d3:Venus|radiant":3395,"d3:Venus|void":441,"d4:Sun|cold":906,"d4:Sun|fire":304,"d4:Sun|physical":1034,"d4:Sun|radiant":6428,"d4:Sun|void":258,"d5:Mars|cold":307,"d5:Mars|fire":268,"d5:Mars|physical":6352,"d5:Mars|radiant":805,"d5:Mars|void":256,"d6:Jupiter|cold":50,"d6:Jupiter|fire":225,"d6:Jupiter|physical":3451,"d6:Jupiter|radiant":381,"d6:Jupiter|void":264,"d7:Saturn|cold":116,"d7:Saturn|fire":41,"d7:Saturn|physical":2852,"d7:Saturn|radiant":256,"d7:Saturn|void":173}
- actions: {"d1:Moon|consumable":155,"d1:Moon|gate:by_name":254,"d1:Moon|interact:abandoned_rite":2,"d1:Moon|interact:altar":3,"d1:Moon|interact:echo_cache":2,"d1:Moon|interact:npc":32,"d1:Moon|interact:rune_puzzle":6,"d1:Moon|interact:shrine":9,"d1:Moon|melee":462,"d1:Moon|ranged":443,"d1:Moon|relic_transmute":16,"d1:Moon|relic_work":16,"d1:Moon|talent":431,"d2:Mercury|consumable":342,"d2:Mercury|gate:by_name":220,"d2:Mercury|interact:abandoned_rite":4,"d2:Mercury|interact:contract_lectern":5,"d2:Mercury|interact:echo_cache":6,"d2:Mercury|interact:merchant":2,"d2:Mercury|interact:npc":4,"d2:Mercury|interact:vault_gate":1,"d2:Mercury|melee":1498,"d2:Mercury|ranged":880,"d2:Mercury|relic_transmute":10,"d2:Mercury|relic_work":20,"d2:Mercury|talent":1344,"d3:Venus|consumable":235,"d3:Venus|gate:by_name":164,"d3:Venus|interact:abandoned_rite":2,"d3:Venus|interact:altar":3,"d3:Venus|interact:challenge":3,"d3:Venus|interact:echo_cache":4,"d3:Venus|interact:npc":14,"d3:Venus|interact:ritual_circle":7,"d3:Venus|interact:rune_puzzle":3,"d3:Venus|melee":1358,"d3:Venus|ranged":787,"d3:Venus|relic_transmute":5,"d3:Venus|relic_work":23,"d3:Venus|talent":1915,"d4:Sun|consumable":112,"d4:Sun|gate:by_name":127,"d4:Sun|interact:abandoned_rite":1,"d4:Sun|interact:contract_lectern":2,"d4:Sun|interact:echo_cache":1,"d4:Sun|interact:merchant":1,"d4:Sun|interact:npc":10,"d4:Sun|interact:sanctuary_hearth":1,"d4:Sun|interact:shrine":6,"d4:Sun|interact:vault_gate":3,"d4:Sun|melee":1169,"d4:Sun|ranged":707,"d4:Sun|relic_transmute":12,"d4:Sun|relic_work":22,"d4:Sun|talent":1518,"d5:Mars|consumable":69,"d5:Mars|gate:by_name":89,"d5:Mars|gate:given_back":1,"d5:Mars|interact:abandoned_rite":1,"d5:Mars|interact:echo_cache":2,"d5:Mars|interact:npc":9,"d5:Mars|interact:ritual_circle":3,"d5:Mars|interact:rune_puzzle":3,"d5:Mars|interact:vault_gate":1,"d5:Mars|melee":1013,"d5:Mars|ranged":645,"d5:Mars|relic_transmute":16,"d5:Mars|relic_work":27,"d5:Mars|talent":1356,"d6:Jupiter|consumable":44,"d6:Jupiter|gate:by_name":76,"d6:Jupiter|gate:given_back":1,"d6:Jupiter|interact:abandoned_rite":2,"d6:Jupiter|interact:altar":3,"d6:Jupiter|interact:contract_lectern":1,"d6:Jupiter|interact:merchant":1,"d6:Jupiter|interact:npc":2,"d6:Jupiter|interact:rune_puzzle":3,"d6:Jupiter|interact:vault_gate":2,"d6:Jupiter|melee":762,"d6:Jupiter|ranged":512,"d6:Jupiter|relic_transmute":9,"d6:Jupiter|relic_work":25,"d6:Jupiter|talent":976,"d7:Saturn|consumable":31,"d7:Saturn|interact:npc":10,"d7:Saturn|interact:ritual_circle":3,"d7:Saturn|interact:rune_puzzle":1,"d7:Saturn|interact:shrine":5,"d7:Saturn|melee":328,"d7:Saturn|ranged":457,"d7:Saturn|relic_transmute":7,"d7:Saturn|relic_work":25,"d7:Saturn|talent":792}
- statuses: {"d1:Moon|apostate_focus":1,"d1:Moon|bleeding":6,"d1:Moon|braced":3,"d1:Moon|burning":26,"d1:Moon|chilled":19,"d1:Moon|confessors_clarity":9,"d1:Moon|demanded":6,"d1:Moon|ophite_insight":16,"d1:Moon|pinned":17,"d2:Mercury|almoners_grace":1,"d2:Mercury|apostate_focus":35,"d2:Mercury|bleeding":34,"d2:Mercury|boon_fast":4,"d2:Mercury|boon_poverty":1,"d2:Mercury|braced":92,"d2:Mercury|burning":8,"d2:Mercury|chilled":34,"d2:Mercury|confessors_clarity":1,"d2:Mercury|degradation":94,"d2:Mercury|demanded":216,"d2:Mercury|dread":41,"d2:Mercury|exposure":14,"d2:Mercury|false_light":58,"d2:Mercury|haste_litany":2,"d2:Mercury|hexed":2,"d2:Mercury|isolation":37,"d2:Mercury|ophite_insight":18,"d2:Mercury|perception_fog":12,"d2:Mercury|pinned":73,"d2:Mercury|reckoning":21,"d2:Mercury|sundered":2,"d2:Mercury|veiled":9,"d3:Venus|almoners_grace":2,"d3:Venus|apostate_focus":56,"d3:Venus|bleeding":36,"d3:Venus|braced":84,"d3:Venus|burning":50,"d3:Venus|cantors_tuning_fork_work":1,"d3:Venus|confessors_clarity":3,"d3:Venus|demanded":42,"d3:Venus|dread":102,"d3:Venus|entangled":5,"d3:Venus|exposure":227,"d3:Venus|false_light":102,"d3:Venus|forsworn":2,"d3:Venus|haste_litany":2,"d3:Venus|hexed":8,"d3:Venus|isolation":117,"d3:Venus|ophite_insight":17,"d3:Venus|perception_fog":221,"d3:Venus|pinned":12,"d3:Venus|reckoning":87,"d3:Venus|sundered":2,"d3:Venus|veiled":24,"d4:Sun|almoners_grace":2,"d4:Sun|apostate_focus":45,"d4:Sun|bleeding":5,"d4:Sun|boon_crown_taken":2,"d4:Sun|braced":50,"d4:Sun|burning":17,"d4:Sun|cantors_tuning_fork_work":2,"d4:Sun|chilled":23,"d4:Sun|confessors_clarity":9,"d4:Sun|debility":12,"d4:Sun|demanded":24,"d4:Sun|dread":18,"d4:Sun|entangled":1,"d4:Sun|exposure":132,"d4:Sun|false_light":61,"d4:Sun|haste_litany":2,"d4:Sun|hexed":2,"d4:Sun|iron_skin":3,"d4:Sun|isolation":30,"d4:Sun|ophite_insight":14,"d4:Sun|perception_fog":280,"d4:Sun|pinned":5,"d4:Sun|reckoning":68,"d4:Sun|serpents_seam":4,"d4:Sun|sovereign_mark":7,"d4:Sun|sun_coin_work":1,"d4:Sun|sundered":79,"d4:Sun|veiled":23,"d5:Mars|almoners_grace":2,"d5:Mars|apostate_focus":26,"d5:Mars|bleeding":15,"d5:Mars|braced":41,"d5:Mars|burning":18,"d5:Mars|cantors_tuning_fork_work":1,"d5:Mars|chilled":5,"d5:Mars|confessors_clarity":5,"d5:Mars|crown_decree":2,"d5:Mars|degradation":91,"d5:Mars|demanded":79,"d5:Mars|dread":3,"d5:Mars|exposure":85,"d5:Mars|false_light":13,"d5:Mars|halo_aegis":3,"d5:Mars|hexed":3,"d5:Mars|iron_skin":1,"d5:Mars|isolation":8,"d5:Mars|lamp_vigil":2,"d5:Mars|ophite_insight":13,"d5:Mars|perception_fog":52,"d5:Mars|pinned":91,"d5:Mars|reckoning":21,"d5:Mars|serpents_seam":3,"d5:Mars|sovereign_mark":4,"d5:Mars|sun_coin_work":1,"d5:Mars|sundered":128,"d5:Mars|veiled":25,"d5:Mars|warden_seal_work":1,"d6:Jupiter|almoners_grace":2,"d6:Jupiter|apostate_focus":10,"d6:Jupiter|bitter_ward":3,"d6:Jupiter|bleeding":8,"d6:Jupiter|boon_poverty":1,"d6:Jupiter|braced":3,"d6:Jupiter|burning":12,"d6:Jupiter|cantors_tuning_fork_work":1,"d6:Jupiter|chilled":9,"d6:Jupiter|confessors_clarity":2,"d6:Jupiter|crown_decree":2,"d6:Jupiter|degradation":28,"d6:Jupiter|demanded":62,"d6:Jupiter|dread":5,"d6:Jupiter|exposure":63,"d6:Jupiter|false_light":10,"d6:Jupiter|halo_aegis":3,"d6:Jupiter|hexed":19,"d6:Jupiter|lamp_vigil":3,"d6:Jupiter|ophite_insight":10,"d6:Jupiter|perception_fog":54,"d6:Jupiter|pinned":45,"d6:Jupiter|reckoning":13,"d6:Jupiter|sovereign_mark":3,"d6:Jupiter|sun_coin_work":1,"d6:Jupiter|sundered":45,"d6:Jupiter|veiled":13,"d6:Jupiter|warden_seal_work":1,"d7:Saturn|almoners_grace":1,"d7:Saturn|apostate_focus":10,"d7:Saturn|bleeding":5,"d7:Saturn|braced":9,"d7:Saturn|burning":3,"d7:Saturn|cantors_tuning_fork_work":1,"d7:Saturn|chilled":7,"d7:Saturn|confessors_clarity":8,"d7:Saturn|crown_decree":3,"d7:Saturn|debility":12,"d7:Saturn|degradation":6,"d7:Saturn|demanded":30,"d7:Saturn|dread":6,"d7:Saturn|exposure":43,"d7:Saturn|false_light":6,"d7:Saturn|halo_aegis":4,"d7:Saturn|hexed":11,"d7:Saturn|isolation":10,"d7:Saturn|lamp_vigil":4,"d7:Saturn|ophite_insight":9,"d7:Saturn|perception_fog":134,"d7:Saturn|pinned":82,"d7:Saturn|reckoning":5,"d7:Saturn|serpents_seam":2,"d7:Saturn|sovereign_mark":5,"d7:Saturn|sun_coin_work":1,"d7:Saturn|sundered":51,"d7:Saturn|veiled":12,"d7:Saturn|warden_seal_work":1}

## Relic Usage

- work: {"almoners_purse":10,"broken_halo":10,"cantors_fork":6,"confessors_glass":13,"counterfeit_sun_coin":4,"ophite_key":97,"severed_crown":7,"ward_keepers_lamp":8,"warden_portcullis_seal":3}
- transmute: {"almoners_purse":2,"broken_halo":7,"cantors_fork":3,"confessors_glass":12,"counterfeit_sun_coin":5,"ophite_key":26,"severed_crown":13,"ward_keepers_lamp":5,"warden_portcullis_seal":2}

Suspect pairs (adaptive sampling): ashborn/false_light_alchemist, ashborn/preliator_warden, cambion/fallen_knight, cambion/false_light_alchemist, cambion/ophite_binder, cambion/preliator_warden, cambion/tithe_marksman, human/fallen_knight, human/false_light_alchemist, ironbound_ward/fallen_knight, ironbound_ward/false_light_alchemist, ironbound_ward/ophite_binder, ironbound_ward/rite_weaver, penitent/assassin, penitent/fallen_knight, penitent/false_light_alchemist, penitent/tithe_marksman, revenant/assassin, revenant/fallen_knight, revenant/false_light_alchemist, revenant/occultist, revenant/preliator_warden, unrecorded/assassin, unrecorded/fallen_knight, unrecorded/false_light_alchemist, unrecorded/ophite_binder, unrecorded/preliator_warden, unrecorded/tithe_marksman, veilkin/fallen_knight, veilkin/preliator_warden, veilkin/tithe_marksman
