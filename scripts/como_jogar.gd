class_name ComoJogar
extends Control
## Consulta do tutorial: os mesmos assuntos das aulas do jogo, para reler quando quiser.

var lista_v: Control
var detalhe_v: Control
var l_vistos: Label
var l_tit: Label
var l_txt: Label
var caixa_ic: HBoxContainer
var l_cont: Label
var l_aviso: Label
var bt_ant: Control
var bt_prox: Control
var pagina := 0

static func abrir(pai: Node) -> void:
	var c := ComoJogar.new()
	pai.add_child(c)
	c.preparar()

func preparar() -> void:
	position = Vector2.ZERO
	size = Vector2(1080, 1920)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 70
	var veu := ColorRect.new()
	veu.color = Color(0, 0, 0, 0.74)
	veu.size = size
	veu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(veu)
	var p := UI.painel(Rect2(60, 250, 960, 1420), Color(0.05, 0.06, 0.12, 0.98))
	add_child(p)
	lista_v = Control.new()
	lista_v.position = Vector2.ZERO; lista_v.size = Vector2(960, 1420)
	lista_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(lista_v)
	detalhe_v = Control.new()
	detalhe_v.position = Vector2.ZERO; detalhe_v.size = Vector2(960, 1420)
	detalhe_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	detalhe_v.visible = false
	p.add_child(detalhe_v)
	_monta_lista()
	_monta_detalhe()

func _monta_lista() -> void:
	for c in lista_v.get_children(): c.queue_free()
	lista_v.add_child(UI.caixa(UI.label("COMO JOGAR", 64, Color("ffe2b0"), UI.titulo()), Rect2(0, 36, 960, 90)))
	l_vistos = UI.label("", 30, Color("c9cede"))
	lista_v.add_child(UI.caixa(l_vistos, Rect2(40, 124, 880, 50)))
	_atualiza_vistos()
	for k in Guia.LICOES.size():
		var l: Dictionary = Guia.LICOES[k]
		var visto := Guia.vistos.has(l.id)
		var cor := Color("3fe08a") if visto else Color("6fc8ff")
		var x := 40 + (k % 2) * 470
		var y := 200 + (k / 2) * 118
		lista_v.add_child(UI.botao(l.titulo, Rect2(x, y, 440, 102), cor, func(): _abre(k), 30))
		var etiqueta := UI.label("VISTO" if visto else "NOVO", 20, cor)
		etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		etiqueta.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lista_v.add_child(UI.caixa(etiqueta, Rect2(x + 236, y + 20, 180, 30)))
	lista_v.add_child(UI.botao("REFAZER O TUTORIAL", Rect2(40, 1160, 880, 84), Color("ff8a3c"), _refazer, 34))
	lista_v.add_child(UI.botao("FECHAR", Rect2(230, 1266, 500, 84), Color("b9a06a"), queue_free, 36))
	l_aviso = UI.label("", 26, Color("fff0c0"))
	lista_v.add_child(UI.caixa(l_aviso, Rect2(40, 1358, 880, 44)))

func _monta_detalhe() -> void:
	var voltar := UI.botao("VOLTAR", Rect2(40, 36, 200, 72), Color("b9a06a"), _volta, 30)
	detalhe_v.add_child(voltar)
	l_cont = UI.label("", 28, Color("c9cede"))
	l_cont.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	detalhe_v.add_child(UI.caixa(l_cont, Rect2(460, 52, 460, 40)))
	l_tit = UI.label("", 60, Color("ffe2b0"), UI.titulo(), 10)
	l_tit.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	detalhe_v.add_child(UI.caixa(l_tit, Rect2(40, 150, 880, 90)))
	caixa_ic = UI.linha([], Rect2(40, 256, 880, 64), 44)
	caixa_ic.alignment = BoxContainer.ALIGNMENT_BEGIN
	detalhe_v.add_child(caixa_ic)
	l_txt = UI.label("", 40, Color.WHITE, null, 8)
	l_txt.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	l_txt.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	l_txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detalhe_v.add_child(UI.caixa(l_txt, Rect2(60, 360, 840, 620)))
	bt_ant = UI.botao("ANTERIOR", Rect2(40, 1200, 400, 90), Color("6fc8ff"), func(): _passo(-1), 34)
	detalhe_v.add_child(bt_ant)
	bt_prox = UI.botao("PRÓXIMO", Rect2(520, 1200, 400, 90), Color("6fc8ff"), func(): _passo(1), 34)
	detalhe_v.add_child(bt_prox)

func _atualiza_vistos() -> void:
	l_vistos.text = "Já vistos no jogo: %d de %d. Toque em um assunto para reler." % [Guia.vistos.size(), Guia.LICOES.size()]

func _abre(k: int) -> void:
	lista_v.visible = false
	detalhe_v.visible = true
	pagina = k
	_mostra(0.0)

func _volta() -> void:
	detalhe_v.visible = false
	lista_v.visible = true
	_monta_lista()

func _passo(d: int) -> void:
	var n := clampi(pagina + d, 0, Guia.LICOES.size() - 1)
	if n == pagina: return
	pagina = n
	_mostra(float(d))

## Troca o assunto com um deslize leve, para a tela parecer viva.
func _mostra(d: float) -> void:
	var l: Dictionary = Guia.LICOES[pagina]
	l_tit.text = l.titulo
	l_txt.text = l.texto
	l_cont.text = "%d de %d" % [pagina + 1, Guia.LICOES.size()]
	var itens: Array = []
	for ic in l.icones: itens.append([ic, ""])
	UI.encher(caixa_ic, itens, 44)
	bt_ant.modulate.a = 0.35 if pagina == 0 else 1.0
	bt_prox.modulate.a = 0.35 if pagina == Guia.LICOES.size() - 1 else 1.0
	if d != 0.0:
		l_tit.position.x = 40 + 90 * d
		l_txt.position.x = 60 + 90 * d
		l_tit.create_tween().tween_property(l_tit, "position:x", 40.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		l_txt.create_tween().tween_property(l_txt, "position:x", 60.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	l_txt.modulate.a = 0.0
	l_txt.create_tween().tween_property(l_txt, "modulate:a", 1.0, 0.3)

func _refazer() -> void:
	Guia.zerar()
	_monta_lista()
	l_aviso.text = "Pronto. As aulas voltam na próxima partida."
