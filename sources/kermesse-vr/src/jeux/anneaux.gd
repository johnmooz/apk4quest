extends JeuJets
const RA := .085; const HB := .62; var d := 2.4; var bout: Array = []
func zone() -> Rect2: d = [1.7, 2.2, 2.8][o.dist]; esp = 2.6; var w := maxf(4.0, n() * esp + .8); return Rect2(-w / 2, -d - 2.4, w, d + 4)
func prepare() -> void:
	nb = [10, 15, 20][o.nb]; mot = "Anneaux"; rec = "%d anneaux, %s" % [nb, ["près", "moyen", "loin"][o.dist]]; var f := Forme.new()
	for i in n():
		var x := x_de(i); Kit.baraque(f, x, -d + .55, -d - 1.35, 2.2, coul(i), .62); var l := []
		for r in 4:
			for k in 6 - r % 2:
				var p := Vector3(x + (k - (5 - r % 2) * .5) * .30, HB - .08 + r * .09, -d + .02 - r * .30); var va: int = 1 if r < 2 else 2; var c: Color = [Color(.16, .50, .30), Color(.75, .42, .12), Color(.20, .42, .72)][(k + r) % 3]
				if (k * 7 + r * 5) % 11 == 3: va = 5; c = Color(.95, .74, .22)
				if r == 3 and k == 2: va = 10; c = Color(.85, .15, .42)
				f.tour([Vector2(0, 0), Vector2(.042, .0), Vector2(.044, .006), Vector2(.044, .125), Vector2(.036, .165), Vector2(.017, .20), Vector2(.015, .265), Vector2(.019, .27), Vector2(.019, .28), Vector2(0, .28)], p, c, "or" if va >= 5 else "laque", 20); f.cyl(p + Vector3(0, .075, 0), .0448, .0448, .06, Kit.CR, "mat", Basis.IDENTITY, 20, false); f.cyl(p + Vector3(0, .286, 0), .012, .010, .02, Color(.75, .55, .38), "mat", Basis.IDENTITY, 10); l.append([p, va])
		for r in 4: f.bloc(Vector3(x, (HB - .08 + r * .09) / 2, -d + .02 - r * .30), Vector3(2.1, HB - .08 + r * .09, .30), Color(.72, .20, .20) if r % 2 else Color(.93, .88, .78), "laque", .008)
		bout.append(l)
	visuel(f); tab = Tableau.new(1.2, .85); add_child(tab); tab.position = Vector3(-zone().size.x / 2 - .1, 1.7, -d + .8); tab.rotation.y = .6; _init_score(); arme_jets()
func objet(i: int) -> Mesh:
	var f := Forme.new()
	f.anneau(Vector3.ZERO, RA, .0085, coul(i), "laque", Basis.IDENTITY, 34, 9)
	for k in 6:
		f.sphere(Vector3(cos(k * TAU / 6), 0, sin(k * TAU / 6)) * RA, .0098, Kit.CR, "laque", 8)
	return f.maillage()
func offre() -> Transform3D: return Transform3D(Forme.rot(PI / 2), Vector3(x_de(moi) + .34, 1.0, -.30))
func prise_o() -> Transform3D: return Transform3D(Basis.IDENTITY, Vector3(0, 0, -.10))
func mul() -> float: return 1.1
func pas(q: Dictionary, dt: float) -> bool:
	if q.has("sur"): # il glisse le long du goulot
		q.v.y -= 9.8 * dt; q.p.y += q.v.y * dt; q.p.x = lerpf(q.p.x, q.sur.x + sin(q.t * 9) * .02 * maxf(0, 1 - q.t), .2); q.p.z = lerpf(q.p.z, q.sur.z, .2); q.b = Forme.rot(sin(q.t * 17) * .25 * maxf(0, .6 - (q.t - q.t0)), q.t * 3)
		if q.p.y < q.sur.y + .135: q.p.y = q.sur.y + .135; q.b = Basis.IDENTITY; q["ok"] = true; Son.ici("verre", q.p, .25, 1.6); return false
		return true
	var a: Vector3 = q.p; q.v.y -= dec.gravite() * dt; q.p += q.v * dt; q.b = Basis(Vector3.UP, dt * 9) * (q.b as Basis).orthonormalized().slerp(Forme.rot(0, q.t * 9), .12)
	for e: Array in bout[q.i]:
		var h: float = e[0].y + .28
		if a.y > h and q.p.y <= h:
			var dd := Vector2(q.p.x - e[0].x, q.p.z - e[0].z).length()
			if dd < RA + .004 + [.022, .012, .0][clampi(int(Sauve.d.force) * -1 + 2, 0, 2)]:
				q["sur"] = e[0]
				q["t0"] = q.t
				q.v = Vector3(0, -1, 0)
				Son.ici("cercle", q.p, .5, 1.8)
				if q.m:
					marque(e[1], e[0] + Vector3(0, .45, 0), "" if e[1] < 10 else "Jackpot ! +10")
					Son.joue("piece" if e[1] < 10 else "bravo", .7)
				return true
			elif dd < RA + .035: q.p.y = h; q.v = Vector3((q.p.x - e[0].x) * 6 + randf_range(-.3, .3), randf_range(.7, 1.3), q.v.z * .35); Son.ici("cercle", q.p, .4, 1.6); return true
	if q.p.y < HB - .02 and q.p.z < -d + .75 and q.p.z > -d - 1.3: Son.ici("bois", q.p, .4, 1.5); return false
	if q.p.z < -d - 1.28: q.p.z = -d - 1.28; q.v.z = absf(q.v.z) * .3
	return q.p.y > .01 and q.t < 5
func fini_vol(q: Dictionary) -> void:
	if not q.get("ok", false):
		reste_la(q, .3)
func plat() -> Dictionary: return {"m": "lance", "pitch": -.26, "fov": 46.0, "suit": .06}
func vise_point(pl: Plat) -> Vector3:
	var r := pl.rayon(); var best := 9.0; var c := pl.sur_plan(Plane(Vector3.UP, HB + .28))
	for e: Array in bout[moi]:
		var p: Vector3 = e[0] + Vector3(0, .28, 0); var u := (p - r[0] as Vector3).cross(r[1]).length()
		if u < best and u < .09: best = u; c = p
	return c
func haut_jet() -> float: return .28
func jet(p: Vector3, c: Vector3, f: float) -> Vector3: return bal(p, c, .28, dec.gravite()) * (1 + (f - 1) * .8)
func cible_test() -> Vector3: return bout[0][8][0] + Vector3(0, .28, 0)
