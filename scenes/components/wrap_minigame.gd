class_name WrapMinigame
extends CanvasLayer

signal finished(success: bool)

const DIRS := ["left", "up", "right", "down"]

var _seq: Array = []
var _icons: Array = []
var _idx := 0
var _total := 7.0
var _left := 7.0
var _bar: ProgressBar
var _title: Label
var _done := false


func _ready() -> void:
	layer = 20
	_total = maxf(4.0, 7.0 - 0.2 * Global.day)
	_left = _total
	var n := mini(4 + int(Global.day / 3.0), 7)
	for i in n:
		_seq.append(DIRS[Global.rng.randi_range(0, 3)])
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.size = Vector2(1152, 648)
	add_child(dim)
	var panel := UIHelper.panel(Color(0.15, 0.11, 0.08, 0.97))
	panel.position = Vector2(226, 150)
	panel.size = Vector2(700, 320)
	add_child(panel)
	_title = UIHelper.label("Нажимайте стрелки по порядку!", 28, Color("F2C25A"))
	_title.position = Vector2(256, 172)
	add_child(_title)
	_bar = ProgressBar.new()
	_bar.position = Vector2(256, 230)
	_bar.size = Vector2(640, 16)
	_bar.show_percentage = false
	_bar.max_value = 100
	_bar.value = 100
	add_child(_bar)
	var start_x := 576.0 - (n - 1) * 32.0
	for i in n:
		var icon := Polygon2D.new()
		icon.polygon = _arrow_points(_seq[i])
		icon.position = Vector2(start_x + i * 64.0, 340)
		add_child(icon)
		_icons.append(icon)
	_refresh_icons()


func _arrow_points(dir: String) -> PackedVector2Array:
	var up := PackedVector2Array([Vector2(0, -22), Vector2(22, 4), Vector2(8, 4), Vector2(8, 22), Vector2(-8, 22), Vector2(-8, 4), Vector2(-22, 4)])
	var out := PackedVector2Array()
	for p in up:
		match dir:
			"up":
				out.append(p)
			"down":
				out.append(Vector2(p.x, -p.y))
			"left":
				out.append(Vector2(p.y, p.x))
			"right":
				out.append(Vector2(-p.y, p.x))
	return out


func _refresh_icons() -> void:
	for i in _icons.size():
		var c := Color.WHITE
		if i < _idx:
			c = Color("5FBF5A")
		elif i == _idx:
			c = Color("F2C25A")
		_icons[i].color = c


func _process(delta: float) -> void:
	if _done:
		return
	_left -= delta
	_bar.value = maxf(_left / _total, 0.0) * 100.0
	if _left <= 0.0:
		_finish(false)


func _input(event: InputEvent) -> void:
	if _done:
		return
	for d in DIRS:
		if event.is_action_pressed("ui_" + d):
			_press(d)
			return


func _press(dir: String) -> void:
	if dir != _seq[_idx]:
		_finish(false)
		return
	_idx += 1
	Global.play_sound("tick")
	_refresh_icons()
	if _idx >= _seq.size():
		_finish(true)


func _finish(ok: bool) -> void:
	if _done:
		return
	_done = true
	if ok:
		_title.text = "Упаковано! Покупатель доволен"
		Global.play_sound("sale")
	else:
		_title.text = "Не вышло: покупка помята…"
		Global.play_sound("fail")
	await get_tree().create_timer(1.1).timeout
	finished.emit(ok)
	queue_free()