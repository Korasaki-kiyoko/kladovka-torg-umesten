extends Node
## Autoload «DayGenerator»: генерация плана игрового дня.

## Базовый сид. Меняй, чтобы получить другой, но тоже воспроизводимый набор дней.
@export var base_seed: int = 12345

var _rng := RandomNumberGenerator.new()


## Возвращает план дня. Один и тот же day_number всегда даёт тот же результат.
func generate_day(day_number: int) -> Dictionary:
	# Сид зависит от номера дня -> день воспроизводим независимо от порядка вызовов
	_rng.seed = base_seed + day_number

	var items_target: int = mini(1 + int(day_number * 0.5), 10)
	var money_target: int = 500 + day_number * 100
	var buyers_count: int = mini(3 + int(day_number / 5.0), 8)
	var event_chance: float = minf(0.1 + day_number * 0.05, 0.5)

	return {
		"items_target": items_target,
		"money_target": money_target,
		"buyers_count": buyers_count,
		"event_chance": event_chance,
		# Бросок на событие: заранее определён сидом (удобно для отладки)
		"has_event": _rng.randf() < event_chance,
	}
