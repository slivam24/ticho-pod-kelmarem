extends Node2D
## Šipka k cíli sledovaného úkolu (rozhodl uživatel 6. 12. 2026: jen u jednoho úkolu, který si hráč vybere v záložce Úkoly).
## Cíl na této mapě: poskakující šipka nad ním, a když je mimo obrazovku, šipka na okraji, která k němu ukazuje.
## Cíl na jiné mapě: šipka k přechodu, kterým se k němu dojde nejkratší cestou (počet přechodů).
## Mapy se při prvním použití projdou (bez přidání do stromu) a zapamatují se jejich přechody a cíle.

## Cíl úkolu podle jeho události, když ho nejde najít podle quest_id (věc, boss, šamanské místo).
const EVENT_TARGETS := {"story_told": "meditate", "craft_cap": "npc:NPC_LUBOR", "craft_brick": "npc:NPC_LUBOR",
	"craft_gloves": "npc:NPC_LUBOR", "craft_ring": "npc:NPC_LUBOR", "repair_cap": "npc:NPC_LUBOR", "big_tails": "tails"}
const COLOR := Color(1, 0.85, 0.2)

var main: Node
var _maps := {}  ## cesta mapy -> {"edges": {cílová mapa: [buňky]}, "targets": {klíč: [buňky]}}
var _target := Vector2i(-1, -1)  ## buňka cíle na aktuální mapě, (-1, -1) = nic
var _since := 1.0


func _init(main_: Node) -> void:
	main = main_
	z_index = 50


func _process(delta: float) -> void:
	_since += delta
	if _since >= 0.5:  # cíl se přepočítá dvakrát za vteřinu (úkoly, mapa a přítomnost postav se mění různě)
		_since = 0.0
		_target = find_target()
	queue_redraw()


## Buňka na aktuální mapě, kam má šipka ukazovat (cíl nebo přechod k němu), nebo (-1, -1).
func find_target() -> Vector2i:
	if main.map == null:
		return Vector2i(-1, -1)
	if main.craft_next != "" and Sound.craft_arrow:  # po kroku výroby: pracoviště, kde řetězec pokračuje
		return _route(["station:" + main.craft_next])
	var id: String = Quests.tracked
	if id in Quests.waiting():  # postava, která hrdinu shání (kapitola 2); Valek se volá na podložce
		var giver: String = main.quest_log.GIVERS[id]
		return _route(["meditate" if giver == "NPC_VALEK" else "npc:" + giver])
	if id == "" or Quests.status(id) != "active":
		return Vector2i(-1, -1)
	return _route(target_keys(id))


## Klíče podle pořadí (zadavatel až nakonec): nejdřív živé uzly na této mapě, pak nejkratší cesta přes přechody.
func _route(keys: Array) -> Vector2i:
	var here: String = main.map.scene_file_path
	for k in keys:
		var local := _live_targets([k])
		if not local.is_empty():
			return _nearest(local)
		var prev := {here: ""}
		var todo := [here]
		while not todo.is_empty():
			var m: String = todo.pop_front()
			if m != here and _index(m).targets.has(k):
				var step := m
				while prev[step] != here:
					step = prev[step]
				return _nearest(_index(here).edges[step])
			for nxt in _index(m).edges:
				if not prev.has(nxt):
					prev[nxt] = m
					todo.append(nxt)
	return Vector2i(-1, -1)


## Klíče cílů úkolu: splněný = zadavatel, jinak věc / boss / šamanské místo, místo podle události, nakonec zadavatel.
func target_keys(id: String) -> Array:
	var giver: String = main.quest_log.GIVERS.get(id, "")
	if Quests.is_complete(id):
		return ["npc:" + giver]
	var ev: String = Quests.QUESTS[id].get("event", "")
	var keys := ["quest:" + id, "event:" + ev]
	if EVENT_TARGETS.has(ev):
		keys.append(EVENT_TARGETS[ev])
	for who in main.Stories.unasked(id):  # vyptávání: kdo ještě nepromluvil
		keys.append("npc:" + who)
	if giver:
		keys.append("npc:" + giver)  # poslední možnost: zadavatel ví víc
	return keys


func _live_targets(keys: Array) -> Array:
	var out := []
	for k in keys:  # podle pořadí klíčů: první, který na mapě je, vyhrává
		for n in main.map.get_children():
			if not n.is_inside_tree() or n.is_queued_for_deletion() or (n is CanvasItem and not n.visible):
				continue
			if k in _keys_of(n):
				out.append(Vector2i(n.position / 16))
		if not out.is_empty():
			return out
	return out


## Klíče, pod kterými uzel slouží jako cíl úkolu.
func _keys_of(n: Node) -> Array:
	var out := []
	if n is Pickup or n is Enemy:
		if n.quest_id:
			out.append("quest:" + n.quest_id)
	elif n is ShamanSpot:
		for q in n.quests:
			out.append("quest:" + q)
	elif n is Npc:
		out.append("npc:" + n.speaker)
		if n.report_event:
			out.append("event:" + n.report_event)
		if n.takes_tails:
			out.append("tails")
	elif n is Spot and n.action == "meditate":
		out.append("meditate")
	elif n is Spot and n.action == "station":
		out.append("station:" + n.station)
	return out


## Přechody a cíle mapy (zjistí se jednou, mapa se jen vytvoří a hned zahodí).
func _index(path: String) -> Dictionary:
	if _maps.has(path):
		return _maps[path]
	var info := {"edges": {}, "targets": {}}
	_maps[path] = info
	var scene: Node = load(path).instantiate()
	for n in scene.get_children():
		var c := Vector2i(n.position / 16) if n is Node2D else Vector2i.ZERO
		var to := ""
		if n is Warp:
			to = n.target_map
		elif n is Npc and n.door_map:
			to = n.door_map
		if to:
			if not info.edges.has(to):
				info.edges[to] = []
			info.edges[to].append(c)
		for k in _keys_of(n):
			if not info.targets.has(k):
				info.targets[k] = []
			info.targets[k].append(c)
	scene.free()
	return info


func _nearest(cells: Array) -> Vector2i:
	var p: Vector2i = main.player.cell
	var best: Vector2i = cells[0]
	for c in cells:
		if (c - p).length_squared() < (best - p).length_squared():
			best = c
	return best


func _draw() -> void:
	if _target.x < 0 or main.player.blocked():
		return
	var world := Vector2(_target * 16) + Vector2(8, 0)
	var xf := get_viewport().get_canvas_transform()
	var view := Rect2((main.touch.shift - xf.origin) / xf.get_scale(), Vector2(320, 180) / xf.get_scale()).grow(-10)  # jen plocha hry, ne pruhy dotykového ovládání
	var bob := roundf(sin(Time.get_ticks_msec() / 180.0) * 2.0)
	if view.has_point(world):
		_arrow(world + Vector2(0, -6 + bob), Vector2.DOWN)  # nad cílem
		return
	# mimo obrazovku: šipka na okraji směrem k cíli
	var center := view.get_center()
	var dir := (world - center).normalized()
	var edge := Vector2(clampf(world.x, view.position.x, view.end.x), clampf(world.y, view.position.y, view.end.y))
	_arrow(edge - dir * bob, dir)


func _arrow(tip: Vector2, dir: Vector2) -> void:
	var side := Vector2(-dir.y, dir.x) * 4
	var pts := PackedVector2Array([tip, tip - dir * 7 + side, tip - dir * 7 - side])
	draw_colored_polygon(pts, COLOR)
	draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[0]]), Color.BLACK, 1.0)
