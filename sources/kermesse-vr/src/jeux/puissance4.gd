extends Jeu
const NC := 7; const NL := 6; const PAS := .125; const YB := .98; const ZG := -.92; var g: Array = []; var sc := [0, 0]; var courant := 0; var prem := 0; var ph := ""; var t_ph := 0.0; var jet_n: Array = []; var tenu: MeshInstance3D; var col := 3; var mj: Array = []; var manche := 0; var but := 2; var pose_l: Array = []; var no := 0; var pensee: Array = []; var gagnants: Array = []
func zone() -> Rect2: return Rect2(-2.4, -3.4, 4.8, 5.4)
func place(i: int) -> Vector3: return Vector3(-.42 if i == 0 else .42, 0, .12) if n() > 1 and not j[1 - i].ordi else (Vector3(0, 0, .12) if i == moi or not j[i].ordi else Vector3(1.35, 0, -.55))
func angle(i: int) -> float: return 0.0 if not j[i].ordi else .9
func cc(i: int) -> Color: return coul(i) if i == 0 or n() < 2 or coul(1) != coul(0) else Color(.97, .78, .15)
func _pt(c: int, l: int) -> Vector3: return Vector3((c - 3) * PAS, YB + (l + .5) * PAS, ZG)
func prepare() -> void:
	but = [1, 2, 3][o.man]; marche = false; var f := Forme.new(); var bl := Color(.13, .34, .74); Kit.table(f, Vector3(0, .92, ZG), Vector2(1.7, .7), Color(.62, .42, .27)); var W := NC * PAS; var Hh := NL * PAS
	for c in NC:
		for l in NL:
			_case(f, _pt(c, l), bl)
	for s: float in [-1.0, 1.0]: f.bloc(Vector3(s * (W / 2 + .03), YB + Hh / 2 + .01, ZG), Vector3(.06, Hh + .08, .10), bl.lightened(.08), "plastique", .02); f.bloc(Vector3(s * (W / 2 + .03), .945, ZG), Vector3(.09, .05, .42), bl.darkened(.15), "plastique", .015); f.tour([Vector2(0, 0), Vector2(.16, 0), Vector2(.19, .03), Vector2(.20, .10), Vector2(.185, .10), Vector2(.17, .03), Vector2(0, .015)], Vector3(s * .68, .921, ZG + .16), cc(0 if s < 0 else 1).darkened(.25), "plastique", 28)
	f.bloc(Vector3(0, YB - .02, ZG), Vector3(W + .1, .04, .11), bl.lightened(.08), "plastique", .012); visuel(f)
	for i in 2: f = Forme.new(); var c := cc(i); f.cyl(Vector3.ZERO, .054, .054, .022, c, "plastique", Forme.rot(PI / 2), 32); f.anneau(Vector3(0, 0, .011), .043, .0035, c.lightened(.25), "plastique", Forme.rot(PI / 2), 30, 6); f.anneau(Vector3(0, 0, -.011), .043, .0035, c.lightened(.25), "plastique", Forme.rot(PI / 2), 30, 6); Kit.etoile(f, Vector3(0, 0, .010), .025, .004, c.lightened(.3), "plastique"); mj.append(f.maillage())
	for i in 2:
		for k in 5: var m := MeshInstance3D.new(); m.mesh = mj[i]; add_child(m); m.position = Vector3((-.68 if i == 0 else .68) + (k % 3 - 1) * .07, .955 + k * .015, ZG + .16 + (k % 2) * .06); m.rotation = Vector3(1.3 + k * .15, k, 0)
	tenu = MeshInstance3D.new(); add_child(tenu); tenu.visible = false; tab = Tableau.new(1.2, .85); add_child(tab); tab.position = Vector3(-1.75, 1.6, -1.6); tab.rotation.y = .6; affiche()
func _case(f: Forme, p: Vector3, c: Color) -> void: # carré percé d'un trou rond, deux faces
	for s: float in [-1.0, 1.0]:
		for k in 16:
			var a0 := TAU * k / 16; var a1 := TAU * (k + 1) / 16; var b0 := _carre(a0) * PAS * .5; var b1 := _carre(a1) * PAS * .5; var r := .047; var z := s * .030; var q := [p + Vector3(cos(a0) * r, sin(a0) * r, z), p + Vector3(cos(a1) * r, sin(a1) * r, z), p + Vector3(b1.x, b1.y, z), p + Vector3(b0.x, b0.y, z)]
			if s > 0: f.quad(q[0], q[3], q[2], q[1], c, "plastique"); f.quad(q[1], q[1] - Vector3(0, 0, .015), q[0] - Vector3(0, 0, .015), q[0], c.darkened(.25), "plastique")
			else: f.quad(q[0], q[1], q[2], q[3], c, "plastique")
func _carre(a: float) -> Vector2: var v := Vector2.from_angle(a); return v / maxf(absf(v.x), absf(v.y))
func affiche() -> void:
	if not tab: return
	var l := []
	for i in n(): l.append([j[i].nom, "%d" % sc[i]])
	tab.met("Aligne-4", l, "Premier à %d manche%s" % [but, "s" if but > 1 else ""] if n() > 1 else "", courant)
func demarre() -> void: _manche()
func _manche() -> void:
	g = []
	for k in NC * NL:
		g.append(-1)
	for m: Node3D in pose_l: m.queue_free()
	pose_l.clear(); gagnants.clear(); manche += 1; courant = prem; prem = 1 - prem; _tour()
func _tour() -> void:
	ph = "choix"
	t_ph = 0
	pensee.clear()
	affiche()
	if courant == moi:
		dit("À toi !", "", 1.0)
		Son.joue("bip2", .4)
func haut_col(c: int) -> int:
	for l in NL:
		if g[l * NC + c] < 0:
			return l
	return -1
func maj(dt: float) -> void:
	t_ph += dt
	for i in n():
		if j[i].ordi:
			app.pose_bot(i, place(i), angle(i))
	for m: Node3D in pose_l:
		if m.has_meta("v"):
			var v: float = m.get_meta("v") + 9.8 * dt; m.position.y -= v * dt; var y1: float = m.get_meta("y")
			if m.position.y <= y1:
				m.position.y = y1
				if v > .5:
					v = -v * .28
					Son.ici("quille", m.position, .7, 1.2)
			else: m.set_meta("v", v); continue
			if absf(v) < .5: m.remove_meta("v")
			else: m.set_meta("v", v)
	for k: int in gagnants: var m: Node3D = pose_l[k]; m.scale = Vector3.ONE * (1 + .12 * absf(sin(t * 5))); m.position.z = ZG + .02 * absf(sin(t * 5))
	if not lance or fini or ph != "choix": tenu.visible = false; return
	if courant == moi:
		var c := _vise_c()
		if c >= 0 and c != col:
			col = c
			Son.ici("survol", tenu.position, .5)
		tenu.visible = true; tenu.mesh = mj[courant]; tenu.position = tenu.position.lerp(_pt(col, NL) + Vector3(0, .02 + sin(t * 4) * .008, 0), 1 - exp(-dt * 20))
		if _clic() and not app.ui_ouverte and t_ph > .25:
			if haut_col(col) >= 0: envoie("c", [col, no]); _joue_c(col)
			else: Son.joue("erreur", .5)
	else:
		tenu.visible = false
		if j[courant].ordi and hote() and t_ph > .9 + R.randf() * .02:
			var c := _ia(); envoie("c", [c, no]); _joue_c(c)
		elif t_ph > 60 and hote(): j[courant].ordi = true
func _clic() -> bool: return app.plat.clicp if app.plat else (app.mains[0].gp or app.mains[1].gp)
func _vise_c() -> int:
	var x := 0.0
	if app.plat: x = app.plat.sur_plan(Plane(Vector3.BACK, ZG)).x
	else:
		var m: Main = app.main_forte()
		if m.global_position.z < ZG + .35 and absf(m.global_position.x) < .6:
			x = m.global_position.x
		else:
			var q: Variant = Plane(Vector3.BACK, ZG).intersects_ray(m.vise.origin, -m.vise.basis.z)
			if q == null:
				return -1
			x = q.x
	return clampi(roundi(x / PAS) + 3, 0, NC - 1)
func _joue_c(c: int) -> void:
	var l := haut_col(c)
	if l < 0:
		return
	no += 1; g[l * NC + c] = courant; var m := MeshInstance3D.new(); m.mesh = mj[courant]; add_child(m); m.position = _pt(c, NL) ; m.set_meta("v", 0.0); m.set_meta("y", _pt(c, l).y); m.set_meta("ix", l * NC + c); pose_l.append(m); ph = "tombe"; var li := _ligne(g, courant); var mc := courant
	if li.size():
		for k in pose_l.size():
			if pose_l[k].get_meta("ix") in li:
				gagnants.append(k)
		get_tree().create_timer(1.0, false).timeout.connect(_gagnee.bind(mc))
	elif not -1 in g: get_tree().create_timer(1.0, false).timeout.connect(_pleine)
	else:
		courant = 1 - courant; get_tree().create_timer(.55, false).timeout.connect(_tour)
func _pleine() -> void: dit("Grille pleine", "Manche nulle", 1.6); _suite()
func _gagnee(mc: int) -> void:
	sc[mc] += 1; affiche(); Son.joue("victoire" if mc == moi else "defaite", .6); dit("%s aligne 4 !" % j[mc].nom, "", 1.8)
	if sc[mc] >= but: fin_p()
	else: _suite()
func fin_p() -> void: get_tree().create_timer(2.0, false).timeout.connect(func() -> void: termine(sc, false, "manches"))
func _suite() -> void: get_tree().create_timer(2.4, false).timeout.connect(func() -> void: if not fini: _manche())
static func _ligne(b: Array, i: int) -> Array:
	for l in NL:
		for c in NC:
			if b[l * NC + c] != i: continue
			for d: Vector2i in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, -1)]:
				var q := []
				for k in 4:
					var x := c + d.x * k
					var y := l + d.y * k
					if x < NC and y < NL and y >= 0 and b[y * NC + x] == i:
						q.append(y * NC + x)
				if q.size() == 4: return q
	return []
func _note(b: Array, i: int) -> int:
	var s := 0
	for l in NL:
		for c in NC:
			for d: Vector2i in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, -1)]:
				var ex := c + d.x * 3; var ey := l + d.y * 3
				if ex >= NC or ey >= NL or ey < 0: continue
				var a := 0; var z := 0
				for k in 4:
					var v: int = b[(l + d.y * k) * NC + c + d.x * k]
					if v == i: a += 1
					elif v >= 0: z += 1
				if z == 0: s += [0, 1, 6, 30, 0][a]
				elif a == 0: s -= [0, 1, 6, 34, 0][z]
	return s
func _cherche(b: Array, i: int, prof: int, al: int, be: int) -> int: # négamax
	if _ligne(b, 1 - i).size(): return -10000 - prof
	if prof == 0: return _note(b, i)
	var best := -99999
	for c: int in [3, 2, 4, 1, 5, 0, 6]:
		var l := -1
		for q in NL:
			if b[q * NC + c] < 0:
				l = q
				break
		if l < 0: continue
		b[l * NC + c] = i; var v := -_cherche(b, 1 - i, prof - 1, -be, -al); b[l * NC + c] = -1; best = maxi(best, v); al = maxi(al, v)
		if al >= be: break
	return best if best > -99999 else 0
func _ia() -> int:
	var nv := mini(int(o.niv), 2); var best := -999999; var l := []
	for c in NC:
		var h := haut_col(c)
		if h < 0:
			continue
		g[h * NC + c] = courant; var v: int = -_cherche(g, 1 - courant, [0, 1, 3][nv], -99999, 99999) + randi() % [14, 5, 2][nv] - absi(c - 3); g[h * NC + c] = -1
		if v > best: best = v; l = [c]
	return l[0]
func recu(_de: int, ty: String, d: Variant) -> void:
	if ty == "c" and d is Array and d.size() == 2 and d[0] is int and d[0] >= 0 and d[0] < NC and d[1] == no:
		if ph != "choix":
			courant = no_j()
			_joue_c(d[0])
func no_j() -> int: return courant
func parti(i: int) -> void: j[i].ordi = true; o["niv"] = 1
func plat() -> Dictionary: return {"m": "plan", "abs": Vector3(0, 1.62, .42), "yaw": 0.0, "pitch": -.14, "fov": 48.0, "suit": .03}
func main_plat(pl: Plat, _dt: float) -> void: var c := pl.sur_plan(Plane(Vector3.BACK, ZG)); pl.tient(app.main_forte(), Vector3(clampf(c.x, -.6, .6) + .03, YB + NL * PAS + .13, ZG + .13), Vector3(-.1, -.3, -1)); app.main_faible().gant.visible = false; app.main_forte().gant.visible = courant == moi
