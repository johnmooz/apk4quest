extends Node
## Fait jouer une partie entière par l'ordinateur et prend des photos. --jeu --lieu --n=photos --pas=s --moi=1 (ordi à ma place)
var app: Node; var a := {}
func _ready() -> void:
	await get_tree().create_timer(.2).timeout
	Sauve.d.opts = {}; Sauve.d.decor = {}
	for id: String in (a.jeu as String).split(","): await joue(id)
	get_tree().quit()
func joue(id: String) -> void:
	var l: String = a.get("lieu", "jardin")
	if not l in Cat.lieux(id): l = "jardin"
	for q: String in (a.get("opts", "") as String).split(",", false): var z := q.split("="); Sauve.met_opt(id, z[0], int(z[1]))
	app.reseau = false; app.demande_jeu(id, l); await get_tree().create_timer(.8).timeout
	var g: Jeu = app.jeu; var t0 := g.t
	if g == null: print("ECHEC ", id); return
	if a.has("moi"): g.j[g.moi].ordi = true
	var nb := int(a.get("n", 4)); var pas := float(a.get("pas", 5)); var vue: String = a.get("vue", "")
	for k in nb:
		RenderingServer.render_loop_enabled = false; await get_tree().create_timer(pas).timeout
		if vue != "": var v := vue.split(","); app.cam.global_position = Vector3(float(v[0]), float(v[1]), float(v[2])); app.cam.look_at(Vector3(float(v[3]), float(v[4]), float(v[5])))
		RenderingServer.render_loop_enabled = true; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/tmp/ess/%s_%d.png" % [id, k])
	if a.has("fin"):
		RenderingServer.render_loop_enabled = false; Engine.time_scale = float(a.get("vite", 1)); var t := 0.0
		while not g.fini and t < float(a.fin): await get_tree().create_timer(1).timeout; t += 1
		print(id, " fini=", g.fini, " après ", t, " s  ", g.get("pts"), g.get("sc"))
	print(id, " ok appels ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " tri ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
