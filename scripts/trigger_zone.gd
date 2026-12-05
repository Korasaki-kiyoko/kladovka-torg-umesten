extends Area2D
## Зона перехода (дверь, вход на ярмарку и т.п.).

## Путь к сцене, в которую ведёт зона, например "res://scenes/fair.tscn"
@export var target_scene: String = ""


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.name != "Player":
		return
	if target_scene == "":
		push_warning("TriggerZone: не задан target_scene")
		return
	# Отложенный вызов: нельзя менять сцену прямо внутри физического колбэка
	get_tree().change_scene_to_file.call_deferred(target_scene)
