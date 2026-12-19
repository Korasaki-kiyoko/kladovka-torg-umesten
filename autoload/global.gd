extends Node

signal stats_changed
signal day_changed(day)
signal game_over(reason)

const GOOD_DEAL_STAMINA := 20  # бонус выносливости за хорошую сделку

var stamina := 100       # Выносливость 0..100
var sanity := 100        # Рассудок 0..100
var reputation := 0      # Репутация -100..100
var money := 0           # Деньги
var day := 1
var items_to_sell := 1   # цель дня (кол-во вещей)
var money_goal := 500    # цель дня (сумма)
var sold_today := 0
var earned_today := 0
var buyers_served := 0   # сколько покупателей подошло сегодня
var thief_chance := 0.1  # шанс появления вора
var buyer_walk_time := 3.0
var current_buyer: Dictionary = {}
var selected_items: Array = []
var locked_until := {}   # id вещи -> день, с которого она снова доступна
var rival_mood := 0      # отношение конкурента -5..5
var is_over := false
var over_reason := ""

# Выбор внешности: индексы в палитрах ниже
var player_colors := {"hair": 0, "skin": 1, "clothes": 0, "style": 1}
var hair_colors: Array = [Color("6B4A32"), Color("1E1A1A"), Color("C9A66B"), Color("B5542C"), Color("C8C8C8"), Color("E58AB0")]
var skin_colors: Array = [Color("F7DCC2"), Color("F2C9A0"), Color("D9A06F"), Color("A9714B"), Color("6B4332")]
var clothes_top: Array = [Color("C9C9C9"), Color("5B7FB5"), Color("6E8B4E"), Color("8A2F3C"), Color("D8C7A0")]
var clothes_pants: Array = [Color("7A9CC6"), Color("3E4A63"), Color("5A4A36"), Color("2B2B2B"), Color("8C7B66")]

var rng := RandomNumberGenerator.new()


func _ready() -> void:
	rng.randomize()
	_setup_input()


# Добавляем WASD и клавишу E, чтобы не настраивать InputMap вручную
func _setup_input() -> void:
	var extra := {"ui_left": KEY_A, "ui_right": KEY_D, "ui_up": KEY_W, "ui_down": KEY_S, "interact": KEY_E}
	for action in extra:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		var ev := InputEventKey.new()
		ev.physical_keycode = extra[action]
		InputMap.action_add_event(action, ev)


func change_stat(stat: String, delta: int) -> void:
	match stat:
		"stamina":
			stamina = clampi(stamina + delta, 0, 100)
		"sanity":
			sanity = clampi(sanity + delta, 0, 100)
		"reputation":
			reputation = clampi(reputation + delta, -100, 100)
	stats_changed.emit()
	check_game_over()


func add_money(v: int) -> void:
	money += v
	earned_today += v
	stats_changed.emit()


# Сколько выносливости уходит на продажу вещи: 10 / 15 / 20 по весу
func sale_stamina_cost(item: Dictionary) -> int:
	return 5 + 5 * int(item.get("weight", 1))


# Проданная в день D вещь скрыта в дни D+1 ... D+k (k = 2 или 3)
func lock_item(id: String) -> void:
	locked_until[id] = day + rng.randi_range(2, 3) + 1


func is_available(id: String) -> bool:
	return day >= int(locked_until.get(id, 0))


func check_game_over() -> void:
	if sanity <= 0:
		_trigger_over("sanity")
	elif stamina <= 0:
		_trigger_over("stamina")


func _trigger_over(reason: String) -> void:
	if is_over:
		return
	is_over = true
	over_reason = reason
	game_over.emit(reason)
	get_tree().call_deferred("change_scene_to_file", "res://scenes/game_over.tscn")


func next_day() -> void:
	day += 1
	sold_today = 0
	earned_today = 0
	buyers_served = 0
	var g := DayGenerator.new()
	g.generate(day)
	day_changed.emit(day)
	stats_changed.emit()


func reset() -> void:
	stamina = 100
	sanity = 100
	reputation = 0
	money = 0
	day = 1
	sold_today = 0
	earned_today = 0
	buyers_served = 0
	rival_mood = 0
	is_over = false
	over_reason = ""
	selected_items = []
	locked_until = {}
	var g := DayGenerator.new()
	g.generate(1)
	stats_changed.emit()
	day_changed.emit(day)


# Перемешивание через наш RandomNumberGenerator
func shuffled(arr: Array) -> Array:
	var a := arr.duplicate(true)
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = a[i]
		a[i] = a[j]
		a[j] = t
	return a


func apply_player_look(view: CharacterView) -> void:
	var c := player_colors
	view.set_look(hair_colors[c["hair"]], skin_colors[c["skin"]], clothes_top[c["clothes"]], clothes_pants[c["clothes"]], c["style"])


# Проигрывает звук, если файл лежит в res://assets/audio/
func play_sound(sound_name: String) -> void:
	var path := "res://assets/audio/%s.wav" % sound_name
	if not ResourceLoader.exists(path):
		return
	var p := AudioStreamPlayer.new()
	p.stream = load(path)
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()