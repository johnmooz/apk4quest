extends Jeu
const LP := 560.0; const LA := 2.3; var xs: Array[float] = []; var ys: Array[float] = []; var s := 0.0; var x := 0.0; var v := 0.0; var vx := 0.0; var obs: Array = []; var piec: Array = []; var luges: Array = []; var ps: Array = []; var px: Array = []; var tps: Array = []; var arr: Array = []; var bots: Array = []; var gel := 0.0; var pris := 0; var t_env := 0.0; var chrono := 0.0; var pench := 0.0; var bid := 0; var sc: Array = []; var fin_t := 0.0; const PAS := 4.0; var tete0 := Vector3.INF
func zone() -> Rect2: return Rect2(-7, -20, 14, 24)
func couloir() -> float: return 0.0
func borne(p: Vector3) -> Vector3: return p
func place(i: int) -> Vector3: return Vector3((i - (n() - 1) * .5) * .75, ht(0) , 1.5)
func cx(d: float) -> float: var u := clampf(d / PAS, 0, xs.size() - 1.01); var a := int(u); return lerpf(xs[a], xs[a + 1], u - a) if xs.size() else 0.0
func ht(d: float) -> float: var u := clampf(d / PAS, 0, maxf(ys.size() - 1.01, 0)); var a := int(u); return lerpf(ys[a], ys[a + 1], u - a) if ys.size() else 34.0
func prepare() -> void:
	marche = false; R.seed = [11, 23, 47][o.piste]; var nb := int(LP / PAS) + 12; var am: float = [6.0, 9.0, 13.0][o.piste]; var a1 := R.randf() * 6; var a2 := R.randf() * 6
	for k in nb: var d := k * PAS; var en := clampf(d / 60, 0, 1); xs.append((sin(d * .017 + a1) * am + sin(d * .041 + a2) * am * .35 - sin(a1) * am - sin(a2) * am * .35 * 1.0) * en); ys.append(maxf(1.2, 36.0 * (1 - minf(d / LP, 1)) + 1.2 + sin(d * .09) * .9 * en * (1 if o.piste else 0)))
	var neige_c := Color(.62, .69, .80); var c1 := Color(.90, .28, .22); var c2 := Color(.97, .97, .98)
	var i0 := 0
	while i0 < nb - 1: # la piste, par tronçons de 40 m
		var f := Forme.new()
		for k in range(i0, mini(i0 + 10, nb - 1)):
			var a := Vector3(xs[k], ys[k], -k * PAS); var b := Vector3(xs[k + 1], ys[k + 1], -(k + 1) * PAS); var col := neige_c.darkened(.035 * (k % 2)); f.quad(b + Vector3(-LA, 0, 0), b + Vector3(LA, 0, 0), a + Vector3(LA, 0, 0), a + Vector3(-LA, 0, 0), col, "neige")
			for q: float in [-1.0, 1.0]:
				var w0 := Vector3(q * LA, 0, 0); var w1 := Vector3(q * (LA + .55), .42, 0); var w2 := Vector3(q * (LA + .75), 1.0, 0); var cc := c1 if (k % 2 == 0) else c2
				for z: Array in [[w0, w1, col.lightened(.05), "neige"], [w1, w2, cc, "laque"]]:
					if q < 0: f.quad(a + z[0], a + z[1], b + z[1], b + z[0], z[2], z[3])
					else: f.quad(a + z[1], a + z[0], b + z[0], b + z[1], z[2], z[3])
				f.baton(a + w2, b + w2, .07, Color(1, .82, .3), "laque", 7)
			if k % 3 == 0 and ys[k] > 2.5:
				for q: float in [-1.0, 1.0]:
					f.baton(Vector3(a.x + q * 1.9, 0, a.z), Vector3(a.x + q * 1.9, a.y - .05, a.z), .12, Color(.55, .60, .70), "acier", 8)
			if k % 12 == 6 and k < LP / PAS: # arche
				var c := Cat.coul([0, 5, 2, 3, 7, 1, 6][(k / 12) % 7])
				for z in 9:
					var h0 := PI * z / 9
					var h1 := PI * (z + 1) / 9
					f.baton(a + Vector3(cos(h0) * (LA + .8), .8 + sin(h0) * 3.2, 0), a + Vector3(cos(h1) * (LA + .8), .8 + sin(h1) * 3.2, 0), .16, c if z % 2 == 0 else Kit.CR, "laque", 9)
		var m := f.noeud(i0 < 20); add_child(m); i0 += 10
	_foret(); var ed := LP; var f2 := Forme.new(); var fa := Vector3(cx(ed), ht(ed), -ed)
	for k in 14:
		for l in 3:
			f2.boite(fa + Vector3(-LA + (k + .5) * LA / 7, .02, -l * .33), Vector3(LA / 7, .02, .33), Color(.1, .1, .12) if (k + l) % 2 else Color(1, 1, 1), "laque")
	f2.bloc(fa + Vector3(0, 4.3, 0), Vector3(LA * 2 + 2, .9, .3), Color(.9, .25, .2), "laque", .06)
	for q: float in [-1.0, 1.0]:
		f2.bloc(fa + Vector3(q * (LA + .95), 2.2, 0), Vector3(.35, 5, .35), Kit.CR, "laque", .04)
	Kit.etiquette(self, app.f_titre, fa + Vector3(0, 4.3, .17), "ARRIVÉE", .75, Color(1, .88, .4)); visuel(f2, Vector3.ZERO, false)
	var mo := []; for k in 3:
		var f := Forme.new()
		match k:
			0: Kit.bonhomme(f, Cat.coul(5))
			1: f.sphere(Vector3(0, .25, 0), .42, Color(.62, .66, .72), "pierre", 12, Vector3(1.1, .85, 1), Basis.IDENTITY, .06); f.sphere(Vector3(0, .50, 0), .30, Color(.95, .97, 1), "neige", 12, Vector3(1.2, .4, 1.1))
			2: f.cyl(Vector3(0, .6, 0), .5, .02, 1.0, Color(.16, .46, .30), "laque", Basis.IDENTITY, 14); f.cyl(Vector3(0, 1.1, 0), .38, .02, .8, Color(.20, .52, .34), "laque", Basis.IDENTITY, 14); f.cyl(Vector3(0, .1, 0), .09, .08, .25, Color(.4, .26, .16), "bois", Basis.IDENTITY, 8); Kit.etoile(f, Vector3(0, 1.56, 0), .13, .03, Color(1, .82, .3))
		mo.append(f.maillage())
	var fp := Forme.new(); fp.cyl(Vector3.ZERO, .26, .26, .06, Color(1, .80, .24), "or", Forme.rot(PI / 2), 26); Kit.etoile(fp, Vector3(0, 0, .03), .15, .02, Color(1, .92, .5)); var mp := fp.maillage(); var d := 45.0; var dens: float = [17.0, 13.0, 9.5][o.obst]
	while d < LP - 25:
		d += R.randf_range(.7, 1.3) * dens
		var ox := R.randf_range(-LA + .5, LA - .5)
		var m := MeshInstance3D.new()
		m.mesh = mo[R.randi() % 3]
		add_child(m)
		m.visibility_range_end = 150
		m.position = Vector3(cx(d) + ox, ht(d), -d)
		obs.append([d, ox, m, false])
		if R.randf() < .8:
			var sx := clampf(-ox + R.randf_range(-.5, .5), -LA + .4, LA - .4)
			for k in 4:
				var pm := MeshInstance3D.new()
				pm.mesh = mp
				pm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				add_child(pm)
				pm.visibility_range_end = 90
				var dd := d + k * 1.6
				pm.position = Vector3(cx(dd) + sx, ht(dd) + .55, -dd)
				piec.append([dd, sx, pm])
	for i in n(): sc.append(0); ps.append(0.0); px.append((i - (n() - 1) * .5) * .75); tps.append(0.0); arr.append(false); bots.append({"v": 0.0, "g": 0.0}); var f := Forme.new(); _luge(f, coul(i)); var m := f.noeud(); add_child(m); luges.append(m)
	if moi >= 0: x = px[moi]
	tab = Tableau.new(1.2, .85); add_child(tab); tab.visible = false; affiche(); _pose_l(0)
func _foret() -> void: ## des arbres le long de la descente
	if dec.id == "lune": return
	var m: Mesh = Decor.m_palmier(6.5, 3) if dec.id in ["plage", "egypte"] else Decor.m_arbre(7.5, 5, "f_arbre", Color(1, 1, 1), 60) if dec.id in ["jardin", "paris"] else Decor.m_arbre(6.5, 4, "f_cerisier", Color(1, 1, 1), 60) if dec.id == "japon" else Decor.m_sapin(8.5, 2, "f_sapin_neige" if dec.id == "montagne" else "f_sapin", 46)
	for z in 6: # un paquet par tronçon : ce qui est derrière n'est pas dessiné
		var tr: Array[Transform3D] = []
		for k in 26: var d := (z + R.randf()) * LP / 6; var c := (1 if k % 2 else -1) * R.randf_range(7, 34); tr.append(Forme.pl(Vector3(cx(d) + c, 0, -d), R.randf() * 6, R.randf_range(.8, 2.6)))
		dec.multi(m, tr, false)
func _luge(f: Forme, c: Color) -> void:
	f.bloc(Vector3(0, .20, 0), Vector3(.52, .07, 1.15), c, "laque", .03); f.bloc(Vector3(0, .245, .1), Vector3(.42, .04, .7), Color(.2, .2, .23), "tissu", .015)
	for q: float in [-1.0, 1.0]: f.baton(Vector3(q * .24, .05, .60), Vector3(q * .24, .05, -.55), .03, Color(.85, .87, .92), "chrome", 9); f.baton(Vector3(q * .24, .05, -.55), Vector3(q * .22, .26, -.78), .03, Color(.85, .87, .92), "chrome", 9); f.baton(Vector3(q * .24, .05, .3), Vector3(q * .24, .2, .3), .02, Color(.85, .87, .92), "chrome", 7); f.baton(Vector3(q * .24, .05, -.35), Vector3(q * .24, .2, -.35), .02, Color(.85, .87, .92), "chrome", 7)
	f.baton(Vector3(-.22, .26, -.78), Vector3(.22, .26, -.78), .026, Color(1, .8, .3), "laque", 9); f.sphere(Vector3(0, .25, -.62), .05, Color(1, .9, .5), "lum", 10)
func affiche() -> void:
	var l := []
	for i in n():
		l.append([j[i].nom, "%.1f s" % tps[i] if arr[i] else "%d %%" % int(ps[i] / LP * 100)])
	tab.met("%d km/h" % int(v * 3.6 * 1.6), l, "Pièces : %d" % pris)
func _pose_l(i: int) -> void: var dd: float = ps[i]; var a := atan2(cx(dd + 1.5) - cx(dd - 1.5), 3.0); luges[i].position = Vector3(cx(dd) + px[i], ht(dd), -dd); luges[i].rotation = Vector3(atan2(ht(dd + 1.5) - ht(dd - 1.5), 3.0), -a, -(pench * .3 if i == moi else 0.0))
func demarre() -> void: v = 6; Son.joue("sifflet"); tete0 = app.cam.position
func maj(dt: float) -> void:
	for q: Array in piec: (q[2] as Node3D).rotation.y = t * 3 + q[0]
	if lance and not fini:
		chrono += dt
		if moi >= 0 and not arr[moi]: _roule(dt)
		if hote():
			for i in n():
				if j[i].ordi and not arr[i]:
					_bot(i, dt)
		t_env += dt
		if t_env > .09:
			t_env = 0
			affiche()
			if moi >= 0:
				envoie("l", [ps[moi], px[moi], pris])
				if hote():
					for i in n():
						if j[i].ordi:
							envoie("lb", [i, ps[i], px[i]])
	for i in n(): _pose_l(i)
	for i in n():
		if i != moi and j[i].has("av"): app.pose_bot(i, luges[i].position + Vector3(0, -.42, .15), 0.0, Vector3(-.25, .72, -.45), Vector3(.25, .72, -.45), 1.30)
	if moi >= 0:
		var c: Vector3 = luges[moi].position
		if app.plat: app.hist_pos = c
		else: ## le casque suit la luge, le regard reste libre
			var h0 := tete0 if tete0 != Vector3.INF else app.cam.position as Vector3; app.rig.position = c + Vector3(0, -.35 + (.42 if Sauve.d.assis else 0.0), .15) - Vector3(h0.x, 0, h0.z).rotated(Vector3.UP, app.rig.rotation.y)
	if lance and not fini and arr.count(true) == n():
		fin_t += dt
		if fin_t > 1.5: _finit()
func _finit() -> void:
	for i in n(): sc[i] = maxi(1, roundi(1500 - tps[i] * 15) + (pris * 3 if i == moi else int(j[i].get("pc", 0)) * 3))
	affiche(); termine(sc, false, "points", ["Verte", "Bleue", "Noire"][o.piste])
func _roule(dt: float) -> void:
	var dir := 0.0
	if app.plat: dir = pench_c
	else:
		var la: float = (app.cam.position.x - tete0.x) * 3.2 if tete0 != Vector3.INF else 0.0; dir = clampf(la + app.mains[0].stick.x + app.mains[1].stick.x, -1, 1)
	pench = lerpf(pench, dir, 1 - exp(-dt * 8)); gel -= dt; var pente := (ht(ps[moi]) - ht(ps[moi] + 2)) / 2; var vm: float = [17.0, 21.0, 25.0][o.piste]; v = move_toward(v, vm * (.85 + pente * 2.2) * (1.0 if gel < 0 else .45), dt * (4.5 if v < vm else 3.0)); var cent := (cx(ps[moi] + 3) - 2 * cx(ps[moi]) + cx(ps[moi] - 3)) / 9 * v * v
	vx = lerpf(vx, pench * 5.6 - cent * .30, 1 - exp(-dt * 6)); x += vx * dt; ps[moi] += v * dt
	if absf(x) > LA - .32:
		x = signf(x) * (LA - .32)
		v *= 1 - dt * 1.1
		vx *= .3
		if randf() < dt * 6:
			Son.ici("sol", app.cam.global_position + Vector3(signf(x), -.5, -1), .3)
			app.vibre(.2, .03)
	px[moi] = x
	for q: Array in obs:
		if not q[3] and absf(q[0] - ps[moi]) < 1.0 and absf(q[1] - x) < .62:
			q[3] = true
			gel = .7
			v *= .45
			Son.joue("blesse", .7)
			app.vibre(1, .2)
			eclats(q[2].position + Vector3(0, .6, 0), Color(.95, .97, 1), 26, 6, .08)
			(q[2] as Node3D).visible = false
			if app.plat:
				app.plat.secousse = 1
	for q: Array in piec.duplicate():
		if q[0] < ps[moi] - 3: piec.erase(q)
		elif absf(q[0] - ps[moi]) < .9 and absf(q[1] - x) < .62: piec.erase(q); q[2].queue_free(); pris += 1; v += .5; Son.joue("piece", .45, 1 + (pris % 8) * .05)
	if ps[moi] >= LP: arr[moi] = true; tps[moi] = chrono; envoie("ar", [moi, chrono, pris]); dit("Arrivée !", "%.1f secondes" % chrono, 2.2); Son.joue("bravo", .7)
func _bot(i: int, dt: float) -> void:
	var b: Dictionary = bots[i]; b.g -= dt; var vm: float = [17.0, 21.0, 25.0][o.piste] * [.86, .97, 1.06][mini(o.niv, 2)]; b.v = move_toward(b.v, vm * (1.0 if b.g < 0 else .4), dt * 4); ps[i] += b.v * dt; var c := sin(ps[i] * .03 + i * 2) * .8
	for q: Array in obs:
		if q[0] > ps[i] and q[0] < ps[i] + 11 and absf(q[1] - px[i]) < .9: c = q[1] + (1.4 if q[1] < 0 else -1.4)
		if absf(q[0] - ps[i]) < .8 and absf(q[1] - px[i]) < .5 and b.g < -.5 and randf() < .5: b.g = .7
	px[i] = move_toward(px[i], clampf(c, -LA + .4, LA - .4), dt * 2.6)
	if ps[i] >= LP: j[i]["pc"] = 20; arr[i] = true; tps[i] = chrono; envoie("ar", [i, chrono, 20])
func recu(de: int, ty: String, d: Variant) -> void:
	if not d is Array: return
	if ty == "l" and d.size() == 3 and de >= 0 and de < n() and d[0] is float and d[1] is float: ps[de] = d[0]; px[de] = clampf(d[1], -LA, LA); j[de]["pc"] = int(d[2])
	if ty == "lb" and d.size() == 3 and d[0] is int and d[0] < n() and d[1] is float and d[2] is float: ps[d[0]] = d[1]; px[d[0]] = clampf(d[2], -LA, LA)
	if ty == "ar" and d.size() == 3 and d[0] is int and d[0] < n() and d[1] is float: arr[d[0]] = true; tps[d[0]] = d[1]; ps[d[0]] = LP; j[d[0]]["pc"] = int(d[2])
func parti(i: int) -> void: j[i].ordi = true; bots[i].v = 12.0
var pench_c := 0.0
func plat() -> Dictionary: return {"m": "plan", "cam": Vector3(0, 2.35, 4.4), "pitch": -.24, "fov": 62.0, "suit": .0, "croix": false, "btn": [["d", "Droite"], ["g", "Gauche"]]}
func main_plat(pl: Plat, dt: float) -> void:
	var c := (pl.cur.x / pl.taille.x - .5) * 3.0
	var a := pl.axe.x + (1.0 if pl.bout.has("d") else 0.0) - (1.0 if pl.bout.has("g") else 0.0)
	pench_c = clampf(a if absf(a) > .1 or pl.tactile and not pl.tir_d else (c if not pl.pad else 0.0), -1, 1)
	for m: Main in app.mains:
		m.gant.visible = false
	if moi >= 0: pl.prof["fov"] = 58.0 + v * .5; luge_yaw = lerpf(luge_yaw, -atan2(cx(ps[moi] + 9) - cx(ps[moi]), 9.0) * .8, dt * 4); pl.prof["yaw"] = luge_yaw; var pc := luges[moi].position as Vector3; pl.prof["abs"] = pc + Basis(Vector3.UP, luge_yaw) * Vector3(-px[moi] * .25, 2.2, 4.3)
var luge_yaw := 0.0
