class_name UI
extends RefCounted
## Pecas visuais reutilizadas: fontes, textos, paineis e botoes com resposta ao toque.
static var _t: Font
static var _b: Font

static func titulo() -> Font:
	if not _t:
		var f := FontVariation.new()
		f.base_font = load("res://assets/fonts/Cinzel.ttf")
		f.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 800}
		_t = f
	return _t

static func corpo() -> Font:
	if not _b:
		var f := FontVariation.new()
		f.base_font = ThemeDB.fallback_font
		f.variation_embolden = 0.7
		_b = f
	return _b

static func tex(n: String) -> Texture2D:
	return load("res://assets/ui/%s.png" % n)

static func label(txt: String, size: int, cor := Color.WHITE, fonte: Font = null, contorno := 8) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_override("font", fonte if fonte else corpo())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.06, 0.92))
	l.add_theme_constant_override("outline_size", contorno)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

static func caixa(l: Control, r: Rect2) -> Control:
	l.position = r.position
	l.size = r.size
	l.pivot_offset = r.size / 2
	return l

static func painel(r: Rect2, fundo := Color(0.05, 0.06, 0.12, 0.93), borda := Color(0.85, 0.7, 0.42)) -> Control:
	var c := Control.new()
	caixa(c, r)
	for k in 2:
		var n := NinePatchRect.new()
		n.texture = tex("panel_005" if k == 0 else "border_005")
		n.patch_margin_left = 32; n.patch_margin_right = 32
		n.patch_margin_top = 32; n.patch_margin_bottom = 32
		n.size = r.size
		n.modulate = fundo if k == 0 else borda
		n.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.add_child(n)
	return c

static func botao(txt: String, r: Rect2, cor: Color, f: Callable, tam := 40) -> Control:
	var c := painel(r, cor.darkened(0.42), cor)
	var l := label(txt, tam, Color.WHITE, titulo())
	caixa(l, Rect2(Vector2.ZERO, r.size))
	l.name = "txt"
	c.add_child(l)
	c.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	c.mouse_entered.connect(func():
		Sfx.play("hover")
		c.create_tween().tween_property(c, "scale", Vector2.ONE * 1.05, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))
	c.mouse_exited.connect(func(): c.create_tween().tween_property(c, "scale", Vector2.ONE, 0.15))
	c.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not c.has_meta("off"):
			if e.pressed:
				c.create_tween().tween_property(c, "scale", Vector2(0.94, 0.9), 0.05)
			else:
				var t := c.create_tween()
				t.tween_property(c, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
				if Rect2(Vector2.ZERO, c.size).has_point(e.position):
					Sfx.play("click")
					f.call())
	return c

## Linha centralizada de icones com numero: itens = [[icone, texto], ...]
static func linha(itens: Array, r: Rect2, tam := 34) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", int(tam * 0.14))
	caixa(h, r)
	encher(h, itens, tam)
	return h

static func encher(h: HBoxContainer, itens: Array, tam := 34) -> void:
	for c in h.get_children():
		h.remove_child(c); c.queue_free()
	for it in itens:
		if it[0] != "":
			var t := TextureRect.new()
			t.texture = tex("i_" + it[0])
			t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			t.custom_minimum_size = Vector2.ONE * tam * 1.45
			t.modulate = Data.IC_COR[it[0]]
			t.mouse_filter = Control.MOUSE_FILTER_IGNORE
			h.add_child(t)
		if it[1] != "": h.add_child(label(it[1], tam, it[2] if it.size() > 2 else Color.WHITE))

static func sprite(t: Texture2D, larg: float, pos := Vector2.ZERO, cor := Color.WHITE) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = t
	s.scale = Vector2.ONE * larg / t.get_width()
	s.position = pos
	s.modulate = cor
	return s

static var _glow: Texture2D
static func glow() -> Texture2D:
	if not _glow:
		var g := GradientTexture2D.new()
		g.gradient = Gradient.new()
		g.gradient.set_color(0, Color.WHITE)
		g.gradient.set_color(1, Color(1, 1, 1, 0))
		g.gradient.add_point(0.35, Color(1, 1, 1, 0.45))
		g.fill = GradientTexture2D.FILL_RADIAL
		g.fill_from = Vector2(0.5, 0.5); g.fill_to = Vector2(1.0, 0.5)
		g.width = 128; g.height = 128
		_glow = g
	return _glow

static func aditivo() -> CanvasItemMaterial:
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return m
