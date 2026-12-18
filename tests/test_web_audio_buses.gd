extends TestCase
## Web audio bus layout:
## - res://default_bus_layout.tres defines Master plus Music, Ambience, Combat,
##   Interface and Narrative, each sending to Master at 0 dB, unmuted and unsoloed.
## - The engine loads that layout at startup, so AudioManager.ensure_buses()
##   finds every bus and never calls AudioServer.add_bus(). Runtime add_bus()
##   disconnects Master from the output on single-threaded Godot 4.7.2 web
##   exports (Godot issue #119026), which silenced the GitHub Pages build.

const LAYOUT_PATH := "res://default_bus_layout.tres"


func test_default_bus_layout_defines_all_buses_sent_to_master() -> void:
	ok(ResourceLoader.exists(LAYOUT_PATH), "default_bus_layout.tres exists")
	var layout: Resource = load(LAYOUT_PATH)
	ok(layout is AudioBusLayout, "default_bus_layout.tres is an AudioBusLayout")
	var setting := String(ProjectSettings.get_setting("audio/buses/default_bus_layout", LAYOUT_PATH))
	eq(setting, LAYOUT_PATH, "project uses res://default_bus_layout.tres")

	var expected: Array[String] = AudioManager.BUSES
	var layout_text := FileAccess.get_file_as_string(LAYOUT_PATH)
	for i in range(1, expected.size()):
		ok(layout_text.contains('bus/%d/name = &"%s"' % [i, expected[i]]), "layout file declares bus %d as %s" % [i, expected[i]])
		ok(layout_text.contains('bus/%d/send = &"Master"' % i), "layout file sends bus %d to Master" % i)
	eq(layout_text.count("/name = "), expected.size() - 1, "layout file declares exactly the 5 non-Master buses")
	eq(AudioServer.bus_count, expected.size(), "startup bus count equals the %d AudioManager buses" % expected.size())
	for i in expected.size():
		if i >= AudioServer.bus_count:
			continue
		eq(AudioServer.get_bus_name(i), expected[i], "bus %d is %s" % [i, expected[i]])
		if i == 0:
			continue
		eq(String(AudioServer.get_bus_send(i)), "Master", "%s sends to Master" % expected[i])
		# Live volumes are overwritten by AudioManager from the saved settings,
		# so the layout defaults are checked in the file itself.
		ok(layout_text.contains("bus/%d/volume_db = 0.0" % i), "%s layout default is 0 dB" % expected[i])
		ok(layout_text.contains("bus/%d/mute = false" % i), "%s layout default is not muted" % expected[i])
		ok(layout_text.contains("bus/%d/solo = false" % i), "%s layout default is not soloed" % expected[i])


func test_ensure_buses_does_not_add_buses_at_runtime() -> void:
	var before := AudioServer.bus_count
	var names_before: Array[String] = []
	for i in before:
		names_before.append(AudioServer.get_bus_name(i))
	var am := AudioManager.new()
	am.ensure_buses()
	am.ensure_buses()
	eq(AudioServer.bus_count, before, "ensure_buses() adds no buses at runtime")
	var names_after: Array[String] = []
	for i in AudioServer.bus_count:
		names_after.append(AudioServer.get_bus_name(i))
	eq(names_after, names_before, "ensure_buses() leaves the bus order unchanged")
	for bus in AudioManager.BUSES:
		ok(AudioServer.get_bus_index(bus) >= 0, "bus %s present after ensure_buses()" % bus)
	am.free()
