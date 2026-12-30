extends JeuApproche
var maitre: RigidBody3D; var d := 4.0; var pl := .7
const YP := .05
func _dims() -> void: d = [3.0, 4.0, 5.0][o.dist]; pl = [.6, .7, 1.0][o.pl]; but = [5, 7, 12][o.pts]; nb = 6 if n() < 3 else 4 if n() < 4 else 3; rec = "Entraînement"
func zone() -> Rect2: _dims(); return Rect2(-3.2, -d - 2.6, 6.4, d + 5)
func prepare() -> void:
	_dims(); var f := Forme.new(); var c: Color = dec.i.cter; var w := maxf(2.6, n() * .95 + .8) / 2
	f.quad(Vector3(-w, .008, -d - 1.6), Vector3(w, .008, -d - 1.6), Vector3(w, .008, 1.4), Vector3(-w, .008, 1.4), c, dec.i.terrain)
	for k in 5: f.bloc(Vector3((k - 2) * pl / 5, YP / 2 + .004, -d), Vector3(pl / 5 - .002, YP - .008, pl), Color(.86, .70, .48).darkened(.04 * (k % 3)), "fil", .003)
	for s: float in [-1.0, 1.0]: f.bloc(Vector3(0, .012, -d + s * pl * .36), Vector3(pl, .024, .07), Color(.6, .44, .28), "bois")
	for i in n(): f.boite(place(i) + Vector3(0, .012, -.28), Vector3(.7, .01, .05), coul(i))
	visuel(f); fixe(Vector3(0, YP / 2, -d), Vector3(pl, YP, pl), .62, .06, Basis.IDENTITY, "choc")
	maitre = piece(_disque(Color(.92, .72, .26), .028, .013, .2)); monte_lots(); tab = Tableau.new(); add_child(tab); tab.position = Vector3(-w - .7, 1.7, -d * .8); tab.rotation.y = .6; affiche()
func _disque(c: Color, r: float, h: float, m: float) -> RigidBody3D:
	var f := Forme.new(); f.tour([Vector2(0, -h / 2), Vector2(r - .003, -h / 2), Vector2(r, -h / 2 + .003), Vector2(r, h / 2 - .003), Vector2(r - .003, h / 2), Vector2(r * .72, h / 2), Vector2(r * .68, h / 2 - .0015), Vector2(0, h / 2 - .0015)], Vector3.ZERO, c, "fonte" if c.v < .3 else "acier", 26, Basis.IDENTITY, 1, true); f.anneau(Vector3(0, h / 2, 0), r * .4, .0015, c.lightened(.35), "acier", Basis.IDENTITY, 20, 4)
	var s := CylinderShape3D.new(); s.radius = r; s.height = h; s.margin = .002; var b := corps(f.maillage(), [s], m, .8, .05, .05, 1.2); bruit(b, "sol", "fer", 1.1); return b
func cree(i: int, _k: int) -> RigidBody3D: return _disque(coul(i), .046, .016, .45)
func cible_p() -> Vector3: return maitre.global_position
func valide(b: RigidBody3D) -> bool: var p := b.global_position; return absf(p.x) < pl / 2 + .02 and absf(p.z + d) < pl / 2 + .02 and p.y > YP * .7
func pose_cible(r: RandomNumberGenerator) -> void: pose(maitre, Transform3D(Basis.IDENTITY, Vector3(r.randf_range(-.22, .22) * pl, YP + .008, -d + r.randf_range(-.22, .22) * pl))); maitre.visible = true
func physique() -> Array: var l := super(); l.append(maitre); return l
func garage(i: int, k: int) -> Transform3D: return Transform3D(Basis.IDENTITY, place(i) + Vector3(.42, .02 + k * .017, .35))
func tenue(m: Main) -> Transform3D: return Transform3D(Basis(Vector3.UP, m.global_rotation.y), m.global_transform * prise)
func regle_lancer(v: Vector3, _w: Vector3) -> Array: return [v, Vector3(0, 9, 0)]
func ia(i: int) -> Dictionary:
	var p := place(i) + Vector3(.22, .85, -.4); var c := cible_p(); var e := bruit_ia() * .55; var u := (c - p).normalized(); var but2: Vector3 = c - u * corr.get(i, .12) + Vector3(randfn(0, e * .6), .02, randfn(0, e)); return {"pos": Transform3D(Basis.IDENTITY, p), "v": bal(p, but2, .7, dec.gravite()), "w": Vector3(0, 9, 0)}
func apprend(i: int, b: RigidBody3D) -> void:
	if valide(b):
		corr[i] = clampf(corr.get(i, .12) + clampf((b.global_position - cible_p()).dot((cible_p() - place(i)).normalized()), -.4, .4) * .5, -.1, .6)
# ---------- écran plat
func plat() -> Dictionary: return {"m": "lance", "pitch": -.2, "fov": 48.0, "suit": .10}
func haut_jet() -> float: return .6
