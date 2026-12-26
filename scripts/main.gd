extends Node
## Troca de telas: titulo, escolha do time, luta e resultado.
var tela: Node2D
var post_mat: ShaderMaterial
var time: Array = ["lucille", "aiyra", "magnus"]
var fase := 0
var robo := false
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
	ArteHeroi.adianta(self)
	var c := ConfigFile.new()
	if c.load("user://jogo.cfg") == OK:
		Guia.carregar(c.get_value("j", "guia", []))
		var t: Array = c.get_value("j", "time", time)
		if t.size() == 3 and t.all(func(x): return Data.HEROIS.has(x)): time = t
	if shots != "":
		add_child(load("res://tools/robo.gd").new())
	elif robo: luta()
	else: intro()

## Logo da empresa antes do menu. Toque pula.
func intro() -> void:
	var n := Node2D.new()
	var v := ColorRect.new()
	v.color = Color.BLACK
	v.size = Vector2(1080, 1920)
	v.mouse_filter = Control.MOUSE_FILTER_STOP
	n.add_child(v)
	var logo := UI.sprite(load("res://assets/ui/logo_aragon.png"), 620, Vector2(540, 880))
	logo.modulate.a = 0.0
	n.add_child(logo)
	if not await ir(n): return
	var t := create_tween()
	t.tween_property(logo, "modulate:a", 1.0, 0.9)
	t.tween_interval(1.6)
	t.tween_property(logo, "modulate:a", 0.0, 0.6)
	var fim := [false]  # lambda copia variável simples, então usa lista
	var seguir := func():
		if fim[0]: return
		fim[0] = true
		titulo()
	t.finished.connect(seguir)
	v.gui_input.connect(func(ev: InputEvent):
		if ev.is_pressed() and (ev is InputEventMouseButton or ev is InputEventScreenTouch):
			t.kill()
			seguir.call())

func _unhandled_key_input(ev: InputEvent) -> void:
	if ev.is_pressed() and not ev.is_echo() and ev.keycode == KEY_F11:
		var m := DisplayServer.window_get_mode()
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if m == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)

func salvar() -> void:
	var c := ConfigFile.new()
	c.set_value("j", "guia", Guia.lista()); c.set_value("j", "time", time)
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
	var s := UI.fundo(bg)
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/fundo.gdshader")
	m.set_shader_parameter("cor_a", ca); m.set_shader_parameter("cor_b", cb)
	s.material = m
	n.add_child(s)
	return n

func titulo() -> void:
	Sfx.musica("bgm")
	var n := _base("bg1", Color("b46bff"), Color("3fe08a"))
	if not await ir(n): return
	var ids := ["aiyra", "lucille", "narakayi"]
	ids.shuffle()
	for k in [0, 2, 1]:
		var h := HeroView.new(ids[k], 0, k)
		n.add_child(h)
		h.set_frente(true); h.so_arte(false)
		h.position = Vector2(540, 1300); h.scale = Vector2.ONE * 0.4
		var tw := h.create_tween().set_parallel()
		tw.tween_property(h, "position", Vector2(540 + (k - 1) * 290, 905 + absf(k - 1) * 45), 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.2)
		tw.tween_property(h, "scale", Vector2.ONE * (1.0 if k == 1 else 0.82), 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.2)
		tw.tween_property(h, "rotation", (k - 1) * 0.13, 0.8).set_delay(0.2)
	n.add_child(UI.sprite(load("res://assets/ui/logo.png"), 550, Vector2(540, 300)))
	var web := OS.has_feature("web")
	n.add_child(UI.botao("JOGAR", Rect2(240, 1250, 600, 140), Color("ff8a3c"), func(): escolha(), 64))
	n.add_child(UI.botao("COLEÇÃO", Rect2(240, 1412, 600, 104), Color("b46bff"), func(): colecao(), 42))
	n.add_child(UI.botao("COMO JOGAR", Rect2(240, 1534, 600, 104), Color("6fc8ff"), func(): ComoJogar.abrir(n), 42))
	n.add_child(UI.botao("OPÇÕES", Rect2(240, 1656, 600 if web else 290, 104), Color("b9a06a"), func(): _opcoes(n), 38))
	if not web: n.add_child(UI.botao("SAIR", Rect2(550, 1656, 290, 104), Color("b9a06a"), func(): get_tree().quit(), 38))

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

func escolha() -> void:
	var n := _base("bg3", Color("4a90ff"), Color("b46bff"))
	var e := Escolha.new()
	e.post = post_mat; e.rival = Data.RIVAIS[fase]; e.num = fase + 1
	n.add_child(e)
	if not await ir(n): return
	e.voltar.connect(titulo)
	e.pronto.connect(func(t: Array):
		time = t; salvar()
		luta())
	e.iniciar(time)

func colecao() -> void:
	var n := _base("bg2", Color("ffc53d"), Color("4a90ff"))
	var c := Colecao.new()
	n.add_child(c)
	if not await ir(n): return
	c.voltar.connect(titulo)

func luta() -> void:
	var b := Battle.new()
	b.rival = Data.RIVAIS[fase]
	b.nivel = b.rival.nivel
	b.time = time
	b.post = post_mat
	b.robo = robo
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
