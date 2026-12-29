class_name Pvp
extends Node
## Partida entre duas pessoas. Cada jogo roda as mesmas regras com a mesma semente e so as jogadas viajam.
## Nao conhece a tela. Lado 0 = quem esta neste aparelho, como no resto do jogo.
## Mude VERSAO quando mexer em rules.gd ou nas mensagens: versoes diferentes nao podem jogar juntas.
const VERSAO := 1
signal pronto                 # os dois jogos se entenderam
signal rival_escolheu
signal comecou                # os dois times chegaram
signal jogada                 # entrou algo em `fila`
signal caiu
signal instavel(sim: bool)

var canal: Canal
var sorteio := 0              # quem tirou o maior numero monta a partida
var anfitriao := false
var ligado := false
var caido := ""               # motivo do fim da conexao, em texto para a tela
var meu: Array = []           # times ja confirmados para a proxima luta
var dele: Array = []
var times: Array = []         # luta atual: [meu, dele]
var semente := 0
var primeiro := 0             # quem comeca, contando o anfitriao como 0
var fila: Array = []          # jogadas do rival que a tela ainda nao tocou

func _init(c: Canal) -> void:
	canal = c
	add_child(c)
	c.aberto.connect(_abriu)
	c.recebeu.connect(_recebe)
	c.caiu.connect(func(m: String): _cai("O rival saiu do duelo" if m == "saiu" else "A conexão caiu"))
	c.instavel.connect(func(x: bool): instavel.emit(x))

func _manda(d: Dictionary) -> void:
	canal.enviar(JSON.stringify(d))

func _abriu() -> void:
	sorteio = randi_range(1, 1 << 30)
	_manda({"t": "oi", "v": assinatura(), "n": sorteio})

static func assinatura() -> String:
	return str([VERSAO, Data.VIDA, Data.FURIA_TURNO, Data.GEMAS, Data.CARGA_MAX, Data.MAO_MAX, Data.VIDA_GAEL, Data.HEROIS, Data.CARTAS]).md5_text()

func _cai(motivo: String) -> void:
	if caido != "": return
	caido = motivo
	caiu.emit()

## Tudo o que chega veio de outro computador: conferir antes de usar.
func _recebe(texto: String) -> void:
	if caido != "": return
	var j := JSON.new()
	if j.parse(texto) != OK or not j.data is Dictionary: return
	var d: Dictionary = j.data
	match d.get("t"):
		"oi":
			if ligado: return
			if not d.get("v") is String or d.v != assinatura():
				_cai("Os jogos estão em versões diferentes.\nOs dois precisam recarregar a página"); return
			var n := _int(d.get("n"))
			if n == sorteio:                # empate: tira outro numero
				if sorteio > 0: _abriu()
				return
			anfitriao = sorteio > n
			ligado = true
			pronto.emit()
		"time":
			if not ligado or not dele.is_empty() or not time_vale(d.get("time")): return
			dele = d.time
			rival_escolheu.emit()
			_tenta()
		"luta":
			if anfitriao or meu.is_empty() or dele.is_empty(): return
			_comeca(_int(d.get("s")), _int(d.get("p")) & 1)
		"j":
			if times.is_empty() or not d.get("a") is String: return
			fila.append({"x": {"a": d.a, "i": _int(d.get("i"))}, "h": str(d.get("h"))})
			jogada.emit()

static func _int(x: Variant) -> int:
	return int(x) if (x is float or x is int) and x >= 0 and x < 4294967296.0 else -1

static func time_vale(t: Variant) -> bool:
	if not t is Array or t.size() != 3: return false
	for k in 3:
		if not t[k] is String or not Data.HEROIS.has(t[k]) or t.find(t[k]) != k: return false
	return true

## Confirma o time. Serve para a primeira luta e para a revanche.
func escolher(t: Array) -> void:
	if not meu.is_empty() or caido != "": return
	meu = t.duplicate()
	_manda({"t": "time", "time": meu})
	_tenta()

func _tenta() -> void:
	if not anfitriao or meu.is_empty() or dele.is_empty(): return
	var s := randi()
	_manda({"t": "luta", "s": s, "p": s & 1})
	_comeca(s, s & 1)

func _comeca(s: int, p: int) -> void:
	if s < 0: return
	semente = s; primeiro = p
	times = [meu, dele]
	meu = []; dele = []; fila = []
	comecou.emit()

func montar(r: Rules) -> void:
	r.setup(times[0 if anfitriao else 1], times[1 if anfitriao else 0], primeiro, semente)
	if not anfitriao: r.espelhar()

## Depois de Rules.act(): manda a jogada e um resumo de como a mesa ficou.
func enviar(x: Dictionary, r: Rules) -> void:
	_manda({"t": "j", "a": x.a, "i": x.get("i", 0), "h": r.resumo(not anfitriao)})

## Aplica a proxima jogada do rival. Falso se ela nao vale ou se as mesas ficaram diferentes.
func aplicar(r: Rules) -> bool:
	var q: Dictionary = fila.pop_front()
	if r.vale(1, q.x):
		r.act(q.x)
		if r.resumo(not anfitriao) == q.h: return true
	fila.clear()
	_cai("Os dois jogos ficaram diferentes.\nO duelo não pode continuar")
	return false

func encerrar() -> void:
	caido = "fim"
	canal.fechar()
	queue_free()
