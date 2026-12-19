class_name DayGenerator
extends RefCounted


func generate(day: int) -> void:
	Global.items_to_sell = mini(day, 4)
	Global.money_goal = 500 + (day - 1) * 350
	Global.thief_chance = 0.10
	if day >= 3:
		Global.thief_chance = minf(0.10 + 0.10 * (day - 2), 0.60)
	Global.buyer_walk_time = minf(3.0 * (1.0 + 0.05 * (day - 1)), 6.0)