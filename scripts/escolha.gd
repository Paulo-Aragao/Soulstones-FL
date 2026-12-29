class_name Escolha
extends Node2D
## Tela de montar o time: 3 vagas em cima, 12 herois no meio (uma coluna por reino), detalhes embaixo.
signal pronto(time: Array)
signal voltar
const VAGA := [Vector2(540, 412), Vector2(198, 448), Vector2(882, 448)]   # 0 = frente
const VAGA_E := [0.80, 0.60, 0.60]
const GRADE_E := 0.385
const GRADE := Vector2(115, 908)       # primeiro heroi da grade
const PASSO := Vector2(170, 240)
const POR_REINO := 2
var sel := ["", "", ""]          # heroi de cada vaga; "" = livre
var vagas: Array = [null, null, null]   # HeroView em cada vaga
var molduras: Array[Control] = []
var grade := {}                  # id -> HeroView
var marcas := {}                 # id -> selo "NO TIME"
var palco := Node2D.new()
var fx := FX.new()
var post: ShaderMaterial
var rival := {}
var num := 1
var aviso := ""        # no lugar de "Rival 1 de 3", no duelo com amigo
var l_aviso: Label
var info: Control
var visto := ""
var bt_lutar: Control
var l_dica: Label
var pulso: Tween
var ocupado := false

func _ready() -> void:
	add_child(palco)
	fx.palco = palco; fx.post = post
	palco.add_child(UI.caixa(UI.label("MONTE SEU TIME", 58, Color("ffe2b0"), UI.titulo(), 16), Rect2(0, 18, 1080, 74)))
	l_aviso = UI.label(aviso if aviso != "" else "Rival %d de 3: %s" % [num, rival.nome], 34, Color("ffb0a0"))
	palco.add_child(UI.caixa(l_aviso, Rect2(0, 88, 1080, 46)))
	for k in 3:
		var t: Vector2 = HeroView.TAM * VAGA_E[k]
		var m := UI.painel(Rect2(VAGA[k] - t / 2 - Vector2(12, 12), t + Vector2(24, 24)), Color(0.05, 0.06, 0.12, 0.7), Color(0.5, 0.52, 0.65))
		m.add_child(UI.caixa(UI.label("?", 130, Color(1, 1, 1, 0.22), UI.titulo(), 0), Rect2(Vector2.ZERO, m.size)))
		palco.add_child(m)
		molduras.append(m)
		m.gui_input.connect(func(e: InputEvent): if _clique(e): _toca_vaga(k))
		var l := UI.label("FRENTE" if k == 0 else "ATRÁS", 36 if k == 0 else 30, Color("ffd257") if k == 0 else Color("a9c4ff"), UI.titulo(), 12)
		palco.add_child(UI.caixa(l, Rect2(VAGA[k].x - 150, VAGA[k].y + t.y / 2 + 10, 300, 44)))
	l_dica = UI.label("", 28, Color("c9cede"))
	palco.add_child(UI.caixa(l_dica, Rect2(0, 700, 1080, 40)))
	_reinos()
	for k in Data.ORDEM.size():
		var id: String = Data.ORDEM[k]
		var h := HeroView.new(id, 0, k)
		h.so_arte()
		h.position = _lugar(id)
		palco.add_child(h)
		h.scale = Vector2.ZERO
		h.create_tween().tween_property(h, "scale", Vector2.ONE * GRADE_E, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.1 + k * 0.04)
		grade[id] = h
		var s := UI.painel(Rect2(-180, -62, 360, 104), Color(0.05, 0.22, 0.12, 0.96), Color("5df08f"))
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		s.add_child(UI.caixa(UI.label("NO TIME", 58, Color("d6ffe2"), UI.titulo(), 10), Rect2(0, 0, 360, 100)))
		s.visible = false
		h.add_child(s)
		marcas[id] = s
		var area := Control.new()
		h.add_child(UI.caixa(area, Rect2(-HeroView.TAM / 2, HeroView.TAM)))
		area.mouse_entered.connect(func():
			ver(id); Sfx.play("hover")
			if not sel.has(id): h.create_tween().tween_property(h, "scale", Vector2.ONE * GRADE_E * 1.09, 0.12))
		area.mouse_exited.connect(func(): h.create_tween().tween_property(h, "scale", Vector2.ONE * GRADE_E, 0.15))
		area.gui_input.connect(func(e: InputEvent): if _clique(e): _toca_grade(id))
	palco.add_child(UI.botao("VOLTAR", Rect2(40, 1762, 240, 122), Color("b9a06a"), func(): voltar.emit(), 36))
	palco.add_child(UI.botao("ALEATÓRIO", Rect2(300, 1762, 330, 122), Color("b46bff"), aleatorio, 40))
	bt_lutar = UI.botao("LUTAR!", Rect2(650, 1762, 390, 122), Color("ff8a3c"), func():
		if sel.has(""):
			Sfx.play("error"); _sacode(); return
		pronto.emit(sel.duplicate()), 54)
	palco.add_child(bt_lutar)
	add_child(fx)

func _do_reino(re: String) -> Array: return Data.ORDEM.filter(func(x): return Data.HEROIS[x].reino == re)

func _lugar(id: String) -> Vector2:
	var re: String = Data.HEROIS[id].reino
	return GRADE + PASSO * Vector2(Data.REINOS.keys().find(re), _do_reino(re).find(id))

## Bandeira no alto de cada coluna e, onde falta heroi, uma carta "em breve" que nao pode ser escolhida.
func _reinos() -> void:
	var c := 0
	for re in Data.REINOS:
		if re == "neutro": continue
		palco.add_child(UI.sprite(UI.tex("r_" + re), 52, Vector2(GRADE.x + c * PASSO.x, 764)))
		for l in range(_do_reino(re).size(), POR_REINO):
			var n := Node2D.new()
			n.position = GRADE + PASSO * Vector2(c, l); n.scale = Vector2.ONE * GRADE_E
			var s := UI.sprite(UI.arte("heroes/vaga_" + re), 468)
			UI.nitido(s); n.add_child(s)
			n.add_child(UI.caixa(UI.label("?", 170, Color(1, 1, 1, 0.75), UI.titulo(), 24), Rect2(-200, -170, 400, 240)))
			n.add_child(UI.caixa(UI.label("EM BREVE", 40, Color("fff3d6"), UI.titulo(), 12), Rect2(-190, 132, 380, 52)))
			var area := Control.new()
			n.add_child(UI.caixa(area, Rect2(-HeroView.TAM / 2, HeroView.TAM)))
			area.gui_input.connect(func(e: InputEvent):
				if _clique(e) and not ocupado:
					Sfx.play("error")
					dica("Este herói de %s ainda vai chegar" % Data.REINOS[re].nome, Color("ffe2b0")))
			palco.add_child(n)
		c += 1

func _clique(e: InputEvent) -> bool:
	return e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT

func iniciar(time: Array) -> void:
	for k in 3:
		if k < time.size(): _poe(k, time[k], 0.25 + k * 0.12, false)
	pinta()
	ver(sel[0])

func _toca_grade(id: String) -> void:
	if ocupado: return
	ver(id)
	if sel.has(id): _tira(sel.find(id))
	elif sel.has(""): _poe(sel.find(""), id)
	else:
		Sfx.play("error"); _sacode()
		dica("Time cheio. Toque em quem está no time para tirar", Color("ffb0a0"))
		return
	pinta()

func _toca_vaga(k: int) -> void:
	if ocupado or sel[k] == "": return
	var id: String = sel[k]
	_tira(k)
	ver(id)
	pinta()

## O heroi voa da grade ate a vaga e chega com impacto.
func _poe(k: int, id: String, atraso := 0.0, som := true) -> void:
	sel[k] = id
	var g: HeroView = grade[id]
	var h := HeroView.new(id, 0, k)
	h.so_arte()
	h.position = g.position; h.scale = Vector2.ONE * GRADE_E; h.z_index = 5
	palco.add_child(h)
	vagas[k] = h
	h.visible = atraso == 0.0
	var t := h.create_tween()
	if atraso > 0.0: t.tween_interval(atraso); t.tween_callback(h.show)
	if som: Sfx.play("whoosh", 1.0 + k * 0.1, 0.7)
	t.tween_property(h, "position", VAGA[k] - Vector2(0, 26), 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(h, "scale", Vector2.ONE * VAGA_E[k] * 1.14, 0.2)
	t.tween_property(h, "position", VAGA[k], 0.08).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(h, "scale", Vector2.ONE * VAGA_E[k], 0.08)
	t.tween_callback(func():
		h.z_index = 1
		h.bater(0.6, Vector2.DOWN)
		var cor := Data.cor(id)
		fx.clarao(h.position, cor, 620, 0.35)
		fx.estouro(h.position + Vector2(0, 120), cor, 22, 620, 24, 500)
		fx.tremer(0.18)
		var n := 3 - sel.count("")
		Sfx.play("charge", 0.85 + n * 0.2)
		if som and n == 3: _completo())

func _tira(k: int) -> void:
	var h: HeroView = vagas[k]
	var g: HeroView = grade[sel[k]]
	sel[k] = ""; vagas[k] = null
	Sfx.play("pick", 0.8)
	h.z_index = 5
	var t := h.create_tween().set_parallel()
	t.tween_property(h, "position", g.position, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(h, "scale", Vector2.ONE * GRADE_E, 0.2)
	t.chain().tween_callback(func(): h.queue_free(); g.bater(0.3))

func _completo() -> void:
	Sfx.play("enter", 1.1)
	for k in 3:
		if vagas[k]: vagas[k].flash(0.3, 0.35); fx.subir(VAGA[k] + Vector2(0, 80), Data.cor(sel[k]))
	fx.onda(VAGA[0])

func _sacode() -> void:
	for k in 3:
		if sel.has("") and sel[k] != "": continue   # se falta gente, sacode so a vaga livre
		var n: CanvasItem = molduras[k] if sel[k] == "" else vagas[k].corpo
		var x: float = n.position.x if sel[k] == "" else 0.0
		if n.has_meta("x"): x = n.get_meta("x")
		n.set_meta("x", x)
		var t := n.create_tween()
		for d in [14, -12, 8, -5, 0]: t.tween_property(n, "position:x", x + d, 0.045)

func aleatorio() -> void:
	if ocupado: return
	ocupado = true
	var antes := sel.duplicate()
	for k in 3:
		if vagas[k]: vagas[k].queue_free(); vagas[k] = null
		sel[k] = ""
	pinta()
	var l: Array = Data.ORDEM.duplicate()
	l.shuffle()
	while l.slice(0, 3) == antes: l.shuffle()
	# roleta: o brilho corre pelos herois antes de cada escolha
	for k in 3:
		for q in (3 if Sfx.rapido else 6):
			var h: HeroView = grade[Data.ORDEM.pick_random()]
			h.flash(0.7, 0.15)
			Sfx.play("hover", 1.0 + q * 0.08)
			await get_tree().create_timer(0.045).timeout
			if not is_inside_tree(): return
		_poe(k, l[k])
		ver(l[k])
		pinta()
		await get_tree().create_timer(0.24).timeout
		if not is_inside_tree(): return
	ocupado = false
	pinta()

func dica(t: String, cor := Color("c9cede")) -> void:
	l_dica.text = t
	l_dica.add_theme_color_override("font_color", cor)

func pinta() -> void:
	var falta := sel.count("")
	for id in grade:
		var on: bool = sel.has(id)
		marcas[id].visible = on
		grade[id].mat.set_shader_parameter("cinza", 0.75 if on else 0.0)
		for x in grade[id].numeros: x.modulate = Color(0.45, 0.45, 0.5) if on else Color.WHITE
	for k in 3:
		var cor: Color = Data.cor(sel[k]) if sel[k] != "" else Color(0.5, 0.52, 0.65)
		molduras[k].get_child(1).modulate = cor
		for q in 3:      # com heroi na vaga, basta a moldura da propria carta
			molduras[k].get_child(q).visible = sel[k] == ""
		if vagas[k]: vagas[k].realce(true); vagas[k].aura.modulate.a = 0.22
	bt_lutar.modulate = Color.WHITE if falta == 0 else Color(0.5, 0.5, 0.56)
	bt_lutar.get_node("txt").text = "LUTAR!" if falta == 0 else ("FALTA 1" if falta == 1 else "FALTAM %d" % falta)
	dica("Toque em quem está no time para tirar" if falta == 0 else "Escolha %s" % ("mais 1 herói" if falta == 1 else "%d heróis" % falta))
	if pulso: pulso.kill(); pulso = null; bt_lutar.scale = Vector2.ONE
	if falta == 0 and not ocupado:
		pulso = bt_lutar.create_tween().set_loops()
		pulso.tween_property(bt_lutar, "scale", Vector2.ONE * 1.04, 0.45).set_trans(Tween.TRANS_SINE)
		pulso.tween_property(bt_lutar, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_SINE)

## Detalhes do heroi: textos a esquerda, as 3 cartas dele a direita.
func ver(id: String) -> void:
	if id == "" or id == visto: return
	visto = id
	if info: info.queue_free()
	var d: Dictionary = Data.HEROIS[id]
	info = UI.painel(Rect2(40, 1290, 1000, 446), Color(0.04, 0.05, 0.1, 0.95), Data.cor(id))
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	palco.add_child(info)
	info.add_child(UI.caixa(_esq(UI.label(d.nome, 46, Data.cor(id).lerp(Color.WHITE, 0.4), UI.titulo())), Rect2(36, 22, 330, 60)))
	info.add_child(UI.caixa(_esq(UI.label("Golpe %d" % d.golpe, 32, Data.IC_COR.golpe)), Rect2(370, 26, 170, 56)))
	for k in 2:
		var y := 96 + k * 166
		info.add_child(UI.caixa(_esq(UI.label("Atrás" if k == 0 else "Ao entrar", 28, Data.IC_COR.apoia if k == 0 else Data.IC_COR.carga)), Rect2(36, y, 480, 38)))
		var tx: String = d.apoio if k == 0 else d.entrada
		var t := _esq(UI.label(tx, 30 if tx.length() < 60 else 27))   # 3 linhas so cabem menores
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		info.add_child(UI.caixa(t, Rect2(36, y + 38, 490, 122)))
	for k in 3:
		var c := CardView.new(d.cartas[k])
		c.solta = true
		c.position = Vector2(620 + k * 142, 223 + absf(k - 1) * 10); c.rotation = (k - 1) * 0.05
		c.scale = Vector2.ONE * 0.4
		info.add_child(c)
		c.create_tween().tween_property(c, "scale", Vector2.ONE * 0.52, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(k * 0.04)

func _esq(l: Label) -> Label:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	return l
