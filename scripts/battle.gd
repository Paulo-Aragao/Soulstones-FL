class_name Battle
extends Node2D
## Tela da luta. As regras decidem; aqui os eventos viram animacao, som e impacto.
signal acabou(venceu: bool)
signal sair
signal abandono      # duelo entre pessoas: a conexao acabou no meio da luta

## Posicoes: scripts/mesa.gd, uma tabela para cada formato de tela.

var r := Rules.new()
var nivel := 0
var rival := {}
var time: Array = []
var post: ShaderMaterial
var fx := FX.new()
var palco := Node2D.new()
var fundo: Sprite2D
var hv := [[], []]
var mao: Array[CardView] = []
var mao_ini: Array[Sprite2D] = []
var gemas := [[], []]
var n_gem := [0, 0]
var l_dica: Label
var bt_fim: Control
var ui := Node2D.new()
var ocupado := true
var fim := false
var arr: Node2D = null       # o que esta sendo arrastado
var arr_ini := Vector2.ZERO
var arr_moveu := false
var sob: CardView = null
var sel: CardView = null
var modal: Control = null
var combo := 0
var origem := Vector2.ZERO
var atacante: HeroView = null
var carta_mesa: CardView = null
var robo := false
var guia: Guia
var pvp: Pvp = null            # preenchido quando o rival e outra pessoa
var esperando := false         # parado ate o rival mandar a jogada

func v() -> float:
	return 1.6 if Sfx.rapido else 1.0

func wait(t: float) -> void:
	var w := create_tween()
	w.tween_interval(t / v())
	await w.finished

func _ready() -> void:
	origem = Mesa.v("centro")
	add_child(palco)
	fundo = Sprite2D.new()
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/fundo.gdshader")
	m.set_shader_parameter("cor_a", Data.cor(rival.time[0]))
	m.set_shader_parameter("cor_b", Data.cor(time[0]))
	fundo.material = m
	palco.add_child(fundo)
	_cenario()
	fx.palco = palco; fx.post = post
	if pvp:
		pvp.montar(r)
		pvp.jogada.connect(_do_rival)
		pvp.caiu.connect(_do_rival)
		pvp.instavel.connect(func(x: bool): toast("Conexão instável, tentando voltar" if x else "Conexão de volta", 4.0 if x else 1.4))
	else: r.setup(time, rival.time, randi() % 2)
	r.take()
	for p in 2:
		for i in 3:
			var h := HeroView.new((time if p == 0 else rival.time)[i], p, i)
			palco.add_child(h)
			h.position = Mesa.v("fora")[p]
			hv[p].append(h)
	_espelha()
	PoseHeroi.adianta(self, time + rival.time)
	palco.add_child(ui)
	_hud()
	if not robo and not pvp:      # contra uma pessoa nao ha aula: o outro ficaria esperando
		guia = Guia.new()
		add_child(guia)
		guia.preparar(self)
	palco.add_child(fx)
	fx.z_index = 40
	Sfx.musica("bgm")
	_abertura()

## Cenario e vagalumes no formato atual. A margem extra cobre o tremor.
func _cenario() -> void:
	var f := UI.fundo(rival.bg, Mesa.tam())
	fundo.texture = f.texture; fundo.centered = false
	fundo.scale = f.scale * 1.11; fundo.position = -Mesa.tam() * 0.055
	UI.nitido(fundo)
	f.free()
	fundo.material.set_shader_parameter("deitada", Mesa.deitada)
	if vagalumes: vagalumes.queue_free()
	vagalumes = _vagalumes()
	palco.add_child(vagalumes)
	palco.move_child(vagalumes, 1)
var vagalumes: CPUParticles2D

## A janela mudou de formato. So e chamado com o jogo parado (ver pode_girar).
func girar() -> void:
	var pausado := modal != null and modal.has_meta("pausa")
	modal = null; sob = null; sel = null; arr = null
	_chip(null)
	_tira_faixa()
	if is_instance_valid(ultimo_toast): ultimo_toast.queue_free()
	if pulso: pulso.kill(); pulso = null
	for c in ui.get_children(): c.queue_free()
	gemas = [[], []]
	mao_ini.clear()
	n_gem = [0, 0]
	origem = Mesa.v("centro")
	fx.foco = Mesa.meio()
	_cenario()
	_espelha()
	_hud()
	for p in 2: _gem(p, r.s[p].gems)
	_mao_ini(r.s[1].hand.size())
	arrumar(0.3)
	_leque()
	atualizar()
	_previa({})
	if guia: guia.girar()
	_dicas()
	if pausado: _pausa()      # mudou o formato pela pausa: ela continua aberta
	_aula_depois.call_deferred()

## Deitada, os times ficam frente a frente: a arte do rival olha para o jogador. Em pe, ninguem vira.
func _espelha() -> void:
	for h in hv[1]: h.espelhar(Mesa.deitada)

func pode_girar() -> bool:
	return (not ocupado or esperando) and not arr

func _vagalumes() -> CPUParticles2D:
	var c := CPUParticles2D.new()
	c.position = Mesa.meio()
	c.material = UI.aditivo()
	c.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE; c.emission_rect_extents = Mesa.meio() + Vector2(20, 0)
	c.amount = 46; c.lifetime = 7.0; c.preprocess = 7.0
	c.gravity = Vector2(0, -8); c.initial_velocity_min = 10; c.initial_velocity_max = 40; c.spread = 180
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 0)); g.set_color(1, Color(1, 1, 1, 0)); g.add_point(0.5, Color.WHITE)
	c.color_ramp = g
	c.color = Color(1.2, 1.5, 1.0, 0.8)
	FxPx.particulas(c, 11.0, 0)
	return c

func _hud() -> void:
	var n := UI.label(rival.nome, 44, Color("ffe2b0"), UI.titulo(), 12)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if Mesa.v("nome_dir") else HORIZONTAL_ALIGNMENT_LEFT
	ui.add_child(UI.caixa(n, Mesa.v("nome")))
	ui.add_child(UI.botao("II", Mesa.v("pausa"), Color("b9a06a"), _pausa, 40))
	for p in 2:
		for k in 8:
			var pos: Vector2 = Mesa.v("gema")[p] + Vector2(k * Mesa.v("gema_passo")[p], 0)
			var w: float = Mesa.v("gema_tam")[p]
			var s := UI.sprite(UI.tex("gem"), w * 0.84, pos)
			var f := UI.sprite(UI.tex("gem_frame"), w, pos)
			ui.add_child(f); ui.add_child(s)
			s.set_meta("b", s.scale); s.set_meta("f", f)
			gemas[p].append(s)
	l_dica = UI.label("", 30, Color("fff0c0"), null, 12)
	ui.add_child(UI.caixa(l_dica, Mesa.v("dica")))
	l_dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	bt_fim = UI.botao("ATACAR", Mesa.v("atacar"), Color("ff8a3c"), _bt_fim, 44)
	bt_fim.mouse_entered.connect(func(): if not ocupado: _previa({"a": "end"}))
	bt_fim.mouse_exited.connect(func(): _previa({}))
	ui.add_child(bt_fim)
	_gem(0, 0); _gem(1, 0)

func _gem(p: int, n: int) -> void:
	for k in 8:
		var s: Sprite2D = gemas[p][k]
		var on := k < n
		var vis: bool = k < maxi(3, n)
		s.position.x = Mesa.v("gema")[p].x + k * minf(Mesa.v("gema_passo")[p], Mesa.v("gema_larg")[p] / maxi(1, n))
		s.get_meta("f").position.x = s.position.x
		s.visible = vis; s.get_meta("f").visible = vis
		s.modulate = Color(0.35, 1.0, 1.7) if on else Color(0.09, 0.10, 0.16)
		if on and k >= n_gem[p]:
			s.scale = s.get_meta("b") * 2.0
			create_tween().tween_property(s, "scale", s.get_meta("b"), 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			if p == 0: Sfx.play("gem", 1.0 + k * 0.12, 0.7)
		elif not on and k < n_gem[p] and vis:
			fx.estouro(s.global_position, Color(0.3, 0.9, 1.4), 8, 260, 18)
	n_gem[p] = n

func pos_banco(p: int, i: int) -> Vector2:
	var k := 0
	for j in 3:
		if j == r_f[p]: continue
		if j == i: return Mesa.v("banco")[p][k]
		k += 1
	return Mesa.v("banco")[p][0]
var r_f := [0, 0]   # frente mostrada na tela

func arrumar(d := 0.45) -> void:
	for p in 2:
		for i in 3:
			var h: HeroView = hv[p][i]
			if h.morto: continue
			var f: bool = i == r_f[p]
			h.set_frente(f)
			h.z_index = 3 if f else 1
			h.ir(Mesa.v("frente")[p] if f else pos_banco(p, i), Mesa.v("e_frente") if f else Mesa.v("e_banco"), d)

func _abertura() -> void:
	bt_fim.modulate.a = 0.0
	await wait(0.35)
	for p in [1, 0]:
		for i in 3:
			var h: HeroView = hv[p][i]
			var f := i == 0
			h.set_frente(f); h.z_index = 3 if f else 1
			h.ir(Mesa.v("frente")[p] if f else pos_banco(p, i), Mesa.v("e_frente") if f else Mesa.v("e_banco"), 0.5)
			Sfx.play("whoosh", 1.0 + i * 0.1, 0.6)
			await wait(0.13)
		fx.tremer(0.25)
	Sfx.play("enter")
	fx.onda(Mesa.v("centro"))
	await faixa("DUELO!", Color("ffcf70"), 0.8)
	for x in r.s[0].hand: _nova_carta(x[0], x[1]); Sfx.play("draw", 1.0 + mao.size() * 0.05); await wait(0.09)
	_mao_ini(r.s[1].hand.size())
	r.start()
	await tocar(r.take())
	_seguir()

# ---------------- mao ----------------
func _nova_carta(u: int, c: String, de: Vector2 = Mesa.v("deck")) -> CardView:
	var cv := CardView.new(c, u)
	palco.add_child(cv)
	palco.move_child(cv, ui.get_index())
	cv.position = de; cv.scale = Vector2.ONE * 0.2; cv.rotation = 1.2
	mao.append(cv)
	_leque()
	return cv

func _leque() -> void:
	var n := mao.size()
	var passo := minf(Mesa.v("mao_passo"), Mesa.v("mao_larg") / maxf(1, n - 1))
	var meio: Vector2 = Mesa.v("mao")
	var lx: Vector2 = Mesa.v("lupa_x")
	for i in n:
		var c := mao[i]
		if c == arr: continue
		var k := i - (n - 1) / 2.0
		c.alvo = meio + Vector2(k * passo, k * k * Mesa.v("mao_curva"))
		c.alvo_rot = k * 0.035
		c.alvo_esc = Mesa.v("mao_esc")
		c.frente_n.modulate = Color.WHITE if c.pagavel or c == sob or c == sel else Color(0.66, 0.66, 0.74)
		c.z_index = 10 + i
		c.explicar(c == sob or c == sel)
		if c == sob or c == sel:
			c.alvo = Vector2(clampf(c.alvo.x, lx.x, lx.y), Mesa.v("lupa_y"))
			c.alvo_rot = 0.0; c.alvo_esc = Mesa.v("lupa_esc"); c.z_index = 30
		elif sob or sel:
			var d := i - mao.find(sel if sel else sob)
			c.alvo.x += signf(d) * 60.0 / absf(d)

func _mao_ini(n: int) -> void:
	while mao_ini.size() > n: mao_ini.pop_back().queue_free()
	while mao_ini.size() < n:
		var s := UI.sprite(UI.tex("cardback"), 78, Mesa.v("deck_ini"))
		ui.add_child(s); mao_ini.append(s)
	for i in n:
		var k := i - (n - 1) / 2.0
		create_tween().tween_property(mao_ini[i], "position", Mesa.v("mao_ini") + Vector2(k * 44, k * k * 1.5), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		mao_ini[i].rotation = k * 0.06

func atualizar() -> void:
	var meu := r.active == 0 and r.pending < 0 and r.winner < 0
	for c in mao: c.set_pagavel(meu and not ocupado and Data.CARTAS[c.id].custo <= r.s[0].gems)
	for p in 2:
		for i in 3:
			var h: HeroView = hv[p][i]
			if h.morto: continue
			if i == r_f[p]: h.set_golpe(r.golpe(p))
			h.set_entrada(_cargas(p, i))
			var esc: bool = r.pending == 0 and p == 0 and i != r_f[0]
			h.realce(esc or (p == 0 and i != r_f[0] and meu and not ocupado and r.can_swap() and r.s[0].h[i][2] >= 2))
	var on := meu and not ocupado
	create_tween().tween_property(bt_fim, "modulate", Color.WHITE if on else Color(0.6, 0.6, 0.66), 0.2)
	(bt_fim.get_node("txt") as Label).text = ("ATACAR  %d" % r.golpe(0)) if r.turn > 0 else "PASSAR"
	if r.active == 1: bt_fim.get_node("txt").text = "INIMIGO"
	if pulso: pulso.kill(); bt_fim.scale = Vector2.ONE
	l_dica.text = ""
	if on:
		var algo := false
		for c in mao: algo = algo or c.pagavel
		if not algo and not r.can_swap():
			pulso = create_tween().set_loops()
			pulso.tween_property(bt_fim, "scale", Vector2.ONE * 1.06, 0.4).set_trans(Tween.TRANS_SINE)
			pulso.tween_property(bt_fim, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_SINE)
	var hp: int = r.s[0].h[r.s[0].f][1]
	post.set_shader_parameter("perigo", 0.55 if hp > 0 and hp <= 4 else 0.0)
var pulso: Tween

func _cargas(p: int, i: int) -> int:
	return r.s[p].h[i][2]

var chip: Control
func _chip(h: HeroView) -> void:
	if chip: chip.queue_free(); chip = null
	if not h: return
	var c := _cargas(0, h.idx)
	chip = UI.painel(Rect2(Mesa.v("chip"), Vector2(780, 118)), Color(0.15, 0.11, 0.02, 0.97), Data.IC_COR.carga)
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.z_index = 46
	chip.add_child(UI.linha([["gema", "-1"], ["", "  "], ["carga", str(c)], ["vira", ""]] + Data.entrada_ic(h.id, c), Rect2(0, 0, 780, 114), 58))
	palco.add_child(chip)
	_abre(chip)

# ---------------- entrada do jogador ----------------
func _unhandled_input(e: InputEvent) -> void:
	if fim or robo: return
	if e is InputEventMouseMotion:
		var p: Vector2 = make_input_local(e).position
		if arr: _arrastando(p)
		elif not modal: _sobre(p)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		var p: Vector2 = make_input_local(e).position
		if modal:
			if e.pressed: fechar_modal()
			return
		if e.pressed: _aperta(p)
		elif arr: _solta(p)

func _carta_em(p: Vector2) -> CardView:
	if sel and sel.contem(p): return sel
	if sob and sob.contem(p): return sob
	for i in range(mao.size() - 1, -1, -1):
		if mao[i].contem(p): return mao[i]
	return null

func _sobre(p: Vector2) -> void:
	var c := _carta_em(p) if p.y > Mesa.v("sobe") else null
	if c != sob:
		sob = c
		if c:
			Sfx.play("hover", 1.0 + mao.find(c) * 0.04)
			if not ocupado and c.pagavel: _previa({"a": "play", "i": mao.find(c)})
			else: _previa({})
		else: _previa({})
		_leque()

func _aperta(p: Vector2) -> void:
	arr_ini = p; arr_moveu = false
	if r.pending == 0:
		for h in hv[0]:
			if h.contem(p) and h.idx != r_f[0]: _agir({"a": "choose", "i": h.idx}); return
		return
	var c := _carta_em(p)
	if c: arr = c; Sfx.play("pick"); return
	for lado in [0, 1]:
		for h in hv[lado]:
			if h.contem(p): arr = h; return
	if sel: sel = null; _leque()

func _arrastando(p: Vector2) -> void:
	if not arr_moveu and p.distance_to(arr_ini) > 22:
		arr_moveu = true
		sel = null
		if arr is HeroView and not _pode_trocar(arr): arr = null; return
	if not arr_moveu: return
	if arr is CardView:
		arr.alvo = p; arr.alvo_rot = 0.0; arr.alvo_esc = 0.92; arr.z_index = 35
		_leque()
		var ok: bool = p.y < Mesa.v("linha") and arr.pagavel and not ocupado
		arr.brilho.modulate = Color(1.2, 1.0, 0.4, 0.8) if ok else Color(0.4, 1.0, 0.8, 0.3 if arr.pagavel else 0.0)
		_previa({"a": "play", "i": mao.find(arr)} if ok else {})
	else:
		arr.position = p; arr.z_index = 20
		arr.scale = Vector2.ONE * (Mesa.v("e_banco") + 0.08)
		var ok2 := _sobre_frente(p)
		hv[0][r_f[0]].realce(ok2)
		if not chip: _chip(arr)
		_previa({"a": "swap", "i": arr.idx} if ok2 else {})

func _sobre_frente(p: Vector2) -> bool:
	return Rect2(Mesa.v("frente")[0] - Vector2(230, 300), Vector2(460, 600)).has_point(p)

func _pode_trocar(h: HeroView) -> bool:
	return h.lado == 0 and h.idx != r_f[0] and not ocupado and r.active == 0 and r.can_swap()

func _solta(p: Vector2) -> void:
	var a := arr
	arr = null
	_chip(null)
	_previa({})
	if a is CardView:
		if arr_moveu:
			if p.y < Mesa.v("linha"): _tenta_carta(a)
			else: _leque()
		elif sel == a: sel = null; _tenta_carta(a)
		else: sel = a; sob = null; _leque()
	elif a is HeroView:
		if not arr_moveu: detalhe(a); return
		hv[0][r_f[0]].realce(false)
		if _sobre_frente(p) and _pode_trocar(a): _agir({"a": "swap", "i": a.idx})
		else: arrumar(0.3)

func _tenta_carta(c: CardView) -> void:
	sob = null
	if ocupado or r.active != 0 or not c.pagavel:
		Sfx.play("error")
		if not ocupado and r.active == 0:
			toast("Faltam gemas")
			for s in gemas[0]:
				var w := create_tween()
				for k in 4: w.tween_property(s, "offset:x", 20.0 * (1 if k % 2 == 0 else -1), 0.04)
				w.tween_property(s, "offset:x", 0.0, 0.04)
		_leque()
		return
	_agir({"a": "play", "i": mao.find(c)})

func _bt_fim() -> void:
	if modal or fim or robo: return
	if ocupado or r.active != 0 or r.pending >= 0: Sfx.play("error"); return
	_agir({"a": "end"})

## Mostra na barra de vida quanto o alvo vai perder antes de confirmar.
func _previa(x: Dictionary) -> void:
	if x.is_empty() or r.active != 0 or r.pending >= 0 or r.winner >= 0:
		for h in hv[1]: h.mostrar_previa(h.hp)
		return
	var c := r.clone()
	c.act(x)
	for i in 3: hv[1][i].mostrar_previa(c.s[1].h[i][1])

func detalhe(h: HeroView) -> void:
	var d: Dictionary = Data.HEROIS[h.id]
	Sfx.play("click")
	var lugar: Vector2 = Mesa.v("detalhe")
	if Mesa.deitada and guia and guia.mostrando:      # ao lado do cartao da aula, nao embaixo
		lugar.x = 0.0 if guia.cartao.position.x > 480.0 else 930.0
	modal = UI.painel(Rect2(lugar, Vector2(980, 650)), Color(0.04, 0.05, 0.1, 0.98), Data.cor(h.id))
	modal.z_index = 60
	ui.add_child(modal)
	modal.add_child(UI.caixa(UI.label(d.nome, 60, Color("ffe9c0"), UI.titulo()), Rect2(50, 26, 880, 74)))
	modal.add_child(UI.linha([["cura", "%d/%d   " % [h.hp, Data.VIDA]], ["golpe", "%d   " % d.golpe], ["carga", "%d/%d" % [h.carga, Data.CARGA_MAX]]], Rect2(50, 104, 880, 56), 38))
	for k in 2:
		var y := 180 + k * 160
		var cc: Color = Data.IC_COR.apoia if k == 0 else Data.IC_COR.carga
		modal.add_child(UI.linha([["apoia" if k == 0 else "entra", "ENQUANTO ESTÁ ATRÁS" if k == 0 else "QUANDO ENTRA NA FRENTE", cc]], Rect2(50, y, 880, 50), 32))
		var t := UI.label(d.apoio if k == 0 else d.entrada, 36)
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		modal.add_child(UI.caixa(t, Rect2(50, y + 50, 880, 92)))
	if _pode_trocar(h):
		modal.add_child(UI.botao("ENTRAR  (1 GEMA)", Rect2(240, 514, 500, 104), Data.cor(h.id), func(): fechar_modal(); _agir({"a": "swap", "i": h.idx}), 38))
	else:
		modal.add_child(UI.caixa(UI.label("Toque para fechar", 30, Color("9aa0b8")), Rect2(50, 550, 880, 50)))
	modal.gui_input.connect(func(e: InputEvent): if e is InputEventMouseButton and e.pressed: fechar_modal())
	_abre(modal)

func _abre(m: Control) -> void:
	m.scale = Vector2(0.7, 0.7); m.modulate.a = 0.0
	var t := create_tween().set_parallel()
	t.tween_property(m, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(m, "modulate:a", 1.0, 0.12)

func fechar_modal() -> void:
	if not modal: return
	var m := modal
	modal = null
	var t := create_tween()
	t.tween_property(m, "modulate:a", 0.0, 0.1)
	t.tween_callback(m.queue_free)
	_aula_depois.call_deferred()

## Aula que esperava a janela fechar. Adiada porque SIMBOLOS fecha a pausa e abre outra em seguida.
func _aula_depois() -> void:
	if guia and not modal and not ocupado and not fim: guia.checar()

## Pausa e simbolos cobrem a mesa. O detalhe do heroi nao: ele convive com a aula.
func menu_aberto() -> bool:
	return modal != null and (modal.has_meta("pausa") or modal.has_meta("simbolos"))

func _pausa() -> void:
	if modal or fim: return
	var area: Rect2 = Mesa.v("menu")
	var bts: Array = Mesa.v("menu_bt")
	var tb := Vector2(500, 100)
	modal = UI.painel(area, Color(0.04, 0.05, 0.1, 0.98))
	modal.set_meta("pausa", true)
	modal.z_index = 60
	ui.add_child(modal)
	modal.add_child(UI.caixa(UI.label("PAUSA", 64, Color("ffe2b0"), UI.titulo()), Rect2(0, 40, area.size.x, 90)))
	Telas.opcoes(modal, Mesa.v("menu_op").y)
	modal.add_child(UI.botao("CONTINUAR", Rect2(bts[0], tb), Color("3fe08a"), fechar_modal))
	modal.add_child(UI.botao("SÍMBOLOS", Rect2(bts[1], tb), Data.IC_COR.carga, func(): fechar_modal(); _simbolos()))
	modal.add_child(UI.botao("DESISTIR", Rect2(bts[2], tb), Color("e8364a"), func(): sair.emit()))
	_abre(modal)

func _simbolos() -> void:
	var area: Rect2 = Mesa.v("simbolos")
	modal = UI.painel(area, Color(0.04, 0.05, 0.1, 0.98), Data.IC_COR.carga)
	modal.set_meta("simbolos", true)
	modal.z_index = 60
	ui.add_child(modal)
	modal.add_child(UI.caixa(UI.label("SÍMBOLOS", 60, Color("ffe2b0"), UI.titulo()), Rect2(0, 24, area.size.x, 80)))
	Telas.simbolos(modal, Vector2(30, 120), area.size.x - 60, Mesa.v("simb_col"))
	modal.add_child(UI.caixa(UI.label("Toque para fechar", 30, Color("9aa0b8")), Rect2(0, area.size.y - 70, area.size.x, 50)))
	modal.gui_input.connect(func(e: InputEvent): if e is InputEventMouseButton and e.pressed: fechar_modal())
	_abre(modal)

# ---------------- fluxo ----------------
func _agir(x: Dictionary) -> void:
	if ocupado: return
	if pvp and not r.vale(0, x): arrumar(0.3); _leque(); return
	ocupado = true
	if guia: guia.agiu(x.a)
	_previa({})
	sob = null; sel = null
	if is_instance_valid(ultimo_toast): ultimo_toast.queue_free()
	if x.a == "end": combo = 0
	r.act(x)
	if pvp: pvp.enviar(x, r)
	atualizar()
	await tocar(r.take())
	_seguir()

func _seguir() -> void:
	if r.winner >= 0:
		await _final()
		return
	if pvp and pvp.caido != "" and pvp.fila.is_empty():
		ocupado = true
		abandono.emit()
		return
	var p := r.pending if r.pending >= 0 else r.active
	if p == 0:
		ocupado = false
		atualizar(); _leque()
		if guia: guia.checar()
		_dicas()
		if robo:
			await wait(0.25)
			_agir(AI.choose(r, 2))
		return
	ocupado = true
	atualizar()
	if pvp:
		esperando = true
		if r.pending == 1: faixa_fixa("O RIVAL ESTÁ ESCOLHENDO")
		if not pvp.fila.is_empty(): _do_rival()
		return
	await wait(0.4)
	var x := AI.choose(r, nivel)
	if x.a == "end": await wait(0.25)
	r.act(x)
	await tocar(r.take())
	_seguir()

## Chegou jogada do rival, ou a conexao acabou. Se a tela esta ocupada, _seguir() trata depois.
func _do_rival() -> void:
	if fim: return
	if pvp.fila.is_empty():
		if pvp.caido != "" and (esperando or not ocupado):
			esperando = false
			_seguir()
		return
	if not esperando: return
	esperando = false
	_tira_faixa()
	if pvp.aplicar(r): await tocar(r.take())
	_seguir()

func _dicas() -> void:
	if r.pending == 0:
		faixa_fixa("ESCOLHA QUEM ENTRA")

func tocar(evs: Array) -> void:
	for e in evs: await _ev(e)
	atualizar()

func _hero(e: Dictionary) -> HeroView:
	return hv[e.s][e.i]

func _ev(e: Dictionary) -> void:
	if guia: guia.evento(e)
	match e.t:
		"turn":
			_tira_faixa()
			for h in hv[e.s]: h.set_escudo(0)
			combo = 0
			create_tween().tween_method(func(x: float): fundo.material.set_shader_parameter("lado", x), 1.0 - e.s, float(e.s), 0.5)
			Sfx.play("turn", 1.0 if e.s == 0 else 0.75)
			await faixa("SEU TURNO" if e.s == 0 else "TURNO INIMIGO", Color("6fe8ff") if e.s == 0 else Color("ff6a5a"), 0.35)
			_gem(e.s, e.gems)
		"draw":
			if e.s == 0:
				_nova_carta(e.u, e.c)
				Sfx.play("draw", 1.0 + randf() * 0.1)
				await wait(0.12)
			else:
				_mao_ini(mao_ini.size() + 1)
				Sfx.play("draw", 0.8, 0.5)
				await wait(0.05)
		"charge":
			var h := _hero(e)
			var de := h.position + Vector2(0, 170)
			var para := h.position + Vector2(-60 + (e.v - 1) * 60, -253) * h.scale.x
			fx.orbe(de, para, Data.IC_COR.carga, 0.22, 46, 60)
			await wait(0.16)
			var antes_c := h.carga
			h.set_carga(e.v)
			Sfx.play("charge", 0.85 + e.v * 0.2)
			h.set_entrada(h.ent_c + e.v - antes_c)
			fx.estouro(para, Data.IC_COR.carga, 8, 200, 16, 0)
			if e.v >= Data.CARGA_MAX: fx.clarao(h.position, h.cor, 700, 0.4)
		"gems": _gem(e.s, e.n)
		"play": await _ev_play(e)
		"played":
			if carta_mesa: _some_carta(carta_mesa); carta_mesa = null
			await wait(0.08)
		"strike": await _ev_strike(e)
		"dmg": await _ev_dmg(e)
		"heal":
			var h := _hero(e)
			h.set_hp(e.hp)
			if e.n > 0:
				fx.subir(h.position, Color(0.3, 1.0, 0.5), Vector2(170, 200) * h.scale.x)
				fx.numero(h.position, "+%d" % e.n, Color("7dffa8"), 84)
				Sfx.play("heal")
				h.corpo.scale = Vector2(0.95, 1.06)
				create_tween().tween_property(h.corpo, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
				await wait(0.26)
		"poison":
			var h := _hero(e)
			h.set_veneno(e.v)
			if e.has("n"):
				await fx.orbe(origem if origem != Mesa.v("centro") else hv[1 - e.s][r_f[1 - e.s]].position, h.position, Data.IC_COR.veneno, 0.22 / v(), 90, 180)
				fx.estouro(h.position, Data.IC_COR.veneno, 26, 420, 26, -120, 0.8)
				fx.numero(h.position + Vector2(0, -90), "VENENO +%d" % e.n, Data.IC_COR.veneno, 60)
				Sfx.play("steal", 0.6)
				origem = Mesa.v("centro")
				await wait(0.2)
		"shield":
			var h: HeroView = hv[e.s][r_f[e.s]]
			h.set_escudo(e.v)
			fx.subir(h.position + Vector2(0, 120), Color(0.4, 0.75, 1.0), Vector2(170, 120), 22)
			fx.numero(h.position + Vector2(0, 90), "ESCUDO +%d" % e.n, Color("aef0ff"), 60)
			Sfx.play("shield")
			await wait(0.3)
		"passive":
			for h in hv[e.s]:
				if h.id == e.id and not h.morto and h.idx != r_f[e.s]:
					h.tag_bg.scale = Vector2.ONE * 1.5
					h.tag_bg.modulate = Color(2, 2, 2)
					var t: Tween = h.create_tween().set_parallel()
					t.tween_property(h.tag_bg, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
					t.tween_property(h.tag_bg, "modulate", Color.WHITE, 0.45)
					h.flash(0.4)
					if not e.id in ["gael", "novak", "admora"]: origem = h.position   # nesses, quem ataca continua sendo a carta ou a frente
					if e.id in ["estevao", "magnus", "novak"]: fx.orbe(h.position, hv[e.s][r_f[e.s]].position, Data.IC_COR[Data.HEROIS[h.id].ap[-1][0]], 0.22, 60, 80)
					Sfx.play("gem", 0.8, 0.8)
			await wait(0.14)
		"enter": await _ev_enter(e)
		"entered": origem = Mesa.v("centro"); await wait(0.12)
		"ko": await _ev_ko(e)
		"furia":
			Sfx.play("ko", 0.8)
			fx.tremer(0.6)
			await faixa("FÚRIA!", Color("ff5a3c"), 0.5)
			toast("O golpe da frente cresce 1 por rodada", 2.5)
		"discard", "steal": await _ev_mao(e)
		"full": if e.s == 0: toast("Mão cheia")
		"reshuffle": if e.s == 0: toast("Baralho embaralhado")

func _ev_play(e: Dictionary) -> void:
	var c: CardView = null
	if e.s == 0:
		for x in mao: if x.uid == e.u: c = x
		mao.erase(c); _leque()
	else:
		_mao_ini(maxi(0, mao_ini.size() - 1))
		c = CardView.new(e.c, e.u)
		palco.add_child(c)
		c.position = Mesa.v("mao_ini"); c.scale = Vector2(0.25, 0.25)
	c.solta = true
	c.explicar(true)
	c.z_index = 36
	c.brilho.modulate = Color(Data.cor(e.c), 0.6)
	c.frente_n.modulate = Color.WHITE
	Sfx.play("play", 1.0 + minf(combo, 6) * 0.07)
	_gem(e.s, e.gems)
	var t := create_tween().set_parallel()
	t.tween_property(c, "position", Mesa.v("centro"), 0.24 / v()).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(c, "scale", Vector2.ONE * 1.35, 0.24 / v()).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(c, "rotation", 0.0, 0.2); t.tween_property(c, "skew", 0.0, 0.2)
	carta_mesa = c
	origem = Mesa.v("centro")
	await wait(0.34 if e.s == 0 else 0.62)
	fx.clarao(Mesa.v("centro"), Data.cor(e.c), 700, 0.25)
	if Data.CARTAS[e.c].ef.has("dano"):
		create_tween().tween_property(c, "scale", Vector2.ONE * 1.1, 0.1)
	combo += 1
	if combo >= 2: fx.numero(Mesa.v("combo"), "COMBO x%d" % combo, Color("ffd257"), 46 + combo * 6)

func _some_carta(c: CardView) -> void:
	fx.estouro(c.position, Data.cor(c.id), 30, 460, 20, -200, 0.7)
	var t := create_tween().set_parallel()
	t.tween_property(c, "scale", Vector2(0.1, 1.8), 0.18).set_ease(Tween.EASE_IN)
	t.tween_property(c, "modulate", Color(4, 4, 4, 0), 0.18)
	t.chain().tween_callback(c.queue_free)

## Escala do golpe: estica ou encolhe na direcao em que o heroi anda.
func _amassa(lado_a_lado: float, no_rumo: float) -> Vector2:
	return Vector2(no_rumo, lado_a_lado) if Mesa.deitada else Vector2(lado_a_lado, no_rumo)

func _ev_strike(e: Dictionary) -> void:
	var h := _hero(e)
	atacante = h
	h.z_index = 25
	var d := Mesa.rumo(e.s)
	h.pose.preparar(0.24 / v())
	var gira := d.x + d.y      # inclina para tras ao tomar impulso e para a frente ao bater
	var t := create_tween().set_parallel()
	t.tween_property(h, "position", Mesa.v("frente")[e.s] - d * 90, 0.24 / v()).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(h, "scale", _amassa(1.04, 0.86), 0.24 / v())
	t.tween_property(h, "rotation", -0.07 * gira, 0.24 / v())
	await t.finished
	h.flash(0.5, 0.15)
	await wait(0.06)
	h.pose.golpe(0.42)
	Sfx.play("whoosh", 1.2)
	var a := create_tween().set_parallel()
	a.tween_property(h, "position", Mesa.v("frente")[1 - e.s] - d * 270, 0.1).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_EXPO)
	a.tween_property(h, "scale", _amassa(0.88, 1.1), 0.1)
	a.tween_property(h, "rotation", 0.05 * gira, 0.1)
	await a.finished

func _ev_dmg(e: Dictionary) -> void:
	var h := _hero(e)
	var p := h.position
	var cor := Color("ff5a4a")
	if e.k in ["carta", "magia"]:      # quem esta na frente faz o gesto e so depois o efeito sai
		hv[1 - e.s][r_f[1 - e.s]].pose.ataque()
		await wait(0.14)
	if e.k == "carta":
		cor = Data.cor(carta_mesa.id) if carta_mesa else cor
		await fx.orbe(origem, p, cor, 0.2 / v(), 120, randf_range(-220, 220))
	elif e.k == "magia":
		cor = Data.cor(hv[1 - e.s][r_f[1 - e.s]].id)
		await fx.orbe(origem if origem != Mesa.v("centro") else hv[1 - e.s][r_f[1 - e.s]].position, p, cor, 0.24 / v(), 110, randf_range(-200, 200))
	elif e.k == "espinho":
		cor = Data.IC_COR.espinho
		await fx.orbe(hv[1 - e.s][r_f[1 - e.s]].position, p, cor, 0.16 / v(), 80, 120)
	elif e.k == "veneno":
		cor = Data.IC_COR.veneno
		fx.subir(p, cor, Vector2(150, 180) * h.scale.x, 18)
	elif e.k == "juramento": cor = Data.IC_COR.escudo
	elif e.k == "si": cor = Color("b0203a")
	var dir := Mesa.rumo(1 - e.s)
	if e.bl > 0:
		Sfx.play("block")
		fx.estouro(p, Color(0.5, 0.9, 1.4), 18, 600, 20)
		fx.numero(p + Vector2(-120, -120), "BLOQUEIO %d" % e.bl, Color("aef0ff"), 48)
		h.set_escudo(e.sh)
	if e.n > 0:
		var f := clampf(e.n / 6.0, 0.25, 1.0)
		h.set_hp(e.hp)
		h.bater(0.5 + f * 0.8, dir)
		h.pose.dor(f)
		fx.numero(p + Vector2(0, -40), "-%d" % e.n, Color("fff2c8") if e.n < 5 else Color("ffb03a"), 84 + e.n * 9)
		fx.estouro(p, cor, 16 + e.n * 6, 420 + e.n * 90, 26)
		fx.clarao(p, cor, 420 + e.n * 70)
		Sfx.play("hit_big" if e.n >= 5 else "hit", 1.1 - f * 0.2)
		if e.k == "golpe" or e.n >= 4:
			Sfx.play("slash", 1.0, 0.8)
			fx.corte(p, cor, randf_range(-0.9, -0.4) if randf() < 0.5 else randf_range(0.4, 0.9), 460 + e.n * 30)
		fx.tremer(0.18 + f * 0.5)
		fx.soco(p.lerp(Mesa.meio(), 0.4), 1.0 + 0.05 * f)
		fx.pausa(int(35 + f * 75))
	elif e.bl == 0: fx.numero(p, "0", Color("c0c4d4"), 70)
	if e.k == "golpe" and atacante:
		var a := atacante
		atacante = null
		await wait(0.09)
		var i := r_f[a.lado] as int
		var t := a.create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(a, "position", Mesa.v("frente")[a.lado], 0.4 / v())
		t.tween_property(a, "scale", Vector2.ONE * Mesa.v("e_frente"), 0.4 / v())
		t.tween_property(a, "rotation", 0.0, 0.3)
		await t.finished
		a.z_index = 3 if a.idx == i else 1
	else: await wait(0.2 if e.n > 0 else 0.12)

func _ev_enter(e: Dictionary) -> void:
	_tira_faixa()
	var novo: HeroView = hv[e.s][e.to]
	var velho: HeroView = hv[e.s][e.from]
	r_f[e.s] = e.to
	var esc: int = r_esc(velho)
	Sfx.play("whoosh")
	novo.z_index = 26
	if not velho.morto:
		velho.set_frente(false); velho.z_index = 1
		velho.set_escudo(0)
	# reorganiza o banco sem mexer no heroi que esta entrando
	for i in 3:
		var h: HeroView = hv[e.s][i]
		if i != e.to and not h.morto: h.ir(pos_banco(e.s, i), Mesa.v("e_banco"), 0.4 / v())
	var t := create_tween().set_parallel()
	t.tween_property(novo, "position", Mesa.v("frente")[e.s] + Vector2(0, -60), 0.24 / v()).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(novo, "scale", Vector2.ONE * 1.35, 0.24 / v()).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(novo, "rotation", 0.0, 0.2)
	await t.finished
	if e.c > 0:
		for k in e.c:
			Sfx.play("charge", 1.2 + k * 0.25)
			fx.estouro(novo.position + Vector2(-62 + k * 62, -300), novo.cor, 14, 380, 22, 0)
			await wait(0.07)
	var q := create_tween().set_parallel()
	q.tween_property(novo, "position", Mesa.v("frente")[e.s], 0.09).set_ease(Tween.EASE_IN)
	q.tween_property(novo, "scale", Vector2(1.1, 0.8), 0.09).set_ease(Tween.EASE_IN)
	await q.finished
	novo.set_frente(true); novo.set_carga(0)
	novo.z_index = 3
	if esc > 0: novo.set_escudo(esc)
	novo.ir(Mesa.v("frente")[e.s], Mesa.v("e_frente"), 0.4)
	novo.set_golpe(Data.HEROIS[novo.id].golpe)
	Sfx.play("enter", 1.0 + e.c * 0.05)
	fx.tremer(0.3 + 0.12 * e.c)
	fx.onda(Mesa.v("frente")[e.s])
	fx.clarao(Mesa.v("frente")[e.s], novo.cor, 1100, 0.45)
	fx.estouro(Mesa.v("frente")[e.s] + Vector2(0, 240), novo.cor, 40, 700, 24, 300, 0.7)
	fx.numero(Mesa.v("frente")[e.s] + Vector2(0, Mesa.v("entra_txt")[e.s]), "%s ENTRA!" % Data.HEROIS[novo.id].nome.to_upper(), Color("ffe2a0"), 62)
	origem = Mesa.v("frente")[e.s]
	await wait(0.36)

func r_esc(h: HeroView) -> int:
	return int(h.l_esc.text) if h.l_esc.text != "" else 0

func _ev_ko(e: Dictionary) -> void:
	var h := _hero(e)
	var ultimo := r.winner >= 0
	Engine.time_scale = 1.0
	Sfx.play("ko")
	fx.tremer(1.0)
	fx.onda(h.position, 0.8)
	fx.clarao(h.position, Color(1.0, 0.9, 0.7), 1700, 0.5)
	fx.estouro(h.position, h.cor, 80, 1100, 34, 900, 1.1)
	fx.estouro(h.position, Color(1.0, 0.6, 0.2), 50, 700, 28, 500, 0.9)
	fx.soco(h.position, 1.16 if ultimo else 1.09, 0.9)
	h.set_carga(0); h.set_veneno(0)
	h.cair()
	fx.pausa(520 if ultimo else 240, 0.16)
	fx.numero(h.position, "CAIU!", Color("ff6a4a"), 110)
	await wait(0.75)

func _ev_mao(e: Dictionary) -> void:
	Sfx.play("steal")
	if e.t == "steal":
		if e.s == 0:
			_mao_ini(maxi(0, mao_ini.size() - 1))
			_nova_carta(e.u, e.c, Mesa.v("mao_ini"))
			toast("Roubou %s" % Data.CARTAS[e.c].nome)
		else:
			await _perde(e.u, Mesa.v("mao_ini"))
			_mao_ini(mao_ini.size() + 1)
			toast("Roubaram %s" % Data.CARTAS[e.c].nome)
	elif e.s == 0:
		await _perde(e.u, Mesa.v("perdida"))
		toast("Você perdeu %s" % Data.CARTAS[e.c].nome)
	else:
		_mao_ini(maxi(0, mao_ini.size() - 1))
		toast("Inimigo perdeu %s" % Data.CARTAS[e.c].nome)
	await wait(0.3)

func _perde(u: int, para: Vector2) -> void:
	for c in mao:
		if c.uid == u:
			mao.erase(c); _leque()
			c.solta = true
			var t := create_tween().set_parallel()
			t.tween_property(c, "position", para, 0.4).set_trans(Tween.TRANS_BACK)
			t.tween_property(c, "scale", Vector2.ONE * 0.2, 0.4)
			await t.finished
			c.queue_free()
			return

# ---------------- mensagens ----------------
func faixa(txt: String, cor: Color, segura: float) -> void:
	var n := Node2D.new()
	n.position = Mesa.v("centro"); n.z_index = 45
	palco.add_child(n)
	var b := ColorRect.new()
	b.color = Color(0.02, 0.02, 0.06, 0.86)
	n.add_child(UI.caixa(b, Rect2(-Mesa.tam().x * 0.65, -80, Mesa.tam().x * 1.3, 160)))
	for y in [-84, 80]:
		var l := ColorRect.new(); l.color = Color(cor.r * 1.8, cor.g * 1.8, cor.b * 1.8)
		n.add_child(UI.caixa(l, Rect2(-Mesa.tam().x * 0.65, y, Mesa.tam().x * 1.3, 5)))
	for c in n.get_children(): c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t := UI.label(txt, 96, cor, UI.titulo(), 20)
	n.add_child(UI.caixa(t, Rect2(-540, -80, 1080, 160)))
	t.position.x -= 900
	n.scale.y = 0.0
	var w := create_tween().set_parallel()
	w.tween_property(n, "scale:y", 1.0, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	w.tween_property(t, "position:x", -540.0, 0.24).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	await w.finished
	await wait(segura)
	var s := create_tween().set_parallel()
	s.tween_property(t, "position:x", 500.0, 0.18).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	s.tween_property(n, "scale:y", 0.0, 0.18).set_ease(Tween.EASE_IN)
	s.chain().tween_callback(n.queue_free)
	await wait(0.1)

var fixa: Label
func faixa_fixa(txt: String) -> void:
	_tira_faixa()
	fixa = UI.label(txt, 60, Color("ffd257"), UI.titulo(), 20)
	palco.add_child(UI.caixa(fixa, Mesa.v("fixa")))
	fixa.z_index = 44
	var w := fixa.create_tween().set_loops()
	w.tween_property(fixa, "scale", Vector2.ONE * 1.06, 0.45).set_trans(Tween.TRANS_SINE)
	w.tween_property(fixa, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_SINE)

func _tira_faixa() -> void:
	if fixa: fixa.queue_free(); fixa = null

var ultimo_toast: Control
func toast(txt: String, dur := 1.4) -> void:
	if is_instance_valid(ultimo_toast): ultimo_toast.queue_free()
	var area: Rect2 = Mesa.v("toast")
	var p := UI.painel(area, Color(0.04, 0.05, 0.1, 0.95), Color("ffd257"))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.z_index = 46
	p.add_child(UI.caixa(UI.label(txt, 36, Color("fff0c0")), Rect2(0, 0, area.size.x, area.size.y - 2)))
	palco.add_child(p)
	ultimo_toast = p
	_abre(p)
	var w := p.create_tween()
	w.tween_interval(dur)
	w.tween_property(p, "modulate:a", 0.0, 0.3)
	w.tween_callback(p.queue_free)

func _final() -> void:
	fim = true
	if guia: guia.encerrar()
	var ganhou := r.winner == 0
	post.set_shader_parameter("perigo", 0.0)
	await wait(0.5)
	for h in hv[r.winner]:      # quem sobrou comemora, um depois do outro
		if not h.morto: create_tween().tween_callback(h.pose.vitoria).set_delay(0.12 * h.idx)
	Sfx.play("win" if ganhou else "lose")
	if ganhou:
		fx.confete([Color("ff5a5a"), Color("ffd257"), Color("5ae08a"), Color("5ab4ff"), Color("c07bff")])
		fx.onda(Mesa.v("centro"), 0.9)
	else:
		create_tween().tween_property(palco, "modulate", Color(0.8, 0.8, 0.92), 0.8)
	await faixa("VITÓRIA!" if ganhou else "DERROTA", Color("ffd257") if ganhou else Color("ff5a5a"), 1.5)
	acabou.emit(ganhou)
