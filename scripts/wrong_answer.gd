extends Button
## Кнопка неправильного ответа: покупатель раскусил вранье.

@onready var dialog_text: Label = $"../DialogText"
@onready var answer_btn: Button = $"../AnswerBtn"


func _ready() -> void:
	pressed.connect(_on_pressed)


func _on_pressed() -> void:
	Global.sanity -= 20
	Global.reputation -= 5

	dialog_text.text = "Покупатель: А я вижу, что они почти новые. Что-то вы темните, не буду брать."

	# Прячем обе кнопки ответов (себя и правильный ответ)
	hide()
	answer_btn.hide()
	$"../FairButton".update_stats_ui()
	Global.check_stats()
