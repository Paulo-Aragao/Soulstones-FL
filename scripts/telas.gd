class_name Telas
extends RefCounted
## Trechos de tela usados no menu e na pausa.
static func opcoes(pai: Control, y: float) -> void:
	var itens := [["Som", "vol"], ["Música", "vol_mus"], ["Tremor", "tremor"], ["Animações rápidas", "rapido"]]
	for k in itens.size():
		var it: Array = itens[k]
		var yy := y + k * 126
		var l := UI.label(it[0], 38)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		pai.add_child(UI.caixa(l, Rect2(60, yy, 400, 96)))
		var b := []
		var txt := func() -> String:
			var x = Sfx.get(it[1])
			return ("SIM" if x else "NÃO") if x is bool else "%d%%" % roundi(x * 100)
		b.append(UI.botao(txt.call(), Rect2(480, yy, 260, 96), Color("7fa8ff"), func():
			var x = Sfx.get(it[1])
			Sfx.set(it[1], not x if x is bool else (0.0 if x >= 0.99 else minf(1.0, snappedf(x + 0.25, 0.25))))
			Sfx.salvar()
			(b[0].get_node("txt") as Label).text = txt.call(), 36))
		pai.add_child(b[0])

static func simbolos(pai: Control, pos: Vector2, larg: float) -> void:
	for k in Data.SIMBOLOS.size():
		var s: Array = Data.SIMBOLOS[k]
		var y := pos.y + int(k / 2.0) * 113
		var x := pos.x + (k % 2) * larg / 2
		pai.add_child(UI.linha([[s[0], ""]], Rect2(x, y, 90, 110), 56))
		var l := UI.label(s[1], 31)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		pai.add_child(UI.caixa(l, Rect2(x + 96, y, larg / 2 - 104, 110)))

const AJUDA := [
	["Seu time", "Você tem 3 heróis. O da frente luta. Os 2 de trás ajudam e ganham 1 carga por turno, até 3.\n\nDerrube 2 dos 3 heróis inimigos para vencer."],
	["Seu turno", "Você compra 1 carta e recebe 3 gemas. Arraste cartas para cima para usar.\n\nA barra de vida do inimigo pisca e mostra quanto ele vai perder, antes de você soltar a carta."],
	["Bandeira e raio", "", "faixas"],
	["A troca", "Uma vez por turno, pague 1 gema e arraste um herói de trás para a frente.\n\nEle gasta todas as cargas na Entrada. A faixa amarela embaixo dele mostra quanto ela vale agora."],
	["Atacar", "O botão ATACAR termina o turno: seu herói da frente bate sozinho.\n\nQuem começa a partida tem 2 gemas e não bate no primeiro turno. A partir da rodada 5, o golpe da frente cresce 1 por rodada."],
]
