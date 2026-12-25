## The World Behind the Dungeon

Abyssal Sovereign is not a sequence of disconnected floors. Its descent takes place inside **Terra Tenebrae**, the sealed world of FALSE LIGHT: a society organized by the Dominion of the Preliator, the Inquisition, censuses, tithes, contracts, and the machinery of the false sun. The dungeon is the buried infrastructure of that society — its archives, chapels, foundries, markets, garrisons, debt vaults, sanctuaries, and places deliberately left off the record.

The governing design principle is **escape, not conquest**. The player is not asked to clear the world or prove one theology correct. A run is about surviving its systems, deciding what power to accept, what obligations to refuse, and which way out to take. The lore ledger distinguishes source canon, canon-derived material, interpretation, and original proposals; it preserves deliberate mysteries rather than resolving them for convenience.

### Seven Spheres: a world with geography and history

The descent crosses seven planetary Spheres, each with a distinct institutional and environmental identity. The seven-floor main spine is supplemented by procedurally selected branches from the wider 28-floor atlas.

| Sphere | What it is | What the player encounters |
|---|---|---|
| **I — Moon** | The threshold world beneath the registered poor: day-houses, cellars, old chapels, and forgotten tunnels. | The Ossuary Warrens, Day-House Cellars, Back Courts Undercroft, and Shut Chapel Crypt. The first signs that the official record does not contain everyone. |
| **II — Mercury** | The machinery of counting and extraction. | Tithe Vaults, Tithe Road Tunnels, the Unrecorded Market Seams, and the Archive Stair Annex: ledgers, confiscated papers, hidden trade, and obligations. |
| **III — Venus** | The false-sun church's ceremonial and industrial heart. | The Gilded Choir, Censer Foundry, Velvet Ossuary, and Hidden Assembly Catacomb: brass, hymns, seized relics, and secret meetings. |
| **IV — Sun** | The public spectacle of Dominion authority, seen from underneath. | The False Solar Court, Processional Underway, Sun-House Furnaces, and Gilded Cloister: processions above, grates and furnace-flues below, and defectors in hiding. |
| **V — Mars** | The armed church and the architecture of official memory. | The Iron Scriptorium, Closed Stacks Vault, Audit Cisterns, and Preliator Garrison: names, penalties, chained books, military posts, and runoff from the record. |
| **VI — Jupiter** | The place where judgments become infrastructure. | The Chamber of Decrees, Seal Foundry Deep, Debts Cathedral, and Ophite Seam Hollow: stamped authority, debt, forged seals, and a fracture in the Geometry. |
| **VII — Saturn** | The edge of the recorded world. | The Sealed Stair, Unwritten Margin, Cage Oubliette, and Witness Hermitage. The Preliator Sentinel guards the final threshold; beyond it waits the Unwritten Door. |

Each region has associated floor content, room and encounter context, environmental hazards, NPCs, institutions, and narrative threads. The atlas contains 28 named locations across the main descent and branches. The full location register is in [content/lore/world_manifest.json](../content/lore/world_manifest.json).

### Cosmology, deities, and the living myth register

The cosmology layer brings mythological traditions into conversation with the underground world without pretending that all traditions are one religion or that their historical figures are interchangeable. The content registry contains **46 named entities**: 43 figures drawn from public-domain mythological and religious texts, plus three original Abyssal Sovereign concepts. Each entry records a domain, faction association, and source/provenance note. This is worldbuilding and codex data; the presence of an entity in the registry does **not** mean every figure appears as a fightable boss in every run.

- **Mesopotamian:** Tiamat (primordial salt and unformed creation), Enki (fresh water, craft and wisdom), Marduk (sovereign order and storms), Ereshkigal (underworld law and gates), Pazuzu (pestilential winds and warding), and Anzu (stolen authority and storm clouds).
- **Egyptian:** Apep (eclipse and entropy), Anubis (funerary thresholds and weighing), Osiris (death and renewal), Set (storms and disruption), Thoth (writing, geometry and archives), and Sekhmet (solar fire, plague, war and fierce healing).
- **Greek:** Hecate (crossroads and keys), Nyx (unpierced night), Erebus (subterranean gloom), Thanatos (appointed death), Typhon (cataclysm), Hades (underworld sovereignty), and the Furies / Erinyes (blood-oath vengeance).
- **Norse:** Níðhöggr (decay and deep roots), Jörmungandr (world-encircling serpent), Fenrir (broken chains), Hel (cold death and the ordinary dead), Surtr (primordial fire), and Ymir (primal frost and matter).
- **Celtic:** The Morrígan (battle fate and sovereignty), Cernunnos (wild growth and liminal passage), Balor (ruinous gaze and tribute), and The Dagda (abundance, music and hospitality).
- **Hindu traditions:** Kali (time and fierce protection), Shiva (cosmic rhythm and renewal), Yama (death and impartial reckoning), Varuna (cosmic order and vows), and Narasimha (threshold protection and broken boons). These are treated as sacred/cosmic principles, not generic villain fodder.
- **Zoroastrian, Persian, Jewish, Gnostic and Ugaritic traditions, plus Inuit oral tradition:** Ahura Mazda, Angra Mainyu, Simurgh, Metatron, Sammael, Yaldabaoth, Sophia, Mot, and Sedna. Their source notes preserve distinct origins; Yaldabaoth is not collapsed into FALSE LIGHT's Rex Mundi, and Metatron is not equated with the Inquisition.
- **Original game concepts:** The Iron-Quill Conclave, the Chitin Undercourt, and Iseron the Unbound Witness.

The game also defines **eight divine factions**, each representing a different interpretation of cosmic forces and a different relationship to the underground:

| Faction | Worldview / function |
|---|---|
| **Order of the Salt Mother** | Primordial unmaking, salt, deep time, and the ocean older than decrees. |
| **Wardens of the First Decree** | Sovereign order, cosmic oaths, and defense against primordial chaos. |
| **Conclave of the Abzu Scribes** | Sweet-water wisdom, geometry, hidden chronicles, and forbidden knowledge. |
| **Keepers of the Seven Gates** | Funerary law and the boundaries between living and dead. |
| **Court of Ember and Pyre** | Fire, purification, Asha, and the dangerous appeal of judgment by flame. |
| **Veil of the Unwritten Night** | Sanctuary, concealment, fugitives, wildness, and what escapes the census. |
| **Threshold Bargainers** | Crossroads, omens, practical bargains, and volatile spirits. |
| **Cult of the Remnant Crown** | A proposed apotheosis movement seeking power through relics of fallen giants and archons. |

These factions are not a simple good-versus-evil alignment chart. They are interpretive groupings inside the setting; the data marks their provenance and preserves distinctions between historical source material and the game's own syncretic readings. See [entities.json](../content/core/entities.json) and [divine_factions.json](../content/core/divine_factions.json).

### People, institutions, and conflicts beneath Terra Tenebrae

The world register contains **18 named recurring people**, **8 institutions**, and **24 narrative threads**. These give the labyrinth a social structure beyond monsters and loot. People have roles and affiliations: Uc repairs gear without Guild stamps; Clerk Anselm hides a census leaf; Tibors knows the tunnels; Peyre works the foundry; Mirande and Orable preserve marginalia; Hesper understands the processional garrison; Brother Calix shelters defectors; Wren keeps faith with the seventh threshold; Almoner Dessa feeds the unfiled; Ferrant breaks cursed bindings; Odo runs the night cart; Sister Vesper tends the Shut Chapel; Tallyman Corvin understands contracts; Keeper Sable salvages the cisterns; Precentor Jule knows the choir; Brother Bram steadies obligations; and Warden Tomas knows the lower gates.

The eight institutions are internally divided rather than monolithic: the Inquisition's Two Minds, Office of Seals, Readers' Circles, Guild and Ring, Cellar and Street, Day-House Almoners, Mute Cantors, and Witnesses of the Seam. Their opposing positions concern practical questions — preserve or destroy a record, share or conceal knowledge, feed people with or without ration papers, stay hidden or stand openly, keep the old hymn or break it. Their disputes make the setting political and material rather than a backdrop of interchangeable cults.

The **24 world threads** connect named people, places, and institutions through errands, secrets, debts, missing objects, relics, and unresolved conflicts. Examples include Uc's endangered tally in the drain, Anselm's loose census leaf, the foundry's unassayed brass, a surviving page carried between readers, the Shut Chapel's clean oil, the silence of the false-sun choir, a missing axle-pin, debt tokens beneath Jupiter, and the silent vow at Saturn. A place contains a problem, a person has a stake in it, and an institution has something to gain or lose.

### Metaphysics as playable systems

The theology is not just flavor text. Its central ideas alter decisions and combat:

- **The Eight Chains** translate coercive systems into enemy abilities and player pressure: Isolation, Perceptual Fog, Induced Debility, Threat, Indulgence, Omnipotence, Degradation, and Trivial Demand. Their effects contribute to the Subjugation clock; accumulated pressure can leave the player **Entangled**.
- **The Masks** are temporary occult stances. Nyx favors concealment and withdrawal from the Dominion's gaze; Eris turns precision and disruption against its source; Lilith is the unblinking witness that pierces perceptual fog. Active Masks build risk, so remaining masked too long can trigger Dissolution, Isolation, or Exposure. Bare Face cools that risk.
- **The Two Ways** are competing routes through the metaphysical problem, not a binary morality meter. The Way of Return emphasizes refusing unchecked apotheosis, humility, and restitution. The Serpent's Way cuts seams through the Dominion's ledger and uses borrowed sovereignty without simply taking Rex Mundi's throne. Contracts and rites bind the player to restrictions; keeping an oath can earn a boon or permanent reward, while breaking it incurs a Forsworn consequence.
- **Apotheosis** is power with a structural cost. It can open the By Decree ending, but that victory is deliberately hollow: the player risks becoming a smaller Rex Mundi rather than escaping the system.
- **Relics** present a recurring trade. Work a relic for a temporary effect at an HP cost, or Transmute it and consume it for permanent character changes. Transmutation is irreversible.
- **False Light** gives immediate strength and recovery, then imposes the Reckoning. It is a loan, not a free buff.

### Living-world encounters and run aftermath

Alongside the authored world register, the game layers systems that make a run leave traces:

- **Rival Delvers** advance on coarse world ticks, giving the player a sense that other expeditions are moving through the labyrinth rather than waiting in a static queue.
- **Fallen Exile Echoes** are opt-in remnants of previous failed descents, adding traces of earlier runs to the present one.
- **Boss Phase II** gives designated major encounters a later combat phase instead of treating a boss as a single health bar and one behavior state.
- **Artifact Biographies** attach causal histories to artifacts, so an object's identity can include what happened to it and who carried or changed it.
- **Aftermath** preserves a short, immutable 15-turn post-death epilogue, recording consequences after the run ends.
- **Oath-Burn Escape** is a once-per-run emergency escape at or below 35% HP, but it comes with a pursuing Auditor-Hunter. Survival is purchased with a new liability.
- **Codex Mastery Seals** record mastery/conduct accomplishments without granting power, keeping the record separate from character balance.

The living-world systems are distinct from the lore registry: one describes what exists in the setting; the other adds simulation, encounter, and run-history behavior. The current release includes the listed systems, but not every registered mythic entity is guaranteed to spawn or act as a boss.

### Bosses, sovereign creatures, and artifacts

The content pack defines **12 named super-mobs** beyond the ordinary bestiary. They are world-scale presences with a specific ecological or political footprint: Vaelorax the Ashscale Sovereign (territorial dragon and furnace-breath), the Chitin Undercourt (amber-recording subterranean civilization), the Mycelial Chorus (memory-bearing fungal intelligence), Korrak the Basalt Strider (migrating titan), Archon Malrev (ossuary lich rebuilding a dead empire), Engine-Zero (brass census intelligence), the Cinder-Heart Peak (awakened volcanic intelligence), Veyr the Seam-Encircler (serpent that destabilizes borders), Thalassor the Cistern Leviathan (flooded-arch predator), the Iron-Hive Regent (self-replicating clockwork sovereign), the Weeping Glacier (living ice), and Mnemora the Pale Archive Hydra (seven-necked keeper of forbidden indexes).

There are also **18 named legendary artifacts** with their own mythic identity and provenance, from the Tablet of Unmeasured Salt, Vessel of Sweet Abzu, Dust Seal of Irkalla, and Triple Key of the Crossroads to the Brass Punch of the Zero Census and Amber Signet of the Undercourt. These sit alongside combat equipment, named artifacts, and 16 interactive Relics. See [super_mobs.json](../content/core/super_mobs.json) and [legendary_artifacts.json](../content/core/legendary_artifacts.json).

For the full reference — including named locations, deities, factions, people, threads, artifacts, provenance tags, and the boundaries between lore data and implemented mechanics — see [docs/LORE.md](LORE.md) and [content/lore/world_manifest.json](../content/lore/world_manifest.json).
