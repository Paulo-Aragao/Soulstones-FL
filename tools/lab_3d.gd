extends SceneTree
## Laboratorio do efeito 3D: a mesma carta em cada estilo de HeroView.ESTILOS, lado a lado.
## Abrir: LAB_3D.bat. Mouse inclina; clique ou setas trocam o heroi; espaco da um golpe; E liga o escudo.
## Fotos: -- --fotos=C:/pasta   (reto, inclinado, os 12 herois e os quadros de um giro completo)
const NOMES := ["reto", "suave", "vitrine", "salta"]
const TITULOS := ["HOJE", "SUAVE", "VITRINE", "SALTA"]
var ids: Array
var n := 0
var cartas: Array = []
var palco: Node2D
var l_heroi: Label
var HV: GDScript
var U: GDScript
var escudo := false

func _initialize() -> void:
	await process_frame
	HV = load("res://scripts/hero_view.gd"); U = load("res://scripts/ui.gd")
	ids = load("res://scripts/data.gd").ORDEM
	root.content_scale_size = Vector2i(1920, 1080)
	root.size = Vector2i(1600, 900); root.move_to_center()
	palco = Node2D.new(); root.add_child(palco)
	var f: Sprite2D = U.fundo("bg1", Vector2(1920, 1080)); f.modulate = Color(0.4, 0.4, 0.48)
	palco.add_child(f)
	for k in 4: palco.add_child(U.caixa(U.label(TITULOS[k], 54, Color("ffe2b0"), U.titulo(), 14), Rect2(k * 480, 90, 480, 80)))
	l_heroi = U.label("", 46, Color.WHITE, U.titulo(), 12)
	palco.add_child(U.caixa(l_heroi, Rect2(0, 900, 1920, 70)))
	root.window_input.connect(_tecla)
	var pasta := ""
	for a in OS.get_cmdline_user_args(): if a.begins_with("--fotos="): pasta = a.trim_prefix("--fotos=")
	_monta()
	if pasta != "": _fotos(pasta)
	elif OS.get_cmdline_user_args().has("--medir"): _medir()

func _monta() -> void:
	for c in cartas: c.queue_free()
	cartas.clear()
	for k in 4:
		var h = HV.new(ids[n], 0, k)
		h.usar_estilo(NOMES[k]); h.set_frente(true); h.fase = 0.0
		h.position = Vector2(240 + k * 480, 540)
		palco.add_child(h); cartas.append(h)
	l_heroi.text = load("res://scripts/data.gd").HEROIS[ids[n]].nome

func _tecla(e: InputEvent) -> void:
	var passo := 0
	if e is InputEventMouseButton and e.pressed: passo = 1 if e.button_index == MOUSE_BUTTON_LEFT else 0
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_RIGHT: passo = 1
			KEY_LEFT: passo = -1
			KEY_SPACE: for h in cartas: h.bater(0.8)
			KEY_E:
				escudo = not escudo
				for h in cartas: h.set_escudo(3 if escudo else 0)
			KEY_ESCAPE: quit()
	if passo: n = posmod(n + passo, ids.size()); _monta()

func _foto(c: String, v: Vector2) -> void:
	for h in cartas:
		h.set_process(false); h.corpo.position = Vector2.ZERO; h.corpo.rotation = 0.0
		h.incl = v
		if h.est: h._gira()
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png(c)

func _fotos(p: String) -> void:
	DirAccess.make_dir_recursive_absolute(p)
	await create_timer(0.5).timeout
	await _foto(p + "/reto.png", Vector2.ZERO)
	for k in ids.size():
		n = k; _monta()
		await _foto("%s/heroi_%02d.png" % [p, k], Vector2(0.9, 0.5) if k % 2 == 0 else Vector2(-0.9, -0.5))
	for id in ["gael", "lucille"]:
		n = ids.find(id); _monta()
		for q in 50:
			var a := TAU * q / 50.0
			await _foto("%s/giro_%s_%03d.png" % [p, id, q], Vector2(cos(a), sin(a)))
	quit()

## Custo do desenho com 12 herois na tela, em cada estilo.
func _medir() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var v := root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(v, true)
	for c in cartas: c.queue_free()
	cartas.clear()
	for e in NOMES:
		var l := []
		var t0 := Time.get_ticks_usec()
		for k in 12:
			var h = HV.new(ids[k], 0, k); h.usar_estilo(e)
			h.position = Vector2(170 + (k % 6) * 316, 300 + (k / 6) * 480); h.scale = Vector2.ONE * 0.8
			palco.add_child(h); l.append(h)
		var cria := (Time.get_ticks_usec() - t0) / 1000.0
		await create_timer(0.6).timeout
		var gpu := 0.0
		t0 = Time.get_ticks_usec()
		for q in 100: for h in l: h._process(0.001)
		var cpu := (Time.get_ticks_usec() - t0) / 100000.0
		for q in 300:
			await process_frame
			gpu += RenderingServer.viewport_get_measured_render_time_gpu(v)
		print("%s: gpu %.2f ms, processador %.3f ms por quadro, criar as 12 %.1f ms" % [e, gpu / 300.0, cpu, cria])
		for h in l: h.queue_free()
		await process_frame
	quit()
