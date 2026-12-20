extends TestCase
## Automated verification for T4.2 causal mythic artifact biography rewriting.


func test_item_bio_bounds_dedupe_and_optional_serialization() -> void:
	var it := Item.new()
	it.id = 10
	it.template_id = "notched_longsword"
	it.quantity = 1
	ok(not it.to_dict().has("bio"), "empty bio omitted from serialized dict")
	ok(not it.record_bio("   "), "blank entry ignored")
	ok(it.record_bio("First deed"), "records first deed")
	ok(not it.record_bio("First deed"), "skips consecutive duplicate")
	for i in 6:
		it.record_bio("Deed %d" % i)
	eq(it.bio.size(), Item.MAX_BIO, "bio capped at MAX_BIO")
	eq(it.bio[0], "Deed 1", "oldest entry trimmed when over cap")
	eq(it.bio[it.bio.size() - 1], "Deed 5", "newest entry retained")
	var rt := Item.from_dict(it.to_dict())
	eq(rt.bio, it.bio, "bio survives Item save/load round-trip")


func test_world_records_boss_uncurse_and_sphere_bio_without_leaking() -> void:
	var w := World.new_run(db(), 4201, "human", "fallen_knight", "Chronicler")
	var art := w._new_item("notched_longsword")
	art.rarity = "artifact"
	art.buc = "cursed"
	art.identified = true
	w.player.equipment["weapon"] = art
	var common := w._new_item("rusted_blade")
	common.rarity = "common"
	common.identified = true
	w.player.equipment.erase("armor")

	var boss := Actor.new()
	boss.id = w.next_entity_id
	w.next_entity_id += 1
	boss.template_id = "vault_enumerator"
	boss.name = "The Vault Enumerator"
	boss.tags = ["boss"]
	boss.xp_value = 10
	w.current_floor().actors.append(boss)
	w._kill_monster(boss)
	ok(art.bio.size() == 1 and art.bio[0].find("Slew The Vault Enumerator") >= 0, "boss kill recorded on artifact")
	eq(common.bio.size(), 0, "common gear stays uncluttered")

	w.unbind_curses(true)
	eq(art.bio.size(), 2, "uncursing notable gear appends provenance")
	ok(art.bio[1].find("Unbound in Sphere") >= 0, "uncurse line mentions Sphere")

	w._enter_floor_by_id(db().spine_floor_id(2), "above")
	eq(art.bio.size(), 3, "crossing into new Sphere records provenance")
	ok(art.bio[2].find("Entered Sphere 2") >= 0, "Sphere crossing line recorded")

	var exp_id := Explain.item(w, db(), art)
	ok(String(exp_id["body"]).find("Provenance:") >= 0, "Explain.item shows provenance for identified artifact")
	art.identified = false
	var exp_unid := Explain.item(w, db(), art)
	ok(String(exp_unid["body"]).find("Provenance:") < 0, "Explain.item never leaks provenance while unidentified")
	art.identified = true

	var errs: PackedStringArray = []
	var reloaded := World.from_dict(db(), w.to_dict(), errs)
	eq(errs.size(), 0, "v14 save round-trip clean with bio: %s" % ", ".join(errs))
	eq(reloaded.player.equipped("weapon").bio, art.bio, "artifact bio preserved across World save/load")
