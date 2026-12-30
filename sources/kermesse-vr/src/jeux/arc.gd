extends JeuScore
var arc: MeshInstance3D; var c1: MeshInstance3D; var c2: MeshInstance3D; var fl: MeshInstance3D; var mf: Mesh; var tire := false; var mt: Main; var vol: Array = []; var cib: Array = []; var nb := 9; var faites := 0; var ventv := Vector3.ZERO; var manche_air: Label3D; var ball: Array = []; var ten := 0.0; var fin_t := 0.0
const RC := .75
func _d(k := 0) -> float: return [10.0, 18.0, 30.0, 10.0 + minf(4 * (k / 3), 24)][o.dist]
func zone() -> Rect2: esp = 2.4; var w := maxf(3.0, n() * esp + .6); return Rect2(-w / 2, -(38 if o.dist == 3 else _d() + 5), w, (38 if o.dist == 3 else _d() + 5) + 2.5)
func prepare() -> void:
	nb = [9, 15, 21][o.nb]; rec = "%s, %s, %s flèches" % [["10 m", "18 m", "30 m", "progressif"][o.dist], ["fixes", "mobiles", "ballons"][o.cible], nb]; mf = _fleche(Color(1, 1, 1)); var f := Forme.new()
	for i in n(): f.boite(Vector3(x_de(i), .01, -.35), Vector3(1.6, .02, .06), coul(i)); 
	for i in n() - 1:
		for k in int(-zone().position.y / 3):
			f.boite(Vector3(x_de(i) + esp / 2, .01, -2.0 - k * 3), Vector3(.05, .02, 1), Color(1, 1, .95))
	visuel(f)
	for i in n():
		var nd := Node3D.new(); add_child(nd); f = Forme.new(); f.cyl(Vector3(0, 0, -.06), .84, .84, .12, Color(.86, .72, .44), "tissu", Forme.rot(PI / 2), 32); var cs := [Color(.96, .96, .94), Color(.13, .13, .15), Color(.20, .55, .85), Color(.88, .20, .16), Color(.98, .82, .20)]
		for k in 10: f.cyl(Vector3(0, 0, .002 + k * .0012), RC * (10 - k) / 10.0, RC * (10 - k) / 10.0, .002, cs[k / 2].darkened(.10 * (k % 2)), "mat", Forme.rot(PI / 2), 32)
		for s: float in [-1.0, 1.0]: f.baton(Vector3(s * .25, .9, -.14), Vector3(s * .75, -1.45, .12), .035, Color(.55, .38, .24), "bois"); 
		f.baton(Vector3(0, .9, -.16), Vector3(0, -1.45, -.8), .035, Color(.55, .38, .24), "bois")
		if o.cible != 2:
			nd.add_child(f.noeud())
		nd.position = Vector3(x_de(i), 1.45, -_d()); cib.append(nd)
		if o.cible == 2 and i == moi:
			for k in 9:
				_ballon(k)
	arc = MeshInstance3D.new(); arc.mesh = _arc(coul(maxi(moi, 0)), perso(maxi(moi, 0), "arc")); add_child(arc); var cy := CylinderMesh.new(); cy.top_radius = .0014; cy.bottom_radius = .0014; cy.height = 1; cy.radial_segments = 5; cy.rings = 1; cy.material = Mat.couleur(Color(.95, .93, .88), "mat"); c1 = MeshInstance3D.new(); c1.mesh = cy; add_child(c1); c2 = MeshInstance3D.new(); c2.mesh = cy; add_child(c2); fl = MeshInstance3D.new(); fl.mesh = mf; add_child(fl)
	_vent(); tab = Tableau.new(); add_child(tab); tab.position = Vector3(-zone().size.x / 2 - .5, 1.8, -4.5); tab.rotation.y = .5; arc.visible = moi >= 0; _init_score(); montre()
func _ballon(k: int) -> void:
	var f := Forme.new(); var c := Cat.coul([0, 2, 4, 5, 7, 1][k % 6]); f.sphere(Vector3.ZERO, .17, c, "laque", 16, Vector3(1, 1.18, 1)); f.cyl(Vector3(0, -.21, 0), .02, .005, .03, c, "laque"); f.baton(Vector3(0, -.22, 0), Vector3(0, -.7, 0), .003, Color(1, 1, 1), "mat", 4); var m := visuel(f); m.set_meta("k", k); ball.append(m); _pose_b(m)
func _pose_b(m: Node3D) -> void: m.set_meta("b", Vector3(x_de(moi) + randf_range(-1.0, 1.0), randf_range(.9, 2.7), -_d(faites) + randf_range(-1, 1))); m.visible = true
static func _fleche(c: Color) -> Mesh: # pointe en -Z, longueur .72, origine à l'encoche
	var f := Forme.new(); f.cyl(Vector3(0, 0, -.36), .0034, .0034, .70, Color(.80, .62, .40), "vernis", Forme.rot(PI / 2), 8); f.cyl(Vector3(0, 0, -.735), .0055, .0004, .045, Color(.75, .76, .8), "chrome", Forme.rot(-PI / 2), 10)
	for k in 3: f.pousse(Transform3D(Forme.rot(0, 0, k * TAU / 3), Vector3.ZERO)); f.quad(Vector3(0, .022, -.02), Vector3(0, .022, -.07), Vector3(0, .003, -.10), Vector3(0, .003, -.015), Color(.9, .25, .2) if k else Color(.98, .95, .85), "toile"); f.retire()
	return f.maillage()
func _arc(c: Color, t: int) -> Mesh:
	var f := Forme.new(); var H := .64; f.bloc(Vector3.ZERO, Vector3(.028, .13, .034), Color(.24, .16, .12), "caoutchouc", .01)
	for s: float in [-1.0, 1.0]:
		var o2 := Vector3(0, s * .06, 0)
		for k in 12:
			var u := (k + 1) / 12.0
			var y := s * (.06 + (H - .06) * u)
			var z := .17 * u * u - .05 * sin(PI * u)
			if t == 1:
				z = .19 * u * u - (.0 if u < .75 else (u - .75) * .75)
			if t == 2: z = .05 * u - .07 * sin(PI * u)
			var p := Vector3(0, y, z); f.baton(o2, p, lerpf(.013, .007, u), c if k % 6 else c.lightened(.3), "vernis" if t < 2 else "acier", 8, lerpf(.012, .006, u)); o2 = p
		if t == 2: f.anneau(o2, .035, .008, Color(.2, .2, .22), "acier", Forme.rot(0, 0, PI / 2), 18, 6); f.baton(Vector3(.012, s * .3, -.04), Vector3(.012, s * .3, -.2), .006, Color(.15, .15, .17), "acier", 6)
	return f.maillage()
func _vent() -> void:
	ventv = Vector3(R.randf_range(-1, 1), 0, 0) * float(dec.i.vent) * .9
	if not manche_air: manche_air = Label3D.new(); manche_air.font = app.f_gras; manche_air.font_size = 80; manche_air.outline_size = 22; manche_air.pixel_size = .0025; manche_air.billboard = BaseMaterial3D.BILLBOARD_ENABLED; add_child(manche_air); manche_air.position = Vector3(x_de(maxi(moi, 0)), 3.0, -_d(faites)); manche_air.outline_modulate = Color(.05, .15, .15)
	var v := absf(ventv.x); manche_air.text = "Sans vent" if v < .12 else ("Vent %s %.1f" % ["vers la droite" if ventv.x > 0 else "vers la gauche", v]).replace(".", ",")
func joue(dt: float) -> void:
	var g: Main = app.main_faible(); var d: Main = app.main_forte(); var tr := Transform3D(g.vise.basis, g.global_position); var repos := tr * Vector3(0, 0, .19)
	if not tire and not app.ui_ouverte and faites < nb and d.prend() and d.global_position.distance_to(repos) < .24: tire = true; mt = d; Son.ici("tension", repos, .8); d.vibre(.4, .04)
	var enc := repos
	if tire:
		var v := d.global_position - g.global_position; ten = clampf(v.length() - .19, 0, .62)
		if v.length() > .12: var z := v.normalized(); var up := g.vise.basis.y; var x := up.cross(z).normalized(); tr.basis = Basis(x, z.cross(x), z)
		enc = tr * Vector3(0, 0, .19 + ten)
		if Engine.get_process_frames() % 9 == 0: d.vibre(.1 + ten * .5, .02)
		if d.lache():
			tire = false; Son.ici("corde", g.global_position, .5 + ten); g.vibre(.8, .08)
			if ten > .10: _tir(tr, ten)
			ten = 0
	arc.global_transform = tr; g.gant.global_transform = Transform3D(tr.basis, g.global_position); fl.visible = faites < nb; fl.global_transform = Transform3D(tr.basis, enc)
	for s in 2: var a := tr * Vector3(0, .63 if s else -.63, .16); var cc: MeshInstance3D = c1 if s else c2; var l := a.distance_to(enc); cc.global_transform = Transform3D(Forme.vers((enc - a) / l) * Basis.from_scale(Vector3(1, l, 1)), (a + enc) * .5)
	if faites >= nb and vol.is_empty():
		fin_t += dt
		if fin_t > 1.2:
			fin_moi()
func _tir(tr: Transform3D, te: float) -> void:
	faites += 1; var v := -tr.basis.z * (9 + te * 46); lache_fleche(tr * Vector3(0, 0, .19 + te), v, true); envoie("fl", [tr * Vector3(0, 0, .2), v, ventv]); info = "Flèches : %d" % (nb - faites); montre()
func lache_fleche(p: Vector3, v: Vector3, m: bool, w := Vector3.INF) -> void: var q := MeshInstance3D.new(); q.mesh = mf; add_child(q); q.global_position = p; vol.append({"n": q, "p": p, "v": v, "m": m, "t": 0.0, "w": ventv if w == Vector3.INF else w})
func maj(dt: float) -> void:
	super(dt)
	for i in cib.size():
		var tx := x_de(i); var z := -_d(faites if i == moi else 0)
		if o.cible == 1: tx += sin(t * 1.1 + i) * .75
		cib[i].position = cib[i].position.lerp(Vector3(tx, 1.45, z), 1 - exp(-dt * 4)) if o.cible != 1 else Vector3(tx, 1.45, lerpf(cib[i].position.z, z, 1 - exp(-dt * 4)))
	for b: Node3D in ball: b.position = b.get_meta("b") + Vector3(sin(t * .8 + b.get_meta("k")) * .15, sin(t * 1.3 + b.get_meta("k") * 2) * .18, 0)
	manche_air.position.z = -_d(faites)
	for q: Dictionary in vol.duplicate():
		var st := 4
		for s in st:
			var h := dt / st; var a: Vector3 = q.p; q.v += (Vector3(0, -dec.gravite(), 0) + q.w) * h; q.p += q.v * h; q.t += h; var pt: Vector3 = q.p + (q.v as Vector3).normalized() * .72; var pa := a + (q.v as Vector3).normalized() * .72
			if o.cible == 2:
				if q.m:
					for b: Node3D in ball:
						if b.visible and Geometry3D.get_closest_point_to_segment(b.position, pa, pt).distance_to(b.position) < .19:
							Son.ici("eclate", b.position, 1.4)
							eclats(b.position, Color(1, .5, .3), 16, 3)
							marque(10, b.position)
							b.visible = false
							get_tree().create_timer(.8).timeout.connect(_pose_b.bind(b))
			else:
				for i in cib.size():
					var c: Vector3 = cib[i].global_position
					if pa.z > c.z and pt.z <= c.z and Vector2(pt.x - c.x, pt.y - c.y).length() < RC * 1.1:
						var u := (pa.z - c.z) / maxf(pa.z - pt.z, 1e-5); var ip := pa.lerp(pt, u); var r := Vector2(ip.x - c.x, ip.y - c.y).length(); vol.erase(q); _pointe(q, ip + (q.v as Vector3).normalized() * .06); q.n.reparent(cib[i]); Son.ici("planter", ip, 1.3)
						if q.m and i == moi and r <= RC:
							var pp := clampi(10 - int(r / RC * 10), 1, 10)
							marque(pp * (2 if o.cible == 1 else 1), ip)
							if pp >= 9:
								Son.joue("bravo", .5)
						break
			if not q in vol: break
			if pt.y < .0: vol.erase(q); _pointe(q, pt + (q.v as Vector3).normalized() * .08); Son.ici("sol", pt, .6); break
			if q.t > 6: vol.erase(q); q.n.queue_free(); break
		if q in vol: _pointe(q, q.p + (q.v as Vector3).normalized() * .72)
	if vol.is_empty() and moi >= 0 and faites % 3 == 0 and faites > 0 and manche_air.get_meta("f", 0) != faites: manche_air.set_meta("f", faites); _vent()
func _pointe(q: Dictionary, pt: Vector3) -> void: var z := -(q.v as Vector3).normalized(); var x := Vector3.UP.cross(z).normalized(); q.n.global_transform = Transform3D(Basis(x, z.cross(x), z), pt + z * .74)
func recu(de: int, ty: String, d: Variant) -> void:
	if ty == "fl" and d is Array and d.size() == 3 and d[0] is Vector3 and d[1] is Vector3 and d[2] is Vector3: lache_fleche(d[0], d[1], false, d[2])
	super(de, ty, d)
# ---------- écran plat
func plat() -> Dictionary: return {"m": "vise", "pitch": 0.0, "fov": 48.0, "feu": "Tirer", "lim": 1.0}
func main_plat(pl: Plat, dt: float) -> void:
	var g: Main = app.main_faible(); var d: Main = app.main_forte(); var c: Transform3D = app.cam.global_transform; var r := Vector3(.10, -.10, -.66)
	pl.t_ch = pl.t_ch + dt * 1.1 if pl.tir_d and cours else 0.0; var te := minf(pl.t_ch, 1.0) * .62; pl.tient(g, c * r, -c.basis.z, -.12)
	if pl.clicr: te = ten
	pl.tient(d, c * (r + Vector3(0, 0, .19 + te)), -c.basis.z); d.gach = 1.0 if pl.tir_d else 0.0
	if pl.tir_d and tire: pl.trace(c * r, -c.basis.z * (9 + ten * 46), dec.gravite(), -1, .30)
