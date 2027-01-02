extends Node
## Photos des lieux comme dans le casque : --vues=jeu|lieu|x,y,z,cx,cy,cz|qualité;…
var app: Node; var a := {}
func _ready() -> void:
	RenderingServer.render_loop_enabled = false; await get_tree().create_timer(.3).timeout; Sauve.d.opts = {}
	for v: String in (a.vues as String).split(";"):
		var q := v.split("|"); Sauve.d.quali = int(q[3]); app.demande_jeu(q[0], q[1])
		for k in 150: await get_tree().process_frame
		var c := q[2].split_floats(","); app.cam.top_level = true; app.cam.global_position = Vector3(c[0], c[1], c[2]); app.cam.look_at(Vector3(c[3], c[4], c[5])); app.dec.regle_image(); RenderingServer.render_loop_enabled = true
		for k in 12: await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/tmp/ess/l_%s_%s.png" % [q[1], q[3]]); print("VUE ", q[0], " ", q[1], " q", q[3], " tri ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), " appels ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)); RenderingServer.render_loop_enabled = false
	get_tree().quit()
