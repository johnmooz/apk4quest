extends JeuScore
var ob: Array = []; var ms: Array = []; var pan: MeshInstance3D; var proch := .6; var serie := 0; var vies := 3; var px := 0.0; const TY := [["pomme", .055, 1], ["citron", .05, 1], ["mangue", .062, 2], ["grenade", .06, 2], ["pasteque", .10, 4]]
func zone() -> Rect2: esp = 2.6; var w := maxf(4.4, n() * esp + .8); return Rect2(-w / 2, -4, w, 6)
func prepare() -> void:
	duree = [45.0, 60.0, 90.0][o.t]; rec = "%d s, %s" % [duree, ["calme", "normal", "fou"][o.vit]]; var f := Forme.new()
	for i in n(): # portique et trémies
		var x := x_de(i); var c := coul(i)
		for s: float in [-1.0, 1.0]: f.bloc(Vector3(x + s * 1.2, 1.7, -.95), Vector3(.12, 3.4, .12), Kit.CR, "laque", .02); f.sphere(Vector3(x + s * 1.2, 3.5, -.95), .12, Color(1, .8, .3), "or", 14)
		f.bloc(Vector3(x, 3.35, -.95), Vector3(2.6, .32, .34), c, "laque", .04)
		for k in 5: f.tour([Vector2(.17, 0), Vector2(.13, -.12), Vector2(.09, -.22), Vector2(.085, -.32), Vector2(.075, -.32), Vector2(.0, -.1)], Vector3(x - .8 + k * .4, 3.18, -.75), Color(1, .8, .3) if k % 2 == 0 else c, "laque", 20)
		for k in 9: f.sphere(Vector3(x - 1.1 + k * .275, 3.35, -.765), .03, Color(1, .9, .55), "lum", 8)
	visuel(f)
	for q: Array in TY: f = Forme.new(); var dd: Array = Mod.infos(q[0]).d; var e: float = q[1] * 2.0 / maxf(dd[0], maxf(dd[1], dd[2])); f.modele(q[0], Transform3D(Basis.from_scale(Vector3.ONE * e), Vector3.ZERO)); ms.append(f.maillage())
	f = Forme.new(); Kit.etoile(f, Vector3.ZERO, .085, .03, Color(1, .82, .25)); ms.append(f.maillage()); f = Forme.new(); f.sphere(Vector3.ZERO, .075, Color(.12, .12, .14), "laque", 18); f.cyl(Vector3(0, .078, 0), .022, .022, .025, Color(.35, .35, .38), "acier"); f.sphere(Vector3(.02, .11, 0), .016, Color(1, .6, .2), "lum", 8); f.anneau(Vector3.ZERO, .076, .007, Color(.9, .2, .15), "laque", Basis.IDENTITY, 28, 5); ms.append(f.maillage())
	if moi >= 0:
		f = Forme.new(); var os := Color(.80, .56, .30); f.tour([Vector2(.0, -.09), Vector2(.13, -.09), Vector2(.165, .0), Vector2(.19, .085), Vector2(.18, .085), Vector2(.152, .0), Vector2(.12, -.075), Vector2(0, -.075)], Vector3.ZERO, os, "tissu", 28)
		for k in 5: f.anneau(Vector3(0, -.07 + k * .035, 0), .138 + k * .012, .011, os.lightened(.12 * (k % 2)), "tissu", Basis.IDENTITY, 30, 6)
		f.anneau(Vector3(0, .088, 0), .186, .016, coul(moi), "tissu", Basis.IDENTITY, 32, 8); pan = visuel(f)
	tab = Tableau.new(1.1, .8); add_child(tab); tab.position = Vector3(-zone().size.x / 2 - .1, 1.7, -2.2); tab.rotation.y = .6; _init_score(); montre()
func joue(dt: float) -> void:
	var nv: float = [.75, 1.0, 1.4][o.vit] * (1 + (1 - reste / duree) * .8); proch -= dt; var x := x_de(moi)
	if proch < 0: proch = randf_range(.5, .95) / nv; var r := randf(); var ty := 5 if r < .08 else 6 if r < .25 else randi() % 5; var m := MeshInstance3D.new(); m.mesh = ms[ty]; add_child(m); ob.append({"n": m, "ty": ty, "p": Vector3(x - .8 + (randi() % 5) * .4, 2.85, -.75), "v": -.4, "ax": Vector3(randf(), randf(), randf()).normalized()}); Son.ici("survol", m.position, .5)
	var a: Vector3 = app.main_forte().global_position; var b: Vector3 = app.main_faible().global_position
	var c := (a + b) * .5 if not app.plat and a.distance_to(b) < .6 else a; c += Vector3(0, .02, -.05) if app.plat == null else Vector3.ZERO; pan.position = pan.position.lerp(c, .6); pan.rotation.z = clampf((c.x - pan.position.x) * -3, -.4, .4)
	for q: Dictionary in ob.duplicate():
		q.v -= [2.0, 3.0, 4.6][o.vit] * (.6 + .4 * nv) * dt; q.v = maxf(q.v, -4.5); var y0: float = q.p.y; q.p.y += q.v * dt; q.p.z = lerpf(q.p.z, pan.position.z, dt * .8); q.n.position = q.p; q.n.rotate(q.ax, dt * 3); var haut := pan.position.y + .07
		if y0 > haut and q.p.y <= haut and Vector2(q.p.x - pan.position.x, q.p.z - pan.position.z).length() < .235:
			ob.erase(q); q.n.queue_free(); app.main_forte().vibre(.4, .04)
			if q.ty == 6: serie = 0; marque(-5, q.p + Vector3(0, .2, 0), "Boum ! -5"); Son.ici("explosion", q.p, .8); eclats(q.p, Color(1, .6, .2), 24, 4, .04)
			else: serie += 1; var pt: int = (6 if q.ty == 5 else TY[q.ty][2]) + mini(serie / 8, 4); marque(pt, q.p + Vector3(0, .2, 0)); Son.ici("piece" if q.ty == 5 else "poche", q.p, .7, 1 + minf(serie, 16) * .02)
		elif q.p.y < .05:
			ob.erase(q)
			q.n.queue_free()
			if q.ty != 6:
				serie = 0
				Son.ici("sol", q.p, .5, 1.3)
				eclats(q.p, Color(.9, .5, .3), 8, 1.4, .02)
func plat() -> Dictionary: return {"m": "plan", "cam": Vector3(0, 1.75, 2.0), "pitch": .04, "fov": 56.0, "suit": .02, "croix": false}
func main_plat(pl: Plat, _dt: float) -> void: var c := pl.sur_plan(Plane(Vector3.BACK, -.75)); px = clampf(c.x, x_de(moi) - 1.05, x_de(moi) + 1.05); pl.tient(app.main_forte(), Vector3(px, .95, -.75), Vector3(0, 0, -1)); app.main_forte().gant.visible = false; app.main_faible().gant.visible = false
