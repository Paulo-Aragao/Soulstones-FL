class_name Rules
extends RefCounted
## Regras puras, sem nada visual. Cada acao gera uma lista de eventos em `ev`
## que a tela toca como animacao. A mesma classe serve para a IA simular.

var s: Array = []
var turn := 0
var active := 0
var pending := -1      # lado que precisa escolher quem entra
var winner := -1
var fila: Array = []   # passos do fim de turno que faltam
var ev: Array = []
var log_on := true
var rng := RandomNumberGenerator.new()
var uid := 0

func setup(t0: Array, t1: Array, first: int, seed_: int = -1) -> void:
	if seed_ >= 0: rng.seed = seed_
	else: rng.randomize()
	for t in [t0, t1]:
		var d := []
		for c in Data.baralho(t):
			uid += 1
			d.append([uid, c])
		var side := {"h": [], "f": 0, "deck": d, "hand": [], "disc": [], "gems": 0, "sh": 0,
			"swapped": false, "jura": false, "n": 0, "kept": 0, "novak": false, "admora": false}
		for h in t: side.h.append([h, Data.VIDA, 0, 0])
		_shuffle(side.deck)
		s.append(side)
	active = first
	draw(first, 4)
	draw(1 - first, 5)

func clone() -> Rules:
	var r := Rules.new()
	r.s = s.duplicate(true)
	r.turn = turn; r.active = active; r.pending = pending; r.winner = winner
	r.fila = fila.duplicate(); r.log_on = false; r.uid = uid
	r.rng.seed = 7
	return r

## Troca os lados. No duelo entre pessoas os dois jogos montam a mesma mesa, e um deles a ve do outro lado.
func espelhar() -> void:
	s.reverse()
	active = 1 - active
	if pending >= 0: pending = 1 - pending
	if winner >= 0: winner = 1 - winner
	for x in ev: if x.has("s"): x.s = 1 - x.s

## Marca curta do estado inteiro, igual nos dois jogos. `inverte`: esta mesa foi espelhada.
func resumo(inverte: bool) -> String:
	var l := func(p: int) -> int: return 1 - p if inverte and p >= 0 else p
	return str([s[l.call(0)], s[l.call(1)], turn, l.call(active), l.call(pending), l.call(winner), fila, rng.state]).md5_text().left(12)

## A acao e permitida para este lado agora?
func vale(p: int, x: Dictionary) -> bool:
	if (pending if pending >= 0 else active) != p: return false
	return actions().any(func(a): return a.a == x.a and (a.a == "end" or a.i == x.get("i", -1)))

func _shuffle(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = a[i]; a[i] = a[j]; a[j] = t

func e(d: Dictionary) -> void:
	if log_on: ev.append(d)

func take() -> Array:
	var x := ev
	ev = []
	return x

func atras(p: int, id: String) -> bool:
	var q: Dictionary = s[p]
	for i in 3:
		if i != q.f and q.h[i][0] == id and q.h[i][1] > 0: return true
	return false

func vivos(p: int, so_banco := false) -> Array:
	var a := []
	for i in 3:
		if s[p].h[i][1] > 0 and not (so_banco and i == s[p].f): a.append(i)
	return a

func golpe(p: int) -> int:
	return Data.HEROIS[s[p].h[s[p].f][0]].golpe + (1 if atras(p, "lucille") else 0) + (2 if _gael(p) else 0) + furia()

func _gael(p: int) -> bool:
	return s[p].h[s[p].f][1] <= Data.VIDA_GAEL and atras(p, "gael")

func furia() -> int:
	return maxi(0, (turn - Data.FURIA_TURNO) / 2 + 1) if turn >= Data.FURIA_TURNO else 0

# ---------- turno ----------
func start() -> void:
	var p := active
	var q: Dictionary = s[p]
	q.sh = 0; q.swapped = false; q.n = 0; q.novak = false; q.admora = false
	for x in s: x.jura = false
	q.gems = (Data.GEMAS if turn > 0 else Data.GEMAS - 1) + q.kept
	q.kept = 0
	e({"t": "turn", "s": p, "gems": q.gems})
	if turn == Data.FURIA_TURNO: e({"t": "furia"})
	fila = ["veneno", "comeca"]
	_run()

func actions() -> Array:
	var a := []
	if winner >= 0: return a
	if pending >= 0:
		for i in vivos(pending, true): a.append({"a": "choose", "i": i})
		return a
	var q: Dictionary = s[active]
	for i in q.hand.size():
		if Data.CARTAS[q.hand[i][1]].custo <= q.gems: a.append({"a": "play", "i": i})
	if can_swap():
		for i in vivos(active, true): a.append({"a": "swap", "i": i})
	a.append({"a": "end"})
	return a

func can_swap() -> bool:
	return pending < 0 and winner < 0 and s[active].gems >= 1 and not s[active].swapped and vivos(active, true).size() > 0

func act(x: Dictionary) -> void:
	match x.a:
		"play": play(x.i)
		"swap":
			s[active].gems -= 1
			s[active].swapped = true
			e({"t": "gems", "s": active, "n": s[active].gems})
			enter(active, x.i, true)
			if winner < 0 and atras(active, "nara"):
				var a := _fraco(1 - active)
				if a >= 0:
					e({"t": "passive", "s": active, "id": "nara"})
					hurt(1 - active, a, 1, "magia")
		"choose":
			var p := pending
			pending = -1
			enter(p, x.i, false)
			_run()
		"end":
			fila = ["golpe", "lira", "passa"]
			_run()

func _run() -> void:
	while fila.size() > 0 and pending < 0 and winner < 0:
		var p := active
		var q: Dictionary = s[p]
		match fila.pop_front():
			"golpe":
				if turn > 0:
					if _gael(p): e({"t": "passive", "s": p, "id": "gael"})
					e({"t": "strike", "s": p, "i": q.f, "n": golpe(p)})
					var o := 1 - p
					hurt(o, s[o].f, golpe(p), "golpe")
					if winner < 0 and pending < 0:
						if atras(p, "mugen"):
							e({"t": "passive", "s": p, "id": "mugen"})
							envenenar(o, s[o].f, 1)
						if atras(o, "aiyra"):
							e({"t": "passive", "s": o, "id": "aiyra"})
							hurt(p, q.f, 1, "espinho")
			"lira":
				var b := _ferido(p)
				if atras(p, "lira") and s[p].h[b][1] < Data.VIDA:
					e({"t": "passive", "s": p, "id": "lira"})
					heal(p, b, 1)
			"veneno":
				for i in vivos(p):
					var v: int = q.h[i][3]
					if v > 0:
						# perde vida igual ao veneno e depois todo o veneno some
						q.h[i][3] = 0
						hurt(p, i, v, "veneno")
						if q.h[i][1] > 0: e({"t": "poison", "s": p, "i": i, "v": 0})
			"comeca":
				for i in vivos(p, true): add_charge(p, i, 1)
				draw(p, 1)
			"passa":
				if atras(p, "bonsilf") and q.gems > 0:
					q.kept += 1
					e({"t": "passive", "s": p, "id": "bonsilf"})
				q.gems = 0
				turn += 1
				active = 1 - p
				start()

func _fraco(p: int) -> int:
	var b := -1
	for i in vivos(p, true):
		if b < 0 or s[p].h[i][1] < s[p].h[b][1]: b = i
	return b

func _ferido(p: int) -> int:
	var b := -1
	for k in vivos(p):
		if b < 0 or s[p].h[k][1] < s[p].h[b][1]: b = k
	return b

func envenenar(p: int, i: int, n: int) -> void:
	var h: Array = s[p].h[i]
	if h[1] <= 0 or n <= 0: return
	h[3] += n
	e({"t": "poison", "s": p, "i": i, "v": h[3], "n": n})

## Gema ganha fora do proprio turno (ou depois do golpe) fica para o proximo.
func ganha_gema(p: int) -> void:
	if active == p and fila.is_empty():
		s[p].gems += 1
		e({"t": "gems", "s": p, "n": s[p].gems})
	else: s[p].kept += 1

# ---------- efeitos ----------
func draw(p: int, n: int) -> void:
	var q: Dictionary = s[p]
	for k in n:
		if q.hand.size() >= Data.MAO_MAX:
			e({"t": "full", "s": p}); return
		if q.deck.is_empty():
			if q.disc.is_empty(): return
			q.deck = q.disc; q.disc = []
			_shuffle(q.deck)
			e({"t": "reshuffle", "s": p})
		var c: Array = q.deck.pop_back()
		q.hand.append(c)
		e({"t": "draw", "s": p, "u": c[0], "c": c[1], "deck": q.deck.size()})

func add_charge(p: int, i: int, n: int) -> void:
	var h: Array = s[p].h[i]
	if h[1] <= 0 or h[2] >= Data.CARGA_MAX: return
	h[2] = mini(Data.CARGA_MAX, h[2] + n)
	e({"t": "charge", "s": p, "i": i, "v": h[2]})

func heal(p: int, i: int, n: int) -> void:
	var h: Array = s[p].h[i]
	if h[1] <= 0 or n <= 0: return
	var v := mini(Data.VIDA, h[1] + n)
	var d: int = v - h[1]
	h[1] = v
	e({"t": "heal", "s": p, "i": i, "n": d, "hp": v})

func shield(p: int, n: int) -> void:
	if n <= 0: return
	s[p].sh += n
	e({"t": "shield", "s": p, "n": n, "v": s[p].sh})

func hurt(p: int, i: int, n: int, kind := "carta", fura := false) -> int:
	var q: Dictionary = s[p]
	var h: Array = q.h[i]
	if h[1] <= 0 or n <= 0 or winner >= 0: return 0
	var bl := 0
	var jurado := -1
	if i == q.f and kind != "si" and kind != "veneno":
		if not fura:
			bl = mini(q.sh, n)
			q.sh -= bl; n -= bl
		if n > 0 and not q.jura and atras(p, "estevao"):
			for k in 3:
				if k != q.f and q.h[k][0] == "estevao" and q.h[k][1] > 1: jurado = k
			if jurado >= 0:
				q.jura = true
				n -= 1
	if kind == "si": n = mini(n, h[1] - 1)
	h[1] = maxi(0, h[1] - n)
	e({"t": "dmg", "s": p, "i": i, "n": n, "bl": bl, "sh": q.sh, "hp": h[1], "k": kind})
	if jurado >= 0:
		e({"t": "passive", "s": p, "id": "estevao"})
		hurt(p, jurado, 1, "juramento")
	if h[1] <= 0:
		h[2] = 0; h[3] = 0
		e({"t": "ko", "s": p, "i": i})
		if vivos(p).size() == 0:
			winner = 1 - p
			e({"t": "win", "s": winner})
		elif i == q.f:
			q.sh = 0
			pending = p
			e({"t": "pending", "s": p})
		if winner < 0 and atras(1 - p, "narakayi"):
			e({"t": "passive", "s": 1 - p, "id": "narakayi"})
			ganha_gema(1 - p)
			draw(1 - p, 1)
	return n

func enter(p: int, i: int, troca: bool) -> void:
	var q: Dictionary = s[p]
	var o := 1 - p
	var from: int = q.f
	q.f = i
	var h: Array = q.h[i]
	var c: int = h[2]
	h[2] = 0
	e({"t": "enter", "s": p, "from": from, "to": i, "c": c, "troca": troca})
	match h[0]:
		"lucille": hurt(o, s[o].f, c, "magia")
		"aiyra": heal(p, i, 2 + 2 * c)
		"nara":
			var a := _fraco(o)
			hurt(o, a if a >= 0 else s[o].f, c, "magia")
		"magnus":
			draw(p, mini(c, 2))
			ganha_gema(p)
		"estevao": shield(p, 2 * c)
		"lira":
			heal(p, i, mini(c, 2))
			if from != i: heal(p, from, mini(c, 2))
		"narakayi":
			var alvo: int = s[o].f
			hurt(o, alvo, 1 + c, "magia")
			if winner < 0 and s[o].h[alvo][1] <= 0: draw(p, 2)
		"mugen": envenenar(o, s[o].f, mini(c, 2))
		"bonsilf":
			# sem carga: descarta 1 carta do inimigo. Com 3 cargas: rouba 1 em vez disso
			if c >= 3:
				if not s[o].hand.is_empty() and q.hand.size() < Data.MAO_MAX:
					var r: Array = s[o].hand.pop_at(rng.randi_range(0, s[o].hand.size() - 1))
					q.hand.append(r)
					e({"t": "steal", "s": p, "u": r[0], "c": r[1]})
			elif not s[o].hand.is_empty():
				var d: Array = s[o].hand.pop_at(rng.randi_range(0, s[o].hand.size() - 1))
				s[o].disc.append(d)
				e({"t": "discard", "s": o, "u": d[0], "c": d[1]})
		"gael":
			hurt(o, s[o].f, c, "magia")
			if winner < 0: shield(p, mini(c, 1))
		"novak":
			hurt(o, s[o].f, 1 + c, "magia", true)
			hurt(p, i, 1, "si")
		"admora": hurt(o, s[o].f, c, "magia", true)
	e({"t": "entered", "s": p})

## Apoio de Admora: +1 so no primeiro dano de carta do turno.
func _admora(p: int) -> int:
	if s[p].admora: return 0
	s[p].admora = true
	if not atras(p, "admora"): return 0
	e({"t": "passive", "s": p, "id": "admora"})
	return 1

func play(idx: int) -> void:
	var p := active
	var o := 1 - p
	var q: Dictionary = s[p]
	var c: Array = q.hand.pop_at(idx)
	var d: Dictionary = Data.CARTAS[c[1]]
	var f: Dictionary = d.ef
	q.gems -= d.custo
	e({"t": "play", "s": p, "u": c[0], "c": c[1], "gems": q.gems})
	if f.has("gema"):
		q.gems += f.gema
		e({"t": "gems", "s": p, "n": q.gems})
	if f.has("si") and hurt(p, q.f, f.si, "si") > 0 and not q.novak and atras(p, "novak"):
		q.novak = true
		e({"t": "passive", "s": p, "id": "novak"})
		draw(p, 1)
	if f.has("dano"):
		var alvo: int = s[o].f
		var banco := vivos(o, true)
		for k in f.get("vezes", 1): hurt(o, alvo, f.dano + _admora(p), "carta", f.has("fura"))
		if f.has("todos"):
			for k in banco: hurt(o, k, f.todos, "carta")
	if f.has("tras"):
		var a := _fraco(o)
		if a >= 0: hurt(o, a, f.tras + _admora(p), "carta")
	if winner < 0:
		if f.has("cura"): heal(p, q.f, f.cura)
		if f.has("escudo"): shield(p, f.escudo)
		if f.has("carga"):
			for k in vivos(p, true): add_charge(p, k, f.carga)
		if f.has("descarta"):
			for k in f.descarta:
				if s[o].hand.size() > 0:
					var x: Array = s[o].hand.pop_at(rng.randi_range(0, s[o].hand.size() - 1))
					s[o].disc.append(x)
					e({"t": "discard", "s": o, "u": x[0], "c": x[1]})
	q.disc.append(c)
	if winner < 0 and f.has("compra"): draw(p, f.compra)
	q.n += 1
	if winner < 0 and q.n == 3 and atras(p, "magnus"):
		e({"t": "passive", "s": p, "id": "magnus"})
		draw(p, 1)
	e({"t": "played", "s": p})
