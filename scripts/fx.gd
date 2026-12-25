class_name FX
extends Node2D
## Particulas, numeros, projeteis, tremor e camera lenta.
var trauma := 0.0
var palco: Node2D      # o que treme
var post: ShaderMaterial
var zoom := 1.0
var foco := Vector2(540, 960)
var t := 0.0
var aberra := 0.0

func _process(dt: float) -> void:
	t += dt
	trauma = maxf(0.0, trauma - dt * 1.7)
	aberra = lerpf(aberra, 0.0, 1.0 - exp(-7.0 * dt))
	if post: post.set_shader_parameter("aberra", aberra)
	if palco:
		var f := trauma * trauma * (1.0 if Sfx.tremor else 0.0)
		var o := Vector2(sin(t * 71.0) + sin(t * 43.0 + 1.0), sin(t * 61.0 + 2.0) + sin(t * 53.0)) * 17.0 * f
		palco.scale = Vector2.ONE * zoom
		palco.rotation = sin(t * 37.0) * 0.018 * f
		palco.position = foco - (foco * zoom).rotated(palco.rotation) + o

func tremer(f: float) -> void:
	trauma = minf(1.0, trauma + f)
	aberra = maxf(aberra, f * 0.45)

func pausa(ms: int, esc := 0.03) -> void:
	Engine.time_scale = esc
	get_tree().create_timer(ms / 1000.0, true, false, true).timeout.connect(func(): Engine.time_scale = 1.0)

func soco(p: Vector2, z := 1.05, d := 0.35) -> void:
	foco = p
	zoom = z
	create_tween().tween_property(self, "zoom", 1.0, d).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func onda(p: Vector2, d := 0.6) -> void:
	if not post: return
	post.set_shader_parameter("onda_c", p / Vector2(1080, 1920))
	create_tween().tween_method(func(x: float): post.set_shader_parameter("onda", x), 0.0, 1.0, d)

func estouro(p: Vector2, cor: Color, n := 24, v := 520.0, tam := 26.0, grav := 700.0, vida := 0.6) -> void:
	var c := CPUParticles2D.new()
	c.position = p
	c.texture = UI.glow()
	c.material = UI.aditivo()
	c.one_shot = true; c.explosiveness = 0.95; c.amount = n; c.lifetime = vida
	c.spread = 180; c.initial_velocity_min = v * 0.25; c.initial_velocity_max = v
	c.gravity = Vector2(0, grav); c.damping_min = 60; c.damping_max = 200
	c.scale_amount_min = tam / 128.0 * 0.4; c.scale_amount_max = tam / 128.0 * 1.4
	var cv := Curve.new(); cv.add_point(Vector2(0, 1)); cv.add_point(Vector2(1, 0))
	c.scale_amount_curve = cv
	c.color = Color(cor.r * 2.0, cor.g * 2.0, cor.b * 2.0)
	add_child(c)
	c.emitting = true
	c.finished.connect(c.queue_free)

func subir(p: Vector2, cor: Color, area := Vector2(150, 180), n := 26) -> void:
	var c := CPUParticles2D.new()
	c.position = p
	c.texture = UI.glow(); c.material = UI.aditivo()
	c.one_shot = true; c.explosiveness = 0.5; c.amount = n; c.lifetime = 1.0
	c.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE; c.emission_rect_extents = area
	c.direction = Vector2.UP; c.spread = 12; c.gravity = Vector2(0, -160)
	c.initial_velocity_min = 80; c.initial_velocity_max = 240
	c.scale_amount_min = 0.08; c.scale_amount_max = 0.28
	c.color = Color(cor.r * 1.8, cor.g * 1.8, cor.b * 1.8)
	add_child(c); c.emitting = true
	c.finished.connect(c.queue_free)

func clarao(p: Vector2, cor: Color, tam := 500.0, d := 0.3) -> void:
	var s := UI.sprite(UI.glow(), tam * 0.4, p, Color(cor.r * 2.0, cor.g * 2.0, cor.b * 2.0, 0.42))
	s.material = UI.aditivo()
	add_child(s)
	var w := create_tween().set_parallel()
	w.tween_property(s, "scale", Vector2.ONE * tam / 128.0, d).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
	w.tween_property(s, "modulate:a", 0.0, d)
	w.chain().tween_callback(s.queue_free)

func corte(p: Vector2, cor: Color, ang: float, comp := 520.0) -> void:
	var l := Line2D.new()
	l.position = p; l.rotation = ang
	l.points = PackedVector2Array([Vector2(-comp / 2, 0), Vector2(0, -16), Vector2(comp / 2, 0)])
	l.width = 34
	var c := Curve.new(); c.add_point(Vector2(0, 0)); c.add_point(Vector2(0.5, 1)); c.add_point(Vector2(1, 0))
	l.width_curve = c
	l.default_color = Color(1.5 + cor.r, 1.5 + cor.g, 1.5 + cor.b)
	l.material = UI.aditivo()
	add_child(l)
	l.scale = Vector2(0.1, 1.0)
	var w := create_tween()
	w.tween_property(l, "scale:x", 1.0, 0.07)
	w.tween_property(l, "scale:y", 0.0, 0.2)
	w.tween_callback(l.queue_free)

func numero(p: Vector2, txt: String, cor: Color, tam := 90) -> void:
	var l := UI.label(txt, tam, cor, UI.titulo(), 22)
	UI.caixa(l, Rect2(p - Vector2(250, 80), Vector2(500, 160)))
	add_child(l)
	l.z_index = 50
	l.scale = Vector2.ONE * 2.2
	l.rotation = randf_range(-0.14, 0.14)
	var w := create_tween()
	w.tween_property(l, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	w.tween_interval(0.3)
	w.set_parallel()
	w.tween_property(l, "position", l.position + Vector2(randf_range(-40, 40), -110), 0.45).set_ease(Tween.EASE_IN)
	w.tween_property(l, "modulate:a", 0.0, 0.45)
	w.chain().tween_callback(l.queue_free)

## Orbe com rastro que viaja em curva. Aguarde o retorno para saber que chegou.
func orbe(a: Vector2, b: Vector2, cor: Color, d := 0.3, tam := 90.0, curva := 160.0) -> void:
	var s := UI.sprite(UI.glow(), tam, a, Color(cor.r * 2.5, cor.g * 2.5, cor.b * 2.5))
	s.material = UI.aditivo()
	var tr := Line2D.new()
	tr.width = tam * 0.55; tr.default_color = Color(cor.r * 1.5, cor.g * 1.5, cor.b * 1.5, 0.8)
	var c := Curve.new(); c.add_point(Vector2(0, 0)); c.add_point(Vector2(1, 1))
	tr.width_curve = c; tr.material = UI.aditivo()
	add_child(tr); add_child(s)
	var meio := (a + b) / 2 + (b - a).orthogonal().normalized() * curva
	var w := create_tween()
	w.tween_method(func(x: float):
		s.position = a.lerp(meio, x).lerp(meio.lerp(b, x), x)
		tr.add_point(s.position)
		if tr.get_point_count() > 14: tr.remove_point(0), 0.0, 1.0, d).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await w.finished
	s.queue_free()
	var w2 := create_tween()
	w2.tween_property(tr, "modulate:a", 0.0, 0.15)
	w2.tween_callback(tr.queue_free)

func confete(cores: Array) -> void:
	for k in cores.size():
		var c := CPUParticles2D.new()
		c.position = Vector2(540, -40)
		c.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE; c.emission_rect_extents = Vector2(560, 10)
		c.amount = 40; c.lifetime = 4.0; c.preprocess = 0.5
		c.direction = Vector2.DOWN; c.spread = 30; c.gravity = Vector2(0, 220)
		c.initial_velocity_min = 60; c.initial_velocity_max = 260
		c.angular_velocity_min = -300; c.angular_velocity_max = 300
		c.scale_amount_min = 8; c.scale_amount_max = 18
		c.color = cores[k]
		add_child(c)
