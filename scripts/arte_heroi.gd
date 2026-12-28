class_name ArteHeroi
extends RefCounted
## Monta a imagem da carta do heroi: cenario, personagem e moldura.
## Sprite, cenario, posicao e zoom vem de assets/herois/herois.json, editado por EDITAR_HEROIS.bat.
## A mesma conta existe em tools/editor/index.html (funcao compor). Mudou aqui, mude la.
const PASTA := "res://assets/herois/"
const PASSO := 6                       # um pixel da moldura = 6 pontos
const TAM := Vector2i(78, 107) * PASSO # 468 x 642
const MEIO := Vector2i(234, 321)       # centro da janela, onde fica o meio do cenario
const TOPO := 90                       # linha onde comeca o sprite com y = 0
const PADRAO := {"sprite": "", "x": 0, "y": 0, "zoom": 75, "fundo": "", "fundo_x": 0, "fundo_y": 0, "fundo_zoom": 100}
static var _conf := {}
static var _pronto := {}               # id -> textura
static var _soltas := {}               # id -> camadas separadas, para o efeito 3D
static var _marca := ""
static var _pecas := {}                # moldura e janela ja ampliadas

static func textura(id: String) -> Texture2D:
	_confere()
	if not _pronto.has(id): _pronto[id] = ImageTexture.create_from_image(_compor(id))
	return _pronto[id]

## Cenario, personagem e moldura separados, no tamanho original (o shader amplia).
## Os retangulos (x, y, largura, altura) sao em pontos, a partir do centro da carta. Mesma conta de _compor.
static func camadas(id: String) -> Dictionary:
	_confere()
	if _soltas.has(id): return _soltas[id]
	var c: Dictionary = PADRAO.merged(_conf.get(id, {}), true)
	var re: String = Data.HEROIS[id].reino
	var d := {"base": Data.REINOS[re].cor.lerp(Color("140e1e"), 0.6),
		"moldura": _solta(UI.arte("heroes/moldura_" + re).get_image()), "janela": _solta(UI.arte("heroes/janela").get_image()),
		"fundo": null, "fundo_r": Vector4(0, 0, 1, 1), "heroi": null, "heroi_r": Vector4(0, 0, 1, 1)}
	var f := _imagem(c.fundo)
	if f:
		var t := Vector2(f.get_size()) * PASSO * maxf(c.fundo_zoom, 1.0) / 100.0
		d.fundo = _solta(f)
		d.fundo_r = Vector4(c.fundo_x - t.x / 2.0, c.fundo_y - t.y / 2.0, t.x, t.y)
	var s := _imagem(c.sprite)
	if s:
		var e: float = PASSO * maxf(c.zoom, 1.0) / 100.0
		var g := _contorno(s)
		d.heroi = _solta(g)
		d.heroi_r = Vector4(c.x - s.get_width() * e / 2.0 - e, TOPO - MEIO.y + c.y - e, g.get_width() * e, g.get_height() * e)
	_soltas[id] = d
	return d

## Copia com a cor ja multiplicada pela transparencia: sem isso, a borda suave puxa cor de pixel invisivel.
static func _solta(i: Image) -> ImageTexture:
	i = i.duplicate()
	if i.is_compressed(): i.decompress()
	i.clear_mipmaps()
	i.convert(Image.FORMAT_RGBA8)
	i.premultiply_alpha()
	i.generate_mipmaps()
	return ImageTexture.create_from_image(i)

## Monta todas aos poucos durante o menu, para a escolha do time abrir sem travar no celular.
static func adianta(no: Node) -> void:
	for id in Data.ORDEM:
		for q in 2:
			if not is_instance_valid(no) or not no.is_inside_tree(): return
			await no.get_tree().process_frame
		textura(id)
		camadas(id)

## No computador do autor, percebe quando o JSON ou um desenho mudou: basta reabrir a tela.
static func _confere() -> void:
	var m := "lido"
	if OS.has_feature("editor"):
		m = str(FileAccess.get_modified_time(PASTA + "herois.json"))
		for id in _conf:
			for c in ["sprite", "fundo"]: m += "," + str(FileAccess.get_modified_time(PASTA + str(_conf[id].get(c, ""))))
	if m == _marca and _conf: return
	_pronto.clear(); _soltas.clear()
	var j = JSON.parse_string(FileAccess.get_file_as_string(PASTA + "herois.json"))
	if j is Dictionary: _conf = j
	else: push_error("herois.json nao pode ser lido. Abra EDITAR_HEROIS.bat e salve de novo.")
	_marca = m

static func _imagem(nome: String) -> Image:
	var c := PASTA + nome
	var i: Image
	if nome == "": return null
	if OS.has_feature("editor"):       # direto do arquivo, sem esperar a importacao do Godot
		if not FileAccess.file_exists(c): return null
		i = Image.new()
		if i.load_png_from_buffer(FileAccess.get_file_as_bytes(c)) != OK: return null
	elif ResourceLoader.exists(c): i = load(c).get_image()
	if i == null or i.is_empty(): return null
	if i.is_compressed(): i.decompress()
	i.convert(Image.FORMAT_RGBA8)
	return i

static func _peca(nome: String) -> Image:
	if _pecas.has(nome): return _pecas[nome]
	var i := UI.arte("heroes/" + nome).get_image()
	if i.is_compressed(): i.decompress()
	i.convert(Image.FORMAT_RGBA8)
	i.resize(TAM.x, TAM.y, Image.INTERPOLATE_NEAREST)
	_pecas[nome] = i
	return i

## Desenha i ampliada em cima de o. Recorta antes, para um cenario enorme nao pesar.
static func _poe(o: Image, i: Image, esc: float, canto: Vector2) -> void:
	var a := (-canto / esc).floor().max(Vector2.ZERO)
	var b := ((Vector2(TAM) - canto) / esc).ceil().min(Vector2(i.get_size()))
	if b.x <= a.x or b.y <= a.y: return
	var p := (canto + a * esc).round()
	var q := (canto + b * esc).round()
	if q.x <= p.x or q.y <= p.y: return
	var r := i.get_region(Rect2i(a, b - a))
	r.resize(int(q.x - p.x), int(q.y - p.y), Image.INTERPOLATE_NEAREST)
	var tudo := Rect2i(Vector2i.ZERO, r.get_size())
	if i.detect_alpha() == Image.ALPHA_NONE: o.blit_rect(r, tudo, Vector2i(p))   # opaca: copia direto, mais rapido
	else: o.blend_rect(r, tudo, Vector2i(p))

## Contorno escuro de 1 pixel, para o personagem saltar do cenario.
static func _contorno(s: Image) -> Image:
	var t := s.get_size()
	var g := Image.create_empty(t.x + 2, t.y + 2, false, Image.FORMAT_RGBA8)
	var tinta := Image.create_empty(t.x, t.y, false, Image.FORMAT_RGBA8)
	tinta.fill(Color("100a18"))
	for y in 3:
		for x in 3: g.blend_rect_mask(tinta, s, Rect2i(Vector2i.ZERO, t), Vector2i(x, y))
	g.blend_rect(s, Rect2i(Vector2i.ZERO, t), Vector2i.ONE)
	return g

static func _compor(id: String) -> Image:
	var c: Dictionary = PADRAO.merged(_conf.get(id, {}), true)
	var re: String = Data.HEROIS[id].reino
	var o := Image.create_empty(TAM.x, TAM.y, false, Image.FORMAT_RGBA8)
	o.fill(Data.REINOS[re].cor.lerp(Color("140e1e"), 0.6))
	var f := _imagem(c.fundo)
	if f:
		var e: float = PASSO * maxf(c.fundo_zoom, 1.0) / 100.0
		_poe(o, f, e, Vector2(MEIO) + Vector2(c.fundo_x, c.fundo_y) - Vector2(f.get_size()) * e / 2.0)
	var s := _imagem(c.sprite)
	if s:
		var e: float = PASSO * maxf(c.zoom, 1.0) / 100.0
		_poe(o, _contorno(s), e, Vector2(MEIO.x + c.x - s.get_width() * e / 2.0 - e, TOPO + c.y - e))
	var r := Image.create_empty(TAM.x, TAM.y, false, Image.FORMAT_RGBA8)
	r.blit_rect_mask(o, _peca("janela"), Rect2i(Vector2i.ZERO, TAM), Vector2i.ZERO)
	r.blend_rect(_peca("moldura_" + re), Rect2i(Vector2i.ZERO, TAM), Vector2i.ZERO)
	return r
