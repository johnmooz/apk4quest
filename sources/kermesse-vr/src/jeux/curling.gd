extends JeuApproche
const RP := .145; const ZL := -1.6; var L := 13.0; const MU := .032; var balai := 0.0; var bal_n: MeshInstance3D; var av := {}; var rec_l := 0.0
func _dims() -> void: L = [9.0, 13.0, 17.0][o.long]; max_m = [2, 3, 5][o.man]; nb = 4 if n() < 4 else 2; rec = ["9 m", "13 m", "17 m"][o.long]
func zone() -> Rect2: _dims(); return Rect2(-3.0, -L - 4.0, 6.0, L + 6.5)
func cible_p() -> Vector3: return Vector3(0, .03, -L)
func place(i: int) -> Vector3: return Vector3(0, 0, .45) if i == courant or _libre(i) else Vector3((1 if i % 2 else -1) * 2.55, 0, -.8 - (i / 2) * 1.2)
func angle(i: int) -> float: return 0.0 if i == courant or _libre(i) else (PI / 2 if i % 2 else -PI / 2) * .7
func _libre(i: int) -> bool: return n() == 1 or (courant < 0 and i == 0) or range(n()).all(func(k: int) -> bool: return k == i or j[k].ordi)
func prepare() -> void:
	_dims(); var f := Forme.new(); var zc := -L / 2 - .2; var lg := L + 5.0; f.boite(Vector3(0, .012, zc), Vector3(3.9, .024, lg), Color(.86, .94, 1), "laque")
	for q: Array in [[1.45, Color(.18, .42, .82)], [1.0, Color(.95, .97, 1)], [.55, Color(.86, .18, .16)], [.17, Color(.97, .98, 1)]]: f.disque(Vector3(0, .0245 + (1.5 - q[0]) * .0006, -L), q[0], q[1], "laque", Basis.IDENTITY, 56)
	for z: float in [ZL, -L + 3.2, -L, -L - 1.75]: f.boite(Vector3(0, .0262, z), Vector3(3.9, .001, .05 if z != -L else .02), Color(.8, .2, .2) if z == ZL or z == -L + 3.2 else Color(.2, .3, .5), "mat")
	f.boite(Vector3(0, .0262, zc), Vector3(.02, .001, lg), Color(.2, .3, .5), "mat")
	for s: float in [-1.0, 1.0]:
		f.bloc(Vector3(s * 2.05, .11, zc), Vector3(.18, .22, lg + .2), [Color(.82, .20, .18), Color(.15, .36, .70)][int(s > 0)], "laque", .05); fixe(Vector3(s * 2.05, .15, zc), Vector3(.2, .5, lg), .3, .3)
		for k in 7: f.baton(Vector3(s * 2.45, 0, .5 - k * L / 6), Vector3(s * 2.45, 1.9, .5 - k * L / 6), .03, Kit.CR, "laque", 10); f.plaque(PackedVector2Array([Vector2(0, 0), Vector2(.55, -.02), Vector2(.42, .16), Vector2(.55, .34), Vector2(0, .34)]), .012, Vector3(s * 2.45, 1.5, .5 - k * L / 6), Cat.coul([0, 5, 2, 3, 1, 6, 7][k]), "tissu", Forme.rot(0, 0 if s > 0 else PI))
	f.bloc(Vector3(0, .11, zc - lg / 2 - .1), Vector3(4.2, .22, .18), Color(.95, .8, .3), "laque", .05); fixe(Vector3(0, .15, zc - lg / 2 - .1), Vector3(4.2, .5, .2), .3, .1); visuel(f); fixe(Vector3(0, -.026, zc), Vector3(4.1, .1, lg), MU, 0); monte_lots()
	f = Forme.new(); f.baton(Vector3(0, .05, 0), Vector3(0, 1.25, .55), .014, Color(.85, .3, .2), "laque", 10); f.bloc(Vector3(0, .03, 0), Vector3(.24, .045, .08), Color(.95, .9, .5), "tissu", .012); bal_n = visuel(f); bal_n.visible = false; tab = Tableau.new(1.4, 1.0); add_child(tab); tab.position = Vector3(-2.9, 1.7, -L * .55); tab.rotation.y = .7; affiche()
func cree(i: int, _k: int) -> RigidBody3D:
	var f := Forme.new(); var c := coul(i); f.tour([Vector2(0, -.055), Vector2(.09, -.055), Vector2(.135, -.035), Vector2(RP, 0), Vector2(.135, .036), Vector2(.09, .056), Vector2(0, .056)], Vector3.ZERO, Color(.56, .58, .62), "pierre", 36); f.tour([Vector2(.1445, -.012), Vector2(.1455, .0), Vector2(.1445, .012)], Vector3.ZERO, Color(.92, .93, .95), "laque", 36); f.cyl(Vector3(0, .060, 0), .095, .085, .012, c, "plastique", Basis.IDENTITY, 30); f.baton(Vector3(0, .06, .035), Vector3(0, .115, .035), .014, c, "plastique", 12); f.baton(Vector3(0, .115, .045), Vector3(0, .115, -.075), .016, c, "plastique", 12); f.sphere(Vector3(0, .115, -.075), .016, c, "plastique", 10)
	var s := CylinderShape3D.new(); s.radius = RP; s.height = .112; s.margin = .004; var b := corps(f.maillage(), [s], 18, 1.0, .75, 0, .6); b.axis_lock_angular_x = true; b.axis_lock_angular_z = true; bruit(b, "bois", "hockey", 1.0); return b
func valide(b: RigidBody3D) -> bool: return dist(b) < 1.45 + RP
func dist(b: RigidBody3D) -> float: var d := b.global_position - cible_p(); return Vector2(d.x, d.z).length()
func garage(i: int, k: int) -> Transform3D: return Transform3D(Basis.IDENTITY, Vector3((1 if i % 2 else -1) * (2.45 + (i / 2) * .32), .058, 1.3 - k * .34))
func presente(_i: int) -> Transform3D: return Transform3D(Basis.IDENTITY, Vector3(.25, .082, -.35))
func tenue(m: Main) -> Transform3D: var p := m.global_position; return Transform3D(Basis(Vector3.UP, clampf(m.global_rotation.y, -.8, .8)), Vector3(clampf(p.x, -1.7, 1.7), .082, clampf(p.z, ZL, .3)))
func _actif(dt: float) -> void:
	if ph == "tient" and main_t.global_position.z < ZL and main_t.elan().z < -.3: var v := main_t.elan() * gain(); main_t.tient = false; var tr := tenue(main_t); var r := regle_lancer(v, main_t.rotation_elan()); _lache({"pos": tr, "v": r[0], "w": r[1]}); return
	super(dt)
func regle_lancer(v: Vector3, w: Vector3) -> Array: return [(Vector3(v.x, 0, v.z)).limit_length(5.5), Vector3(0, clampf(w.y, -4, 4) * .5, 0)]
func pendant_vol(dt: float) -> void: ## balayer devant la pierre la fait aller plus loin
	t_max = 24
	if j[courant].ordi or not proj:
		bal_n.visible = false
		return
	var v := proj.linear_velocity; var h := Vector3(v.x, 0, v.z); bal_n.visible = h.length() > .25 and proj.position.z < ZL; var e := 0.0
	if app.plat: e = clampf(absf(app.plat.vcur.x) * .55 + (.35 if app.plat.tir_d else 0.0), 0, 1)
	else:
		for k in 2:
			e = maxf(e, clampf((app.mains[k] as Main).elan().length() * .45 - .2, 0, 1))
	balai = lerpf(balai, e, dt * 6)
	if bal_n.visible:
		bal_n.position = Vector3(proj.position.x + sin(t * (4 + balai * 22)) * .16 * (.2 + balai), .026, proj.position.z - .34)
		if balai > .3 and int(t * 9) != int((t - dt) * 9):
			Son.ici("sol", app.pos_joueur() + Vector3(0, 1, -1), .15 * balai, 2.4)
	if h.length() > .1: proj.linear_velocity += h.normalized() * balai * MU * dec.gravite() * .55 * dt
	proj.linear_velocity += Vector3(proj.angular_velocity.y * -.012, 0, 0) * dt * minf(h.length(), 1.5)
func applique(d: Dictionary) -> void: bal_n.visible = false; super(d)
func ia(i: int) -> Dictionary: var e := bruit_ia() * .9; var dd: float = (L - .5) + randfn(0, e) - corr.get(i, .0); var c := randfn(0, e * .35); return {"pos": Transform3D(Basis.IDENTITY, Vector3(0, .082, -.5)), "v": Vector3(c / dd, 0, -1) * sqrt(2 * MU * dec.gravite() * maxf(dd, 2))}
func apprend(i: int, b: RigidBody3D) -> void: corr[i] = clampf(corr.get(i, .0) + ((-b.position.z) - L) * .5, -1.5, 1.5)
func plat() -> Dictionary: return {"m": "lance", "cam": Vector3(0, 1.55, .5), "pitch": -.16, "fov": 42.0, "suit": .04}
func fac() -> float: return gain()
func vise_point(pl: Plat) -> Vector3:
	var c := pl.sur_plan(Plane(Vector3.UP, .03))
	if c.z > -3: c = Vector3(0, .03, -L)
	return Vector3(clampf(c.x, -1.7, 1.7), .03, clampf(c.z, -L - 2, -4))
func jet(p: Vector3, c: Vector3, f: float) -> Vector3: var d := (c - Vector3(clampf(p.x, -1.7, 1.7), 0, clampf(p.z, ZL, .3))) * Vector3(1, 0, 1); return d.normalized() * sqrt(2 * MU * dec.gravite() * d.length()) * (1 + (f - 1) * .55)
func main_plat(pl: Plat, dt: float) -> void:
	super(pl, dt)
	if ph == "vol" and courant == moi and proj:
		pl.prof["suiv"] = 1
func cible_test() -> Vector3: return cible_p()
