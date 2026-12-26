class_name FxPx
extends RefCounted
## Desenho dos efeitos em pixel. Quem chama e o FX.
const P := 6.0     # tamanho do quadradinho na tela, igual ao dos herois

static var _brilho: Texture2D
static var _faiscas: Array[Texture2D] = []
static var _bola: Texture2D

## Brilho redondo em degraus, com granulado entre um degrau e outro.
static func brilho() -> Texture2D:
	if not _brilho:
		var bayer := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
		var im := Image.create(128, 128, false, Image.FORMAT_RGBA8)
		for y in 128:
			for x in 128:
				var r := Vector2(x - 63.5, y - 63.5).length() / 64.0
				var a := lerpf(1.0, 0.45, r / 0.35) if r < 0.35 else lerpf(0.45, 0.0, minf(1.0, (r - 0.35) / 0.65))
				a = floorf(a * 7.0 + (bayer[(y % 4) * 4 + x % 4] + 0.5) / 16.0) / 7.0
				im.set_pixel(x, y, Color(1, 1, 1, a))
		_brilho = ImageTexture.create_from_image(im)
	return _brilho

static func _de_texto(linhas: Array) -> Texture2D:
	var im := Image.create(linhas[0].length(), linhas.size(), false, Image.FORMAT_RGBA8)
	for y in linhas.size():
		for x in linhas[y].length():
			var a: float = {".": 0.0, "1": 0.35, "2": 0.7, "3": 1.0}[linhas[y][x]]
			im.set_pixel(x, y, Color(1, 1, 1, a))
	return ImageTexture.create_from_image(im)

## Tres formatos de faisca: quadrado, cruz e estrela.
static func faisca(k := -1) -> Texture2D:
	if _faiscas.is_empty():
		_faiscas = [_de_texto([".22.", "2332", "2332", ".22."]), _de_texto(["..2..", "..3..", "23332", "..3..", "..2.."]),
			_de_texto(["...1...", "...2...", "..232..", "1233321", "..232..", "...2...", "...1..."])]
	return _faiscas[k] if k >= 0 else _faiscas.pick_random()

static func bola() -> Texture2D:
	if not _bola:
		_bola = _de_texto(["....1111....", "..11222211..", ".1222222221.", ".1223333221.", "122333333221", "122333333221", "122333333221", "122333333221", ".1223333221.", ".1222222221.", "..11222211..", "....1111...."])
	return _bola

## Troca a textura lisa de um sistema de particulas; lado = tamanho medio do desenho na tela.
static func particulas(c: CPUParticles2D, lado: float, k := -1) -> void:
	c.texture = faisca(k)
	c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var e := lado / c.texture.get_width()
	c.scale_amount_min = e * 0.55; c.scale_amount_max = e * 1.25
	var cv := Curve.new()      # encolhe aos saltos
	for q in [[0.0, 1.0], [0.4, 1.0], [0.41, 0.7], [0.7, 0.7], [0.71, 0.4], [1.0, 0.4]]: cv.add_point(Vector2(q[0], q[1]))
	c.scale_amount_curve = cv

static func _quadro(pai: Node, p: Vector2, lado: float, tipo: int, cor: Color, ang: float, d: float) -> void:
	var r := ColorRect.new()
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.size = Vector2.ONE * lado; r.position = (p - r.size / 2).snapped(Vector2.ONE * P)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/efeito_px.gdshader")
	for x in [["tipo", tipo], ["n", floorf(lado / P)], ["ang", ang], ["sem", randf() * TAU], ["cor", cor]]: m.set_shader_parameter(x[0], x[1])
	r.material = m
	pai.add_child(r)
	var w := r.create_tween()
	w.tween_method(func(x: float): m.set_shader_parameter("t", x), 0.0, 1.0, d)
	w.tween_callback(r.queue_free)

static func explosao(pai: Node, p: Vector2, cor: Color, tam: float, d: float) -> void:
	_quadro(pai, p, tam * 0.85, 0, cor, 0.0, d * 1.25)

static func corte(pai: Node, p: Vector2, cor: Color, ang: float, comp: float) -> void:
	_quadro(pai, p, comp, 1, cor, ang, 0.27)

## Um pedacinho do rastro: fica parado, encolhe em dois saltos e some.
static func rastro(pai: Node, p: Vector2, cor: Color, lado: float) -> void:
	var s := UI.sprite(faisca(0), lado, p.snapped(Vector2.ONE * P), cor)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.material = UI.aditivo()
	pai.add_child(s)
	var w := s.create_tween()
	for k in 2:
		w.tween_interval(0.07)
		w.tween_callback(func(): s.scale *= 0.62)
	w.tween_interval(0.07)
	w.tween_callback(s.queue_free)
