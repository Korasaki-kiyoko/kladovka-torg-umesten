class_name ChangeMinigame
extends CanvasLayer

signal finished(success: bool)

var _correct := 0
var _total := 9.0
var _left := 9.0
var _bar: ProgressBar
var _title: Label
var _buttons: Array = []
var _done := false


func _ready() -> void:
	layer = 20
	_total = maxf(5.0, 9.0 - 0.3 * Global.day)
	_left = _total
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.size = Vector2(1152, 648)
	add_child(dim)
	var panel := UIHelper.panel(Color(0.15, 0.11, 0.08, 0.97))
	panel.position = Vector2(226, 130)
	panel.size = Vector2(700, 370)
	add_child(panel)

	var bills := [100, 200, 500, 1000, 2000, 5000]
	var cost := Global.rng.randi_range(7, 190) * 5
	var candidates := bills.filter(func(b): return b > cost)
	var bill: int = candidates[Global.rng.randi_range(0, candidates.size() - 1)]
	_correct = bill - cost
	var d2 := _correct - 10 if _correct > 10 else _correct + 25
	var options := Global.shuffled([_correct, _correct + 10, d2])

	_title = UIHelper.label("Покупатель платит %d руб.\nТовар стоит %d руб. Сколько сдачи?" % [bill, cost], 26, Color("F2C25A"))
	_title.position = Vector2(256, 155)
	add_child(_title)
	_bar = ProgressBar.new()
	_bar.position = Vector2(256, 245)
	_bar.size = Vector2(640, 16)
	_bar.show_percentage = false
	_bar.max_value = 100
	_bar.value = 100
	add_child(_bar)
	for i in options.size():
		var b := Button.new()
		b.text = "%d руб." % options[i]
		b.position = Vector2(256 + i * 220, 300)
		b.size = Vector2(200, 80)
		b.focus_mode = Control.FOCUS_NONE
		UIHelper.style_button(b, Color("7A5230"), 30)
		b.pressed.connect(_on_pick.bind(int(options[i])))
		add_child(b)
		_buttons.append(b)


func _process(delta: float) -> void:
	if _done:
		return
	_left -= delta
	_bar.value = maxf(_left / _total, 0.0) * 100.0
	if _left <= 0.0:
		_finish(false)


func _on_pick(value: int) -> void:
	_finish(value == _correct)


func _finish(ok: bool) -> void:
	if _done:
		return
	_done = true
	for b in _buttons:
		b.disabled = true
	if ok:
		_title.text = "Верно! Покупатель оставил чаевые"
		Global.play_sound("sale")
	else:
		_title.text = "Ошибка в сдаче! Верно было %d руб." % _correct
		Global.play_sound("fail")
	await get_tree().create_timer(1.2).timeout
	finished.emit(ok)
	queue_free()