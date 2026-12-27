extends "res://tests/robot.gd"
func _ready() -> void:
	Engine.max_fps = 60; await get_tree().create_timer(.3).timeout; Sauve.d.opts = {}; Sauve.d.nom = a.nom; d = app.main_forte(); gg = app.main_faible(); app.salon = [app.fiche_moi()]
	var T := float(a.get("fin", 40)); var fc := "/tmp/code"
	if a.has("hote"):
		app.heberge()
		while Net.etat != "ok":
			await im()
		var f := FileAccess.open(fc, FileAccess.WRITE); f.store_string(Net.code); f.close(); print("H code ", Net.code)
		while app.salon.size() < int(a.hote): await im()
		print("H salon ", app.salon.map(func(q: Dictionary) -> String: return q.nom)); await get_tree().create_timer(1).timeout
		for id: String in (a.jeu as String).split(","):
			app.annonce_sel(id); await get_tree().create_timer(1.0).timeout; app.demande_jeu(id, "jardin"); await get_tree().create_timer(1.0).timeout; g = app.jeu; await boucle(T); print("H ", id, " fini=", g.fini, " ", g.get("pts") if g.get("pts") else g.get("sc")); await get_tree().create_timer(3.2).timeout; app.retour_salon(); await get_tree().create_timer(2.0).timeout
		app.quitte_reseau(); await get_tree().create_timer(.5).timeout; get_tree().quit()
	else:
		while not FileAccess.file_exists(fc): await get_tree().create_timer(.2).timeout
		app.rejoint(FileAccess.get_file_as_string(fc)); var der: Jeu = null
		while app.reseau or app.ui.page != "message":
			await im()
			if app.jeu and app.jeu != der and app.jeu.lance:
				der = app.jeu
				g = der
				await boucle(T + 30)
				if is_instance_valid(g):
					print("  ", a.nom, " ", g.id, " fini=", g.fini, " ", g.get("pts") if g.get("pts") else g.get("sc"), " moi=", g.moi, " av=", g.j.map(func(q: Dictionary) -> bool: return q.has("av") and q.av.visible))
		print("  ", a.nom, " page ", app.ui.page, " salon ", app.salon.size()); get_tree().quit()
func boucle(T: float) -> void:
	tps = 0; occ = false; var gj := g; var t0 := Time.get_ticks_msec()
	var tl := 0
	while is_instance_valid(gj) and app.jeu == gj and not gj.fini and Time.get_ticks_msec() - t0 < T * 1000:
		await im()
		var tt := int((Time.get_ticks_msec() - t0) / 10000)
		if tt != tl and is_instance_valid(gj): tl = tt; print(int(Time.get_unix_time_from_system()) % 10000, " ", a.nom, " ", gj.id, " ", gj.get("pts") if gj.get("pts") else gj.get("sc"), " c=", gj.get("courant"), " ph=", gj.get("ph"))
		if is_instance_valid(gj) and gj.lance and not occ and gj.moi >= 0 and has_method("j_" + gj.id): occ = true; await call("j_" + gj.id); occ = false
