extends JeuApproche
var L := 4.5; var zf := -5.0; const H := .86; const W := .62; const ZL := -1.05; var mu := .12
func _dims() -> void: L = [3.0, 4.5, 6.0][o.long]; zf = -.35 - L; max_m = [3, 5, 7][o.man]; nb = 4 if n() < 4 else 3; mu = [.13, .05, .2][o.surf]; rec = ["Bois", "Glace", "Ardoise"][o.surf]
func zone() -> Rect2: _dims(); return Rect2(-2.6, zf - 2, 5.2, L + 4.6)
func place(i: int) -> Vector3: return Vector3(0, 0, .25) if i == courant or _libre(i) else Vector3((1 if i % 2 else -1) * 1.0, 0, .1 - (i / 2) * .9)
func angle(i: int) -> float: return 0.0 if i == courant or _libre(i) else (PI / 2 if i % 2 else -PI / 2) * .8
func prepare() -> void:
	_dims(); var f := Forme.new(); var zc := (-.35 + zf) / 2; var bois := Color(.42, .22, .12); var cs := [Color(.86, .62, .36), Color(.80, .93, 1), Color(.26, .28, .31)][o.surf] as Color; var ms: String = ["vernis", "laque", "pierre"][o.surf]
	for k in 6: f.boite(Vector3(0, H - .02, -.35 - (k + .5) * L / 6), Vector3(W, .04, L / 6), cs.darkened(.02 * (k % 2)), ms, Basis.IDENTITY, 1.0)
	for k in 3: f.boite(Vector3(0, H + .0006, zf + .10 + k * .22), Vector3(W, .001, .012), [Color(.85, .2, .15), Color(.95, .7, .2), Color(.2, .5, .45)][k], "mat")
	f.boite(Vector3(0, H + .0006, ZL), Vector3(W, .001, .02), Color(.1, .1, .1), "mat")
	for s: float in [-1.0, 1.0]:
		f.bloc(Vector3(s * (W / 2 + .16), H - .16, zc), Vector3(.05, .26, L + .5), bois, "vernis", .012); f.boite(Vector3(s * (W / 2 + .07), H - .22, zc), Vector3(.13, .02, L + .4), Color(.12, .32, .26), "feutre"); fixe(Vector3(s * (W / 2 + .16), H - .1, zc), Vector3(.05, .34, L + .5), .5, .1); fixe(Vector3(s * (W / 2 + .07), H - .22, zc), Vector3(.13, .02, L + .4), .8, 0)
		for z: float in [-.6, zf + .4]: f.bloc(Vector3(s * .28, (H - .3) / 2, z), Vector3(.12, H - .3, .12), bois, "vernis", .015)
	f.bloc(Vector3(0, H - .16, zf - .28), Vector3(W + .37, .26, .05), bois, "vernis", .012); f.boite(Vector3(0, H - .22, zf - .13), Vector3(W, .02, .26), Color(.12, .32, .26), "feutre"); fixe(Vector3(0, H - .1, zf - .28), Vector3(W + .37, .34, .05), .5, .1); fixe(Vector3(0, H - .22, zf - .13), Vector3(W, .02, .26), .8, 0); f.bloc(Vector3(0, H - .2, zc), Vector3(W - .02, .3, L - .02), bois.darkened(.3), "bois")
	visuel(f); fixe(Vector3(0, H - .05, zc), Vector3(W, .1, L), mu, 0); monte_lots(); tab = Tableau.new(1.3, .9); add_child(tab); tab.position = Vector3(-1.25, 1.6, zf - .4); tab.rotation.y = .3; affiche()
func cree(i: int, _k: int) -> RigidBody3D:
	var r: float = [.026, .031, .037][perso(i, "taille")]; var h := .024; var f := Forme.new(); var c := coul(i)
	f.tour([Vector2(0, -h / 2), Vector2(r - .002, -h / 2), Vector2(r, -h / 2 + .002), Vector2(r, h / 2 - .003), Vector2(r - .003, h / 2), Vector2(r * .8, h / 2)], Vector3.ZERO, Color(.8, .81, .84), "chrome", 26, Basis.IDENTITY, 1, true); f.tour([Vector2(r * .8, h / 2), Vector2(r * .76, h / 2 + .003), Vector2(0, h / 2 + .003)], Vector3.ZERO, c, "plastique", 26, Basis.IDENTITY, 1, true)
	var s := CylinderShape3D.new(); s.radius = r; s.height = h; s.margin = .002; var b := corps(f.maillage(), [s], .34, 1.0, .25, 0, .3); b.axis_lock_angular_x = false; bruit(b, "bois", "hockey", .8); return b
func dist(b: RigidBody3D) -> float: return absf(b.global_position.z - zf)
func valide(b: RigidBody3D) -> bool: return b.global_position.y > H - .01 and b.global_position.z < ZL
func garage(i: int, k: int) -> Transform3D: return Transform3D(Basis.IDENTITY, Vector3((1 if i % 2 else -1) * (W / 2 + .07), H - .195, -.55 - k * .09 - (i / 2) * .5))
func presente(_i: int) -> Transform3D: return Transform3D(Basis.IDENTITY, Vector3(0, H + .0125, -.6))
func tenue(m: Main) -> Transform3D: var p := m.global_position; return Transform3D(Basis.IDENTITY, Vector3(clampf(p.x, -W / 2 + .04, W / 2 - .04), H + .0125, clampf(p.z, ZL, -.40)))
func _actif(dt: float) -> void:
	if ph == "tient" and main_t.global_position.z < ZL and main_t.elan().z < -.3:
		var v := main_t.elan(); main_t.tient = false; main_t.vibre(.5, .05); var tr := tenue(main_t); _lache({"pos": tr, "v": Vector3(v.x, 0, v.z) * .95}); return
	super(dt)
func regle_lancer(v: Vector3, _w: Vector3) -> Array: return [Vector3(v.x, 0, v.z) / gain() * .95, Vector3.ZERO]
func pendant_vol(_dt: float) -> void:
	if proj and proj.global_position.y < H - .05 and not proj.has_meta("tb"): proj.set_meta("tb", 1); Son.joue("oh", .4)
func commence(i: int) -> void:
	super(i)
	if proj:
		proj.remove_meta("tb")
		for q in n():
			if j[q].ordi:
				app.pose_bot(q, Vector3(-1.0, 0, -.6 - q * .5), -PI / 2 * .8)
func ia(i: int) -> Dictionary:
	var e := bruit_ia() * .5; var dd: float = (-.9 - zf) - .1 + randfn(0, e) - corr.get(i, .05); var x := randf_range(-.18, .18); return {"pos": Transform3D(Basis.IDENTITY, Vector3(x, H + .0125, -.9)), "v": Vector3(randfn(0, .02), 0, -sqrt(2 * mu * dec.gravite() * maxf(dd, .3)))}
func apprend(i: int, b: RigidBody3D) -> void: corr[i] = clampf(corr.get(i, .05) + (.08 if not valide(b) else -(dist(b) - .1) * .3), -.4, .5)

func _libre(i: int) -> bool: return n() == 1 or (courant < 0 and i == 0) or range(n()).all(func(k: int) -> bool: return k == i or j[k].ordi)
# ---------- écran plat
func plat() -> Dictionary: return {"m": "lance", "cam": Vector3(0, 1.62, .25), "pitch": -.30, "fov": 46.0, "suit": .05}
func vise_point(pl: Plat) -> Vector3: var c := pl.sur_plan(Plane(Vector3.UP, H)); return Vector3(clampf(c.x, -W / 2 + .05, W / 2 - .05), H + .004, clampf(c.z, zf, ZL - .2))
func fac() -> float: return .95
func jet(p: Vector3, c: Vector3, f: float) -> Vector3: var d := (c - Vector3(clampf(p.x, -W / 2 + .04, W / 2 - .04), 0, clampf(p.z, ZL, -.40))) * Vector3(1, 0, 1); return d.normalized() * sqrt(2 * mu * dec.gravite() * d.length()) * f
