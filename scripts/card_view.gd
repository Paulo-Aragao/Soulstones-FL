class_name CardView
extends Node2D
## Carta da mao. Segue o alvo com mola e inclina conforme a velocidade.
const TAM := Vector2(280, 392)
var id := ""
var uid := 0
var alvo := Vector2.ZERO
var alvo_rot := 0.0
var alvo_esc := 1.0
var vel := Vector2.ZERO
var solta := false     # true: animacao externa controla a carta
var pagavel := true
var verso := false
var frente_n := Node2D.new()
var brilho: Sprite2D
var l_custo: Label
var ic: Control
var txt: Label

func _init(cid := "flecha_comum", u := 0, v := false) -> void:
	id = cid; uid = u; verso = v

func _ready() -> void:
	brilho = UI.sprite(UI.glow(), 560, Vector2.ZERO, Color(0.4, 1.0, 0.8, 0.0))
	brilho.scale.y *= 1.3
	brilho.material = UI.aditivo()
	add_child(brilho)
	if verso:
		add_child(UI.sprite(UI.tex("cardback"), TAM.x))
		return
	var d: Dictionary = Data.CARTAS[id]
	var cor := Data.cor(id)
	add_child(frente_n)
	var a := Sprite2D.new()
	a.texture = load("res://assets/cards/%s.png" % id)
	a.region_enabled = true
	a.region_rect = Rect2(17, 0, 366, 300)
	a.scale = Vector2.ONE * 246.0 / 366.0
	a.position = Vector2(0, -61)
	frente_n.add_child(a)
	frente_n.add_child(UI.sprite(UI.tex("card_base"), TAM.x, Vector2.ZERO, cor.lerp(Color(0.45, 0.46, 0.56), 0.45)))
	var nome := UI.label(d.nome, 25 if d.nome.length() < 17 else 21, Color("fff3d6"), UI.titulo(), 9)
	frente_n.add_child(UI.caixa(nome, Rect2(-134, 32, 268, 40)))
	var it := Data.icones(id)
	ic = Control.new()
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI.caixa(ic, Rect2(-122, 72, 244, 108))
	frente_n.add_child(ic)
	if it.size() <= 2: ic.add_child(UI.linha(it, Rect2(0, 0, 244, 108), 52 if it.size() == 1 else 38))
	else:
		ic.add_child(UI.linha(it.slice(0, 2), Rect2(0, 0, 244, 54), 32))
		ic.add_child(UI.linha(it.slice(2), Rect2(0, 54, 244, 54), 32))
	var tx := Data.texto(id)
	txt = UI.label(tx, 19 if tx.length() < 46 else 17, Color.WHITE, null, 7)
	txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	txt.add_theme_constant_override("line_spacing", -4)
	frente_n.add_child(UI.caixa(txt, Rect2(-118, 122, 236, 62)))
	explicar(false)
	frente_n.add_child(UI.sprite(UI.tex("gem"), 72, Vector2(-108, -164), Color(0.25, 0.75, 1.2)))
	frente_n.add_child(UI.sprite(UI.tex("gem_frame"), 84, Vector2(-108, -164), Color(1.3, 1.15, 0.8)))
	l_custo = UI.label(str(d.custo), 44, Color.WHITE, null, 12)
	frente_n.add_child(UI.caixa(l_custo, Rect2(-148, -195, 80, 60)))
	var tp := "t_action"
	if d.ef.has("dano"): tp = "t_attack"
	elif d.ef.has("cura") or d.ef.has("escudo"): tp = "t_support"
	frente_n.add_child(UI.sprite(UI.tex(tp), 66, Vector2(110, -164)))

func _process(dt: float) -> void:
	if solta: return
	var antes := position
	position = position.lerp(alvo, 1.0 - exp(-16.0 * dt))
	vel = vel.lerp((position - antes) / maxf(dt, 0.001), 0.25)
	var inc := clampf(vel.x * 0.00022, -0.35, 0.35)
	rotation = lerp_angle(rotation, alvo_rot + inc, 1.0 - exp(-14.0 * dt))
	skew = lerpf(skew, -inc * 0.35, 1.0 - exp(-12.0 * dt))
	scale = scale.lerp(Vector2.ONE * alvo_esc, 1.0 - exp(-18.0 * dt))

func explicar(on: bool) -> void:
	if not ic or txt.visible == on and ic.scale.x == (0.62 if on else 1.0): return
	txt.visible = on
	ic.scale = Vector2.ONE * (0.62 if on else 1.0)
	ic.position.y = 45.0 if on else 72.0

func set_pagavel(p: bool) -> void:
	pagavel = p
	frente_n.modulate = Color.WHITE if p else Color(0.66, 0.66, 0.74)
	if l_custo: l_custo.add_theme_color_override("font_color", Color.WHITE if p else Color("ff8080"))
	brilho.modulate.a = 0.30 if p else 0.0

func contem(p: Vector2) -> bool:
	return Rect2(-TAM / 2, TAM).has_point(to_local(p))
