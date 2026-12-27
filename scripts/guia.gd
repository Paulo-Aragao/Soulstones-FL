class_name Guia
extends Node
## Tutorial em jogo: uma aula por vez, no momento em que a mecanica aparece.
## Textos e ordem ficam em LICOES. As aulas vistas ficam em jogo.cfg, chave "guia".
## Mecanica nova: aula em LICOES, gatilho em evento(), condicao em _pronta() e destaque em _alvos().

const LICOES := [
	{"id": "objetivo", "titulo": "Seu objetivo", "icones": [],
		"texto": "Derrube os 3 heróis do rival, do outro lado da mesa, para vencer. Os que ficam do lado das suas gemas são seus."},
	{"id": "frente", "titulo": "Seu herói da frente", "icones": ["golpe"],
		"texto": "Só o herói da frente luta. No fim do seu turno ele dá o golpe. Os dois de trás ajudam de fora, sem bater."},
	{"id": "gemas", "titulo": "Gemas", "icones": ["gema"],
		"texto": "No começo do seu turno você ganha 3 gemas. Elas pagam cartas e trocas. A gema que sobrar some no fim do turno."},
	{"id": "carta", "titulo": "Jogue uma carta", "icones": ["dano"], "feito": ["play", "end"],
		"texto": "Arraste uma carta para cima, ou toque nela duas vezes. O número no canto é o custo em gemas."},
	{"id": "ataque", "titulo": "O golpe", "icones": ["golpe"],
		"texto": "Seu herói da frente bateu! O número no botão ATACAR é o golpe dele. Depois o turno passa para o rival."},
	{"id": "carga", "titulo": "Cargas", "icones": ["carga"],
		"texto": "Herói de trás junta 1 carga por turno, até 3 (raio amarelo). Quanto mais carga, mais forte ele entra na frente."},
	{"id": "troca", "titulo": "A troca", "icones": ["gema", "entra"], "feito": ["swap", "end"],
		"texto": "Arraste um herói de trás até a frente. Custa 1 gema e só dá para fazer uma vez por turno."},
	{"id": "entrada", "titulo": "Apoio e Entrada", "icones": ["apoia", "entra"],
		"texto": "Bandeira azul (Apoio): ajuda enquanto ele está atrás, de graça. Seta amarela (Entrada): o que ele faz ao entrar na frente. A Entrada gasta todas as cargas."},
	{"id": "caiu", "titulo": "Um herói caiu", "icones": ["entra"], "feito": ["choose"],
		"texto": "Escolha quem entra no lugar. Essa entrada é grátis e também dispara a Entrada de quem entra."},
	{"id": "queda", "titulo": "Um herói a menos", "icones": ["perde"],
		"texto": "Herói que cai não volta. Quem perder os 3 heróis perde o duelo."},
	{"id": "apoio", "titulo": "Apoio em ação", "icones": ["apoia"],
		"texto": "Um herói de trás acabou de agir pelo Apoio. Ele vale enquanto está vivo e atrás, sem gastar gema nem carta."},
	{"id": "escudo", "titulo": "Escudo", "icones": ["escudo"],
		"texto": "O escudo segura o dano antes da vida. Só protege quem está na frente, e some no começo do próximo turno de quem o recebeu."},
	{"id": "cura", "titulo": "Cura", "icones": ["cura"],
		"texto": "Cura devolve vida ao herói, sem passar da vida máxima."},
	{"id": "veneno", "titulo": "Veneno", "icones": ["veneno"],
		"texto": "No começo do turno do dono, o herói perde vida igual ao seu veneno. Depois, todo o veneno some. Escudo não protege."},
	{"id": "roubo", "titulo": "Roubar e descartar", "icones": ["rouba", "descarta"],
		"texto": "Roubar pega uma carta ao acaso da mão do rival. Descartar manda uma carta dele para o descarte."},
	{"id": "furia", "titulo": "Fúria", "icones": ["golpe"],
		"texto": "A partir da rodada 5, o golpe da frente cresce 1 por rodada, dos dois lados. Duelo longo não se arrasta."},
]

## Aulas ja vistas (id -> true). Guardado em jogo.cfg.
static var vistos := {}

static func carregar(lista: Array) -> void:
	vistos = {}
	for x in lista: vistos[str(x)] = true

static func lista() -> Array:
	return vistos.keys()

static func gravar() -> void:
	var c := ConfigFile.new()
	c.load("user://jogo.cfg")
	c.set_value("j", "guia", lista())
	c.save("user://jogo.cfg")

static func zerar() -> void:
	vistos = {}
	gravar()

static func licao(id: String) -> Dictionary:
	for l in LICOES:
		if l.id == id: return l
	return {}

var b: Battle
var ativo := false
var mostrando := false
var fechando := false
var aula: Dictionary = {}
var marcas: Dictionary = {}     # o que aconteceu neste duelo, para as aulas de mecanica
var capa: CanvasLayer
var veu: ColorRect
var mat: ShaderMaterial
var cartao: Control
var l_prog: Label
var l_tit: Label
var l_txt: Label
var caixa_ic: HBoxContainer
var bt_ok: Control
var pilula: Control
var l_pilula: Label
var tw_pilula: Tween
var atuais: Array = []   # buracos ja animados, em pixels da tela
var alvos: Array = []    # buracos de destino, recalculados a cada quadro

func preparar(batalha: Battle) -> void:
	b = batalha
	ativo = true
	capa = CanvasLayer.new()
	capa.layer = 7
	add_child(capa)
	veu = ColorRect.new()
	veu.size = Mesa.tam()
	veu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mat = ShaderMaterial.new()
	mat.shader = load("res://shaders/guia.gdshader")
	veu.material = mat
	mat.set_shader_parameter("tam", Mesa.tam())
	veu.visible = false
	capa.add_child(veu)
	cartao = UI.painel(Rect2(70, 1000, 940, 500), Color(0.05, 0.06, 0.12, 0.97), Color("e8c77a"))
	cartao.visible = false
	capa.add_child(cartao)
	l_prog = UI.label("", 26, Color("e8c77a"))
	l_prog.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	cartao.add_child(UI.caixa(l_prog, Rect2(40, 24, 480, 40)))
	cartao.add_child(UI.botao("PULAR TUTORIAL", Rect2(600, 18, 300, 52), Color("9aa0b8"), _pular, 24))
	l_tit = UI.label("", 58, Color("ffe2b0"), UI.titulo(), 10)
	l_tit.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	cartao.add_child(UI.caixa(l_tit, Rect2(40, 74, 860, 80)))
	l_txt = UI.label("", 36, Color.WHITE, null, 8)
	l_txt.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	l_txt.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	l_txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cartao.add_child(UI.caixa(l_txt, Rect2(40, 162, 860, 176)))
	caixa_ic = UI.linha([], Rect2(40, 344, 860, 50), 40)
	caixa_ic.alignment = BoxContainer.ALIGNMENT_BEGIN
	cartao.add_child(caixa_ic)
	bt_ok = UI.botao("ENTENDI", Rect2(230, 404, 480, 78), Color("ff8a3c"), _ok, 40)
	cartao.add_child(bt_ok)
	pilula = UI.painel(Rect2(40, 404, 860, 78), Color(0.1, 0.08, 0.02, 0.97), Color("ffd257"))
	pilula.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pilula.visible = false
	cartao.add_child(pilula)
	l_pilula = UI.label("", 30, Color("fff0c0"), UI.titulo(), 8)
	pilula.add_child(UI.caixa(l_pilula, Rect2(0, 0, 860, 78)))

func _process(dt: float) -> void:
	capa.visible = not b.menu_aberto()      # pausa aberta com a aula na tela: a aula some e volta depois
	if not mostrando or aula.is_empty(): return
	alvos = _alvos(aula.id)
	var k := 1.0 - exp(-12.0 * dt)
	var n := mini(alvos.size(), 4)
	while atuais.size() < n:
		var nasce: Rect2 = alvos[atuais.size()]
		atuais.append(Rect2(nasce.get_center(), Vector2.ZERO))
	while atuais.size() > n: atuais.pop_back()
	var arr := PackedVector4Array()
	for i in 4:
		if i < n:
			var a: Rect2 = atuais[i]
			var t: Rect2 = alvos[i]
			a = Rect2(a.position.lerp(t.position, k), a.size.lerp(t.size, k))
			atuais[i] = a
			arr.append(Vector4(a.position.x, a.position.y, a.size.x, a.size.y))
		else:
			arr.append(Vector4.ZERO)
	mat.set_shader_parameter("buracos", arr)
	mat.set_shader_parameter("quantos", n)

## Chamado pela batalha quando a vez volta ao jogador. Mostra a proxima aula pronta.
## Com pausa, simbolos ou detalhe aberto ela espera: Battle chama de novo ao fechar.
func checar() -> void:
	if not ativo or mostrando or b.modal: return
	for l in LICOES:
		if vistos.has(l.id): continue
		if _pronta(l.id):
			_mostrar(l.id)
			return

## Chamado para cada evento de regra, antes de tocar a animacao.
func evento(e: Dictionary) -> void:
	if not ativo: return
	match e.t:
		"strike":
			if e.s == 0: marcas["golpe"] = true
		"enter":
			if e.s == 0 and e.troca: marcas["entrou"] = true
		"ko": marcas["ko"] = true
		"passive": marcas["apoio"] = _acha(e.s, e.id)
		"shield": marcas["escudo"] = Vector2i(e.s, b.r_f[e.s])
		"heal":
			if e.n > 0: marcas["cura"] = Vector2i(e.s, e.i)
		"poison":
			if e.has("n"): marcas["veneno"] = Vector2i(e.s, e.i)
		"steal", "discard": marcas["roubo"] = true
		"furia": marcas["furia"] = true

## Chamado quando o jogador faz uma acao. Completa a aula que pede essa acao.
func agiu(a: String) -> void:
	if not mostrando or aula.is_empty(): return
	var feito: Array = aula.get("feito", [])
	if a in feito and not fechando: _feito()

func encerrar() -> void:
	ativo = false
	mostrando = false
	fechando = false
	aula = {}
	if veu: veu.visible = false
	if cartao: cartao.visible = false

# ---------- exibicao ----------
func _mostrar(id: String) -> void:
	aula = licao(id)
	mostrando = true
	fechando = false
	atuais = []
	alvos = _alvos(id)
	var lugar := Mesa.lugar_aula(alvos, cartao.size)
	var n := 0
	for k in LICOES.size():
		if LICOES[k].id == id: n = k + 1
	l_prog.text = "AULA %d DE %d" % [n, LICOES.size()]
	l_tit.text = aula.titulo
	l_txt.text = aula.texto
	l_txt.visible_ratio = 0.0
	var itens: Array = []
	for ic in aula.icones: itens.append([ic, ""])
	UI.encher(caixa_ic, itens, 40)
	var acao: Array = aula.get("feito", [])
	bt_ok.visible = acao.is_empty()
	pilula.visible = not acao.is_empty()
	if not acao.is_empty():
		l_pilula.text = _dica(id)
		_pulsa_pilula()
	veu.visible = true
	cartao.visible = true
	veu.modulate.a = 0.0
	veu.create_tween().tween_property(veu, "modulate:a", 1.0, 0.35)
	cartao.position = lugar + Vector2(0, 60)
	cartao.modulate.a = 0.0
	var t := cartao.create_tween().set_parallel()
	t.tween_property(cartao, "position:y", lugar.y, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(cartao, "modulate:a", 1.0, 0.25)
	l_txt.create_tween().tween_property(l_txt, "visible_ratio", 1.0, clampf(aula.texto.length() * 0.016, 0.5, 2.4))
	Sfx.play("pick", 1.15)

## A tela mudou de formato: a aula aberta vai para o lugar certo.
func girar() -> void:
	veu.size = Mesa.tam()
	mat.set_shader_parameter("tam", Mesa.tam())
	if not mostrando or aula.is_empty(): return
	await get_tree().create_timer(0.35).timeout      # espera os herois chegarem
	if mostrando and not aula.is_empty(): cartao.position = Mesa.lugar_aula(_alvos(aula.id), cartao.size)

func _pulsa_pilula() -> void:
	if tw_pilula: tw_pilula.kill()
	pilula.scale = Vector2.ONE
	tw_pilula = pilula.create_tween().set_loops()
	tw_pilula.tween_property(pilula, "scale", Vector2.ONE * 1.03, 0.5).set_trans(Tween.TRANS_SINE)
	tw_pilula.tween_property(pilula, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_SINE)

func _ok() -> void:
	Sfx.play("click")
	_concluir()

func _feito() -> void:
	fechando = true
	l_pilula.text = "BOA!"
	pilula.modulate = Color(0.7, 1.5, 0.8)
	Sfx.play("gem", 1.4)
	await get_tree().create_timer(0.7, true, false, true).timeout
	_concluir()

func _concluir() -> void:
	if aula.is_empty(): return
	vistos[aula.id] = true
	gravar()
	aula = {}
	if tw_pilula: tw_pilula.kill()
	var t := cartao.create_tween().set_parallel()
	t.tween_property(cartao, "modulate:a", 0.0, 0.22)
	t.tween_property(cartao, "position:y", cartao.position.y + 40, 0.22)
	veu.create_tween().tween_property(veu, "modulate:a", 0.0, 0.3)
	await t.finished
	mostrando = false
	fechando = false
	veu.visible = false
	cartao.visible = false
	checar()

func _pular() -> void:
	Sfx.play("click")
	for l in LICOES: vistos[l.id] = true
	gravar()
	encerrar()

# ---------- quando cada aula fica pronta ----------
func _pronta(id: String) -> bool:
	match id:
		"objetivo": return true
		"frente": return vistos.has("objetivo")
		"gemas": return vistos.has("frente")
		"carta": return vistos.has("gemas")
		"ataque": return vistos.has("carta") and marcas.has("golpe")
		"carga": return vistos.has("carta") and _tem_carga_atras()
		"troca": return vistos.has("carga") and b.r.can_swap() and _tem_carga_atras()
		"entrada": return marcas.has("entrou")
		"caiu": return b.r.pending == 0
		"queda": return marcas.has("ko")
		"apoio": return marcas.has("apoio")
		"escudo": return marcas.has("escudo")
		"cura": return marcas.has("cura")
		"veneno": return marcas.has("veneno")
		"roubo": return marcas.has("roubo")
		"furia": return marcas.has("furia")
	return false

func _tem_carga_atras() -> bool:
	for i in 3:
		if i != b.r_f[0] and b.r.s[0].h[i][1] > 0 and b.r.s[0].h[i][2] >= 1: return true
	return false

func _tem_pagavel() -> bool:
	for c in b.mao:
		if Data.CARTAS[c.id].custo <= b.r.s[0].gems: return true
	return false

func _acha(p: int, id: String) -> Vector2i:
	for i in 3:
		if b.hv[p][i].id == id and not b.hv[p][i].morto: return Vector2i(p, i)
	return Vector2i(p, 0)

func _dica(id: String) -> String:
	match id:
		"carta": return "Arraste uma carta para cima" if _tem_pagavel() else "Nenhuma carta cabe nas gemas: toque em ATACAR"
		"troca": return "Arraste um herói de trás até a frente"
		"caiu": return "Toque no herói que vai entrar"
	return ""

# ---------- onde fica o destaque ----------
func _alvos(id: String) -> Array:
	var a: Array = []
	match id:
		"objetivo": a = _vivos(1)
		"frente": a = [_heroi(0, b.r_f[0])]
		"gemas": a = [Mesa.v("r_gemas")]
		"carta": a = [Mesa.v("r_mao")]
		"ataque": a = [b.bt_fim.get_global_rect().grow(8.0), _heroi(0, b.r_f[0])]
		"carga": a = _vivos(0, true)
		"troca": a = _com_carga_atras() + [_heroi(0, b.r_f[0])]
		"entrada": a = [_heroi(0, b.r_f[0])]
		"caiu": a = _vivos(0, true)
		"queda": a = _vivos(0) + _vivos(1)
		"apoio": a = _da_marca("apoio")
		"escudo": a = _da_marca("escudo")
		"cura": a = _da_marca("cura")
		"veneno": a = _da_marca("veneno")
		"roubo": a = [Mesa.v("r_mao")]
		"furia": a = [_heroi(0, b.r_f[0]), _heroi(1, b.r_f[1])]
	return a

func _da_marca(chave: String) -> Array:
	if not marcas.has(chave): return []
	var v: Vector2i = marcas[chave]
	return [_heroi(v.x, v.y)]

func _heroi(p: int, i: int) -> Rect2:
	var h: HeroView = b.hv[p][i]
	var t := h.get_global_transform_with_canvas()
	var s := t.get_scale()
	return Rect2(t.origin - HeroView.TAM * s * 0.5, HeroView.TAM * s).grow(14.0)

func _vivos(p: int, so_banco := false) -> Array:
	var a: Array = []
	for i in 3:
		if so_banco and i == b.r_f[p]: continue
		if not b.hv[p][i].morto: a.append(_heroi(p, i))
	return a

func _com_carga_atras() -> Array:
	var a: Array = []
	for i in 3:
		if i != b.r_f[0] and b.r.s[0].h[i][1] > 0 and b.r.s[0].h[i][2] >= 1: a.append(_heroi(0, i))
	return a
