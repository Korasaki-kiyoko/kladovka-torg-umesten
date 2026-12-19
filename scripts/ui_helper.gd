class_name UIHelper
extends RefCounted


static func prop(parent: Node, path: String, pos: Vector2, size: Vector2, color: Color) -> Control:
	var node: Control
	if path != "" and ResourceLoader.exists(path):
		var tex_rect := TextureRect.new()
		tex_rect.texture = load(path)
		tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex_rect.stretch_mode = TextureRect.STRETCH_SCALE
		node = tex_rect
	else:
		var rect := ColorRect.new()
		rect.color = color
		node = rect
	node.position = pos
	node.size = size
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(node)
	return node


static func tiled(parent: Node, tex: Texture2D, pos: Vector2, size: Vector2, pixel_scale: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = tex
	t.stretch_mode = TextureRect.STRETCH_TILE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.scale = Vector2(pixel_scale, pixel_scale)
	t.position = pos
	t.size = size / pixel_scale
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(t)
	return t


static func circle(parent: Node, c: Vector2, r: float, color: Color) -> void:
	var p := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in 16:
		var a: float = TAU * i / 16.0
		pts.append(c + Vector2(cos(a) * r, sin(a) * r))
	p.polygon = pts
	p.color = color
	parent.add_child(p)


static func shadow(parent: Node, pos: Vector2, rx: float, ry: float) -> void:
	var p := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in 20:
		var a: float = TAU * i / 20.0
		pts.append(pos + Vector2(cos(a) * rx, sin(a) * ry))
	p.polygon = pts
	p.color = Color(0, 0, 0, 0.22)
	parent.add_child(p)


static func cloud(parent: Node, pos: Vector2, s: float) -> void:
	var n := Node2D.new()
	n.position = pos
	n.scale = Vector2(s, s)
	parent.add_child(n)
	var shade := Color("D5E6F2")
	var specs := [[-38, 12, 10], [-20, 6, 14], [0, 0, 18], [22, 6, 16], [40, 12, 11]]
	for sp in specs:
		circle(n, Vector2(sp[0], sp[1] + 4), sp[2], shade)
	for sp in specs:
		circle(n, Vector2(sp[0], sp[1]), sp[2], Color.WHITE)
	var base := ColorRect.new()
	base.color = Color.WHITE
	base.position = Vector2(-38, 6)
	base.size = Vector2(80, 16)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	n.add_child(base)
	var base_shade := ColorRect.new()
	base_shade.color = shade
	base_shade.position = Vector2(-38, 19)
	base_shade.size = Vector2(80, 4)
	base_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	n.add_child(base_shade)


static func bush(parent: Node, pos: Vector2, s: float) -> void:
	var n := Node2D.new()
	n.position = pos
	n.scale = Vector2(s, s)
	parent.add_child(n)
	circle(n, Vector2(-22, -12), 14, Color("2F6A32"))
	circle(n, Vector2(0, -18), 18, Color("367A38"))
	circle(n, Vector2(22, -12), 14, Color("2F6A32"))
	circle(n, Vector2(-6, -24), 8, Color("5A9A4A"))
	circle(n, Vector2(14, -16), 5, Color("5A9A4A"))
	circle(n, Vector2(26, -10), 3, Color("E58AB0"))
	circle(n, Vector2(-26, -8), 3, Color("F2C25A"))


static func brick_texture() -> ImageTexture:
	var img := Image.create(64, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color("8E7A66"))
	var palette := [Color("B7683F"), Color("A85A36"), Color("C4764A")]
	for row in 4:
		var off := 0 if row % 2 == 0 else 8
		for col in range(-1, 5):
			var base: Color = palette[Global.rng.randi_range(0, palette.size() - 1)]
			var x0 := col * 16 + off
			for dx in range(1, 15):
				for dy in range(1, 7):
					var px := posmod(x0 + dx, 64)
					var py := row * 8 + dy
					var c := base
					if (dx + dy) % 5 == 0:
						c = base.lightened(0.08)
					img.set_pixel(px, py, c)
	return ImageTexture.create_from_image(img)


static func asphalt_texture() -> ImageTexture:
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color("5A5A62"))
	for i in 70:
		var c := Color("4A4A52") if Global.rng.randf() < 0.5 else Color("6C6C76")
		img.set_pixel(Global.rng.randi_range(0, 31), Global.rng.randi_range(0, 31), c)
	return ImageTexture.create_from_image(img)


static func wallpaper_texture(base: Color) -> ImageTexture:
	var img := Image.create(48, 48, false, Image.FORMAT_RGBA8)
	img.fill(base)
	for x in 48:
		if x % 16 < 2:
			for y in 48:
				img.set_pixel(x, y, base.darkened(0.06))
	for i in 90:
		var c := base.darkened(0.10) if Global.rng.randf() < 0.6 else base.lightened(0.06)
		img.set_pixel(Global.rng.randi_range(0, 47), Global.rng.randi_range(0, 47), c)
	for k in range(-2, 3):
		img.set_pixel(24 + k, 24, base.darkened(0.16))
		img.set_pixel(24, 24 + k, base.darkened(0.16))
	return ImageTexture.create_from_image(img)


static func fair_backdrop(parent: Node) -> void:
	var path := "res://assets/sprites/fair/background.png"
	if ResourceLoader.exists(path):
		prop(parent, path, Vector2.ZERO, Vector2(1152, 648), Color.WHITE)
		return
	prop(parent, "", Vector2.ZERO, Vector2(1152, 218), Color("9FD0E8"))
	prop(parent, "", Vector2(0, 150), Vector2(1152, 68), Color("B5DDEE"))
	for c in [[140.0, 80.0, 1.3], [470.0, 62.0, 1.0], [760.0, 100.0, 1.5], [1010.0, 70.0, 1.1]]:
		cloud(parent, Vector2(c[0], c[1]), c[2])
	for i in 14:
		bush(parent, Vector2(30 + i * 86, 220), 1.0 + (i % 3) * 0.15)
	tiled(parent, brick_texture(), Vector2(0, 218), Vector2(1152, 208), 2.0)
	prop(parent, "", Vector2(0, 424), Vector2(1152, 6), Color("B8B0A0"))
	tiled(parent, asphalt_texture(), Vector2(0, 430), Vector2(1152, 218), 2.0)


static func label(text: String, font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func panel(color: Color) -> Panel:
	var p := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(16)
	sb.set_border_width_all(3)
	sb.border_color = color.darkened(0.5)
	p.add_theme_stylebox_override("panel", sb)
	return p


static func style_button(b: Button, base: Color, font_size: int = 22) -> void:
	for state in ["normal", "hover", "pressed", "disabled"]:
		var sb := StyleBoxFlat.new()
		var c := base
		if state == "hover":
			c = base.lightened(0.15)
		elif state == "pressed":
			c = base.darkened(0.2)
		elif state == "disabled":
			c = base.darkened(0.5)
		sb.bg_color = c
		sb.set_corner_radius_all(14)
		sb.set_border_width_all(3)
		sb.border_color = base.darkened(0.5)
		sb.content_margin_left = 14
		sb.content_margin_right = 14
		sb.content_margin_top = 6
		sb.content_margin_bottom = 6
		b.add_theme_stylebox_override(state, sb)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.5))
	b.add_theme_font_size_override("font_size", font_size)