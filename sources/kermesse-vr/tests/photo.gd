extends Node
## Photos de groupe : --script=photo --nom=x --lieu=foire --vue=cx,cy,cz,tx,ty,tz --fov=60 --gens=x,z,angle,couleur,chapeau,pose;…
var app: Node; var a := {}
func _ready() -> void:
	await get_tree().create_timer(.3).timeout
	app.ferme_ui(); app._vide(); app.set_process(false); var d := Decor.new(); app.dec = d; app.add_child(d); d.monte(a.get("lieu", "foire"), Rect2(-3, -6, 6, 9), 0, true)
	for m in app.mains:
		m.visible = false
		if m.gant:
			m.gant.visible = false
	var k := 0
	for g: String in (a.gens as String).split(";", false):
		var v := g.split_floats(","); var av := Avatar.new({"nom": "", "coul": int(v[3]), "chap": int(v[4]), "slot": k}); app.add_child(av); av.scale = Vector3.ONE; var B := Basis(Vector3.UP, v[2]); var o := Vector3(v[0], 0, v[1]); var h := 1.60 + .05 * (k % 3); var L: Array = [[Vector3(-.26, 1.0, -.22), Vector3(.30, 1.02, -.20)], [Vector3(-.40, 1.72, -.10), Vector3(.27, .98, -.15)], [Vector3(-.36, 1.78, -.08), Vector3(.36, 1.80, -.08)], [Vector3(-.2, 1.05, -.3), Vector3(.22, 1.25, -.42)]][int(v[5])]; var ha := Quaternion(B * Basis(Vector3.RIGHT, PI / 2 - .2)); var ba := Quaternion(B * Basis(Vector3.RIGHT, -.6))
		av.recoit([o + Vector3(0, h, 0), Quaternion(B * Basis(Vector3.RIGHT, -.06)), o + B * L[0], ha if L[0].y > 1.5 else ba, o + B * L[1], ha if L[1].y > 1.5 else ba]); av.nom.visible = false; k += 1
	var c := Camera3D.new(); app.add_child(c); var w := (a.vue as String).split_floats(","); c.fov = float(a.get("fov", 50)); c.position = Vector3(w[0], w[1], w[2]); c.look_at(Vector3(w[3], w[4], w[5])); c.make_current(); app.cam.current = false; c.current = true
	for z in 6: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/ess/%s.png" % a.get("nom", "photo")); get_tree().quit()
