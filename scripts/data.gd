class_name Data
extends RefCounted
## Todos os numeros do jogo ficam aqui. Mude aqui para balancear.

static var VIDA := 16
static var FURIA_TURNO := 8   # turno 8 = rodada 5: daqui em diante o golpe cresce 1 por rodada
const GEMAS := 3
const CARGA_MAX := 3
const MAO_MAX := 8

const REINOS := {
	"rubi": {"nome": "Rubi", "cor": Color("ff4b4b")},
	"esmeralda": {"nome": "Esmeralda", "cor": Color("3fe08a")},
	"diamante": {"nome": "Diamante", "cor": Color("8fe9ff")},
	"topazio": {"nome": "Topázio", "cor": Color("ffc53d")},
	"safira": {"nome": "Safira", "cor": Color("4a90ff")},
	"ametista": {"nome": "Ametista", "cor": Color("b46bff")},
	"neutro": {"nome": "Neutro", "cor": Color("c9ced8")},
}

const HEROIS := {
	"lucille": {"nome": "Lucille", "reino": "rubi", "golpe": 2,
		"ap": [["golpe", "+1"]], "en": ["dano", [0, 1, 2, 3, 4]],
		"apoio": "O golpe do herói da frente causa +1.",
		"entrada": "Causa 1 de dano por carga.", "cartas": ["flecha_comum", "flechas_duplas", "arsenal"]},
	"aiyra": {"nome": "Aiyra", "reino": "esmeralda", "golpe": 2,
		"ap": [["espinho", "1 de volta"]], "en": ["cura", [2, 4, 6, 8, 8]],
		"apoio": "Quem dá o golpe na sua frente leva 1 de volta.",
		"entrada": "Cura 2, mais 2 por carga, só nela.", "cartas": ["chicote", "muro", "bencao"]},
	"nara": {"nome": "Nara", "reino": "esmeralda", "golpe": 2,
		"ap": [["tras", "1 ao trocar"]], "en": ["tras", [0, 1, 2, 3, 3]],
		"apoio": "Quando você troca, causa 1 no inimigo mais fraco de trás.",
		"entrada": "Causa 1 por carga no inimigo mais fraco de trás.", "cartas": ["espirito_felino", "energia_espiritual", "sabedoria"]},
	"magnus": {"nome": "Magnus", "reino": "diamante", "golpe": 2,
		"ap": [["compra", "+1 na 3ª carta"]], "en": ["compra", [0, 1, 2, 2, 2], "", [["gema", "+1"]]],
		"apoio": "A terceira carta que você joga no turno compra 1.",
		"entrada": "Compra 1 por carga, até 2, e ganha 1 gema.", "cartas": ["esfera", "explosao", "barreira"]},
	"estevao": {"nome": "Estêvão", "reino": "topazio", "golpe": 1,
		"ap": [["escudo", "leva 1 por ela"]], "en": ["escudo", [0, 2, 4, 6, 6]],
		"apoio": "Uma vez por turno, leva 1 de dano no lugar da frente.",
		"entrada": "Escudo de 2 por carga.", "cartas": ["corte_justo", "prece_protecao", "martelo"]},
	"lira": {"nome": "Lira", "reino": "topazio", "golpe": 2,
		"ap": [["cura", "1 no mais ferido"]], "en": ["cura", [0, 1, 2, 2, 2], "x2"],
		"apoio": "No fim do seu turno, cura 1 do aliado mais ferido.",
		"entrada": "Cura 1 por carga, até 2, nela e em quem saiu da frente.", "cartas": ["luz_fe", "onda_luz", "prece_fe"]},
	"narakayi": {"nome": "Narakayí", "reino": "ametista", "golpe": 2,
		"ap": [["gema", "+1"], ["compra", "+1 queda"]], "en": ["dano", [1, 2, 3, 4, 4]],
		"apoio": "Quando um inimigo cai, você ganha 1 gema e compra 1 carta.",
		"entrada": "Causa 1 de dano, mais 1 por carga. Se derrubar, compra 2.", "cartas": ["ataque_machado", "tormenta", "ataque_violento"]},
	"mugen": {"nome": "Mugen", "reino": "ametista", "golpe": 1,
		"ap": [["veneno", "+1 no golpe"]], "en": ["veneno", [0, 1, 2, 2, 2]],
		"apoio": "O golpe da sua frente põe 1 de veneno em quem apanha.",
		"entrada": "Põe 1 de veneno por carga, até 2, na frente inimiga.", "cartas": ["golpe_sombrio", "corvo", "sacrificio"]},
	"bonsilf": {"nome": "Bonsilf", "reino": "safira", "golpe": 3,
		"ap": [["gema", "guarda 1"]], "en": ["descarta", [1, 1, 1, 1, 1], "", [["rouba", "com 3 cargas"]]],
		"apoio": "Se sobrar gema no fim do turno, guarda 1 para o próximo.",
		"entrada": "Descarta 1 carta do inimigo. Com 3 cargas, rouba 1 em vez disso.", "cartas": ["golpe_traicoeiro", "tesouro", "revolver"]},
	"gael": {"nome": "Gael", "reino": "rubi", "golpe": 2,
		"ap": [["golpe", "+2 se vida ≤ 8"]], "en": ["dano", [0, 1, 2, 3, 3], "", [["escudo", [0, 1, 1, 1, 1]]]],
		"apoio": "Enquanto sua frente tiver 8 de vida ou menos, o golpe dela causa +2.",
		"entrada": "Causa 1 de dano por carga. Com carga, dá 1 de escudo.", "cartas": ["avanco", "alabarda", "ultima_linha"]},
	"novak": {"nome": "Novak", "reino": "diamante", "golpe": 3,
		"ap": [["perde", ""], ["vira", ""], ["compra", "+1"]], "en": ["fura", [1, 2, 3, 4, 4], "", [["perde", "-1"]]],
		"apoio": "Uma vez por turno, quando você perde vida por uma carta sua, compra 1.",
		"entrada": "Causa 1 de dano, mais 1 por carga, e ignora escudo. Você perde 1 de vida.", "cartas": ["corvo_mensageiro", "estudo", "pulso"]},
	"admora": {"nome": "Admora", "reino": "safira", "golpe": 2,
		"ap": [["dano", "+1 na 1ª carta"]], "en": ["fura", [0, 1, 2, 3, 3]],
		"apoio": "A primeira carta de dano que você joga no turno causa +1.",
		"entrada": "Causa 1 de dano por carga e ignora escudo.", "cartas": ["lamina", "cutelo", "abordagem"]},
}
const ORDEM := ["lucille", "aiyra", "magnus", "estevao", "narakayi", "bonsilf", "nara", "mugen", "lira", "gael", "novak", "admora"]
const VIDA_GAEL := 8   # Apoio de Gael: vale com a frente nesta vida ou menos

## Efeitos: dano, vezes, fura, todos, tras, si, cura, escudo, compra, carga, gema, descarta
const CARTAS := {
	"flecha_comum": {"nome": "Flecha Comum", "reino": "rubi", "custo": 1, "ef": {"dano": 2}},
	"flechas_duplas": {"nome": "Flechas Duplas", "reino": "rubi", "custo": 2, "ef": {"dano": 2, "vezes": 2}},
	"arsenal": {"nome": "Arsenal Oculto", "reino": "rubi", "custo": 1, "ef": {"compra": 2}},
	"chicote": {"nome": "Chicote Feroz", "reino": "esmeralda", "custo": 1, "ef": {"dano": 2}},
	"muro": {"nome": "Muro de Espinhos", "reino": "esmeralda", "custo": 2, "ef": {"dano": 2, "escudo": 3}},
	"bencao": {"nome": "Bênção da Floresta", "reino": "esmeralda", "custo": 1, "ef": {"cura": 3}},
	"espirito_felino": {"nome": "Espírito Felino", "reino": "esmeralda", "custo": 2, "ef": {"dano": 3, "tras": 2}},
	"energia_espiritual": {"nome": "Energia Espiritual", "reino": "esmeralda", "custo": 1, "ef": {"dano": 1, "cura": 2}},
	"sabedoria": {"nome": "Sabedoria da Selva", "reino": "esmeralda", "custo": 1, "ef": {"compra": 1, "carga": 1}},
	"esfera": {"nome": "Esfera de Energia", "reino": "diamante", "custo": 1, "ef": {"dano": 1, "compra": 1}},
	"explosao": {"nome": "Explosão Galáctica", "reino": "diamante", "custo": 3, "ef": {"dano": 7}},
	"barreira": {"nome": "Barreira Arcana", "reino": "diamante", "custo": 1, "ef": {"escudo": 3}},
	"corte_justo": {"nome": "Corte Justo", "reino": "topazio", "custo": 2, "ef": {"dano": 4}},
	"prece_protecao": {"nome": "Prece de Proteção", "reino": "topazio", "custo": 1, "ef": {"escudo": 2, "cura": 1}},
	"martelo": {"nome": "Martelo Divino", "reino": "topazio", "custo": 3, "ef": {"dano": 5, "escudo": 2}},
	"luz_fe": {"nome": "Luz da Fé", "reino": "topazio", "custo": 1, "ef": {"cura": 3}},
	"onda_luz": {"nome": "Onda de Luz", "reino": "topazio", "custo": 2, "ef": {"dano": 3, "cura": 2}},
	"prece_fe": {"nome": "Prece de Fé", "reino": "topazio", "custo": 1, "ef": {"dano": 1, "carga": 1}},
	"ataque_machado": {"nome": "Ataque de Machado", "reino": "ametista", "custo": 1, "ef": {"dano": 3, "si": 1}},
	"tormenta": {"nome": "Tormenta das Trevas", "reino": "ametista", "custo": 2, "ef": {"dano": 2, "todos": 1}},
	"ataque_violento": {"nome": "Ataque Violento", "reino": "ametista", "custo": 3, "ef": {"dano": 8, "si": 2}},
	"golpe_sombrio": {"nome": "Golpe Sombrio", "reino": "ametista", "custo": 2, "ef": {"dano": 3, "cura": 2}},
	"corvo": {"nome": "Corvo das Trevas", "reino": "ametista", "custo": 1, "ef": {"dano": 1, "descarta": 1}},
	"sacrificio": {"nome": "Sacrifício Negro", "reino": "ametista", "custo": 0, "ef": {"si": 2, "compra": 2}},
	"golpe_traicoeiro": {"nome": "Golpe Traiçoeiro", "reino": "safira", "custo": 1, "ef": {"dano": 2, "fura": 1}},
	"tesouro": {"nome": "Tesouro do Mar", "reino": "safira", "custo": 0, "ef": {"gema": 1}},
	"revolver": {"nome": "Revólver de Dieu", "reino": "safira", "custo": 2, "ef": {"dano": 4}},
	"avanco": {"nome": "Avanço da Guarda", "reino": "rubi", "custo": 1, "ef": {"dano": 3, "si": 1}},
	"alabarda": {"nome": "Golpe de Alabarda", "reino": "rubi", "custo": 2, "ef": {"dano": 3, "escudo": 2}},
	"ultima_linha": {"nome": "Última Linha", "reino": "rubi", "custo": 3, "ef": {"dano": 5, "carga": 1}},
	"corvo_mensageiro": {"nome": "Corvo Mensageiro", "reino": "diamante", "custo": 1, "ef": {"tras": 1, "compra": 1}},
	"estudo": {"nome": "Estudo Proibido", "reino": "diamante", "custo": 0, "ef": {"carga": 1, "si": 1}},
	"pulso": {"nome": "Pulso Corrompido", "reino": "diamante", "custo": 2, "ef": {"dano": 4, "fura": 1, "si": 1}},
	"lamina": {"nome": "Lâmina Ágil", "reino": "safira", "custo": 1, "ef": {"dano": 1, "vezes": 2}},
	"cutelo": {"nome": "Golpe de Cutelo", "reino": "safira", "custo": 2, "ef": {"dano": 3, "fura": 1}},
	"abordagem": {"nome": "Abordagem", "reino": "safira", "custo": 3, "ef": {"dano": 6, "descarta": 1}},
	"recompensa": {"nome": "Recompensa", "reino": "neutro", "custo": 1, "ef": {"compra": 2}},
	"bussola": {"nome": "Bússola de Calico", "reino": "neutro", "custo": 1, "ef": {"carga": 1, "compra": 1}},
}

const RIVAIS := [
	{"nome": "Patrulha do Bosque", "time": ["aiyra", "lucille", "nara"], "nivel": 0, "bg": "bg2"},
	{"nome": "Ordem do Sol", "time": ["estevao", "lira", "magnus"], "nivel": 1, "bg": "bg1"},
	{"nome": "Corte da Noite", "time": ["narakayi", "mugen", "bonsilf"], "nivel": 2, "bg": "bg3"},
]

const IC_COR := {"veneno": Color("a6f03c"), "espinho": Color("c8a05a"), "dano": Color("ff7a4a"), "golpe": Color("ffb03a"), "cura": Color("5df08f"), "escudo": Color("7fdcff"),
	"fura": Color("ff9a6a"), "carga": Color("ffe04a"), "compra": Color("f2ead2"), "rouba": Color("8fb4ff"), "descarta": Color("d39aff"),
	"gema": Color("4ab8ff"), "perde": Color("ff5a78"), "dreno": Color("ff6ab0"), "tras": Color("ff9a4a"),
	"entra": Color("ffe04a"), "apoia": Color("a9c4ff"), "vira": Color("ffffff")}

const SIMBOLOS := [["dano", "Dano na frente"], ["tras", "Dano atrás"], ["golpe", "Golpe do fim do turno"],
	["cura", "Cura"], ["escudo", "Escudo"], ["fura", "Ignora escudo"], ["dreno", "Causa dano e cura"], ["carga", "Carga"], ["gema", "Gema"],
	["compra", "Compra carta"], ["rouba", "Rouba carta"], ["descarta", "Inimigo perde carta"], ["perde", "Você perde vida"],
	["veneno", "Veneno: no começo do turno perde vida igual ao veneno, depois o veneno some"], ["espinho", "Devolve dano"],
	["apoia", "Vale enquanto está atrás"], ["entra", "Acontece ao entrar"]]

## Legendas curtas para palavras-chave que aparecem no texto de um heroi.
const LEGENDAS := {
	"veneno": "Veneno: no começo do turno, o herói perde vida igual ao veneno dele. Depois, todo o veneno some.",
}

## Legendas do heroi: uma para cada palavra-chave que ele usa no Apoio ou na Entrada.
static func legendas(id: String) -> Array:
	var a := []
	var d: Dictionary = HEROIS[id]
	var usados := []
	for x in d.ap: usados.append(x[0])
	usados.append(d.en[0])
	for k in usados:
		if LEGENDAS.has(k) and not a.has(LEGENDAS[k]): a.append(LEGENDAS[k])
	return a

static func entrada_v(id: String, cargas: int) -> int:
	return HEROIS[id].en[1][clampi(cargas, 0, 4)]

## Icones da entrada com N cargas: valor, sufixo e efeito extra.
static func entrada_ic(id: String, c: int) -> Array:
	var d: Array = HEROIS[id].en
	var a := [[d[0], str(entrada_v(id, c)) + (" " + d[2] if d.size() > 2 and d[2] != "" else "")]]
	for x in (d[3] if d.size() > 3 else []):   # extra fixo (texto) ou com um valor por carga (lista)
		a.append([x[0], str(x[1][clampi(c, 0, 4)]) if x[1] is Array else x[1]])
	return a

## Efeitos de uma carta como pares [icone, texto].
static func icones(id: String) -> Array:
	var e: Dictionary = CARTAS[id].ef
	var p := []
	if e.has("gema"): p.append(["gema", "+%d" % e.gema])
	if e.has("dano"): p.append(["fura" if e.has("fura") else "dano", ("%dx%d" % [e.dano, e.vezes]) if e.has("vezes") else str(e.dano)])
	if e.has("todos"): p.append(["tras", "%d cada" % e.todos])
	if e.has("tras"): p.append(["tras", str(e.tras)])
	if e.has("cura"): p.append(["cura", str(e.cura)])
	if e.has("escudo"): p.append(["escudo", str(e.escudo)])
	if e.has("compra"): p.append(["compra", str(e.compra)])
	if e.has("carga"): p.append(["carga", "+%d" % e.carga])
	if e.has("descarta"): p.append(["descarta", str(e.descarta)])
	if e.has("si"): p.append(["perde", "-%d" % e.si])
	return p

static func cor(id: String) -> Color:
	var r: String = HEROIS[id].reino if HEROIS.has(id) else CARTAS[id].reino
	return REINOS[r].cor

static func baralho(time: Array) -> Array:
	var d := []
	for h in time:
		for c in HEROIS[h].cartas:
			d.append(c); d.append(c)
	d.append("recompensa"); d.append("bussola")
	return d

static func texto(id: String) -> String:
	var e: Dictionary = CARTAS[id].ef
	var p := []
	if e.has("gema"): p.append("+%d gema agora" % e.gema)
	if e.has("dano"):
		var t := "%d de dano" % e.dano
		if e.has("vezes"): t = "%d de dano, %d vezes" % [e.dano, e.vezes]
		if e.has("todos"): t += " na frente e %d em cada um atrás" % e.todos
		if e.has("fura"): t += ", ignora escudo"
		p.append(t)
	if e.has("tras"): p.append(("%d no mais fraco de trás" if e.has("dano") else "%d de dano no mais fraco de trás") % e.tras)
	if e.has("cura"): p.append("Cura %d" % e.cura)
	if e.has("escudo"): p.append("Escudo %d" % e.escudo)
	if e.has("compra"): p.append("Compra %d" % e.compra)
	if e.has("carga"): p.append("+%d carga atrás" % e.carga)
	if e.has("descarta"): p.append("Inimigo perde %d carta" % e.descarta)
	if e.has("si"): p.append("Você perde %d" % e.si)
	return "\n".join(p)
