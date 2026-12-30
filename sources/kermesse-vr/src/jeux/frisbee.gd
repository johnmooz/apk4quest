extends JeuJets
var cer: Array = []; const RC := .55
func zone() -> Rect2: esp = 2.4; var w := maxf(9.0, n() * esp + 4); return Rect2(-w / 2, -17, w, 19)
func prepare() -> void:
	nb = [8, 12, 16][o.nb]; mot = "Disques"; rec = "%d disques, cerceaux %s" % [nb, ["fixes", "mobiles"][o.mob]]; var f := Forme.new()
	for i in n(): f.anneau(Vector3(x_de(i), .015, .2), .55, .02, coul(i), "laque", Basis.IDENTITY, 34, 5)
	visuel(f); R.seed = graine
	for k in 6:
		var z := -4.5 - k * 2.1; var v: int = [1, 2, 3, 4, 6, 8][k]; f = Forme.new(); var c := Cat.coul([3, 5, 2, 1, 0, 7][k]); f.anneau(Vector3.ZERO, RC, .045, c, "laque", Forme.rot(PI / 2), 40, 10)
		for a in 8: f.sphere(Vector3(cos(a * TAU / 8), sin(a * TAU / 8), 0) * RC, .058, Kit.CR, "laque", 10)
		f.baton(Vector3(0, -RC, 0), Vector3(0, -3.0, 0), .03, Kit.CR, "laque", 10); f.sphere(Vector3(0, RC + .02, 0), .07, Color(1, .8, .3), "or", 12); var m := f.noeud(); add_child(m); var x := (R.randf_range(1.2, 2.6)) * (1 if k % 2 else -1); m.position = Vector3(x, 1.35 + (k % 3) * .55, z); Kit.etiquette(m, app.f_gras, Vector3(0, RC + .28, 0), "+%d" % v, .28, Color(1, .9, .4)); cer.append({"n": m, "v": v, "x": x, "ph": R.randf() * 6})
	tab = Tableau.new(1.2, .85); add_child(tab); tab.position = Vector3(-3.4, 1.7, -2.2); tab.rotation.y = .7; _init_score(); arme_jets()
func objet(i: int) -> Mesh: var f := Forme.new(); var c := coul(i); f.tour([Vector2(0, .010), Vector2(.06, .011), Vector2(.105, .006), Vector2(.128, -.004), Vector2(.132, -.018), Vector2(.127, -.018), Vector2(.12, -.004), Vector2(.10, .001), Vector2(0, .005)], Vector3.ZERO, c, "plastique", 36); f.anneau(Vector3(0, .011, 0), .07, .003, Kit.CR, "plastique", Basis.IDENTITY, 30, 5); Kit.etoile(f, Vector3(0, .012, 0), .04, .003, Kit.CR, "plastique", Forme.rot(PI / 2)); return f.maillage()
func offre() -> Transform3D: return Transform3D(Forme.rot(.5), Vector3(x_de(moi) + .36, 1.02, -.34))
func prise_o() -> Transform3D: return Transform3D(Basis.IDENTITY, Vector3(0, 0, -.13))
func mul() -> float: return 1.45
func regle_jet(q: Dictionary) -> void: q["fait"] = []; q["tot"] = 0
func pas(q: Dictionary, dt: float) -> bool:
	var a: Vector3 = q.p; q.v.y -= dec.gravite() * .28 * dt; q.v *= 1 - .22 * dt; q.p += q.v * dt; var r: float = clampf(-q.v.x * .06, -.5, .5); q.b = Forme.rot(clampf(q.v.y * .05, -.4, .4), q.t * 14, r)
	for k in cer.size():
		var c: Vector3 = cer[k].n.position
		if a.z > c.z and q.p.z <= c.z and not k in q.fait:
			var u := (a.z - c.z) / maxf(a.z - q.p.z, 1e-5); var h := a.lerp(q.p, u); var dd := Vector2(h.x - c.x, h.y - c.y).length()
			if dd < RC - .06:
				q.fait.append(k)
				q.tot += 1
				Son.ici("piece", h.normalized() * minf(h.length(), 8), 1)
				eclats(c, Color(1, .85, .3), 16, 3, .05)
				if q.m:
					var g: int = cer[k].v * q.tot
					marque(g, c + Vector3(0, .1, .2), "+%d" % g if q.tot == 1 else "Enchaînement ! +%d" % g)
			elif dd < RC + .12: q.v = Vector3(q.v.x * -.3, 1, q.v.z * -.15); Son.ici("cercle", h.normalized() * minf(h.length(), 8), .8); return true
	return q.p.y > .03 and q.p.z > -30 and q.t < 7
func fini_vol(q: Dictionary) -> void: reste_la(q, .8)
func maj(dt: float) -> void:
	super(dt)
	for c: Dictionary in cer:
		if o.mob == 1: c.n.position.x = c.x + sin(t * .8 + c.ph) * .9
func plat() -> Dictionary: return {"m": "lance", "pitch": .0, "fov": 50.0, "suit": .10}
func vise_point(pl: Plat) -> Vector3:
	var r := pl.rayon(); var best := .7; var c := pl.sur_plan(Plane(Vector3.BACK, -9.0))
	for q: Dictionary in cer:
		var u := ((q.n.position as Vector3) - (r[0] as Vector3)).cross(r[1]).length()
		if u < best: best = u; c = q.n.position
	return c
func jet(p: Vector3, c: Vector3, f: float) -> Vector3:
	var u := p.distance_to(c) / 9.5; u *= 1 + .11 * u; return ((c - p) * (1 + .11 * u) / u + Vector3(0, dec.gravite() * .28 * u * .5, 0)) * f
func cible_test() -> Vector3: return cer[faits % 4].n.position
