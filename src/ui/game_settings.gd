class_name GameSettings
extends RefCounted
## Player preferences, stored in user://settings.cfg. Separate from the run
## save: deleting a run on death never touches settings.

const PATH := "user://settings.cfg"
const TEXT_SCALES: Array[float] = [0.85, 1.0, 1.15, 1.3, 1.5, 1.75]
const CONTROL_SCALES: Array[float] = [0.85, 1.0, 1.15, 1.3, 1.5, 1.75]
const TILE_SIZES: Array[int] = [16, 20, 24, 28, 32, 40, 48, 64]
const ZOOM_LEVELS: Array[float] = [0.75, 1.0, 1.25, 1.5, 2.0]
const COLOR_MODES: Array[String] = ["Standard", "Deutan/Protan", "Tritan"]
const ANIM_SPEEDS: Array[float] = [0.5, 1.0, 1.5, 2.0]
const FLASH_LEVELS: Array[float] = [0.0, 0.3, 0.6, 1.0]

var text_scale_index: int = 1
var control_scale_index: int = 1
var tile_size_index: int = 4
## M8.2 presentation & accessibility preferences (never affect simulation).
var render_mode: String = "tiles" ## "tiles" or "glyph"
var integer_scale: bool = true
var camera_zoom: float = 1.25
var decorative_lighting: bool = true
var minimap_enabled: bool = true
var dock_minimap_sidebar: bool = true
var tooltip_delay_ms: int = 160
var color_mode: int = 0 ## 0=Standard, 1=R/G-safe, 2=B/Y-safe
var high_contrast: bool = false
var left_handed: bool = false
## M8.6 motion & visual feedback preferences.
var anim_speed: float = 1.0
var instant_actions: bool = false
var reduced_motion: bool = false
var screen_shake: bool = true
var particles: bool = true
var floating_text: bool = true
var flash_intensity: float = 0.6
## M8.9 narrative & accessibility presentation toggle.
var narrative_banners: bool = true
## M8.7 audio & liturgical soundscape preferences.
var audio_enabled: bool = true
var footstep_sounds: bool = false
var vol_master: float = 0.85
var vol_music: float = 0.70
var vol_ambience: float = 0.65
var vol_combat: float = 0.80
var vol_interface: float = 0.75
var vol_narrative: float = 0.80
## On-screen d-pad and action buttons. Defaults on for touch devices.
var touch_controls: bool = false
## Control scheme preset: "dcss" (Arrows/Numpad/Vi) or "wasd" (WASD+QEZC/Arrows/Numpad).
var key_preset: String = "dcss"
## Steps per second while travelling or auto-exploring.
var travel_speed: int = 20
## When true, auto-explore and travel run to their stop in one go instead of animating.
var instant_auto: bool = false
## Advisory lines on the Sphere Gate screen (under-levelled, low health, no healing).
var warn_descent: bool = true
## M7.8 onboarding: optional one-time hints, and the profile last chosen.
var hints_on: bool = true
var hints_seen: Dictionary = {}
var last_profile: String = "exile"
## Ask before irreversible choices (Transmute, abandoning a thread, dropping a relic or rare item).
var confirm_destructive: bool = true
## T3.4 Opt-in loading of declarative JSON packs from user://mods/ on startup.
var load_mods: bool = false
## T4.1 Opt-in Fallen Exile echo encounters from local user://morgues/.
var echoes_enabled: bool = false
## Which message kinds the log shows; indexes LOG_FILTERS.
var log_filter_index: int = 0
## Pack view: indexes Assist.SORTS and Assist.FILTERS.
var inv_sort_index: int = 0
var inv_filter_index: int = 0
## Rebound keys: action id -> keycode. Missing actions use SHORTCUT_DEFAULTS.
var shortcuts: Dictionary = {}

const KEY_PRESETS: Array[String] = ["dcss", "wasd"]
const TOOLTIP_DELAYS: Array[int] = [0, 120, 160, 260, 400]

const LOG_FILTERS: Array = [
	{"name": "All", "kinds": []},
	{"name": "Combat", "kinds": ["combat", "danger", "good"]},
	{"name": "Dangers", "kinds": ["danger"]},
	{"name": "Story", "kinds": ["lore", "good"]},
]
## Rebindable commands, in menu order: id -> [label, default key]. Movement,
## wait, stairs, talent numbers 1-6 and Esc are fixed.
const SHORTCUT_ORDER: Array[String] = [
	"autofight", "explore", "pickup", "inventory", "quickuse", "drop",
	"rest", "look", "build", "abilities", "fire", "search", "interact",
	"masks", "dungeon_map", "atlas", "people", "threads", "codex", "help", "logfilter",
]
const SHORTCUT_DEFAULTS := {
	"autofight": ["Auto-fight", KEY_TAB],
	"explore": ["Auto-explore", KEY_O],
	"pickup": ["Get", KEY_G],
	"inventory": ["Bag", KEY_I],
	"quickuse": ["Quick-use", KEY_Q],
	"drop": ["Drop", KEY_MASK_SHIFT | KEY_G],
	"rest": ["Rest", KEY_R],
	"look": ["Look", KEY_X],
	"build": ["Build", KEY_C],
	"abilities": ["Abilities", KEY_MASK_SHIFT | KEY_C],
	"fire": ["Fire", KEY_F],
	"search": ["Search", KEY_MASK_SHIFT | KEY_X],
	"interact": ["Use feature", KEY_E],
	"masks": ["Masks", KEY_M],
	"dungeon_map": ["Dungeon map", KEY_MASK_SHIFT | KEY_M],
	"atlas": ["Atlas", KEY_MASK_SHIFT | KEY_O],
	"people": ["People", KEY_P],
	"threads": ["Threads", KEY_T],
	"codex": ["Codex", KEY_Z],
	"help": ["Controls & Help", KEY_SLASH],
	"logfilter": ["Log filter", KEY_MASK_CTRL | KEY_L],
}
const WASD_OVERRIDES := {
	"abilities": KEY_B,
	"build": KEY_U,
	"search": KEY_J,
	"interact": KEY_N,
	"quickuse": KEY_H,
	"drop": KEY_Y,
	"codex": KEY_K,
}
## Keys that movement already owns; never offered for rebinding.
const RESERVED_KEYS: Array[int] = [KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_PERIOD, KEY_COMMA,
		KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_W, KEY_A, KEY_S, KEY_D,
		KEY_H, KEY_J, KEY_K, KEY_L, KEY_Y, KEY_U, KEY_B, KEY_N,
		KEY_KP_1, KEY_KP_2, KEY_KP_3, KEY_KP_4, KEY_KP_5, KEY_KP_6, KEY_KP_7, KEY_KP_8, KEY_KP_9, KEY_KP_PERIOD,
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6]
const WASD_RESERVED_KEYS: Array[int] = [KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_PERIOD, KEY_COMMA,
		KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_W, KEY_A, KEY_S, KEY_D, KEY_Q, KEY_E, KEY_Z, KEY_C,
		KEY_KP_1, KEY_KP_2, KEY_KP_3, KEY_KP_4, KEY_KP_5, KEY_KP_6, KEY_KP_7, KEY_KP_8, KEY_KP_9, KEY_KP_PERIOD,
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6]


func _init() -> void:
	var is_mobile_env := OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")
	touch_controls = DisplayServer.is_touchscreen_available() or is_mobile_env
	if is_mobile_env:
		text_scale_index = 2
		control_scale_index = 3
		tile_size_index = 4
		camera_zoom = 1.5


func text_scale() -> float:
	return TEXT_SCALES[clampi(text_scale_index, 0, TEXT_SCALES.size() - 1)]


func control_scale() -> float:
	return CONTROL_SCALES[clampi(control_scale_index, 0, CONTROL_SCALES.size() - 1)]


func tile_size() -> int:
	return TILE_SIZES[clampi(tile_size_index, 0, TILE_SIZES.size() - 1)]


func log_kinds() -> Array:
	return LOG_FILTERS[clampi(log_filter_index, 0, LOG_FILTERS.size() - 1)]["kinds"]


func log_filter_name() -> String:
	return String(LOG_FILTERS[clampi(log_filter_index, 0, LOG_FILTERS.size() - 1)]["name"])


func reserved_keys() -> Array[int]:
	return WASD_RESERVED_KEYS if key_preset == "wasd" else RESERVED_KEYS


func key_for(action: String) -> int:
	if shortcuts.has(action):
		return int(shortcuts[action])
	if key_preset == "wasd" and WASD_OVERRIDES.has(action):
		return int(WASD_OVERRIDES[action])
	return int(SHORTCUT_DEFAULTS[action][1]) if SHORTCUT_DEFAULTS.has(action) else KEY_NONE


static func key_display(kc: int) -> String:
	if kc == KEY_NONE:
		return ""
	var prefix := ""
	if (kc & KEY_MASK_CTRL) != 0:
		prefix += "^"
	if (kc & KEY_MASK_ALT) != 0:
		prefix += "Alt+"
	if (kc & KEY_MASK_SHIFT) != 0:
		prefix += "S+"
	var base := kc & ~(KEY_MASK_SHIFT | KEY_MASK_CTRL | KEY_MASK_ALT | KEY_MASK_META)
	match base:
		KEY_TAB: return prefix + "Tab"
		KEY_SLASH: return "?" if prefix == "" else prefix + "/"
		KEY_ESCAPE: return prefix + "Esc"
		KEY_ENTER, KEY_KP_ENTER: return prefix + "Enter"
		KEY_SPACE: return prefix + "Space"
		KEY_PERIOD: return prefix + "."
		KEY_COMMA: return prefix + ","
	var s := OS.get_keycode_string(base)
	if s.length() == 1:
		return prefix + s.to_upper()
	return prefix + s


## The action bound to `keycode`, or "".
func action_for(keycode: int) -> String:
	for a in SHORTCUT_ORDER:
		if key_for(a) == keycode:
			return a
	return ""


## Rebinds `action` to `keycode`. Returns "" on success, else why not.
func rebind(action: String, keycode: int) -> String:
	if not SHORTCUT_DEFAULTS.has(action):
		return "Unknown command."
	if reserved_keys().has(keycode):
		return "%s is used for movement or menus." % key_display(keycode)
	var other := action_for(keycode)
	if other != "" and other != action:
		return "%s is already %s." % [key_display(keycode), String(SHORTCUT_DEFAULTS[other][0])]
	shortcuts[action] = keycode
	return ""


func reset_shortcuts() -> void:
	shortcuts.clear()


func set_key_preset(preset: String) -> void:
	var p := preset if preset in KEY_PRESETS else "dcss"
	if p != key_preset:
		key_preset = p
		shortcuts.clear()


static func _cfg_bool(cfg: ConfigFile, sec: String, key: String, fallback: bool) -> bool:
	var v: Variant = cfg.get_value(sec, key, fallback)
	if v is bool:
		return v
	if v is int or v is float:
		return float(v) != 0.0
	return fallback


static func _cfg_int(cfg: ConfigFile, sec: String, key: String, fallback: int) -> int:
	var v: Variant = cfg.get_value(sec, key, fallback)
	if v is int or v is float:
		return int(v)
	return fallback


static func _cfg_float(cfg: ConfigFile, sec: String, key: String, fallback: float) -> float:
	var v: Variant = cfg.get_value(sec, key, fallback)
	if v is float or v is int:
		var f := float(v)
		return f if is_finite(f) else fallback
	return fallback


static func _cfg_str(cfg: ConfigFile, sec: String, key: String, fallback: String) -> String:
	var v: Variant = cfg.get_value(sec, key, fallback)
	return String(v) if v is String else fallback


func load_from_disk() -> void:
	load_from_path(PATH)


func load_from_path(path: String) -> void:
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return
	text_scale_index = clampi(_cfg_int(cfg, "display", "text_scale_index", text_scale_index), 0, TEXT_SCALES.size() - 1)
	control_scale_index = clampi(_cfg_int(cfg, "display", "control_scale_index", control_scale_index), 0, CONTROL_SCALES.size() - 1)
	tile_size_index = clampi(_cfg_int(cfg, "display", "tile_size_index", tile_size_index), 0, TILE_SIZES.size() - 1)
	var rm := _cfg_str(cfg, "display", "render_mode", render_mode)
	render_mode = rm if rm in ["tiles", "glyph"] else "tiles"
	integer_scale = _cfg_bool(cfg, "display", "integer_scale", integer_scale)
	camera_zoom = clampf(_cfg_float(cfg, "display", "camera_zoom", camera_zoom), 0.75, 2.0)
	decorative_lighting = _cfg_bool(cfg, "display", "decorative_lighting", decorative_lighting)
	minimap_enabled = _cfg_bool(cfg, "display", "minimap_enabled", minimap_enabled)
	dock_minimap_sidebar = _cfg_bool(cfg, "display", "dock_minimap_sidebar", dock_minimap_sidebar)
	tooltip_delay_ms = clampi(_cfg_int(cfg, "display", "tooltip_delay_ms", tooltip_delay_ms), 0, 600)
	color_mode = clampi(_cfg_int(cfg, "accessibility", "color_mode", color_mode), 0, COLOR_MODES.size() - 1)
	high_contrast = _cfg_bool(cfg, "accessibility", "high_contrast", high_contrast)
	left_handed = _cfg_bool(cfg, "accessibility", "left_handed", left_handed)
	narrative_banners = _cfg_bool(cfg, "accessibility", "narrative_banners", narrative_banners)
	anim_speed = clampf(_cfg_float(cfg, "motion", "anim_speed", anim_speed), 0.5, 2.0)
	instant_actions = _cfg_bool(cfg, "motion", "instant_actions", instant_actions)
	reduced_motion = _cfg_bool(cfg, "motion", "reduced_motion", reduced_motion)
	screen_shake = _cfg_bool(cfg, "motion", "screen_shake", screen_shake)
	particles = _cfg_bool(cfg, "motion", "particles", particles)
	floating_text = _cfg_bool(cfg, "motion", "floating_text", floating_text)
	flash_intensity = clampf(_cfg_float(cfg, "motion", "flash_intensity", flash_intensity), 0.0, 1.0)
	audio_enabled = _cfg_bool(cfg, "audio", "audio_enabled", audio_enabled)
	footstep_sounds = _cfg_bool(cfg, "audio", "footstep_sounds", footstep_sounds)
	vol_master = clampf(_cfg_float(cfg, "audio", "vol_master", vol_master), 0.0, 1.0)
	vol_music = clampf(_cfg_float(cfg, "audio", "vol_music", vol_music), 0.0, 1.0)
	vol_ambience = clampf(_cfg_float(cfg, "audio", "vol_ambience", vol_ambience), 0.0, 1.0)
	vol_combat = clampf(_cfg_float(cfg, "audio", "vol_combat", vol_combat), 0.0, 1.0)
	vol_interface = clampf(_cfg_float(cfg, "audio", "vol_interface", vol_interface), 0.0, 1.0)
	vol_narrative = clampf(_cfg_float(cfg, "audio", "vol_narrative", vol_narrative), 0.0, 1.0)
	touch_controls = _cfg_bool(cfg, "input", "touch_controls", touch_controls)
	var kp := _cfg_str(cfg, "input", "key_preset", key_preset)
	key_preset = kp if kp in KEY_PRESETS else "dcss"
	travel_speed = clampi(_cfg_int(cfg, "input", "travel_speed", travel_speed), 5, 60)
	instant_auto = _cfg_bool(cfg, "input", "instant_auto", instant_auto)
	warn_descent = _cfg_bool(cfg, "assist", "warn_descent", warn_descent)
	hints_on = _cfg_bool(cfg, "assist", "hints_on", hints_on)
	last_profile = _cfg_str(cfg, "assist", "last_profile", last_profile)
	hints_seen.clear()
	if cfg.has_section("hints"):
		for h in cfg.get_section_keys("hints"):
			if _cfg_bool(cfg, "hints", h, false):
				hints_seen[h] = true
	confirm_destructive = _cfg_bool(cfg, "assist", "confirm_destructive", confirm_destructive)
	load_mods = _cfg_bool(cfg, "content", "load_mods", load_mods)
	echoes_enabled = _cfg_bool(cfg, "content", "echoes_enabled", echoes_enabled)
	log_filter_index = clampi(_cfg_int(cfg, "assist", "log_filter_index", log_filter_index), 0, LOG_FILTERS.size() - 1)
	inv_sort_index = clampi(_cfg_int(cfg, "assist", "inv_sort_index", inv_sort_index), 0, Assist.SORTS.size() - 1)
	inv_filter_index = clampi(_cfg_int(cfg, "assist", "inv_filter_index", inv_filter_index), 0, Assist.FILTERS.size() - 1)
	var rkeys := reserved_keys()
	shortcuts.clear()
	if cfg.has_section("shortcuts"):
		for a in cfg.get_section_keys("shortcuts"):
			var kc := _cfg_int(cfg, "shortcuts", a, KEY_NONE)
			if SHORTCUT_DEFAULTS.has(a) and kc != KEY_NONE and not rkeys.has(kc):
				shortcuts[a] = kc
	# A hand-edited file must not bind one key to two commands.
	var seen := {}
	for a in SHORTCUT_ORDER:
		var kc := key_for(a)
		if seen.has(kc):
			shortcuts.erase(a)
		seen[kc] = true


func save_to_disk() -> void:
	save_to_path(PATH)


func save_to_path(path: String) -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("display", "text_scale_index", text_scale_index)
	cfg.set_value("display", "control_scale_index", control_scale_index)
	cfg.set_value("display", "tile_size_index", tile_size_index)
	cfg.set_value("display", "render_mode", render_mode)
	cfg.set_value("display", "integer_scale", integer_scale)
	cfg.set_value("display", "camera_zoom", camera_zoom)
	cfg.set_value("display", "decorative_lighting", decorative_lighting)
	cfg.set_value("display", "minimap_enabled", minimap_enabled)
	cfg.set_value("display", "dock_minimap_sidebar", dock_minimap_sidebar)
	cfg.set_value("display", "tooltip_delay_ms", tooltip_delay_ms)
	cfg.set_value("accessibility", "color_mode", color_mode)
	cfg.set_value("accessibility", "high_contrast", high_contrast)
	cfg.set_value("accessibility", "left_handed", left_handed)
	cfg.set_value("accessibility", "narrative_banners", narrative_banners)
	cfg.set_value("motion", "anim_speed", anim_speed)
	cfg.set_value("motion", "instant_actions", instant_actions)
	cfg.set_value("motion", "reduced_motion", reduced_motion)
	cfg.set_value("motion", "screen_shake", screen_shake)
	cfg.set_value("motion", "particles", particles)
	cfg.set_value("motion", "floating_text", floating_text)
	cfg.set_value("motion", "flash_intensity", flash_intensity)
	cfg.set_value("audio", "audio_enabled", audio_enabled)
	cfg.set_value("audio", "footstep_sounds", footstep_sounds)
	cfg.set_value("audio", "vol_master", vol_master)
	cfg.set_value("audio", "vol_music", vol_music)
	cfg.set_value("audio", "vol_ambience", vol_ambience)
	cfg.set_value("audio", "vol_combat", vol_combat)
	cfg.set_value("audio", "vol_interface", vol_interface)
	cfg.set_value("audio", "vol_narrative", vol_narrative)
	cfg.set_value("input", "touch_controls", touch_controls)
	cfg.set_value("input", "key_preset", key_preset)
	cfg.set_value("input", "travel_speed", travel_speed)
	cfg.set_value("input", "instant_auto", instant_auto)
	cfg.set_value("assist", "warn_descent", warn_descent)
	cfg.set_value("assist", "hints_on", hints_on)
	cfg.set_value("assist", "last_profile", last_profile)
	for h in hints_seen:
		cfg.set_value("hints", String(h), true)
	cfg.set_value("assist", "confirm_destructive", confirm_destructive)
	cfg.set_value("content", "load_mods", load_mods)
	cfg.set_value("content", "echoes_enabled", echoes_enabled)
	cfg.set_value("assist", "log_filter_index", log_filter_index)
	cfg.set_value("assist", "inv_sort_index", inv_sort_index)
	cfg.set_value("assist", "inv_filter_index", inv_filter_index)
	for a in shortcuts:
		cfg.set_value("shortcuts", String(a), int(shortcuts[a]))
	var tmp := path + ".tmp"
	var dir := DirAccess.open(path.get_base_dir())
	if dir != null and cfg.save(tmp) == OK:
		if dir.rename(tmp.get_file(), path.get_file()) != OK:
			dir.remove(tmp.get_file())
			cfg.save(path)
	else:
		cfg.save(path)
