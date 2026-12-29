extends SceneTree
## Godot --headless --path . -s tools/testes.gd -- [partidas]
var falhas := 0
func ok(c: bool, n: String) -> void:
	if not c: falhas += 1; print("FALHOU: ", n)
func novo(a: Array, b: Array) -> Rules:
	var r := Rules.new(); r.setup(a, b, 0, 1); r.start(); r.turn = 1
	r.s[0].gems = 3; r.s[1].hand = [[900, "bencao"]]; return r
func mao(r: Rules, ids: Array) -> void:
	r.s[0].hand = []
	for i in ids: r.uid += 1; r.s[0].hand.append([r.uid, i])
func _init() -> void:
	unit(); amigos(); sim(); quit(1 if falhas > 0 else 0)
func unit() -> void:
	var V := Data.VIDA
	var r := novo(["estevao", "lucille", "magnus"], ["narakayi", "bonsilf", "mugen"])
	ok(r.golpe(0) == Data.HEROIS.estevao.golpe + 1, "Lucille atras +1")
	mao(r, ["flecha_comum", "flecha_comum"]); r.act({"a": "play", "i": 0}); ok(r.s[1].h[0][1] == V - 2, "sem bonus antigo de Magnus")
	r.s[0].h[1][2] = 2; r.act({"a": "swap", "i": 1})
	ok(r.s[1].h[0][1] == V - 4 and r.s[0].h[1][2] == 0 and r.s[0].f == 1, "Entrada de Lucille")
	ok(not r.can_swap(), "uma troca por turno")
	# Magnus: 3a carta compra 1; entrada compra ate 2 e devolve a gema
	r = novo(["lucille", "magnus", "lira"], ["narakayi", "bonsilf", "lucille"])
	mao(r, ["flecha_comum", "flecha_comum", "flecha_comum"])
	r.act({"a": "play", "i": 0}); r.act({"a": "play", "i": 0}); ok(r.s[0].hand.size() == 1, "2 cartas nao compram")
	r.act({"a": "play", "i": 0}); ok(r.s[0].hand.size() == 1, "3a carta compra 1")
	r = novo(["lucille", "magnus", "lira"], ["narakayi", "bonsilf", "lucille"])
	mao(r, []); r.s[0].h[1][2] = 3; r.act({"a": "swap", "i": 1}); ok(r.s[0].hand.size() == 2 and r.s[0].gems == 3, "Magnus entra: compra 2 e +1 gema")
	# Aiyra: espinhos no golpe, inclusive bloqueado
	r = novo(["lucille", "bonsilf", "magnus"], ["narakayi", "aiyra", "mugen"])
	r.act({"a": "end"}); ok(r.s[0].h[0][1] == V - 1 and r.s[1].h[0][1] == V - 2, "espinhos devolvem 1")
	r = novo(["lucille", "aiyra", "lira"], ["narakayi", "bonsilf", "lucille"])
	for h in r.s[0].h: h[1] = 6
	r.s[0].h[1][2] = 2; r.act({"a": "swap", "i": 1}); ok(r.s[0].h[1][1] == 12 and r.s[0].h[0][1] == 6, "Aiyra cura so ela")
	# espinhos derrubam quem bateu: ele escolhe e o turno passa
	r = novo(["lucille", "bonsilf", "lira"], ["narakayi", "aiyra", "mugen"])
	r.s[0].h[0][1] = 1; r.act({"a": "end"}); ok(r.pending == 0 and r.active == 0, "espinhos derrubam atacante")
	r.act({"a": "choose", "i": 1}); ok(r.active == 1 and r.pending < 0, "turno passa depois")
	# Nara: 1 no mais fraco de tras ao trocar
	r = novo(["lucille", "nara", "lira"], ["narakayi", "bonsilf", "lucille"])
	r.s[1].h[2][1] = 9; r.act({"a": "swap", "i": 2}); ok(r.s[1].h[2][1] == 8, "Nara fere ao trocar")
	# Estevao: leva 1 no lugar, uma vez
	r = novo(["lucille", "bonsilf", "lira"], ["narakayi", "estevao", "lucille"])
	mao(r, ["flechas_duplas"]); r.act({"a": "play", "i": 0}); ok(r.s[1].h[0][1] == V - 3 and r.s[1].h[1][1] == V - 1, "juramento")
	r = novo(["lucille", "bonsilf", "lira"], ["narakayi", "estevao", "lucille"])
	r.s[1].h[1][1] = 1; mao(r, ["flecha_comum"]); r.act({"a": "play", "i": 0}); ok(r.s[1].h[0][1] == V - 2 and r.s[1].h[1][1] == 1, "juramento nao mata")
	# Lira: fim do turno e entrada
	r = novo(["lucille", "bonsilf", "lira"], ["narakayi", "bonsilf", "lucille"])
	r.s[0].h[1][1] = 5; r.act({"a": "end"}); ok(r.s[0].h[1][1] == 6, "Lira cura o mais ferido")
	r = novo(["lucille", "bonsilf", "lira"], ["narakayi", "bonsilf", "lucille"])
	for h in r.s[0].h: h[1] = 5
	r.s[0].h[2][2] = 3; r.act({"a": "swap", "i": 2}); ok(r.s[0].h[2][1] == 7 and r.s[0].h[0][1] == 7 and r.s[0].h[1][1] == 5, "Lira cura ela e quem saiu, ate 2")
	# Narakayi: queda da gema e carta; entrada que derruba compra 2
	r = novo(["lucille", "narakayi", "lira"], ["aiyra", "bonsilf", "lucille"])
	r.s[1].h[0][1] = 2; mao(r, ["flecha_comum"]); r.act({"a": "play", "i": 0}); ok(r.s[0].gems == 3 and r.s[0].hand.size() == 1, "Executor atras")
	r = novo(["lucille", "narakayi", "lira"], ["aiyra", "bonsilf", "lucille"])
	r.s[1].h[0][1] = 2; mao(r, []); r.act({"a": "end"}); ok(r.s[0].kept == 1, "queda no golpe guarda a gema")
	r = novo(["lucille", "narakayi", "lira"], ["aiyra", "bonsilf", "lucille"])
	r.s[1].h[0][1] = 2; mao(r, []); r.s[0].h[1][2] = 1; r.act({"a": "swap", "i": 1}); ok(r.s[0].hand.size() == 2 and r.s[0].h[1][1] == V, "Executor entra e derruba")
	# Mugen: veneno 2 -> perde 2 de uma vez e o veneno some; fura escudo; derruba no comeco do turno
	r = novo(["lucille", "mugen", "lira"], ["aiyra", "bonsilf", "lucille"])
	r.s[0].h[1][2] = 3; r.act({"a": "swap", "i": 1}); ok(r.s[1].h[0][3] == 2, "poe no maximo 2 de veneno")
	r.s[1].sh = 9; r.act({"a": "end"}); ok(r.s[1].h[0][1] == V - 2 and r.s[1].h[0][3] == 0, "veneno age no turno do alvo e some")
	r = novo(["lucille", "mugen", "lira"], ["bonsilf", "aiyra", "lucille"])
	r.act({"a": "end"}); ok(r.s[1].h[0][1] == V - 3 and r.s[1].h[0][3] == 0, "golpe envenena 1")
	r = novo(["lucille", "bonsilf", "lira"], ["bonsilf", "aiyra", "lucille"])
	r.s[1].h[0][1] = 3; r.s[1].h[0][3] = 3; var m: int = r.s[1].hand.size()
	r.act({"a": "end"}); ok(r.pending == 1 and r.active == 1, "veneno derruba no comeco do turno")
	r.act({"a": "choose", "i": 2}); ok(r.pending < 0 and r.s[1].hand.size() == m + 1 and r.s[1].gems == 3, "turno segue depois do veneno")
	r = novo(["bonsilf", "aiyra", "lira"], ["narakayi", "bonsilf", "mugen"])
	r.s[1].sh = 5; mao(r, ["golpe_traicoeiro"]); r.act({"a": "play", "i": 0}); ok(r.s[1].h[0][1] == V - 2 and r.s[1].sh == 5, "fura escudo")
	r = novo(["bonsilf", "aiyra", "lira"], ["narakayi", "lucille", "mugen"])
	r.s[1].h[0][1] = 3; r.act({"a": "end"}); ok(r.pending == 1 and r.active == 0, "espera escolha apos queda no golpe")
	r.act({"a": "choose", "i": 1}); ok(r.active == 1 and r.pending == -1, "turno continua depois da escolha")
	r = novo(["narakayi", "aiyra", "lira"], ["narakayi", "lucille", "mugen"])
	r.s[0].h[0][1] = 1; mao(r, ["ataque_machado"]); r.act({"a": "play", "i": 0}); ok(r.s[0].h[0][1] == 1, "dano proprio nao mata")
	r.s[1].h[1][1] = 0; r.s[1].h[2][1] = 1; r.s[1].h[0][1] = 1; mao(r, ["flecha_comum"]); r.act({"a": "play", "i": 0}); ok(r.winner == -1, "2 quedas nao vence: falta o 3o")
	r = novo(["narakayi", "aiyra", "lira"], ["narakayi", "lucille", "mugen"])
	r.s[1].h[1][1] = 0; r.s[1].h[2][1] = 0; r.s[1].h[0][1] = 1; mao(r, ["flecha_comum"]); r.act({"a": "play", "i": 0}); ok(r.winner == 0, "vence com as 3 quedas")
	# Gael: golpe +2 com a frente em 8 ou menos, conferido na hora do golpe; entrada da dano e escudo
	r = novo(["lucille", "gael", "lira"], ["narakayi", "bonsilf", "aiyra"])
	r.s[0].h[0][1] = 9; ok(r.golpe(0) == 2, "Gael: com 9 de vida nao vale"); r.s[0].h[0][1] = 8; ok(r.golpe(0) == 4, "Gael: com 8 de vida +2")
	r.s[1].hand = []; r.act({"a": "end"}); ok(r.s[1].h[0][1] == V - 4, "Gael: golpe sai com +2")
	r = novo(["gael", "lucille", "lira"], ["narakayi", "bonsilf", "aiyra"])
	r.s[0].h[0][1] = 5; ok(r.golpe(0) == 3, "Gael na frente nao se ajuda")
	mao(r, ["avanco"]); r.s[0].h[0][1] = 9; r.act({"a": "play", "i": 0}); ok(r.s[1].h[0][1] == V - 3 and r.s[0].h[0][1] == 8, "Avanco da Guarda")
	r.s[0].gems = 3; mao(r, ["ultima_linha"]); var cg: int = r.s[0].h[1][2]; r.act({"a": "play", "i": 0}); ok(r.s[1].h[0][1] == V - 8 and r.s[0].h[1][2] == cg + 1 and r.s[0].h[0][2] == 0, "Ultima Linha")
	r.s[0].gems = 3; mao(r, ["alabarda"]); r.act({"a": "play", "i": 0}); ok(r.s[1].h[0][1] == V - 11 and r.s[0].sh == 2, "Golpe de Alabarda")
	# Novak: compra 1 na primeira perda de vida por carta; entrada fura escudo, custa 2 e nunca derruba
	r = novo(["lucille", "novak", "lira"], ["narakayi", "bonsilf", "aiyra"])
	mao(r, ["ataque_machado", "estudo"]); r.act({"a": "play", "i": 0}); ok(r.s[0].hand.size() == 2, "Novak compra 1, tambem com carta de outro")
	r.act({"a": "play", "i": 0}); ok(r.s[0].hand.size() == 1, "Novak: so uma vez por turno")
	r.act({"a": "end"}); r.act({"a": "end"}); ok(not r.s[0].novak, "Novak volta no turno seguinte")
	r = novo(["lucille", "novak", "lira"], ["narakayi", "bonsilf", "aiyra"])
	r.s[0].h[0][1] = 1; mao(r, ["estudo"]); r.act({"a": "play", "i": 0}); ok(r.s[0].hand.is_empty() and not r.s[0].novak, "sem perder vida, Novak nao compra")
	r = novo(["lucille", "novak", "lira"], ["narakayi", "bonsilf", "aiyra"])
	r.s[1].sh = 9; mao(r, []); r.s[0].h[1][2] = 2; r.act({"a": "swap", "i": 1}); ok(r.s[1].h[0][1] == V - 3 and r.s[1].sh == 9 and r.s[0].h[1][1] == V - 1 and r.s[0].hand.is_empty(), "Novak entra")
	r = novo(["lucille", "novak", "lira"], ["narakayi", "bonsilf", "aiyra"])
	r.s[0].h[1][1] = 1; r.act({"a": "swap", "i": 1}); ok(r.s[0].h[1][1] == 1, "entrada nunca derruba Novak")
	r = novo(["lucille", "aiyra", "lira"], ["narakayi", "bonsilf", "aiyra"])
	r.s[1].h[2][1] = 9; mao(r, ["corvo_mensageiro"]); r.act({"a": "play", "i": 0}); ok(r.s[1].h[2][1] == 8 and r.s[1].h[0][1] == V and r.s[0].hand.size() == 1, "Corvo Mensageiro")
	r.s[1].h[1][1] = 0; r.s[1].h[2][1] = 0; r.s[0].gems = 3; mao(r, ["corvo_mensageiro"]); r.act({"a": "play", "i": 0}); ok(r.s[1].h[0][1] == V and r.s[0].hand.size() == 1, "Corvo sem ninguem atras: so compra")
	r.s[0].gems = 3; r.s[1].sh = 5; mao(r, ["pulso"]); r.act({"a": "play", "i": 0}); ok(r.s[1].h[0][1] == V - 4 and r.s[1].sh == 5 and r.s[0].h[0][1] == V - 1, "Pulso Corrompido")
	# Admora: +1 so no primeiro dano de carta do turno, nunca no golpe
	r = novo(["lucille", "admora", "lira"], ["narakayi", "bonsilf", "aiyra"])
	r.s[0].gems = 9; mao(r, ["bencao", "lamina", "flecha_comum"]); r.act({"a": "play", "i": 0}); ok(not r.s[0].admora, "carta sem dano nao gasta o apoio")
	r.act({"a": "play", "i": 0}); ok(r.s[1].h[0][1] == V - 3, "Lamina Agil: 2 e 1"); r.act({"a": "play", "i": 0}); ok(r.s[1].h[0][1] == V - 5, "segunda carta sem bonus")
	ok(r.golpe(0) == 2, "golpe sem bonus de Admora")
	r = novo(["lucille", "admora", "lira"], ["narakayi", "bonsilf", "aiyra"])
	r.s[1].h[2][1] = 9; mao(r, ["corvo_mensageiro"]); r.act({"a": "play", "i": 0}); ok(r.s[1].h[2][1] == 7, "Admora vale no Corvo Mensageiro")
	r = novo(["admora", "aiyra", "lira"], ["narakayi", "bonsilf", "lucille"])
	r.s[1].sh = 9; mao(r, ["cutelo"]); r.act({"a": "play", "i": 0}); ok(r.s[1].h[0][1] == V - 3 and r.s[1].sh == 9, "Cutelo fura; Admora na frente nao se ajuda")
	r.s[1].sh = 0; r.s[0].gems = 3; mao(r, ["abordagem"]); r.act({"a": "play", "i": 0}); ok(r.s[1].h[0][1] == V - 9 and r.s[1].hand.is_empty(), "Abordagem")
	r = novo(["narakayi", "aiyra", "lira"], ["narakayi", "lucille", "mugen"])
	r.turn = 7; ok(r.furia() == 0, "sem furia ate a rodada 4"); r.turn = 8; ok(r.furia() == 1, "furia comeca na rodada 5"); r.turn = 9; ok(r.furia() == 1, "furia igual para os dois"); r.turn = 12; ok(r.furia() == 3, "furia cresce")
	for id in Data.HEROIS:
		var a: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/herois/herois.json")).get(id, {})
		for k in ["sprite", "fundo"]: ok(a.has(k) and ResourceLoader.exists("res://assets/herois/" + str(a[k])), "arte %s de %s" % [k, id])
		for c in Data.HEROIS[id].cartas: ok(Data.CARTAS.has(c), "carta " + c)
	for c in Data.CARTAS: ok(ResourceLoader.exists("res://assets/pixel/cards/%s.png" % c), "arte " + c)
	# o valor mostrado na faixa de entrada precisa ser igual ao que a regra faz
	for id in Data.HEROIS:
		for c in 4:
			var o: Array = ["lucille", "magnus"].filter(func(x): return x != id)
			if o.size() < 2: o.append("bonsilf")
			r = novo([o[0], id, o[1]], ["narakayi", "bonsilf", "mugen"])
			for h in r.s[0].h: h[1] = 6
			r.s[1].hand = [[901, "bencao"], [902, "bencao"], [903, "bencao"]]; mao(r, [])
			r.s[0].h[1][2] = c
			r.take(); r.act({"a": "swap", "i": 1})
			var k := {"dano": 0, "cura": 0, "escudo": 0, "compra": 0, "rouba": 0, "descarta": 0, "veneno": 0}
			for e in r.take():
				match e.t:
					"dmg": if e.s == 1: k.dano += e.n
					"heal": k.cura = maxi(k.cura, e.n)
					"shield": k.escudo += e.n
					"draw": k.compra += 1
					"steal": k.rouba += 1
					"discard": if e.s == 1: k.descarta += 1
					"poison": k.veneno += e.get("n", 0)
			var tipo: String = {"tras": "dano", "dreno": "dano", "fura": "dano"}.get(Data.HEROIS[id].en[0], Data.HEROIS[id].en[0])
			if id == "bonsilf" and c >= 3: tipo = "rouba"   # com 3 cargas rouba em vez de descartar
			ok(k[tipo] == Data.entrada_v(id, c), "faixa de %s com %d cargas: mostra %d, faz %d" % [id, c, Data.entrada_v(id, c), k[tipo]])
			if id == "gael": ok(k.escudo == int(Data.entrada_ic(id, c)[1][1]), "escudo de Gael com %d cargas" % c)
	print("testes de regra: ", "OK" if falhas == 0 else "%d falhas" % falhas)
## Duelo entre pessoas: dois jogos ligados por um canal em memoria.
func liga() -> Array:
	var ca := Canal.new(); var cb := Canal.new()
	ca.par = cb; cb.par = ca
	var a := Pvp.new(ca); var b := Pvp.new(cb)
	while not a.ligado or not b.ligado:      # no jogo real o "oi" so chega com os dois abertos
		a.sorteio = randi_range(1, 1 << 30); b.sorteio = randi_range(1, 1 << 30)
		a._manda({"t": "oi", "v": Pvp.assinatura(), "n": a.sorteio}); b._manda({"t": "oi", "v": Pvp.assinatura(), "n": b.sorteio})
	return [a, b]
func amigos() -> void:
	var antes := falhas
	for k in 12:
		var p := liga()
		ok(p[0].anfitriao != p[1].anfitriao, "um anfitriao so")
		for revanche in 2:
			var ta: Array = Data.ORDEM.duplicate(); ta.shuffle(); var tb: Array = Data.ORDEM.duplicate(); tb.shuffle()
			p[k % 2].escolher((ta if k % 2 == 0 else tb).slice(0, 3)); ok(p[0].times.is_empty() or revanche == 1, "espera os dois times")
			p[1 - k % 2].escolher((tb if k % 2 == 0 else ta).slice(0, 3))
			var r := [Rules.new(), Rules.new()]
			for q in 2: p[q].montar(r[q]); r[q].start()
			ok(r[0].s[0].h[0][0] == ta[0] and r[1].s[0].h[0][0] == tb[0], "cada um se ve do seu lado")
			ok(r[0].active == 1 - r[1].active, "so um comeca")
			ok(r[0].s[1].hand == r[1].s[0].hand, "mesma mao vista dos dois lados")
			var g := 0
			while r[0].winner < 0 and g < 600:
				g += 1
				var vez := 0 if (r[0].pending if r[0].pending >= 0 else r[0].active) == 0 else 1
				var ac: Array = r[vez].actions()
				var x: Dictionary = ac.pick_random()
				ok(r[vez].vale(0, x) and not r[1 - vez].vale(0, x), "vez de um so")
				r[vez].act(x); p[vez].enviar(x, r[vez])
				if not p[1 - vez].aplicar(r[1 - vez]): ok(false, "mesas diferentes"); break
				var ea: Array = r[0].take(); var eb: Array = r[1].take()
				ok(ea.size() == eb.size() and (ea.is_empty() or not ea[0].has("s") or ea[0].s == 1 - eb[0].s), "mesmos eventos, lados trocados")
			ok(r[0].winner >= 0 and r[0].winner == 1 - r[1].winner, "um vence e o outro perde")
		for q in p: q.free()
	# jogada proibida, time invalido, versao diferente, lixo e saida
	var p := liga()
	for t in [["aiyra", "aiyra", "lira"], ["aiyra", "lira"], ["aiyra", "lira", "x"], "aiyra", [1, 2, 3]]: p[0]._manda({"t": "time", "time": t})
	for t in ["", "{", "[]", "7", "{\"t\":5}", "{\"t\":\"j\",\"a\":\"end\"}", "{\"t\":\"luta\",\"s\":1}"]: p[0].canal.enviar(t)
	ok(p[1].dele.is_empty() and p[1].fila.is_empty() and p[1].times.is_empty() and p[1].caido == "", "ignora mensagem invalida")
	p[0].escolher(["aiyra", "lira", "gael"]); p[1].escolher(["nara", "lira", "gael"])
	var r := [Rules.new(), Rules.new()]
	for q in 2: p[q].montar(r[q]); r[q].start()
	var parado := 0 if r[0].active == 1 else 1
	p[parado]._manda({"t": "j", "a": "end", "i": 0, "h": ""})      # joga fora da vez
	ok(not p[1 - parado].aplicar(r[1 - parado]) and p[1 - parado].caido != "", "recusa jogada fora da vez")
	for q in p: q.free()
	p = liga(); p[0].canal.fechar(); ok(p[1].caido == "O rival saiu do duelo", "avisa que o rival saiu")
	for q in p: q.free()
	var c := Canal.new(); var v := Pvp.new(c)
	v.sorteio = 5; c.recebeu.emit(JSON.stringify({"t": "oi", "v": "outra", "n": 9})); ok(not v.ligado and v.caido != "", "versoes diferentes nao jogam")
	v.free()
	print("duelo com amigo: ", "OK" if falhas == antes else "%d falhas" % (falhas - antes))
func partida(a: Array, b: Array, na: int, nb: int, first: int) -> Array:
	var r := Rules.new(); r.log_on = false; r.setup(a, b, first); r.start()
	var g := 0; var trocas := 0
	while r.winner < 0 and g < 600:
		g += 1
		var p := r.pending if r.pending >= 0 else r.active
		var x := AI.choose(r, na if p == 0 else nb)
		if x.a == "swap": trocas += 1
		r.act(x)
		for q in r.s:
			if q.gems < 0 or q.hand.size() > Data.MAO_MAX: ok(false, "estado invalido")
		if r.s[0].deck.size() + r.s[0].hand.size() + r.s[0].disc.size() + r.s[1].deck.size() + r.s[1].hand.size() + r.s[1].disc.size() != 40: ok(false, "cartas sumiram"); break
	return [r.winner, r.turn, trocas]
func sim() -> void:
	var args := OS.get_cmdline_user_args()
	var N := int(args[0]) if args.size() > 0 else 200
	if args.size() > 1: Data.VIDA = int(args[1])
	if args.size() > 2: Data.FURIA_TURNO = int(args[2])   # turno = (rodada - 1) * 2
	var w := {}; var prim := 0; var tt := []; var tr := 0; var trava := 0
	for h in Data.HEROIS: w[h] = [0, 0]
	var t0 := Time.get_ticks_msec()
	for k in N:
		var a: Array = Data.ORDEM.duplicate(); a.shuffle(); var b: Array = Data.ORDEM.duplicate(); b.shuffle()
		a = a.slice(0, 3); b = b.slice(0, 3)
		var f := k % 2; var x := partida(a, b, 1, 1, f)
		if x[0] < 0: trava += 1
		if x[0] == f: prim += 1
		tt.append(x[1] / 2.0); tr += x[2]
		for h in a: w[h][1] += 1; w[h][0] += 1 if x[0] == 0 else 0
		for h in b: w[h][1] += 1; w[h][0] += 1 if x[0] == 1 else 0
	tt.sort()
	print("partidas %d travadas %d | quem comeca vence %d%% | rodadas mediana %.1f (%.1f a %.1f) | trocas/partida %.1f | %d ms/partida" % [N, trava, 100 * prim / N, tt[N / 2], tt[N / 10], tt[N * 9 / 10], float(tr) / N, (Time.get_ticks_msec() - t0) / N])
	for h in w: print("  %s %d%%" % [h, 100 * w[h][0] / maxi(1, w[h][1])])
	for niv in [[0, 1], [1, 2]]:
		var v := 0
		for k in N / 2:
			var a: Array = Data.ORDEM.duplicate(); a.shuffle(); var b: Array = a.slice(3, 6)
			if partida(a.slice(0, 3), b, niv[1], niv[0], k % 2)[0] == 0: v += 1
		print("nivel %d vence nivel %d: %d%%" % [niv[1], niv[0], 200 * v / N])
