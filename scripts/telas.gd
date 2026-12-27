class_name Telas
extends RefCounted
## Trechos de tela usados no menu e na pausa.
const FORMATOS := ["AUTO", "PAISAGEM", "RETRATO"]      # segue Sfx.tela

static func opcoes(pai: Control, y: float) -> void:
	var itens := [["Som", "vol"], ["Música", "vol_mus"], ["Tremor", "tremor"], ["Animações rápidas", "rapido"], ["Tela do duelo", "tela"]]
	for k in itens.size():
		var it: Array = itens[k]
		var yy := y + k * 126
		var l := UI.label(it[0], 38)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		pai.add_child(UI.caixa(l, Rect2(60, yy, 400, 96)))
		var b := []
		var txt := func() -> String:
			var x = Sfx.get(it[1])
			if it[1] == "tela": return FORMATOS[x]
			return ("SIM" if x else "NÃO") if x is bool else "%d%%" % roundi(x * 100)
		b.append(UI.botao(txt.call(), Rect2(480, yy, 260, 96), Color("7fa8ff"), func():
			var x = Sfx.get(it[1])
			if it[1] == "tela": Sfx.tela = (x + 1) % FORMATOS.size()
			else: Sfx.set(it[1], not x if x is bool else (0.0 if x >= 0.99 else minf(1.0, snappedf(x + 0.25, 0.25))))
			Sfx.salvar()
			(b[0].get_node("txt") as Label).text = txt.call(), 36))
		pai.add_child(b[0])

static func simbolos(pai: Control, pos: Vector2, larg: float, col := 2) -> void:
	for k in Data.SIMBOLOS.size():
		var s: Array = Data.SIMBOLOS[k]
		var y := pos.y + int(k / float(col)) * 113
		var x := pos.x + (k % col) * larg / col
		pai.add_child(UI.linha([[s[0], ""]], Rect2(x, y, 90, 110), 56))
		var l := UI.label(s[1], 31 if s[1].length() < 45 else 23)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		pai.add_child(UI.caixa(l, Rect2(x + 96, y, larg / col - 104, 110)))
