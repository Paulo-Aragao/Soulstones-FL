extends Node
## Troca de telas: titulo, escolha do time, luta e resultado.
var tela: Node2D
var post_mat: ShaderMaterial
var time: Array = ["lucille", "aiyra", "magnus"]
var fase := 0
var robo := false
var viu_ajuda := false
var shots := ""

func _ready() -> void:
	randomize()
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	var e := env.environment
	e.background_mode = Environment.BG_CANVAS
	e.background_canvas_max_layer = 0
	e.glow_enabled = true
	e.glow_intensity = 0.55; e.glow_strength = 1.0; e.glow_bloom = 0.0
	e.glow_hdr_threshold = 1.05
	e.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	add_child(env)
	var cl := CanvasLayer.new()
	cl.layer = 5
	add_child(cl)
	var cr := ColorRect.new()
	cr.set_anchors_preset(Control.PRESET_FULL_RECT)
	cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	post_mat = ShaderMaterial.new()
	post_mat.shader = load("res://shaders/post.gdshader")
	cr.material = post_mat
	cl.add_child(cr)
	for a in OS.get_cmdline_user_args():
		if a == "--robo": robo = true
		if a.begins_with("--shots="): shots = a.trim_prefix("--shots=")
		if a.begins_with("--fase="): fase = int(a.trim_prefix("--fase="))
	if shots == "" and DisplayServer.get_name() != "headless":
		var u := DisplayServer.screen_get_usable_rect()
		var h := int(u.size.y * 0.93)
		get_window().size = Vector2i(int(h * 0.5625), h)
		get_window().position = u.position + (u.size - get_window().size) / 2
	var c := ConfigFile.new()
	if c.load("user://jogo.cfg") == OK:
		viu_ajuda = c.get_value("j", "ajuda", false)
		var t: Array = c.get_value("j", "time", time)
		if t.size() == 3 and t.all(func(x): return Data.HEROIS.has(x)): time = t
	if shots != "":
		add_child(load("res://tools/robo.gd").new())
	elif robo: luta()
	else: titulo()

func _unhandled_key_input(ev: InputEvent) -> void:
	if ev.is_pressed() and not ev.is_echo() and ev.keycode == KEY_F11:
		var m := DisplayServer.window_get_mode()
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if m == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)

func salvar() -> void:
	var c := ConfigFile.new()
	c.set_value("j", "ajuda", viu_ajuda); c.set_value("j", "time", time)
	c.save("user://jogo.cfg")

var trocando := false
func ir(nova: Node2D) -> bool:
	if trocando: nova.free(); return false
	trocando = true
	var t := create_tween()
	t.tween_method(func(x: float): post_mat.set_shader_parameter("escuro", x), 0.0, 1.0, 0.22 if tela else 0.01)
	await t.finished
	Engine.time_scale = 1.0
	post_mat.set_shader_parameter("perigo", 0.0)
	if tela: tela.queue_free()
	tela = nova
	add_child(tela)
	create_tween().tween_method(func(x: float): post_mat.set_shader_parameter("escuro", x), 1.0, 0.0, 0.35)
	trocando = false
	return true

func _base(bg: String, ca: Color, cb: Color) -> Node2D:
	var n := Node2D.new()
	var s := Sprite2D.new()
	s.texture = load("res://assets/bg/%s.png" % bg); s.centered = false
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/fundo.gdshader")
	m.set_shader_parameter("cor_a", ca); m.set_shader_parameter("cor_b", cb)
	s.material = m
	n.add_child(s)
	return n

func titulo() -> void:
	Sfx.musica("music_menu")
	var n := _base("bg1", Color("b46bff"), Color("3fe08a"))
	if not await ir(n): return
	var ids := ["aiyra", "lucille", "narakayi"]
	ids.shuffle()
	for k in [0, 2, 1]:
		var h := HeroView.new(ids[k], 0, k)
		n.add_child(h)
		h.set_frente(true); h.atk_ic.visible = false; h.l_atk.visible = false
		h.position = Vector2(540, 1300); h.scale = Vector2.ONE * 0.4
		var tw := h.create_tween().set_parallel()
		tw.tween_property(h, "position", Vector2(540 + (k - 1) * 290, 860 + absf(k - 1) * 50), 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.2)
		tw.tween_property(h, "scale", Vector2.ONE * (1.0 if k == 1 else 0.82), 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.2)
		tw.tween_property(h, "rotation", (k - 1) * 0.13, 0.8).set_delay(0.2)
	n.add_child(UI.sprite(UI.tex("logo"), 700, Vector2(540, 260)))
	n.add_child(UI.caixa(UI.label("LINHA DE FRENTE", 66, Color("ffe2b0"), UI.titulo(), 16), Rect2(0, 440, 1080, 90)))
	var web := OS.has_feature("web")
	n.add_child(UI.botao("JOGAR", Rect2(240, 1290, 600, 140), Color("ff8a3c"), func(): escolha(), 64))
	n.add_child(UI.botao("COMO JOGAR", Rect2(240, 1455, 600, 104), Color("6fc8ff"), func(): ajuda(n, func(): pass), 42))
	n.add_child(UI.botao("OPÇÕES", Rect2(240, 1580, 600 if web else 290, 104), Color("b9a06a"), func(): _opcoes(n), 38))
	if not web: n.add_child(UI.botao("SAIR", Rect2(550, 1580, 290, 104), Color("b9a06a"), func(): get_tree().quit(), 38))

func _veu(n: Node2D) -> Control:
	var v := ColorRect.new()
	v.color = Color(0, 0, 0, 0.72); v.size = Vector2(1080, 1920); v.z_index = 70
	n.add_child(v)
	return v

func _opcoes(n: Node2D) -> void:
	var v := _veu(n)
	var p := UI.painel(Rect2(140, 520, 800, 860), Color(0.05, 0.06, 0.12, 0.98))
	v.add_child(p)
	p.add_child(UI.caixa(UI.label("OPÇÕES", 60, Color("ffe2b0"), UI.titulo()), Rect2(0, 40, 800, 90)))
	Telas.opcoes(p, 160)
	p.add_child(UI.botao("FECHAR", Rect2(200, 710, 400, 100), Color("3fe08a"), v.queue_free))

func ajuda(n: Node2D, depois: Callable) -> void:
	var v := _veu(n)
	var pg := [0]
	var p := UI.painel(Rect2(80, 460, 920, 940), Color(0.05, 0.06, 0.12, 0.98))
	v.add_child(p)
	var t := UI.label("", 64, Color("ffe2b0"), UI.titulo())
	p.add_child(UI.caixa(t, Rect2(0, 50, 920, 90)))
	var c := UI.label("", 42)
	c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	p.add_child(UI.caixa(c, Rect2(70, 160, 780, 480)))
	var ex := Control.new()   # exemplo ilustrado das duas faixas
	ex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(ex)
	var hx := HeroView.new("lucille", 0, 0)
	ex.add_child(hx)
	hx.set_frente(false); hx.set_carga(2); hx.set_entrada(2)
	hx.position = Vector2(215, 400); hx.scale = Vector2.ONE * 0.78
	var tx := [["carga", "Ganha 1 carga por turno enquanto está atrás", 190], ["apoia", "Bandeira: ajuda que vale agora, de graça", 350], ["entra", "Seta: o que faz ao entrar. 2 cargas viram 2 de dano", 510]]
	for q in tx:
		ex.add_child(UI.linha([[q[0], ""]], Rect2(400, q[2], 90, 110), 54))
		var lq := UI.label(q[1], 33)
		lq.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		lq.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ex.add_child(UI.caixa(lq, Rect2(496, q[2], 390, 110)))
	var b := []
	var mostra := func():
		t.text = Telas.AJUDA[pg[0]][0]; c.text = Telas.AJUDA[pg[0]][1]
		ex.visible = Telas.AJUDA[pg[0]].size() > 2
		c.modulate.a = 0.0
		c.create_tween().tween_property(c, "modulate:a", 1.0, 0.25)
		if b.size() > 0: b[0].get_node("txt").text = "ENTENDI" if pg[0] == Telas.AJUDA.size() - 1 else "PRÓXIMO  %d/%d" % [pg[0] + 1, Telas.AJUDA.size()]
	b.append(UI.botao("", Rect2(210, 790, 500, 110), Color("ff8a3c"), func():
		pg[0] += 1
		if pg[0] >= Telas.AJUDA.size():
			viu_ajuda = true; salvar()
			v.queue_free(); depois.call()
		else: mostra.call()))
	p.add_child(b[0])
	mostra.call()

func escolha() -> void:
	var n := _base("bg3", Color("4a90ff"), Color("b46bff"))
	if not await ir(n): return
	n.add_child(UI.caixa(UI.label("MONTE SEU TIME", 62, Color("ffe2b0"), UI.titulo(), 16), Rect2(0, 24, 1080, 80)))
	n.add_child(UI.caixa(UI.label("Rival %d de 3: %s" % [fase + 1, Data.RIVAIS[fase].nome], 36, Color("ffb0a0")), Rect2(0, 100, 1080, 50)))
	var sel: Array = time.duplicate()
	var hs := []
	var nums := []
	var info := UI.painel(Rect2(40, 1428, 1000, 304), Color(0.04, 0.05, 0.1, 0.95))
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	n.add_child(info)
	var i_n := UI.label("", 44, Color("ffe9c0"), UI.titulo())
	var i_t := UI.label("", 27)
	i_t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(UI.caixa(i_n, Rect2(0, 18, 1000, 56)))
	info.add_child(UI.caixa(i_t, Rect2(40, 72, 920, 216)))
	var bt := []
	var pinta := func():
		for k in hs.size():
			var pos := sel.find(hs[k].id)
			hs[k].realce(pos >= 0)
			hs[k].corpo.modulate = Color.WHITE if pos >= 0 else Color(0.78, 0.78, 0.84)
			nums[k].text = "" if pos < 0 else ("FRENTE" if pos == 0 else "ATRÁS")
		bt[0].modulate = Color.WHITE if sel.size() == 3 else Color(0.45, 0.45, 0.5)
		bt[0].get_node("txt").text = "LUTAR!" if sel.size() == 3 else "FALTAM %d" % (3 - sel.size())
	var ver := func(id: String):
		var d: Dictionary = Data.HEROIS[id]
		i_n.text = "%s   Golpe %d" % [d.nome, d.golpe]
		i_n.add_theme_color_override("font_color", Data.cor(id).lerp(Color.WHITE, 0.4))
		var cs := []
		for c in d.cartas: cs.append(Data.CARTAS[c].nome)
		i_t.text = "Atrás: %s\nEntrada: %s\nCartas: %s" % [d.apoio, d.entrada, ", ".join(cs)]
	for k in Data.ORDEM.size():
		var id: String = Data.ORDEM[k]
		var h := HeroView.new(id, 0, k)
		n.add_child(h)
		h.set_frente(false)
		h.pips_bg.visible = false
		for pip in h.pips: pip.visible = false
		h.position = Vector2(200 + (k % 3) * 340, 330 + int(k / 3.0) * 416)
		h.scale = Vector2.ZERO
		h.create_tween().tween_property(h, "scale", Vector2.ONE * 0.6, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.15 + k * 0.05)
		hs.append(h)
		var nl := UI.label("", 46, Color("ffd257"), UI.titulo(), 16)
		h.add_child(UI.caixa(nl, Rect2(-200, -160, 400, 70)))
		nums.append(nl)
		var area := Control.new()
		h.add_child(UI.caixa(area, Rect2(-200, -280, 400, 600)))
		area.mouse_entered.connect(func():
			ver.call(id); Sfx.play("hover")
			h.create_tween().tween_property(h, "scale", Vector2.ONE * 0.64, 0.12))
		area.mouse_exited.connect(func(): h.create_tween().tween_property(h, "scale", Vector2.ONE * 0.6, 0.15))
		area.gui_input.connect(func(e: InputEvent):
			if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
				ver.call(id)
				if sel.has(id): sel.erase(id); Sfx.play("pick", 0.8)
				elif sel.size() < 3:
					sel.append(id); Sfx.play("charge", 0.9 + sel.size() * 0.2); h.bater(0.4)
				else: Sfx.play("error")
				pinta.call())
	n.add_child(UI.botao("VOLTAR", Rect2(40, 1748, 300, 124), Color("b9a06a"), func(): titulo(), 40))
	bt.append(UI.botao("LUTAR!", Rect2(370, 1748, 670, 124), Color("ff8a3c"), func():
		if sel.size() != 3: Sfx.play("error"); return
		time = sel.duplicate(); salvar()
		if viu_ajuda: luta()
		else: ajuda(n, func(): luta()), 58))
	n.add_child(bt[0])
	pinta.call()
	ver.call(sel[0])

func luta() -> void:
	var b := Battle.new()
	b.rival = Data.RIVAIS[fase]
	b.nivel = b.rival.nivel
	b.time = time
	b.post = post_mat
	b.robo = robo
	b.tut = fase == 0
	b.sair.connect(func(): fase = 0; titulo())
	b.acabou.connect(resultado.bind(b))
	ir(b)

func resultado(venceu: bool, b: Battle) -> void:
	if venceu: fase += 1
	var campeao := fase >= Data.RIVAIS.size()
	var v := _veu(b)
	v.modulate.a = 0.0
	v.create_tween().tween_property(v, "modulate:a", 1.0, 0.4)
	var tt := "CAMPEÃO!" if campeao else ("VITÓRIA!" if venceu else "DERROTA")
	v.add_child(UI.caixa(UI.label(tt, 120, Color("ffd257") if venceu else Color("ff6a5a"), UI.titulo(), 24), Rect2(0, 430, 1080, 170)))
	var sub := "Você venceu os três rivais" if campeao else ("Próximo rival: %s" % Data.RIVAIS[fase].nome if venceu else "Tente outra ordem ou outro time")
	v.add_child(UI.caixa(UI.label(sub, 42), Rect2(0, 610, 1080, 70)))
	for k in 3:
		var h := HeroView.new(time[k], 0, k)
		v.add_child(h)
		h.set_frente(true); h.atk_ic.visible = false; h.l_atk.visible = false
		h.set_hp(b.r.s[0].h[k][1])
		if b.r.s[0].h[k][1] <= 0: h.mat.set_shader_parameter("cinza", 0.9)
		h.position = Vector2(210 + k * 330, 950); h.scale = Vector2.ZERO
		h.create_tween().tween_property(h, "scale", Vector2.ONE * 0.75, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.3 + k * 0.15)
	if campeao:
		fase = 0
		v.add_child(UI.botao("JOGAR DE NOVO", Rect2(190, 1290, 700, 130), Color("ff8a3c"), escolha, 50))
	else:
		v.add_child(UI.botao("PRÓXIMO DUELO" if venceu else "REVANCHE", Rect2(190, 1290, 700, 130), Color("ff8a3c"), luta, 50))
		v.add_child(UI.botao("MUDAR O TIME", Rect2(190, 1440, 700, 110), Color("6fc8ff"), escolha, 42))
	v.add_child(UI.botao("MENU", Rect2(190, 1570, 700, 100), Color("b9a06a"), func(): fase = 0; titulo(), 38))
