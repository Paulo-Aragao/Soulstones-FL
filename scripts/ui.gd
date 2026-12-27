class_name UI
extends RefCounted
## Pecas visuais reutilizadas: fontes, textos, paineis e botoes com resposta ao toque.
static var _t: FontFile
static var _b: Font

## Letra de titulos, botoes e nomes.
static func titulo() -> Font:
	if not _t:
		_t = load("res://assets/fonts/Jersey15.ttf")
		_t.hinting = TextServer.HINTING_NONE      # sem ajuste, para os quadradinhos nao entortarem
		_t.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	return _t

static func corpo() -> Font:
	if not _b:
		var f := FontVariation.new()
		f.base_font = ThemeDB.fallback_font
		f.variation_embolden = 0.7
		_b = f
	return _b

static func tex(n: String) -> Texture2D:
	return arte("ui/" + n)

## Imagem de assets/pixel, gerada por tools/pixel.py: "cards/muro", "bg/bg1", "ui/gem".
static func arte(n: String) -> Texture2D:
	return load("res://assets/pixel/%s.png" % n)

static func nitido(c: CanvasItem) -> void:
	c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

## Cenario do tamanho pedido. Deitado usa a versao larga ("bg1_l").
static func fundo(n: String, tam := Mesa.TAM_PE) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = arte("bg/" + n + ("_l" if tam.x > tam.y else ""))
	s.centered = false
	s.scale = tam / s.texture.get_size()
	nitido(s)
	return s

static func label(txt: String, size: int, cor := Color.WHITE, fonte: Font = null, contorno := 8) -> Label:
	var l := Label.new()
	l.text = txt
	if fonte and fonte == _t: size = roundi(size * 1.3)      # a letra pixel e menor no mesmo tamanho
	l.add_theme_font_override("font", fonte if fonte else corpo())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.06, 0.92))
	l.add_theme_constant_override("outline_size", contorno)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

## Aumenta ou diminui a letra ate o texto ocupar a largura, sem passar do maximo.
static func ajustar(l: Label, larg: float, maximo: int) -> Label:
	var n := l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 100).x
	l.add_theme_font_size_override("font_size", mini(maximo, int(larg * 100.0 / maxf(n, 1.0))))
	return l

static func caixa(l: Control, r: Rect2) -> Control:
	l.position = r.position
	l.size = r.size
	l.pivot_offset = r.size / 2
	return l

## Camadas: 0 fundo, 1 borda na cor pedida e 2 moldura dourada.
static func painel(r: Rect2, fundo := Color(0.05, 0.06, 0.12, 0.93), borda := Color(0.85, 0.7, 0.42), tipo := "painel") -> Control:
	var c := Control.new()
	caixa(c, r)
	var px_t := 3 if minf(r.size.x, r.size.y) < 80 else 4     # tamanho do pixel; faixas baixas usam a versao fina
	var camadas := [["%s_fundo_%d" % [tipo, px_t], fundo], ["%s_cor_%d" % [tipo, px_t], borda], ["%s_ouro_%d" % [tipo, px_t], Color.WHITE]]
	for k in camadas:
		var n := NinePatchRect.new()
		n.texture = tex(k[0])
		var m := n.texture.get_width() / 3
		n.patch_margin_left = m; n.patch_margin_right = m
		n.patch_margin_top = m; n.patch_margin_bottom = m
		n.size = r.size
		n.modulate = k[1]
		n.mouse_filter = Control.MOUSE_FILTER_IGNORE
		nitido(n)
		c.add_child(n)
	return c

static func botao(txt: String, r: Rect2, cor: Color, f: Callable, tam := 40) -> Control:
	var c := painel(r, cor.darkened(0.42), cor, "botao")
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

## Maior tamanho em que a linha de icones cabe na largura. Conta pela fonte: funciona antes de entrar na tela.
static func tam_linha(itens: Array, larg: float) -> int:
	var n := -0.14
	for it in itens:
		if it[0] != "": n += 1.45 + 0.14
		if it[1] != "": n += corpo().get_string_size(it[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 100).x / 100.0 + 0.14
	return int(larg / n)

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
			t.mouse_filter = Control.MOUSE_FILTER_IGNORE
			h.add_child(t)
		if it[1] != "": h.add_child(label(it[1], tam, it[2] if it.size() > 2 else Color.WHITE))

static func sprite(t: Texture2D, larg: float, pos := Vector2.ZERO, cor := Color.WHITE) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = t
	if t == FxPx._brilho: nitido(s)
	s.scale = Vector2.ONE * larg / t.get_width()
	s.position = pos
	s.modulate = cor
	return s

static func glow() -> Texture2D: return FxPx.brilho()

static func aditivo() -> CanvasItemMaterial:
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return m
