extends Control

signal finished(result: Dictionary)

var system := DialogueSystem.new()
var _panel: Panel
var _name_label: Label
var _item_label: Label
var _text_label: Label
var _answers: VBoxContainer
var _next_btn: Button
var _pending_end := false


func _ready() -> void:
	_panel = UIHelper.panel(Color(0.13, 0.1, 0.08, 0.96))
	_panel.position = Vector2(58, 385)
	_panel.size = Vector2(1036, 250)
	add_child(_panel)
	_name_label = UIHelper.label("", 20, Color("F2C25A"))
	_name_label.position = Vector2(18, 8)
	_panel.add_child(_name_label)
	_item_label = UIHelper.label("", 16, Color("CDBFA4"))
	_item_label.position = Vector2(560, 11)
	_panel.add_child(_item_label)
	_text_label = UIHelper.label("", 22, Color.WHITE)
	_text_label.position = Vector2(18, 38)
	_text_label.custom_minimum_size = Vector2(1000, 60)
	_text_label.size = Vector2(1000, 60)
	_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_panel.add_child(_text_label)
	_answers = VBoxContainer.new()
	_answers.position = Vector2(18, 106)
	_answers.size = Vector2(1000, 130)
	_answers.add_theme_constant_override("separation", 6)
	_panel.add_child(_answers)
	_next_btn = Button.new()
	_next_btn.text = "Дальше"
	_next_btn.position = Vector2(860, 190)
	_next_btn.size = Vector2(160, 44)
	UIHelper.style_button(_next_btn, Color("5E7A3C"))
	_next_btn.pressed.connect(_on_next)
	_next_btn.visible = false
	_panel.add_child(_next_btn)


func start(buyer: Dictionary, item: Dictionary) -> void:
	system.begin(buyer, item)
	_name_label.text = "Покупатель: %s" % buyer["name"]
	_item_label.text = "Товар: %s (база %d руб.)" % [item["name"], item["base_price"]]
	_show_question()


func _show_question() -> void:
	var q := system.current_question()
	var text: String = q["question"]
	if system.index == 0:
		text = "«%s»\n%s" % [system.buyer["greeting"], text]
	_text_label.text = TextCorruptor.corrupt_text(text, Global.sanity)
	_text_label.add_theme_color_override("font_color", Color.WHITE)
	_clear_answers()
	var answers: Array = system.shuffled_answers
	for i in answers.size():
		var b := Button.new()
		b.text = TextCorruptor.corrupt_text(str(answers[i]["text"]), Global.sanity)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(0, 40)
		UIHelper.style_button(b, Color("7A5230"), 20)
		b.pressed.connect(_on_answer.bind(i))
		_answers.add_child(b)
	_next_btn.visible = false


func _clear_answers() -> void:
	for c in _answers.get_children():
		_answers.remove_child(c)
		c.queue_free()


func _on_answer(i: int) -> void:
	Global.play_sound("click")
	var r := system.answer(i)  
	_clear_answers()
	var text: String = r["reply"]
	if r["ended"]:
		text += "\n" + r["reaction"]
	_text_label.text = TextCorruptor.corrupt_reply(text, Global.sanity)
	var color := Color.WHITE
	if r["type"] == "correct":
		color = Color("9BE08A")
	elif r["type"] == "wrong":
		color = Color("FF8A7A")
	_text_label.add_theme_color_override("font_color", color)
	_pending_end = r["ended"]
	_next_btn.visible = true


func _on_next() -> void:
	if _pending_end:
		finished.emit(system.result())
		queue_free()
	else:
		_show_question()