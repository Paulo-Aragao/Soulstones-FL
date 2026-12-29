extends Node
## Troca de telas: titulo, escolha do time, luta e resultado.
var tela: Node2D
var post_mat: ShaderMaterial
var time: Array = ["lucille", "aiyra", "magnus"]
var fase := 0
var robo := false
var shots := ""
var pvp: Pvp = null
var janela: Control = null      # resultado ou aviso por cima do duelo
var refaz_resultado := Callable()     # monta de novo a tela de resultado quando o formato muda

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
		if a == "--robo-amigo": robo = true; robo_amigo = true
		if a.begins_with("--shots="): shots = a.trim_prefix("--shots=")
		if a.begins_with("--vida="): Data.VIDA = int(a.trim_prefix("--vida="))      # teste: luta curta
		if a.begins_with("--fase="): fase = int(a.trim_prefix("--fase="))
	if OS.has_feature("web"): pass      # no navegador, quem manda no tamanho e a pagina
	elif shots == "" and DisplayServer.get_name() != "headless":
		var u := DisplayServer.screen_get_usable_rect()
		var h := int(u.size.y * 0.93)
		var l := mini(int(h * 16.0 / 9.0), int(u.size.x * 0.96))      # no computador, abre deitada
		get_window().size = Vector2i(l, int(l * 9.0 / 16.0))
		get_window().position = u.position + (u.size - get_window().size) / 2
	elif OS.get_cmdline_user_args().has("--deitada"): get_window().size = Vector2i(1280, 720)
	ArteHeroi.adianta(self)
	var c := ConfigFile.new()
	if c.load("user://jogo.cfg") == OK:
		Guia.carregar(c.get_value("j", "guia", []))
		var t: Array = c.get_value("j", "time", time)
		if t.size() == 3 and t.all(func(x): return Data.HEROIS.has(x)): time = t
	if shots != "":
		add_child(load("res://tools/robo.gd").new())
	elif robo and not robo_amigo: luta()
	else:
		var convite := CanalWeb.convite_do_link()
		if convite == "": intro()
		else:
			await titulo()
			amigo(convite)
var robo_amigo := false      # teste: o computador joga por este lado no duelo com amigo

## Os menus ainda so existem em pe. O duelo segue o formato da janela.
func _formato_de(t: Node) -> bool:
	if not t is Battle: return false
	if Sfx.tela > 0: return Sfx.tela == 1      # escolha do jogador nas opcoes
	var w := get_window().size
	return (w.x > w.y or _navegador_de_pc())

## No navegador do computador o duelo e sempre deitado. Celular e tablet seguem o jeito de segurar.
func _navegador_de_pc() -> bool:
	return OS.has_feature("web") and not OS.has_feature("web_android") and not OS.has_feature("web_ios") and not DisplayServer.is_touchscreen_available()

func _aplica_formato(d: bool) -> void:
	Mesa.deitada = d
	post_mat.set_shader_parameter("prop", Mesa.tam().x / Mesa.tam().y)
	get_window().content_scale_size = Vector2i(Mesa.tam())

## Confere a cada quadro: se a janela mudou no meio de uma jogada, espera a animacao acabar.
func _process(_dt: float) -> void:
	if trocando or not tela is Battle or _formato_de(tela) == Mesa.deitada: return
	if tela.fim:
		if refaz_resultado.is_valid():
			_aplica_formato(not Mesa.deitada)
			tela.girar()
			refaz_resultado.call()
	elif tela.pode_girar():
		_aplica_formato(not Mesa.deitada)
		tela.girar()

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
	refaz_resultado = Callable()
	_aplica_formato(_formato_de(nova))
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
	n.add_child(UI.botao("DUELO COM AMIGO", Rect2(240, 1412, 600, 104), Color("ff5a78"), func(): amigo(), 42))
	n.add_child(UI.botao("COLEÇÃO", Rect2(240, 1530, 600, 104), Color("b46bff"), func(): colecao(), 42))
	n.add_child(UI.botao("COMO JOGAR", Rect2(240, 1648, 600, 104), Color("6fc8ff"), func(): ComoJogar.abrir(n), 42))
	n.add_child(UI.botao("OPÇÕES", Rect2(240, 1766, 600 if web else 290, 104), Color("b9a06a"), func(): _opcoes(n), 38))
	if not web: n.add_child(UI.botao("SAIR", Rect2(550, 1766, 290, 104), Color("b9a06a"), func(): get_tree().quit(), 38))

func _veu(n: Node2D) -> Control:
	var v := ColorRect.new()
	v.color = Color(0, 0, 0, 0.72); v.size = Mesa.tam(); v.z_index = 70
	n.add_child(v)
	return v

func _opcoes(n: Node2D) -> void:
	var v := _veu(n)
	var p := UI.painel(Rect2(140, 457, 800, 986), Color(0.05, 0.06, 0.12, 0.98))
	v.add_child(p)
	p.add_child(UI.caixa(UI.label("OPÇÕES", 60, Color("ffe2b0"), UI.titulo()), Rect2(0, 40, 800, 90)))
	Telas.opcoes(p, 160)
	p.add_child(UI.botao("FECHAR", Rect2(200, 836, 400, 100), Color("3fe08a"), v.queue_free))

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
	if trocando: return      # saiu bem no fim da luta
	if venceu and not b.pvp: fase += 1
	var campeao := not b.pvp and fase >= Data.RIVAIS.size()
	refaz_resultado = func():
		if is_instance_valid(janela): janela.queue_free()
		janela = _monta_resultado(b, venceu, campeao)
	refaz_resultado.call()
	if campeao: fase = 0

func _monta_resultado(b: Battle, venceu: bool, campeao: bool) -> Control:
	var larg := Mesa.tam().x
	var bts: Array = Mesa.v("res_bt")
	var v := _veu(b)
	v.modulate.a = 0.0
	v.create_tween().tween_property(v, "modulate:a", 1.0, 0.4)
	var tt := "CAMPEÃO!" if campeao else ("VITÓRIA!" if venceu else "DERROTA")
	v.add_child(UI.caixa(UI.label(tt, 120, Color("ffd257") if venceu else Color("ff6a5a"), UI.titulo(), 24), Rect2(0, Mesa.v("res_tit"), larg, 170)))
	var sub := "Você venceu os três rivais" if campeao else ("Próximo rival: %s" % Data.RIVAIS[fase].nome if venceu and not b.pvp else "Tente outra ordem ou outro time")
	if b.pvp: sub = _sub_amigo()
	l_sub = UI.label(sub, 42)
	v.add_child(UI.caixa(l_sub, Rect2(0, Mesa.v("res_sub"), larg, 70)))
	for k in 3:
		var h := HeroView.new(time[k], 0, k)
		v.add_child(h)
		h.set_frente(true); h.atk_ic.visible = false; h.l_atk.visible = false
		h.set_hp(b.r.s[0].h[k][1])
		if b.r.s[0].h[k][1] <= 0: h.mat.set_shader_parameter("cinza", 0.9)
		h.position = Mesa.v("res_heroi") + Vector2((k - 1) * Mesa.v("res_passo"), 0); h.scale = Vector2.ZERO
		h.create_tween().tween_property(h, "scale", Vector2.ONE * 0.75, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.3 + k * 0.15)
	if b.pvp:
		if b.pvp.caido == "":
			if b.pvp.meu.is_empty():
				v.add_child(UI.botao("REVANCHE", bts[0], Color("ff8a3c"), func():
					b.pvp.escolher(time)
					if is_instance_valid(b) and refaz_resultado.is_valid(): refaz_resultado.call(), 50))
				v.add_child(UI.botao("MUDAR O TIME", bts[1], Color("6fc8ff"), escolha_amigo, 42))
		v.add_child(UI.botao("MENU", bts[2], Color("b9a06a"), sair_amigo, 38))
		return v
	if campeao:
		v.add_child(UI.botao("JOGAR DE NOVO", bts[0], Color("ff8a3c"), escolha, 50))
	else:
		v.add_child(UI.botao("PRÓXIMO DUELO" if venceu else "REVANCHE", bts[0], Color("ff8a3c"), luta, 50))
		v.add_child(UI.botao("MUDAR O TIME", bts[1], Color("6fc8ff"), escolha, 42))
	v.add_child(UI.botao("MENU", bts[2], Color("b9a06a"), func(): fase = 0; titulo(), 38))
	return v

# ---------------- duelo com amigo ----------------
const LINK := "https://paulo-aragao.github.io/Soulstones-FL/"
var l_sub: Label

func amigo(convite := "") -> void:
	if pvp or trocando: return
	if not CanalWeb.existe():
		_recado("DUELO COM AMIGO", "Por enquanto este modo só funciona\nna versão do navegador", "ABRIR NO NAVEGADOR", func(): OS.shell_open(LINK))
		return
	var c := CanalWeb.new()
	ligar_amigo(c)
	c.cancelou.connect(func(): if pvp: pvp.encerrar(); pvp = null)
	c.abrir(convite)

func ligar_amigo(c: Canal) -> void:
	pvp = Pvp.new(c)
	add_child(pvp)
	pvp.pronto.connect(escolha_amigo)
	pvp.comecou.connect(_luta_amigo)
	pvp.rival_escolheu.connect(_pinta_amigo)
	pvp.caiu.connect(_caiu_amigo)

func sair_amigo() -> void:
	if pvp: pvp.encerrar(); pvp = null
	titulo()

## O rival pode mandar algo no meio de uma troca de tela, e ir() recusaria a tela nova.
func _livre() -> void:
	while trocando: await get_tree().process_frame

func escolha_amigo() -> void:
	var p := pvp
	await _livre()
	if p != pvp or not p: return
	var n := _base("bg3", Color("4a90ff"), Color("ff5a78"))
	var e := Escolha.new()
	e.post = post_mat; e.aviso = "Duelo com amigo"
	n.add_child(e)
	if not await ir(n): return
	e.voltar.connect(sair_amigo)
	e.pronto.connect(func(t: Array):
		time = t; salvar()
		_recado("TIME PRONTO", "Esperando o rival escolher", "SAIR", sair_amigo)
		p.escolher(t))
	e.iniciar(time)
	_pinta_amigo()
	if p.caido != "": _caiu_amigo()

func _sub_amigo() -> String:
	if pvp.caido != "": return pvp.caido.replace("\n", " ")
	if not pvp.meu.is_empty(): return "Esperando o rival"
	return "O rival quer outro duelo!" if not pvp.dele.is_empty() else "Duelo com amigo"

func _pinta_amigo() -> void:
	if not pvp: return
	if tela is Battle:
		if tela.fim and is_instance_valid(l_sub): l_sub.text = _sub_amigo()
	elif tela and tela.get_child_count() > 1 and tela.get_child(1) is Escolha and not pvp.dele.is_empty():
		tela.get_child(1).l_aviso.text = "Duelo com amigo: o rival já escolheu"

func _luta_amigo() -> void:
	var p := pvp
	await _livre()
	if p != pvp or not p: return
	var b := Battle.new()
	b.pvp = p
	b.rival = {"nome": "Rival", "time": p.times[1], "bg": "bg%d" % (p.semente % 3 + 1)}
	b.time = p.times[0]
	b.post = post_mat
	b.robo = robo
	b.sair.connect(sair_amigo)
	b.acabou.connect(resultado.bind(b))
	b.abandono.connect(func(): b.fim = true; _aviso_queda())
	ir(b)

func _caiu_amigo() -> void:
	if trocando: return                    # quem abre a tela nova confere pvp.caido
	if tela is Battle:
		if tela.fim and refaz_resultado.is_valid(): refaz_resultado.call()
		return                             # no meio da luta, o duelo termina a jogada e avisa por `abandono`
	_aviso_queda()

func _aviso_queda() -> void:
	refaz_resultado = func(): _recado("FIM DO DUELO", pvp.caido, "MENU", sair_amigo)
	refaz_resultado.call()

## Janela com um texto e um botao, nos dois formatos. Fora do duelo com amigo ganha tambem VOLTAR.
func _recado(tit: String, txt: String, bt: String, f: Callable) -> void:
	if is_instance_valid(janela): janela.queue_free()
	janela = _veu(tela)
	var v := janela
	var p := UI.painel(Rect2(Mesa.meio() - Vector2(450, 280), Vector2(900, 560)), Color(0.05, 0.06, 0.12, 0.98))
	v.add_child(p)
	p.add_child(UI.caixa(UI.label(tit, 60, Color("ffe2b0"), UI.titulo()), Rect2(0, 40, 900, 90)))
	p.add_child(UI.caixa(UI.label(txt, 40), Rect2(30, 140, 840, 150)))
	p.add_child(UI.botao(bt, Rect2(150, 310 if not pvp else 390, 600, 100), Color("ff8a3c") if not pvp else Color("b9a06a"), f, 42))
	if not pvp: p.add_child(UI.botao("VOLTAR", Rect2(150, 430, 600, 90), Color("b9a06a"), v.queue_free, 38))
