class_name CharacterView
extends Node2D

var walking := false
var facing := "down"
var hair_color := Color("6B4A32")
var skin_color := Color("F2C9A0")
var top_color := Color("C9C9C9")
var pants_color := Color("7A9CC6")
var hair_style := 1  
var accent_color := Color(0, 0, 0, 0)  

var _t := 0.0
var _upper: Node2D
var _p := {}


func _init() -> void:
	_build()


func _rect(parent: Node, key: String, x: float, y: float, w: float, h: float) -> void:
	var r := ColorRect.new()
	r.position = Vector2(x, y)
	r.size = Vector2(w, h)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)
	_p[key] = r


func _r(key: String) -> ColorRect:
	return _p[key]



func _build() -> void:
	var shadow := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in 16:
		var a: float = TAU * i / 16.0
		pts.append(Vector2(cos(a) * 12.0, sin(a) * 3.0 - 1.0))
	shadow.polygon = pts
	shadow.color = Color(0.3, 0.25, 0.2, 0.35)
	add_child(shadow)
	_rect(self, "boot_l", -8, -4, 6, 4)
	_rect(self, "boot_r", 2, -4, 6, 4)
	_rect(self, "leg_l", -7, -14, 6, 10)
	_rect(self, "leg_r", 1, -14, 6, 10)
	_upper = Node2D.new()
	add_child(_upper)
	_rect(_upper, "hair_back", -11, -47, 22, 24)
	_rect(_upper, "torso", -9, -28, 18, 15)
	_rect(_upper, "arm_l", -12, -27, 4, 12)
	_rect(_upper, "arm_r", 8, -27, 4, 12)
	_rect(_upper, "head", -9, -46, 18, 17)
	_rect(_upper, "hair_front", -10, -48, 20, 7)
	_rect(_upper, "hair_side_l", -11, -42, 3, 16)
	_rect(_upper, "hair_side_r", 8, -42, 3, 16)
	_rect(_upper, "bun", -4, -53, 8, 6)
	_rect(_upper, "accent", -11, -49, 22, 5)
	_rect(_upper, "eye_l", -6, -38, 3, 4)
	_rect(_upper, "eye_r", 3, -38, 3, 4)
	_rect(_upper, "blush_l", -8, -33, 3, 2)
	_rect(_upper, "blush_r", 5, -33, 3, 2)
	_rect(_upper, "mouth", -2, -31, 4, 1)
	apply_look()


func set_look(hair: Color, skin: Color, top: Color, pants: Color, style: int, accent: Color = Color(0, 0, 0, 0)) -> void:
	hair_color = hair
	skin_color = skin
	top_color = top
	pants_color = pants
	hair_style = style
	accent_color = accent
	apply_look()


func apply_look() -> void:
	_r("hair_back").color = hair_color.darkened(0.2)
	for k in ["hair_front", "hair_side_l", "hair_side_r", "bun"]:
		_r(k).color = hair_color
	_r("head").color = skin_color
	_r("torso").color = top_color
	_r("arm_l").color = top_color.darkened(0.15)
	_r("arm_r").color = top_color.darkened(0.15)
	_r("leg_l").color = pants_color
	_r("leg_r").color = pants_color
	_r("boot_l").color = Color("1E1E1E")
	_r("boot_r").color = Color("1E1E1E")
	_r("eye_l").color = Color("2A1E1A")
	_r("eye_r").color = Color("2A1E1A")
	_r("blush_l").color = Color(0.91, 0.6, 0.54, 0.85)
	_r("blush_r").color = Color(0.91, 0.6, 0.54, 0.85)
	_r("mouth").color = Color("6A3A38")
	_r("accent").color = accent_color
	_r("accent").visible = accent_color.a > 0.0
	_r("hair_side_l").visible = hair_style == 1
	_r("hair_side_r").visible = hair_style == 1
	_r("bun").visible = hair_style == 2
	set_facing(facing)


func set_facing(dir: String) -> void:
	facing = dir
	var front := dir == "down"
	var back := dir == "up"
	_r("hair_back").visible = hair_style == 1 or back
	_r("hair_front").size = Vector2(20, 19) if back else Vector2(20, 7)
	_r("eye_l").visible = front or dir == "left"
	_r("eye_r").visible = front or dir == "right"
	_r("blush_l").visible = front or dir == "left"
	_r("blush_r").visible = front or dir == "right"
	_r("mouth").visible = front
	_r("eye_l").position.x = -8.0 if dir == "left" else -6.0
	_r("eye_r").position.x = 5.0 if dir == "right" else 3.0


func _process(delta: float) -> void:
	_t += delta * (10.0 if walking else 2.5)
	var step := 0
	var bob := 0.0
	if walking:
		step = int(_t) % 3  
		bob = -1.0 if step != 0 else 0.0
	else:
		bob = -1.0 if sin(_t) > 0.6 else 0.0  
	_upper.position.y = bob
	_r("leg_l").position.y = -14.0 - (2.0 if step == 1 else 0.0)
	_r("boot_l").position.y = -4.0 - (2.0 if step == 1 else 0.0)
	_r("leg_r").position.y = -14.0 - (2.0 if step == 2 else 0.0)
	_r("boot_r").position.y = -4.0 - (2.0 if step == 2 else 0.0)