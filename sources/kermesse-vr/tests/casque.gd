extends Node
## Session OpenXR simulée : image des deux yeux dans chaque qualité
var app: Node
func _ready() -> void:
	app.xr.render_target_size_multiplier = 4.0; var q := 0
	await get_tree().create_timer(2).timeout
	for v: Array in [["billard", "bar", 2], ["molkky", "camping", 2]]:
		Sauve.d.quali = v[2]; app.demande_jeu(v[0], v[1]); await get_tree().create_timer(6).timeout; app.allege = 0; app.cad_t = -1e9; app.dec.leger(0); app.dec.regle_image(); await get_tree().create_timer(2).timeout
		for k in 4:
			await get_tree().process_frame; await RenderingServer.frame_post_draw
			var im := RenderingServer.texture_2d_layer_get(RenderingServer.viewport_get_texture(get_viewport().get_viewport_rid()), k % 2); im.convert(Image.FORMAT_RGB8); im.save_png("/tmp/ess/xs_%d_%d.png" % [q, k])
		q += 1
	get_tree().quit()
