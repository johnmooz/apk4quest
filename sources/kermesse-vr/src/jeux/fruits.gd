extends JeuScore
var lames: Array = []; var fr: Array = []; var mor: Array = []; var proch := 1.0; var tr_av := {}; var gel := 0.0; var types := [["Pastèque", .105, Color(.16, .45, .18), Color(.90, .20, .20)], ["Orange", .058, Color(.96, .52, .10), Color(1, .68, .25)], ["Pomme", .055, Color(.80, .13, .12), Color(.97, .93, .76)], ["Citron", .048, Color(.97, .85, .18), Color(1, .95, .55)], ["Kiwi", .045, Color(.45, .33, .18), Color(.52, .75, .20)], ["Coco", .072, Color(.36, .23, .14), Color(.98, .97, .93)], ["Prune", .046, Color(.38, .14, .42), Color(.95, .70, .35)]]; var ent: Array = []; var dem: Array = []; var bombe: Mesh; const LL := .85
func zone() -> Rect2: esp = 2.6; var w := maxf(4.0, n() * esp + .6); return Rect2(-w / 2, -4, w, 6)
func prepare() -> void:
	duree = [60.0, 90.0, 120.0][o.t]; rec = "%d s, %s" % [duree, ["calme", "normal", "fou"][o.vit]]; var f := Forme.new()
	for i in n():
		var x := x_de(i)
		f.anneau(Vector3(x, .015, 0), .7, .02, coul(i), "laque", Basis.IDENTITY, 36, 5)
		for k in 3:
			f.pousse(Forme.pl(Vector3(x + (k - 1) * .7, 0, -1.5)))
			f.tour([Vector2(.17, 0), Vector2(.22, .15), Vector2(.23, .3), Vector2(.21, .42), Vector2(.18, .42), Vector2(.17, .1), Vector2(0, .1)], Vector3.ZERO, Color(.56, .38, .24), "bois", 16)
			f.cyl(Vector3(0, .12, 0), .222, .226, .03, Color(.3, .3, .32), "acier", Basis.IDENTITY, 16, false)
			f.cyl(Vector3(0, .34, 0), .228, .222, .03, Color(.3, .3, .32), "acier", Basis.IDENTITY, 16, false)
			f.retire()
	visuel(f)
	for q: Array in types: ent.append(_fruit(q, false)); dem.append(_fruit(q, true))
	f = Forme.new(); f.sphere(Vector3.ZERO, .075, Color(.12, .12, .14), "laque", 18); f.cyl(Vector3(0, .078, 0), .022, .022, .025, Color(.35, .35, .38), "acier"); f.baton(Vector3(0, .09, 0), Vector3(.03, .13, 0), .005, Color(.8, .7, .5), "tissu", 6); f.sphere(Vector3(.032, .135, 0), .013, Color(1, .6, .2), "lum", 8); f.anneau(Vector3.ZERO, .076, .006, Color(.9, .2, .15), "laque", Basis.IDENTITY, 28, 5); bombe = f.maillage()
	if moi >= 0:
		for m: Main in app.mains:
			f = Forme.new(); var c := coul(moi); f.cyl(Vector3(0, 0, .02), .014, .016, .20, Color(.13, .12, .14), "tissu", Forme.rot(PI / 2), 12)
			for k in 5: f.anneau(Vector3(0, 0, -.05 + k * .035), .0155, .003, c, "tissu", Forme.rot(PI / 2), 14, 5)
			f.cyl(Vector3(0, 0, -.085), .038, .038, .008, Color(.92, .72, .28), "or", Forme.rot(PI / 2), 20); f.plaque(PackedVector2Array([Vector2(.09, .013), Vector2(LL * .7, .022), Vector2(LL, .055), Vector2(LL * .72, .0), Vector2(.09, -.013)]), .004, Vector3.ZERO, Color(.90, .93, .97), "chrome", Forme.rot(0, PI / 2)); f.plaque(PackedVector2Array([Vector2(.09, -.008), Vector2(LL * .7, .004), Vector2(LL * .97, .048), Vector2(LL * .72, .0), Vector2(.09, -.0135)]), .0055, Vector3.ZERO, c.lightened(.3), "lum", Forme.rot(0, PI / 2)); var v := f.noeud(); add_child(v); lames.append(v)
	tab = Tableau.new(); add_child(tab); tab.position = Vector3(-zone().size.x / 2 - .1, 1.8, -3); tab.rotation.y = .5; _init_score(); montre()
func _fruit(q: Array, dm: bool) -> Mesh:
	var f := Forme.new()
	var r: float = q[1]
	var p := []
	for k in 9:
		p.append(Vector2(sin(PI / 2 * k / 8) * r, -cos(PI / 2 * k / 8) * r))
	for s: float in ([1.0] if dm else [1.0, -1.0]):
		f.pousse(Transform3D(Forme.rot(0.0 if s > 0 else PI), Vector3.ZERO))
		f.tour(p, Vector3.ZERO, q[2], "laque" if q[0] != "Coco" and q[0] != "Kiwi" else "tissu", 18)
		if q[0] == "Pastèque":
			for k in 7:
				f.tour([Vector2(.02, -r * 1.002), Vector2(r * .72, -r * .71), Vector2(r * 1.004, 0)], Vector3.ZERO, q[2].darkened(.4), "laque", 18) if false else f.baton(Vector3(cos(k * .9) * r * .71, -r * .705, sin(k * .9) * r * .71), Vector3(cos(k * .9) * r * .99, -.004, sin(k * .9) * r * .99), .007, q[2].darkened(.45), "laque", 5)
		f.retire()
	if dm:
		f.disque(Vector3(0, .0, 0), r, Color(.97, .97, .88) if q[0] == "Pastèque" else q[2].lightened(.3), "mat", Basis.IDENTITY, 20)
		f.disque(Vector3(0, .001, 0), r * .9, q[3], "laque", Basis.IDENTITY, 20)
		for k in 9:
			var a := TAU * k / 9
			f.sphere(Vector3(cos(a) * r * .5, .002, sin(a) * r * .5), r * .05, Color(.12, .08, .06) if q[0] in ["Pastèque", "Kiwi"] else q[3].lightened(.35), "mat", 5, Vector3(1.4, .4, 1))
	elif q[0] in ["Pomme", "Orange", "Prune"]: f.baton(Vector3(0, r * .95, 0), Vector3(.008, r * 1.35, 0), .004, Color(.4, .28, .16), "bois", 5)
	return f.maillage()
func _lance() -> void:
	var v: float = [.55, .75, 1.0][o.vit]; var av := 1 - reste / duree; var nb := 1 + int(randf() < .35 + av * .4) + int(randf() < av * v) + int(o.vit == 2 and randf() < .4)
	for k in nb:
		var bo: bool = o.bombe == 0 and randf() < .13 + av * .07 and k > 0 or (o.bombe == 0 and nb == 1 and randf() < .08); var ty := randi() % types.size(); var q := MeshInstance3D.new(); q.mesh = bombe if bo else ent[ty]; add_child(q); var x0 := x_de(moi) + randf_range(-.7, .7); var g := dec.gravite() * .55; var p := Vector3(x0, .4, -1.5); var v0 := bal(p, Vector3(x_de(moi) + randf_range(-.5, .5), .3, -.35), randf_range(.95, 1.5), g); q.position = p; fr.append({"n": q, "v": v0, "g": g, "ty": ty, "b": bo, "r": .075 if bo else types[ty][1], "ax": Vector3(randf(), randf(), randf()).normalized(), "w": randf_range(1, 5)}); 
	Son.ici("lancer", Vector3(x_de(moi), .5, -1.5), .5)
func joue(dt: float) -> void:
	proch -= dt; gel -= dt
	if proch < 0 and reste > 1.5: proch = [1.7, 1.25, .8][o.vit] * randf_range(.7, 1.2); _lance()
	var touches := 0; var pt := Vector3.ZERO
	for k in lames.size():
		var m: Main = app.mains[k]; lames[k].global_transform = m.global_transform; var a := m.global_transform * Vector3(0, 0, -.1); var b := m.global_transform * Vector3(0, .05, -LL); var av: Array = tr_av.get(k, [a, b]); tr_av[k] = [a, b]; var vit: float = (b - av[1]).length() / maxf(dt, .001)
		if vit < 1.4 or gel > 0: continue
		for q: Dictionary in fr.duplicate():
			var p: Vector3 = q.n.position; var ok := false
			for s in 4:
				var u := s / 3.0
				if Geometry3D.get_closest_point_to_segment(p, av[0].lerp(a, u), av[1].lerp(b, u)).distance_to(p) < q.r + .012:
					ok = true
					break
			if ok:
				fr.erase(q); q.n.queue_free(); m.vibre(.7, .04)
				if q.b: gel = 1.0; Son.ici("explosion", p, 1); eclats(p, Color(1, .6, .2), 30, 5, .05); marque(-5, p, "Boum ! -5"); app.voile.visible = true; app.voile.material_override.albedo_color = Color(1, .95, .85, .85); app.create_tween().tween_property(app.voile.material_override, "albedo_color", Color(.03, .09, .09, 0), .7)
				else: touches += 1; pt = p; _coupe(q, (b - av[1]).normalized(), (b - a).normalized())
	if touches > 0:
		marque(touches if touches < 3 else touches * 2, pt, "+%d" % touches if touches < 3 else "Combo de %d ! +%d" % [touches, touches * 2])
		if touches >= 3:
			Son.joue("piece")
	for q: Dictionary in fr.duplicate():
		q.v.y -= q.g * dt; q.n.position += q.v * dt; q.n.rotate(q.ax, q.w * dt)
		if q.n.position.y < .05 and q.v.y < 0: fr.erase(q); q.n.queue_free()
func _coupe(q: Dictionary, vb: Vector3, lb: Vector3) -> void:
	var p: Vector3 = q.n.position
	Son.ici("tranche", p, 1.2)
	eclats(p, types[q.ty][3], 18, 2.2, .022)
	var nn := vb.cross(lb).normalized()
	if nn.length() < .5:
		nn = Vector3.RIGHT
	for s: float in [1.0, -1.0]: var h := MeshInstance3D.new(); h.mesh = dem[q.ty]; add_child(h); h.position = p; h.basis = Forme.vers(-nn * s); mor.append({"n": h, "v": q.v * .6 + nn * s * .9 + vb * .5, "t": 0.0, "ax": Vector3(randf(), randf(), .3).normalized()})
func maj(dt: float) -> void:
	super(dt)
	for q: Dictionary in mor.duplicate():
		q.v.y -= 7 * dt
		q.n.position += q.v * dt
		q.n.rotate(q.ax, 5 * dt)
		q.t += dt
		if q.t > 1.3:
			mor.erase(q)
			q.n.queue_free()
	if not cours:
		for q: Dictionary in fr:
			q.n.queue_free()
	if not cours: fr.clear()
