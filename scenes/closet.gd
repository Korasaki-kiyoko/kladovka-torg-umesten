extends Node2D

const TriggerScene := preload("res://scenes/components/trigger_zone.tscn")

var player: Player
var door: TriggerZone
var ui: CanvasLayer
var hint: Label
var panel: Panel
var counter_label: Label
var info_label: Label
var hidden_label: Label
var go_button: Button
var item_buttons := {}
var chosen: Array = []
var available: Array = []
var required := 1
var in_junk_zone := false


func _ready() -> void:
	available = GameData.available_items()
	required = mini(Global.items_to_sell, available.size())
	Global.items_to_sell = required
	Global.selected_items = []

	var bg_path := "res://assets/sprites/closet/background.png"
	UIHelper.prop(self, bg_path, Vector2.ZERO, Vector2(1152, 648), Color("6B5440"))
	if not ResourceLoader.exists(bg_path):
		UIHelper.prop(self, "", Vector2(0, 360), Vector2(1152, 288), Color("4A382A"))
	_build_wardrobe()
	_build_pile()

	var zone := Area2D.new()
	zone.position = Vector2(270, 470)
	var zs := CollisionShape2D.new()
	var zr := RectangleShape2D.new()
	zr.size = Vector2(440, 150)
	zs.shape = zr
	zone.add_child(zs)
	zone.body_entered.connect(_on_zone_entered)
	zone.body_exited.connect(_on_zone_exited)
	add_child(zone)

	door = TriggerScene.instantiate()
	door.target_scene = "res://scenes/fair.tscn"
	door.title = "На ярмарку"
	door.position = Vector2(1090, 470)
	add_child(door)
	door.set_enabled(false)
	door.blocked.connect(_on_door_blocked)

	player = Player.new()
	player.position = Vector2(600, 520)
	add_child(player)
	player.interacted.connect(_on_interact)

	ui = CanvasLayer.new()
	ui.layer = 10
	add_child(ui)
	add_child(Hud.new())
	hint = UIHelper.label("", 22, Color("FFF2C4"))
	hint.position = Vector2(176, 600)
	hint.size = Vector2(800, 30)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_constant_override("outline_size", 6)
	hint.add_theme_color_override("font_outline_color", Color.BLACK)
	ui.add_child(hint)
	_build_panel()
	_update_selection()


func _add_wall(pos: Vector2, size: Vector2) -> void:
	var wall := StaticBody2D.new()
	wall.position = pos
	var cs := CollisionShape2D.new()
	var rs := RectangleShape2D.new()
	rs.size = size
	cs.shape = rs
	wall.add_child(cs)
	add_child(wall)


func _build_wardrobe() -> void:
	var path := "res://assets/sprites/closet/wardrobe.png"
	if ResourceLoader.exists(path):
		UIHelper.prop(self, path, Vector2(820, 230), Vector2(120, 165), Color.WHITE)
	else:
		UIHelper.shadow(self, Vector2(880, 396), 70, 7)
		var w := JunkArt.wardrobe()
		w.position = Vector2(880, 395)
		add_child(w)
	_add_wall(Vector2(880, 388), Vector2(120, 14))


func _build_pile() -> void:
	var path := "res://assets/sprites/closet/junk_pile.png"
	if ResourceLoader.exists(path):
		UIHelper.prop(self, path, Vector2(110, 230), Vector2(300, 230), Color.WHITE)
	else:
		UIHelper.shadow(self, Vector2(270, 454), 180, 12)
		var pile := JunkArt.pile()
		pile.position = Vector2(270, 452)
		pile.scale = Vector2(2.6, 2.6)
		add_child(pile)
	var jl := UIHelper.label("Куча хлама", 18, Color.WHITE)
	jl.position = Vector2(215, 170)
	add_child(jl)
	_add_wall(Vector2(270, 438), Vector2(280, 28))


func _build_panel() -> void:
	panel = UIHelper.panel(Color(0.16, 0.12, 0.09, 0.97))
	panel.position = Vector2(136, 70)
	panel.size = Vector2(880, 515)
	panel.visible = false
	ui.add_child(panel)
	var title := UIHelper.label("Куча хлама — выберите вещи для ярмарки", 24, Color("F2C25A"))
	title.position = Vector2(30, 12)
	panel.add_child(title)
	hidden_label = UIHelper.label("", 16, Color("CDBFA4"))
	hidden_label.position = Vector2(560, 20)
	hidden_label.text = "Недавно проданные скрыты: %d" % (GameData.items.size() - available.size())
	panel.add_child(hidden_label)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.position = Vector2(30, 56)
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 10)
	panel.add_child(grid)
	for it in available:
		var b := Button.new()
		b.toggle_mode = true
		b.clip_text = true
		b.text = "%s\n%d руб. · вес %d" % [it["name"], it["base_price"], it["weight"]]
		b.custom_minimum_size = Vector2(196, 70)
		b.tooltip_text = it["history"]
		UIHelper.style_button(b, Color("8A6A45"), 15)
		b.toggled.connect(_on_item_toggled.bind(str(it["id"])))
		b.mouse_entered.connect(_show_info.bind(it))
		grid.add_child(b)
		item_buttons[it["id"]] = b
	info_label = UIHelper.label("Наведите на вещь, чтобы прочитать её историю и статы", 17, Color("E8D9B8"))
	info_label.position = Vector2(30, 372)
	info_label.size = Vector2(820, 66)
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(info_label)
	counter_label = UIHelper.label("", 24, Color.WHITE)
	counter_label.position = Vector2(30, 454)
	panel.add_child(counter_label)
	var close := Button.new()
	close.text = "Закрыть"
	close.position = Vector2(390, 444)
	close.size = Vector2(220, 46)
	UIHelper.style_button(close, Color("7A5230"), 20)
	close.pressed.connect(_close_panel)
	panel.add_child(close)
	go_button = Button.new()
	go_button.text = "На ярмарку"
	go_button.position = Vector2(630, 444)
	go_button.size = Vector2(220, 46)
	UIHelper.style_button(go_button, Color("5E8C3C"), 20)
	go_button.pressed.connect(_on_go)
	panel.add_child(go_button)


func _show_info(it: Dictionary) -> void:
	info_label.text = "%s: %s\nВес %d (−%d выносливости), риск %d, репутация за продажу +%d, состояние %d/100, редкость %d" % [
		it["name"], it["history"], it["weight"], Global.sale_stamina_cost(it), it["risk"], it["rep_bonus"], it["condition"], it["rarity"]]


func _on_item_toggled(pressed: bool, id: String) -> void:
	Global.play_sound("click")
	if pressed:
		if chosen.size() >= required:
			item_buttons[id].set_pressed_no_signal(false)
			return
		chosen.append(id)
	else:
		chosen.erase(id)
	_update_selection()


func _update_selection() -> void:
	Global.selected_items = []
	for id in chosen:
		Global.selected_items.append(GameData.get_item(id))
	counter_label.text = "Выбрано: %d/%d" % [chosen.size(), required]
	var ready_to_go := chosen.size() == required
	go_button.disabled = not ready_to_go
	door.set_enabled(ready_to_go)
	_refresh_hint()


func _refresh_hint() -> void:
	if panel.visible:
		hint.text = ""
	elif in_junk_zone:
		hint.text = "Нажмите E — разобрать хлам"
	else:
		hint.text = "Выбрано вещей: %d/%d. Дверь справа ведёт на ярмарку" % [chosen.size(), required]


func _on_zone_entered(body: Node) -> void:
	if body == player:
		in_junk_zone = true
		_refresh_hint()


func _on_zone_exited(body: Node) -> void:
	if body == player:
		in_junk_zone = false
		_refresh_hint()


func _on_interact() -> void:
	if in_junk_zone and not panel.visible:
		panel.visible = true
		player.can_move = false
		_refresh_hint()


func _close_panel() -> void:
	panel.visible = false
	player.can_move = true
	_refresh_hint()


func _on_door_blocked() -> void:
	hint.text = "Сначала выберите %d вещ. в куче хлама (клавиша E)" % required


func _on_go() -> void:
	get_tree().change_scene_to_file("res://scenes/fair.tscn")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and panel.visible:
		_close_panel()


func _physics_process(_delta: float) -> void:
	player.position = player.position.clamp(Vector2(40, 380), Vector2(1110, 620))