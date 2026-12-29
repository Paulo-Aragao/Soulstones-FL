class_name Canal
extends Node
## Fio entre os dois jogadores. Esta versao liga dois canais no mesmo programa e serve aos testes.
## A do navegador e CanalWeb. Quem usa: Pvp.
signal aberto
signal recebeu(texto: String)
signal caiu(motivo: String)          # "saiu" ou "conexao"
signal instavel(sim: bool)
signal cancelou
var par: Canal

func enviar(texto: String) -> void:
	if par: par.recebeu.emit(texto)

func fechar() -> void:
	if par: par.caiu.emit("saiu")
	par = null
