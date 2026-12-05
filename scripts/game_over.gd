extends Control
## Экран конца игры (корневой узел Control сцены GameOver.tscn).

@onready var label: Label = $Label
# Кнопка необязательная: если узла RestartButton нет, ошибки не будет
@onready var restart_button: Button = get_node_or_null("RestartButton")


func _ready() -> void:
	label.text = "Вы выгорели. Игра окончена."
	if restart_button != null:
		restart_button.text = "Заново"
		restart_button.pressed.connect(_on_restart_pressed)


func _on_restart_pressed() -> void:
	Global.reset_game()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
