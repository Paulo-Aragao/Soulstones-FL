class_name Colecao
extends Node2D
## Colecao: uma fila por heroi (retrato + 3 cartas) e as cartas neutras no fim.
signal voltar
const TOPO := 250.0
const ALTO := 1480.0
const FILA := 440.0
var janela := Control.new()
var lista := Control.new()
var filas: Array[Control] = []
var filtros := {}
var filtro := ""
var l_total: Label
var trilho: ColorRect
var total := 0.0       # altura do conteudo
var y := 0.0
var vel := 0.0
var apertado := false
var andou := 0.0
var dedo := 0.0
var passo := 0.0       # quanto o dedo andou neste quadro
var zoom: Control

func _ready() -> void:
	add_child(UI.caixa(UI.label("COLEÇÃO", 62, Color("ffe2b0"), UI.titulo(), 16), Rect2(0, 18, 1080, 80)))
	l_total = UI.label("", 32, Color("c9cede"))
	add_child(UI.caixa(l_total, Rect2(0, 92, 1080, 42)))
	var ops := [""]
	for r in Data.REINOS: if r != "neutro": ops.append(r)
	for k in ops.size():
		var r: String = ops[k]
		var b := UI.botao("TODAS" if r == "" else "", Rect2(40, 146, 220, 88) if r == "" else Rect2(276 + (k - 1) * 129, 146, 118, 88), Color("ffd257") if r == "" else Data.REINOS[r].cor, func(): filtrar(r), 34)
		if r != "":
			var s := UI.sprite(UI.tex("r_" + r), 66, Vector2(59, 44))
			b.add_child(s)
		add_child(b)
		filtros[r] = b
	janela.clip_contents = true
	add_child(UI.caixa(janela, Rect2(0, TOPO, 1080, ALTO)))
	janela.gui_input.connect(_rola)
	lista.mouse_filter = Control.MOUSE_FILTER_IGNORE
	janela.add_child(lista)
	trilho = ColorRect.new()
	trilho.color = Color(1.0, 0.85, 0.5, 0.55); trilho.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(trilho)
	add_child(UI.botao("VOLTAR", Rect2(340, 1762, 400, 122), Color("b9a06a"), func(): voltar.emit(), 42))
	filtrar("")

func filtrar(r: String) -> void:
	filtro = r
	for f in filas: f.queue_free()
	filas.clear()
	var n := 0
	# segue a ordem dos reinos, para herois do mesmo reino ficarem juntos
	for re in Data.REINOS:
		if r != "" and re != r: continue
		for id in Data.ORDEM:
			if Data.HEROIS[id].reino == re: _fila(id, Data.HEROIS[id].cartas); n += 3
	if r == "":
		var neutras: Array = Data.CARTAS.keys().filter(func(c): return Data.CARTAS[c].reino == "neutro")
		_fila("", neutras); n += neutras.size()
	l_total.text = "%d cartas%s" % [n, "" if r == "" else " de " + Data.REINOS[r].nome]
	for k in filtros: filtros[k].modulate = Color.WHITE if k == r else Color(0.74, 0.74, 0.8)
	total = filas.size() * FILA + 20
	y = 0.0; vel = 0.0
	_process(0.0)

func _fila(heroi: String, cartas: Array) -> void:
	var f := Control.new()
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI.caixa(f, Rect2(0, filas.size() * FILA, 1080, FILA))
	var tit := "TODO BARALHO TEM" if heroi == "" else "%s  -  %s" % [Data.HEROIS[heroi].nome, Data.REINOS[Data.HEROIS[heroi].reino].nome]
	var l := UI.label(tit, 34, Color("c9ced8") if heroi == "" else Data.cor(heroi).lerp(Color.WHITE, 0.35), UI.titulo())
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	f.add_child(UI.caixa(l, Rect2(44, 10, 990, 52)))
	if heroi != "":
		var h := HeroView.new(heroi, 0, 0)
		h.so_arte()
		h.position = Vector2(164, 236); h.scale = Vector2.ONE * 0.59
		h.set_meta("id", heroi)
		f.add_child(h)
	for k in cartas.size():
		var c := CardView.new(cartas[k])
		c.solta = true
		c.position = Vector2(425 + k * 252 if heroi != "" else 164 + k * 252, 236)
		c.scale = Vector2.ONE * 0.84
		c.set_meta("id", cartas[k])
		f.add_child(c)
	lista.add_child(f)
	filas.append(f)

func _max() -> float:
	return maxf(0.0, total - ALTO)

func _process(dt: float) -> void:
	if not apertado:
		y += vel * dt
		vel *= exp(-4.5 * dt)
		if y < 0.0 or y > _max():   # passou da ponta: volta como mola
			vel = 0.0
			y = lerpf(y, clampf(y, 0.0, _max()), 1.0 - exp(-14.0 * dt))
	elif dt > 0.0:
		vel = lerpf(vel, clampf(passo / dt, -5000.0, 5000.0), 1.0 - exp(-20.0 * dt))
		passo = 0.0
	lista.position.y = -y
	for f in filas: f.visible = f.position.y + FILA > y and f.position.y < y + ALTO
	trilho.visible = _max() > 0.0
	if trilho.visible:
		trilho.size = Vector2(8, ALTO * ALTO / total)
		trilho.position = Vector2(1064, TOPO + clampf(y / _max(), 0.0, 1.0) * (ALTO - trilho.size.y))

func _rola(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_WHEEL_DOWN and e.pressed: vel += 900.0
		elif e.button_index == MOUSE_BUTTON_WHEEL_UP and e.pressed: vel -= 900.0
		elif e.button_index == MOUSE_BUTTON_LEFT:
			apertado = e.pressed
			if e.pressed: andou = 0.0; vel = 0.0; passo = 0.0; dedo = e.position.y
			elif andou < 16.0: _toca(janela.global_position + e.position)
	elif e is InputEventMouseMotion and apertado:
		var d: float = dedo - e.position.y
		dedo = e.position.y
		andou += absf(d)
		var fora := y < 0.0 or y > _max()
		y += d * (0.35 if fora else 1.0)
		passo += d

func _toca(p: Vector2) -> void:
	for f in filas:
		if not f.visible: continue
		for c in f.get_children():
			if c.has_meta("id") and c.contem(p): ampliar(c.get_meta("id")); return

func ampliar(id: String) -> void:
	if zoom: return
	Sfx.play("pick")
	var v := ColorRect.new()
	v.color = Color(0, 0, 0, 0.82); v.size = Vector2(1080, 1920); v.z_index = 70
	add_child(v)
	zoom = v
	var heroi: bool = Data.HEROIS.has(id)
	var n: Node2D
	var tx := ""; var sub := ""
	if heroi:
		var d: Dictionary = Data.HEROIS[id]
		n = HeroView.new(id, 0, 0); n.so_arte()
		tx = "Atrás: %s\n\nAo entrar: %s" % [d.apoio, d.entrada]
		sub = "Golpe %d  |  Vida %d" % [d.golpe, Data.VIDA]
	else:
		n = CardView.new(id); n.solta = true
		var e: Dictionary = Data.CARTAS[id]
		tx = Data.texto(id)
		sub = "Custa %d %s  |  %s" % [e.custo, "gema" if e.custo == 1 else "gemas", _origem(id)]
	v.add_child(n)
	n.position = Vector2(540, 660)
	var alvo := 1.75 if heroi else 2.5
	n.scale = Vector2.ONE * alvo * 0.6; n.rotation = -0.06
	var t := n.create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(n, "scale", Vector2.ONE * alvo, 0.3)
	t.tween_property(n, "rotation", 0.0, 0.3)
	var p := UI.painel(Rect2(90, 1230, 900, 420), Color(0.04, 0.05, 0.1, 0.98), Data.cor(id))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(p)
	p.add_child(UI.caixa(UI.label(sub, 34, Color("ffe2b0")), Rect2(30, 26, 840, 54)))
	var leg: Array = Data.legendas(id) if heroi else []
	var l := UI.label(tx, (32 if leg.size() > 0 else 36) if heroi else 44)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	p.add_child(UI.caixa(l, Rect2(40, 90, 820, 236 if leg.size() > 0 else 304)))
	if leg.size() > 0:
		var g := UI.label("\n".join(PackedStringArray(leg)), 28, Data.IC_COR.veneno)
		g.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		p.add_child(UI.caixa(g, Rect2(40, 334, 820, 76)))
	v.add_child(UI.caixa(UI.label("Toque para fechar", 32, Color("9aa0b8")), Rect2(0, 1690, 1080, 50)))
	v.modulate.a = 0.0
	v.create_tween().tween_property(v, "modulate:a", 1.0, 0.12)
	v.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and zoom == v:
			zoom = null
			Sfx.play("pick", 0.8)
			var s := v.create_tween()
			s.tween_property(v, "modulate:a", 0.0, 0.12)
			s.tween_callback(v.queue_free))

func _origem(id: String) -> String:
	for h in Data.HEROIS:
		if Data.HEROIS[h].cartas.has(id): return "2 no baralho de " + Data.HEROIS[h].nome
	return "1 em todo baralho"
