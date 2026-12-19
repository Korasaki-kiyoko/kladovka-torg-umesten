extends Node

var items: Array = []
var buyers: Array = []
var dialogues: Dictionary = {}
var templates: Dictionary = {}
var rivals: Array = []


func _ready() -> void:
	items = ItemLoader.load_items()
	buyers = ItemLoader.load_buyers()
	dialogues = ItemLoader.load_dialogues()
	templates = ItemLoader.load_templates()
	rivals = ItemLoader.load_rivals()


func get_item(id: String) -> Dictionary:
	for it in items:
		if it["id"] == id:
			return it
	return {}


# Вещи, которые сейчас не скрыты после продажи (если вдруг пусто — показываем все)
func available_items() -> Array:
	var out := items.filter(func(it): return Global.is_available(str(it["id"])))
	if out.is_empty():
		return items
	return out


func get_random_item() -> Dictionary:
	var pool := available_items()
	if pool.is_empty():
		return {}
	return pool[Global.rng.randi_range(0, pool.size() - 1)]


# Вор появляется с шансом Global.thief_chance, остальные — равновероятно
func get_random_buyer() -> Dictionary:
	if buyers.is_empty():
		return {}
	var thieves := buyers.filter(func(b): return b["type"] == "thief")
	var others := buyers.filter(func(b): return b["type"] != "thief")
	if not thieves.is_empty() and Global.rng.randf() < Global.thief_chance:
		return thieves[0]
	if others.is_empty():
		return buyers[0]
	return others[Global.rng.randi_range(0, others.size() - 1)]


func get_dialogue(item_id: String) -> Array:
	return dialogues.get(item_id, [])


func get_rival_line(trigger: String) -> String:
	var lines := rivals.filter(func(r): return r["trigger"] == trigger)
	if lines.is_empty():
		return ""
	return str(lines[Global.rng.randi_range(0, lines.size() - 1)]["text"])


# Собирает вопросы из шаблонов под данные конкретной вещи
func build_generic(item: Dictionary) -> Array:
	var out: Array = []
	var replies: Dictionary = templates.get("replies", {})
	if replies.is_empty():
		return out
	for t in templates.get("questions", []):
		out.append({"question": _fill(_pick(t["question"]), item), "answers": [
			_answer(_fill(_pick(t["correct"]), item), "correct", _pick(replies["good"])),
			_answer(_fill(_pick(t["wrong"]), item), "wrong", _pick(replies["bad"])),
			_answer(_fill(_pick(t["neutral"]), item), "neutral", _pick(replies["neutral"]))]})
	return out


func _answer(text: String, kind: String, reply: String) -> Dictionary:
	var deltas := {
		"correct": {"stamina": 0, "sanity": 0, "reputation": 10},
		"wrong": {"stamina": 0, "sanity": -20, "reputation": -5},
		"neutral": {"stamina": 0, "sanity": 0, "reputation": 0}}
	var mods := {"correct": 1.2, "wrong": 0.5, "neutral": 1.0}
	return {"text": text, "type": kind, "stat_delta": deltas[kind], "price_mod": mods[kind], "reply": reply}


func _pick(arr: Array) -> String:
	return str(arr[Global.rng.randi_range(0, arr.size() - 1)])


func _fill(text: String, item: Dictionary) -> String:
	var t := text.replace("{age}", _years(int(item.get("age", 1))))
	t = t.replace("{origin}", str(item.get("origin", "лежит у меня давно")))
	t = t.replace("{flaw}", str(item.get("flaw", "мелкие следы времени")))
	t = t.replace("{feature}", str(item.get("feature", "вещь надёжная")))
	t = t.replace("{condition10}", str(int(round(float(item.get("condition", 50)) / 10.0))))
	return t


func _years(n: int) -> String:
	var m100 := n % 100
	var m10 := n % 10
	if m100 >= 11 and m100 <= 14:
		return "%d лет" % n
	if m10 == 1:
		return "%d год" % n
	if m10 >= 2 and m10 <= 4:
		return "%d года" % n
	return "%d лет" % n