## Rady postav: co hra jinak vysvětluje jen v nápovědě, řekne jednou postava, která je na mapě (Day.tips = už řečené).
## Volá se po kroku hráče (main._on_player_moved). Také nabídne výměnu, když se nová schopnost nevejde do boje.

## [id, mluvčí ("" u místa = řekne si to hrdina), kapitola, od dne, mapa ("" = kde mluvčí stojí), texty]
const TIPS := [
	["keys", "NPC_JIRKA", 1, 2, "", ["TIP_KEYS_1", "TIP_KEYS_2"]],
	["food", "NPC_JIRKA", 1, 3, "", ["TIP_FOOD"]],
	["home", "HERO_NAME", 2, 0, "hajovna", ["TIP_HOME_1", "TIP_HOME_2"]],
	["market", "NPC_ELISKA", 2, 0, "", ["TIP_MARKET"]],
	["craft", "NPC_SMITH", 2, 0, "", ["TIP_CRAFT_1", "TIP_CRAFT_2"]],
	["forest", "NPC_STONEMASON", 2, 0, "", ["TIP_FOREST_1", "TIP_FOREST_2"]],
]


static func step(main: Node) -> void:
	if Day.intro < Day.INTRO_DONE or main.player.blocked():  # intro 0 = testy a hra bez úvodu
		return
	var id: String = Hero.unplaced()
	if id != "":
		await offer_ability(main, id)
		return
	for t in TIPS:
		if t[0] in Day.tips or t[2] != Village.chapter or Day.day < t[3]:
			continue
		var npc: Npc = null
		for n in main.map.get_children():
			if n is Npc and n.speaker == t[1] and n.visible:
				npc = n
		if npc == null if t[4] == "" else main.map.scene_file_path.get_file().get_basename() != t[4]:
			continue
		Day.tips.append(t[0])
		main.player.busy = true  # uvolní _after_dialog
		main.dialog.portrait = npc.faceset if npc else null
		main.dialog.portrait_speaker = t[1]
		main.dialog.start(t[1], PackedStringArray(t[5]))
		return


## Nová schopnost se do boje nevešla: hráč vybere, kterou za ni vymění. První volba nic nemění, ať ji nezkazí odklepnutí.
static func offer_ability(main: Node, id: String) -> void:
	Hero.offered.append(id)
	var names: Array = Hero.c.abilities.map(func(a): return main.tr(CombatData.ABILITIES[a].name))
	var labels := PackedStringArray(["SWAP_KEEP"])
	for n in names:
		labels.append(main.tr("SWAP_FOR") % n)
	var title: String = main.tr(CombatData.ABILITIES[id].name)
	main.player.busy = true
	main.dialog.portrait = null
	main.dialog.start("", PackedStringArray([main.tr("SWAP_ASK") % [title, Hero.loadout_size()], main.tr("SWAP_WHICH") % title]), labels)
	var i: int = await main.dialog.chosen
	if i > 0:
		Hero.offered.append(Hero.c.abilities[i - 1])
		Hero.c.abilities[i - 1] = id
		main.hud.show_message(main.tr("SWAP_DONE") % title)
	main.player.busy = false  # volba bez dalšího dialogu hráče sama neuvolní
