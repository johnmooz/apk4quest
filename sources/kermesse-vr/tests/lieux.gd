extends Node
var app: Node; var a := {}
func _ready() -> void:
	await get_tree().create_timer(.3).timeout
	app.ferme_ui()
	for l: String in (a.get("lieu", ",".join(Decor.ORDRE)) as String).split(","):
		app._vide(); app.set_process(false); var d := Decor.new(); app.dec = d; app.add_child(d); var t := Time.get_ticks_msec(); d.monte(l, Rect2(-3, -10, 6, 13), 0, true); print(l, " ", Time.get_ticks_msec() - t, " ms")
		app.placer(Vector3(0, 0, 3.4), 0)
		for v: int in (3 if a.has("tour") else 1):
			app.placer(Vector3(0, 0, 3.4) if v == 0 else Vector3(0, 0, -3), v * 2.09); RenderingServer.render_loop_enabled = false; await get_tree().create_timer(.5).timeout; RenderingServer.render_loop_enabled = true; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw
			var nm := "lieu_" + l + ("_%d" % v if v else ""); get_viewport().get_texture().get_image().save_png("/tmp/ess/" + nm + ".png")
			if v == 0: print("   appels ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " tri ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	get_tree().quit()
