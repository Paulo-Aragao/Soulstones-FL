class_name HeroView
extends Node2D
## Carta de heroi em campo. Tamanho base 400x560, centro na origem.
const TAM := Vector2(400, 560)
var id := ""
var lado := 0
var idx := 0
var hp := 16
var carga := 0
var frente := false
var morto := false
var alvo_pos := Vector2.ZERO
var alvo_esc := 1.0
var corpo := Node2D.new()
var placa := Node2D.new()     # nome, vida e icones: acompanham a inclinacao da arte
var arte: Sprite2D
var mat: ShaderMaterial
var l_nome: Label
var l_hp: Label
var l_atk: Label
var l_ent: HBoxContainer
var pips_bg: Control
var ven: Control
var l_ven: Label
var ent_c := -1
const APAGADO := Color(0.42, 0.42, 0.52, 0.9)
var tag_bg: Control
var atk_ic: Sprite2D
var pips: Array[Sprite2D] = []
var barra: ColorRect
var fantasma: ColorRect
var previa: ColorRect
var aura: Sprite2D
var esc_n := Node2D.new()     # icone de escudo com o numero, acima do coracao
var numeros: Array = []       # vida e golpe, que tambem aparecem nos menus
const ESC_POS := Vector2(-150, 88)
var t_esc: Tween
var l_esc: Label
var fase := randf() * TAU
var cor := Color.WHITE
var t_prev: Tween
var pose := PoseHeroi.new()   # teste: ataque, dor e vitoria

## Efeito 3D. angulo: inclinacao maxima em graus. z: profundidade de cada camada, em pontos (negativo = para dentro).
const ESTILOS := {
	"reto": {},
	"suave": {"angulo": 8.0, "z_fundo": -45.0, "z_heroi": -10.0, "z_placa": 14.0, "sombra": 0.35, "reflexo": 0.5, "grosso": 8.0, "salta": 0.0},
	"vitrine": {"angulo": 13.0, "amplia": 1.06, "z_fundo": -95.0, "z_heroi": -28.0, "z_placa": 26.0, "sombra": 0.8, "reflexo": 1.0, "grosso": 14.0, "salta": 0.0},
	"salta": {"angulo": 13.0, "amplia": 1.05, "z_fundo": -80.0, "z_heroi": 34.0, "z_placa": 50.0, "sombra": 0.8, "reflexo": 1.0, "grosso": 14.0, "salta": 1.0},
}
static var estilo_padrao := "salta"      # "reto" desliga
const LONGE := 1000.0         # distancia da camera, igual a do shader
var est := {}
var incl := Vector2.ZERO      # inclinacao agora, de -1 a 1 (x: lado direito para longe; y: alto para longe)
var incl_v := Vector2.ZERO
var pos_antes := Vector2.INF
var incl_fixa := Vector2.INF  # laboratorio: ignora mouse e balanco

func _init(hid := "lucille", l := 0, i := 0) -> void:
	id = hid; lado = l; idx = i
	hp = Data.VIDA
	cor = Data.cor(id)
	aura = UI.sprite(UI.glow(), 860, Vector2.ZERO, Color(cor, 0.0))
	aura.material = UI.aditivo()
	add_child(aura)
	var som := UI.sprite(UI.glow(), 620, Vector2(0, 250), Color(0, 0, 0, 0.75))
	som.scale.y *= 0.35
	add_child(som)
	add_child(corpo)
	arte = Sprite2D.new()
	arte.texture = ArteHeroi.textura(id)
	UI.nitido(arte)
	mat = ShaderMaterial.new()
	mat.shader = load("res://shaders/hero_px.gdshader")
	mat.set_shader_parameter("cor", cor)
	arte.material = mat
	corpo.add_child(arte)
	corpo.add_child(placa)
	var nome := UI.label(Data.HEROIS[id].nome, 40, Color("fff3d6"), UI.titulo(), 12)
	placa.add_child(UI.caixa(nome, Rect2(-190, 132, 380, 52)))
	l_nome = nome
	# barra de vida: rastro branco atras, vida na frente, previa de dano por cima
	var fb := ColorRect.new(); fb.color = Color(0, 0, 0, 0.8)
	placa.add_child(UI.caixa(fb, Rect2(-108, 200, 216, 24)))
	fantasma = ColorRect.new(); fantasma.color = Color(1.0, 0.85, 0.5)
	barra = ColorRect.new(); barra.color = Color("e8364a")
	previa = ColorRect.new(); previa.color = Color(1.5, 1.4, 0.7); previa.visible = false
	for b in [fantasma, barra, previa]:
		b.position = Vector2(-104, 204); b.size = Vector2(208, 16)
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		placa.add_child(b)
	fb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cora := UI.sprite(UI.tex("vida"), 130, Vector2(-150, 214))
	placa.add_child(cora)
	l_hp = UI.label(str(hp), 54, Color.WHITE, null, 14)
	placa.add_child(UI.caixa(l_hp, Rect2(-210, 176, 120, 70)))
	atk_ic = UI.sprite(UI.tex("golpe"), 126, Vector2(156, 218))
	placa.add_child(atk_ic)
	l_atk = UI.label("2", 54, Color.WHITE, null, 14)
	placa.add_child(UI.caixa(l_atk, Rect2(96, 182, 120, 70)))
	numeros = [fb, barra, cora, l_hp, atk_ic, l_atk]
	l_atk.text = str(Data.HEROIS[id].golpe)
	placa.move_child(l_nome, -1)      # o nome fica por cima das pontas das espadas
	var fp := UI.painel(Rect2(-104, -290, 208, 74), Color(0.04, 0.05, 0.1, 0.92), Color("ffe04a"))
	_sem_mouse(fp)
	placa.add_child(fp)
	pips_bg = fp
	for k in 3:
		var s := UI.sprite(UI.tex("i_carga"), 60, Vector2(-60 + k * 60, -253), APAGADO)
		placa.add_child(s)
		pips.append(s)
	tag_bg = Control.new()
	UI.caixa(tag_bg, Rect2(-200, 256, 400, 136))
	_sem_mouse(tag_bg)
	var fa := UI.painel(Rect2(0, 0, 400, 68), Color(0.07, 0.10, 0.20, 0.97), Data.IC_COR.apoia)
	var fe := UI.painel(Rect2(0, 66, 400, 70), Color(0.17, 0.13, 0.03, 0.97), Data.IC_COR.carga)
	for f in [fa, fe]: _sem_mouse(f); tag_bg.add_child(f)
	fa.add_child(UI.linha([["apoia", ""]] + Data.HEROIS[id].ap, Rect2(0, 0, 400, 66), 33))
	l_ent = UI.linha([], Rect2(0, 0, 400, 68), 37)
	fe.add_child(l_ent)
	placa.add_child(tag_bg)
	set_entrada(0)
	ven = Control.new()
	_sem_mouse(ven)
	UI.caixa(ven, Rect2(-196, -200, 100, 110))
	ven.add_child(UI.linha([["veneno", ""]], Rect2(0, 0, 100, 110), 72))
	l_ven = UI.label("", 44, Color.WHITE, null, 16)
	ven.add_child(UI.caixa(l_ven, Rect2(34, 48, 80, 70)))
	ven.visible = false
	placa.add_child(ven)
	esc_n.position = ESC_POS; esc_n.visible = false
	placa.add_child(esc_n)
	esc_n.add_child(UI.sprite(UI.tex("defesa"), 132))
	l_esc = UI.label("", 54, Color.WHITE, null, 14)
	esc_n.add_child(UI.caixa(l_esc, Rect2(-60, -40, 120, 70)))
	usar_estilo(estilo_padrao)
	pose.h = self
	add_child(pose)

func _sem_mouse(c: Control) -> void:
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(dt: float) -> void:
	fase += dt
	if morto: return
	corpo.position.y = sin(fase * 1.6) * (6.0 if frente else 3.0)
	corpo.rotation = sin(fase * 0.9) * 0.008
	if est: _inclina(minf(dt, 0.05))
	if carga >= Data.CARGA_MAX and not frente:
		aura.modulate.a = 0.35 + 0.15 * sin(fase * 5.0)

func usar_estilo(nome: String) -> void:
	est = ESTILOS[nome]
	mat.set_shader_parameter("tri", not est.is_empty())
	if est.is_empty(): placa.transform = Transform2D.IDENTITY; return
	var c := ArteHeroi.camadas(id)
	for k in ["fundo", "heroi", "moldura", "janela"]: mat.set_shader_parameter("t_" + k, c[k])
	mat.set_shader_parameter("r_fundo", c.fundo_r * est.get("amplia", 1.0));      # sobra para a borda do cenario nao aparecer
	mat.set_shader_parameter("r_heroi", c.heroi_r)
	mat.set_shader_parameter("cor_base", c.base); mat.set_shader_parameter("longe", LONGE)
	for k in ["z_fundo", "z_heroi", "sombra", "reflexo", "grosso", "salta"]: mat.set_shader_parameter(k, est[k])
	_gira()

## Alvo = balanco leve + mouse ou dedo + arrasto. Uma mola leva a carta ate ele.
func _inclina(dt: float) -> void:
	if not is_visible_in_tree() or dt <= 0.0: return
	var alvo := Vector2(sin(fase * 0.8), cos(fase * 1.1)) * (0.24 if frente else 0.16)
	if incl_fixa != Vector2.INF: alvo = incl_fixa
	else:
		var m := get_local_mouse_position() / (TAM / 2)
		var tem := not DisplayServer.is_touchscreen_available() or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
		if tem and absf(m.x) <= 1.0 and absf(m.y) <= 1.0: alvo = m
		if pos_antes != Vector2.INF:      # a carta puxada fica para tras
			alvo += ((position - pos_antes) / dt / 2600.0).limit_length(1.0)
	pos_antes = position
	incl_v += ((alvo - incl) * 130.0 - incl_v * 15.0) * dt
	incl = (incl + incl_v * dt).limit_length(1.5)
	_gira()

func _gira() -> void:
	var a := incl * deg_to_rad(est.angulo)
	var g := Basis(Vector3.UP, a.x) * Basis(Vector3.RIGHT, -a.y)
	mat.set_shader_parameter("giro", g)
	# A placa e plana: usa a perspectiva medida perto dos numeros, embaixo.
	var p := func(x: float, y: float) -> Vector2:
		var v: Vector3 = g * Vector3(x, y, est.z_placa)
		return Vector2(v.x, v.y) * (LONGE - est.z_placa) / (LONGE - v.z)
	var ex: Vector2 = (p.call(150.0, 200.0) - p.call(-150.0, 200.0)) / 300.0
	var ey: Vector2 = (p.call(0.0, 260.0) - p.call(0.0, 140.0)) / 120.0
	placa.transform = Transform2D(ex, ey, p.call(0.0, 200.0) - ey * 200.0)

func contem(p: Vector2) -> bool:
	return not morto and Rect2(-TAM / 2, TAM).has_point(to_local(p))

## Para menus: arte, nome e, se pedido, vida e golpe. Sem cargas nem faixas.
func so_arte(com_numeros := true) -> void:
	for c in placa.get_children(): c.visible = c == l_nome or com_numeros and c in numeros

## Vira so a arte. Nome, vida e icones continuam legiveis.
func espelhar(on: bool) -> void:
	arte.flip_h = on and est.is_empty()      # em 3D quem vira e o shader, para a luz e o giro nao inverterem
	mat.set_shader_parameter("espelho", -1.0 if on else 1.0)

func set_frente(f: bool) -> void:
	frente = f
	tag_bg.visible = not f
	pips_bg.visible = not f
	for x in pips: x.visible = not f
	atk_ic.visible = f; l_atk.visible = f
	if f: aura.modulate.a = 0.28

func set_veneno(v: int) -> void:
	ven.visible = v > 0
	l_ven.text = str(v)
	if v > 0: _pop(ven, 1.8)

func set_golpe(n: int) -> void:
	l_atk.add_theme_color_override("font_color", Color("8dff9e") if n > Data.HEROIS[id].golpe else Color.WHITE)
	if l_atk.text != str(n):
		l_atk.text = str(n)
		_pop(l_atk, 1.5)

func set_hp(v: int) -> void:
	var antes := hp
	hp = v
	var w := 208.0 * v / Data.VIDA
	var t := create_tween()
	t.tween_property(barra, "size:x", w, 0.12)
	t.tween_interval(0.35)
	t.tween_property(fantasma, "size:x", w, 0.4).set_trans(Tween.TRANS_QUAD)
	var c := create_tween()
	c.tween_method(func(x: float): l_hp.text = str(roundi(x)), float(antes), float(v), 0.25)
	_pop(l_hp, 1.7 if v < antes else 1.35)
	l_hp.add_theme_color_override("font_color", Color("ffd0d0") if v <= 5 else Color.WHITE)

func set_carga(v: int) -> void:
	for k in 3:
		var on := k < v
		pips[k].modulate = Color(1.5, 1.4, 1.1) if on else APAGADO
		if on and k >= carga: _pop(pips[k], 2.2, 60.0 / 128.0)
	carga = v
	if v < Data.CARGA_MAX and not frente: aura.modulate.a = 0.0

## Mostra "raio N > efeito valor" ja com as cargas atuais (e o bonus de Nara).
func set_entrada(c: int) -> void:
	if c == ent_c: return
	var subiu := c > ent_c and ent_c >= 0
	ent_c = c
	var e: Array = Data.HEROIS[id].en
	var itens: Array = [["entra", ""], ["carga", str(c), Color("ffe88a")], ["vira", ""]] + Data.entrada_ic(id, c)
	UI.encher(l_ent, itens, mini(37 if e.size() < 4 else 33, UI.tam_linha(itens, 388.0)))
	if subiu: _pop(l_ent, 1.35)

## O contorno azul sobe em volta da carta; o icone nasce grande no meio e vai para cima do coracao.
func set_escudo(v: int) -> void:
	var antes := int(l_esc.text)
	if v == antes: return
	l_esc.text = str(v) if v > 0 else ""
	if t_esc: t_esc.kill()
	t_esc = create_tween()
	var forca := func(x: float): mat.set_shader_parameter("escudo", x)
	if v > 0:
		esc_n.visible = true; esc_n.modulate.a = 1.0
		if v < antes:      # segurou parte do golpe
			esc_n.position = ESC_POS; esc_n.scale = Vector2.ONE * 1.6
			t_esc.tween_property(esc_n, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			mat.set_shader_parameter("escudo", 1.0)
			return
		if antes == 0:
			esc_n.position = Vector2(0, -60); esc_n.scale = Vector2.ONE * 1.4
			t_esc.tween_property(esc_n, "scale", Vector2.ONE * 2.6, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			t_esc.parallel().tween_method(forca, 0.0, 1.0, 0.4)
			t_esc.tween_interval(0.08)
			t_esc.tween_property(esc_n, "position", ESC_POS, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t_esc.parallel().tween_property(esc_n, "scale", Vector2.ONE, 0.22)
		else:
			esc_n.position = ESC_POS; esc_n.scale = Vector2.ONE * 1.6
			t_esc.tween_property(esc_n, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			mat.set_shader_parameter("escudo", 1.0)
	else:
		t_esc.tween_method(forca, 1.0, 0.0, 0.25)
		t_esc.parallel().tween_property(esc_n, "scale", Vector2.ONE * 1.5, 0.2)
		t_esc.parallel().tween_property(esc_n, "modulate:a", 0.0, 0.2)
		t_esc.tween_callback(esc_n.hide)

func mostrar_previa(novo: int) -> void:
	if t_prev: t_prev.kill()
	if morto: return   # quem caiu nao volta a mostrar o HP
	previa.visible = novo < hp and not morto
	if previa.visible:
		previa.position.x = -104 + 208.0 * maxi(0, novo) / Data.VIDA
		previa.size.x = 208.0 * (hp - maxi(0, novo)) / Data.VIDA
		l_hp.text = str(maxi(0, novo))
		l_hp.modulate = Color(1.6, 1.4, 0.5)
		t_prev = create_tween().set_loops()
		t_prev.tween_property(previa, "modulate:a", 0.25, 0.25)
		t_prev.tween_property(previa, "modulate:a", 1.0, 0.25)
	else:
		l_hp.text = str(hp)
		l_hp.modulate = Color.WHITE

func flash(f := 1.0, d := 0.22) -> void:
	create_tween().tween_method(func(x: float): mat.set_shader_parameter("flash", x), f, 0.0, d)

func realce(on: bool) -> void:
	var de: float = mat.get_shader_parameter("brilho") if mat.get_shader_parameter("brilho") != null else 0.0
	create_tween().tween_method(func(x: float): mat.set_shader_parameter("brilho", x), de, 1.0 if on else 0.0, 0.15)

func _pop(n: CanvasItem, e: float, base := 1.0) -> void:
	n.set("scale", Vector2.ONE * e * base)
	create_tween().tween_property(n, "scale", Vector2.ONE * base, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func bater(forca: float, dir := Vector2.UP) -> void:
	flash()
	corpo.scale = Vector2(1.0 + 0.14 * forca, 1.0 - 0.12 * forca)
	arte.position = dir * 26 * forca
	arte.rotation = randf_range(-0.09, 0.09) * forca
	if est: incl_v += Vector2(dir.x + randf_range(-0.5, 0.5), dir.y) * 16.0 * forca      # o golpe empurra a carta para tras
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	t.tween_property(corpo, "scale", Vector2.ONE, 0.6)
	t.tween_property(arte, "position", Vector2.ZERO, 0.6)
	t.tween_property(arte, "rotation", 0.0, 0.6)

func ir(pos: Vector2, esc: float, d := 0.45) -> Tween:
	alvo_pos = pos; alvo_esc = esc
	var t := create_tween().set_parallel()
	t.tween_property(self, "position", pos, d).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "scale", Vector2.ONE * esc, d).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "rotation", 0.0, d)
	return t

func cair() -> void:
	morto = true
	pose.dor(1.0, true)
	if t_prev: t_prev.kill()
	previa.visible = false
	aura.modulate.a = 0.0
	set_escudo(0)
	for c in placa.get_children(): create_tween().tween_property(c, "modulate:a", 0.0, 0.3)
	var t := create_tween()
	t.tween_method(func(x: float): mat.set_shader_parameter("queima", x), 0.0, 1.0, 1.0)
	t.tween_callback(hide)   # some por inteiro: nada fica solto na mesa
