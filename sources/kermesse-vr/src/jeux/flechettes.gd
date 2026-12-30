extends JeuJets
const SECT := [20, 1, 18, 4, 13, 6, 10, 15, 2, 17, 3, 19, 7, 16, 8, 11, 14, 9, 12, 5]
var d := 2.4; var RB := .32; var ht := 1.62; var pose: Array = []
func zone() -> Rect2: d = [2.0, 2.4, 3.0][o.dist]; esp = 1.7; var w := maxf(4.0, n() * esp + .8); return Rect2(-w / 2, -d - 1.2, w, d + 3)
func prepare() -> void:
	nb = [9, 15, 21][o.nb]; mot = "Fléchettes"; RB = [.42, .32, .23][o.taille]; rec = "%d fléchettes, cible %s" % [nb, ["géante", "moyenne", "réelle"][o.taille]]; var f := Forme.new()
	for i in n():
		var x := x_de(i); var c := coul(i); var z := -d; f.bloc(Vector3(x, 1.45, z - .10), Vector3(1.35, 2.3, .1), Color(.40, .25, .16), "lattes", .02); f.bloc(Vector3(x, 2.62, z - .06), Vector3(1.45, .12, .2), c, "laque", .02); f.bloc(Vector3(x, .30, z - .06), Vector3(1.45, .12, .2), c, "laque", .02)
		f.cyl(Vector3(x, ht, z - .03), RB * 1.28, RB * 1.28, .05, Color(.10, .10, .11), "caoutchouc", Forme.rot(PI / 2), 48)
		for s in 20:
			var a := PI / 2 - TAU * s / 20
			for r: Array in [[.08, .56, 0], [.56, .64, 1], [.64, .93, 0], [.93, 1.0, 1]]:
				var co: Color = [[Color(.95, .90, .76), Color(.12, .11, .12)], [Color(.10, .52, .28), Color(.84, .15, .13)]][r[2]][(s + 1) % 2]
				for q in 3: var a0 := a - PI / 20 + PI / 10 * q / 3; var a1 := a0 + PI / 30; f.quad(Vector3(x + cos(a1) * RB * r[1], ht + sin(a1) * RB * r[1], z), Vector3(x + cos(a0) * RB * r[1], ht + sin(a0) * RB * r[1], z), Vector3(x + cos(a0) * RB * r[0], ht + sin(a0) * RB * r[0], z), Vector3(x + cos(a1) * RB * r[0], ht + sin(a1) * RB * r[0], z), co, "mat")
			f.baton(Vector3(x, ht, z + .002) + Vector3(cos(a + PI / 20), sin(a + PI / 20), 0) * RB * .08, Vector3(x, ht, z + .002) + Vector3(cos(a + PI / 20), sin(a + PI / 20), 0) * RB, .0016, Color(.8, .82, .85), "chrome", 4); Kit.etiquette(self, app.f_gras, Vector3(x + cos(a) * RB * 1.14, ht + sin(a) * RB * 1.14, z + .002), str(SECT[s]), RB * .17, Kit.CR, 0, false)
		for r: float in [.08, .56, .64, .93, 1.0]: f.anneau(Vector3(x, ht, z + .002), RB * r, .0018, Color(.8, .82, .85), "chrome", Forme.rot(PI / 2), 48, 4)
		f.disque(Vector3(x, ht, z + .001), RB * .08, Color(.10, .52, .28), "mat", Forme.rot(PI / 2), 20); f.disque(Vector3(x, ht, z + .003), RB * .038, Color(.84, .15, .13), "mat", Forme.rot(PI / 2), 16)
		for s: float in [-1.0, 1.0]: f.cyl(Vector3(x + s * .60, 2.35, z + .02), .05, .09, .12, Color(.95, .78, .4), "or", Basis.IDENTITY, 14); f.sphere(Vector3(x + s * .60, 2.28, z + .02), .045, Color(1, .92, .7), "lum", 10)
		f.boite(Vector3(x, .012, .0), Vector3(.9, .006, .05), c, "laque")
	visuel(f); tab = Tableau.new(1.2, .85); add_child(tab); tab.position = Vector3(-zone().size.x / 2 + .1, 1.7, -d + .3); tab.rotation.y = .6; _init_score(); arme_jets()
func objet(i: int) -> Mesh:
	var f := Forme.new(); var c := coul(i); f.cyl(Vector3(0, 0, -.045), .0042, .0008, .035, Color(.8, .82, .86), "chrome", Forme.rot(-PI / 2), 8); f.cyl(Vector3(0, 0, -.005), .0042, .0058, .05, Color(.86, .70, .30), "or", Forme.rot(-PI / 2), 12); f.cyl(Vector3(0, 0, .045), .0035, .0030, .05, c.darkened(.3), "plastique", Forme.rot(PI / 2), 8)
	for k in 4: f.pousse(Transform3D(Forme.rot(0, 0, k * PI / 2 + PI / 4), Vector3.ZERO)); f.plaque(PackedVector2Array([Vector2(.0, .06), Vector2(.022, .075), Vector2(.022, .10), Vector2(0, .115)]), .0012, Vector3.ZERO, c, "laque", Forme.rot(PI / 2)); f.retire()
	f.pousse(Transform3D.IDENTITY); f.retire(); return f.maillage()
func offre() -> Transform3D: return Transform3D(Forme.rot(.2), Vector3(x_de(moi) + .30, 1.15, -.35))
func prise_o() -> Transform3D: return Transform3D(Basis.IDENTITY, Vector3(0, .01, -.07))
func mul() -> float: return 1.35
func regle_jet(q: Dictionary) -> void: q.b = Forme.vers((q.v as Vector3).normalized()) * Forme.rot(-PI / 2)
func pas(q: Dictionary, dt: float) -> bool:
	q.v.y -= dec.gravite() * dt; q.p += q.v * dt; q.b = Forme.vers((q.v as Vector3).normalized()) * Forme.rot(PI / 2)
	if q.p.z < -d + .06:
		var x := x_de(q.i)
		var r := Vector2(q.p.x - x, q.p.y - ht)
		q.p.z = -d + .055
		q["plante"] = absf(r.x) < .67 and q.p.y > .3 and q.p.y < 2.6
		Son.ici("planter", q.p, .9, 1.7)
		if q.plante and q.m:
			_points(r / RB, q.p)
		return false
	return q.p.y > .02 and q.t < 3
func _points(r: Vector2, p: Vector3) -> void:
	var l := r.length(); var v: int = SECT[posmod(roundi((PI / 2 - r.angle()) / TAU * 20), 20)]
	if l < .042: marque(50, p + Vector3(0, .1, .1), "Dans le mille ! 50"); Son.joue("bravo", .6)
	elif l < .085: marque(25, p + Vector3(0, .1, .1))
	elif l > 1.01: flotte(p + Vector3(0, .1, .1), "0", Color(1, .5, .4), .6)
	elif l > .56 and l < .64: marque(v * 3, p + Vector3(0, .1, .1), "Triple %d ! +%d" % [v, v * 3]); Son.joue("piece", .7)
	elif l > .93: marque(v * 2, p + Vector3(0, .1, .1), "Double %d ! +%d" % [v, v * 2]); Son.joue("piece", .6)
	else: marque(v, p + Vector3(0, .1, .1))
func fini_vol(q: Dictionary) -> void:
	if q.get("plante", false):
		pose.append(q.n)
		if pose.size() > 6: pose.pop_front().queue_free()
	else: reste_la(q, 1.0)
func plat() -> Dictionary: return {"m": "lance", "pitch": 0.0, "fov": 40.0, "suit": .05}
func vise_point(pl: Plat) -> Vector3: return pl.sur_plan(Plane(Vector3.BACK, -d + .055))
func jet(p: Vector3, c: Vector3, f: float) -> Vector3: return tendu(p, c, 7.5, dec.gravite()) * (1 + (f - 1) * .6)
func cible_test() -> Vector3: return Vector3(x_de(0), ht + RB * .6, -d)
