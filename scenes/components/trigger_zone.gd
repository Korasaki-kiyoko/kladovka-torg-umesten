class_name TriggerZone
extends Area2D

signal interacted  
signal blocked     

@export var target_scene: String = ""
@export var animation: String = "open"
@export var zone_size: Vector2 = Vector2(80, 110)
@export var title: String = "Дверь"
@export var enabled: bool = true

var _door: ColorRect
var _busy := false


func _ready() -> void:
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = zone_size
	shape.shape = rect
	add_child(shape)
	_door = ColorRect.new()
	_door.size = zone_size
	_door.position = -zone_size / 2.0
	_door.pivot_offset = Vector2(0, zone_size.y)
	_door.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_door)
	var knob := ColorRect.new()
	knob.color = Color("E8C25A")
	knob.size = Vector2(8, 8)
	knob.position = Vector2(zone_size.x - 16, zone_size.y / 2.0)
	knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_door.add_child(knob)
	var label := UIHelper.label(title, 16, Color.WHITE)
	label.position = Vector2(-zone_size.x / 2.0, -zone_size.y / 2.0 - 26)
	add_child(label)
	body_entered.connect(_on_body_entered)
	set_enabled(enabled)


func set_enabled(value: bool) -> void:
	enabled = value
	if _door:
		_door.color = Color("7B4A2A") if value else Color("4A3A34")


func _on_body_entered(body: Node) -> void:
	if _busy or not body.is_in_group("player"):
		return
	if not enabled:
		blocked.emit()
		return
	_busy = true
	Global.play_sound("click")
	if animation == "open":
		var tw := create_tween()
		tw.set_parallel(true)
		tw.tween_property(_door, "scale:y", 0.1, 0.5)
		tw.tween_property(_door, "rotation", 0.3, 0.5)
		await tw.finished
	if target_scene != "":
		get_tree().change_scene_to_file(target_scene)
	else:
		interacted.emit()
		_door.scale = Vector2.ONE
		_door.rotation = 0.0
		_busy = false