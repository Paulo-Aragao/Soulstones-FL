class_name AI
extends RefCounted
## Busca jogadas do proprio turno e escolhe a que deixa a melhor mesa.
## Nivel 0 erra de proposito, 1 joga bem, 2 tambem teme a resposta do inimigo.

static func score(r: Rules, p: int, nivel: int) -> float:
	if r.winner == p: return 1000.0
	if r.winner == 1 - p: return -1000.0
	var v := 0.0
	for side in 2:
		var q: Dictionary = r.s[side]
		var k := 0.0
		for i in 3:
			var h: Array = q.h[i]
			if h[1] > 0: k += 7.0 + h[1] + h[2] * 0.75 - h[3] * (h[3] + 1) * 0.4
		k += mini(q.hand.size(), 6) * 0.9 + mini(q.sh, 6) * 0.6
		v += k if side == p else -k
	if nivel >= 2:
		var f: Array = r.s[p].h[r.s[p].f]
		var ameaca: int = r.golpe(1 - p) + 4 - r.s[p].sh
		if f[1] > 0 and f[1] <= ameaca: v -= 5.0
	return v

static func choose(r: Rules, nivel: int) -> Dictionary:
	var acts := r.actions()
	if acts.size() == 1: return acts[0]
	var p := r.pending if r.pending >= 0 else r.active
	if nivel == 0 and randf() < 0.3:
		var b := acts.filter(func(x): return x.a != "end")
		return b.pick_random() if b.size() > 0 else acts[0]
	var best: Dictionary = acts[0]
	var bv := -1e9
	var orc := [180 if nivel < 2 else 320]
	for x in acts:
		var c := r.clone()
		for q in c.s: c._shuffle(q.deck)
		c.act(x)
		var v := _ir(c, p, nivel, orc, 3)
		if nivel == 0: v += randf_range(-3, 3)
		if v > bv: bv = v; best = x
	return best

static func _ir(c: Rules, p: int, nivel: int, orc: Array, prof: int) -> float:
	orc[0] -= 1
	if c.winner >= 0: return score(c, p, nivel)
	if c.pending >= 0:
		var a := c.actions()
		var pp := c.pending
		var m := -1e9
		var res := 0.0
		for x in a:
			var d := c.clone()
			d.act(x)
			var v := score(d, pp, 0)
			if v > m: m = v; res = _ir(d, p, nivel, orc, prof) if d.active == p else score(d, p, nivel)
		return res
	if c.active != p: return score(c, p, nivel)
	var fim := c.clone()
	fim.act({"a": "end"})
	var best := _ir(fim, p, nivel, orc, prof) if fim.pending >= 0 else score(fim, p, nivel)
	if prof <= 0 or orc[0] <= 0: return best
	var vistos := {}
	for x in c.actions():
		if x.a == "end": continue
		if x.a == "play":
			var id: String = c.s[p].hand[x.i][1]
			if vistos.has(id): continue
			vistos[id] = 1
		var d := c.clone()
		d.act(x)
		best = maxf(best, _ir(d, p, nivel, orc, prof - 1))
	return best
