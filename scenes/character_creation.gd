extends Control

var view: CharacterView
var _walk := false
var _btn_hair_style: Button
var _btn_hair_color: Button
var _btn_skin: Button
var _btn_clothes: Button
var _btn_walk: Button


func _ready() -> void:
	UIHelper.prop(self, "res://assets/sprites/closet/background.png", Vector2.ZERO, Vector2(1152, 648), Color("5B4636"))
	var title := UIHelper.label("Создание персонажа", 44, Color("F2C25A"))
	title.position = Vector2(60, 30)
	add_child(title)

	var card := UIHelper.panel(Color(0.2, 0.15, 0.11, 0.9))
	card.position = Vector2(600, 110)
	card.size = Vector2(440, 440)
	add_child(card)
	view = CharacterView.new()
	view.position = Vector2(820, 500)
	view.scale = Vector2(6, 6)
	add_child(view)

	_btn_hair_style = _make_button(Vector2(70, 140))
	_btn_hair_style.pressed.connect(_cycle.bind("style"))
	_btn_hair_color = _make_button(Vector2(70, 225))
	_btn_hair_color.pressed.connect(_cycle.bind("hair"))
	_btn_skin = _make_button(Vector2(70, 310))
	_btn_skin.pressed.connect(_cycle.bind("skin"))
	_btn_clothes = _make_button(Vector2(70, 395))
	_btn_clothes.pressed.connect(_cycle.bind("clothes"))
	_btn_walk = _make_button(Vector2(70, 480))
	_btn_walk.pressed.connect(_on_walk)

	var start := Button.new()
	start.text = "Начать ярмарку"
	start.position = Vector2(780, 570)
	start.size = Vector2(300, 64)
	UIHelper.style_button(start, Color("5E8C3C"), 28)
	start.pressed.connect(_on_start)
	add_child(start)
	_apply()


func _make_button(pos: Vector2) -> Button:
	var b := Button.new()
	b.position = pos
	b.size = Vector2(340, 56)
	UIHelper.style_button(b, Color("A8663A"), 22)
	add_child(b)
	return b


func _cycle(what: String) -> void:
	Global.play_sound("click")
	var c := Global.player_colors
	match what:
		"style":
			c["style"] = (c["style"] + 1) % 3
		"hair":
			c["hair"] = (c["hair"] + 1) % Global.hair_colors.size()
		"skin":
			c["skin"] = (c["skin"] + 1) % Global.skin_colors.size()
		"clothes":
			c["clothes"] = (c["clothes"] + 1) % Global.clothes_top.size()
	_apply()


func _apply() -> void:
	var c := Global.player_colors
	Global.apply_player_look(view)
	_btn_hair_style.text = "Причёска: форма %d/3" % (c["style"] + 1)
	_btn_hair_color.text = "Цвет волос: %d/%d" % [c["hair"] + 1, Global.hair_colors.size()]
	_btn_skin.text = "Цвет кожи: %d/%d" % [c["skin"] + 1, Global.skin_colors.size()]
	_btn_clothes.text = "Одежда: %d/%d" % [c["clothes"] + 1, Global.clothes_top.size()]
	_btn_walk.text = "Анимация: ходьба" if _walk else "Анимация: покой"


func _on_walk() -> void:
	_walk = not _walk
	view.walking = _walk
	_apply()


func _on_start() -> void:
	Global.play_sound("click")
	Global.reset()
	get_tree().change_scene_to_file("res://scenes/closet.tscn")
