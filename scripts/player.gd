extends CharacterBody2D
## Игрок: движение с видом сверху.

@export var speed: float = 200.0

# Спрайт необязателен: если узла Sprite2D нет, переворот просто пропускается
@onready var sprite: Sprite2D = get_node_or_null("Sprite2D")


func _physics_process(_delta: float) -> void:
	# Направление по стрелкам (ui_left / ui_right / ui_up / ui_down)
	var direction: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = direction.normalized() * speed

	# Разворачиваем спрайт по горизонтали
	if velocity.x != 0 and sprite != null:
		sprite.flip_h = velocity.x < 0

	move_and_slide()
