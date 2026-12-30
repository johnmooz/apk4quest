extends JeuTours
var q: Array[RigidBody3D] = []; var bat: Array = []; var sc: Array = []; var rat: Array = []; var tot := 50; var d := 3.5; var elim: Array = []; var coups := 0
const POS := [[-.5, 0, 1], [.5, 0, 2], [-1, 1, 3], [0, 1, 10], [1, 1, 4], [-1.5, 2, 5], [-.5, 2, 11], [.5, 2, 12], [1.5, 2, 6], [-1, 3, 7], [0, 3, 9], [1, 3, 8]]
const HQ := .19
func _dims() -> void: d = [2.5, 3.5, 5.0][o.dist]; tot = [30, 40, 50][o.but]
func zone() -> Rect2: _dims(); return Rect2(-3.4, -d - 4, 6.8, d + 6.4)
func prepare() -> void:
	_dims(); var f := Forme.new(); f.quad(Vector3(-2.6, .008, -d - 3.4), Vector3(2.6, .008, -d - 3.4), Vector3(2.6, .008, 1.6), Vector3(-2.6, .008, 1.6), dec.i.cter, dec.i.terrain)
	var b0 := Color(.62, .46, .30)
	f.bloc(Vector3(0, .05, -.05), Vector3(maxf(1.6, n() * .95), .1, .08), b0, "bois")
	for s: float in [-1.0, 1.0]:
		f.bloc(Vector3(s * maxf(.8, n() * .475), .05, .1), Vector3(.08, .1, .38), b0, "bois")
	visuel(f)
	for k in 12:
		var c := [Color(.90, .74, .52), Color(.52, .34, .20), Cat.coul(k)][o.bois] as Color; f = Forme.new(); var r := .036; f.cyl(Vector3(0, -.012, 0), r, r, HQ - .024, c, "fil", Basis.IDENTITY, 18, true)
		f.pousse(Transform3D(Forme.rot(-.0), Vector3(0, HQ / 2 - .024, 0))); f.plaque(PackedVector2Array([Vector2(-r, 0), Vector2(r, 0), Vector2(r, .001), Vector2(-r, .001)]), .001, Vector3.ZERO, c, "fil")
		var haut := Color(.97, .90, .76); var sg := 18
		for z in sg: # biseau vers le joueur
			var a := TAU * z / sg; var e := TAU * (z + 1) / sg; var P := func(t: float) -> Vector3: return Vector3(cos(t) * r, .034 - (sin(t) + 1) * .017, sin(t) * r)
			f.tri(Vector3(0, .017, 0), P.call(a), P.call(e), haut, "fil"); f.quad(P.call(e), P.call(a), Vector3(cos(a) * r, 0, sin(a) * r), Vector3(cos(e) * r, 0, sin(e) * r), c, "fil")
		f.retire(); var s := CylinderShape3D.new(); s.radius = r; s.height = HQ; var b := corps(f.maillage(), [s], .32, .6, .15, .1, .9); bruit(b, "sol", "bois", .9); b.set_meta("num", POS[k][2])
		var l := Label3D.new(); l.text = str(POS[k][2]); l.font = app.f_titre; l.font_size = 64; l.outline_size = 0; l.pixel_size = .0007; l.modulate = Color(.15, .10, .08); l.position = Vector3(0, HQ / 2 - .024 + .0185, 0); l.rotation = Vector3(-PI / 2 + .443, 0, 0); b.add_child(l); piece(b); q.append(b); pose(b, _dep(k))
	for i in n():
		f = Forme.new()
		f.cyl(Vector3.ZERO, .034, .034, .24, Color(.86, .68, .46), "fil", Basis.IDENTITY, 18)
		for y: float in [-.08, .08]:
			f.cyl(Vector3(0, y, 0), .0345, .0345, .03, coul(i), "laque", Basis.IDENTITY, 18, false)
		var s := CylinderShape3D.new(); s.radius = .034; s.height = .24; var b := corps(f.maillage(), [s], .55, .55, .15, .05, .7); bruit(b, "sol", "bois", 1.1); piece(b); bat.append(b); pose(b, _rep(i)); sc.append(0); rat.append(0); elim.append(false)
	tab = Tableau.new(); add_child(tab); tab.position = Vector3(-2.9, 1.7, -d * .8); tab.rotation.y = .65; affiche()
func _dep(k: int) -> Transform3D: return Transform3D(Basis.IDENTITY, Vector3(POS[k][0] * .078, HQ / 2 + .009, -d - POS[k][1] * .07))
func _rep(i: int) -> Transform3D: return Transform3D(Forme.rot(0, 0, PI / 2), place(i) + Vector3(.1, .05, .5))
func demarre() -> void: attend(.5, func() -> void: commence(0))
func projectile(i: int) -> RigidBody3D: return bat[i]
func presente(i: int) -> Transform3D: return Transform3D(Forme.rot(0, 0, PI / 2), place(i) + Vector3(.3, .92, -.38))
func prise_a(_m: Main) -> void: prise = Vector3(0, 0, -.02); prise_b = Forme.rot(0, 0, PI / 2)
func physique() -> Array: var l: Array = q.duplicate(); l.append(proj); return l
func regle_lancer(v: Vector3, w: Vector3) -> Array: return [v, w.limit_length(9) * .7]
func resout() -> Dictionary: return {"t": q.filter(func(b: RigidBody3D) -> bool: return b.global_basis.y.y < .8).map(func(b: RigidBody3D) -> int: return b.get_meta("num"))}
func applique(e: Dictionary) -> void:
	ph = "calme"; coups += 1; var tb: Array = e.get("t", []); var s: int = tb[0] if tb.size() == 1 else tb.size(); var i := courant
	if s == 0: rat[i] += 1; Son.joue("oh", .5)
	else: rat[i] = 0; sc[i] += s; Son.joue("piece")
	var tx := "+%d" % s if s else "Raté"
	if sc[i] > tot: sc[i] = tot / 2; tx = "Trop ! Retour à %d" % sc[i]
	if rat[i] >= 3 and n() > 1: elim[i] = true; tx = "Trois ratés : %s est éliminé" % j[i].nom
	dit(tx, "", 1.6); affiche(); attend(1.3, _releve)
func _releve() -> void:
	for b in q:
		var p := b.global_position; p.x = clampf(p.x, -2.4, 2.4); p.z = clampf(p.z, -d - 3.2, -1.4); p.y = HQ / 2 + .009; var tr := Transform3D(Basis.IDENTITY, p); pose(b, tr)
	for a in 12:
		for b in a:
			var v := q[a].global_position - q[b].global_position
			if v.length() < .078:
				pose(q[a], q[a].global_transform.translated((v.normalized() if v.length() > .001 else Vector3.RIGHT) * (.08 - v.length())))
	pose(bat[courant], _rep(courant)); var viv := range(n()).filter(func(i: int) -> bool: return not elim[i])
	if sc[courant] == tot or (n() > 1 and viv.size() <= 1) or (n() == 1 and coups >= 30):
		if n() == 1: termine([coups] if sc[0] == tot else [99], true, "lancers", "%d points" % tot)
		else: termine(sc.map(func(x: int) -> int: return x) if sc[courant] == tot else range(n()).map(func(i: int) -> int: return 0 if elim[i] else sc[i] + 1))
		return
	var s := courant
	for k in n():
		s = (s + 1) % n()
		if not elim[s]: break
	commence(s)
func affiche() -> void:
	if tab:
		tab.met("Mölkky", range(n()).map(func(i: int) -> Array: return [j[i].nom, "éliminé" if elim[i] else "%d %s" % [sc[i], "x".repeat(rat[i])]]), "Il faut faire %d pile. Trois ratés de suite : éliminé." % tot if n() > 1 else "%d lancers. Il faut faire %d pile." % [coups, tot], courant)
func ia(i: int) -> Dictionary:
	var veut: int = tot - sc[i]; var c := q[3].global_position
	for b in q:
		if (veut <= 12 and b.get_meta("num") == veut) or (veut > 12 and b.get_meta("num") == 12 and int(o.niv) == 2):
			c = b.global_position
	var p := place(i) + Vector3(.2, .8, -.4); var e: float = [.30, .16, .07][mini(int(o.niv), 2)]; c += Vector3(randfn(0, e), 0, randfn(0, e)); return {"pos": Transform3D(Forme.rot(0, 0, PI / 2), p), "v": bal(p, c, .35, dec.gravite()), "w": Vector3(-4, 0, 0)}
# ---------- écran plat
func plat() -> Dictionary: return {"m": "lance", "pitch": -.2, "fov": 50.0, "suit": .10}
func haut_jet() -> float: return .22
