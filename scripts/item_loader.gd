extends Node
## Autoload «ItemLoader»: загрузка контента из JSON-файлов.

const ITEMS_PATH: String = "res://data/items.json"
const BUYERS_PATH: String = "res://data/buyers.json"


## Возвращает массив вещей из items.json.
func load_items() -> Array:
	return _load_json_array(ITEMS_PATH)


## Возвращает массив покупателей из buyers.json.
func load_buyers() -> Array:
	return _load_json_array(BUYERS_PATH)


## Общая функция чтения: файл -> JSON -> Array.
## При любой ошибке печатает сообщение и возвращает пустой массив.
func _load_json_array(path: String) -> Array:
	if not FileAccess.file_exists(path):
		print("ItemLoader: файл не найден: ", path)
		return []

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		print("ItemLoader: не удалось открыть ", path, " (код ", FileAccess.get_open_error(), ")")
		return []

	var text: String = file.get_as_text()
	file.close()

	var json := JSON.new()
	var error: int = json.parse(text)
	if error != OK:
		print("ItemLoader: ошибка JSON в ", path, " (строка ", json.get_error_line(), "): ", json.get_error_message())
		return []

	if typeof(json.data) != TYPE_ARRAY:
		print("ItemLoader: в ", path, " ожидается массив на верхнем уровне")
		return []

	return json.data
