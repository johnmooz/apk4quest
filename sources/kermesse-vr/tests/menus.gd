extends Node
var app: Node; var a := {}
func clic(tx: String) -> void:
	var b := cherche(app.ui.rac, tx)
	if not b: print("BOUTON ABSENT ", tx, " page ", app.ui.page); return
	var p := b.global_position + b.size / 2; app.main_ui = 1; var w: Vector3 = app.pan.global_transform * Vector3((p.x / 1280 - .5) * app.LP, (.5 - p.y / 800) * app.HP, 0); var m: Main = app.mains[1]; var o: Vector3 = app.cam.global_position + Vector3(.2, -.3, -.2); var z := (o - w).normalized(); var x := Vector3.UP.cross(z).normalized(); m.global_position = o; m.vise = Transform3D(Basis(x, z.cross(x), z), o)
	for k in 3: await get_tree().process_frame
	m.gach = 1
	await get_tree().process_frame
	await get_tree().process_frame
	m.gach = 0
	for k in 6:
		await get_tree().process_frame
func cherche(n: Node, tx: String) -> Control:
	if n.is_queued_for_deletion(): return null
	if n is Button and n.text == tx: return n
	if n is Label and n.text == tx and n.get_parent() is Button: return n.get_parent()
	for c in n.get_children():
		var r := cherche(c, tx)
		if r: return r
	return null
func ph(n: String) -> void:
	RenderingServer.render_loop_enabled = true
	for k in 3:
		await RenderingServer.frame_post_draw
	app.ui.get_texture().get_image().save_png("/tmp/ess/ui_%s.png" % n); get_viewport().get_texture().get_image().save_png("/tmp/ess/vue_%s.png" % n); RenderingServer.render_loop_enabled = false
func _ready() -> void:
	await get_tree().create_timer(.3).timeout; Sauve.d.nom = ""; Sauve.d.opts = {}; app.hall(); await get_tree().create_timer(.4).timeout
	await clic("Effacer"); await clic("J"); await ph("nom"); await clic("Paille"); await clic("Valider"); await ph("accueil"); await clic("Réglages"); await ph("reglages"); await clic("Retour"); await clic("Rejoindre"); await clic("1"); await clic("4"); await ph("code"); await clic("Retour"); await clic("Jouer seul"); await ph("jeux"); await clic("Bowling"); await ph("fiche"); await clic("Oui"); await clic("Le bistrot"); await clic("Marbrée"); await ph("fiche2"); await clic("Retour"); await clic("Arène"); await ph("fiche3"); await clic("Jouer"); await get_tree().create_timer(6).timeout; app.ui.montre("pause"); app.ouvre_ui(); await ph("pause"); await clic("Quitter la partie"); await get_tree().create_timer(1.5).timeout; await ph("retour"); print("page ", app.ui.page, " reste ", app.jeu)
	Sauve.record("basket|60 s, fixe, moyen", "Jonathan", 24); Sauve.record("arc|10 m, fixes, 9 flèches", "Jonathan", 81); app.ui.montre("records"); await ph("records"); app.salon = [app.fiche_moi(), {"id": 5, "nom": "Lulu", "coul": 4, "chap": 1}]; app.reseau = true; Net.hote = true; Net.code = "14827"; app.ui.montre("salon"); await ph("salon"); app.ui.montre("resultats", {"titre": "Tu as gagné !", "rec": true, "l": [{"rang": 1, "nom": "Jonathan", "tx": "13 points"}, {"rang": 2, "nom": "Lulu", "tx": "9 points"}]}); await ph("res"); get_tree().quit()
