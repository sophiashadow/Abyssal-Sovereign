class_name Ecology
extends RefCounted
## M5.4 Dungeon ecology definitions: traps, environmental hazards, secret doors,
## altars, shrines, ritual circles, locked vaults, wandering brokers, challenge monoliths,
## and procedural Sphere profiles.

const TRAPS := {
	"spike": {"name": "ledger-spike trap", "damage": "1d6+2", "damage_type": "physical", "status": "bleeding"},
	"cinder": {"name": "cinder-wire trap", "damage": "1d6+2", "damage_type": "fire", "status": "burning"},
	"rime": {"name": "rime-seal trap", "damage": "1d6+1", "damage_type": "cold", "status": "chilled"},
	"shackle": {"name": "shackle-snare trap", "damage": "1d4+1", "damage_type": "physical", "status": "pinned"},
	"snare": {"name": "ophite snare", "damage": "1d6+2", "damage_type": "void", "status": "pinned"},
}

const HAZARDS := {
	Tiles.ASH_EMBER: {"name": "smoldering embers", "damage_type": "fire", "status": "burning"},
	Tiles.RIME_ICE: {"name": "ossuary rime", "damage_type": "cold", "status": "chilled"},
	Tiles.MIASMA: {"name": "abyssal miasma", "damage_type": "void", "status": "hexed"},
	Tiles.SOLAR_GLARE: {"name": "false-sun glare", "damage_type": "radiant", "status": "exposure"},
}

const SPHERE_PROFILES := {
	1: {"hazard": Tiles.ASH_EMBER, "h_min": 3, "h_max": 6, "traps": ["spike", "rime"],
		"sites": [{"kind": "shrine", "sub": "eye"}, {"kind": "altar", "sub": "unbinding"}]},
	2: {"hazard": Tiles.RIME_ICE, "h_min": 4, "h_max": 7, "traps": ["spike", "shackle"],
		"sites": [{"kind": "vault_gate", "sub": "locked_vault"}, {"kind": "merchant", "sub": "broker"}, {"kind": "contract_lectern", "sub": "rites"}]},
	3: {"hazard": Tiles.SOLAR_GLARE, "h_min": 4, "h_max": 8, "traps": ["cinder", "shackle"],
		"sites": [{"kind": "altar", "sub": "unbinding"}, {"kind": "ritual_circle", "sub": "geometry"}, {"kind": "challenge", "sub": "trial_bell"}]},
	4: {"hazard": Tiles.SOLAR_GLARE, "h_min": 5, "h_max": 9, "traps": ["cinder", "shackle"],
		"sites": [{"kind": "shrine", "sub": "eye"}, {"kind": "vault_gate", "sub": "locked_vault"}, {"kind": "merchant", "sub": "broker"}, {"kind": "contract_lectern", "sub": "rites"}]},
	5: {"hazard": Tiles.ASH_EMBER, "h_min": 5, "h_max": 9, "traps": ["spike", "cinder", "shackle"],
		"sites": [{"kind": "ritual_circle", "sub": "geometry"}, {"kind": "vault_gate", "sub": "locked_vault"}, {"kind": "challenge", "sub": "trial_bell"}]},
	6: {"hazard": Tiles.MIASMA, "h_min": 5, "h_max": 10, "traps": ["rime", "shackle", "cinder"],
		"sites": [{"kind": "altar", "sub": "unbinding"}, {"kind": "merchant", "sub": "broker"}, {"kind": "vault_gate", "sub": "locked_vault"}, {"kind": "contract_lectern", "sub": "rites"}]},
	7: {"hazard": Tiles.MIASMA, "h_min": 6, "h_max": 10, "traps": ["shackle", "rime", "spike"],
		"sites": [{"kind": "shrine", "sub": "eye"}, {"kind": "ritual_circle", "sub": "geometry"}, {"kind": "challenge", "sub": "trial_bell"}]},
}

const BROKER_POOL: Array[String] = [
	"healing_salve", "bone_tincture", "cinder_flask", "ossuary_rime_vial",
	"scroll_of_identify", "scroll_of_unbind", "scroll_of_phase_step",
	"scroll_of_abyssal_lance", "vault_key", "witness_mantle", "abyssal_rod",
]


static func hazard_tile_from_name(name: String) -> int:
	match name:
		"none":
			return -1
		"ash_ember":
			return Tiles.ASH_EMBER
		"rime_ice":
			return Tiles.RIME_ICE
		"miasma":
			return Tiles.MIASMA
		"solar_glare":
			return Tiles.SOLAR_GLARE
	return -2


static func site_def_from_key(key: String) -> Dictionary:
	match key:
		"altar":
			return {"kind": "altar", "sub": "unbinding"}
		"shrine":
			return {"kind": "shrine", "sub": "eye"}
		"ritual_circle":
			return {"kind": "ritual_circle", "sub": "geometry"}
		"vault_gate":
			return {"kind": "vault_gate", "sub": "locked_vault"}
		"merchant":
			return {"kind": "merchant", "sub": "broker"}
		"contract_lectern":
			return {"kind": "contract_lectern", "sub": "rites"}
		"challenge":
			return {"kind": "challenge", "sub": "trial_bell"}
	return {}


static func glyph(feat: Dictionary) -> String:
	match String(feat.get("kind", "")):
		"trap":
			return "_" if bool(feat.get("used", false)) else "^"
		"secret_door":
			return "'" if bool(feat.get("used", false)) else "+"
		"altar":
			return "_"
		"shrine":
			return "&"
		"ritual_circle":
			return "O"
		"vault_gate":
			return "'" if bool(feat.get("used", false)) else "="
		"merchant":
			return "$"
		"contract_lectern":
			return "%"
		"challenge":
			return "!"
		"ward_sigil":
			return "*"
		"emitter":
			return "!" if bool(feat.get("is_ticking", false)) else "*"
		"npc":
			return "N"
		"rune_puzzle":
			return "&"
		"abandoned_rite":
			return "o"
		"sanctuary_hearth":
			return "^"
		"echo_cache":
			return "~"
		"mythic_shrine":
			return "&"
		"super_mob_trace":
			return "~"
		"rival_trace":
			return ","
		"portcullis":
			return ":" if bool(feat.get("open", true)) else "|"
		"override_lever":
			return "\\" if bool(feat.get("used", false)) else "/"
	return "?"


static func color(feat: Dictionary) -> String:
	if bool(feat.get("used", false)):
		return "#6a5f70"
	match String(feat.get("kind", "")):
		"trap":
			return "#ff4d6d"
		"secret_door":
			return "#c6aa70"
		"altar":
			return "#eee5d3"
		"shrine":
			return "#78bea7"
		"ritual_circle":
			return "#c77dff"
		"vault_gate":
			return "#f2c35c"
		"merchant":
			return "#f2c35c"
		"contract_lectern":
			return "#c77dff"
		"challenge":
			return "#ff7a33"
		"ward_sigil":
			return "#c77dff"
		"emitter":
			return "#ff7a33" if bool(feat.get("is_ticking", false)) else "#c6aa70"
		"npc":
			return "#78bea7"
		"rune_puzzle", "abandoned_rite":
			return "#c77dff"
		"sanctuary_hearth":
			return "#78bea7"
		"echo_cache":
			return "#d3bea0"
		"mythic_shrine":
			return "#f2c35c"
		"super_mob_trace":
			return "#c77dff"
		"rival_trace":
			return "#d3bea0"
		"portcullis":
			return "#c6aa70" if bool(feat.get("open", true)) else "#ff7a33"
		"override_lever":
			return "#78bea7" if bool(feat.get("used", false)) else "#f2c35c"
	return "#eee5d3"


static func label(feat: Dictionary) -> String:
	match String(feat.get("kind", "")):
		"trap":
			var tname := String(TRAPS.get(String(feat.get("sub", "spike")), {}).get("name", "trap"))
			return tname + (" (disarmed)" if bool(feat.get("used", false)) else "")
		"secret_door":
			return "revealed passage" if bool(feat.get("used", false)) else "secret cache door"
		"altar":
			return "Altar of Unbinding" + (" (spent)" if bool(feat.get("used", false)) else "")
		"shrine":
			return "Shrine of the Unblinking Eye" + (" (spent)" if bool(feat.get("used", false)) else "")
		"ritual_circle":
			return "Geometric Ritual Circle" + (" (spent)" if bool(feat.get("used", false)) else "")
		"vault_gate":
			return "Locked Audit Vault" + (" (opened)" if bool(feat.get("used", false)) else "")
		"merchant":
			return "Wandering Debt-Broker"
		"contract_lectern":
			return "Lectern of Rites"
		"challenge":
			return "Trial Bell Monolith" + (" (rung)" if bool(feat.get("used", false)) else "")
		"ward_sigil":
			return "Ophite Ward-Sigil"
		"emitter":
			var rem := int(feat.get("ticks_remaining", 0))
			return "linked emitter (armed: %d)" % rem if bool(feat.get("is_ticking", false)) else "linked emitter"
		"npc":
			return String(feat.get("npc_name", feat.get("sub", "Unrecorded Traveler")))
		"rune_puzzle":
			return "Unsealed Rune Lock" + (" (cleared)" if bool(feat.get("used", false)) else "")
		"abandoned_rite":
			return "Abandoned Chalk Circle" + (" (cleared)" if bool(feat.get("used", false)) else "")
		"sanctuary_hearth":
			return "Shuttered Sanctuary Hearth" + (" (cold)" if bool(feat.get("used", false)) else "")
		"echo_cache":
			return "Wall-Hollow Echo" + (" (empty)" if bool(feat.get("used", false)) else "")
		"mythic_shrine":
			return String(feat.get("cosmo_label", "Ancient Way-Shrine")) + (" (silent)" if bool(feat.get("used", false)) else "")
		"super_mob_trace":
			return String(feat.get("cosmo_label", "Colossal Trace")) + (" (investigated)" if bool(feat.get("used", false)) else "")
		"rival_trace":
			return "footprints of %s" % String(feat.get("sub", "a rival exile"))
		"portcullis":
			return "iron portcullis (open)" if bool(feat.get("open", true)) else "iron portcullis (sealed)"
		"override_lever":
			return "override lever (pulled)" if bool(feat.get("used", false)) else "override lever"
	return "feature"


static func description(feat: Dictionary) -> String:
	match String(feat.get("kind", "")):
		"trap":
			return "Disarmed mechanism." if bool(feat.get("used", false)) else "A concealed Dominion mechanism underfoot."
		"secret_door":
			return "An opened hidden cache." if bool(feat.get("used", false)) else "False-flagged stonework hiding an unrecorded cache."
		"altar":
			return "A cracked stone slab scored outside Prosay's ledger. Unbinds curses or blesses endurance at blood cost."
		"shrine":
			return "An altar etched with the Eye. Witnesses hidden items and traps, or trades apotheosis for Will."
		"ritual_circle":
			return "Chalk-chalked Geometry still humming. Inscribes affixes onto gear or drains cooldowns & Mask strain."
		"vault_gate":
			return "Heavy black-iron audit bars sealing untouched salvage inside."
		"merchant":
			return "A hooded clerk from the lower seams trading salvage for blood or spare goods."
		"contract_lectern":
			return "A black-lacquered lectern open to the rites of the Two Ways. Sign a divine contract: a boon now, an oath to keep, a reward if you do."
		"challenge":
			return "An iron bell inscribed 'RING TO PROVE WORTH'. Summons an ambush for elite plunder and growth."
		"ward_sigil":
			return "A humming geometric ward that strikes adjacent foes with Void."
		"emitter":
			return "A linked wall or floor mechanism that discharges shortly after its pressure plate clicks." if not bool(feat.get("used", false)) else "A spent emitter."
		"npc":
			return "A recurring soul navigating Terra Tenebrae's competing institutions."
		"rune_puzzle":
			return "A three-ring chalk lock left humming in a vault corner. Align the order safely or break it open."
		"abandoned_rite":
			return "Half-erased geometric salt lines still radiating faint residue. Complete the rite or scrape it clean."
		"sanctuary_hearth":
			return "A cold stone basin with buried embers where unrecorded runners catch breath below sight."
		"echo_cache":
			return "Loose masonry hiding survey scraps and salvaged stock forgotten behind false walls."
		"mythic_shrine":
			return "An ancient devotional stone older than the Inquisition's ledger. Offer devotion, blood, or knowledge—or invoke a miracle at high favor."
		"super_mob_trace":
			return "Unmistakable evidence left by an extraordinary world entity roaming this Sphere."
		"rival_trace":
			return "Cold tallow wax and boot-marks left by another exile descending through the labyrinth."
		"portcullis":
			return "Heavy counterweighted iron bars linked to an override lever inside the chamber."
		"override_lever":
			return "An iron counterweight lever that opens or seals linked portcullises in this room."
	return ""


static func is_interactive(feat: Dictionary) -> bool:
	if feat.is_empty():
		return false
	var k := String(feat.get("kind", ""))
	if k == "trap" or k == "ward_sigil" or k == "portcullis":
		return false
	if bool(feat.get("used", false)) and not (k in ["merchant", "npc", "override_lever"]):
		return false
	return true
