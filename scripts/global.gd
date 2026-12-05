extends Node
## Autoload «Global»: глобальное состояние игры.

## Сигнал конца игры (персонаж «выгорел»)
signal game_over

# --- Внешность персонажа ---
var player_hair: int = 1
var player_skin: int = 1
var player_clothes: int = 1

# --- Характеристики ---
var stamina: int = 100
var sanity: int = 100
var reputation: int = 0

# --- Прогресс ---
var money: int = 500
var current_day: int = 1

## Порог репутации, ниже которого игра заканчивается
const REPUTATION_LIMIT: int = -50

## Защита от повторного вызова game_over
var _is_game_over: bool = false


func _ready() -> void:
	# Подключаем сигнал к переходу на экран конца игры
	game_over.connect(_on_game_over)


## Проверяет характеристики и при необходимости завершает игру.
func check_stats() -> void:
	if _is_game_over:
		return
	if stamina <= 0 or sanity <= 0 or reputation <= REPUTATION_LIMIT:
		_is_game_over = true
		game_over.emit()


## Сбрасывает все значения к начальным.
func reset_game() -> void:
	player_hair = 1
	player_skin = 1
	player_clothes = 1
	stamina = 100
	sanity = 100
	reputation = 0
	money = 500
	current_day = 1
	_is_game_over = false


func _on_game_over() -> void:
	get_tree().change_scene_to_file("res://scenes/GameOver.tscn")
