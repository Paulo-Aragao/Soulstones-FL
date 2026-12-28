extends SceneTree
## Laboratorio das poses: ataque, dor e vitoria (PoseHeroi) na carta, sem precisar jogar.
## Abrir: LAB_POSES.bat. 1 ataque, 2 dor, 3 vitoria, 4 queda; setas ou clique trocam o heroi; espaco repete tudo; ESC sai.
## Quadros para video: --fixed-fps 30 -s tools/lab_poses.gd -- --quadros=C:/pasta [--heroi=lucille]
const TITULOS := ["ATAQUE", "DOR", "VITÓRIA"]
var ids: Array
var n := 0
var cartas: Array = []
var palco: Node2D
var l_heroi: Label
var HV: GDScript
var U: GDScript
var solto := true       # repete sozinho

func _initialize() -> void:
	await process_frame
	HV = load("res://scripts/hero_view.gd"); U = load("res://scripts/ui.gd")
	ids = load("res://scripts/data.gd").ORDEM
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(1600, 900)
	palco = Node2D.new(); root.add_child(palco)
	var f: Sprite2D = U.fundo("bg1", Vector2(1600, 900)); f.modulate = Color(0.4, 0.4, 0.48)
	palco.add_child(f)
	for k in 3: palco.add_child(U.caixa(U.label(TITULOS[k], 54, Color("ffe2b0"), U.titulo(), 14), Rect2(k * 520 + 20, 24, 520, 70)))
	l_heroi = U.label("", 42, Color.WHITE, U.titulo(), 12)
	palco.add_child(U.caixa(l_heroi, Rect2(0, 822, 1600, 60)))
	root.window_input.connect(_tecla)
	var pasta := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--quadros="): pasta = a.trim_prefix("--quadros=")
		if a.begins_with("--heroi="): n = maxi(0, ids.find(a.trim_prefix("--heroi=")))
	if pasta != "": await _quadros(pasta); return
	root.size = Vector2i(1600, 900); root.move_to_center()
	_monta()
	while true:
		await create_timer(2.6).timeout
		if solto: _todas()

func _monta() -> void:
	for c in cartas: c.queue_free()
	cartas.clear()
	for k in 3:
		var h = HV.new(ids[n], 0, k)
		h.set_frente(true); h.fase = 0.0
		h.incl_fixa = Vector2(0.15, 0.05)
		h.position = Vector2(280 + k * 520, 450)
		palco.add_child(h); cartas.append(h)
	l_heroi.text = "%s      1 ataque   2 dor   3 vitória   4 queda   setas trocam" % load("res://scripts/data.gd").HEROIS[ids[n]].nome
	_todas()

func _faz(h, k: int) -> void:
	match k:
		0: h.pose.ataque()
		1: h.flash(); h.bater(0.8, Vector2.LEFT); h.pose.dor(0.6)
		2: h.pose.vitoria()

func _todas() -> void:
	for k in 3: _faz(cartas[k], k)

func _tecla(e: InputEvent) -> void:
	var passo := 0
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: passo = 1
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_RIGHT: passo = 1
			KEY_LEFT: passo = -1
			KEY_1, KEY_2, KEY_3:
				solto = false
				for h in cartas: _faz(h, e.keycode - KEY_1)
			KEY_4: solto = false; for h in cartas: h.cair()
			KEY_SPACE: solto = true; _monta()
			KEY_ESCAPE: quit()
	if passo: n = posmod(n + passo, ids.size()); _monta()

func _quadros(p: String) -> void:
	DirAccess.make_dir_recursive_absolute(p)
	var so_um := false
	for a in OS.get_cmdline_user_args(): if a.begins_with("--heroi="): so_um = true
	var q := 0
	for k in (1 if so_um else ids.size()):
		if not so_um: n = k
		_monta()
		for j in 8: await process_frame
		_todas()
		for j in 48:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg("%s/%04d.jpg" % [p, q], 0.92)
			q += 1
	quit()
