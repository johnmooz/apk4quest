extends Jeu
const D := 11.0; const RB := .125; var sc := [0, 0]; var coups := [0, 0]; var hist := [[], []]; var tireur := 0; var ph := ""; var b: Node3D; var p := Vector3.ZERO; var v := Vector3.ZERO; var spin := 0.0; var L := 5.0; var H := 2.2; var nb := 5; var t_ph := 0.0; var pied: MeshInstance3D; var gt: Array = []; var pa := Vector3.INF; var bot_c := Vector3.ZERO; var bot_p := Vector3.ZERO; var bot_h := 0.0; var rate := Vector3.ZERO; var jeu_id := 0; var sauve_b := false
func zone() -> Rect2: return Rect2(-5, -D - 2.5, 10, D + 5)
func place(i: int) -> Vector3: return Vector3(-.12, 0, .55) if i == tireur else Vector3(0, 0, -D + .35)
func angle(i: int) -> float: return 0.0 if i == tireur else PI
func gard() -> int: return 1 - tireur
func borne(q: Vector3) -> Vector3: return Vector3(clampf(q.x, -1.6, 1.6), 0, clampf(q.z, -.3, 2)) if moi == tireur else Vector3(clampf(q.x, -L / 2, L / 2), 0, clampf(q.z, -D + .1, -D + 1.4))
func prepare() -> void:
	L = [3.8, 5.0, 6.4][o.but]; H = [1.9, 2.2, 2.4][o.but]; nb = [3, 5, 10][o.nb]; var f := Forme.new(); var bl := Color(.97, .97, .97)
	f.quad(Vector3(-5, .01, -D - 2), Vector3(5, .01, -D - 2), Vector3(5, .01, 2), Vector3(-5, .01, 2), dec.i.csol if dec.i.sol == "herbe" else Color(.34, .55, .26), "herbe")
	for s: float in [-1.0, 1.0]: f.cyl(Vector3(s * L / 2, H / 2, -D), .055, .055, H, bl, "laque", Basis.IDENTITY, 14); f.baton(Vector3(s * L / 2, 0, -D - 1.3), Vector3(s * L / 2, H, -D - .5), .02, Color(.6, .6, .62), "acier", 6); f.baton(Vector3(s * L / 2, H, -D), Vector3(s * L / 2, H, -D - .5), .02, Color(.6, .6, .62), "acier", 6); f.boite(Vector3(s * 4.2, .014, -D / 2), Vector3(.09, .004, D), bl)
	f.cyl(Vector3(0, H, -D), .055, .055, L + .11, bl, "laque", Forme.rot(0, 0, PI / 2), 14); f.boite(Vector3(0, .014, -D), Vector3(8.5, .004, .1), bl); f.anneau(Vector3(0, .014, 0), .13, .02, bl, "mat", Basis.IDENTITY, 18, 4); f.boite(Vector3(0, .014, -D + 5), Vector3(8.5, .004, .09), bl)
	var fi := Color(.93, .94, .96); var nx := int(L / .2) # filet
	for k in nx + 1: var x := -L / 2 + L * k / nx; f.baton(Vector3(x, 0, -D - 1.3), Vector3(x, H, -D - .5), .005, fi, "mat", 3); f.baton(Vector3(x, H, -D - .5), Vector3(x, H, -D), .005, fi, "mat", 3)
	for k in 11:
		var u := k / 11.0
		f.baton(Vector3(-L / 2, H * u, -D - 1.3 + .8 * u), Vector3(L / 2, H * u, -D - 1.3 + .8 * u), .005, fi, "mat", 3)
		for s: float in [-1.0, 1.0]:
			f.baton(Vector3(s * L / 2, H * u, -D), Vector3(s * L / 2, H * u, -D - 1.3 + .8 * u), .005, fi, "mat", 3)
	visuel(f); b = Node3D.new(); add_child(b); f = Forme.new(); var c := coul(0); f.globe(Vector3.ZERO, RB, c.lerp(Color(1, 1, 1), .25), "b_foot", 32)
	b.add_child(f.noeud()); pied = MeshInstance3D.new(); f = Forme.new(); var cp := Color(.12, .12, .14); f.sphere(Vector3(0, .0, -.05), .075, cp, "plastique", 16, Vector3(.72, .68, 1.7)); f.cyl(Vector3(0, .08, .05), .05, .055, .13, cp, "plastique", Basis.IDENTITY, 16); f.bloc(Vector3(0, -.05, -.03), Vector3(.09, .02, .26), Color(.95, .95, .95), "plastique", .008)
	for k in 3: f.baton(Vector3(.045, .035, -.10 + k * .035), Vector3(.05, -.03, -.05 + k * .035), .006, Color(1, .8, .2), "plastique", 5); f.baton(Vector3(-.045, .035, -.10 + k * .035), Vector3(-.05, -.03, -.05 + k * .035), .006, Color(1, .8, .2), "plastique", 5)
	f.cyl(Vector3(0, .24, .055), .056, .048, .24, Color(.9, .2, .15), "tissu", Basis.IDENTITY, 16, false); f.cyl(Vector3(0, .34, .055), .057, .057, .03, Color(1, 1, 1), "tissu", Basis.IDENTITY, 16, false); pied.mesh = f.maillage(); add_child(pied)
	for i in 2:
		var l := []
		for s in 2:
			f = Forme.new(); var g := coul(i, "gant"); f.sphere(Vector3(0, 0, -.02), .075, g, "caoutchouc", 14, Vector3(1.05, .5, 1.2))
			for k in 4: f.baton(Vector3(-.055 + k * .037, 0, -.08), Vector3(-.065 + k * .043, 0, -.17), .021, g.lightened(.12), "caoutchouc", 9); f.sphere(Vector3(-.065 + k * .043, 0, -.17), .021, g.lightened(.12), "caoutchouc", 9)
			var m := f.noeud(); add_child(m); m.visible = false; l.append(m)
		gt.append(l)
	tab = Tableau.new(); add_child(tab); tab.position = Vector3(-4.4, 1.8, -D * .45); tab.rotation.y = .9; var tab2 := Tableau.new(); tab2.name = "t2"; add_child(tab2); tab2.position = Vector3(3.6, 1.8, 1.8); tab2.rotation.y = PI + .4; affiche()
func affiche() -> void:
	var l := []
	for i in n():
		l.append([j[i].nom, "".join(hist[i].slice(-6).map(func(x: bool) -> String: return "O " if x else "x ")) + "  %d" % sc[i]])
	for q: Tableau in [tab, get_node("t2")]: q.met("Tirs au but", l, "O : but, x : raté", tireur)
func demarre() -> void: _coup()
func _coup() -> void:
	ph = "attend"; t_ph = 0; jeu_id += 1; p = Vector3(0, RB + .012, 0); v = Vector3.ZERO; spin = 0; pa = Vector3.INF; rate = Vector3.ZERO; sauve_b = false; affiche(); app.placer(place(moi) if moi >= 0 else Vector3(4, 0, -5), angle(moi) if moi >= 0 else PI / 2, true); dit("Tu tires !" if moi == tireur else ("Tu es dans les cages !" if moi >= 0 else ""), "", 1.6); Son.joue("sifflet", .6); bot_p = Vector3(0, 0, -D + .35); bot_h = 1.0; bot_c = bot_p
func maj(dt: float) -> void:
	if not lance or fini: return
	t_ph += dt; pied.visible = moi == tireur and ph == "attend"
	for m: Main in app.mains: m.gant.visible = moi == tireur and m != app.main_forte() or moi < 0
	for i in 2:
		for s in 2:
			var vis: bool = i == gard(); gt[i][s].visible = vis
			if vis and i == moi: gt[i][s].global_transform = Transform3D(app.mains[s].vise.basis, app.mains[s].global_position)
			elif vis and j[i].has("av"): var g: Node3D = j[i].av.mg if s == 0 else j[i].av.md; gt[i][s].global_transform = g.global_transform
	if ph == "attend":
		if moi == tireur: _frappe(dt)
		elif j[tireur].ordi and hote() and t_ph > 2.6:
			var e: float = [.55, .75, .92][mini(o.niv, 2)]; var c := Vector3(randf_range(-1, 1) * L * .5 * e, randf_range(.2, H * e), -D); var tv: float = [1.25, .95, .72][mini(o.niv, 2)]; _tire((c - p) / tv + Vector3(0, dec.gravite() * tv / 2, 0), randf_range(-1, 1) * .8)
		if t_ph > 40 and hote() and not j[tireur].ordi: _verdict(false, "Trop long"); envoie("res", [false, "Trop long"])
	elif ph == "vol": _vol(dt)
	b.global_position = p
	if v.length() > .1: b.rotate(Vector3(v.z, 0, -v.x).normalized(), v.length() * dt / RB * .6)
	for i in 2:
		if j[i].ordi:
			_bot(i, dt)
func _frappe(dt: float) -> void:
	if app.plat: return
	var m: Main = app.main_forte()
	var h := m.global_position
	var pp := Vector3(h.x, maxf(h.y - .72, .07), h.z)
	var y := atan2(m.vise.basis.z.x, m.vise.basis.z.z)
	pied.global_transform = Transform3D(Forme.rot(clampf((pp.y - .1) * -.6, -.7, 0), y, 0), pp)
	if pa == Vector3.INF:
		pa = pp
	var vv := (pp - pa) / maxf(dt, .001); var a := pa; pa = pp; var pr := Geometry3D.get_closest_point_to_segment(p, a, pp + Vector3(0, 0, -.06))
	if vv.length() > 1.3 and vv.z < -.8 and pr.distance_to(p) < RB + .11:
		var e := m.elan(); var dx := clampf((p.x - pr.x) / RB, -1, 1); var f := clampf(Vector2(e.x, e.z).length() * gain() * 2.3 + 2.5, 6, 24); var d := Vector3(e.x, 0, e.z).normalized(); d = (d + Vector3(dx * .22, 0, 0)).normalized(); var mont := clampf(.12 + maxf(e.y, 0) * .06 + (.10 if pp.y < .12 else 0.0), .05, .42); m.vibre(1, .1); _tire(d * f + Vector3(0, f * mont, 0), -dx * 1.3)
func _tire(vi: Vector3, s: float) -> void: envoie("tir", [vi, s]); _part(vi, s)
func _part(vi: Vector3, s: float) -> void: v = vi; spin = s; ph = "vol"; t_ph = 0; Son.ici("frappe", p, 1.5); _vise_bot()
func _vise_bot() -> void:
	if not j[gard()].ordi: return
	var tv := (D - .3) / maxf(-v.z, 1); var c := p + v * tv + Vector3(spin * .5 * tv * tv, -.5 * dec.gravite() * tv * tv, 0); var e: float = [.75, .42, .2][mini(o.niv, 2)]; bot_c = Vector3(clampf(c.x + randfn(0, e), -L / 2 + .3, L / 2 - .3), 0, -D + .3); bot_h = clampf(c.y + randfn(0, e * .6), .3, H - .1)
func _bot(i: int, dt: float) -> void:
	if i == gard():
		if ph == "vol" and t_ph > [.30, .22, .14][mini(o.niv, 2)]: bot_p = bot_p.move_toward(bot_c, dt * [2.4, 3.6, 5.2][mini(o.niv, 2)])
		elif ph == "attend": bot_p = Vector3(sin(t * 1.5) * .35, 0, -D + .35); bot_h = 1.0
		var hh := move_toward(j[i].get("bh", 1.0), bot_h, dt * 4); j[i]["bh"] = hh; app.pose_bot(i, bot_p, PI, Vector3(-.26, hh, -.3), Vector3(.26, hh, -.3), 1.62)
	else: app.pose_bot(i, Vector3(.1, 0, 1.2 - clampf(t_ph - 1.9, 0, .7) * 1.2), 0)
func _vol(dt: float) -> void:
	for k in 3:
		var h := dt / 3; var a := p; v += Vector3(spin, -dec.gravite(), 0) * h; v *= 1 - .08 * h; p += v * h
		if p.y < RB + .012:
			p.y = RB + .012
			if v.y < -.6:
				Son.ici("rebond", p, .5)
			v.y = absf(v.y) * .55; v.x *= .97; v.z *= .97
		if a_moi(gard()) and not sauve_b and p.z < -D + 1.3 and p.z > -D - .1:
			var gg := gard(); var pts: Array = []
			for s in 2: pts.append([gt[gg][s].global_position, .15 + RB])
			var tt: Vector3 = (app.cam.global_position if not app.plat else app.hist_pos + Vector3(0, 1.6, 0)) if gg == moi else j[gg].av.tete.position; pts.append([tt, .14 + RB]); pts.append([tt - Vector3(0, .45, 0), .19 + RB]); pts.append([tt - Vector3(0, .95, 0), .14 + RB])
			for q: Array in pts:
				if p.distance_to(q[0]) < q[1]:
					sauve_b = true
					var nn := (p - (q[0] as Vector3)).normalized()
					v = v.bounce(nn) * .45 if v.dot(nn) < 0 else v * .5
					v.z = absf(v.z) * .8 + 1
					if gg == moi:
						app.vibre(1, .15)
					envoie("arr", [p, v]); Son.ici("frappe", p, 1); break
		if a.z > -D and p.z <= -D:
			for s: float in [-1.0, 1.0]:
				if absf(p.x - s * L / 2) < RB + .055 and p.y < H + .1:
					v.z = absf(v.z) * .5
					v.x = -s * 2
					p.z = -D + .2
					Son.ici("cercle", p, 1.4)
					sauve_b = true
			if absf(p.y - H) < RB + .05 and absf(p.x) < L / 2: v.z = absf(v.z) * .5; p.z = -D + .2; Son.ici("cercle", p, 1.4); sauve_b = true
		if p.z < -D - .5 and absf(p.x) < L / 2 and p.y < H:
			v *= .82
			if p.z < -D - 1.1:
				v.z = 0
	if a_moi(gard()):
		var but := p.z < -D - RB and absf(p.x) < L / 2 and p.y < H
		if but:
			envoie("res", [true, ""])
			_verdict(true, "")
		elif t_ph > 2.6 or p.z < -D - 1 or (sauve_b and t_ph > .9 and p.z > -D + .8): var tx := "Arrêté !" if sauve_b else "À côté !"; envoie("res", [false, tx]); _verdict(false, tx)
func _verdict(but: bool, tx: String) -> void:
	if ph == "res": return
	ph = "res"
	hist[tireur].append(but)
	coups[tireur] += 1
	if but:
		sc[tireur] += 1
		Son.joue("bravo", 1)
		Son.ici("filet", p, 1.5)
		dit("BUT !", j[tireur].nom, 1.8)
		if tireur == moi:
			app.confettis()
	else: Son.joue("oh", .8); dit(tx, "", 1.6)
	affiche(); var k := jeu_id; get_tree().create_timer(2.3, false).timeout.connect(func() -> void: if k == jeu_id and not fini: _suite())
	var w := create_tween(); w.tween_method(func(_x: float) -> void: _roule(), 0.0, 1.0, 1.2)
func _roule() -> void:
	v.y -= .15
	p += v * .016
	if p.y < RB:
		p.y = RB
		v *= .9
	if p.z < -D - 1.1: p.z = -D - 1.1
func _suite() -> void:
	var a: int = coups[0]
	var c: int = coups[1]
	if a == c and a >= nb and sc[0] != sc[1]:
		termine(sc, false, "buts")
		return
	if a <= nb and c <= nb:
		for i in 2:
			if sc[i] + maxi(0, nb - coups[i]) < sc[1 - i]:
				termine(sc, false, "buts")
				return
	tireur = 1 - tireur; _coup()
func recu(de: int, ty: String, d: Variant) -> void:
	match ty:
		"tir":
			if d is Array and d[0] is Vector3 and ph == "attend":
				_part(d[0], float(d[1]))
		"arr":
			if d is Array and d[0] is Vector3:
				p = d[0]
				v = d[1]
				sauve_b = true
				Son.ici("frappe", p, 1)
		"res":
			if d is Array:
				_verdict(bool(d[0]), str(d[1]))
func parti(i: int) -> void: j[i].ordi = true; o["niv"] = 0
# ---------- écran plat
func plat() -> Dictionary: return {"m": "lance", "pitch": -.05, "fov": 46.0, "suit": .06}
func main_plat(pl: Plat, dt: float) -> void:
	if moi < 0: return
	if moi == tireur:
		pl.prof["abs"] = Vector3(.0, 1.55, 2.6); pl.prof["yaw"] = 0.0; pl.prof["repere"] = true
		if ph != "attend": pl.jauge(dt); return
		var ok := pl.jauge(dt); var c := pl.sur_plan(Plane(Vector3.BACK, -D)); c.y = maxf(c.y, .15); pl.cible = c; var a := pl.anim_l if pl.tir_d else 0.0; pied.global_transform = Transform3D(Forme.rot(-.5 * a, .12, 0), Vector3(.13, .10 + a * .22, .34 + a * .45)); pa = Vector3.INF
		if ok: pied.global_transform.origin = p + Vector3(0, .02, .1); var f := pl.force(pl.charge); var v0 := tendu(p, c, 17.0, dec.gravite()); v0.y *= 1 + (f - 1) * 1.6; _tire(v0 * (1 + (f - 1) * .7), 0.0)
	else:
		pl.prof["abs"] = Vector3(0, 1.75, -D - 2.6); pl.prof["yaw"] = PI; pl.prof["repere"] = false; pl.jauge(dt); var c := pl.sur_plan(Plane(Vector3.BACK, -D + .45)); c = Vector3(clampf(c.x, -L / 2, L / 2), clampf(c.y, .15, H), c.z); app.hist_pos.x = clampf(c.x, -L / 2 + .3, L / 2 - .3)
		for k in 2: pl.tient(app.mains[k], c + Vector3((.13 if k == 0 else -.13), 0, 0), Vector3(0, .8, .5), 0.0, Vector3.BACK)
