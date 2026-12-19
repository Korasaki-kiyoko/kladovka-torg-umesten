extends Control

const ABOUT_TEXT := "Цель: каждый день продавайте вещи из кладовки и выполняйте цель дня по деньгам. Игра бесконечная, с каждым днём сложнее.\n\nКак играть\n• В кладовке подойдите к куче хлама и нажмите E, выберите нужное число вещей, затем выйдите в дверь на ярмарку. Проданные вещи на 2–3 дня пропадают из кладовки.\n• На ярмарке покупатели задают вопросы о вещи. Отвечайте честно: правильный ответ даёт репутацию, +10 рассудка и лучшую цену; враньё стоит рассудка и репутации и срывает сделку.\n• Нейтральный ответ продаёт вещь по обычной цене. Скептикам нейтральные ответы нравятся.\n\nСтаты\n• Выносливость тратится на каждую продажу (тяжёлые вещи тратят больше). Хорошая сделка, когда все ответы верны, возвращает +20 (максимум 100).\n• Рассудок падает от вранья и неудач. Ниже 30 текст искажается «кракозябрами», ниже 10 экран мерцает.\n• Репутация меняет цену продажи на ±25%. Если выносливость или рассудок упали до нуля, игра окончена.\n\nПокупатели: добрая бабушка, тайный покупатель (репутация ×2), засланный конкурентом, вор (враньё стоит денег), коллекционер (любит редкое), скептик.\n\nМини-игры: каждый третий покупатель устраивает мини-игру: «Торг», «Сдача» или «Упаковка». Перед каждой показываются её правила.\n\nКонкурент: чем чаще вы продаёте, тем злее он. В бешенстве он прибегает ломать вашу лавку, успейте нажать «Жулик, Или ломай свою лавку!!!».\n\nУправление: стрелки или WASD, E, Space (остановить ползунок)."

var _about: Panel


func _ready() -> void:
	var base := Color("E9D6AE")
	UIHelper.prop(self, "", Vector2.ZERO, Vector2(1152, 648), base)
	UIHelper.tiled(self, UIHelper.wallpaper_texture(base), Vector2.ZERO, Vector2(1152, 648), 3.0)
	_add_junk()
	var title := _add_title()

	var tw := create_tween().set_loops()
	tw.tween_property(title, "position:y", 112.0, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(title, "position:y", 128.0, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	var credits := UIHelper.label("Проектный практикум · МТУСИ · Крук Е., Дереза С., Кирилюк Д.", 16, Color("5A3A1E"))
	credits.position = Vector2(0, 596)
	credits.size = Vector2(1152, 24)
	credits.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(credits)

	var play := _make_button("Играть", Vector2(436, 300))
	play.pressed.connect(_on_play)
	var about := _make_button("Об игре", Vector2(436, 386))
	about.pressed.connect(_on_about)
	var quit := _make_button("Выход", Vector2(436, 472))
	quit.pressed.connect(_on_quit)
	_build_about()


func _add_title() -> TextureRect:
	var vp := SubViewport.new()
	vp.size = Vector2i(256, 32)
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var lab := Label.new()
	lab.text = "Кладовка: Торг уместен"
	lab.size = Vector2(256, 32)
	lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lab.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lab.add_theme_font_size_override("font_size", 16)
	lab.add_theme_color_override("font_color", Color("9A5A2A"))
	lab.add_theme_color_override("font_outline_color", Color("2E1A0E"))
	lab.add_theme_constant_override("outline_size", 3)
	vp.add_child(lab)
	add_child(vp)
	var tex := TextureRect.new()
	tex.texture = vp.get_texture()
	tex.position = Vector2(0, 128)
	tex.size = Vector2(1152, 144)
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_SCALE
	tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tex)
	return tex


func _add_junk() -> void:
	UIHelper.shadow(self, Vector2(175, 614), 175, 12)
	var left := JunkArt.pile(["sneaker", "iron", "jar", "vase", "clock", "record"])
	left.position = Vector2(175, 612)
	left.scale = Vector2(2.2, 2.2)
	add_child(left)
	UIHelper.shadow(self, Vector2(985, 618), 165, 12)
	var right := JunkArt.pile(["record", "vase", "iron", "jar", "sneaker", "clock"])
	right.position = Vector2(985, 616)
	right.scale = Vector2(-2.0, 2.0)
	add_child(right)
	UIHelper.prop(self, "", Vector2(21, 113), Vector2(112, 10), Color("2E1A0E"))
	UIHelper.prop(self, "", Vector2(22, 114), Vector2(110, 8), Color("8B5A33"))
	var clock := JunkArt.make("clock")
	clock.position = Vector2(52, 114)
	clock.scale = Vector2(3, 3)
	add_child(clock)
	var shoe := JunkArt.make("sneaker")
	shoe.position = Vector2(104, 114)
	shoe.scale = Vector2(2.4, 2.4)
	add_child(shoe)
	UIHelper.prop(self, "", Vector2(1019, 129), Vector2(112, 10), Color("2E1A0E"))
	UIHelper.prop(self, "", Vector2(1020, 130), Vector2(110, 8), Color("8B5A33"))
	var vase := JunkArt.make("vase")
	vase.position = Vector2(1050, 130)
	vase.scale = Vector2(2.6, 2.6)
	add_child(vase)
	var rec := JunkArt.make("record")
	rec.position = Vector2(1100, 130)
	rec.rotation = 0.1
	rec.scale = Vector2(2.6, 2.6)
	add_child(rec)


func _make_button(text: String, pos: Vector2) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = Vector2(280, 66)
	UIHelper.style_button(b, Color("A8663A"), 30)
	b.mouse_entered.connect(Global.play_sound.bind("click"))
	add_child(b)
	return b


func _build_about() -> void:
	_about = UIHelper.panel(Color(0.2, 0.14, 0.09, 0.98))
	_about.position = Vector2(156, 50)
	_about.size = Vector2(840, 540)
	_about.visible = false
	add_child(_about)
	var t := UIHelper.label("Об игре", 36, Color("F2C25A"))
	t.position = Vector2(30, 14)
	_about.add_child(t)
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(30, 70)
	scroll.size = Vector2(780, 380)
	_about.add_child(scroll)
	var body := UIHelper.label(ABOUT_TEXT, 20, Color.WHITE)
	body.custom_minimum_size = Vector2(750, 0)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	scroll.add_child(body)
	var close := Button.new()
	close.text = "Закрыть"
	close.position = Vector2(320, 466)
	close.size = Vector2(200, 56)
	UIHelper.style_button(close, Color("7A5230"), 24)
	close.pressed.connect(_on_about_close)
	_about.add_child(close)


func _on_play() -> void:
	Global.play_sound("click")
	get_tree().change_scene_to_file("res://scenes/character_creation.tscn")


func _on_about() -> void:
	Global.play_sound("click")
	_about.visible = true


func _on_about_close() -> void:
	Global.play_sound("click")
	_about.visible = false


func _on_quit() -> void:
	get_tree().quit()