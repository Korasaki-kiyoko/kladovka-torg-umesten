extends CanvasLayer

signal finished(success: bool)

const BAR_X := 326.0
const BAR_W := 500.0

var _runner: ColorRect
var _zone: ColorRect
var _title: Label
var _dir := 1.0
var _speed := 400.0
var _timer := 0.0
var _x := 0.0
var _stopped := false


func _ready() -> void:
	layer = 20
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.size = Vector2(1152, 648)
	add_child(dim)
	var panel := UIHelper.panel(Color(0.15, 0.11, 0.08, 0.97))
	panel.position = Vector2(276, 190)
	panel.size = Vector2(600, 280)
	add_child(panel)
	_title = UIHelper.label("Торг! Остановите ползунок в зелёной зоне", 24, Color("F2C25A"))
	_title.position = Vector2(304, 215)
	add_child(_title)
	var bar := ColorRect.new()
	bar.color = Color("3A3A3A")
	bar.position = Vector2(BAR_X, 300)
	bar.size = Vector2(BAR_W, 40)
	add_child(bar)
	var zw := Global.rng.randf_range(0.15, 0.25) * BAR_W
	var zx := Global.rng.randf_range(0.0, BAR_W - zw)
	_zone = ColorRect.new()
	_zone.color = Color("4CAF50")
	_zone.position = Vector2(BAR_X + zx, 300)
	_zone.size = Vector2(zw, 40)
	add_child(_zone)
	_runner = ColorRect.new()
	_runner.color = Color.WHITE
	_runner.position = Vector2(BAR_X, 292)
	_runner.size = Vector2(8, 56)
	add_child(_runner)
	var stop := Button.new()
	stop.text = "СТОП"
	stop.position = Vector2(476, 390)
	stop.size = Vector2(200, 52)
	stop.focus_mode = Control.FOCUS_NONE
	UIHelper.style_button(stop, Color("B04A3A"), 26)
	stop.pressed.connect(_stop)
	add_child(stop)


func _process(delta: float) -> void:
	if _stopped:
		return
	_timer -= delta
	if _timer <= 0.0:
		_timer = Global.rng.randf_range(0.4, 1.0)
		_speed = Global.rng.randf_range(250.0, 700.0) * (1.0 + 0.04 * minf(Global.day - 1, 10.0))
	_x += _dir * _speed * delta
	if _x >= BAR_W - 8.0:
		_x = BAR_W - 8.0
		_dir = -1.0
		Global.play_sound("tick")
	elif _x <= 0.0:
		_x = 0.0
		_dir = 1.0
		Global.play_sound("tick")
	_runner.position.x = BAR_X + _x


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		_stop()


func _stop() -> void:
	if _stopped:
		return
	_stopped = true
	var center := _runner.position.x + 4.0
	var ok := center >= _zone.position.x and center <= _zone.position.x + _zone.size.x
	if ok:
		_title.text = "Попал! Наценка +25%"
		Global.play_sound("sale")
		var tw := create_tween()
		tw.tween_property(_zone, "color", Color.WHITE, 0.15)
		tw.tween_property(_zone, "color", Color("4CAF50"), 0.15)
	else:
		_title.text = "Мимо! Сделка сорвана…"
		Global.play_sound("fail")
	await get_tree().create_timer(1.0).timeout
	finished.emit(ok)
	queue_free()