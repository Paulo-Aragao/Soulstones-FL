class_name PoseHeroi
extends Node
## TESTE: animacao do heroi dentro da carta. Um desenho so por acao (ataque, dor, vitoria); o movimento vem de
## motion graphics: antecipacao, troca escondida no clarao, esticar e amassar, rastro, passar do ponto e assentar.
## So mexe na camada do personagem (uniforms m_* de hero_px.gdshader). Sem o desenho da pose, move o sprite parado.
## Quadros: assets/herois/poses/<id>_<pose>.png. Posicao de cada um: poses.json, em pixels do sprite.
static var ligado := true                # false: volta tudo ao sprite parado
const PASTA := "poses/"
const POSES := ["ataque", "dor", "vitoria"]
const PARADO := {"m_pos": Vector2.ZERO, "m_esc": Vector2.ONE, "m_giro": 0.0, "m_rastro": Vector2.ZERO,
	"m_rastro_f": 0.0, "m_dor": 0.0, "m_luz": 0.0, "m_raios": 0.0, "m_veloz": 0.0}
static var _conf := {}
static var _quadros := {}                # "id/pose" -> {tex, r}, ou {} se nao ha desenho
var h: HeroView
var v := PARADO.duplicate()
var t: Tween
var atual := ""

# ---------------- quadros ----------------
static func quadro(id: String, nome: String) -> Dictionary:
	if nome == "":
		var c := ArteHeroi.camadas(id)
		return {"tex": c.heroi, "r": c.heroi_r}
	var k := id + "/" + nome
	if _quadros.has(k): return _quadros[k]
	if _conf.is_empty():
		var j = JSON.parse_string(FileAccess.get_file_as_string(ArteHeroi.PASTA + PASTA + "poses.json"))
		_conf = j if j is Dictionary else {"vazio": {}}
	var d := {}
	var s := ArteHeroi._imagem(PASTA + "%s_%s.png" % [id, nome])
	if s:
		var c: Dictionary = ArteHeroi.PADRAO.merged(ArteHeroi._conf.get(id, {}), true)
		var p: Dictionary = _conf.get(id, {}).get(nome, {})
		var e: float = ArteHeroi.PASSO * maxf(c.zoom, 1.0) / 100.0
		var f: float = e * p.get("zoom", 100.0) / 100.0
		var g := ArteHeroi._contorno(s)
		# x: do meio do sprite parado ao meio da pose. y: do topo do sprite parado ao topo da pose
		d = {"tex": ArteHeroi._solta(g), "r": Vector4(c.x + p.get("x", 0.0) * e - g.get_width() * f / 2.0,
			ArteHeroi.TOPO - ArteHeroi.MEIO.y + c.y + p.get("y", 0.0) * e - f, g.get_width() * f, g.get_height() * f)}
	_quadros[k] = d
	return d

## Prepara aos poucos, para o primeiro golpe nao travar.
static func adianta(no: Node, ids: Array) -> void:
	for id in ids:
		for p in POSES:
			if not is_instance_valid(no) or not no.is_inside_tree(): return
			await no.get_tree().process_frame
			quadro(id, p)

func _troca(nome: String) -> void:
	atual = nome
	var q := quadro(h.id, nome)
	if q.is_empty(): q = quadro(h.id, "")
	h.mat.set_shader_parameter("t_heroi", q.tex)
	h.mat.set_shader_parameter("r_heroi", q.r)

# ---------------- movimento ----------------
func _poe(nome: String, x: Variant) -> void:
	v[nome] = x
	h.mat.set_shader_parameter(nome, x)

func _leva(nome: String, para: Variant, d: float, tr := Tween.TRANS_QUAD, ea := Tween.EASE_OUT, atraso := 0.0) -> void:
	t.tween_method(func(x: Variant): _poe(nome, x), v[nome], para, d).set_trans(tr).set_ease(ea).set_delay(atraso)

func _novo() -> void:
	if t: t.kill()
	t = create_tween().set_parallel()

func _pode() -> bool:
	return ligado and h != null and h.is_inside_tree() and not h.est.is_empty() and ArteHeroi.camadas(h.id).heroi != null

## Encolhe para tras antes de bater.
func preparar(d := 0.14) -> void:
	if not _pode() or h.morto: return
	_novo()
	if atual != "": _troca("")
	_leva("m_pos", Vector2(-26, 10), d)
	_leva("m_esc", Vector2(1.07, 0.92), d)
	_leva("m_giro", -0.07, d)
	for k in ["m_raios", "m_veloz", "m_dor", "m_luz", "m_rastro_f"]: _leva(k, 0.0, d)

## O quadro de ataque entra de uma vez, com clarao e rastro; passa do ponto, assenta e volta.
func golpe(segura := 0.34) -> void:
	if not _pode() or h.morto: return
	_novo()
	_troca("ataque")
	_poe("m_pos", Vector2(70, -6)); _poe("m_esc", Vector2(1.26, 0.90)); _poe("m_giro", 0.05)
	_poe("m_rastro", Vector2(-150, 14)); _poe("m_rastro_f", 0.9); _poe("m_luz", 0.85); _poe("m_veloz", 1.0); _poe("m_dor", 0.0); _poe("m_raios", 0.0)
	_leva("m_luz", 0.0, 0.10)
	_leva("m_rastro", Vector2.ZERO, 0.20); _leva("m_rastro_f", 0.0, 0.22)
	_leva("m_pos", Vector2(16, 0), 0.26, Tween.TRANS_BACK); _leva("m_esc", Vector2(1.08, 1.08), 0.26, Tween.TRANS_BACK); _leva("m_giro", 0.0, 0.2)
	_leva("m_veloz", 0.0, 0.3, Tween.TRANS_QUAD, Tween.EASE_IN, segura * 0.5)
	t.chain().tween_interval(maxf(segura - 0.26, 0.02))
	t.chain().tween_callback(volta)

## Ataque completo no lugar, para carta e magia.
func ataque() -> void:
	if not _pode() or h.morto: return
	preparar(0.12)
	t.chain().tween_callback(golpe)

## forca de 0 a 1. fica: nao volta (heroi que caiu).
func dor(forca := 0.5, fica := false) -> void:
	if not _pode(): return
	_novo()
	_troca("dor")
	var f := 0.6 + 0.6 * forca
	_poe("m_pos", Vector2(-58, -8) * f); _poe("m_esc", Vector2(0.84, 1.13)); _poe("m_giro", -0.15 * f)
	_poe("m_rastro", Vector2(80, 0) * f); _poe("m_rastro_f", 0.6); _poe("m_luz", 1.0); _poe("m_dor", 1.0); _poe("m_veloz", 0.0); _poe("m_raios", 0.0)
	_leva("m_luz", 0.0, 0.12)
	_leva("m_rastro", Vector2.ZERO, 0.18); _leva("m_rastro_f", 0.0, 0.18)
	_leva("m_dor", 0.5 if fica else 0.0, 0.5)
	_leva("m_esc", Vector2.ONE, 0.45, Tween.TRANS_ELASTIC)
	_leva("m_giro", -0.05, 0.35, Tween.TRANS_BACK)
	if Sfx.tremor:      # treme e perde forca, em volta do lugar para onde foi empurrado
		t.tween_method(func(x: float): _poe("m_pos", Vector2(-58 * f * (1.0 - x) - 12 * x + sin(x * 44.0) * 13.0 * (1.0 - x), -8 * f * (1.0 - x))), 0.0, 1.0, 0.45)
	else: _leva("m_pos", Vector2(-12, 0), 0.45)
	if fica: return
	t.chain().tween_interval(0.10)
	t.chain().tween_callback(volta)

## Agacha, pula com o quadro de vitoria e fica pulsando, com raios de luz no cenario.
func vitoria() -> void:
	if not _pode() or h.morto: return
	_novo()
	if atual != "": _troca("")
	_leva("m_pos", Vector2.ZERO, 0.16); _leva("m_giro", 0.0, 0.16); _leva("m_esc", Vector2(1.13, 0.82), 0.16)
	for k in ["m_veloz", "m_dor", "m_luz", "m_rastro_f"]: _leva(k, 0.0, 0.16)
	t.chain().tween_callback(func():
		_novo()
		_troca("vitoria")
		_poe("m_luz", 0.9); _poe("m_esc", Vector2(0.86, 1.2)); _poe("m_rastro", Vector2(0, 110)); _poe("m_rastro_f", 0.7)
		_leva("m_luz", 0.0, 0.14); _leva("m_rastro", Vector2.ZERO, 0.24); _leva("m_rastro_f", 0.0, 0.24)
		_leva("m_raios", 1.0, 0.4)
		_leva("m_pos", Vector2(0, -44), 0.18)
		_leva("m_esc", Vector2(0.97, 1.05), 0.18)
		t.chain()
		_cai_do_pulo()
		t.chain().tween_callback(_pulsa))

func _cai_do_pulo() -> void:
	t.tween_method(func(x: float):
		_poe("m_pos", Vector2(0, -44.0 * (1.0 - x * x)))
		, 0.0, 1.0, 0.16)
	t.chain().tween_method(func(x: float): _poe("m_esc", Vector2(1.13, 0.88).lerp(Vector2.ONE, x)), 0.0, 1.0, 0.42).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

func _pulsa() -> void:
	if t: t.kill()
	t = create_tween().set_loops()
	t.tween_method(func(x: float):
		var s := absf(sin(x * PI))
		_poe("m_pos", Vector2(0, -12.0 * s))
		_poe("m_esc", Vector2(1.03 - 0.045 * s, 0.97 + 0.055 * s)), 0.0, 1.0, 0.62)

## Amassa, troca para o sprite parado e assenta com mola. A troca passa despercebida.
func volta() -> void:
	if h.morto: return
	_novo()
	_leva("m_esc", Vector2(1.10, 0.88), 0.07); _leva("m_pos", Vector2.ZERO, 0.07); _leva("m_giro", 0.0, 0.07)
	t.chain().tween_callback(func():
		_novo()
		_troca("")
		_poe("m_luz", 0.25)
		_leva("m_luz", 0.0, 0.15); _leva("m_esc", Vector2.ONE, 0.4, Tween.TRANS_ELASTIC)
		for k in ["m_veloz", "m_dor", "m_raios", "m_rastro_f"]: _leva(k, 0.0, 0.15))
