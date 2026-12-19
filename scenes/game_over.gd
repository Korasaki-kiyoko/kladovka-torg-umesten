extends Control


func _ready() -> void:
	UIHelper.fair_backdrop(self)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.0)
	dim.size = Vector2(1152, 648)
	add_child(dim)

	var box := VBoxContainer.new()
	box.position = Vector2(176, 90)
	box.size = Vector2(800, 470)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 18)
	box.modulate.a = 0.0
	add_child(box)

	var title := UIHelper.label("Вы выгорели…", 56, Color("FF8A7A"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	box.add_child(_wrapped("Вы не смогли справиться с вашими переживаниями, перестали понимать окружающих и ушли в себя. Игра окончена. Хотите начать с чистого листа?", 24, Color.WHITE))

	var reason := "Причина: выносливость закончилась"
	if Global.over_reason == "sanity":
		reason = "Причина: рассудок упал до нуля"
	box.add_child(_wrapped(reason, 20, Color("F2C25A")))
	box.add_child(_wrapped("Вы продержались до дня %d, накоплено %d руб." % [Global.day, Global.money], 20, Color("CDBFA4")))

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 24)
	box.add_child(row)
	var restart := Button.new()
	restart.text = "Начать заново"
	restart.custom_minimum_size = Vector2(260, 60)
	UIHelper.style_button(restart, Color("5E8C3C"), 24)
	restart.pressed.connect(_on_restart)
	row.add_child(restart)
	var quit := Button.new()
	quit.text = "Выход"
	quit.custom_minimum_size = Vector2(200, 60)
	UIHelper.style_button(quit, Color("A04A3A"), 24)
	quit.pressed.connect(func(): get_tree().quit())
	row.add_child(quit)

	var tw := create_tween()
	tw.tween_property(dim, "color:a", 0.85, 1.5)
	tw.tween_property(box, "modulate:a", 1.0, 1.0)


func _wrapped(text: String, size: int, color: Color) -> Label:
	var l := UIHelper.label(text, size, color)
	l.custom_minimum_size = Vector2(800, 0)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _on_restart() -> void:
	Global.play_sound("click")
	Global.reset()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")