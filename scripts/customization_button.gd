extends Button
## Кнопка кастомизации: листает вариант волос / кожи / одежды.

## ColorRect, цвет которого меняется (заглушка вместо спрайта)
@export var rect_to_change: ColorRect
## Что меняет кнопка: "hair", "skin" или "clothes"
@export var type_of_custom: String = "hair"

# Цвета-заглушки (индекс 0 = вариант 1)
const HAIR_COLORS: Array[Color] = [Color.BLACK, Color.SADDLE_BROWN, Color.GOLD]
const SKIN_COLORS: Array[Color] = [
	Color("f5d0b0"), Color("e0ac69"), Color("a9714b"), Color("5c3a21")
]
const CLOTHES_COLORS: Array[Color] = [Color.CORNFLOWER_BLUE, Color.INDIAN_RED, Color.FOREST_GREEN]


func _ready() -> void:
	pressed.connect(_on_pressed)
	# Показываем уже выбранный вариант (например, при возврате в меню)
	_apply_color()


func _on_pressed() -> void:
	match type_of_custom:
		"hair":
			Global.player_hair += 1
			if Global.player_hair > HAIR_COLORS.size():
				Global.player_hair = 1
		"skin":
			Global.player_skin += 1
			if Global.player_skin > SKIN_COLORS.size():
				Global.player_skin = 1
		"clothes":
			Global.player_clothes += 1
			if Global.player_clothes > CLOTHES_COLORS.size():
				Global.player_clothes = 1
		_:
			push_warning("CustomizationButton: неизвестный type_of_custom: " + type_of_custom)
			return
	_apply_color()


## Красит rect_to_change в цвет текущего выбора.
func _apply_color() -> void:
	if rect_to_change == null:
		return
	match type_of_custom:
		"hair":
			rect_to_change.color = HAIR_COLORS[Global.player_hair - 1]
		"skin":
			rect_to_change.color = SKIN_COLORS[Global.player_skin - 1]
		"clothes":
			rect_to_change.color = CLOTHES_COLORS[Global.player_clothes - 1]
