class_name ItemLoader
extends RefCounted


static func _load_json(path: String) -> Variant:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("Не удалось открыть файл: %s (ошибка %d)" % [path, FileAccess.get_open_error()])
		return null
	var data = JSON.parse_string(f.get_as_text())
	if data == null:
		push_error("Ошибка разбора JSON: %s" % path)
	return data


static func load_items() -> Array:
	var d = _load_json("res://data/items.json")
	return d if d is Array else []


static func load_buyers() -> Array:
	var d = _load_json("res://data/buyers.json")
	return d if d is Array else []


static func load_dialogues() -> Dictionary:
	var d = _load_json("res://data/dialogues.json")
	return d if d is Dictionary else {}


static func load_templates() -> Dictionary:
	var d = _load_json("res://data/dialogue_templates.json")
	return d if d is Dictionary else {}


static func load_rivals() -> Array:
	var d = _load_json("res://data/rivals.json")
	return d if d is Array else []