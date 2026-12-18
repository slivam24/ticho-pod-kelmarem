extends SceneTree
## Test úkolů kapitoly 1 (bez okna): godot --headless --path . -s res://tests/test_quests.gd

var failed := false
var main
var q
var hero
var inv
var rep


func check(ok: bool, msg: String) -> void:
	print(("OK   " if ok else "FAIL ") + msg)
	failed = failed or not ok


## Promluví s postavou na políčku a odklikne dialog. Vrátí všechny řádky (přeložené).
func talk(cell: Vector2i) -> PackedStringArray:
	main.player.interact.emit(cell)
	var out := PackedStringArray([main.dialog.text_label.text])
	while main.dialog.visible and main.dialog.choice_box.get_child_count() == 0:
		main.dialog.advance()
		if main.dialog.visible and main.dialog.choice_box.get_child_count() == 0:
			out.append(main.dialog.text_label.text)
	if main.dialog.choice_box.get_child_count() > 0 and main.dialog.choice_box.get_child(0).text == "Zatím nic":
		main.dialog.choose(0)  # alternativy úkolu: tady je nechceme
		while main.dialog.visible:
			main.dialog.advance()
	return out


## Sebere věc z úkolu v dolech (na mapě musí ležet).
func pick(node_name: String) -> bool:
	var p = main.map.get_node_or_null(node_name)
	if p == null:
		return false
	main._on_player_interact(p.cell())
	return true


func fresh() -> void:
	q.state = {}
	hero.reset()
	inv.reset()
	rep.reset()


func _initialize() -> void:
	TranslationServer.set_locale("cs")
	root.get_node("Quests").gates = false
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for r in [main.group_rng, root.get_node("Quests").rng, root.get_node("Reputation").rng]:  # pevné losování: test nepadá náhodou
		r.seed = 7
	await process_frame
	q = root.get_node("Quests")
	hero = root.get_node("Hero")
	inv = root.get_node("Inventory")
	rep = root.get_node("Reputation")
	var hud: Label = main.get_node("Hud/Quests")
	var dorgan := Vector2i(4, 12)
	var hrubos := Vector2i(32, 14)
	var pistik := Vector2i(29, 19)
	var jirka := Vector2i(17, 12)
	var hanus := Vector2i(4, 5)  # ubikace

	# Věci z úkolů leží v dolech jen při aktivním úkolu
	main.load_map("res://scenes/maps/mine.tscn", Vector2i(23, 26))
	await process_frame
	check(main.map.get_node_or_null("OldPickaxe") == null and main.map.get_node_or_null("Package") == null, "bez úkolu v dolech nic neleží")

	# Ke všem věcem z úkolů jde dojít od vchodu
	# (docs/mapa-tabora-a-dolu.md, Úkolové body)
	var p = main.player
	var spots := [
		["res://scenes/maps/mine.tscn", Vector2i(23, 26), {"OldPickaxe": Vector2i(12, 4), "Package": Vector2i(11, 25)}],
		["res://scenes/maps/mine2.tscn", Vector2i(51, 30), {"Herb": Vector2i(16, 30)}],
		["res://scenes/maps/mine3.tscn", Vector2i(3, 4), {"SealPocket": Vector2i(2, 20)}],
	]
	for s in spots:
		q.state = {"q_pickaxe": {"status": "active", "progress": 0}, "q_sick": {"status": "active", "progress": 0}, "q_package": {"status": "active", "progress": 0}, "q_trace": {"status": "active", "progress": 0}}
		main.load_map(s[0], s[1])
		await process_frame
		var reach := {p.cell: true}
		var todo: Array[Vector2i] = [p.cell]
		while not todo.is_empty():
			var c: Vector2i = todo.pop_front()
			for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				if not reach.has(c + d) and p.can_walk(c + d):
					reach[c + d] = true
					todo.append(c + d)
		var cells: Dictionary = s[2]
		for n in cells:
			var near := [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].any(func(d): return reach.has(cells[n] + d))
			check(main.map.get_node(n).cell() == cells[n] and near and not p.can_walk(cells[n]), "%s: na místě, jde k němu dojít a nedá se přes něj přejít" % n)
	check(not main.map.get_node("Rubble").visible and p.can_walk(Vector2i(5, 20)), "s úkolem 8 je sesuv pryč")
	q.state = {}
	main.load_map("res://scenes/maps/mine3.tscn", Vector2i(3, 4))
	check(main.map.get_node("Rubble").cell() == Vector2i(5, 20) and main.map.get_node("Rubble2").cell() == Vector2i(5, 21), "bez úkolu 8 sesuv zavaluje skrýš")
	q.state = {}

	# 1. Ztracený krumpáč
	main.load_map("res://scenes/maps/prison.tscn", Vector2i(14, 10))
	await process_frame
	check(talk(pistik)[0].begins_with("Psst"), "Pištík před úkolem 1 nic nenabízí")
	check(q.status("q_package") == "new", "úkol 4 zamčený")
	check(talk(dorgan)[1].begins_with("Včera jsem v dolech"), "Dorgan nabídne krumpáč")
	check(q.status("q_pickaxe") == "active" and hud.text.ends_with("Ztracený krumpáč (0/1)"), "úkol přijat, ukazatel 0/1")
	main.load_map("res://scenes/maps/mine.tscn", Vector2i(23, 26))
	await process_frame
	check(pick("OldPickaxe") and inv.count("old_pickaxe") == 1 and q.is_complete("q_pickaxe"), "krumpáč nalezen, úkol splněn")
	check(main.hud.message.text == "Našel jsi: Starý krumpáč", "hláška o nálezu")
	main.load_map("res://scenes/maps/mine.tscn", Vector2i(23, 26))
	await process_frame
	check(main.map.get_node_or_null("OldPickaxe") == null, "nalezená věc už v dolech neleží")
	main.load_map("res://scenes/maps/prison.tscn", Vector2i(14, 10))
	await process_frame
	var lines := talk(dorgan)
	check(lines[-1] == "Odměna: zkušenosti +3, reputace u vězňů +2" and q.status("q_pickaxe") == "done", "odevzdání krumpáče: " + lines[-1])
	check(inv.count("old_pickaxe") == 0 and rep.inmates == 2, "krumpáč odevzdán, vězni +2")
	for id in ["q_trace", "q_supports", "q_pests"]:
		q.state[id] = {"status": "done", "progress": 1}
	check(talk(dorgan)[0].begins_with("Rudu poznáš"), "pak Dorgan radí")

	# 2. Rozepře: volba v dialogu
	root.get_node("Day").norm_done = true  # Jirka je večer u studny (ráno v jídelně)
	root.get_node("Day").changed.emit()
	check(talk(hrubos)[0].begins_with("Na co čumíš"), "Hruboš bez úkolu mluví obyčejně")
	talk(jirka)
	check(q.status("q_dispute") == "active", "Jirka zadá rozepři")
	check(talk(jirka)[0].begins_with("Hruboš stojí"), "Jirka připomíná cíl")
	check(talk(hrubos)[0].begins_with("Jirkova ruda?") and q.is_complete("q_dispute"), "rozhovor s Hrubošem splní cíl")
	check(talk(hrubos)[0].begins_with("Na co čumíš"), "podruhé už mluví obyčejně")
	talk(jirka)
	check(main.dialog.choice_box.get_child_count() == 5 and main.dialog.choice_box.get_child(0).text == "Nahlásit to strážím" and main.dialog.choice_box.get_child(3).text.begins_with("Vycítit, kdo lže [Moudrost 12:"), "Jirka nabídne 5 voleb, Moudrost se šancí")
	var xp: int = hero.xp
	main.dialog.choose(1)  # krýt Hruboše
	await process_frame
	check(main.dialog.visible and main.dialog.text_label.text.begins_with("Řekneš Jirkovi"), "po volbě výsledek v dialogu")
	check(q.status("q_dispute") == "done" and rep.inmates == 4 and rep.staff == -1 and hero.xp == xp + 4, "krytí: vězni +2, stráže −1, 4 zkušenosti")
	while main.dialog.visible:
		main.dialog.advance()
	check(main.level_up.visible and hero.pending_points() > 0, "po dialogu nová úroveň z odměny nabídne body")
	main.level_up.hide()
	main.player.busy = false
	check(q.choose("q_dispute", 0).is_empty() and rep.staff == -1, "volba podruhé nic neudělá")

	# Usmíření: test Charismy (d20 + Charisma 0 >= 12)
	var oks := 0
	var fails := 0
	for i in 200:
		q.state = {"q_dispute": {"status": "active", "progress": 1}}
		rep.reset()
		q.choose("q_dispute", 2)
		if rep.inmates == 3:
			oks += 1
		elif rep.inmates == -1:
			fails += 1
	check(oks + fails == 200, "neúspěch: vězni −1")
	check(oks > 70 and oks < 130, "usmíření se povede asi v 9 z 20 případů (%d/200)" % oks)
	q.state = {"q_dispute": {"status": "active", "progress": 1}}
	rep.reset()
	check(q.choose("q_dispute", 0)[0] == "Q2_REPORT" and rep.staff == 2 and rep.inmates == -3, "nahlášení: stráže +2, vězni −3")

	# 3. Nemocný spoluvězeň: potřebuje bylinku, Čistou vodu a 3 many
	fresh()
	main.load_map("res://scenes/maps/ubikace.tscn", Vector2i(10, 1))
	await process_frame
	talk(hanus)
	check(q.status("q_sick") == "active", "Hanuš zadá úkol")
	main.load_map("res://scenes/maps/mine2.tscn", Vector2i(51, 30))
	await process_frame
	check(pick("Herb") and inv.count("herb") == 1, "bylinka nalezena")
	main.load_map("res://scenes/maps/ubikace.tscn", Vector2i(10, 1))
	await process_frame
	check(talk(hanus)[0].begins_with("Bylinka sama nestačí") and q.status("q_sick") == "active", "bez Čisté vody nejde odevzdat")
	hero.add_xp(15)  # úroveň 3
	hero.unlock("cure")
	hero.c.mana = 2
	check(talk(hanus)[0].begins_with("Bylinka sama nestačí"), "ani bez 3 many")
	hero.c.mana = hero.c.max_mana
	var mana: int = hero.c.mana
	lines = talk(hanus)
	check(q.status("q_sick") == "done" and hero.c.mana == mana - 3 and inv.count("herb") == 0, "vyléčeno: −3 many, bylinka spotřebována")
	check(inv.count("potion_healing") == 1 and rep.inmates == 2 and lines[-1] == "Odměna: zkušenosti +6, Léčivý lektvar ×1, reputace u vězňů +2", "odměna: " + lines[-1])

	# 4. Balík pro pašeráka a černý trh
	fresh()
	q.state = {"q_pickaxe": {"status": "done", "progress": 1}}
	main.load_map("res://scenes/maps/prison.tscn", Vector2i(14, 10))
	await process_frame
	check(talk(pistik)[0].begins_with("Dorgan říkal"), "po úkolu 1 Pištík nabídne balík")
	main.load_map("res://scenes/maps/mine.tscn", Vector2i(23, 26))
	await process_frame
	check(pick("Package") and q.is_complete("q_package"), "balík nalezen")
	main.load_map("res://scenes/maps/prison.tscn", Vector2i(14, 10))
	await process_frame
	check(talk(pistik)[0].begins_with("Máš ho?") and main.dialog.choice_box.get_child_count() == 3, "Pištík nabídne předání, nepozorovaně nebo strážím")
	main.dialog.choose(0)
	await process_frame
	while main.dialog.visible:
		main.dialog.advance()
	check(q.status("q_package") == "done" and inv.gold == 30 and inv.count("package") == 0, "balík předán, 30 zlaťáků")
	var caught := 0
	for i in 400:
		q.state = {"q_package": {"status": "active", "progress": 1}}
		rep.reset()
		inv.add("package")
		q.talk("q_package")
		q.choose("q_package", 0)
		if rep.staff == -5:
			caught += 1
	check(caught > 70 and caught < 130, "při předání si stráž všimne asi ve čtvrtině případů (%d/400)" % caught)

	# Černý trh
	fresh()
	q.state = {"q_package": {"status": "done", "progress": 1}}
	var day = root.get_node("Day")
	day.reset()
	inv.add("ore", 4)  # norma 2 zůstává
	main.load_map("res://scenes/maps/kout_goblina.tscn", Vector2i(1, 3))  # po úkolu 4 je Pištík v koutě
	pistik = Vector2i(5, 2)
	main._on_player_interact(pistik)
	check(main.shop_ui.visible and main.shop_ui.black, "Pištík otevře černý trh")
	var texts: Array = UiList.buttons(main.shop_ui.list).map(func(b): return b.text)
	check(texts.size() == 2 and texts[0].contains("Ruda") and texts[0].contains("2 zl/ks"), "jen výkup rudy mimo normu za 2: " + str(texts))
	main.shop_ui.sell("ore", 2)
	check(inv.gold == 4 and inv.count("ore") == 2, "prodáno 2 rudy za 4 zlaťáky, norma zůstala")
	main.shop_ui.hide()
	main.shop_ui.closed.emit()
	await process_frame
	rep.inmates = 30
	var seen := 0
	for i in 300:
		rep.staff = 0
		main.player.busy = false
		main._on_player_interact(pistik)
		main.shop_ui.hide()
		main.shop_ui.closed.emit()
		if rep.staff == -5:
			seen += 1
	await process_frame
	check(seen > 12 and seen < 50, "při návštěvě černého trhu si stráž všimne asi v 10 %% (%d/300)" % seen)
	check(main.hud.message.visible, "hláška o odhalení")
	main.player.busy = false
	check(main.shop_ui.black == true, "obchodník po černém trhu")
	main.load_map("res://scenes/maps/prison.tscn", Vector2i(31, 6))
	main._on_player_interact(Vector2i(32, 6))
	check(not main.shop_ui.black and main.shop_ui.list.get_child_count() > 3, "u obchodníka zase běžný obchod")
	main.shop_ui.hide()
	main.shop_ui.closed.emit()

	# Texty: každý klíč úkolů má překlad
	var missing := PackedStringArray()
	for id in q.QUESTS:
		var d: Dictionary = q.QUESTS[id]
		var keys: Array = [d.title]
		for k in ["offer", "progress", "turn_in", "done", "blocked", "locked", "choices"]:
			var v = d.get(k, [])
			for arr in (v.values() if v is Dictionary else [v]):
				keys.append_array(arr)
		for a in d.get("alts", []):
			keys.append(a.key)
			var ok: Dictionary = a.get("success", a)
			keys.append_array(ok.lines + a.get("fail", {}).get("lines", []))
			keys.append_array(ok.get("set", {}).get("turn_in", []))
		for o in d.get("outcomes", []):
			keys.append_array(o.lines if o.has("lines") else o.success.lines + o.fail.lines)
		if d.has("risk"):
			keys.append(d.risk.line)
		for k in keys:
			if tr(k) == k:
				missing.append(k)
	check(missing.is_empty(), "všechny texty úkolů přeložené " + str(missing))
	# Zadavatel úkolu je u postavy ve scéně i v GIVERS deníku (pravidlo kapitoly 2 „jeden úkol od postavy“ stojí na GIVERS)
	var givers: Dictionary = load("res://scripts/quest_log.gd").GIVERS  # load: preload by skript přeložil dřív než autoloady
	var bad := []
	for f in DirAccess.get_files_at("res://scenes/maps"):
		if f.ends_with(".tscn"):
			var s: Node = load("res://scenes/maps/" + f).instantiate()
			for n in s.find_children("*", "", true, false):
				if "quests" in n and n.quests is Array:
					bad.append_array(Array(n.quests).filter(func(id): return givers.get(id, "") != n.speaker))
			s.free()
	check(bad.is_empty(), "zadavatelé úkolů ve scénách sedí s GIVERS: " + str(bad))
	quit(1 if failed else 0)
