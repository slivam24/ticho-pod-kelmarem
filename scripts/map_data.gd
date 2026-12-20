class_name MapData
## Mapy jako text (data/maps/*.txt, docs: mapa-tabora-a-dolu, Pravidla všech map).
## Soubor: hlavička (scene, tileset, root), "legend:" se znakem a druhem na řádek, volitelně "at:" s objekty na souřadnici
## a "map:" s mřížkou znaků. Řádky začínající "//" jsou komentáře.
##
## Druhy v legendě: "tile N" (dlaždice N), "vein" (ložisko), "enemy" (strážní bod skupiny), "node Jméno" (pojmenovaný
## uzel scény, přesune se na dlaždici; víc dlaždic = kopie Jméno2, Jméno3...), "marker Jméno" (Marker2D, např. kde stojí postava),
## "station jméno [š,v]" (pracoviště v dílně, generuje se Spot přes š × v dlaždic od buňky doprava a dolů).
## "warp scéna x,y [level=N] [quest=úkol] [open=úkol] [evening]" (přechod na jinou mapu, generuje se).
## Pod každým objektem je dlaždice podlahy (znak "."), pokud legenda neurčí "on N" (číslo dlaždice) nebo "on X" (znak legendy).
##
## Vzhled (dlaždice s custom data "name", tools/build_tiles.gd): "tile N look=jméno" kreslí dlaždici podle jména, občas
## variantu; když tileset má "jméno_face" a pod buňkou není stejná dlaždice, kreslí čelo (zeď, skála).
## "building S" je budova (pevná) se střechou stylu S: obdélník stejných znaků, dveře jsou buňky uvnitř obdélníku,
## které k budově nepatří (průčelí je na jejich straně). "deco jméno [mix]" je předmět na vrstvě Deco nad podlahou
## (pevnost podle dlaždice): díly "jméno.x.y" podle polohy v bloku znaků, natažené "jméno.l/m/r", koleje "rail".
## Deco jde i do "at:" (na budovu, zeď). Bez look se kreslí staré dlaždice (N, 0).
## Generátor scén: tools/build_maps.gd, stavba bez ukládání: build() (testy).

const TILE := 16
const VEIN_SCENE := "res://scenes/vein.tscn"
const ENEMY_SCENE := "res://scenes/enemy.tscn"
const WARP_SCRIPT := "res://scripts/warp.gd"
const SPOT_SCENE := "res://scenes/spot.tscn"
const DETAIL := 12  ## výchozí procento dlaždic s variantou (drobnost na podlaze, jiné čelo zdi); "detail=N" v legendě


## Rozebere text mapy. Vrátí {scene, tileset, root, legend: {znak: {kind, arg, tile}}, at: [{cell, kind, arg}], rows, size, errors}.
static func parse(text: String) -> Dictionary:
	var d := {"scene": "", "tileset": "", "root": "", "legend": {}, "at": [], "rows": PackedStringArray(), "size": Vector2i.ZERO, "errors": PackedStringArray()}
	var section := ""
	for line in text.split("\n"):
		line = line.rstrip("\r")
		if section != "map" and (line.strip_edges() == "" or line.begins_with("//")):
			continue
		if line in ["legend:", "at:", "map:"]:
			section = line.trim_suffix(":")
			continue
		match section:
			"":
				var kv := line.split(":", true, 1)
				if kv.size() == 2 and kv[0] in ["scene", "tileset", "root"]:
					d[kv[0]] = kv[1].strip_edges()
				else:
					d.errors.append("neznámý řádek hlavičky: " + line)
			"legend":
				var ch := line.substr(0, 1)
				var entry := _entry(line.substr(1).strip_edges().split(" ", false))
				if entry.is_empty():
					d.errors.append("vadná legenda: " + line)
				else:
					d.legend[ch] = entry
			"at":
				var parts := line.split(" ", false)
				var xy := parts[0].split(",") if parts.size() > 1 else PackedStringArray()
				var entry := _entry(parts.slice(1)) if xy.size() == 2 else {}
				if entry.is_empty():
					d.errors.append("vadné at: " + line)
				else:
					entry.cell = Vector2i(int(xy[0]), int(xy[1]))
					d.at.append(entry)
			"map":
				if line != "":
					d.rows.append(line)
	if d.rows.is_empty():
		d.errors.append("chybí mapa")
		return d
	d.size = Vector2i(d.rows[0].length(), d.rows.size())
	for y in d.rows.size():
		if d.rows[y].length() != d.size.x:
			d.errors.append("řádek %d má délku %d místo %d" % [y, d.rows[y].length(), d.size.x])
		for ch in d.rows[y]:
			if not d.legend.has(ch):
				d.errors.append("znak '%s' na řádku %d chybí v legendě" % [ch, y])
	if not d.legend.has(".") or d.legend["."].kind != "tile":
		d.errors.append("legenda musí určit podlahu '.' jako tile")
	for ch in d.legend:
		if d.legend[ch].has("on_char") and not d.legend.has(d.legend[ch].on_char):
			d.errors.append("'%s' stojí na neznámém znaku '%s'" % [ch, d.legend[ch].on_char])
	for e in d.at:
		if e.cell.x < 0 or e.cell.y < 0 or e.cell.x >= d.size.x or e.cell.y >= d.size.y:
			d.errors.append("at mimo mapu: %s" % e.cell)
	return d


static func _entry(p: PackedStringArray) -> Dictionary:
	if p.is_empty():
		return {}
	var e := {"kind": p[0], "arg": "", "tile": -1}
	match p[0]:
		"tile":
			if p.size() < 2 or not p[1].is_valid_int():
				return {}
			e.tile = int(p[1])
			for kv in p.slice(2):
				if kv.begins_with("look="):
					e.look = kv.substr(5)
				elif kv.begins_with("detail=") and kv.substr(7).is_valid_int():
					e.detail = int(kv.substr(7))
				else:
					return {}
		"building":
			if p.size() != 2 or not p[1].is_valid_int():
				return {}
			e.style = int(p[1])
		"deco":
			if p.size() < 2:
				return {}
			e.arg = p[1]
			e.mix = "mix" in p
		"vein", "enemy":
			pass
		"warp":  # warp scéna x,y [level=N] [quest=úkol]
			if p.size() < 3 or p[2].split(",").size() != 2:
				return {}
			e.arg = p[1]
			e.target = Vector2i(int(p[2].split(",")[0]), int(p[2].split(",")[1]))
			for kv in p.slice(3):
				if kv.begins_with("level="):
					e.level = int(kv.substr(6))
				elif kv.begins_with("quest="):
					e.quest = kv.substr(6)
				elif kv.begins_with("open="):
					e.open = kv.substr(5)
				elif kv == "evening":
					e.evening = true
		"node", "marker":
			if p.size() < 2:
				return {}
			e.arg = p[1]
		"station":  # station jméno [šířka,výška]: pracoviště v dílně (Spot), Enter kdekoli na jeho dlaždicích
			if p.size() < 2:
				return {}
			e.arg = p[1]
			e.span = Vector2i(int(p[2].split(",")[0]), int(p[2].split(",")[1])) if p.size() > 2 and p[2].split(",").size() == 2 else Vector2i.ONE
		_:
			return {}
	var on := Array(p).find("on")
	if on > 0 and on + 1 < p.size():
		if p[on + 1].is_valid_int():
			e.tile = int(p[on + 1])
		else:
			e.on_char = p[on + 1]
	return e


static func load_file(path: String) -> Dictionary:
	return parse(FileAccess.get_file_as_string(path))


## Buňky, kde je daný znak (robot a testy si tak mapu přečtou bez scény).
static func cells(d: Dictionary, ch: String) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in d.rows.size():
		for x in d.rows[y].length():
			if d.rows[y][x] == ch:
				out.append(Vector2i(x, y))
	return out


## Postaví mapu do kořene scény: dlaždice do "Ground", objekty podle legendy a "at".
## Dřív vygenerované uzly (meta "generated") smaže, pojmenované uzly jen přesune. Nové uzly dostanou owner = root.
static func build(d: Dictionary, root: Node2D) -> void:
	var ground: TileMapLayer = root.get_node_or_null("Ground")
	if ground == null:
		ground = TileMapLayer.new()
		ground.name = "Ground"
		root.add_child(ground)
		root.move_child(ground, 0)
		ground.owner = root
	if d.tileset != "":
		ground.tile_set = load(d.tileset)
	ground.clear()
	var deco: TileMapLayer = root.get_node_or_null("Deco")
	if deco == null:
		deco = TileMapLayer.new()
		deco.name = "Deco"
		root.add_child(deco)
		root.move_child(deco, 1)
		deco.owner = root
	deco.tile_set = ground.tile_set
	deco.clear()
	for child in root.get_children():
		if child.has_meta("generated"):
			root.remove_child(child)
			child.free()
	var names := tile_names(ground.tile_set)
	var counts := {}
	var objects := []  # [cell, entry]
	for y in d.rows.size():
		for x in d.rows[y].length():
			var e: Dictionary = d.legend[d.rows[y][x]]
			var cell := Vector2i(x, y)
			var g := _ground(d, cell)
			if g.kind == "building":
				pass  # _buildings
			elif g.has("look") and names.has(g.look):
				var below := _ground(d, cell + Vector2i.DOWN) if y + 1 < d.size.y else g
				var nm: String = g.look + "_face" if names.has(g.look + "_face") and below.get("tile", -1) != g.tile else g.look
				var at := _pick(names[nm], cell, false, g.get("detail", DETAIL) if nm == g.look else DETAIL)
				var edge := _edge(d, cell, g.look, names) if nm == g.look else ""
				ground.set_cell(cell, 0, _pick(names[edge], cell, true) if edge != "" else at)
			else:
				ground.set_cell(cell, 0, Vector2i(g.tile, 0))
			if e.kind == "deco":
				_deco(d, deco, names, cell, e)
			elif not e.kind in ["tile", "building"]:
				objects.append([cell, e])
	_buildings(d, ground, names)
	for e in d.at:
		if e.kind == "deco":
			_deco(d, deco, names, e.cell, e)
		else:
			objects.append([e.cell, e])
	for o in objects:
		_place(root, o[0], o[1], counts)
		# v dolech je přechod vidět: schody na buňce přechodu, když tam ozdoba není (uživatel 10. 12. 2026)
		if o[1].kind == "warp" and d.root.ends_with("mine_area.gd") and names.has("stairs") and deco.get_cell_source_id(o[0]) == -1:
			deco.set_cell(o[0], 0, names.stairs[0])


static var _names_cache := {}

## Jména dlaždic tilesetu: jméno -> [souřadnice v atlasu] (první je hlavní, další varianty).
static func tile_names(ts: TileSet) -> Dictionary:
	if ts == null:
		return {}
	if _names_cache.has(ts):
		return _names_cache[ts]
	var out := {}
	if ts.get_custom_data_layer_by_name("name") >= 0 and ts.get_source_count() > 0:
		var src: TileSetAtlasSource = ts.get_source(ts.get_source_id(0))
		for i in src.get_tiles_count():
			var c := src.get_tile_id(i)
			var nm: String = src.get_tile_data(c, 0).get_custom_data("name")
			if not out.has(nm):
				out[nm] = []
			out[nm].append(c)
	for nm in out:  # pořadí přidání (řádky atlasu), ať díly jednoho předmětu mají varianty ve stejném pořadí
		out[nm].sort_custom(func(p: Vector2i, q: Vector2i): return p.y < q.y or (p.y == q.y and p.x < q.x))
	_names_cache[ts] = out
	return out


## Záznam legendy, který určuje podlahu buňky (znak sám, "on X", "on N", jinak ".").
static func _ground(d: Dictionary, cell: Vector2i) -> Dictionary:
	var e: Dictionary = d.legend[d.rows[cell.y][cell.x]]
	if e.kind in ["tile", "building"]:
		return e
	if e.has("on_char"):
		return d.legend[e.on_char]
	if e.tile >= 0:
		return {"kind": "tile", "tile": e.tile}
	return d.legend["."]


## Deterministická volba varianty podle buňky: hlavní dlaždice, varianta na "pct" procentech buněk.
static func _pick(list: Array, cell: Vector2i, mix := false, pct := DETAIL) -> Vector2i:
	var h := absi((cell.x * 73856093) ^ (cell.y * 19349663))
	if mix:
		return list[h % list.size()]
	if list.size() > 1 and h % 100 < pct:
		return list[1 + (h / 100) % (list.size() - 1)]
	return list[0]


## Okraj podlahy u jiné podlahy (dlaždice "look~soused.<maska>" nebo vnitřní roh ".c<roh>" z build_tiles), jinak "".
static func _edge(d: Dictionary, cell: Vector2i, look: String, names: Dictionary) -> String:
	var under := ""
	var mask := 0
	for i in 4:
		var nb := _look(d, cell + [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT][i])
		if nb == "" or nb == look:
			continue
		if under == "" and names.has("%s~%s.%d" % [look, nb, 1 << i]):
			under = nb
		if nb == under:
			mask |= 1 << i
	if mask:
		return "%s~%s.%d" % [look, under, mask]
	for i in 4:
		var nb := _look(d, cell + [Vector2i(1, -1), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(-1, -1)][i])
		if nb != "" and nb != look and names.has("%s~%s.c%d" % [look, nb, i]):
			return "%s~%s.c%d" % [look, nb, i]
	return ""


static func _look(d: Dictionary, c: Vector2i) -> String:
	if c.x < 0 or c.y < 0 or c.y >= d.size.y or c.x >= d.size.x:
		return ""
	return _ground(d, c).get("look", "")


static func _same(d: Dictionary, cell: Vector2i, ch: String) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.y < d.size.y and cell.x < d.size.x and d.rows[cell.y][cell.x] == ch


static func _deco(d: Dictionary, deco: TileMapLayer, names: Dictionary, cell: Vector2i, e: Dictionary) -> void:
	var nm: String = e.arg
	var ch: String = d.rows[cell.y][cell.x]
	var cell_pick := cell
	var mix: bool = e.get("mix", false)
	var is_rail := func(c: Vector2i) -> bool:
		if c.x < 0 or c.y < 0 or c.y >= d.size.y or c.x >= d.size.x:
			return false
		var o: Dictionary = d.legend[d.rows[c.y][c.x]]
		return o.kind == "deco" and (o.arg == "rail" or o.arg.begins_with("minecart"))
	if nm == "rail":
		var mask := 0
		for i in 4:
			if is_rail.call(cell + [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT][i]):
				mask |= 1 << i
		nm = "rail.%d" % mask
	elif names.has(nm + ".l"):
		var l := _same(d, cell + Vector2i.LEFT, ch)
		var r := _same(d, cell + Vector2i.RIGHT, ch)
		nm += ".m" if l and r and names.has(nm + ".m") else (".r" if l else ".l")
	elif names.has(nm + ".0.0"):
		var w := 1
		while names.has("%s.%d.0" % [nm, w]):
			w += 1
		var h := 1
		while names.has("%s.0.%d" % [nm, h]):
			h += 1
		var dy := 0
		while _same(d, cell + Vector2i(0, -dy - 1), ch):
			dy += 1
		var top := cell - Vector2i(0, dy % h)
		var dx := 0
		while _same(d, top + Vector2i(-dx - 1, 0), ch):
			dx += 1
		# s dílem "jméno.fill" (stromy) jsou liché řady posunuté o buňku a kam se celý předmět nevejde, přijde výplň (keř)
		var stagger := names.has(nm + ".fill")
		if stagger and (dy / h) % 2 == 1:
			dx -= 1
		var origin := top - Vector2i(posmod(dx, w), 0)
		var whole := dx >= 0
		for ix in w:
			for iy in h:
				whole = whole and _same(d, origin + Vector2i(ix, iy), ch)
		if stagger and not whole:
			nm += ".fill"
		else:
			nm = "%s.%d.%d" % [nm, posmod(dx, w), dy % h]
			cell_pick = origin  # varianta (druh stromu) stejná pro všechny díly jednoho předmětu
			mix = true
	if names.has(nm):
		deco.set_cell(cell, 0, _pick(names[nm], cell_pick, mix))
	else:
		push_warning("MapData: tileset nemá dlaždici " + nm)


## Budovy: střecha, stěna s okny a dveře na straně, kde jsou dveře (buňky uvnitř obdélníku mimo budovu).
static func _buildings(d: Dictionary, ground: TileMapLayer, names: Dictionary) -> void:
	var seen := {}
	for y in d.size.y:
		for x in d.size.x:
			var ch: String = d.rows[y][x]
			var e: Dictionary = d.legend[ch]
			if e.kind != "building" or seen.has(Vector2i(x, y)):
				continue
			var region := {Vector2i(x, y): true}
			var todo: Array[Vector2i] = [Vector2i(x, y)]
			var box := Rect2i(x, y, 1, 1)
			while not todo.is_empty():
				var c: Vector2i = todo.pop_back()
				box = box.expand(c).expand(c + Vector2i.ONE)
				for dir in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
					if _same(d, c + dir, ch) and not region.has(c + dir):
						region[c + dir] = true
						todo.append(c + dir)
			seen.merge(region)
			var doors := []
			for by in range(box.position.y, box.end.y):
				for bx in range(box.position.x, box.end.x):
					if not region.has(Vector2i(bx, by)):
						doors.append(Vector2i(bx, by))
			var top := box.position.y
			var bottom := box.end.y - 1
			var front_top := doors.any(func(c): return c.y == top)
			var walls := 2 if box.size.y >= 5 else 1
			var p := "b%d." % e.style
			for by in range(top, bottom + 1):
				for bx in range(box.position.x, box.end.x):
					var c := Vector2i(bx, by)
					var col := "l" if bx == box.position.x else ("r" if bx == box.end.x - 1 else "")
					var nm: String
					var wall_row := by < top + walls if front_top else by > bottom - walls
					if c in doors:
						nm = p + "door"
					elif wall_row:
						var front_row := by == (top if front_top else bottom)
						var win := (bx - box.position.x) % 3 == 1 and col == "" and (walls == 2 and not front_row or walls == 1 and not doors.any(func(o): return absi(o.x - bx) <= 1))
						nm = p + ("w_" + col if col != "" else ("w_win" if win else "w_c"))
					else:
						var r0 := top + walls if front_top else top
						var r1 := bottom if front_top else bottom - walls
						var row := "t" if by == r0 else ("b" if by == r1 else "")
						nm = p + "r_" + (row + col if row + col != "" else "c")
					if names.has(nm):
						ground.set_cell(c, 0, names[nm][0])
					else:
						ground.set_cell(c, 0, Vector2i(2, 0))


static func _place(root: Node2D, cell: Vector2i, e: Dictionary, counts: Dictionary) -> void:
	var node: Node2D
	var base: String = {"vein": "Vein", "enemy": "Rat", "warp": "Warp", "station": "Station"}.get(e.kind, e.arg)
	counts[base] = counts.get(base, 0) + 1
	var n: int = counts[base]
	var nm := base + (str(n) if e.kind in ["vein", "enemy", "station"] or n > 1 else "")
	match e.kind:
		"vein", "enemy":
			node = load(VEIN_SCENE if e.kind == "vein" else ENEMY_SCENE).instantiate()
		"node":
			var existing := root.get_node_or_null(NodePath(base))
			if n == 1 and existing:
				node = existing
			elif existing:
				node = existing.duplicate()
			else:
				node = Marker2D.new()  # uzel zatím ve scéně není: značka, kterou doplní ruční práce na scéně
		"marker":
			node = Marker2D.new()
		"warp":
			node = load(WARP_SCRIPT).new()
			node.target_map = e.arg
			node.target_cell = e.target
			node.min_mining_level = e.get("level", 1)
			node.needs_quest = e.get("quest", "")
			node.open_quest = e.get("open", "")
			node.evening_only = e.get("evening", false)
		"station":
			node = load(SPOT_SCENE).instantiate()
			node.action = "station"
			node.station = e.arg
			node.width = e.span.x
			node.height = e.span.y
	node.position = Vector2(cell * TILE)
	if node.get_parent() == null:
		node.name = nm
		if not (e.kind == "node" and n == 1):
			node.set_meta("generated", true)
		root.add_child(node)
		_own(node, root)


static func _own(node: Node, root: Node) -> void:
	node.owner = root
	if node.scene_file_path == "":
		for c in node.get_children():
			_own(c, root)
