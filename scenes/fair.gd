extends Node2D

signal sabotage_result(stopped: bool)

const DialogueBoxScene := preload("res://scenes/components/dialogue_box.tscn")
const BargainScene := preload("res://scenes/components/bargain_minigame.tscn")
const TriggerScene := preload("res://scenes/components/trigger_zone.tscn")

const STALL_W := 320.0
const FEET_Y := 335.0
const COUNTER_TOP := 288.0
const OUR_X := 30.0
const RIVAL_X := 760.0
const BUYER_STAND := Vector2(470, 372)
const SAB_TIME := 3.5

const MINIGAMES := {
	"bargain": {"title": "Торг", "rules": "Ползунок бегает по полосе туда-сюда.\nНажмите «СТОП» (или Space), когда он в зелёной зоне.\nПопали — цена выше на 25%.\nПромах — покупатель уходит, рассудок −10."},
	"change": {"title": "Сдача", "rules": "Покупатель платит крупной купюрой.\nВыберите верную сдачу, пока не вышло время.\nВерно — чаевые, цена +15%.\nОшибка или время вышло — цена −20% и репутация −3."},
	"wrap": {"title": "Упаковка", "rules": "Запомните стрелки и нажимайте их (или WASD) строго по порядку, пока не вышло время.\nВерно — цена +10% и репутация +5.\nОшибка — цена −10% и рассудок −5."}
}

var looks := {}
var player: Player
var rival_view: CharacterView
var buyer_view: CharacterView = null
var our_back: Node2D
var our_front: Node2D
var ui: CanvasLayer
var bubble: Panel
var bubble_label: Label
var mood_label: Label
var _sab_id := 0
var _sab_resolved := false
var _sab_cooldown := 0


func _ready() -> void:
	_setup_looks()
	if Global.selected_items.is_empty():
		for i in Global.items_to_sell:
			Global.selected_items.append(GameData.get_random_item())
	UIHelper.fair_backdrop(self)

	_make_stall(372.0, 0.55, 70.0, Color("3F7FBF"), Color("F2E4C4"), Color("6E5A7A"), "Антиквар", ["clock", "vase"], ["record", "lamp", "teapot"], _random_look())
	_make_stall(580.0, 0.55, 70.0, Color("4F9A4A"), Color("F2E4C4"), Color("7A6A4A"), "Всё для дома", ["iron", "teddy"], ["jar", "sneaker"], _random_look())
	var ours := _make_stall(OUR_X, 1.0, 0.0, Color("C0392B"), Color("F2E4C4"), Color("8B5A33"), "Кладовка", ["jar", "vase", "clock", "record"], ["teddy", "teapot", "lamp", "sneaker"], [])
	our_back = ours["back"]
	our_front = ours["front"]
	var riv := _make_stall(RIVAL_X, 1.0, 0.0, Color("8A2F3C"), Color("D9A23C"), Color("5E2A32"), "Всё новое!", ["iron", "sneaker", "vase", "jar"], ["clock", "record", "lamp", "teddy"], [Color("2B2B2B"), Color("F2C9A0"), Color("8A2F3C"), Color("3A1A20"), 0, Color("D9A23C")])
	rival_view = riv["seller"]

	player = Player.new()
	player.position = Vector2(OUR_X + STALL_W / 2.0, FEET_Y)
	player.z_index = 1
	add_child(player)
	player.can_move = false
	player.view.scale = Vector2(2, 2)
	player.view.set_facing("right")

	_spawn_crowd()

	ui = CanvasLayer.new()
	ui.layer = 10
	add_child(ui)
	add_child(Hud.new())
	_build_bubble()

	if ResourceLoader.exists("res://assets/audio/music_fair.ogg"):
		var music := AudioStreamPlayer.new()
		music.stream = load("res://assets/audio/music_fair.ogg")
		music.volume_db = -8.0
		add_child(music)
		music.play()

	_update_mood()
	_next_buyer()


func _setup_looks() -> void:
	looks = {
		"old_woman": [Color("C8C8C8"), Color("F2C9A0"), Color("8A5A6B"), Color("4A3A44"), 2, Color(0, 0, 0, 0)],
		"secret": [Color("2B2B2B"), Color("F2C9A0"), Color("5A5A4A"), Color("2B2B2B"), 0, Color("4A4A3A")],
		"rival_agent": [Color("B5542C"), Color("F7DCC2"), Color("8A2F3C"), Color("3A1A20"), 0, Color(0, 0, 0, 0)],
		"thief": [Color("1E1A1A"), Color("D9A06F"), Color("2B2B2B"), Color("1E1E1E"), 0, Color("2B2B2B")],
		"collector": [Color("C9A66B"), Color("F2C9A0"), Color("6E8B4E"), Color("3E4A63"), 0, Color(0, 0, 0, 0)],
		"skeptic": [Color("6B4A32"), Color("A9714B"), Color("7A6A4A"), Color("3E3A32"), 0, Color(0, 0, 0, 0)]
	}


func _random_look() -> Array:
	var ci := Global.rng.randi_range(0, Global.clothes_top.size() - 1)
	return [
		Global.hair_colors[Global.rng.randi_range(0, Global.hair_colors.size() - 1)],
		Global.skin_colors[Global.rng.randi_range(0, Global.skin_colors.size() - 1)],
		Global.clothes_top[ci],
		Global.clothes_pants[(ci + 2) % Global.clothes_pants.size()],
		Global.rng.randi_range(0, 2),
		Color(0, 0, 0, 0)]


func _make_stall(x: float, s: float, y_off: float, cloth_a: Color, cloth_b: Color, wood: Color, title: String, back_goods: Array, front_goods: Array, seller_look: Array) -> Dictionary:
	var root := Node2D.new()
	root.position = Vector2(x, y_off)
	root.scale = Vector2(s, s)
	add_child(root)
	var back := Node2D.new()
	root.add_child(back)
	_stall_back(back, cloth_a, cloth_b, wood, title, back_goods)
	var seller: CharacterView = null
	if not seller_look.is_empty():
		seller = CharacterView.new()
		seller.position = Vector2(STALL_W / 2.0, FEET_Y)
		seller.scale = Vector2(2, 2)
		seller.z_index = 1
		seller.set_look(seller_look[0], seller_look[1], seller_look[2], seller_look[3], seller_look[4], seller_look[5])
		root.add_child(seller)
	var front := Node2D.new()
	front.z_index = 2
	root.add_child(front)
	_stall_front(front, wood, front_goods)
	return {"root": root, "back": back, "front": front, "seller": seller}


func _stall_back(p: Node2D, cloth_a: Color, cloth_b: Color, wood: Color, title: String, goods: Array) -> void:
	var dark := Color("2E1A0E")
	UIHelper.prop(p, "", Vector2(10, 190), Vector2(STALL_W - 20, 100), wood.darkened(0.4))
	UIHelper.prop(p, "", Vector2(10, 236), Vector2(STALL_W - 20, 6), wood.lightened(0.1))
	var gx := [44.0, 92.0, 228.0, 276.0]
	for i in mini(goods.size(), gx.size()):
		var g := JunkArt.make(str(goods[i]))
		g.position = Vector2(gx[i], 236)
		g.scale = Vector2(1.6, 1.6)
		p.add_child(g)
	for px in [0.0, STALL_W - 12.0]:
		UIHelper.prop(p, "", Vector2(px - 1, 149), Vector2(14, 202), dark)
		UIHelper.prop(p, "", Vector2(px, 150), Vector2(12, 200), wood)
	var count := 8
	var sw := STALL_W / count
	for i in count:
		var c := cloth_a if i % 2 == 0 else cloth_b
		UIHelper.prop(p, "", Vector2(i * sw, 156), Vector2(sw, 36), c)
		var tri := Polygon2D.new()
		tri.polygon = PackedVector2Array([Vector2(i * sw, 192), Vector2((i + 1) * sw, 192), Vector2((i + 0.5) * sw, 208)])
		tri.color = c
		p.add_child(tri)
	UIHelper.prop(p, "", Vector2(-6, 150), Vector2(STALL_W + 12, 8), dark)
	var sx := STALL_W / 2.0 - 70.0
	UIHelper.prop(p, "", Vector2(sx + 22, 146), Vector2(3, 5), dark)
	UIHelper.prop(p, "", Vector2(sx + 115, 146), Vector2(3, 5), dark)
	UIHelper.prop(p, "", Vector2(sx - 2, 120), Vector2(144, 30), dark)
	UIHelper.prop(p, "", Vector2(sx, 122), Vector2(140, 26), wood.lightened(0.1))
	var tl := UIHelper.label(title, 18, Color("FFF2C4"))
	tl.position = Vector2(sx, 122)
	tl.size = Vector2(140, 26)
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	p.add_child(tl)


func _stall_front(p: Node2D, wood: Color, goods: Array) -> void:
	var dark := Color("2E1A0E")
	UIHelper.prop(p, "", Vector2(-8, COUNTER_TOP - 2), Vector2(STALL_W + 16, 16), dark)
	UIHelper.prop(p, "", Vector2(-6, COUNTER_TOP), Vector2(STALL_W + 12, 12), wood.lightened(0.2))
	UIHelper.prop(p, "", Vector2(-1, COUNTER_TOP + 12), Vector2(STALL_W + 2, 52), dark)
	UIHelper.prop(p, "", Vector2(0, COUNTER_TOP + 12), Vector2(STALL_W, 50), wood)
	for i in range(1, 8):
		UIHelper.prop(p, "", Vector2(i * 40.0, COUNTER_TOP + 12), Vector2(2, 50), wood.darkened(0.3))
	UIHelper.prop(p, "", Vector2(0, COUNTER_TOP + 56), Vector2(STALL_W, 6), wood.darkened(0.25))
	var gx := [50.0, 110.0, 250.0, 290.0]
	for i in mini(goods.size(), gx.size()):
		var g := JunkArt.make(str(goods[i]))
		g.position = Vector2(gx[i], COUNTER_TOP)
		g.scale = Vector2(1.6, 1.6)
		p.add_child(g)


func _spawn_npc(pos: Vector2, s: float, walking: bool = false, facing: String = "up") -> CharacterView:
	var l := _random_look()
	var v := CharacterView.new()
	v.set_look(l[0], l[1], l[2], l[3], l[4], l[5])
	v.position = pos
	v.scale = Vector2(s, s)
	v.z_index = 3
	v.walking = walking
	v.set_facing(facing)
	add_child(v)
	return v


func _spawn_walker(start: Vector2, end_x: float, s: float, secs: float) -> void:
	var going_right := end_x > start.x
	var v := _spawn_npc(start, s, true, "right" if going_right else "left")
	var tw := create_tween().set_loops()
	tw.tween_property(v, "position:x", end_x, secs)
	tw.tween_callback(v.set_facing.bind("left" if going_right else "right"))
	tw.tween_property(v, "position:x", start.x, secs)
	tw.tween_callback(v.set_facing.bind("right" if going_right else "left"))


func _spawn_crowd() -> void:
	var spots := [
		[95, 378, "up"], [150, 382, "up"], [262, 380, "right"],
		[805, 378, "up"], [985, 382, "up"], [1050, 374, "left"],
		[412, 318, "up"], [520, 322, "up"], [640, 318, "up"], [712, 324, "left"]]
	for sp in spots:
		_spawn_npc(Vector2(sp[0], sp[1]), 2.0 if sp[1] > 340 else 1.5, false, sp[2])
	_spawn_walker(Vector2(420, 345), 700.0, 1.6, 9.0)
	_spawn_walker(Vector2(1100, 352), 820.0, 1.8, 7.0)
	_spawn_walker(Vector2(60, 395), 300.0, 2.0, 6.0)


func _build_bubble() -> void:
	bubble = UIHelper.panel(Color(1, 1, 1, 0.95))
	bubble.position = Vector2(740, 62)
	bubble.size = Vector2(360, 54)
	bubble.modulate.a = 0.0
	ui.add_child(bubble)
	bubble_label = UIHelper.label("", 18, Color("3A1A20"))
	bubble_label.position = Vector2(12, 6)
	bubble_label.size = Vector2(336, 44)
	bubble_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble.add_child(bubble_label)
	mood_label = UIHelper.label("", 16, Color("FFF2C4"))
	mood_label.position = Vector2(800, 352)
	mood_label.add_theme_constant_override("outline_size", 5)
	mood_label.add_theme_color_override("font_outline_color", Color.BLACK)
	ui.add_child(mood_label)


func _rival_say(trigger: String) -> void:
	var line := GameData.get_rival_line(trigger)
	if line == "":
		return
	bubble_label.text = line
	bubble.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(bubble, "modulate:a", 1.0, 0.25)
	tw.tween_interval(2.5)
	tw.tween_property(bubble, "modulate:a", 0.0, 0.4)


func _update_mood() -> void:
	var m := Global.rival_mood
	var text := "спокоен"
	if m <= -3:
		text = "ликует"
	elif m < 0:
		text = "доволен"
	elif m >= 3:
		text = "в бешенстве"
	elif m > 0:
		text = "злится"
	mood_label.text = "Конкурент: " + text
	mood_label.add_theme_color_override("font_color", Color("FF6A5A") if m >= 3 else Color("FFF2C4"))


func _next_buyer() -> void:
	if Global.sold_today >= Global.items_to_sell or Global.selected_items.is_empty():
		_finish_day()
		return
	await get_tree().create_timer(1.2).timeout
	if not is_inside_tree():
		return
	var raging := Global.rival_mood >= 3
	if _sab_cooldown > 0:
		_sab_cooldown -= 1
	elif raging and Global.rng.randf() < 0.6:
		await _rival_sabotage()
		if not is_inside_tree():
			return
	var buyer := GameData.get_random_buyer()
	Global.current_buyer = buyer
	Global.buyers_served += 1
	_spawn_buyer(buyer)
	if raging:
		if Global.rng.randf() < 0.7:
			_rival_say("rage")
	elif Global.rng.randf() < 0.4:
		_rival_say("entry")
	elif Global.rng.randf() < 0.3:
		_rival_say("taunt")
	var tw := create_tween()
	tw.tween_property(buyer_view, "position", BUYER_STAND, Global.buyer_walk_time)
	await tw.finished
	if not is_inside_tree():
		return
	_start_dialogue(buyer)


func _spawn_buyer(buyer: Dictionary) -> void:
	buyer_view = CharacterView.new()
	var l: Array = looks.get(buyer["type"], looks["skeptic"])
	buyer_view.set_look(l[0], l[1], l[2], l[3], l[4], l[5])
	buyer_view.position = Vector2(1220, BUYER_STAND.y)
	buyer_view.scale = Vector2(2, 2)
	buyer_view.z_index = 3
	buyer_view.set_facing("left")
	buyer_view.walking = true
	add_child(buyer_view)


func _start_dialogue(buyer: Dictionary) -> void:
	buyer_view.walking = false
	var item: Dictionary = Global.selected_items.pop_front()
	var box = DialogueBoxScene.instantiate()
	ui.add_child(box)
	box.finished.connect(_on_dialogue_finished)
	box.start(buyer, item)


func _on_dialogue_finished(result: Dictionary) -> void:
	var item: Dictionary = result["item"]
	var sold: bool = result["sold"]
	var price: int = result["price"]
	var good: bool = result["good_deal"]
	var thief_fled: bool = result["buyer"]["type"] == "thief" and not sold
	if sold and Global.buyers_served % 3 == 0:
		var kinds := ["bargain", "change", "wrap"]
		var kind: String = kinds[Global.rng.randi_range(0, kinds.size() - 1)]
		var success: bool = await _run_minigame(kind)
		if not is_inside_tree():
			return
		var out := _minigame_outcome(kind, success, price)
		sold = out["sold"]
		price = out["price"]
	if sold:
		_complete_sale(price, item, good)
	else:
		Global.selected_items.append(item)
		Global.play_sound("fail")
		Global.rival_mood = clampi(Global.rival_mood - 1, -5, 5)
		_float_text("Сделка сорвана", Vector2(420, 250), Color("FF8A7A"))
		_rival_say("fail")
		_update_mood()
	_buyer_leaves(thief_fled)
	_next_buyer()


func _run_minigame(kind: String) -> bool:
	var info: Dictionary = MINIGAMES[kind]
	var intro := MinigameIntro.new()
	intro.setup(info["title"], info["rules"])
	ui.add_child(intro)
	await intro.confirmed
	var mg
	match kind:
		"bargain":
			mg = BargainScene.instantiate()
		"change":
			mg = ChangeMinigame.new()
		_:
			mg = WrapMinigame.new()
	ui.add_child(mg)
	var success: bool = await mg.finished
	return success


func _minigame_outcome(kind: String, success: bool, price: int) -> Dictionary:
	match kind:
		"bargain":
			if success:
				return {"sold": true, "price": int(price * 1.25)}
			Global.change_stat("sanity", -10)
			return {"sold": false, "price": 0}
		"change":
			if success:
				return {"sold": true, "price": int(price * 1.15)}
			Global.change_stat("reputation", -3)
			return {"sold": true, "price": int(price * 0.8)}
		_:
			if success:
				Global.change_stat("reputation", 5)
				return {"sold": true, "price": int(price * 1.1)}
			Global.change_stat("sanity", -5)
			return {"sold": true, "price": int(price * 0.9)}


func _complete_sale(price: int, item: Dictionary, good: bool) -> void:
	Global.add_money(price)
	Global.sold_today += 1
	Global.lock_item(str(item["id"]))
	var delta := -Global.sale_stamina_cost(item)
	if good:
		delta += Global.GOOD_DEAL_STAMINA
	Global.change_stat("stamina", delta)
	var rep := int(item.get("rep_bonus", 0))
	if rep != 0:
		Global.change_stat("reputation", rep)
	Global.play_sound("sale")
	_float_text("+%d руб." % price, Vector2(420, 250), Color("F2C25A"))
	if good:
		_float_text("Хорошая сделка! +%d выносливости" % Global.GOOD_DEAL_STAMINA, Vector2(380, 290), Color("9BE08A"))
	Global.rival_mood = clampi(Global.rival_mood + 1, -5, 5)
	_rival_say("sale")
	_update_mood()


func _buyer_leaves(fast: bool) -> void:
	var leaving := buyer_view
	buyer_view = null
	leaving.set_facing("right")
	leaving.walking = true
	var tw := create_tween()
	tw.tween_property(leaving, "position:x", 1250.0, 0.8 if fast else 2.0)
	tw.tween_callback(leaving.queue_free)


func _rival_sabotage() -> void:
	_sab_cooldown = 2
	_sab_id += 1
	_sab_resolved = false
	var my_id := _sab_id
	var home := rival_view.global_position
	rival_view.z_index = 3
	rival_view.set_facing("left")
	rival_view.walking = true
	_rival_say("sabotage_start")
	_banner("Конкурент в бешенстве бежит ломать вашу лавку!")
	var tw := create_tween()
	tw.tween_property(rival_view, "global_position", Vector2(OUR_X + STALL_W + 40.0, 360.0), 2.0)
	await tw.finished
	if not is_inside_tree():
		return
	rival_view.walking = false
	var btn := Button.new()
	btn.text = "Жулик, Или ломай свою лавку!!!"
	btn.position = Vector2(226, 235)
	btn.size = Vector2(700, 72)
	UIHelper.style_button(btn, Color("B03A2E"), 28)
	btn.pressed.connect(_resolve_sabotage.bind(true, my_id))
	ui.add_child(btn)
	var bar := ProgressBar.new()
	bar.position = Vector2(226, 314)
	bar.size = Vector2(700, 14)
	bar.show_percentage = false
	bar.max_value = 100
	bar.value = 100
	ui.add_child(bar)
	create_tween().tween_property(bar, "value", 0.0, SAB_TIME)
	get_tree().create_timer(SAB_TIME).timeout.connect(_resolve_sabotage.bind(false, my_id))
	var stopped: bool = await sabotage_result
	if not is_inside_tree():
		return
	btn.queue_free()
	bar.queue_free()
	if stopped:
		_rival_say("sabotage_stopped")
		Global.rival_mood = 0
		Global.change_stat("reputation", 3)
		_float_text("Конкурент отступил! Репутация +3", Vector2(380, 250), Color("9BE08A"))
	else:
		_rival_say("sabotage_done")
		var lost := mini(Global.money, 150 + 50 * Global.day)
		Global.money -= lost
		Global.change_stat("sanity", -10)
		Global.rival_mood = 1
		_shake_stall()
		_float_text("Лавку сломали: −%d руб., рассудок −10" % lost, Vector2(340, 250), Color("FF8A7A"))
		await get_tree().create_timer(1.0).timeout
		if not is_inside_tree():
			return
	rival_view.set_facing("right")
	rival_view.walking = true
	var back_tw := create_tween()
	back_tw.tween_property(rival_view, "global_position", home, 2.0)
	await back_tw.finished
	if not is_inside_tree():
		return
	rival_view.walking = false
	rival_view.z_index = 1
	rival_view.set_facing("down")
	_update_mood()


func _resolve_sabotage(stopped: bool, id: int) -> void:
	if id != _sab_id or _sab_resolved:
		return
	_sab_resolved = true
	sabotage_result.emit(stopped)


func _shake_stall() -> void:
	Global.play_sound("fail")
	var tw := create_tween()
	for i in 8:
		var dx := 7.0 if i % 2 == 0 else -7.0
		tw.tween_property(our_front, "position:x", dx, 0.05)
		tw.parallel().tween_property(our_back, "position:x", dx, 0.05)
	tw.tween_property(our_front, "position:x", 0.0, 0.05)
	tw.parallel().tween_property(our_back, "position:x", 0.0, 0.05)


func _banner(text: String) -> void:
	var l := UIHelper.label(text, 26, Color("FF8A7A"))
	l.position = Vector2(176, 150)
	l.size = Vector2(800, 40)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_constant_override("outline_size", 7)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	ui.add_child(l)
	var tw := create_tween()
	tw.tween_interval(2.2)
	tw.tween_property(l, "modulate:a", 0.0, 0.5)
	tw.tween_callback(l.queue_free)


func _float_text(text: String, pos: Vector2, color: Color) -> void:
	var l := UIHelper.label(text, 26, color)
	l.position = pos
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	ui.add_child(l)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", pos.y - 60.0, 1.4)
	tw.tween_property(l, "modulate:a", 0.0, 1.4)
	tw.chain().tween_callback(l.queue_free)


func _finish_day() -> void:
	var reached := Global.earned_today >= Global.money_goal
	var text := "День %d завершён!\nВыручка: %d из %d руб." % [Global.day, Global.earned_today, Global.money_goal]
	if not reached:
		text += "\nЦель не выполнена: репутация упадёт на 10."
	text += "\nПроданные вещи вернутся в кладовку через 2–3 дня.\nИдите к двери внизу — «Следующий день»."
	var banner := UIHelper.label(text, 26, Color("FFF2C4"))
	banner.position = Vector2(176, 70)
	banner.size = Vector2(800, 170)
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.add_theme_constant_override("outline_size", 8)
	banner.add_theme_color_override("font_outline_color", Color.BLACK)
	ui.add_child(banner)
	player.z_index = 3
	player.can_move = true
	var door: TriggerZone = TriggerScene.instantiate()
	door.title = "Следующий день"
	door.position = Vector2(1000, 520)
	add_child(door)
	door.interacted.connect(_on_next_day)


func _on_next_day() -> void:
	if Global.earned_today < Global.money_goal:
		Global.change_stat("reputation", -10)
	Global.next_day()
	get_tree().change_scene_to_file("res://scenes/closet.tscn")


func _physics_process(_delta: float) -> void:
	player.position = player.position.clamp(Vector2(30, 330), Vector2(1120, 625))