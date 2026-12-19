class_name MinigameIntro
extends CanvasLayer

signal confirmed

var title_text := ""
var rules_text := ""
var _done := false


func setup(title: String, rules: String) -> void:
	title_text = title
	rules_text = rules


func _ready() -> void:
	layer = 20
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.65)
	dim.size = Vector2(1152, 648)
	add_child(dim)
	var panel := UIHelper.panel(Color(0.15, 0.11, 0.08, 0.98))
	panel.position = Vector2(226, 130)
	panel.size = Vector2(700, 390)
	add_child(panel)
	var title := UIHelper.label("Мини-игра: " + title_text, 32, Color("F2C25A"))
	title.position = Vector2(256, 150)
	add_child(title)
	var tag := UIHelper.label("ПРАВИЛА", 18, Color("CDBFA4"))
	tag.position = Vector2(256, 198)
	add_child(tag)
	var rules := UIHelper.label(rules_text, 22, Color.WHITE)
	rules.position = Vector2(256, 228)
	rules.custom_minimum_size = Vector2(640, 0)
	rules.size = Vector2(640, 200)
	rules.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(rules)
	var go := Button.new()
	go.text = "Начать"
	go.position = Vector2(386, 450)
	go.size = Vector2(380, 56)
	UIHelper.style_button(go, Color("5E8C3C"), 26)
	go.pressed.connect(_confirm)
	add_child(go)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		_confirm()


func _confirm() -> void:
	if _done:
		return
	_done = true
	Global.play_sound("click")
	visible = false
	await get_tree().create_timer(0.25).timeout
	confirmed.emit()
	queue_free()