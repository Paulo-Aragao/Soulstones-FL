class_name CanalWeb
extends Canal
## Conexao direta entre navegadores. O trabalho e a janela de convite ficam em scripts/rede.js.
var js: JavaScriptObject

static func existe() -> bool:
	return OS.has_feature("web")

## Sala (#SALA + 5 letras) ou convite manual (#SSC...) que veio no link da pagina, ou "". Sai do endereco para nao valer de novo ao recarregar.
static func convite_do_link() -> String:
	if not existe(): return ""
	var h: Variant = JavaScriptBridge.eval("(function(){var h=location.hash.slice(1);if(h.indexOf('SSC')!==0&&!/^SALA[A-Za-z]{5}$/.test(h))return '';history.replaceState(null,'',location.pathname+location.search);return h})()", true)
	return h if h is String else ""

func abrir(convite: String) -> void:
	JavaScriptBridge.eval(FileAccess.get_file_as_string("res://scripts/rede.js"), true)
	js = JavaScriptBridge.get_interface("soulRede")
	js.fonte(Marshalls.raw_to_base64((UI.titulo() as FontFile).data))
	js.abrir(convite)

func _process(_dt: float) -> void:
	if not js: return
	var t: Variant = js.tira()
	if not t is String or t == "": return
	for x in JSON.parse_string(t):
		match x.e:
			"aberto": aberto.emit()
			"msg": recebeu.emit(x.d)
			"caiu": caiu.emit(x.d)
			"instavel": instavel.emit(true)
			"voltou": instavel.emit(false)
			"cancelou": cancelou.emit()

func enviar(texto: String) -> void:
	if js: js.enviar(texto)

func fechar() -> void:
	if js: js.fechar()
	js = null
