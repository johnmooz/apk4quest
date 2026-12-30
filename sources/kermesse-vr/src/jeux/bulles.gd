extends JeuScore
var bu: Array = []; var proch := 0.0; var mb: Array = []; var der_c := -1; var combo := 0; var av := {}
func zone() -> Rect2: esp = 2.8; var w := maxf(4.4, n() * esp + .8); return Rect2(-w / 2, -4, w, 6)
func prepare() -> void:
	duree = [45.0, 60.0, 90.0][o.t]; rec = "%d s, %s" % [duree, ["calme", "normal", "fou"][o.vit]]; var f := Forme.new()
	for i in n(): # machine à bulles
		var x := x_de(i); var c := coul(i); f.bloc(Vector3(x, .28, -1.5), Vector3(1.6, .56, .5), c, "laque", .06); f.bloc(Vector3(x, .58, -1.5), Vector3(1.66, .06, .56), Kit.CR, "laque", .02); f.anneau(Vector3(x, .012, -.1), .62, .02, c, "laque", Basis.IDENTITY, 36, 5)
		for k in 4: f.tour([Vector2(.05, 0), Vector2(.05, .08), Vector2(.12, .2), Vector2(.13, .22), Vector2(.10, .21), Vector2(.0, .12)], Vector3(x - .6 + k * .4, .6, -1.5), Color(1, .8, .3), "or", 20)
		for k in 6: f.sphere(Vector3(x - .65 + k * .26, .28, -1.245), .045, Cat.coul([0, 2, 3, 5, 6, 7][k]), "laque", 12)
	visuel(f)
	for k in 6:
		var m := SphereMesh.new()
		m.radius = 1
		m.height = 2
		m.radial_segments = 28
		m.rings = 14
		var s := StandardMaterial3D.new()
		var c: Color = [Color(1, .25, .3), Color(.2, .55, 1), Color(.25, .85, .4), Color(1, .75, .15), Color(1, .86, .3), Color(.12, .1, .16)][k]
		s.albedo_color = Color(c, .42 if k < 4 else .85)
		s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		s.roughness = .04
		s.metallic_specular = .9
		s.rim_enabled = true
		s.rim = 1.0
		s.rim_tint = .3
		s.emission_enabled = true
		s.emission = c
		s.emission_energy_multiplier = .25 if k < 5 else .0
		if k == 4:
			s.metallic = .6
		m.material = s; mb.append(m)
	tab = Tableau.new(1.1, .8); add_child(tab); tab.position = Vector3(-zone().size.x / 2 - .1, 1.7, -2.2); tab.rotation.y = .6; _init_score(); montre()
func joue(dt: float) -> void:
	proch -= dt; var nv: float = [.7, 1.0, 1.5][o.vit] * (1 + (1 - reste / duree) * .6)
	if proch < 0 and bu.size() < 22:
		proch = randf_range(.18, .5) / nv; var r := randf(); var ty := 4 if r < .05 else 5 if r < .17 else randi() % 4; var m := MeshInstance3D.new(); m.mesh = mb[ty]; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); var x0 := x_de(moi) - .6 + (randi() % 4) * .4; bu.append({"n": m, "ty": ty, "r": randf_range(.075, .13) if ty != 4 else .07, "p": Vector3(x0, .8, -1.5), "c": Vector3(x_de(moi) + randf_range(-.75, .75), 0, randf_range(-.75, -.45)), "v": randf_range(.28, .5) * nv, "ph": randf() * 6, "e": 0.0})
	for q: Dictionary in bu.duplicate():
		q.e = minf(q.e + dt * 3, 1); q.p.y += q.v * dt; q.p.x = lerpf(q.p.x, q.c.x + sin(t * 1.3 + q.ph) * .10, dt * .9); q.p.z = lerpf(q.p.z, q.c.z, dt * 1.1); q.n.position = q.p; var g := sin(t * 5 + q.ph) * .05; q.n.scale = Vector3(1 + g, 1 - g, 1 + g) * q.r * q.e
		if q.p.y > 2.5: bu.erase(q); q.n.queue_free()
	var ray := app.plat != null
	for k in 2:
		var m: Main = app.mains[k]; var b := m.global_transform * Vector3(0, 0, -.07); var a: Vector3 = av.get(k, b); av[k] = b; var ray_ok: bool = ray and app.plat.tir_d and m == app.main_forte()
		for q: Dictionary in bu.duplicate():
			var ok := false
			if ray:
				if ray_ok:
					var r: Array = app.plat.rayon()
					ok = ((q.p as Vector3) - (r[0] as Vector3)).cross(r[1]).length() < q.r + .02
			else: ok = Geometry3D.get_closest_point_to_segment(q.p, a, b).distance_to(q.p) < q.r + .05
			if ok and q.e > .5: _eclate(q, m)
func _eclate(q: Dictionary, m: Main) -> void:
	bu.erase(q); q.n.queue_free(); m.vibre(.4, .03); eclats(q.p, mb[q.ty].material.albedo_color, 12, 1.8, .02, 3)
	if q.ty == 5: combo = 0; der_c = -1; marque(-4, q.p, "Encre ! -4"); Son.joue("erreur", .7); return
	if q.ty == 4: marque(6, q.p, "Dorée ! +6"); Son.joue("piece", .8); return
	combo = combo + 1 if q.ty == der_c else 1; der_c = q.ty; var pt := mini(combo, 6); marque(pt, q.p, "+%d" % pt if combo < 3 else "Même couleur ×%d ! +%d" % [combo, pt]); Son.ici("couic", q.p, .5, 1.1 + combo * .12)
func plat() -> Dictionary: return {"m": "plan", "cam": Vector3(0, 1.5, .55), "pitch": -.02, "fov": 56.0, "suit": .04}
func main_plat(pl: Plat, _dt: float) -> void: var c: Vector3 = pl.rayon()[0] + pl.rayon()[1] * 1.0; var o0: Vector3 = app.cam.global_transform * Vector3(.18, -.36, -.35); pl.tient(app.main_forte(), o0.lerp(c, .55 if pl.tir_d else .25), c - o0); app.main_faible().gant.visible = false
