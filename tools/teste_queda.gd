extends SceneTree
## Heroi que caiu nao pode voltar a mostrar o HP quando a previa de dano e apagada.
func _initialize() -> void:
	await process_frame
	var h = load("res://scripts/hero_view.gd").new("aiyra", 1, 0)
	root.add_child(h)
	await process_frame
	h.mostrar_previa(0); h.set_hp(0); h.cair()
	await create_timer(0.5).timeout
	h.mostrar_previa(h.hp)
	var a: float = h.l_hp.modulate.a
	await create_timer(0.9).timeout
	var ok: bool = a < 0.01 and not h.is_visible_in_tree()
	print("queda: ", "OK" if ok else "FALHOU: HP solto na mesa", " (hp visivel=", a, ", heroi visivel=", h.is_visible_in_tree(), ")")
	quit(0 if ok else 1)
