class_name Hud
extends CanvasLayer

var col_green := Color("5FBF5A")
var col_yellow := Color("E0B83C")
var col_red := Color("D9473A")
var col_blue := Color("5B9BD5")
var col_cream := Color("F2E4C4")

var _panel: Panel
var _day_label: Label
var _goal_label: Label
var _money_label: Label
var _rep_label: Label
var _stamina_cap: Label
var _sanity_cap: Label
var _stamina_bar: ProgressBar
var _sanity_bar: ProgressBar
var _stamina_fill: StyleBoxFlat
var _sanity_fill: StyleBoxFlat

var _sanity_state := 0  
var _blink_tween: Tween
var _noise: ColorRect
var _glitch: ColorRect
var _noise_timer := 0.0


func _ready() -> void:
	layer = 5
	_build_noise()  
	_panel = UIHelper.panel(Color(0.12, 0.09, 0.07, 0.9))
	_panel.position = Vector2(0, 0)
	_panel.size = Vector2(1152, 56)
	add_child(_panel)

	_day_label = _add_label(Vector2(14, 5), 20)
	_goal_label = _add_label(Vector2(14, 32), 15)
	_money_label = _add_label(Vector2(330, 14), 22)

	_stamina_cap = _add_label(Vector2(560, 4), 13)
	_stamina_fill = _make_fill()
	_stamina_bar = _add_bar(560, _stamina_fill)
	_sanity_cap = _add_label(Vector2(750, 4), 13)
	_sanity_fill = _make_fill()
	_sanity_bar = _add_bar(750, _sanity_fill)

	_rep_label = _add_label(Vector2(945, 14), 20)

	Global.stats_changed.connect(_on_stats_changed)
	Global.day_changed.connect(_on_day_changed)
	_refresh()
	_stamina_bar.value = Global.stamina
	_sanity_bar.value = Global.sanity


func _build_noise() -> void:
	_noise = ColorRect.new()
	_noise.color = Color(0.05, 0.0, 0.08, 0.0)
	_noise.size = Vector2(1152, 648)
	_noise.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_noise.visible = false
	add_child(_noise)
	_glitch = ColorRect.new()
	_glitch.color = Color(1, 1, 1, 0.12)
	_glitch.size = Vector2(1152, 3)
	_glitch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glitch.visible = false
	add_child(_glitch)
	set_process(false)


func _add_label(pos: Vector2, font_size: int) -> Label:
	var l := UIHelper.label("", font_size, col_cream)
	l.position = pos
	_panel.add_child(l)
	return l


func _make_fill() -> StyleBoxFlat:
	var fill := StyleBoxFlat.new()
	fill.bg_color = col_green
	fill.set_corner_radius_all(4)
	return fill


func _add_bar(x: float, fill: StyleBoxFlat) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.position = Vector2(x, 28)
	bar.size = Vector2(170, 16)
	bar.min_value = 0
	bar.max_value = 100
	bar.show_percentage = false
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.05, 0.04, 0.03, 0.9)
	bg.set_corner_radius_all(4)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill)
	_panel.add_child(bar)
	return bar


func _on_stats_changed() -> void:
	_refresh()


func _on_day_changed(_day: int) -> void:
	_refresh()


func _refresh() -> void:
	_day_label.text = "День: %d | Продано: %d/%d" % [Global.day, Global.sold_today, Global.items_to_sell]
	_goal_label.text = "Цель дня: %d/%d руб." % [Global.earned_today, Global.money_goal]
	_money_label.text = "Деньги: %d" % Global.money

	
	_stamina_cap.text = "Выносливость %d" % Global.stamina
	_stamina_fill.bg_color = _stamina_color(Global.stamina)
	_animate_bar(_stamina_bar, Global.stamina)

	
	_sanity_cap.text = "%s %d" % [TextCorruptor.corrupt_text("Рассудок", Global.sanity), Global.sanity]
	var state := 0
	if Global.sanity <= 10:
		state = 2
	elif Global.sanity <= TextCorruptor.THRESHOLD:
		state = 1
	_sanity_fill.bg_color = col_blue if state == 0 else col_red
	_animate_bar(_sanity_bar, Global.sanity)
	if state != _sanity_state:
		_sanity_state = state
		_apply_sanity_state()

	
	_rep_label.text = "Репутация: %d" % Global.reputation
	var c := col_cream
	if Global.reputation < 0:
		c = col_red.lightened(0.25)
	elif Global.reputation > 0:
		c = col_green.lightened(0.2)
	_rep_label.add_theme_color_override("font_color", c)


func _stamina_color(v: int) -> Color:
	if v >= 50:
		return col_yellow.lerp(col_green, (v - 50) / 50.0)
	if v >= 30:
		return col_yellow
	return col_red


func _animate_bar(bar: ProgressBar, v: float) -> void:
	var old = bar.get_meta("tw") if bar.has_meta("tw") else null
	if old is Tween and old.is_valid():
		old.kill()
	var tw := create_tween()
	tw.tween_property(bar, "value", v, 0.25)
	bar.set_meta("tw", tw)



func _apply_sanity_state() -> void:
	if _blink_tween:
		_blink_tween.kill()
		_blink_tween = null
	_sanity_bar.modulate.a = 1.0
	if _sanity_state >= 1:
		var period := 0.6 if _sanity_state == 1 else 0.25
		_blink_tween = create_tween().set_loops()
		_blink_tween.tween_property(_sanity_bar, "modulate:a", 0.4, period)
		_blink_tween.tween_property(_sanity_bar, "modulate:a", 1.0, period)
	var noisy := _sanity_state == 2
	_noise.visible = noisy
	_glitch.visible = noisy
	set_process(noisy)


func _process(delta: float) -> void:
	_noise_timer -= delta
	if _noise_timer > 0.0:
		return
	_noise_timer = Global.rng.randf_range(0.05, 0.15)
	_noise.color = Color(0.05, 0.0, 0.08, Global.rng.randf_range(0.02, 0.12))
	_glitch.position.y = Global.rng.randf_range(0.0, 645.0)
	_glitch.visible = Global.rng.randf() < 0.6