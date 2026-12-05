extends Button
## Кнопка «Продать» на сцене ярмарки: запускает диалог с покупателем.

# Пути заданы относительно этой кнопки: предполагается, что все узлы лежат
# рядом с ней под одним родителем. Поправь имена под свою сцену.
@onready var lbl_welcome: Label = $"../LblWelcome"
@onready var lbl_goal: Label = $"../LblGoal"
@onready var dialog_text: Label = $"../DialogText"
@onready var answer_btn: Button = $"../AnswerBtn"
@onready var wrong_btn: Button = $"../WrongBtn"
@onready var stats_label: Label = $"../StatsLabel"

## Вещь, которую сейчас продаём (читает correct_answer.gd)
var current_item: Dictionary = {}


func _ready() -> void:
	pressed.connect(_on_pressed)
	var items: Array = ItemLoader.load_items()
	if items.size() > 0:
		current_item = items[0]
	update_stats_ui()


func _on_pressed() -> void:
	# Прячем приветствие, цель и саму кнопку
	lbl_welcome.hide()
	lbl_goal.hide()
	hide()

	# Показываем диалог и кнопки ответов
	dialog_text.show()
	answer_btn.show()
	wrong_btn.show()

	dialog_text.text = "Покупатель: " + str(current_item.get("history", "..."))
	update_stats_ui()


## Обновляет строку характеристик.
func update_stats_ui() -> void:
	stats_label.text = "Выносливость: " + str(Global.stamina) + " | Рассудок: " + str(Global.sanity) + " | Репутация: " + str(Global.reputation)
