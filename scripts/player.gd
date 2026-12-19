class_name Player
extends CharacterBody2D

signal interacted

const SPEED := 120.0

var view: CharacterView
var facing := "down"
var can_move := true


func _ready() -> void:
	add_to_group("player")
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(16, 10)
	shape.shape = rect
	shape.position = Vector2(0, -5)
	add_child(shape)
	view = CharacterView.new()
	add_child(view)
	Global.apply_player_look(view)


func _physics_process(_delta: float) -> void:
	var dir := Vector2.ZERO
	if can_move:
		dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = dir * SPEED
	move_and_slide()
	view.walking = dir != Vector2.ZERO
	if dir != Vector2.ZERO:
		if absf(dir.x) > absf(dir.y):
			facing = "right" if dir.x > 0 else "left"
		else:
			facing = "down" if dir.y > 0 else "up"
		view.set_facing(facing)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		interacted.emit()