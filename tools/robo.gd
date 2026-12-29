extends Node
## Teste visual: usa mouse de verdade (eventos injetados) e salva capturas.
## Godot --path . -- --shots=C:/pasta
var m
var n := 0
func foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [m.shots, n, nome])
	n += 1
func seg(t: float) -> void:
	await get_tree().create_timer(t, true, false, true).timeout
func mouse(p: Vector2, tipo: int) -> void:   # 0 move, 1 aperta, 2 solta
	var q: Vector2 = get_viewport().get_screen_transform() * p
	var e: InputEventMouse
	if tipo == 0:
		e = InputEventMouseMotion.new()
		if apertado: e.button_mask = MOUSE_BUTTON_MASK_LEFT
	else:
		e = InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = tipo == 1
		apertado = tipo == 1
	e.position = q; e.global_position = q
	Input.parse_input_event(e)
	await get_tree().process_frame
var apertado := false
func clica(p: Vector2) -> void:
	await mouse(p, 0); await mouse(p, 1); await seg(0.06); await mouse(p, 2); await seg(0.1)
func arrasta(a: Vector2, b: Vector2, parar := "") -> void:
	await mouse(a, 0); await mouse(a, 1)
	for k in 10: await mouse(a.lerp(b, (k + 1) / 10.0), 0); await seg(0.02)
	if parar != "": await seg(0.35); await foto(parar)
	await mouse(b, 2)
func _ready() -> void:
	m = get_parent()
	if OS.get_cmdline_user_args().has("--rapido"): Sfx.rapido = true
	if OS.get_cmdline_user_args().has("--macaco"): await macaco(); return
	if OS.get_cmdline_user_args().has("--aula-pausa"): await aula_pausa(); return
	if OS.get_cmdline_user_args().has("--menus"): await menus(); return
	m.titulo()
	await seg(1.8); await foto("titulo")
	await clica(Vector2(540, 1320)); await seg(1.4); await foto("time")
	await clica(Vector2(845, 1820)); await seg(2.0); await foto("abertura")
	var b = m.tela
	if not b is Battle: print("ERRO: luta nao abriu"); get_tree().quit(1); return
	var jogadas := 0; var trocas := 0; var esc := 0; var fotos := {}
	var t0 := Time.get_ticks_msec()
	while not b.fim and Time.get_ticks_msec() - t0 < 88000:
		await seg(0.05)
		if b.guia and b.guia.mostrando and b.guia.aula.has("id") and not fotos.has(b.guia.aula.id): fotos[b.guia.aula.id] = 1; await seg(0.9); await foto("aula_" + b.guia.aula.id)
		if b.guia and b.guia.mostrando and b.guia.bt_ok.visible:
			await seg(0.4); await clica(b.guia.bt_ok.get_global_rect().get_center()); await seg(0.3)
			continue
		if b.ocupado:
			for l in b.hv: for h in l:      # uma foto de cada pose (PoseHeroi)
				var q: String = h.pose.atual
				if q != "" and not fotos.has(q): fotos[q] = 1; await seg(0.05); await foto("pose_" + q)
			for k in ["TURNO", "x"]: pass
			if b.atacante and not fotos.has("golpe"): fotos.golpe = 1; await seg(0.36); await foto("golpe")
			if b.carta_mesa and b.r.active == 1 and not fotos.has("inimigo"): fotos.inimigo = 1; await seg(0.3); await foto("carta_inimiga")
			continue
		if not fotos.has('simb'): fotos.simb = 1; b._simbolos(); await seg(0.5); await foto('simbolos'); b.fechar_modal(); await seg(0.2); b._pausa(); await seg(0.5); await foto('pausa'); b.fechar_modal(); b.toast('Faltam gemas'); await seg(0.4); await foto('aviso')
		var x := AI.choose(b.r, 1)
		if jogadas == 3 and not fotos.has("gira") and OS.get_cmdline_user_args().has("--gira"):
			fotos.gira = 1
			var w := get_window().size
			for k in 2:
				get_window().size = Vector2i(w.y, w.x) if k == 0 else w
				await seg(1.0); await foto("girado")
				confere(Mesa.deitada == (get_window().size.x > get_window().size.y), "formato segue a janela")
			b._pausa(); await seg(0.5); await foto("tela_auto")
			for q in [1, 2, 0]:
				await clica(b.modal.position + Vector2(610, 712)); await seg(1.0)
				var quer: bool = q == 1 or q == 0 and w.x > w.y
				confere(Sfx.tela == q and Mesa.deitada == quer and b.modal != null, "opcao de tela " + Telas.FORMATOS[q])
				await foto("tela_" + Telas.FORMATOS[q].to_lower())
			b.fechar_modal(); await seg(0.3)
			continue
		if x.a == "choose":
			esc += 1
			if not fotos.has("escolha"): fotos.escolha = 1; await seg(0.4); await foto("escolha")
			await clica(b.hv[0][x.i].position)
		elif x.a == "play":
			jogadas += 1
			var antes: int = b.r.s[0].hand.size()
			await arrasta(b.mao[x.i].alvo + Vector2(-60 if b.mao.size() > 5 else 0, 0), Mesa.v("centro") + Vector2(0, 200), "arrastando" if jogadas == 1 else "")
			if not b.ocupado and b.r.s[0].hand.size() == antes and not b.fim: print("AVISO: carta nao saiu ", b.mao.size())
			if jogadas in [2, 4]: await seg(0.55); await foto("impacto")
		elif x.a == "swap":
			trocas += 1
			if trocas == 1:
				await clica(b.hv[0][x.i].position); await seg(0.4); await foto("detalhe")
				if b.modal: await clica(b.modal.position + Vector2(490, 566)); await seg(0.55); await foto("entrada")
			else: await arrasta(b.hv[0][x.i].position, Mesa.v("frente")[0], "trocando" if trocas == 2 else "")
		else:
			if not fotos.has("mao"): fotos.mao = 1; await mouse(b.mao[0].alvo if b.mao.size() else Vector2.ZERO, 0); await seg(0.4); await foto("mao")
			await clica(Mesa.v("atacar").get_center())
	await seg(1.4); await foto("fim")
	await seg(2.5); await foto("resultado")
	if OS.get_cmdline_user_args().has("--gira"):
		var w := get_window().size
		get_window().size = Vector2i(w.y, w.x); await seg(1.5); await foto("resultado_girado")
	print("luta terminou: ", b.fim, " | vencedor ", b.r.winner, " | cartas ", jogadas, " trocas ", trocas, " escolhas ", esc, " | fps ", Engine.get_frames_per_second())
	await clica(Mesa.v("res_bt")[0].get_center()); await seg(1.0)
	print("botao do resultado abriu nova luta: ", m.tela is Battle and m.tela != b)
	get_tree().quit()

## A aula espera a pausa fechar, e some enquanto a pausa estiver por cima dela.
func aula_pausa() -> void:
	m.time = Data.ORDEM.slice(0, 3); m.luta()
	for k in 60:
		await seg(0.05)
		if m.tela is Battle and m.tela.guia: break
	if not m.tela is Battle: print("ERRO: luta nao abriu"); get_tree().quit(1); return
	var b = m.tela
	var g = b.guia
	b._pausa()
	confere(b.modal != null and b.ocupado and not g.mostrando, "pausa aberta antes da vez do jogador")
	var t0 := Time.get_ticks_msec()
	while b.ocupado and Time.get_ticks_msec() - t0 < 40000: await seg(0.1)
	await seg(1.0); await foto("pausa_sem_aula")
	confere(not b.ocupado and b.modal != null and not g.mostrando, "aula espera a pausa")
	var bt: Vector2 = b.modal.position + Vector2(250, 50)
	await clica(bt + Mesa.v("menu_bt")[1]); await seg(0.6); await foto("simbolos_sem_aula")
	confere(b.modal != null and b.modal.has_meta("simbolos") and not g.mostrando, "aula espera os simbolos")
	await clica(b.modal.position + Vector2(200, 40)); await seg(1.0); await foto("aula_depois")
	confere(b.modal == null and g.mostrando and g.capa.visible, "aula aparece ao fechar")
	b._pausa(); await seg(0.5); await foto("pausa_sobre_aula")
	confere(g.mostrando and not g.capa.visible, "aula some com a pausa por cima")
	var w := get_window().size
	get_window().size = Vector2i(w.y, w.x); await seg(1.0); await foto("girou")
	confere(b.menu_aberto() and not g.capa.visible, "continua escondida ao girar")
	await clica(b.modal.position + Vector2(250, 50) + Mesa.v("menu_bt")[0]); await seg(0.8); await foto("aula_voltou")
	confere(b.modal == null and g.capa.visible and g.mostrando and g.aula.id == "objetivo", "mesma aula volta")
	await clica(g.bt_ok.get_global_rect().get_center()); await seg(1.5)
	confere(Guia.vistos.has("objetivo") and g.aula.get("id", "") == "frente", "aula seguinte abre")
	get_tree().quit()

## Menus: titulo, colecao (rolar, filtrar, ampliar) e escolha do time.
func confere(certo: bool, o_que: String) -> void:
	print("ok: " if certo else "ERRO: ", o_que)
func menus() -> void:
	m.titulo(); await seg(1.8); await foto("titulo")
	m._opcoes(m.tela); await seg(0.4); await foto("opcoes"); await clica(Vector2(540, 1343)); await seg(0.3)
	await clica(Vector2(540, 1464)); await seg(0.4); await foto("amigo"); confere(is_instance_valid(m.janela), "aviso do duelo com amigo"); await clica(Vector2(540, 1155)); await seg(0.4); confere(not is_instance_valid(m.janela), "fecha o aviso")
	await clica(Vector2(540, 1700)); await seg(0.9); await foto("como_jogar")
	await clica(Vector2(320, 619)); await seg(0.9); await foto("como_detalhe")
	await clica(Vector2(780, 1495)); await seg(0.6); await foto("como_proximo")
	await clica(Vector2(200, 322)); await seg(0.5)
	await clica(Vector2(540, 1558)); await seg(0.5)
	await clica(Vector2(540, 1582)); await seg(1.2); await foto("colecao")
	var c = m.tela.get_child(1)
	confere(c is Colecao, "abre a colecao")
	var ids := {}
	for f in c.filas:
		for q in f.get_children():
			if q is CardView: ids[q.id] = 1
	confere(ids.size() == Data.CARTAS.size(), "mostra as %d cartas" % ids.size())
	await clica(Vector2(425, 480)); await seg(0.6); await foto("carta_ampliada")
	confere(c.zoom != null, "amplia carta"); await clica(Vector2(540, 1800)); await seg(0.3); confere(c.zoom == null, "fecha carta")
	await clica(Vector2(164, 480)); await seg(0.6); await foto("heroi_ampliado"); await clica(Vector2(540, 1800)); await seg(0.3)
	await arrasta(Vector2(540, 1500), Vector2(540, 700)); confere(c.y > 500 and c.zoom == null, "rola arrastando (%d)" % c.y); await seg(0.3)
	for k in 12: await arrasta(Vector2(540, 1600), Vector2(540, 400))
	await seg(0.9); confere(absf(c.y - c._max()) < 3, "para no fim da lista"); await foto("colecao_fim")
	await clica(Vector2(335 + 129, 190)); await seg(0.5); await foto("colecao_filtro"); confere(c.filas.size() == 2, "filtra Esmeralda")
	await clica(Vector2(540, 1820)); await seg(1.2)
	await clica(Vector2(540, 1320)); await seg(1.6); await foto("time")
	var e = m.tela.get_child(1)
	confere(e is Escolha and not e.sel.has(""), "time anterior ja vem montado")
	var a: Array = e.sel.duplicate()
	await clica(e.VAGA[1]); await seg(0.6); confere(e.sel[0] == a[0] and e.sel[1] == "", "toque no slot tira o heroi dele")
	await clica(Vector2(845, 1820)); await seg(0.6); confere(m.tela.get_child(1) == e, "nao luta com time incompleto")
	var novo: String = Data.ORDEM.filter(func(x): return not e.sel.has(x) and x != a[1])[0]
	await clica(e.grade[novo].position); await seg(0.24); await foto("time_impacto"); await seg(0.5); confere(e.sel[1] == novo, "entra na vaga livre")
	await clica(e.grade[a[1]].position); await seg(0.3); confere(not e.sel.has(a[1]), "time cheio nao aceita quarto"); await foto("time_cheio")
	for k in 3:
		await clica(Vector2(465, 1820)); await clica(Vector2(465, 1820)); await seg(2.4)
		var u := {}; for x in e.sel: u[x] = 1
		confere(u.size() == 3 and not u.has("") and not e.ocupado, "aleatorio: " + ", ".join(e.sel))
	await foto("time_aleatorio")
	var z: Array = e.sel.duplicate()
	await clica(Vector2(845, 1820)); await seg(1.5); confere(m.tela is Battle and m.time == z, "luta com o time escolhido")
	m.tela.detalhe(m.tela.hv[0][1])
	await seg(0.5); await foto("detalhe")
	get_tree().quit()

## Cliques e arrastos aleatorios, pausa e desistencia no meio das animacoes.
func macaco() -> void:
	Sfx.rapido = true
	var lutas := 0; var acoes := 0
	var t0 := Time.get_ticks_msec()
	var antes = null
	var quedas := 0; var soltos := 0
	while Time.get_ticks_msec() - t0 < 60000:
		if not m.tela is Battle:
			m.fase = randi() % 3
			var l: Array = Data.ORDEM.duplicate(); l.shuffle(); m.time = l.slice(0, 3)
			m.luta(); lutas += 1
			await seg(1.0)
		var b = m.tela
		if not is_instance_valid(b): await seg(0.1); continue
		acoes += 1
		if OS.get_cmdline_user_args().has("--gira") and randf() < 0.08:
			var w := get_window().size
			get_window().size = Vector2i(w.y, w.x)
			await seg(0.2)
			if not is_instance_valid(b): continue
		var p := Vector2(randf_range(20, Mesa.tam().x - 20), randf_range(Mesa.tam().y * 0.1, Mesa.tam().y - 20))
		var rm: Rect2 = Mesa.v("r_mao")
		if randf() < 0.55: await arrasta(rm.position + rm.size * Vector2(randf(), randf_range(0.2, 0.9)), p)
		elif randf() < 0.4: await arrasta(Mesa.v("banco")[0].pick_random(), Mesa.v("frente")[0])
		elif randf() < 0.3: await clica(Mesa.v("atacar").get_center())
		else: await clica(p)
		if is_instance_valid(b) and b is Battle:
			for c in b.mao:
				if not is_instance_valid(c): print("ERRO: carta invalida na mao")
			if not b.ocupado and b.mao.size() != b.r.s[0].hand.size(): print("ERRO: mao da tela difere das regras")
			if not b.ocupado and b.mao_ini.size() != b.r.s[1].hand.size(): print("ERRO: mao inimiga difere ", b.mao_ini.size(), " ", b.r.s[1].hand.size())
			if not b.ocupado:
				for q in 2:
					if b.r_f[q] != b.r.s[q].f: print("ERRO: frente difere")
					for i in 3:
						if b.hv[q][i].morto:
							quedas += 1
							if b.hv[q][i].l_hp.modulate.a > 0.01 and b.hv[q][i].is_visible_in_tree(): soltos += 1; print("ERRO: HP solto de quem caiu")
						if b.hv[q][i].hp != b.r.s[q].h[i][1]: print("ERRO: vida difere")
						elif b.r.s[q].h[i][3] != (int(b.hv[q][i].l_ven.text) if b.hv[q][i].ven.visible else 0): print("ERRO: veneno difere")
						elif b.hv[q][i].carga != b.r.s[q].h[i][2]: print("ERRO: carga difere ", b.hv[q][i].id)
			if randf() < 0.03: b.sair.emit(); await seg(1.0)
	await foto("macaco")
	print("macaco: ", lutas, " lutas, ", acoes, " acoes, checagens de herois caidos ", quedas, ", orfaos ", Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	get_tree().quit()
