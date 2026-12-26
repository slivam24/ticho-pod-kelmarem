extends Node
## Úkoly (autoload "Quests"): definice, stav a průběh. Stav je jeden slovník kvůli ukládání.
## Životní cyklus: new -> active (přijat u NPC) -> splněno (progress >= count) -> done (odevzdán u NPC).
## Úkoly kapitoly 1 rozhodnuté 4. 12. 2026 (docs: pribeh-kapitola-1, Úkoly).

signal changed
signal goal_done(id: String)  ## cíl úkolu právě splněný (zbývá odevzdat)

## Texty jsou klíče z translations/texts.csv. "event" je jméno události z report(), "count" kolikrát.
## Volitelné:
## - "requires_done": id úkolu, bez kterého zadavatel mluví jen řádky "locked" (bez nich své obyčejné řádky).
## - "unlock_rep": {mluvčí: {staff/inmates: práh}}, každý zadavatel nabídne úkol při svém prahu reputace.
## - Řádky (offer, progress, ...) můžou být slovník podle mluvčího (klíč jména NPC), když úkol zadává víc postav.
## - "consume": {předmět: počet}, odevzdá se při dokončení.
## - "needs": {"ability", "mana"}, bez nich zadavatel mluví řádky "blocked".
## - "choices": klíče voleb a "outcomes" stejně dlouhé ({lines, rep} nebo {check: {stat, dc}, success, fail}).
## - "risk": {chance, action, line}.
## - "reward": {xp, items, gold, rep: {staff/inmates: n}, gear: [kus rovnou na sebe]}.
## - "track": "main" (výchozí), "s" (Valek) nebo "v" (Lubor). Nejvýš 1 nový hlavní a 1 nový mistrovský (s nebo v) úkol za den, rozpracované nejvýš 2 hlavní, 1 s a 1 v.
## - "gate": spouštěč (docs: Spouštěče úkolů): {"day": nejdřívější den, "vday": nejdřívější den ve vesnici (den příchodu = 1), "level", "mining", "craft" (Výroba), "staff", "inmates" (reputace),
##   "after": [id splněných úkolů], "or_rep": {staff/inmates: práh} (stačí jeden), "gold_alt": {"cost": zlaťáky, "waive": [podmínky, které platba nahradí], "xp": méně zkušeností, "give": {předměty při přijetí}, "skip": [předměty, které se neodevzdávají], "done": hned splněno}, "or_done": [úkoly, které nahradí or_rep]}.
## - "hint": klíč textu, který hráč dostane den před nejdřívějším dnem.
## - "goal": popis pro záložku Úkoly, když nestačí řádky "progress" (ty řekne i zadavatel).
const QUESTS := {
	"q_pickaxe": {
		"title": "Q1_TITLE",
		"gate": {"day": 2},
		"hint": "HINT_Q1",
		"event": "find_pickaxe",
		"count": 1,
		"offer": ["Q1_OFFER_1", "Q1_OFFER_2"],
		"progress": ["Q1_PROGRESS"],
		"turn_in": ["Q1_TURN_IN"],
		"done": ["Q1_DONE"],
		"consume": {"old_pickaxe": 1},
		"alts": [{"key": "Q1_ALT_ASK", "check": {"stat": "cha", "dc": 11},
			"success": {"lines": ["Q1_ALT_OK"], "give": {"old_pickaxe": 1}, "complete": true}, "fail": {"lines": ["Q1_ALT_FAIL"], "cost": {"energy": 1}}}],
		"reward": {"xp": 3, "rep": {"inmates": 2}},
	},
	"q_dispute": {
		"title": "Q2_TITLE",
		"gate": {"day": 4, "after": ["q_pickaxe"], "inmates": 2},
		"hint": "HINT_Q2",
		"event": "talk_hrubos",
		"count": 1,
		"offer": ["Q2_OFFER_1", "Q2_OFFER_2"],
		"progress": ["Q2_PROGRESS"],
		"turn_in": ["Q2_TURN_IN"],
		"done": ["Q2_DONE"],
		"choices": ["Q2_CHOICE_REPORT", "Q2_CHOICE_COVER", "Q2_CHOICE_TALK", "Q2_CHOICE_SENSE", "Q2_CHOICE_GOLD"],
		"outcomes": [
			{"lines": ["Q2_REPORT"], "rep": {"staff": 2, "inmates": -3}},
			{"lines": ["Q2_COVER"], "rep": {"inmates": 2, "staff": -1}},
			{"check": {"stat": "cha", "dc": 12},
				"success": {"lines": ["Q2_TALK_OK"], "rep": {"inmates": 3}},
				"fail": {"lines": ["Q2_TALK_FAIL"], "rep": {"inmates": -1}}},
			{"once": true, "check": {"stat": "mdr", "dc": 12},
				"success": {"lines": ["Q2_SENSE_OK"], "again": true, "bonus": {"inmates": 1}},
				"fail": {"lines": ["Q2_SENSE_FAIL"], "again": true}},
			{"cost": {"gold": 3}, "lines": ["Q2_GOLD"], "rep": {"inmates": 1}},
		],
		"reward": {"xp": 4},
	},
	"q_sick": {
		"title": "Q3_TITLE",
		"gate": {"day": 6, "level": 3, "mining": 4, "gold_alt": {"cost": 20, "waive": ["mining"], "skip": ["herb"], "done": true, "xp": 4}},
		"hint": "HINT_Q3",
		"event": "find_herb",
		"count": 1,
		"offer": ["Q3_OFFER_1", "Q3_OFFER_2"],
		"progress": ["Q3_PROGRESS"],
		"blocked": ["Q3_BLOCKED"],
		"turn_in": ["Q3_TURN_IN"],
		"done": ["Q3_DONE"],
		"consume": {"herb": 1},
		"needs": {"ability": "cure", "mana": 3},
		"alts": [{"key": "Q3_ALT_HERBS", "cost": {"energy": 1}, "check": {"stat": "int", "dc": 11},
			"success": {"lines": ["Q3_ALT_OK"], "complete": true, "set": {"skip": ["herb"], "no_needs": true, "xp": 5, "turn_in": ["Q3_ALT_TURN_IN"]}},
			"fail": {"lines": ["Q3_ALT_FAIL"], "cost": {"hp": 3}}},
			{"key": "Q3_ALT_BREW", "needs_item": "mushroom_brew", "cost": {"items": {"mushroom_brew": 1}}, "lines": ["Q3_BREW_OK"],
				"complete": true, "set": {"skip": ["herb"], "no_needs": true, "turn_in": ["Q3_ALT_TURN_IN"]}}],
		"reward": {"xp": 6, "rep": {"inmates": 2}, "items": {"potion_healing": 1}},
	},
	"q_package": {
		"title": "Q4_TITLE",
		"gate": {"day": 7, "after": ["q_pickaxe"], "inmates": 10, "gold_alt": {"cost": 15, "waive": ["inmates"], "xp": 3}},
		"hint": "HINT_Q4",
		"requires_done": "q_pickaxe",
		"locked": ["PISTIK_1", "PISTIK_2"],
		"event": "find_package",
		"count": 1,
		"offer": ["Q4_OFFER_1", "Q4_OFFER_2"],
		"progress": ["Q4_PROGRESS"],
		"turn_in": ["Q4_TURN_IN"],
		"done": ["Q4_DONE"],
		"consume": {"package": 1},
		"ask": ["Q4_ASK"],
		"choices": ["Q4_LOOK", "Q4_CHOICE_GIVE", "Q4_CHOICE_SNEAK", "Q4_CHOICE_GUARDS"],
		"outcomes": [
			{"min": {"stat": "int", "value": 2}, "once": true, "again": true, "bonus_xp": 1, "lines": ["Q4_LOOK_1", "Q4_LOOK_2"]},
			{"lines": ["Q4_TURN_IN"]},
			{"check": {"stat": "obr", "dc": 12}, "success": {"lines": ["Q4_SNEAK_OK", "Q4_TURN_IN"], "risk": 0.05}, "fail": {"lines": ["Q4_SNEAK_FAIL", "Q4_TURN_IN"]}},
			{"lines": ["Q4_GUARDS"], "risk": 0.0, "reward": {"xp": 2, "gold": 8}, "rep": {"staff": 2, "inmates": -3}, "shut_market": true},
		],
		"risk": {"chance": 0.25, "action": "black_market_caught", "line": "Q4_CAUGHT"},
		"reward": {"xp": 4, "gold": 30},
	},
	## Šamanská stopa od Valeka (Š1 až Š5, docs: pribeh-kapitola-1, Zvrat). Nabízí se večer po normě, mají vlastní limit jednoho rozpracovaného.
	"q_s1": {
		"title": "S1_TITLE", "track": "s", "auto": true,
		"gate": {"day": 3}, "event": "find_shard", "count": 1,
		"offer": ["S1_DREAM"], "goal": ["S1_GOAL"], "turn_in": ["S1_TURN_1", "S1_TURN_2", "S1_TURN_3", "S1_TURN_4", "S1_TURN_5", "S1_TURN_6"], "done": ["S_DONE"],
		"choices": ["S1_HEAR", "CHOICE_GO_ON"], "outcomes": [{"min": {"stat": "mdr", "value": 4}, "once": true, "again": true, "bonus_xp": 1, "lines": ["S1_HEAR_1", "S1_HEAR_2"]}, {"lines": []}],
		"consume": {"whisper_shard": 1},
		"reward": {"xp": 3, "unlock": ["cure", "meditate"]},
	},
	"q_s2": {
		"title": "S2_TITLE", "track": "s",
		"gate": {"day": 5, "level": 2, "after": ["q_s1"], "evening": true}, "event": "listen_thunder", "count": 1,
		"offer": ["S2_OFFER_1", "S2_OFFER_2"], "goal": ["S2_GOAL"], "turn_in": ["S2_TURN_1", "S2_TURN_2", "S2_TURN_3"], "done": ["S_DONE"],
		"reward": {"xp": 4, "unlock": ["lightning_bolt"]},
	},
	"q_s3": {
		"title": "S3_TITLE", "track": "s",
		"gate": {"day": 10, "level": 3, "after": ["q_s2"], "evening": true}, "event": "story_told", "count": 1,
		"offer": ["S3_OFFER"], "goal": ["S3_GOAL"], "turn_in": ["S3_TURN"], "done": ["S_DONE"],
		"reward": {"xp": 5, "gear": ["shaman_cloak"]},
	},
	"q_s4": {
		"title": "S4_TITLE", "track": "s",
		"gate": {"day": 11, "mining": 4, "after": ["q_s3"], "evening": true}, "event": "find_silent_stone", "count": 1,
		"offer": ["S4_OFFER_1", "S4_OFFER_2"], "goal": ["S4_GOAL"], "turn_in": ["S4_TURN"], "done": ["S_DONE"],
		"choices": ["S4_HEAR", "CHOICE_GO_ON"], "outcomes": [{"min": {"stat": "mdr", "value": 5}, "once": true, "again": true, "bonus_xp": 1, "lines": ["S4_HEAR_1", "S4_HEAR_2"]}, {"lines": []}],
		"reward": {"xp": 6},
	},
	"q_s5": {
		"title": "S5_TITLE", "track": "s",
		"gate": {"day": 13, "level": 5, "after": ["q_s4"], "evening": true, "casts": {"id": "lightning_bolt", "n": 10, "late_day": 15, "late_n": 5,
			"alt": {"key": "S5_ALT_SHORT", "ask": "S5_ALT_ASK", "check": {"stat": "mdr", "dc": 13}, "less": 2, "ok": "S5_ALT_OK", "fail": "S5_ALT_FAIL", "cost": {"energy": 1}}}},
		"event": "storm_trial", "count": 1,
		"offer": ["S5_OFFER_1", "S5_OFFER_2"], "goal": ["S5_GOAL"], "turn_in": ["S5_TURN_1", "S5_TURN_2"], "done": ["S_DONE"],
		"choices": ["S5_HEAR", "CHOICE_GO_ON"], "outcomes": [{"min": {"stat": "mdr", "value": 6}, "once": true, "again": true, "bonus_xp": 1, "lines": ["S5_HEAR_1", "S5_HEAR_2"]}, {"lines": []}],
		"consume": {"silent_stone": 1},
		"reward": {"xp": 8, "unlock": ["thunderstorm"]},
	},
	## Úkoly 6 až 8 jsou vedlejší (docs: Nové úkoly), k propuštění nejsou nutné. Limit 6 dní u úkolu 6 zatím není.
	"q_supports": {
		"title": "Q6_TITLE",
		"gate": {"day": 8, "staff": 10, "craft": 2, "gold_alt": {"cost": 8, "waive": ["craft"], "give": {"copper_brick": 3}, "xp": 4}},
		"hint": "HINT_Q6",
		"event": "none",
		"count": 0,
		"offer": ["Q6_OFFER_1", "Q6_OFFER_2"],
		"progress": ["Q6_PROGRESS"],
		"turn_in": ["Q6_TURN_IN"],
		"done": ["Q6_DONE"],
		"consume": {"copper_brick": 3},
		"alts": [{"key": "Q6_ALT_CALC", "check": {"stat": "int", "dc": 12},
			"success": {"lines": ["Q6_ALT_OK"], "set": {"consume": {"copper_brick": 2}}}, "fail": {"lines": ["Q6_ALT_FAIL"], "cost": {"energy": 1}}}],
		"reward": {"xp": 5, "gold": 20, "rep": {"staff": 3}},
	},
	"q_pests": {
		"title": "Q7_TITLE",
		"gate": {"day": 9, "level": 3, "mining": 4, "or_rep": {"staff": 15}, "or_done": ["q_supports"]},
		"hint": "HINT_Q7",
		"event": "big_tails",
		"count": 4,
		"offer": ["Q7_OFFER_1", "Q7_OFFER_2"],
		"alts": [{"key": "Q7_ALT_TALK", "min_progress": 3, "check": {"stat": "cha", "dc": 13},
			"success": {"lines": ["Q7_ALT_OK"], "complete": true}, "fail": {"lines": ["Q7_ALT_FAIL"], "cost": {"energy": 1}}}],
		"progress": ["Q7_PROGRESS"],
		"turn_in": ["Q7_TURN_IN"],
		"done": ["Q7_DONE"],
		"choices": ["Q7_READ", "CHOICE_GO_ON"], "outcomes": [{"min": {"stat": "int", "value": 3}, "once": true, "again": true, "bonus_xp": 1, "lines": ["Q7_READ_1", "Q7_READ_2"]}, {"lines": []}],
		"reward": {"xp": 6, "gold": 15, "rep": {"staff": 3}},
	},
	"q_trace": {
		"title": "Q8_TITLE",
		"gate": {"day": 12, "mining": 7, "inmates": 30, "gold_alt": {"cost": 30, "waive": ["inmates"], "xp": 6}},
		"hint": "HINT_Q8",
		"event": "find_seal",
		"count": 1,
		"offer": ["Q8_OFFER_1", "Q8_OFFER_2", "Q8_OFFER_3"],
		"progress": ["Q8_PROGRESS"],
		"turn_in": ["Q8_TURN_IN"],
		"done": ["Q8_DONE"],
		"ask": ["Q8_ASK"],
		"choices": ["Q8_CHOICE_KEEP", "Q8_CHOICE_READ"],
		"outcomes": [  # jméno z pečeti (Orlan Vesk) je háček na kapitolu 2, hráč s ním v kapitole 1 nic nedělá
			{"lines": ["Q8_TURN_IN"]},
			{"check": {"stat": "int", "dc": 13}, "success": {"lines": ["Q8_READ_OK", "Q8_TURN_IN"], "bonus_xp": 1, "set": {"seal_read": true}},
				"fail": {"lines": ["Q8_READ_FAIL", "Q8_TURN_IN"]}},
		],
		"reward": {"xp": 8, "rep": {"inmates": 4}, "items": {"past_pickaxe": 1}},
	},
	## Vedlejší úkol z hub (docs: další plány 4.4): Jirka po rozepři, 6 hřibů, snídaně pak dává +1 energii navíc.
	## Kapitola 2, radnice (docs: roadmapa-kapitola-2, K2-M2): úkoly starosty, každý +10 u starosty (návrh 9.10).
	## Šamanská cesta v kapitole 2 (K2-M4, docs: pribeh-kapitola-2): Valek se zjeví u podložky v hájovně. Setkání s elementálem je vize při meditaci.
	"q_e_water": {
		"title": "E1_TITLE", "track": "e", "event": "vision_water", "count": 1,
		"offer": ["E1_OFFER_1", "E1_OFFER_2"], "goal": ["E1_GOAL"], "turn_in": ["E1_TURN_1", "E1_TURN_2"], "done": ["E_DONE"],
		"reward": {"xp": 5, "branch": "water"},
	},
	"q_e_earth": {
		"title": "E2_TITLE", "track": "e", "gate": {"vday": 4}, "event": "vision_earth", "count": 1,
		"offer": ["E2_OFFER_1", "E2_OFFER_2"], "goal": ["E2_GOAL"], "turn_in": ["E2_TURN_1", "E2_TURN_2"], "done": ["E_DONE"],
		"reward": {"xp": 5, "branch": "earth"},
	},
	"q_e_trial": {
		"title": "E3_TITLE", "track": "e", "gate": {"after": ["q_e_water", "q_e_earth"]}, "event": "shadow_won", "count": 1,
		"offer": ["E3_OFFER_1", "E3_OFFER_2", "E3_OFFER_3"], "goal": ["E3_GOAL"], "turn_in": ["E3_TURN_1", "E3_TURN_2", "E3_TURN_3"], "done": ["E_DONE"],
		"reward": {"xp": 10, "tree": 2, "dragon": true},
	},
	"q_k2_roof": {
		"title": "K2Q1_TITLE",
		"event": "none",
		"count": 0,
		"offer": ["K2Q1_OFFER_1", "K2Q1_OFFER_2"],
		"progress": ["K2Q1_PROGRESS"],
		"turn_in": ["K2Q1_TURN_IN"],
		"done": ["K2Q1_DONE"],
		"consume": {"rag": 4, "tanned_leather": 1},
		"reward": {"xp": 4, "rep": {"mayor": 10}},
	},
	"q_k2_well": {
		"title": "K2Q2_TITLE",
		"gate": {"vday": 2, "after": ["q_k2_roof"]},
		"event": "none",
		"count": 0,
		"offer": ["K2Q2_OFFER_1", "K2Q2_OFFER_2"],
		"progress": ["K2Q2_PROGRESS"],
		"turn_in": ["K2Q2_TURN_IN"],
		"done": ["K2Q2_DONE"],
		"consume": {"copper_wire": 2, "copper_brick": 1},
		"reward": {"xp": 4, "gold": 10, "rep": {"mayor": 10, "crafters": 2}},
	},
	## Další úkoly kapitoly 2 (uživatel 11. 12. 2026: víc úkolů ve vesnici, obsah Claude). Radnice +10 u starosty, kovář a Strnad hlavní úkoly skupin po +10.
	"q_k2_benches": {
		"title": "K2Q3_TITLE",
		"gate": {"vday": 4, "after": ["q_k2_well"]},
		"event": "none", "count": 0,
		"offer": ["K2Q3_OFFER_1", "K2Q3_OFFER_2"], "progress": ["K2Q3_PROGRESS"], "turn_in": ["K2Q3_TURN_IN"], "done": ["K2Q3_DONE"],
		"consume": {"plank": 4},
		"reward": {"xp": 4, "rep": {"mayor": 10}},
	},
	"q_k2_boars": {
		"title": "K2Q4_TITLE",
		"gate": {"vday": 6, "after": ["q_k2_benches"]},
		"event": "none", "count": 0,
		"offer": ["K2Q4_OFFER_1", "K2Q4_OFFER_2"], "progress": ["K2Q4_PROGRESS"], "turn_in": ["K2Q4_TURN_IN"], "done": ["K2Q4_DONE"],
		"consume": {"boar_hide": 3},
		"reward": {"xp": 4, "gold": 8, "rep": {"mayor": 10}},
	},
	"q_k2_lanterns": {
		"title": "K2Q5_TITLE",
		"gate": {"vday": 8, "after": ["q_k2_boars"]},
		"event": "none", "count": 0,
		"offer": ["K2Q5_OFFER_1", "K2Q5_OFFER_2"], "progress": ["K2Q5_PROGRESS"], "turn_in": ["K2Q5_TURN_IN"], "done": ["K2Q5_DONE"],
		"consume": {"copper_plate": 2},
		"reward": {"xp": 5, "rep": {"mayor": 10, "crafters": 2}},
	},
	"q_k2_nails": {
		"title": "K2S1_TITLE",
		"gate": {"vday": 3},
		"event": "none", "count": 0,
		"offer": ["K2S1_OFFER_1", "K2S1_OFFER_2"], "progress": ["K2S1_PROGRESS"], "turn_in": ["K2S1_TURN_IN"], "done": ["K2S1_DONE"],
		"consume": {"copper_wire": 6},
		"reward": {"xp": 3, "gold": 6, "rep": {"crafters": 10}},
	},
	"q_k2_whetstone": {
		"title": "K2S2_TITLE",
		"gate": {"vday": 8, "after": ["q_k2_nails"]},
		"event": "none", "count": 0,
		"offer": ["K2S2_OFFER_1", "K2S2_OFFER_2"], "progress": ["K2S2_PROGRESS"], "turn_in": ["K2S2_TURN_IN"], "done": ["K2S2_DONE"],
		"consume": {"cut_stone": 2},
		"reward": {"xp": 4, "rep": {"crafters": 10}},
	},
	"q_k2_kitchen": {
		"title": "K2H1_TITLE",
		"gate": {"vday": 2},
		"event": "none", "count": 0,
		"offer": ["K2H1_OFFER_1", "K2H1_OFFER_2"], "progress": ["K2H1_PROGRESS"], "turn_in": ["K2H1_TURN_IN"], "done": ["K2H1_DONE"],
		"consume": {"cave_bolete": 6},
		"reward": {"xp": 3, "gold": 6, "rep": {"merchants": 10}},
	},
	"q_k2_aprons": {
		"title": "K2H2_TITLE",
		"gate": {"vday": 6, "after": ["q_k2_kitchen"]},
		"event": "none", "count": 0,
		"offer": ["K2H2_OFFER_1", "K2H2_OFFER_2"], "progress": ["K2H2_PROGRESS"], "turn_in": ["K2H2_TURN_IN"], "done": ["K2H2_DONE"],
		"consume": {"tanned_leather": 3},
		"reward": {"xp": 4, "rep": {"merchants": 10}},
	},
	## Statek Bohuslava Klase (K2-M6, návrh Claude schválený uživatelem 19. 12. 2026): krysy v sýpce, pak plot z prken.
	"q_k2_granary": {
		"title": "K2F1_TITLE",
		"gate": {"vday": 3},
		"event": "defeat_barn_rat", "count": 3,
		"offer": ["K2F1_OFFER_1", "K2F1_OFFER_2"], "progress": ["K2F1_PROGRESS"], "turn_in": ["K2F1_TURN_IN"], "done": ["K2F1_DONE"],
		"reward": {"xp": 4, "gold": 6, "rep": {"farmers": 10}},
	},
	"q_k2_fence": {
		"title": "K2F2_TITLE",
		"gate": {"vday": 5, "after": ["q_k2_granary"]},
		"event": "none", "count": 0,
		"offer": ["K2F2_OFFER_1", "K2F2_OFFER_2"], "progress": ["K2F2_PROGRESS"], "turn_in": ["K2F2_TURN_IN"], "done": ["K2F2_DONE"],
		"consume": {"plank": 4},
		"reward": {"xp": 4, "rep": {"farmers": 10}},
	},
	## Příběhové úkoly vesničanů (uživatel 26. 12. 2026): průběh vede stories.gd. "before": nabízí se jen před Odhalením.
	"q_k2_lamps": {
		"title": "K2L_TITLE", "gate": {"vday": 7, "before": "q_k2_expose"}, "event": "clue_q_k2_lamps", "count": 2,
		"offer": ["K2L_OFFER_1", "K2L_OFFER_2", "K2L_OFFER_3"], "progress": ["K2L_PROGRESS"], "ask": ["K2L_ASK"], "done": ["K2L_DONE"],
		"choices": ["K2L_WAIT", "K2L_HYNEK", "K2L_KUBAT", "K2L_TOWN"],
		"outcomes": [{"lines": ["K2L_WAIT_LINE"], "later": true},
			{"lines": ["K2L_HYNEK_LINE"], "reward": {"xp": 3, "rep": {"crafters": -5}}},
			{"lines": ["K2L_KUBAT_LINE"], "reward": {"xp": 3}},
			{"lines": ["K2L_TOWN_LINE_1", "K2L_TOWN_LINE_2"]}],
		"reward": {"xp": 6, "gold": 10, "rep": {"crafters": 5}},
	},
	"q_k2_ledger": {
		"title": "K2N_TITLE", "gate": {"vday": 9, "before": "q_k2_expose"}, "event": "clue_q_k2_ledger", "count": 2,
		"offer": ["K2N_OFFER_1", "K2N_OFFER_2"], "progress": ["K2N_PROGRESS"], "ask": ["K2N_ASK"], "done": ["K2N_DONE"],
		"choices": ["K2N_WAIT", "K2N_DICE", "K2N_TRUTH", "K2N_SECRET"],
		"outcomes": [{"lines": ["K2N_WAIT_LINE"], "later": true},
			{"lines": ["K2N_DICE_LINE"], "reward": {"xp": 3}},
			{"lines": ["K2N_TRUTH_LINE_1", "K2N_TRUTH_LINE_2"]},
			{"lines": ["K2N_SECRET_LINE_1", "K2N_SECRET_LINE_2"], "reward": {"xp": 6, "gold": 8, "rep": {"merchants": 5}}}],
		"reward": {"xp": 6, "rep": {"merchants": 10}},
	},
	"q_k2_candle": {
		"title": "K2C_TITLE", "gate": {"vday": 11, "before": "q_k2_expose"}, "event": "night_candle", "count": 3,
		"offer": ["K2C_OFFER_1", "K2C_OFFER_2"], "progress": ["K2C_PROGRESS"], "turn_in": ["K2C_TURN_IN_1", "K2C_TURN_IN_2"], "done": ["K2C_DONE"],
		"consume": {"night_candle": 3},
		"reward": {"xp": 5, "items": {"potion_healing": 2}, "rep": {"crafters": 10}},
	},
	"q_k2_knock": {
		"title": "K2R_TITLE", "gate": {"vday": 16, "before": "q_k2_expose"}, "event": "defeat_bound_spirit", "count": 1,
		"offer": ["K2R_OFFER_1", "K2R_OFFER_2"], "progress": ["K2R_PROGRESS"], "turn_in": ["K2R_TURN_IN_1", "K2R_TURN_IN_2"], "done": ["K2R_DONE"],
		"reward": {"xp": 7, "items": {"garnet": 1}, "rep": {"crafters": 10}},
	},
	## Dorganův případ (uživatel 11. 12. 2026, zkrácená verze 9.8): spis, podpis (kovář nebo Inteligence), duch ve štole, výdřeva a důkazy.
	## Strnad je nevinný obětní viník, hráč to zjistí až po finále (rozhodnuto 10. 12. 2026).
	"q_d1": {
		"title": "D1_TITLE", "gate": {"mayor": 30}, "event": "dorgan_signature", "count": 1,
		"offer": ["D1_OFFER_1", "D1_OFFER_2", "D1_OFFER_3"], "progress": ["D1_PROGRESS"], "turn_in": ["D1_TURN_IN"], "done": ["D1_DONE"],
		"alts": [{"key": "D1_ALT_READ", "check": {"stat": "int", "dc": 12},
			"success": {"lines": ["D1_ALT_OK"], "complete": true}, "fail": {"lines": ["D1_ALT_FAIL"]}}],
		"reward": {"xp": 4},
	},
	"q_d2": {
		"title": "D2_TITLE", "gate": {"after": ["q_d1"]}, "event": "dorgan_ghost", "count": 1,
		"offer": ["D2_OFFER_1", "D2_OFFER_2"], "progress": ["D2_PROGRESS"], "turn_in": ["D2_TURN_IN"], "done": ["D2_DONE"],
		"reward": {"xp": 4},
	},
	"q_d3": {
		"title": "D3_TITLE", "gate": {"after": ["q_d2"]}, "event": "none", "count": 0,
		"offer": ["D3_OFFER_1", "D3_OFFER_2"], "progress": ["D3_PROGRESS"], "turn_in": ["D3_TURN_IN_1", "D3_TURN_IN_2", "D3_TURN_IN_3"], "done": ["D3_DONE"],
		"consume": {"plank": 4, "copper_wire": 2},
		"reward": {"xp": 8, "rep": {"mayor": 25, "merchants": -5}},
	},
	## Prokleté kameny (K2-M7, docs: dalsi-plany 9.12): starosta pošle hrdinu pro Temný opál do skrytého dolu goblinů a chce, aby sošku nosil.
	## Doufá, že se hrdiny zbaví (goblini, kletba). Nasazení sošky splní úkol a přinese kletbu.
	"q_k2_opal": {
		"title": "K2O1_TITLE", "gate": {"after": ["q_d3"]}, "event": "wear_figurine", "count": 1,
		"offer": ["K2O1_OFFER_1", "K2O1_OFFER_2", "K2O1_OFFER_3"], "progress": ["K2O1_PROGRESS"], "turn_in": ["K2O1_TURN_IN"], "done": ["K2O1_DONE"],
		"reward": {"xp": 5, "gold": 10, "rep": {"mayor": 10}},
	},
	## Talismany do palisády (K2-M7, 9.13): kněžka chce 6 posvátných sošek, s hrdinou je zasadí do palisády a posílí kruh.
	## Sošky se odevzdávají v nabídce kněžky (jsou to kusy výbavy, ne předměty batohu), každá je jedna událost.
	"q_k2_talismans": {
		"title": "K2T1_TITLE", "gate": {"after": ["q_k2_opal"]}, "requires_done": "q_k2_opal", "event": "talisman", "count": 6,
		"offer": ["K2T1_OFFER_1", "K2T1_OFFER_2", "K2T1_OFFER_3", "K2T1_OFFER_4"], "progress": ["K2T1_PROGRESS"], "turn_in": ["K2T1_TURN_IN_1", "K2T1_TURN_IN_2"], "done": ["K2T1_DONE"],
		"reward": {"xp": 8, "rep": {"priest": 15}, "favor": 10},
	},
	## Odhalení (K2-M7, finále část 3): ráno po talismanech drak ve vizi ukáže přístroj v zakázané části lesa.
	## U přístroje starosta s gobliny, hrdina ho odhalí a porazí stráže (útěk z boje nejde), starosta zmizí. Odevzdává se kněžce.
	"q_k2_expose": {
		"title": "K2X_TITLE", "auto": true, "chapter": 2, "gate": {"after": ["q_k2_talismans"]}, "event": "defeat_mayor_guard", "count": 1,
		"offer": ["K2X_VISION_1", "K2X_VISION_2", "K2X_VISION_3"], "offer_plain": ["K2X_PLAIN_1", "K2X_VISION_2", "K2X_PLAIN_3"], "progress": ["K2X_PROGRESS"], "turn_in": ["K2X_TURN_IN_1", "K2X_TURN_IN_2", "K2X_TURN_IN_3"], "done": ["K2X_DONE"],
		"reward": {"xp": 15, "rep": {"priest": 10}, "favor": 10},
	},
	## Evakuace a útěk (K2-M7, finále část 4): kněžka po Odhalení. Vesničané se přidají podle reputace (escape.gd),
	## úkol se splní útěkem starou štolou v civilním dole (boj s Mor-Gazhem) a odevzdá se rovnou tam, konec kapitoly.
	"q_k2_evacuate": {
		"title": "K2E_TITLE", "gate": {"after": ["q_k2_expose"]}, "requires_done": "q_k2_expose", "event": "escape", "count": 1,
		"offer": ["K2E_OFFER_1", "K2E_OFFER_2", "K2E_OFFER_3", "K2E_OFFER_4"], "progress": ["K2E_PROGRESS"], "turn_in": ["K2E_TURN_IN"], "done": ["K2E_DONE"],
		"reward": {"xp": 20},
	},
	"q_soup": {
		"title": "Q9_TITLE",
		"gate": {"day": 5, "inmates": 10, "after": ["q_dispute"]},
		"event": "none",
		"count": 0,
		"offer": ["Q9_OFFER_1", "Q9_OFFER_2"],
		"progress": ["Q9_PROGRESS"],
		"turn_in": ["Q9_TURN_IN"],
		"done": ["Q9_DONE"],
		"consume": {"cave_bolete": 6},
		"reward": {"xp": 3, "rep": {"inmates": 3}},
	},
	## Stopa výrobce V1 až V5 (docs: pribeh-kapitola-1, Mistr Lubor a stopa V). Nepovinná, vlastní limit jednoho rozpracovaného. Události hlásí výroba (C3).
	"q_v1": {
		"title": "V1_TITLE", "track": "v",
		"gate": {"day": 2}, "hint": "HINT_V1", "event": "craft_cap", "count": 1,
		"offer": ["V1_OFFER_1", "V1_OFFER_2", "V1_OFFER_3"], "progress": ["V1_PROGRESS"], "regive": ["V1_REGIVE"], "turn_in": ["V1_TURN_IN", "V1_TURN_2"], "done": ["V1_DONE"],
		"give": {"rag": 4},
		"reward": {"xp": 2, "craft_xp": 5, "rep": {"staff": 1}},
	},
	"q_v2": {
		"title": "V2_TITLE", "track": "v",
		"gate": {"day": 4, "craft": 2, "after": ["q_v1"]}, "hint": "HINT_V2", "event": "craft_brick", "count": 1,
		"offer": ["V2_OFFER_1", "V2_OFFER_2", "V2_OFFER_3"], "progress": ["V2_PROGRESS"], "turn_in": ["V2_TURN_IN", "V2_TURN_2"], "done": ["V2_DONE"],
		"reward": {"xp": 3, "craft_xp": 8, "gold": 8, "rep": {"staff": 1}},
	},
	"q_v3": {
		"title": "V3_TITLE", "track": "v",
		"gate": {"day": 7, "craft": 3, "after": ["q_v2"]}, "hint": "HINT_V3", "event": "repair_cap", "count": 1,
		"offer": ["V3_OFFER_1", "V3_OFFER_2", "V3_OFFER_3"], "progress": ["V3_PROGRESS"], "regive": ["V3_REGIVE"], "turn_in": ["V3_TURN_IN", "V3_TURN_2"], "done": ["V3_DONE"],
		"give": {"rag": 1}, "give_gear": {"cloth_cap": {"q": 2, "dur": 0}},
		"reward": {"xp": 4, "craft_xp": 6, "rep": {"staff": 1}},
	},
	"q_v4": {
		"title": "V4_TITLE", "track": "v",
		"gate": {"day": 9, "craft": 4, "after": ["q_v3"]}, "hint": "HINT_V4", "event": "craft_gloves", "count": 1,
		"offer": ["V4_OFFER_1", "V4_OFFER_2", "V4_OFFER_3"], "progress": ["V4_PROGRESS"], "turn_in": ["V4_TURN_IN", "V4_TURN_2"], "done": ["V4_DONE"],
		"reward": {"xp": 5, "craft_xp": 10, "rep": {"staff": 1}},
	},
	"q_v5": {
		"title": "V5_TITLE", "track": "v",
		"gate": {"day": 12, "craft": 5, "after": ["q_v4"]}, "hint": "HINT_V5", "event": "craft_ring", "count": 1,
		"offer": ["V5_OFFER_1", "V5_OFFER_2", "V5_OFFER_3"], "progress": ["V5_PROGRESS"], "turn_in": ["V5_TURN_IN"], "done": ["V5_DONE"],
		"reward": {"xp": 6, "craft_xp": 12, "rep": {"staff": 1}},
	},
	"q_dungeon": {
		"title": "Q5_TITLE",
		"gate": {"day": 14, "level": 5, "after": ["q_pickaxe", "q_s5"], "or_rep": {"staff": 50, "inmates": 40}},
		"hint": "HINT_Q5",
		"unlock_rep": {"NPC_VALEK": {"staff": 50}, "NPC_DORGAN": {"inmates": 40}},
		"event": "defeat_rat_mother",
		"count": 1,
		"offer": {"NPC_VALEK": ["Q5_OFFER_VALEK_1", "Q5_OFFER_VALEK_2", "Q5_OFFER_VALEK_3"],
			"NPC_DORGAN": ["Q5_OFFER_DORGAN_1", "Q5_OFFER_DORGAN_2", "Q5_OFFER_DORGAN_3"]},
		"progress": ["Q5_PROGRESS"],
		"alts": [{"key": "Q5_ALT_TRAP", "check": {"stat": ["sil", "int"], "dc": 13},
				"success": {"lines": ["Q5_TRAP_OK"], "set": {"trap": true}}, "fail": {"lines": ["Q5_TRAP_FAIL"], "cost": {"hp": 5}}},
			{"key": "Q5_ALT_SNEAK", "check": {"stat": "obr", "dc": 13},
				"success": {"lines": ["Q5_SNEAK_OK"], "set": {"sneak": true}}, "fail": {"lines": ["Q5_SNEAK_FAIL"], "cost": {"energy": 1}}}],
		"turn_in": {"NPC_VALEK": ["Q5_TURN_IN_VALEK"], "NPC_DORGAN": ["Q5_TURN_IN_DORGAN"]},
		"done": {"NPC_VALEK": ["Q5_DONE_VALEK"], "NPC_DORGAN": ["Q5_DONE_DORGAN"]},
		"reward": {"xp": 10, "rep": {"staff": 5}},
	},
}

## Úkoly potřebné k propuštění (docs: úkoly 1 až 4 a dungeon).
const MARKET_REOPEN := 20  ## o kolik musí reputace u vězňů vzrůst, než Pištík zase obchoduje (rozhodl uživatel 7. 12. 2026)
const VILLAGE_NEW := 3  ## kapitola 2: nejvýš tolik nových úkolů za den (uživatel 26. 12. 2026)
const RELEASE_QUESTS := ["q_pickaxe", "q_dispute", "q_sick", "q_package", "q_s1", "q_s2", "q_s3", "q_s4", "q_s5", "q_dungeon"]

var state := {}  ## id -> {"status": "active"|"done", "progress": int}
var rng := RandomNumberGenerator.new()
var gates := true  ## false = testy, které nechtějí čekat na dny a podmínky spouštěčů
var tracked := ""  ## sledovaný úkol: k jeho cíli ukazuje šipka (vybírá se v záložce Úkoly, Enter)


func status(id: String) -> String:
	return state[id].status if state.has(id) else "new"


func is_complete(id: String) -> bool:
	# úkol bez počítadla (jen přinést věci) je splněný, až hrdina věci má, jinak by deník hned hlásil Vrať se
	return status(id) == "active" and state[id].progress >= QUESTS[id].count and (QUESTS[id].count > 0 or _needs_met(QUESTS[id], id))


## Běží úkol a ještě není splněný? (věci a boss úkolu jsou na mapě jen tehdy)
func wants(id: String) -> bool:
	return status(id) == "active" and not is_complete(id)


## Které podmínky spouštěče zatím nejsou splněné (prázdné = úkol se smí nabídnout). Platba z gold_alt nahradí podmínky ve "waive".
func gate_missing(id: String) -> PackedStringArray:
	var g: Dictionary = QUESTS[id].get("gate", {})
	var out := PackedStringArray()
	if not gates:
		return out
	if Day.day < g.get("day", 0):
		out.append("day")
	if Day.day - Village.start_day + 1 < g.get("vday", -1000):
		out.append("vday")
	if g.has("before") and status(g.before) != "new":
		out.append("before")
	if Hero.level() < g.get("level", 0):
		out.append("level")
	if Hero.mining_level() < g.get("mining", 0):
		out.append("mining")
	if Hero.craft_level() < g.get("craft", 0):
		out.append("craft")
	for who in ["staff", "inmates", "mayor"]:
		if Reputation.get(who) < g.get(who, -1000):
			out.append(who)
	if g.get("evening", false) and not Day.norm_done:
		out.append("evening")
	var cg: Dictionary = g.get("casts", {})
	if not cg.is_empty() and Hero.c.casts.get(cg.id, 0) < casts_needed(id):
		out.append("casts")
	if Array(g.get("after", [])).any(func(a): return status(a) != "done"):
		out.append("after")
	var any: Dictionary = g.get("or_rep", {})
	var alt_done: Array = g.get("or_done", [])  # stačí i hotový jeden z těchto úkolů
	if not any.is_empty() and not any.keys().any(func(w): return Reputation.get(w) >= any[w]) \
			and not alt_done.any(func(d): return status(d) == "done"):
		out.append("or_rep")
	return out


## Kolik použití schopnosti spouštěč chce. Povedená prosba u zadavatele (alternativa spouštěče) ubere "less".
func casts_needed(id: String) -> int:
	var cg: Dictionary = QUESTS[id].gate.casts
	var need: int = cg.late_n if Day.day >= cg.late_day else cg.n
	return maxi(0, need - (cg.alt.less if cg.has("alt") and flag(id, cg.alt.key) else 0))


## Úkol postavy, u kterého jde prosbou zkrátit spouštěč (Š5: Moudrost 13, o 2 Blesky méně), nebo "".
## Jen když chybí jen Blesky (a večer), dnes se to ještě nezkoušelo a ještě se to nepovedlo.
func gate_alt_for(ids: PackedStringArray) -> String:
	for id in ids:
		var alt: Dictionary = QUESTS[id].get("gate", {}).get("casts", {}).get("alt", {})
		if alt.is_empty() or status(id) != "new" or flag(id, alt.key) or state.get(id, {}).get("flags", {}).get("tried_" + alt.key, -1) == Day.day:
			continue
		var missing := gate_missing(id)
		if "casts" in missing and Array(missing).all(func(m): return m in ["casts", "evening"]):
			return id
	return ""


func gate_alt(id: String) -> Dictionary:
	return QUESTS[id].gate.casts.alt


## Prosba u zadavatele: kontrola vlastnosti, úspěch platí natrvalo, neúspěch něco stojí a znovu až zítra. Vrátí řádky.
func try_gate_alt(id: String) -> PackedStringArray:
	var alt := gate_alt(id)
	if not state.has(id):
		state[id] = {"status": "new", "progress": 0, "since": 0}
	var f := _flags(id)
	if Hero.roll_check(alt.check.stat, alt.check.dc, rng):
		f[alt.key] = true
		changed.emit()
		return PackedStringArray([alt.ok])
	f["tried_" + alt.key] = Day.day
	_pay(alt.cost)
	return PackedStringArray([alt.fail])


## Platba za záruku apod.: {cost, waive} nebo prázdný slovník, když ji úkol nemá nebo ji hráč nemůže použít.
func _alt_payment(id: String, missing: PackedStringArray) -> Dictionary:
	var alt: Dictionary = QUESTS[id].get("gate", {}).get("gold_alt", {})
	if alt.is_empty() or missing.is_empty() or Inventory.gold < alt.cost:
		return {}
	return alt if Array(missing).all(func(m): return m in alt.waive) else {}


## Limity dne a rozpracovaných úkolů podle stopy (hlavní / Š / V).
func _track(id: String) -> String:
	return QUESTS[id].get("track", "main")


func _slot_free(id: String) -> bool:
	if not gates:
		return true
	if Village.chapter == 2:  # nejvýš VILLAGE_NEW nových za den a postava nedá další, dokud hráč nesplní její rozpracovaný (uživatel 11. a 26. 12. 2026)
		if state.values().filter(func(s): return s.get("since", 0) == Day.day).size() >= VILLAGE_NEW:
			return false
		var givers: Dictionary = preload("res://scripts/quest_log.gd").GIVERS
		var who: String = givers.get(id, "")
		return who == "" or not state.keys().any(func(o): return o != id and state[o].status == "active" and givers.get(o, "") == who)
	var track := _track(id)
	var mastery := track != "main"
	var active := 0
	var today := 0
	for other in state:
		var t := _track(other)
		if t == track and state[other].status == "active":
			active += 1
		if (t != "main") == mastery and state[other].get("since", 0) == Day.day:
			today += 1
	return today < 1 and active < (2 if track == "main" else 1)


## Který z úkolů postavy teď řeší rozhovor: nejdřív splněný k odevzdání, pak rozpracovaný, pak první nabídnutelný.
## Odevzdat jde kdykoli během dne (rozhodl uživatel 7. 12. 2026), nové mistrovské úkoly se nabízí jen večer po normě (spouštěč "evening").
func pick(ids: PackedStringArray, speaker: String) -> String:
	for id in ids:
		if is_complete(id):
			return id
	for id in ids:
		if status(id) == "active":
			return id
	for id in ids:
		if status(id) == "new" and available(id, speaker):
			return id
	if not ids.is_empty() and status(ids[-1]) == "done":
		return ids[-1]  # poslední úkol postavy hotový: její řádky "done"
	return ""


## Úkoly, které se spustí samy při ránu (sen u Š1). Vrátí klíče textů.
func morning_starts() -> PackedStringArray:
	var out := PackedStringArray()
	for id in QUESTS:
		if QUESTS[id].get("auto", false) and QUESTS[id].get("chapter", 1) == Village.chapter and status(id) == "new" and gate_missing(id).is_empty():
			state[id] = {"status": "active", "progress": 0, "since": Day.day}
			out.append_array(QUESTS[id].offer if Hero.dragon else QUESTS[id].get("offer_plain", QUESTS[id].offer))  # bez draka ho k světlu dovede Valek (uživatel 26. 12. 2026)
	if not out.is_empty():
		changed.emit()
	return out


## Texty nápověd pro zítřejší úkoly (den před nejdřívějším dnem).
func hints_for_tomorrow() -> PackedStringArray:
	var out := PackedStringArray()
	for id in QUESTS:
		var q: Dictionary = QUESTS[id]
		if status(id) == "new" and q.has("hint") and q.get("gate", {}).get("day", 0) == Day.day + 1:
			out.append(q.hint)
	return out


## Úkoly předáka (kopie seznamu z kancelar.tscn, test_gates hlídá shodu): podle nich HUD připomene, že má nový úkol.
const VALEK_QUESTS := ["q_s1", "q_s2", "q_s3", "q_s4", "q_s5", "q_supports", "q_pests", "q_dungeon"]


## Má předák nový úkol k nabídnutí? (HUD: Předák s tebou chce mluvit; uživatel 7. 12. 2026)
func valek_waiting() -> bool:  # bez spouštěčů (testy) se nabízí všechno, připomínka by svítila pořád
	return gates and Village.chapter == 1 and VALEK_QUESTS.any(func(id): return status(id) == "new" and available(id, "NPC_VALEK"))


## Kapitola 2: úkoly, které teď někdo hrdinovi chce zadat, pro každého zadavatele jeden (HUD, ráno a záložka Úkoly).
func waiting() -> PackedStringArray:
	var out := PackedStringArray()
	if not gates or Village.chapter != 2:
		return out
	var givers: Dictionary = preload("res://scripts/quest_log.gd").GIVERS
	var seen := []
	for id in givers:
		if not (id.begins_with("q_k2_") or id.begins_with("q_e_") or id in ["q_d1", "q_d2", "q_d3"]) or givers[id] in seen:
			continue
		if givers[id] == "NPC_MAYOR" and status("q_k2_expose") != "new":  # po Odhalení je radnice prázdná
			continue
		if status(id) == "new" and available(id, givers[id]):
			seen.append(givers[id])
			out.append(id)
	return out


## Může mluvčí úkol nabídnout? (předchozí úkol, práh reputace)
func available(id: String, speaker := "") -> bool:
	var q: Dictionary = QUESTS[id]
	if q.get("auto", false):  # automatický úkol začne ráno sám (morning_starts), postava ho nenabízí
		return false
	if q.has("requires_done") and status(q.requires_done) != "done":
		return false
	if q.has("unlock_rep"):
		var need: Dictionary = q.unlock_rep.get(speaker, {})
		if need.is_empty():
			return false
		for who in need:
			if Reputation.get(who) < need[who]:
				return false
	var missing := gate_missing(id)
	return (missing.is_empty() or not _alt_payment(id, missing).is_empty()) and _slot_free(id)


## Rozhovor se zadavatelem: posune stav a vrátí řádky dialogu (prázdné = mluvčí řekne své obyčejné řádky).
## U úkolu s volbou vrátí výzvu a volby nabídne choices(), dokončí ho až choose().
func talk(id: String, speaker := "") -> PackedStringArray:
	var q: Dictionary = QUESTS[id]
	match status(id):
		"new":
			if not available(id, speaker):
				return _lines(q, "locked", speaker)
			var paid := _alt_payment(id, gate_missing(id))
			var kept: Dictionary = state.get(id, {}).get("flags", {})  # zkrácený spouštěč (Š5) si úkol pamatuje
			state[id] = {"status": "active", "progress": 0, "since": Day.day, "flags": kept}
			var lines := _lines(q, "offer", speaker)
			if not paid.is_empty():
				Inventory.gold -= paid.cost
				Inventory.changed.emit()
				lines.append(tr("QUEST_PAID") % paid.cost)
				state[id].alt = true
				if paid.get("done", false):
					state[id].progress = q.count
				for item in paid.get("give", {}):
					Inventory.add(item, paid.give[item], true)
			_give(q)
			changed.emit()
			return lines
		"active":
			if not is_complete(id):
				_flags(id).asked = true  # první pokus: záložka Úkoly pak ukáže jiné cesty
				if q.has("give_gear") and not Gear.owned.any(func(p): return q.give_gear.has(p.id) and p.dur < p.max):
					_give(q)  # rozbitý kus hráč nemá (zaplatil opravu, prodal, rozebral): dostane nový, ať úkol jde splnit
					return _lines(q, "regive", speaker)
				if q.has("regive") and not q.has("give_gear") and q.get("give", {}).keys().any(func(i): return Inventory.count(i) < q.give[i]):
					for item in q.give:  # materiál spotřebovaný nepovedeným pokusem (V1): doplní do původního počtu
						Inventory.add(item, maxi(0, q.give[item] - Inventory.count(item)), true)
					return _lines(q, "regive", speaker)
				return _lines(q, "progress", speaker)
			if not _needs_met(q, id):
				return _lines(q, "blocked", speaker) if q.has("blocked") else _lines(q, "progress", speaker)
			var turn := PackedStringArray(_flags(id).get("turn_in", _lines(q, "turn_in", speaker)))  # alternativa může mít vlastní řádky
			if q.has("choices") and _entries(id).size() == 1:  # skrytá volba (nízká vlastnost): bez nabídky
				return turn + _finish(id, {}, _entries(id)[0][1])
			if q.has("choices"):
				return _lines(q, "ask", speaker) if q.has("ask") else turn
			return turn + _finish(id, {})
	return _lines(q, "done", speaker)


## Co úkol hráči dá k práci (předměty a poškozené kusy výbavy).
func _give(q: Dictionary) -> void:
	for item in q.get("give", {}):
		Inventory.add(item, q.give[item], true)
	for id2 in q.get("give_gear", {}):
		var g: Dictionary = q.give_gear[id2]
		if Gear.add_piece(id2, g.q, {}, true):
			Gear.owned[-1].dur = g.dur


## Řádky úkolu; u slovníku podle mluvčího ty jeho (nebo první, když mluvčí chybí).
func _lines(q: Dictionary, key: String, speaker: String) -> PackedStringArray:
	var v = q.get(key, [])
	if v is Dictionary:
		v = v.get(speaker, v.values()[0])
	return PackedStringArray(v)


## Volby, které zadavatel právě nabízí (prázdné, když žádné): při odevzdání "choices", u rozpracovaného úkolu alternativy
## ("Zatím nic" první, ať omylem stisknutý Enter nic nestojí). Volba s kontrolou ukazuje vlastnost, obtížnost a šanci.
func choices(id: String) -> PackedStringArray:
	var out := PackedStringArray()
	for e in _entries(id):
		var o: Dictionary = e[1]
		if o.has("min"):  # volba jen pro vysokou vlastnost: hráč vidí, proč ji má
			out.append("%s [%s %+d]" % [tr(e[0]), tr("STAT_" + o.min.stat.to_upper()), o.min.value])
		else:
			out.append(Hero.check_label(tr(e[0]), o.check.stat, o.check.dc) if o.has("check") else tr(e[0]))
	return out


const LATER := {"lines": ["ALT_LATER_LINE"]}


## Volby jako [klíč, výsledek]. Alternativa, která se povedla, zmizí, neúspěšnou lze zkusit znovu až další den.
func _entries(id: String) -> Array:
	var q: Dictionary = QUESTS[id]
	var out := []
	if status(id) != "active":
		return out
	var f := _flags(id)
	if can_turn_in(id):
		for i in q.get("choices", []).size():
			var o: Dictionary = q.outcomes[i]
			if o.has("min") and Hero.mod(o.min.stat) < o.min.value:
				continue  # rozhovor, který slyší jen vysoká Moudrost nebo Inteligence
			if not (o.get("once", false) and f.has(q.choices[i])):
				out.append([q.choices[i], o])
		return out
	for a in q.get("alts", []):
		if a.has("needs_item") and Inventory.count(a.needs_item) == 0:
			continue
		if not f.get(a.key, false) and f.get("tried_" + a.key, -1) != Day.day and state[id].progress >= a.get("min_progress", 0):
			out.append([a.key, a])
	if not out.is_empty():
		out.push_front(["ALT_LATER", LATER])
	return out


## Jiné cesty k cíli pro záložku Úkoly („Existuje jiná cesta“): po prvním rozhovoru o rozpracovaném úkolu
## alternativy, které se ještě nepovedly, u Hlášení o škůdcích i ocasy od Pištíka.
func other_ways(id: String) -> PackedStringArray:
	var out := PackedStringArray()
	if status(id) != "active" or is_complete(id) or not flag(id, "asked"):
		return out
	for a in QUESTS[id].get("alts", []):
		if not flag(id, a.key):
			out.append(tr(a.key))
	if id == "q_pests" and market_open("q_package"):
		out.append(tr("QL_WAY_PISTIK"))
	return out


## Splněný a odevzdatelný úkol (cíl, předměty, kouzlo).
func can_turn_in(id: String) -> bool:
	return is_complete(id) and _needs_met(QUESTS[id], id)


## Příznaky úkolu (alternativy, pokusy dne, náhrady): ukládají se se stavem.
func _flags(id: String) -> Dictionary:
	if not state[id].has("flags"):
		state[id].flags = {}
	return state[id].flags


func flag(id: String, key: String) -> bool:
	return state.has(id) and state[id].get("flags", {}).get(key, false) == true


var again := false  ## po poslední volbě se nabízí další (Moudrost u rozepře)


## Vybraná volba: odevzdání (dokončí úkol, kromě "again") nebo alternativa (kontrola, při neúspěchu cena). Vrátí řádky.
func choose(id: String, index: int) -> PackedStringArray:
	again = false
	var entries := _entries(id)
	if index >= entries.size():
		return PackedStringArray()
	var key: String = entries[index][0]
	var o: Dictionary = entries[index][1]
	if o.get("later", false):  # vyptávání: závěr až příště
		return PackedStringArray(o.lines)
	var turn := can_turn_in(id)
	var f := _flags(id)
	if not _can_pay(o.get("cost", {})):
		again = turn
		return PackedStringArray(["QUEST_CANT_PAY"])
	_pay(o.get("cost", {}))
	if o.get("once", false):
		f[key] = true
	if o.has("check"):
		var ok := Hero.roll_check(o.check.stat, o.check.dc, rng)
		if not turn:
			if ok:
				f[key] = true
			else:
				f["tried_" + key] = Day.day
		o = o.success if ok else o.fail
		_pay(o.get("cost", {}))
	var lines := PackedStringArray(o.lines)
	if not turn:
		for k in o.get("set", {}):
			f[k] = o.set[k]
		for item in o.get("give", {}):
			Inventory.add(item, o.give[item], true)
		if o.get("complete", false):
			state[id].progress = QUESTS[id].count
		changed.emit()
		return lines
	if o.get("again", false):
		var bonus: Dictionary = f.get("bonus", {})
		for who in o.get("bonus", {}):
			bonus[who] = bonus.get(who, 0) + o.bonus[who]
		f.bonus = bonus
		f.xp_bonus = f.get("xp_bonus", 0) + o.get("bonus_xp", 0)  # rozhovor navíc: zkušenost se přičte k odměně
		var rest := _entries(id)
		if rest.size() == 1:  # zbývá jen „Pokračovat“: rovnou dokončit
			return lines + _finish(id, f.get("bonus", {}), rest[0][1])
		again = true
		return lines
	var rep: Dictionary = o.get("rep", {}).duplicate()
	for who in f.get("bonus", {}):
		rep[who] = rep.get(who, 0) + f.bonus[who]
	return lines + _finish(id, rep, o)


## Cena volby: zlaťáky a energie se musí mít celé (životy neklesnou pod 1).
func _can_pay(cost: Dictionary) -> bool:
	return Inventory.gold >= cost.get("gold", 0) and Hero.c.energy >= cost.get("energy", 0) \
			and cost.get("items", {}).keys().all(func(i): return Inventory.count(i) >= cost.items[i])


func _pay(cost: Dictionary) -> void:
	if cost.has("gold"):
		Inventory.gold -= cost.gold
		Inventory.changed.emit()
	Hero.c.energy = maxi(0, Hero.c.energy - cost.get("energy", 0))
	Hero.c.hp = maxi(1, Hero.c.hp - cost.get("hp", 0))
	for item in cost.get("items", {}):
		Inventory.remove(item, cost.items[item])
	for who in cost.get("rep", {}):
		Reputation.add(who, cost.rep[who])


## Něco se ve hře stalo (např. "enter_mine"): započítá se aktivním úkolům s tímto cílem.
func report(event: String, amount := 1) -> bool:
	var counted := false
	for id in state:
		var s: Dictionary = state[id]
		if s.status == "active" and QUESTS[id].event == event and s.progress < QUESTS[id].count:
			s.progress = mini(QUESTS[id].count, s.progress + amount)
			counted = true
			if s.progress >= QUESTS[id].count:
				goal_done.emit(id)
			changed.emit()
	return counted


## Text pro ukazatel: aktivní úkoly s průběhem.
func active_text() -> String:
	var out := PackedStringArray()
	var ids := state.keys()
	if ids.has(tracked):  # sledovaný úkol první
		ids.erase(tracked)
		ids.push_front(tracked)
	for id in ids:
		if state[id].status == "active":
			out.append(("%s (%d/%d)" % [tr(QUESTS[id].title), state[id].progress, QUESTS[id].count]) if QUESTS[id].count > 0 else tr(QUESTS[id].title))
	return "\n".join(out)


## Načte stav z uložené hry. Neznámé úkoly a vadné záznamy přeskočí, při vadném formátu vrátí false a nic nezmění.
func load_state(data) -> bool:
	if not data is Dictionary:
		return false
	var loaded := {}
	for id in data:
		var s = data[id]
		if QUESTS.has(id) and s is Dictionary and s.get("status") in ["new", "active", "done"] \
				and (s.get("progress") is float or s.get("progress") is int):
			loaded[id] = {"status": s.status, "progress": int(s.progress), "since": int(s.get("since", 0)), "alt": bool(s.get("alt", false)), "flags": s.get("flags", {}) if s.get("flags") is Dictionary else {}}
	state = loaded
	tracked = ""  # nastaví SaveGame.read z uložené hry
	changed.emit()
	return true


func _needs_met(q: Dictionary, id: String) -> bool:
	var items := _consume(q, id)
	for item in items:
		if Village.total(item) < items[item]:  # v kapitole 2 i z truhly
			return false
	if flag(id, "no_needs"):
		return true
	var n: Dictionary = q.get("needs", {})
	return n.is_empty() or (n.ability in Hero.known() and Hero.c.mana >= n.mana)


## Úkolové předměty hotových úkolů, které úkol spotřebovává, zmizí z batohu, i když se úkol vyřešil bez nich
## (alternativa u Nemocného spoluvězně nechávala bylinku, se kterou nešlo nic dělat). Volá se i po načtení hry.
func drop_leftovers() -> void:
	for id in state:
		if state[id].status == "done":
			for item in QUESTS[id].get("consume", {}):
				if ItemData.ITEMS[item].kind == "quest" and Inventory.count(item) > 0:
					Inventory.remove(item, Inventory.count(item))


## Předměty k odevzdání (alternativa za zlaťáky nebo s kontrolou může některé vynechat nebo snížit).
func _consume(q: Dictionary, id := "") -> Dictionary:
	var f: Dictionary = state.get(id, {}).get("flags", {})
	var out: Dictionary = f.get("consume", q.get("consume", {})).duplicate()
	var skip: Array = f.get("skip", [])
	if state.get(id, {}).get("alt", false):
		skip += q.get("gate", {}).get("gold_alt", {}).get("skip", [])
	for item in out.keys():
		if item in skip:
			out.erase(item)
		else:
			out[item] = int(out[item])  # z uložené hry přijde float
	return out


## Dokončí úkol: odebere předměty a manu, riziko, odměna. Vrátí řádky do dialogu.
func _finish(id: String, extra_rep: Dictionary, choice := {}) -> PackedStringArray:
	if tracked == id:
		tracked = ""  # hotový úkol už šipku nepotřebuje, další nový ji dostane
	var q: Dictionary = QUESTS[id]
	var items := _consume(q, id)
	for item in items:
		Village.take(item, items[item])
	if q.has("needs") and not flag(id, "no_needs"):
		Hero.c.mana -= q.needs.mana
	state[id].status = "done"
	drop_leftovers()
	Sound.sfx("quest_done")
	var out := PackedStringArray()
	if q.has("risk") and rng.randf() < choice.get("risk", q.risk.chance):  # volba může riziko změnit
		Reputation.act(q.risk.action)
		out.append(tr(q.risk.line))
	var reward: Dictionary = choice.get("reward", q.get("reward", {})).duplicate(true)
	if state[id].get("alt", false) and q.gate.gold_alt.has("xp"):
		reward.xp = q.gate.gold_alt.xp  # alternativa za zlaťáky dává méně zkušeností
	if state[id].get("flags", {}).has("xp"):
		reward.xp = int(state[id].flags.xp)  # alternativa s kontrolou může dát jiné zkušenosti
	reward.xp = reward.get("xp", 0) + choice.get("bonus_xp", 0) + int(state[id].get("flags", {}).get("xp_bonus", 0))
	for k in choice.get("set", {}):
		_flags(id)[k] = choice.set[k]  # zapamatuje se pro další kapitolu (například přečtená pečeť)
	var rep: Dictionary = reward.get("rep", {}).duplicate()
	for who in extra_rep:
		rep[who] = rep.get(who, 0) + extra_rep[who]
	reward.rep = rep
	out.append_array(_give_reward(reward))
	if choice.get("shut_market", false):
		_flags(id).market_at = Reputation.inmates + MARKET_REOPEN
	changed.emit()
	return out


## Černý trh je otevřený po úkolu, po donesení balíku strážím až od reputace u vězňů o MARKET_REOPEN vyšší.
func market_open(id: String) -> bool:
	return status(id) == "done" and Reputation.inmates >= int(state[id].get("flags", {}).get("market_at", Reputation.MIN))


## Dá odměnu za úkol a vrátí řádek do dialogu (prázdné pole, když odměna není).
func _give_reward(reward: Dictionary) -> PackedStringArray:
	var parts := PackedStringArray()
	if reward.get("xp", 0) > 0:
		Hero.add_xp(reward.xp)
		parts.append(tr("REWARD_XP") % reward.xp)
	if reward.get("craft_xp", 0) > 0:
		Hero.add_craft_xp(reward.craft_xp)
		parts.append(tr("REWARD_CRAFT_XP") % reward.craft_xp)
	for id in reward.get("unlock", []):
		Hero.unlock(id)
		parts.append(tr("CHAR_LEARNED") % tr(CombatData.ABILITIES[id].name))
	if reward.has("branch"):  # setkání s elementálem otevře větev stromu
		Hero.branches[reward.branch] = Hero.branches.get(reward.branch, 0)
		parts.append(tr("REWARD_BRANCH") % tr("ELEM_" + reward.branch.to_upper()))
	if reward.get("tree", 0) > 0:
		Hero.tree_bonus += reward.tree
		parts.append(tr("REWARD_TREE") % reward.tree)
	if reward.get("dragon", false):
		Hero.dragon = true
		parts.append(tr("REWARD_DRAGON"))
	for id in reward.get("gear", []):
		Gear.give_worn(id)
		parts.append(tr(ItemData.ITEMS[id].name))
	for id in reward.get("items", {}):
		Inventory.add(id, reward.items[id], true)
		parts.append("%s ×%d" % [tr(ItemData.ITEMS[id].name), reward.items[id]])
	if reward.get("gold", 0) > 0:
		Inventory.gold += reward.gold
		Inventory.changed.emit()
		parts.append(tr("REWARD_GOLD") % reward.gold)
	for who in reward.get("rep", {}):
		parts.append(tr("REWARD_REP_" + who.to_upper()) % Reputation.add(who, reward.rep[who]))
	if reward.get("favor", 0) > 0:  # přízeň Svitu za úkoly kněžky
		parts.append(tr("FAVOR_GAIN") % preload("res://scripts/church.gd").gain_favor(reward.favor))
	return PackedStringArray([tr("QUEST_REWARD") % ", ".join(parts)]) if parts else PackedStringArray()


## Co chybí k podmíněnému propuštění (prázdné = hrdina může jít): reputace u stráží a úkoly 1 až 5.
func release_missing() -> PackedStringArray:
	var out := PackedStringArray()
	if Reputation.staff < Reputation.RELEASE_STAFF:
		out.append(tr("RELEASE_NEED_REP") % [Reputation.RELEASE_STAFF, Reputation.staff])
	for id in RELEASE_QUESTS:
		if status(id) != "done":
			out.append(tr("RELEASE_NEED_QUEST") % tr(QUESTS[id].title))
	return out
