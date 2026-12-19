class_name DialogueSystem
extends RefCounted

const SANITY_RESTORE := 10

var buyer: Dictionary = {}
var item: Dictionary = {}
var questions: Array = []
var shuffled_answers: Array = []
var index := 0
var price_mod := 1.0
var wrong := false
var correct_count := 0


func begin(b: Dictionary, it: Dictionary) -> void:
	buyer = b
	item = it
	index = 0
	price_mod = 1.0
	wrong = false
	correct_count = 0
	var pool: Array = GameData.get_dialogue(str(item["id"])).duplicate(true)
	pool.append_array(GameData.build_generic(item))
	pool = Global.shuffled(pool)
	if pool.is_empty():
		pool = [_default_question()]
	questions = pool.slice(0, mini(_question_count(), pool.size()))
	_prepare_answers()


func _question_count() -> int:
	var n := 1
	if Global.day >= 2 and Global.day < 5:
		n = 2
	return mini(n, int(buyer.get("patience", 1)))


func _default_question() -> Dictionary:
	return {"question": "Сколько просите?", "answers": [
		{"text": "Цена честная, вещь хорошая", "type": "correct", "stat_delta": {"stamina": 0, "sanity": 0, "reputation": 10}, "price_mod": 1.2, "reply": "Убедили."},
		{"text": "Это бесценный раритет!", "type": "wrong", "stat_delta": {"stamina": 0, "sanity": -20, "reputation": -5}, "price_mod": 0.5, "reply": "Не верю."},
		{"text": "Как договоримся", "type": "neutral", "stat_delta": {"stamina": 0, "sanity": 0, "reputation": 0}, "price_mod": 1.0, "reply": "Ладно."}]}


func _prepare_answers() -> void:
	shuffled_answers = Global.shuffled(questions[index]["answers"])


func current_question() -> Dictionary:
	return questions[index]


func answer(idx: int) -> Dictionary:
	var a: Dictionary = shuffled_answers[idx]
	var kind: String = a.get("type", "neutral")
	var delta: Dictionary = a.get("stat_delta", {})
	var rep := int(delta.get("reputation", 0))
	if buyer.get("type", "") == "secret":
		rep *= 2
	var sanity_delta := int(delta.get("sanity", 0))
	if kind == "correct":
		sanity_delta += SANITY_RESTORE
	elif kind == "wrong":
		sanity_delta -= int(item.get("risk", 0)) * 5
	Global.change_stat("reputation", rep)
	Global.change_stat("sanity", sanity_delta)
	Global.change_stat("stamina", int(delta.get("stamina", 0)))
	price_mod *= float(a.get("price_mod", 1.0))
	if kind == "wrong":
		wrong = true
		if buyer.get("type", "") == "thief":
			Global.money = maxi(0, Global.money - int(float(item["base_price"]) * 0.5))
			Global.stats_changed.emit()
	elif kind == "correct":
		correct_count += 1
	elif kind == "neutral" and buyer.get("type", "") == "skeptic":
		price_mod *= 1.1
	index += 1
	var ended := wrong or index >= questions.size()
	if not ended:
		_prepare_answers()
	var reaction := ""
	if ended:
		var key := "neutral"
		if wrong:
			key = "bad"
		elif correct_count > 0:
			key = "good"
		reaction = str(buyer.get("reaction_" + key, ""))
	return {"reply": str(a.get("reply", "")), "type": kind, "ended": ended, "reaction": reaction}


func result() -> Dictionary:
	var mod := price_mod
	if buyer.get("type", "") == "collector" and int(item["rarity"]) >= 4:
		mod += 0.3
	var price := float(item["base_price"]) * mod
	price *= 1.0 + Global.reputation / 400.0
	if wrong:
		price = 0.0
	var good := (not wrong) and correct_count >= questions.size()
	return {"sold": not wrong, "price": int(price), "item": item, "buyer": buyer, "good_deal": good}