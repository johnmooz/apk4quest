extends Jeu
const T := 17.0; var murs: Array = []; var sc: Array = []; var but := 10; var vie := 100.0; var t_mort := 0.0; var t_prot := 0.0; var t_soin := 0.0; var arme := 0; var arm: Array = []; var mun := [12, 30, 6]; var t_tir := 0.0; var t_rech := 0.0; var hud: Label3D; var bars: MeshInstance3D; var grille: AStarGrid2D; var bots: Dictionary = {}; var t_env := 0.0; var recul := 0.0; var soins: Array = []; var dernier := {}; var ind := 0.0; var t_radar := 0.0
const NOMA := ["Pistolet", "Mitraillette", "Fusil à pompe"]; const CH := [12, 30, 6]; const CAD := [.22, .085, .75]; const DEG := [34.0, 13.0, 15.0]
func zone() -> Rect2: return Rect2(-T - 1, -T - 1, T * 2 + 2, T * 2 + 2)
const DEP := [Vector3(0, 0, 14.5), Vector3(0, 0, -14.5), Vector3(14.5, 0, 0), Vector3(-14.5, 0, 0), Vector3(13.5, 0, 13.5), Vector3(-13.5, 0, -13.5), Vector3(13.5, 0, -13.5), Vector3(-13.5, 0, 13.5)]
func place(i: int) -> Vector3: return DEP[i % 8]
func angle(i: int) -> float: var p: Vector3 = DEP[i % 8]; return atan2(p.x, p.z)
func m(x: float, z: float, l: float, p: float, h: float, k := 0) -> void: murs.append([Vector3(x, h / 2, z), Vector3(l, h, p), k])
func prepare() -> void:
	but = [5, 10, 20][o.pts]
	for i in n():
		sc.append(0)
	arme = maxi(0, o.arme - 1); var A2 := T; m(0, -A2, A2 * 2 + 1, 1, 3); m(0, A2, A2 * 2 + 1, 1, 3); m(-A2, 0, 1, A2 * 2 + 1, 3); m(A2, 0, 1, A2 * 2 + 1, 3)
	match int(o.carte):
		0: # village
			for q: Vector2 in [Vector2(-7, -7), Vector2(7, -7), Vector2(-7, 7), Vector2(7, 7)]: m(q.x, q.y, 5, .5, 3); m(q.x - signf(q.x) * 2.5, q.y + signf(q.y) * 1.6, .5, 3.6, 3); m(q.x + signf(q.x) * 2.3, q.y - signf(q.y) * 2.6, 1.4, 1.4, 1.2, 1)
			m(0, 0, 3, 3, 1.25, 1)
			m(0, -6.5, 1.4, 1.4, 1.9, 1)
			m(0, 6.5, 1.4, 1.4, 1.9, 1)
			m(-6.5, 0, 1.4, 1.4, 1.9, 1)
			m(6.5, 0, 1.4, 1.4, 1.9, 1)
			for q: Vector2 in [Vector2(-12.5, 4), Vector2(12.5, -4), Vector2(-4, -12.5), Vector2(4, 12.5)]:
				m(q.x, q.y, 3, 1, 1.2, 1)
		1: # bunker
			for x: float in [-1.0, 1.0]: m(x * 9, 5, 8, .5, 3); m(x * 9, -5, 8, .5, 3); m(x * 5, 10.5, .5, 6, 3); m(x * 5, -10.5, .5, 6, 3); m(x * 4, 0, .5, 5, 3); m(x * 11, 0, 1.3, 1.3, 1.2, 1); m(x * 9, 11, 1.3, 1.3, 1.9, 1); m(x * 9, -11, 1.3, 1.3, 1.9, 1)
			m(0, 5.5, 4, .5, 3); m(0, -5.5, 4, .5, 3); m(0, 0, 1.6, 1.6, 1.2, 1); m(0, 10, 2.4, .9, 1.2, 1); m(0, -10, 2.4, .9, 1.2, 1)
		2: # tours
			for x in 5:
				for z in 5:
					var gx := (x - 2) * 6.0; var gz := (z - 2) * 6.0
					if absf(gx) > 11 and absf(gz) > 11: continue
					if (x + z) % 2 == 1: m(gx, gz, 1.3, 1.3, 1.2 if (x * 2 + z) % 4 else 1.7, 1)
					elif x == 2 and z == 2: m(0, 0, 3.4, 3.4, 3)
					else: m(gx, gz, 1.9, 1.9, 3)
	var st: Array = {"jardin": ["feuille", Color(.36, .55, .26)], "plage": ["planches", Color(.95, .84, .68)], "camping": ["planche2", Color(.78, .62, .48)], "paris": ["gres", Color(.96, .88, .76)], "bretagne": ["moellon", Color(.86, .82, .76)], "montagne": ["planches", Color(.80, .60, .44)], "egypte": ["gres", Color(.94, .76, .54)], "japon": ["planches", Color(.80, .32, .22)], "foire": ["planches", Color(.86, .36, .30)], "lune": ["crepi", Color(.86, .88, .92)]}.get(dec.id, ["pierre", Color(.7, .7, .7)]); var f := Forme.new()
	for q: Array in murs:
		var c: Color = st[1]
		if q[2] == 1:
			f.bloc(q[0], q[1], Color(.66, .48, .30), "bois", .03)
			for s: float in [-1.0, 1.0]:
				f.bloc(q[0] + Vector3(0, s * (q[1].y / 2 - .08), 0), q[1] * Vector3(1, 0, 1) + Vector3(.05, .14, .05), Color(.45, .31, .2), "bois", .01)
		elif st[0] == "feuille": var g0: Forme = dec.f; dec.f = f; var ln: bool = q[1].x >= q[1].z; dec.haie(Vector3(q[0].x, 0, q[0].z), 0.0 if ln else PI / 2, q[1].x if ln else q[1].z, q[1].y, q[1].z if ln else q[1].x); dec.f = g0
		else: f.boite(q[0], q[1], c, st[0], Basis.IDENTITY, 1.0, 31); f.bloc(Vector3(q[0].x, q[1].y + .07, q[0].z), q[1] * Vector3(1, 0, 1) + Vector3(.16, .16, .16), c.darkened(.3), st[0] if st[0] != "feuille" else "pierre", .03)
	visuel(f); grille = AStarGrid2D.new(); grille.region = Rect2i(-17, -17, 35, 35); grille.cell_size = Vector2.ONE; grille.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; grille.update()
	for x in range(-17, 18):
		for z in range(-17, 18):
			if _bloque(Vector3(x, 0, z), .42):
				grille.set_point_solid(Vector2i(x, z))
	for k in 3: var w := MeshInstance3D.new(); w.mesh = [Armes.pistolet(coul(maxi(moi, 0))), Armes.mitraillette(coul(maxi(moi, 0))), Armes.pompe(coul(maxi(moi, 0)))][k]; add_child(w); w.visible = false; arm.append(w)
	hud = Label3D.new(); hud.font = app.f_gras; hud.font_size = 48; hud.outline_size = 14; hud.pixel_size = .0007; hud.outline_modulate = Color(.05, .12, .12); add_child(hud)
	for q: Vector3 in [Vector3(-10, 0, 0), Vector3(10, 0, 0), Vector3(0, 0, 3.4), Vector3(0, 0, -3.4)]: f = Forme.new(); f.bloc(Vector3.ZERO, Vector3(.34, .24, .16), Color(.97, .97, .95), "plastique", .03); f.boite(Vector3(0, 0, .0805), Vector3(.16, .05, .002), Color(.88, .15, .12), "lum"); f.boite(Vector3(0, 0, .0805), Vector3(.05, .16, .002), Color(.88, .15, .12), "lum"); f.boite(Vector3(0, 0, -.0805), Vector3(.16, .05, .002), Color(.88, .15, .12), "lum"); f.boite(Vector3(0, 0, -.0805), Vector3(.05, .16, .002), Color(.88, .15, .12), "lum"); soins.append({"n": visuel(f, q + Vector3(0, .6, 0)), "t": 0.0})
	tab = Tableau.new(1.3, 1.0, false); add_child(tab); tab.scale = Vector3.ONE * .28; affiche()
	for i in n():
		if j[i].ordi:
			var fa := MeshInstance3D.new()
			fa.mesh = Armes.mitraillette(coul(i))
			j[i].av.md.add_child(fa)
			bots[i] = {"p": place(i), "y": angle(i), "v": 100.0, "mort": 0.0, "ch": PackedVector2Array(), "k": 0, "t": randf(), "tir": 1.0, "vu": 0.0}
	for i in n():
		if not j[i].ordi and i != moi:
			var fa := MeshInstance3D.new()
			fa.mesh = Armes.pistolet(coul(i))
			j[i].av.md.add_child(fa)
func demarre() -> void: t_prot = 2
func affiche() -> void: var l := range(n()); l.sort_custom(func(a: int, b: int) -> bool: return sc[a] > sc[b]); tab.met("Premier à %d" % but, l.map(func(i: int) -> Array: return [j[i].nom, sc[i]]), "", l.find(moi))
func _bloque(p: Vector3, r: float) -> bool:
	for q: Array in murs:
		if absf(p.x - q[0].x) < q[1].x / 2 + r and absf(p.z - q[0].z) < q[1].z / 2 + r:
			return true
	return false
func borne(p: Vector3) -> Vector3: return _pousse(p, .34)
func _pousse(p: Vector3, r: float) -> Vector3:
	for k in 2:
		for q: Array in murs:
			var dx: float = p.x - q[0].x; var dz: float = p.z - q[0].z; var ex: float = q[1].x / 2 + r - absf(dx); var ez: float = q[1].z / 2 + r - absf(dz)
			if ex > 0 and ez > 0:
				if ex < ez:
					p.x += ex * (1 if dx > 0 else -1)
				else: p.z += ez * (1 if dz > 0 else -1)
	return Vector3(clampf(p.x, -T + .9, T - .9), 0, clampf(p.z, -T + .9, T - .9))
func _mur(o0: Vector3, d: Vector3, mx: float) -> float: # distance au premier mur
	var best := mx
	if d.y < -.001:
		best = minf(best, -o0.y / d.y)
	for q: Array in murs:
		var b := AABB(q[0] - q[1] / 2, q[1])
		var h: Variant = b.intersects_ray(o0, d)
		if h != null:
			best = minf(best, o0.distance_to(h))
	return best
func tete(i: int) -> Vector3: return app.cam.global_position if i == moi else j[i].av.tete.position
func vivant(i: int) -> bool: return t_mort <= 0 if i == moi else (bots[i].mort <= 0 if bots.has(i) else j[i].av.visible)
func _rayon(o0: Vector3, d: Vector3, moi_t: int) -> Array: # [distance, joueur, tête]
	var mu := _mur(o0, d, 60); var qui := -1; var te := false
	for i in n():
		if i == moi_t or not vivant(i): continue
		var h := tete(i)
		var a := Armes.rayon_sphere(o0, d, h, .17)
		if a > 0 and a < mu:
			mu = a
			qui = i
			te = true
		var bas := maxf(h.y - 1.15, .25)
		for k in 4:
			var c := Vector3(h.x, lerpf(h.y - .32, bas, k / 3.0), h.z)
			a = Armes.rayon_sphere(o0, d, c, .25)
			if a > 0 and a < mu:
				mu = a
				qui = i
				te = false
	return [mu, qui, te]
func maj(dt: float) -> void:
	recul = move_toward(recul, 0, dt * 6); ind = move_toward(ind, 0, dt * 1.6); var mf: Main = app.main_forte(); var g: Main = app.main_faible(); var b := mf.vise.basis
	if g.pt and arme > 0 and g.global_position.distance_to(mf.global_position) > .12: var z := (mf.global_position - g.global_position).normalized(); var x := b.y.cross(z).normalized(); b = Basis(x, z.cross(x), z)
	b = b * Forme.rot(recul * [.10, .03, .16][arme])
	for k in 3:
		arm[k].visible = k == arme and moi >= 0 and t_mort <= 0
	arm[arme].global_transform = Transform3D(b, mf.global_position + b.z * recul * .025); mf.gant.global_transform = Transform3D(b, mf.global_position + b * Vector3(0, -.035, .035)); hud.global_transform = Transform3D(b * Forme.rot(-.5), mf.global_position + b * Vector3(-.06, .10, .05)); hud.text = "%d vie\n%s" % [ceili(vie), "Recharge…" if t_rech > 0 else "%d / %d" % [mun[arme], CH[arme]]]; hud.modulate = Color(.6, 1, .75) if vie > 60 else Color(1, .85, .35) if vie > 30 else Color(1, .4, .35)
	tab.global_transform = Transform3D(g.vise.basis * Forme.rot(-1.0) * Basis.from_scale(Vector3.ONE * .22), g.global_position + g.vise.basis * Vector3(0, .12, -.04)); tab.visible = moi >= 0 and not app.plat; hud.visible = not app.plat
	if not app.occupe and app.t_ann >= 0 and (ind > 0 or app.voile.visible) and lance: app.voile.visible = ind > .01; app.voile.material_override.albedo_color = Color(.75, .08, .05, ind * .45)
	if not lance or fini: return
	for q: Dictionary in soins:
		q.t -= dt; q.n.visible = q.t <= 0; q.n.rotation.y += dt * 1.5
		if q.t <= 0 and moi >= 0 and t_mort <= 0 and vie < 100 and Vector2(q.n.position.x - app.pos_joueur().x, q.n.position.z - app.pos_joueur().z).length() < .8: q.t = 15; vie = minf(100, vie + 50); Son.joue("piece", .8); envoie("so", soins.find(q))
	if moi >= 0: _moi(dt, b, mf, g)
	if hote():
		for i: int in bots:
			_bot(i, bots[i], dt)
	elif not bots.is_empty():
		for i: int in bots:
			var q: Dictionary = bots[i]
			app.pose_bot(i, j[i].get("bp", q.p), j[i].get("by", 0.0), Vector3(-.05, 1.15, -.5), Vector3(.14, 1.2, -.28))
	t_env += dt
	if hote() and app.reseau and t_env > .1 and bots.size(): t_env = 0; envoie("bo", bots.keys().map(func(i: int) -> Array: return [i, bots[i].p, bots[i].y, bots[i].mort > 0]))
func _moi(dt: float, b: Basis, mf: Main, g: Main) -> void:
	t_tir -= dt
	t_prot -= dt
	t_soin += dt
	if t_soin > 6 and vie < 100:
		vie = minf(100, vie + dt * 12)
	if t_mort > 0:
		t_mort -= dt
		marche = false
		if t_mort <= 0:
			_renait()
		return
	marche = true
	if t_rech > 0:
		t_rech -= dt
		if t_rech <= 0:
			mun[arme] = CH[arme]
	elif (mf.ap or mun[arme] == 0) and mun[arme] < CH[arme]: t_rech = [1.0, 1.5, 2.0][arme]; Son.ici("recharge", mf.global_position, .9)
	if g.ap and o.arme == 0: arme = (arme + 1) % 3; t_rech = 0; Son.ici("clic", mf.global_position, .8); dit(NOMA[arme], "", .8)
	if app.ui_ouverte or t_rech > 0 or t_tir > 0 or mun[arme] <= 0 or not (mf.gt if arme == 1 else mf.gp): return
	mun[arme] -= 1; t_tir = CAD[arme]; recul = 1; mf.vibre([.7, .5, 1.0][arme], [.05, .03, .1][arme]); var o0: Vector3 = arm[arme].global_transform * [Vector3(0, .04, -.18), Vector3(0, .042, -.39), Vector3(0, .05, -.7)][arme]; Son.joue(["tir", "tir", "pompe"][arme], [.8, .6, 1.0][arme], [1.0, 1.25, 1.0][arme]); Armes.flash(self, o0); var fins := []; var touche := {}
	for k in ([1, 1, 8][arme] as int):
		var dv: float = [.004, .016, .05][arme]
		var d := (-b.z + Vector3(randfn(0, dv), randfn(0, dv), randfn(0, dv))).normalized()
		var r := _rayon(o0, d, moi)
		var fin: Vector3 = o0 + d * r[0]
		fins.append(fin)
		Armes.tracer(self, o0, fin, Color(1, .88, .5, .7), .004)
		if r[1] >= 0:
			touche[r[1]] = touche.get(r[1], 0.0) + DEG[arme] * (1.8 if r[2] else 1.0) * clampf(1.4 - r[0] * [.01, .015, .06][arme], .3, 1)
		elif k < 3: eclats(fin, Color(.8, .75, .65), 4, 1.5, .02)
	envoie("t", [o0, fins.slice(0, 3), arme])
	for i: int in touche:
		Son.joue("touche", .8)
		eclats(tete(i) - Vector3(0, .4, 0), coul(i), 10, 2.5, .03)
		mf.vibre(.4, .03)
		if bots.has(i) and hote():
			_bot_touche(i, moi, touche[i])
		else: envoie("h", [i, touche[i]])
func _recoit(de: int, dg: float) -> void:
	if t_mort > 0 or t_prot > 0 or moi < 0 or fini: return
	vie -= dg; t_soin = 0; ind = 1; Son.joue("blesse", .8); app.vibre(.8, .1)
	if vie <= 0: t_mort = 3; vie = 0; envoie("m", [moi, de]); _mort(moi, de); Son.joue("defaite", .5); dit("Touché par %s" % j[de].nom, "Retour dans 3 secondes", 2.6)
func _renait() -> void: vie = 100; t_prot = 2; mun = CH.duplicate(); t_rech = 0; var p := _loin(moi); app.placer(p, atan2(p.x, p.z), true)
func _loin(i: int) -> Vector3:
	var best: Vector3 = DEP[0]; var bd := -1.0
	for q: Vector3 in DEP:
		var dm := 99.0
		for k in n():
			if k != i and vivant(k):
				dm = minf(dm, tete(k).distance_to(q))
		dm += randf() * 3
		if dm > bd:
			bd = dm
			best = q
	return best
func _mort(qui: int, par: int) -> void:
	if fini: return
	if par != qui and par >= 0: sc[par] += 1
	eclats(tete(qui) - Vector3(0, .5, 0), coul(qui), 40, 4.5, .06)
	Son.ici("explosion", tete(qui), .5, 1.6)
	affiche()
	if par == moi and qui != moi:
		dit("+1", j[qui].nom, 1.0)
		Son.joue("piece", .8)
	if sc[par] >= but: ind = 0; app.voile.visible = false; termine(sc)
func _bot_touche(i: int, de: int, dg: float) -> void:
	var q: Dictionary = bots[i]
	if q.mort > 0:
		return
	q.v -= dg; q["cible"] = de; q.vu = 1.5
	if q.v <= 0: q.mort = 3.0; envoie("m", [i, de]); _mort(i, de)
func _bot(i: int, q: Dictionary, dt: float) -> void:
	var nv := mini(o.niv, 2); var av: Avatar = j[i].av
	if q.mort > 0:
		q.mort -= dt; av.visible = false
		if q.mort <= 0: q.p = _loin(i); q.v = 100.0; q.ch = PackedVector2Array(); av.cible = []; av.vu = false
		return
	q.t -= dt; q.tir -= dt; q.vu -= dt; var ot: Vector3 = q.p + Vector3(0, 1.55, 0)
	if q.t < 0: # cherche une cible visible
		q.t = .25; var bd := 99.0; var c := -1
		for k in n():
			if k == i or not vivant(k) or (k == moi and t_prot > 0): continue
			var d := tete(k) - ot
			if d.length() < bd and _mur(ot, d.normalized(), d.length() + .1) >= d.length() - .15:
				bd = d.length()
				c = k
		if c >= 0:
			if q.get("cible", -1) != c or q.vu <= 0:
				q.tir = maxf(q.tir, [1.1, .7, .4][nv])
			q["cible"] = c; q.vu = 1.2
	var voit: bool = q.vu > 0 and q.get("cible", -1) >= 0 and vivant(q.cible); var ydes: float = q.y; var vit: float = [1.5, 2.1, 2.7][nv]
	if q.ch.size() <= q.k or q.ch.is_empty():
		var a := Vector2i(roundi(q.p.x), roundi(q.p.z))
		var bb := Vector2i(R.randi_range(-15, 15), R.randi_range(-15, 15))
		if q.get("cible", -1) >= 0 and randf() < .6:
			var h := tete(q.cible)
			bb = Vector2i(clampi(roundi(h.x) + randi_range(-4, 4), -15, 15), clampi(roundi(h.z) + randi_range(-4, 4), -15, 15))
		if not grille.is_point_solid(bb): grille.set_point_solid(a, false); q.ch = grille.get_point_path(a, bb); q.k = 1
	elif q.k < q.ch.size():
		var c := Vector3(q.ch[q.k].x, 0, q.ch[q.k].y)
		var d: Vector3 = c - q.p
		if d.length() < .25:
			q.k += 1
		else: q.p = _pousse(q.p + d.normalized() * vit * dt * (.55 if voit else 1.0), .3); ydes = atan2(-d.x, -d.z)
	if voit:
		var d := tete(q.cible) - Vector3(0, .35, 0) - ot; ydes = atan2(-d.x, -d.z)
		if q.tir <= 0 and absf(angle_difference(q.y, ydes)) < .3:
			q.tir = randf_range(.35, .6) * [2.0, 1.3, .8][nv]; var o0: Vector3 = av.md.global_position + d.normalized() * .35; var dv: float = [.085, .05, .028][nv]; var dd := ((tete(q.cible) - Vector3(0, .35, 0) - o0).normalized() + Vector3(randfn(0, dv), randfn(0, dv), randfn(0, dv))).normalized(); var r := _rayon(o0, dd, i); var fin: Vector3 = o0 + dd * r[0]; Armes.tracer(self, o0, fin, Color(1, .6, .4, .7), .004); Armes.flash(self, o0); Son.ici("tir", o0, 1.2, 1.1); envoie("t", [o0, [fin], 1])
			if r[1] >= 0:
				var dg: float = [10.0, 14.0, 19.0][nv]
				if r[1] == moi:
					_recoit(i, dg)
				elif bots.has(r[1]): _bot_touche(r[1], i, dg)
				else: envoie("hb", [r[1], dg, i])
	q.y = lerp_angle(q.y, ydes, 1 - exp(-dt * 9)); app.pose_bot(i, q.p, q.y, Vector3(-.05, 1.15, -.5), Vector3(.14, 1.2, -.28))
func recu(de: int, ty: String, d: Variant) -> void:
	match ty:
		"t":
			if d is Array and d.size() == 3 and d[0] is Vector3 and d[1] is Array:
				for f: Variant in d[1]:
					if f is Vector3:
						Armes.tracer(self, d[0], f, Color(1, .6, .4, .7), .004)
			if d is Array and d[0] is Vector3: Son.ici("pompe" if d[2] == 2 else "tir", d[0], 1.3); Armes.flash(self, d[0])
		"h":
			if d is Array:
				if d[0] == moi:
					_recoit(de, float(d[1]))
				elif hote() and bots.has(d[0]): _bot_touche(d[0], de, float(d[1]))
		"hb":
			if d is Array and d[0] == moi:
				_recoit(int(d[2]), float(d[1]))
		"m":
			if d is Array and d[0] is int and d[0] < n():
				_mort(d[0], d[1])
		"so":
			if d is int and d < soins.size():
				soins[d].t = 15
		"bo":
			if d is Array:
				for q: Array in d:
					if bots.has(q[0]):
						j[q[0]]["bp"] = q[1]
						j[q[0]]["by"] = q[2]
						bots[q[0]].mort = 1.0 if q[3] else 0.0
						j[q[0]].av.visible = not q[3]
func parti(i: int) -> void:
	if j[i].has("av"):
		j[i].av.visible = false
		j[i].av.queue_free()
		j[i].av = Avatar.new(j[i])
		add_child(j[i].av)
# ---------- écran plat
func plat() -> Dictionary: return {"m": "vise", "marche": true, "pitch": 0.0, "fov": 66.0, "btn": [["a", "Charger"], ["b", "Arme"]]}
func portee_vise() -> float: return clampf(_mur(app.cam.global_position, -app.cam.global_basis.z, 40), 3.0, 40.0)
func dessine(h: Control, k: float) -> void:
	if not lance or moi < 0: return
	var x := 230.0 * k if app.plat.tactile else 0.0; var y := h.size.y - 84 * k; h.pave(Rect2(x + 20 * k, y, 300 * k, 60 * k), Color(.055, .231, .227, .86)); h.pave(Rect2(x + 70 * k, y + 18 * k, 236 * k, 24 * k), Color(0, 0, 0, .4), 12)
	if vie > 1: h.pave(Rect2(x + 70 * k, y + 18 * k, maxf(236 * k * vie / 100, 20 * k), 24 * k), Color(.35, .86, .42) if vie > 50 else Color(.99, .76, .22) if vie > 25 else Color(1, .33, .2), 12)
	h.draw_rect(Rect2(x + 38 * k, y + 25 * k, 22 * k, 9 * k), Color(1, .4, .35)); h.draw_rect(Rect2(x + 44.5 * k, y + 18.5 * k, 9 * k, 22 * k), Color(1, .4, .35)); var s := "Recharge…" if t_rech > 0 else "%s   %d sur %d" % [NOMA[arme], mun[arme], CH[arme]]
	h.pave(Rect2(x + 330 * k, y, 330 * k, 60 * k), Color(.055, .231, .227, .86)); h.tx(Vector2(x + 330 * k, y + 14 * k), s, 25, Color(1, .957, .871), null, HORIZONTAL_ALIGNMENT_CENTER, 330 * k)
