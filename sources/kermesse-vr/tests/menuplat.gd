extends Node
## Menus sur écran plat, avec de vrais évènements de souris
var app: Node; var a := {}
func im(n := 1) -> void:
	for k in n: await get_tree().process_frame
func cherche(n: Node, tx: String) -> Control:
	if n.is_queued_for_deletion(): return null
	if n is Button and n.text == tx: return n
	if n is Label and n.text == tx and n.get_parent() is Button: return n.get_parent()
	for c in n.get_children():
		var r := cherche(c, tx)
		if r: return r
	return null
func clic(tx: String) -> void:
	await im(20); var b := cherche(app.ui.rac, tx)
	if not b: print("BOUTON ABSENT ", tx, " page ", app.ui.page); return
	var p: Vector2 = (b.global_position + b.size * b.scale / 2) / Vector2(1280, 800) * app.plat.ecr_r.size + app.plat.ecr_r.position; var mo := InputEventMouseMotion.new(); mo.position = p; mo.global_position = p; Input.parse_input_event(mo); await im(2)
	for q: bool in [true, false]: var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = q; e.position = p; e.global_position = p; Input.parse_input_event(e); await im(2)
	await im(4)
func ph(n: String) -> void:
	await im(24); RenderingServer.render_loop_enabled = true
	for k in 3: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/ess/pl_%s.png" % n); RenderingServer.render_loop_enabled = false
func _ready() -> void:
	RenderingServer.render_loop_enabled = false; await get_tree().create_timer(.4).timeout; Sauve.d.opts = {}; Sauve.d.decor = {}; app.accueil(); await ph("accueil"); await clic("Réglages"); await ph("reglages"); await clic("Retour"); await clic("Jouer seul"); await ph("jeux"); await clic("Suivant"); await ph("jeux2"); await clic("Suivant"); await ph("jeux3"); await clic("Fête foraine"); await ph("genre"); await clic("Machine à pince"); await ph("fiche"); await clic("Fête foraine"); await clic("Jouer"); await im(60); await ph("charge"); await im(300)
	var e := InputEventKey.new(); e.keycode = KEY_ESCAPE; e.physical_keycode = KEY_ESCAPE; e.pressed = true; Input.parse_input_event(e); await im(10); await ph("pause"); await clic("Reprendre"); print("reprise, page ouverte : ", app.ui_ouverte, " jeu : ", app.jeu.id if app.jeu else "aucun"); get_tree().quit()
