extends Button
## Кнопка правильного ответа: сделка состоялась.

@onready var dialog_text: Label = $"../DialogText"
@onready var fair_btn: Button = $"../FairButton"
@onready var wrong_btn: Button = $"../WrongBtn"
@onready var answer_btn: Button = self


func _ready() -> void:
	pressed.connect(_on_pressed)


func _on_pressed() -> void:
	Global.stamina -= 10
	Global.reputation += 10

	# Данные вещи берём у кнопки «Продать»
	var item: Dictionary = fair_btn.current_item
	var item_name: String = str(item.get("name", "вещь"))
	var price: int = int(item.get("price", 0))

	dialog_text.text = "Вы успешно продали " + item_name + " за " + str(price) + " рублей!"

	# Прячем кнопки ответов
	answer_btn.hide()
	wrong_btn.hide()
	fair_btn.update_stats_ui()
	Global.check_stats()
