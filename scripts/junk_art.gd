class_name JunkArt
extends RefCounted

const OUTLINE := Color("2E1A0E")


static func _rect(parent: Node, x: float, y: float, w: float, h: float, color: Color) -> void:
	var r := ColorRect.new()
	r.position = Vector2(x, y)
	r.size = Vector2(w, h)
	r.color = color
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)


static func _boxed(parent: Node, x: float, y: float, w: float, h: float, color: Color) -> void:
	_rect(parent, x - 1, y - 1, w + 2, h + 2, OUTLINE)
	_rect(parent, x, y, w, h, color)


static func _circle(parent: Node, cx: float, cy: float, r: float, color: Color) -> void:
	var p := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in 14:
		var a: float = TAU * i / 14.0
		pts.append(Vector2(cx + cos(a) * r, cy + sin(a) * r))
	p.polygon = pts
	p.color = color
	parent.add_child(p)


static func _place(parent: Node, child: Node2D, x: float, y: float, rot: float = 0.0) -> void:
	child.position = Vector2(x, y)
	child.rotation = rot
	parent.add_child(child)


static func box(tint: Color = Color("A07A4F")) -> Node2D:
	var n := Node2D.new()
	_boxed(n, -16, -24, 32, 24, tint)
	_rect(n, -16, -24, 32, 5, tint.darkened(0.15))
	_rect(n, 10, -19, 6, 19, tint.darkened(0.2))
	_rect(n, -2, -24, 4, 24, Color("D8C08A"))
	_rect(n, -12, -12, 8, 6, Color("F2E4C4"))
	_rect(n, -11, -10, 6, 1, Color("5A4A3A"))
	return n


static func sneaker() -> Node2D:
	var n := Node2D.new()
	_boxed(n, -13, -4, 26, 4, Color("F2F2F2"))
	_boxed(n, -12, -10, 16, 6, Color("C0392B"))
	_boxed(n, 3, -8, 10, 4, Color("C0392B"))
	_boxed(n, -12, -14, 7, 5, Color("A93226"))
	_rect(n, -3, -9, 6, 1, Color.WHITE)
	_rect(n, -3, -7, 6, 1, Color.WHITE)
	_rect(n, -9, -7, 9, 1, Color("F2E4C4"))
	return n


static func iron() -> Node2D:
	var n := Node2D.new()
	_boxed(n, -12, -5, 25, 5, Color("B8BEC4"))
	_boxed(n, -10, -11, 19, 6, Color("5B8FC7"))
	_boxed(n, -7, -15, 13, 4, Color("3D6A99"))
	_boxed(n, -7, -19, 12, 3, Color("2B2B2B"))
	_rect(n, -7, -17, 3, 3, Color("2B2B2B"))
	_rect(n, 2, -17, 3, 3, Color("2B2B2B"))
	_rect(n, 5, -10, 3, 3, Color("D9473A"))
	return n


static func jar() -> Node2D:
	var n := Node2D.new()
	_boxed(n, -6, -12, 12, 12, Color("B5303C"))
	_rect(n, -5, -11, 2, 8, Color("E8707A"))
	_boxed(n, -7, -15, 14, 4, Color("E0B83C"))
	_boxed(n, -4, -8, 8, 5, Color("F2E4C4"))
	return n


static func vase() -> Node2D:
	var n := Node2D.new()
	_boxed(n, -4, -22, 8, 3, Color("2F5A85"))
	_boxed(n, -3, -20, 6, 6, Color("3D6A99"))
	_boxed(n, -8, -14, 16, 14, Color("4A7FB5"))
	_rect(n, -8, -9, 16, 2, Color("E8C25A"))
	_rect(n, -6, -13, 2, 8, Color("8FB8E0"))
	return n


static func clock() -> Node2D:
	var n := Node2D.new()
	_boxed(n, -10, -20, 20, 20, Color("8B5A33"))
	_rect(n, -8, -18, 16, 16, Color("F2E4C4"))
	_rect(n, -1, -17, 2, 8, Color("2B2B2B"))
	_rect(n, -1, -11, 6, 2, Color("2B2B2B"))
	_rect(n, -1, -11, 2, 2, Color("D9473A"))
	_rect(n, -1, -18, 2, 2, Color("2B2B2B"))
	_rect(n, -1, -4, 2, 2, Color("2B2B2B"))
	return n


static func record() -> Node2D:
	var n := Node2D.new()
	_circle(n, 6, -9, 9, OUTLINE)
	_circle(n, 6, -9, 8, Color("151515"))
	_circle(n, 6, -9, 3, Color("C0392B"))
	_boxed(n, -9, -18, 18, 18, Color("2B2B35"))
	_rect(n, -7, -16, 14, 6, Color("F2E4C4"))
	_rect(n, -6, -14, 8, 1, Color("2B2B35"))
	return n


static func teapot() -> Node2D:
	var n := Node2D.new()
	_circle(n, 0, -9, 10, OUTLINE)
	_circle(n, 0, -9, 9, Color("EDEDED"))
	_circle(n, 0, -7, 6, Color("4A7FB5"))
	_boxed(n, 8, -15, 8, 3, Color("EDEDED"))
	_boxed(n, -4, -21, 8, 3, Color("4A7FB5"))
	_rect(n, -1, -24, 2, 3, OUTLINE)
	_rect(n, -17, -14, 3, 11, OUTLINE)
	_rect(n, -17, -14, 8, 2, OUTLINE)
	_rect(n, -17, -5, 8, 2, OUTLINE)
	return n


static func teddy() -> Node2D:
	var n := Node2D.new()
	var fur := Color("A9714B")
	_boxed(n, -6, -12, 12, 12, fur)
	_boxed(n, -5, -22, 10, 9, fur)
	_boxed(n, -8, -24, 4, 4, fur)
	_boxed(n, 4, -24, 4, 4, fur)
	_boxed(n, -9, -11, 3, 7, fur.darkened(0.1))
	_boxed(n, 6, -11, 3, 7, fur.darkened(0.1))
	_boxed(n, -6, -3, 5, 3, fur.darkened(0.1))
	_boxed(n, 1, -3, 5, 3, fur.darkened(0.1))
	_rect(n, -3, -18, 2, 2, Color("1E1A1A"))
	_rect(n, 1, -18, 2, 2, Color("1E1A1A"))
	_rect(n, -2, -15, 4, 3, Color("F2D9B0"))
	_rect(n, -3, -12, 6, 2, Color("D9473A"))
	return n


static func lamp() -> Node2D:
	var n := Node2D.new()
	_boxed(n, -6, -3, 12, 3, Color("2B2B2B"))
	_rect(n, -1, -16, 2, 13, Color("B8BEC4"))
	var shade := Polygon2D.new()
	shade.polygon = PackedVector2Array([Vector2(-10, -27), Vector2(10, -27), Vector2(5, -15), Vector2(-5, -15)])
	shade.color = Color("4A8F5A")
	n.add_child(shade)
	_rect(n, -10, -28, 20, 2, OUTLINE)
	_rect(n, -2, -15, 4, 3, Color("F2E4A0"))
	return n


static func make(kind: String) -> Node2D:
	match kind:
		"sneaker":
			return sneaker()
		"iron":
			return iron()
		"jar":
			return jar()
		"vase":
			return vase()
		"clock":
			return clock()
		"record":
			return record()
		"teapot":
			return teapot()
		"teddy":
			return teddy()
		"lamp":
			return lamp()
		_:
			return box()


static func pile(items: Array = ["sneaker", "iron", "jar", "vase", "clock", "record"]) -> Node2D:
	var n := Node2D.new()
	var tints := [Color("A07A4F"), Color("8A6A45"), Color("B08A5A")]
	_place(n, box(tints[0]), -34, 0)
	_place(n, box(tints[1]), 0, 0)
	_place(n, box(tints[2]), 34, 0)
	_place(n, box(tints[1]), -17, -24, 0.03)
	_place(n, box(tints[0]), 17, -24, -0.04)
	_place(n, box(tints[2]), 0, -48, 0.07)
	_place(n, make(str(items[0])), -2, -71)
	_place(n, make(str(items[1])), -42, -24)
	_place(n, make(str(items[2])), 44, -24)
	_place(n, make(str(items[3])), 26, -48, 0.2)
	_place(n, make(str(items[4])), -60, 0, -0.18)
	_place(n, make(str(items[5])), 62, 0, 0.15)
	return n


static func wardrobe() -> Node2D:
	var n := Node2D.new()
	var wood := Color("8B5A33")
	var door := Color("9A6838")
	var gold := Color("E8C25A")
	_rect(n, -64, -3, 128, 4, Color(0, 0, 0, 0.25))
	_boxed(n, -56, -8, 12, 8, Color("4A2E18"))
	_boxed(n, 44, -8, 12, 8, Color("4A2E18"))
	_boxed(n, -60, -164, 120, 158, wood)
	_boxed(n, -65, -174, 130, 12, Color("A0693C"))
	_boxed(n, -55, -156, 53, 144, door)
	_boxed(n, 2, -156, 53, 144, door)
	_boxed(n, -48, -82, 39, 62, wood.darkened(0.05))
	_boxed(n, 9, -148, 39, 60, wood.darkened(0.05))
	_boxed(n, 9, -82, 39, 62, wood.darkened(0.05))
	_boxed(n, -10, -96, 4, 18, gold)
	_boxed(n, 6, -96, 4, 18, gold)
	var poster := Node2D.new()
	poster.position = Vector2(-28, -124)
	poster.rotation = -0.03
	n.add_child(poster)
	_boxed(poster, -17, -23, 34, 46, Color("F2E4C4"))
	_rect(poster, -15, -21, 30, 28, Color("E8885A"))
	_circle(poster, 6, -13, 4, Color("F8D84A"))
	var m1 := Polygon2D.new()
	m1.polygon = PackedVector2Array([Vector2(-15, 7), Vector2(-6, -7), Vector2(3, 7)])
	m1.color = Color("5A3A5A")
	poster.add_child(m1)
	var m2 := Polygon2D.new()
	m2.polygon = PackedVector2Array([Vector2(-3, 7), Vector2(7, -4), Vector2(15, 7)])
	m2.color = Color("7A4A6A")
	poster.add_child(m2)
	_rect(poster, -13, 11, 24, 2, Color("3A2415"))
	_rect(poster, -13, 15, 16, 2, Color("3A2415"))
	_rect(poster, -19, -25, 8, 4, Color(0.85, 0.75, 0.54, 0.85))
	_rect(poster, 11, -25, 8, 4, Color(0.85, 0.75, 0.54, 0.85))
	return n