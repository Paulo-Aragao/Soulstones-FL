class_name Mesa
extends RefCounted
## Formato da tela e lugar de cada coisa no duelo. As regras nunca leem este arquivo.
## Posicao nova do duelo: criar a chave em EM_PE e em DEITADA.
## Listas com dois valores seguem o lado: 0 = jogador, 1 = rival.
const TAM_PE := Vector2(1080, 1920)
const TAM_DEITADA := Vector2(1920, 1080)

## Formato em uso agora. So main.gd muda.
static var deitada := false

const EM_PE := {
	"centro": Vector2(540, 800),            # carta jogada, faixas e origem das magias
	"frente": [Vector2(540, 1085), Vector2(540, 515)],
	"banco": [[Vector2(158, 1146), Vector2(922, 1146)], [Vector2(158, 424), Vector2(922, 424)]],
	"fora": [Vector2(540, 2300), Vector2(540, -500)],      # de onde os herois chegam
	"e_frente": 0.95, "e_banco": 0.7,
	"rumo": Vector2(0, -1),                 # do jogador para o rival
	"entra_txt": [-330.0, 330.0],           # altura do aviso "FULANO ENTRA!"
	# mao do jogador
	"deck": Vector2(1010, 1660), "mao": Vector2(540, 1752), "mao_larg": 828.0, "mao_passo": 207.0,
	"mao_curva": 5.0, "mao_esc": 0.86,
	"lupa_y": 1585.0, "lupa_x": Vector2(225, 855), "lupa_esc": 1.5,
	"linha": 1440.0,                        # soltar a carta acima daqui joga
	"sobe": 1250.0,                         # abaixo daqui o mouse escolhe carta
	"perdida": Vector2(-200, 1500),
	"r_mao": Rect2(110, 1556, 860, 370),
	# mao do rival
	"mao_ini": Vector2(800, 96), "deck_ini": Vector2(990, 90),
	# painel
	"pausa": Rect2(24, 24, 96, 96), "nome": Rect2(140, 22, 700, 60), "nome_dir": false,
	"gema": [Vector2(66, 1478), Vector2(172, 112)], "gema_passo": [74.0, 50.0], "gema_larg": [370.0, 250.0], "gema_tam": [72.0, 46.0],
	"r_gemas": Rect2(28, 1438, 420, 80),
	"dica": Rect2(40, 1376, 640, 50), "atacar": Rect2(692, 1424, 364, 104),
	# avisos
	"chip": Vector2(150, 744), "toast": Rect2(90, 772, 900, 76), "fixa": Rect2(0, 850, 1080, 100), "combo": Vector2(860, 800),
	# janelas
	"detalhe": Vector2(50, 560),
	"menu": Rect2(140, 340, 800, 1206), "menu_op": Vector2(0, 160), "menu_bt": [Vector2(150, 816), Vector2(150, 936), Vector2(150, 1056)],
	"simbolos": Rect2(40, 330, 1000, 1220), "simb_col": 2,
	# aulas: lugares possiveis do cartao
	"aula": [Vector2(70, 1000), Vector2(70, 110)],
	# resultado
	"res_tit": 430.0, "res_sub": 610.0, "res_heroi": Vector2(540, 950), "res_passo": 330.0,
	"res_bt": [Rect2(190, 1290, 700, 130), Rect2(190, 1440, 700, 110), Rect2(190, 1570, 700, 100)],
}

const DEITADA := {
	"centro": Vector2(960, 415),
	"frente": [Vector2(560, 420), Vector2(1360, 420)],
	"banco": [[Vector2(160, 201), Vector2(160, 640)], [Vector2(1760, 201), Vector2(1760, 640)]],
	"fora": [Vector2(-500, 440), Vector2(2420, 440)],
	"e_frente": 0.95, "e_banco": 0.6,
	"rumo": Vector2(1, 0),
	"entra_txt": [-270.0, -270.0],
	"deck": Vector2(1500, 1000), "mao": Vector2(960, 925), "mao_larg": 856.0, "mao_passo": 184.0,
	"mao_curva": 4.0, "mao_esc": 0.765,
	"lupa_y": 860.0, "lupa_x": Vector2(520, 1330), "lupa_esc": 1.1,
	"linha": 740.0,
	"sobe": 640.0,
	"perdida": Vector2(960, 1300),
	"r_mao": Rect2(420, 765, 1080, 310),
	"mao_ini": Vector2(1000, 48), "deck_ini": Vector2(860, 40),
	"pausa": Rect2(330, 16, 84, 84), "nome": Rect2(1205, 6, 385, 56), "nome_dir": true,
	"gema": [Vector2(62, 980), Vector2(1330, 92)], "gema_passo": [74.0, 46.0], "gema_larg": [330.0, 250.0], "gema_tam": [72.0, 44.0],
	"r_gemas": Rect2(20, 938, 400, 84),
	"dica": Rect2(20, 890, 400, 44), "atacar": Rect2(1536, 928, 364, 104),
	"chip": Vector2(570, 16), "toast": Rect2(560, 706, 800, 66), "fixa": Rect2(250, 390, 800, 100), "combo": Vector2(960, 130),
	"detalhe": Vector2(470, 190),
	"menu": Rect2(260, 130, 1400, 820), "menu_op": Vector2(0, 160), "menu_bt": [Vector2(820, 160), Vector2(820, 286), Vector2(820, 412)],
	"simbolos": Rect2(160, 90, 1600, 900), "simb_col": 3,
	"aula": [Vector2(950, 190), Vector2(30, 190), Vector2(490, 570)],
	"res_tit": 60.0, "res_sub": 220.0, "res_heroi": Vector2(960, 540), "res_passo": 360.0,
	"res_bt": [Rect2(660, 850, 600, 130), Rect2(1290, 860, 460, 110), Rect2(170, 860, 460, 110)],
}

static func tam() -> Vector2:
	return TAM_DEITADA if deitada else TAM_PE

static func meio() -> Vector2:
	return tam() / 2.0

static func v(chave: String) -> Variant:
	return (DEITADA if deitada else EM_PE)[chave]

## Direcao de quem ataca ate o outro lado da mesa.
static func rumo(lado: int) -> Vector2:
	var d: Vector2 = v("rumo")
	return d if lado == 0 else -d

## Lugar do cartao de aula. Em pe: na metade oposta ao destaque. Deitada: onde cobre menos; empate, o primeiro.
static func lugar_aula(alvos: Array, cartao: Vector2) -> Vector2:
	if not deitada:
		var soma := 0.0
		for a: Rect2 in alvos: soma += a.get_center().y
		var y := soma / alvos.size() if alvos.size() > 0 else meio().y
		return v("aula")[0 if y < meio().y else 1]
	var melhor := Vector2.ZERO
	var menor := INF
	for p: Vector2 in v("aula"):
		var coberto := 0.0
		for a: Rect2 in alvos: coberto += Rect2(p, cartao).intersection(a).get_area()
		if coberto < menor: menor = coberto; melhor = p
	return melhor
