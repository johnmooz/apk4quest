extends JeuApproche
var coch: RigidBody3D; var d := 7.5; var ray := .039; var lg := 4.0
func _dims() -> void: d = [6.0, 7.5, 9.0][o.dist]; lg = maxf(4.0, n() * .95 + 1.4); but = [5, 7, 13][o.pts]; nb = 3 if n() < 4 else 2; rec = "Entraînement"
func zone() -> Rect2: _dims(); return Rect2(-lg / 2 - .6, -d - 4.2, lg + 1.2, d + 7)
func prepare() -> void:
	_dims(); var f := Forme.new(); var z0 := 1.6; var z1 := -d - 3.2; var c: Color = dec.i.cter; var bois := Color(.55, .38, .24); var x := lg / 2; var nn := 14
	for k in nn: var a := lerpf(z0, z1, float(k) / nn); var b := lerpf(z0, z1, (k + 1.0) / nn); f.quad(Vector3(-x, .012, b), Vector3(x, .012, b), Vector3(x, .012, a), Vector3(-x, .012, a), c.darkened(.03 * (k % 2)), dec.i.terrain)
	for s: float in [-1.0, 1.0]: f.bloc(Vector3(s * (x + .06), .08, (z0 + z1) / 2), Vector3(.12, .16, z0 - z1 + .24), bois, "bois", .015); fixe(Vector3(s * (x + .06), .08, (z0 + z1) / 2), Vector3(.12, .16, z0 - z1 + .24), .5, .3)
	for z: float in [z0 + .06, z1 - .06]: f.bloc(Vector3(0, .08, z), Vector3(lg, .16, .12), bois, "bois", .015); fixe(Vector3(0, .08, z), Vector3(lg, .16, .12), .5, .3)
	for i in n(): f.anneau(place(i) + Vector3(0, .015, 0), .26, .012, coul(i), "laque", Basis.IDENTITY, 28, 5)
	visuel(f, Vector3.ZERO, true); fixe(Vector3(0, -.494, (z0 + z1) / 2), Vector3(lg, 1.012, z0 - z1), dec.i.frot, .05)
	f = Forme.new(); f.sphere(Vector3.ZERO, .021, Color(.95, .42, .12), "vernis", 14); var s := SphereShape3D.new(); s.radius = .021; coch = piece(corps(f.maillage(), [s], .06, .8, .1, .06, dec.i.am * 3)); monte_lots()
	tab = Tableau.new(); add_child(tab); tab.position = Vector3(-x - .9, 1.75, -d * .55); tab.rotation.y = .75; affiche()
func cree(i: int, _k: int) -> RigidBody3D:
	var r: float = [.036, .0375, .0395, .055][perso(i, "taille")]; var c := coul(i); var f := Forme.new(); var m := "acier" if perso(i, "coul") in [8, 9, 10, 11] else "vernis"; f.sphere(Vector3.ZERO, r, c, m, 22)
	var g := c.darkened(.6) if c.v > .4 else c.lightened(.5); var mo := perso(i, "motif"); var e := r * 1.002
	if mo == 1: f.anneau(Vector3.ZERO, e, .0011, g, "acier", Basis.IDENTITY, 30, 4)
	if mo >= 2:
		for q in ([-.22, .22] if mo == 2 else [-.55, -.2, .2, .55]):
			f.anneau(Vector3(0, r * q, 0), e * sqrt(1 - q * q), .0011, g, "acier", Basis.IDENTITY, 30, 4)
	if mo == 3:
		for q in 4:
			f.anneau(Vector3.ZERO, e, .0009, g, "acier", Forme.rot(PI / 2, q * PI / 4), 30, 4)
	var s := SphereShape3D.new(); s.radius = r; var b := corps(f.maillage(), [s], .72 * pow(r / .0375, 3) if r < .05 else 1.4, .8, .12, .04, dec.i.am * 2.2); bruit(b, "sol", "metal", 1.0); return b
func cible_p() -> Vector3: return coch.global_position
func valide(b: RigidBody3D) -> bool: var p := b.global_position; return absf(p.x) < lg / 2 and p.z > -d - 3.2 and p.z < 1.6
func pose_cible(r: RandomNumberGenerator) -> void: pose(coch, Transform3D(Basis.IDENTITY, Vector3(r.randf_range(-1, 1) * (lg / 2 - 1.1), .034, -d + r.randf_range(-.8, .8)))); coch.visible = true
func physique() -> Array: var l := super(); l.append(coch); return l
func garage(i: int, k: int) -> Transform3D: return Transform3D(Basis.IDENTITY, place(i) + Vector3(.3 + k * .12, .06, .55))
func ia(i: int) -> Dictionary:
	var p := place(i) + Vector3(.25, .9, -.4)
	var c := cible_p()
	var dv := (c - p)
	dv.y = 0
	var u := dv.normalized()
	var e := bruit_ia()
	var roule: float = corr.get(i, clampf(5.0 / dec.i.am, 1.0, 4.5))
	var but2 := c - u * roule + Vector3(randfn(0, e * .55), 0, randfn(0, e))
	if (but2 - p).dot(u) < 1.5:
		but2 = p + u * 1.5
	but2.y = .04; return {"pos": Transform3D(Basis.IDENTITY, p), "v": bal(p, but2, .9, dec.gravite()), "w": Vector3(3, 0, 0)}
func apprend(i: int, b: RigidBody3D) -> void: # l'ordinateur corrige sa longueur
	var u := (cible_p() - place(i)).normalized(); var e := (b.global_position - cible_p()).dot(u); corr[i] = clampf(corr.get(i, clampf(5.0 / dec.i.am, 1.0, 4.5)) + clampf(e, -2, 2) * .6, 0, 5.5)
func regle_lancer(v: Vector3, w: Vector3) -> Array: return [v, w.limit_length(25) * .6]
# ---------- écran plat
func plat() -> Dictionary: return {"m": "lance", "pitch": -.17, "fov": 48.0, "suit": .10}
func haut_jet() -> float: return .75
func jet_w() -> Vector3: return Vector3(12, 0, 0)
