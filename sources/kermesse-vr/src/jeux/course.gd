extends JeuPiste
## La course de chevaux des fêtes foraines : chaque trou fait avancer son cheval
const TR := [[-.25, .22, .085, 1], [0.0, .22, .085, 1], [.25, .22, .085, 1], [-.13, .50, .078, 2], [.13, .50, .078, 2], [0.0, .78, .072, 3]]; const LG := 30; var chev: Array = []; var av: Array = []; var ia_t: Array = []; var arrive := 0
func zone() -> Rect2: esp = 1.25; var w := maxf(6.0, n() * esp + .8); return Rect2(-w / 2, -6.6, w, 8.6)
func couleur(i: int) -> Color: return coul(i)
func longueur() -> float: return .95
func prepare() -> void:
	nb = 999; mot = "Course"; unite = "cases"; var f := Forme.new(); var W := maxf(4.6, n() * esp)
	for i in n():
		_piste(f, i); f.pousse(tr_pan(i)); f.bloc(Vector3(0, -.03, -.50), Vector3(LP + .12, .05, 1.1), Color(.14, .40, .28), "laque", .01)
		for q: Array in TR: var p := Vector3(q[0], .0, -q[1]); f.disque(p + Vector3(0, .003, 0), q[2], Color(.05, .05, .07), "laque", Basis.IDENTITY, 30); f.anneau(p + Vector3(0, .008, 0), q[2] + .006, .010, [Kit.CR, Color(.96, .72, .2), Color(.9, .22, .2)][q[3] - 1], "laque", Basis.IDENTITY, 34, 7)
		f.retire(); ia_t.append(R.randf_range(2, 4)); av.append(0.0)
	f.bloc(Vector3(0, 2.05, -5.2), Vector3(W + .5, 2.2, .12), Color(.12, .32, .20), "laque", .02); f.bloc(Vector3(0, 3.28, -5.15), Vector3(W + .7, .34, .2), Color(.86, .2, .16), "laque", .04)
	for k in int(W / .25): f.sphere(Vector3(-W / 2 + .12 + k * .25, 3.50, -5.1), .035, Color(1, .88, .5), "lum", 8)
	for i in n():
		var y := _y(i); f.bloc(Vector3(0, y - .10, -5.08), Vector3(W, .03, .12), Color(.82, .66, .42), "bois", .006)
		for k in 7: f.boite(Vector3(-W / 2 + .3 + k * (W - .6) / 6, y - .02, -5.135), Vector3(.012, .16, .004), Kit.CR if k < 6 else Color(1, .8, .2))
		var g := Forme.new(); _cheval(g, coul(i)); var m := g.noeud(false); add_child(m); chev.append(m)
	Kit.etiquette(self, app.f_titre, Vector3(0, 3.28, -5.03), "GRAND PRIX DE LA KERMESSE", .2, Color(1, .88, .4)); visuel(f); tab = Tableau.new(1.1, .8); add_child(tab); tab.position = Vector3(-W / 2 - .8, 1.5, -2.6); tab.rotation.y = .6; _init_score(); arme_jets()
func _y(i: int) -> float: return 2.85 - (i + .5) * (1.7 / n())
func _cheval(f: Forme, c: Color) -> void:
	var b := Color(.55, .34, .20); f.pousse(Transform3D(Basis.from_scale(Vector3.ONE * minf(1.0, 2.6 / n())), Vector3.ZERO)); f.sphere(Vector3(0, .10, 0), .075, b, "laque", 14, Vector3(1.7, .85, .5)); f.baton(Vector3(.09, .13, 0), Vector3(.17, .24, 0), .036, b, "laque", 10, .026); f.sphere(Vector3(.205, .245, 0), .034, b, "laque", 12, Vector3(1.6, .85, .8), Forme.rot(0, 0, -.5)); f.baton(Vector3(-.12, .12, 0), Vector3(-.21, .05, 0), .018, Color(.15, .1, .08), "laque", 7, .006)
	for x: float in [-.09, .08]: f.baton(Vector3(x, .08, .015), Vector3(x - .05, -.06, .015), .014, b, "laque", 7, .009); f.baton(Vector3(x + .02, .08, -.015), Vector3(x + .08, -.05, -.015), .014, b.darkened(.2), "laque", 7, .009)
	f.baton(Vector3(.06, .19, 0), Vector3(.15, .29, 0), .014, Color(.15, .1, .08), "laque", 6); f.bloc(Vector3(-.01, .155, 0), Vector3(.10, .045, .085), c, "laque", .01); f.cyl(Vector3(-.005, .22, 0), .032, .025, .10, c, "laque", Basis.IDENTITY, 12); f.sphere(Vector3(.005, .30, 0), .028, Color(.95, .76, .62), "peau", 10); f.sphere(Vector3(.005, .315, 0), .031, c.darkened(.15), "laque", 12, Vector3(1.1, .7, 1)); f.baton(Vector3(.0, .24, .02), Vector3(.07, .20, .03), .010, c, "laque", 6); f.retire()
func compteur() -> void: info = "Premier au bout de la piste !"; montre()
func trou(i: int, c: Vector2) -> Array:
	for q: Array in TR:
		if Vector2(c.x - q[0], c.y - q[1]).length() < q[2] + .015: return [q[3], tr_pan(i) * Vector3(q[0], 0, -q[1]), ""]
	return [0, tr_pan(i) * Vector3(clampf(c.x, -.2, .2), 0, .02), ""]
func atterrit(q: Dictionary, tr2: Array) -> void:
	var k: int = tr2[0]
	if k == 0:
		if q.m:
			flotte(tr2[1] + Vector3(0, .3, .1), "Raté", Color(1, .6, .5), .7)
			return
	if q.m: Son.joue("piece", .5 + k * .15); marque(k, tr2[1] + Vector3(0, .3, .1), "Au trot +1" if k == 1 else "Au galop +2" if k == 2 else "À fond ! +3")
	elif hote(): sc[q.i] += k; envoie("o", [q.i, sc[q.i]]); montre()
	_bout()
func _bout() -> void:
	if fini: return
	for i in n():
		if sc[i] >= LG and hote(): envoie("z", sc); _fin_course(); return
func _fin_course() -> void:
	if not fini:
		Son.joue("sifflet")
		cours = false
		termine(sc, false, "cases")
func maj(dt: float) -> void:
	super(dt); var W := maxf(4.6, n() * esp)
	for i in n(): av[i] = move_toward(av[i], float(mini(sc[i], LG)), dt * 3.5); var bo: bool = absf(av[i] - minf(sc[i], LG)) > .01; chev[i].position = Vector3(-W / 2 + .3 + av[i] / LG * (W - .6), _y(i) + (absf(sin(t * 11)) * .05 if bo else 0.0), -5.06); chev[i].rotation.z = sin(t * 11) * .12 if bo else 0.0
	if not lance or fini or not hote(): return
	for i in n():
		if j[i].ordi:
			ia_t[i] -= dt; app.pose_bot(i, place(i))
			if ia_t[i] < 0:
				ia_t[i] = randf_range(1.9, 3.2) * [1.5, 1.05, .8][mini(o.niv, 2)]; var p := Vector3(x_de(i) + randf_range(-.1, .1), HP + .2, ZD + .3); var h := MeshInstance3D.new(); h.mesh = mo[i]; add_child(h); var e: float = [.12, .075, .045][mini(o.niv, 2)]; var q := {"i": i, "n": h, "p": p, "b": Basis.IDENTITY, "v": Vector3(randfn(0, .12), 0, -sqrt((.50 + randfn(0, .2)) / .038 + 6.0) * (1 + randfn(0, e))), "w": Vector3.ZERO, "t": 0.0, "m": false}; regle_jet(q); vol.append(q); envoie("i", [i, q.p, q.v])
	_bout()
func recu(de: int, ty: String, d: Variant) -> void:
	if ty == "o" and d is Array and d.size() == 2 and d[0] is int and d[0] < n() and d[1] is int: sc[d[0]] = d[1]; montre(); return
	if ty == "z" and d is Array and d.size() == n(): sc = d; montre(); _fin_course(); return
	if ty == "i" and d is Array and d.size() == 3 and d[0] is int and d[0] < n() and d[1] is Vector3 and d[2] is Vector3: var h := MeshInstance3D.new(); h.mesh = mo[d[0]]; add_child(h); var q := {"i": d[0], "n": h, "p": d[1], "b": Basis.IDENTITY, "v": d[2], "w": Vector3.ZERO, "t": 0.0, "m": false}; regle_jet(q); vol.append(q); return
	super(de, ty, d)
func parti(i: int) -> void: j[i].ordi = true
func cible_test() -> Vector3: return tr_pan(moi) * Vector3(.13, 0, -.50)
