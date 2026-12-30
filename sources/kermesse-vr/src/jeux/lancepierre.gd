extends JeuScore
var fr: MeshInstance3D; var e1: MeshInstance3D; var e2: MeshInstance3D; var bille: MeshInstance3D; var tire := false; var mt: Main; var ten := 0.0; var vol: Array = []; var bal_l: Array = []; var proch := .3; var mb: Array = []; var d := 5.0; var suite := 0
func zone() -> Rect2: d = [4.0, 5.5, 7.5][o.dist]; esp = 3.0; var w := maxf(5.0, n() * esp + 1); return Rect2(-w / 2, -d - 2.4, w, d + 4.4)
func prepare() -> void:
	duree = [45.0, 60.0, 90.0][o.t]; rec = "%d s, %s" % [duree, ["près", "moyen", "loin"][o.dist]]; var f := Forme.new()
	for i in n():
		Kit.baraque(f, x_de(i), -d + .9, -d - 1.2, 2.7, coul(i), .75)
		for k in 5: Kit.etoile(f, Vector3(x_de(i) - 1.0 + k * .5, 2.45, -d - 1.14), .1, .02, Color(1, .8, .3))
	visuel(f)
	for k in 8: f = Forme.new(); Kit.ballon(f, Cat.coul([0, 5, 3, 2, 7, 6, 11, 8][k]), .13); f.baton(Vector3(0, -.165, 0), Vector3(.01, -.42, 0), .0025, Kit.CR, "mat", 4); mb.append(f.maillage())
	if moi >= 0:
		f = Forme.new(); var bo := Color(.56, .36, .20); var c := coul(moi); f.baton(Vector3(0, -.09, 0), Vector3(0, .035, 0), .015, bo, "vernis", 12)
		for s: float in [-1.0, 1.0]: f.baton(Vector3(0, .03, 0), Vector3(s * .055, .085, 0), .0125, bo, "vernis", 10); f.baton(Vector3(s * .055, .085, 0), Vector3(s * .062, .15, 0), .0115, bo, "vernis", 10); f.sphere(Vector3(s * .062, .15, 0), .0135, bo, "vernis", 10); f.sphere(Vector3(s * .055, .085, 0), .0125, bo, "vernis", 9); f.cyl(Vector3(s * .061, .138, 0), .0145, .0145, .016, c, "tissu", Forme.vers(Vector3(s * .1, 1, 0).normalized()), 12)
		for k in 6: f.anneau(Vector3(0, -.075 + k * .014, 0), .0155, .0065, c, "tissu", Basis.IDENTITY, 14, 6)
		fr = visuel(f); f = Forme.new(); f.cyl(Vector3(0, .5, 0), .0042, .0042, 1, Color(.75, .28, .20), "caoutchouc", Basis.IDENTITY, 7); e1 = visuel(f); e2 = e1.duplicate(); add_child(e2); f = Forme.new(); f.sphere(Vector3.ZERO, .0135, Color(.82, .84, .88), "chrome", 14); f.bloc(Vector3(0, 0, .010), Vector3(.045, .026, .008), Color(.45, .28, .16), "cuir", .004); bille = visuel(f)
	tab = Tableau.new(1.2, .85); add_child(tab); tab.position = Vector3(-zone().size.x / 2 - .1, 1.7, -d + 1.0); tab.rotation.y = .6; _init_score(); montre()
func _monte() -> void:
	var r := randf(); var ty := 7 if r < .12 else 6 if r < .20 else randi() % 6; var m := MeshInstance3D.new(); m.mesh = mb[ty]; add_child(m); var q := {"n": m, "ty": ty, "x": x_de(moi) + randf_range(-1.05, 1.05), "y": .6, "z": -d + randf_range(-.8, .3), "v": randf_range(.45, .8) * [.8, 1.1, 1.6][o.vit] * (1.7 if ty == 6 else 1.0), "ph": randf() * 6}; m.scale = Vector3.ONE * (1.25 if ty == 7 else .85 if ty == 6 else 1.0); bal_l.append(q)
func joue(dt: float) -> void:
	proch -= dt
	if proch < 0 and bal_l.size() < 9: proch = randf_range(.35, .8) / [.8, 1.0, 1.4][o.vit]; _monte()
	var g: Main = app.main_faible(); var h: Main = app.main_forte(); var tr := Transform3D(g.vise.basis, g.global_position + g.vise.basis * Vector3(0, .05, -.03)); var co := tr * Vector3(0, .13, .05)
	if not tire and h.prend() and not app.ui_ouverte and h.global_position.distance_to(co) < .24: tire = true; Son.ici("tension", co, .6); h.vibre(.3, .04)
	if tire:
		var v := h.global_position - tr * Vector3(0, .13, 0); ten = clampf(v.length(), 0, .55)
		if v.length() > .08: var z := v.normalized(); var x := g.vise.basis.y.cross(z).normalized(); tr.basis = Basis(x, z.cross(x), z)
		co = tr * Vector3(0, .13, maxf(ten, .05))
		if h.lache():
			tire = false; Son.ici("corde", co, .7, 1.5); g.vibre(.6, .06)
			if ten > .1: var vv := -tr.basis.z * (7 + ten * 42); _part(co, vv, true); envoie("b", [co, vv])
			ten = 0
	fr.global_transform = tr; g.gant.global_transform = Transform3D(tr.basis, tr * Vector3(0, -.06, .03)); bille.global_transform = Transform3D(tr.basis, co)
	for k in 2: var a := tr * Vector3(-.062 if k == 0 else .062, .138, 0); var b := co + tr.basis.x * (-.02 if k == 0 else .02); var l := maxf(a.distance_to(b), .001); [e1, e2][k].global_transform = Transform3D(Forme.vers((b - a) / l) * Basis.from_scale(Vector3(1, l, 1)), a)
func _part(p: Vector3, v: Vector3, m: bool) -> void: var q := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = .016; s.height = .032; s.material = Mat.couleur(Color(.8, .82, .88), "chrome"); q.mesh = s; add_child(q); q.global_position = p; vol.append({"n": q, "p": p, "v": v, "m": m, "t": 0.0, "k": 0})
func maj(dt: float) -> void:
	super(dt)
	for q: Dictionary in bal_l.duplicate():
		q.y += q.v * dt; q.n.position = Vector3(q.x + sin(t * 1.4 + q.ph) * .07, q.y, q.z); q.n.rotation.z = sin(t * 1.7 + q.ph) * .1
		if q.y > 2.75: bal_l.erase(q); q.n.queue_free()
	for q: Dictionary in vol.duplicate():
		q.t += dt; var a: Vector3 = q.p; q.v.y -= dec.gravite() * dt; q.p += q.v * dt; q.n.position = q.p
		if q.m:
			for b: Dictionary in bal_l.duplicate():
				var c: Vector3 = b.n.position
				if Geometry3D.get_closest_point_to_segment(c, a, q.p).distance_to(c) < .15 * b.n.scale.x + .012:
					bal_l.erase(b); b.n.queue_free(); q.k += 1; Son.ici("eclate", c, 1.3, 1.2); eclats(c, Cat.coul([0, 5, 3, 2, 7, 6, 11, 8][b.ty]), 16, 3, .035)
					if b.ty == 7: marque(-3, c, "Aïe ! -3"); Son.joue("erreur", .6)
					else: var pt: int = (5 if b.ty == 6 else 1) * q.k; marque(pt, c, "+%d" % pt if q.k == 1 else "Doublé ! +%d" % pt)
		if q.p.z < -d - 1.2 or q.p.y < 0 or q.t > 3: vol.erase(q); q.n.queue_free()
func recu(de: int, ty: String, x: Variant) -> void:
	if ty == "b" and x is Array and x.size() == 2 and x[0] is Vector3 and x[1] is Vector3: _part(x[0], x[1], false); return
	super(de, ty, x)
func plat() -> Dictionary: return {"m": "vise", "pitch": 0.0, "fov": 50.0, "lim": .9, "feu": "Tirer"}
func main_plat(pl: Plat, dt: float) -> void:
	var g: Main = app.main_faible(); var h: Main = app.main_forte(); var c: Transform3D = app.cam.global_transform; pl.t_ch = pl.t_ch + dt * 1.9 if pl.tir_d and cours else 0.0; var te := minf(pl.t_ch, 1.0) * .5; pl.tient(g, c * Vector3(.0, -.27, -.60), -c.basis.z); g.gant.visible = false; h.gant.visible = false; var o0 := g.global_position + c.basis * Vector3(0, .18, -.03)
	if pl.clicr: te = ten
	var cib: Vector3 = c * Vector3(0, 0, -(d + .3)); var v := 7 + 42 * maxf(te, .1); var tv := o0.distance_to(cib) / v; var dir := (cib + Vector3(0, .5 * dec.gravite() * tv * tv * [.0, .6, 1.0][clampi(int(Sauve.d.force), 0, 2)], 0) - o0).normalized(); pl.tient(g, g.global_position, dir); o0 = g.global_position + g.vise.basis * Vector3(0, .18, -.03); dir = (dir + (cib - o0).normalized() * .0).normalized(); pl.tient(h, o0 - dir * maxf(te, .05), dir); h.gach = 1.0 if pl.tir_d else 0.0
func dessine(h: Control, k: float) -> void:
	if tire and app.plat: h.pave(Rect2(h.size.x / 2 - 60 * k, h.size.y / 2 + 34 * k, 120 * k, 12 * k), Color(0, 0, 0, .45), 6); h.pave(Rect2(h.size.x / 2 - 60 * k, h.size.y / 2 + 34 * k, maxf(120 * k * ten / .5, 12 * k), 12 * k), Color(.99, .76, .22), 6)
