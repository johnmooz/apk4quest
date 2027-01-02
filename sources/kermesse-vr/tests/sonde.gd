extends Node
## Fabrique les images de reflets du bar et de la salle néon (tex/refl_*.jpg) : six vues, puis un panorama
var app: Node; var a := {}
func _ready() -> void:
	# rendu coupé pendant les attentes : demande --fixed-fps
	RenderingServer.render_loop_enabled = false; await get_tree().create_timer(.3).timeout; Sauve.d.opts = {}; Sauve.d.quali = 0
	for lieu: String in ["bar", "neon"]:
		app.demande_jeu("billard", lieu); await get_tree().create_timer(4).timeout; RenderingServer.render_loop_enabled = true
		for n in app.get_children():
			if n is Node3D and n != app.dec and n != app.rig:
				n.visible = false
		for m: Node3D in app.mains: m.visible = false
		var sv := SubViewport.new(); sv.size = Vector2i(512, 512); sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS; app.add_child(sv); var c := Camera3D.new(); c.fov = 90; c.near = .05; c.cull_mask = 1; sv.add_child(c); c.make_current()
		var p: Vector2 = app.dec.piece.get_center(); var B := [Basis.looking_at(Vector3.RIGHT), Basis.looking_at(Vector3.LEFT), Basis.looking_at(Vector3.UP, Vector3.BACK), Basis.looking_at(Vector3.DOWN, Vector3.FORWARD), Basis.looking_at(Vector3.BACK), Basis.looking_at(Vector3.FORWARD)]; var V: Array[Image] = []
		for b: Basis in B:
			c.global_transform = Transform3D(b, Vector3(p.x, 1.7, p.y))
			for k in 4: await RenderingServer.frame_post_draw
			V.append(sv.get_texture().get_image())
		RenderingServer.render_loop_enabled = false; var W := 1024; var H := 512; var im := Image.create(W, H, false, Image.FORMAT_RGB8)
		for y in H:
			for x in W:
				var te := (y + .5) / H * PI; var ph := ((x + .5) / W - .5) * TAU; var d := Vector3(sin(ph) * sin(te), cos(te), -cos(ph) * sin(te)); var q := d.abs(); var f := 0
				if q.x >= q.y and q.x >= q.z: f = 0 if d.x > 0 else 1
				elif q.y >= q.z: f = 2 if d.y > 0 else 3
				else: f = 4 if d.z > 0 else 5
				var l: Vector3 = B[f].inverse() * d; im.set_pixel(x, y, V[f].get_pixel(clampi(int((l.x / -l.z * .5 + .5) * 512), 0, 511), clampi(int((-l.y / -l.z * .5 + .5) * 512), 0, 511)))
		im.save_jpg("res://tex/refl_%s.jpg" % lieu, .92); im.save_jpg("/tmp/ess/refl_%s.jpg" % lieu, .9); sv.queue_free(); print("REFL ", lieu, " moyenne ")
	get_tree().quit()
