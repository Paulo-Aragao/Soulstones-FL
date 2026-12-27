extends Node
## Sons com variacao de tom, varias vozes e musica com transicao suave.
var vozes: Array[AudioStreamPlayer] = []
var cache := {}
var mus: AudioStreamPlayer
var mus_nome := ""
var vol := 0.8
var vol_mus := 0.5
var tremor := true
var rapido := false
var tela := 0      # formato do duelo: 0 automatico, 1 paisagem, 2 retrato
var prox := 0

func _ready() -> void:
	for i in 20:
		var p := AudioStreamPlayer.new()
		add_child(p); vozes.append(p)
	var c := ConfigFile.new()
	if c.load("user://opcoes.cfg") == OK:
		vol = c.get_value("o", "vol", vol); vol_mus = c.get_value("o", "mus", vol_mus)
		tremor = c.get_value("o", "tremor", true); rapido = c.get_value("o", "rapido", false)
		tela = clampi(int(c.get_value("o", "tela", 0)), 0, 2)

func salvar() -> void:
	var c := ConfigFile.new()
	c.set_value("o", "vol", vol); c.set_value("o", "mus", vol_mus)
	c.set_value("o", "tremor", tremor); c.set_value("o", "rapido", rapido)
	c.set_value("o", "tela", tela)
	c.save("user://opcoes.cfg")
	if mus: mus.volume_db = linear_to_db(maxf(vol_mus, 0.0001))

func play(n: String, pitch := 1.0, v := 1.0) -> void:
	if vol <= 0.01: return
	if not cache.has(n): cache[n] = load("res://assets/sfx/%s.wav" % n)
	var p := vozes[prox]
	prox = (prox + 1) % vozes.size()
	p.stream = cache[n]
	p.pitch_scale = pitch * randf_range(0.96, 1.04)
	p.volume_db = linear_to_db(vol * v)
	p.play()

func musica(n: String) -> void:
	if n == mus_nome: return
	mus_nome = n
	if mus:
		var m := mus
		var t := create_tween()
		t.tween_property(m, "volume_db", -50.0, 1.0)
		t.tween_callback(m.queue_free)
	mus = AudioStreamPlayer.new()
	add_child(mus)
	var st: AudioStreamOggVorbis = load("res://assets/sfx/%s.ogg" % n).duplicate()   # o Godot so toca .ogg em Vorbis, nao em Opus
	st.loop = true
	mus.stream = st
	mus.volume_db = -50.0
	mus.play()
	create_tween().tween_property(mus, "volume_db", linear_to_db(maxf(vol_mus, 0.0001)), 1.5)
