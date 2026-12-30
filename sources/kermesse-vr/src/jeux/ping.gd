extends Jeu
const H := .76; const HL := 1.37; const HW := .7625; const ZC := -1.75; const RB := .02
var sc := [0, 0]; var but := 7; var p := Vector3.ZERO; var v := Vector3.ZERO; var spin := Vector3.ZERO; var bn: MeshInstance3D; var ombre: MeshInstance3D; var raq: Array = []; var ph := "service"; var serv := 0; var vers := 1; var rebonds := 0; var tenue := false; var t_ph := 0.0; var hq: Array = [[], []]; var bot := Vector3.ZERO; var bot_c := Vector3.ZERO; var rate := false; var ech := 0; var no := 0; var tf := 1.0; var trace: Array = []
func zone() -> Rect2: return Rect2(-2.6, ZC - 3.4, 5.2, 6.8)
func place(i: int) -> Vector3: return Vector3(0, 0, .1) if i == 0 else Vector3(0, 0, ZC * 2 - .1)
func angle(i: int) -> float: return 0.0 if i == 0 else PI
func sg(i: int) -> float: return 1.0 if i == 0 else -1.0
func prepare() -> void:
	but = [5, 7, 11][o.pts]; tf = [1.25, 1.0, .8][o.vit]; var f := Forme.new(); var c := Color(.08, .30, .42); f.pousse(Forme.pl(Vector3(0, 0, ZC)))
	for s: float in [-1.0, 1.0]:
		f.bloc(Vector3(0, H - .0125, s * (HL / 2 + .001)), Vector3(HW * 2, .025, HL - .004), c, "mat", .003)
		for q: float in [-1.0, 1.0]:
			f.baton(Vector3(q * .6, 0, s * .95), Vector3(q * .6, H - .02, s * .95), .025, Color(.3, .32, .35), "acier", 10)
			f.boite(Vector3(q * (HW - .01), H + .0005, s * HL / 2), Vector3(.02, .001, HL), Color(1, 1, 1))
	for s: float in [-1.0, 1.0]: f.boite(Vector3(0, H + .0005, s * (HL - .01)), Vector3(HW * 2, .001, .02), Color(1, 1, 1)); f.baton(Vector3(s * (HW + .06), H - .03, 0), Vector3(s * (HW + .06), H + .155, 0), .008, Color(.2, .2, .22), "acier", 8); f.boite(Vector3(0, H + .0006, s * HL / 2), Vector3(.004, .001, HL), Color(1, 1, 1))
	f.boite(Vector3(0, H + .15, 0), Vector3(HW * 2 + .12, .012, .004), Color(1, 1, 1), "tissu")
	for k in 60:
		var x := -HW - .05 + k * (HW * 2 + .1) / 59
		f.boite(Vector3(x, H + .075, 0), Vector3(.0022, .15, .001), Color(.12, .14, .16))
	for k in 6: f.boite(Vector3(0, H + .012 + k * .024, 0), Vector3(HW * 2 + .1, .0022, .001), Color(.12, .14, .16))
	f.retire(); visuel(f)
	for i in 2:
		f = Forme.new()
		var r := coul(i)
		f.cyl(Vector3(0, 0, -.135), .078, .078, .008, Color(.80, .62, .42), "fil", Forme.rot(0, 0, PI / 2), 28)
		for s: float in [-1.0, 1.0]:
			f.cyl(Vector3(s * .0055, 0, -.137), .076, .076, .004, r if s > 0 else Color(.10, .10, .11), "caoutchouc", Forme.rot(0, 0, PI / 2), 28)
		f.bloc(Vector3(0, 0, -.005), Vector3(.022, .028, .11), Color(.70, .48, .30), "vernis", .008); f.bloc(Vector3(0, 0, -.062), Vector3(.012, .05, .03), Color(.80, .62, .42), "fil", .004); raq.append(visuel(f))
	f = Forme.new(); f.sphere(Vector3.ZERO, RB, Color(1, .62, .15), "mat", 14); bn = visuel(f); f = Forme.new(); f.disque(Vector3.ZERO, .022, Color(0, 0, 0, .35), "voile", Basis.IDENTITY, 16); ombre = visuel(f, Vector3.ZERO, false); bot = Vector3(.2, .95, ZC - HL - .25); bot_c = bot
	tab = Tableau.new(1.2, .8)
	add_child(tab)
	tab.position = Vector3(-2.3, 1.6, ZC - 1.0)
	tab.rotation.y = .75 if moi != 1 else PI - .75
	affiche()
	if moi == 1:
		tab.position.z = 2 * ZC - tab.position.z
func affiche() -> void: tab.met("%d - %d" % sc, range(n()).map(func(i: int) -> Array: return [j[i].nom, sc[i]]), "Service : %s. Premier à %d." % [j[serv].nom, but], serv)
func demarre() -> void: _service()
func _service() -> void:
	ph = "service"
	t_ph = 0
	tenue = false
	rebonds = 0
	ech = 0
	affiche()
	if serv == moi:
		dit("À toi de servir", "Prends la balle avec l'autre main, lance-la et frappe", 2.2)
func maj(dt: float) -> void:
	t_ph += dt
	for i in 2:
		var tr := Transform3D.IDENTITY
		if i == moi: tr = app.main_forte().global_transform; app.main_forte().gant.visible = true
		elif j[i].ordi:
			_bot(i, dt)
			var z := sg(i)
			tr = Transform3D(Forme.rot(0, 0 if z > 0 else PI, 0) * Forme.rot(0, PI / 2, 0) * Forme.rot(.3), bot)
			tr.origin -= tr.basis * Vector3(0, 0, -.13)
			app.pose_bot(i, Vector3(bot.x * .8, 0, place(i).z - .1), angle(i), Vector3(-.24, 1, -.2), Vector3.ZERO)
			if j[i].has("av") and j[i].av.cible.size() == 6:
				j[i].av.cible[4] = tr.origin
		elif j[i].has("av"): tr = Transform3D(j[i].av.md.global_basis, j[i].av.md.global_position)
		raq[i].global_transform = tr
		hq[i].append(tr * Vector3(0, 0, -.135))
		if hq[i].size() > 5:
			hq[i].pop_front()
	if not lance or fini: return
	match ph:
		"service": _sert(dt)
		"jeu":
			for s in 4:
				if ph == "jeu":
					_pas(dt / 4)
			if ph == "jeu" and a_moi(vers): _raquette(vers)
	bn.position = p; ombre.visible = absf(p.x) < HW and absf(p.z - ZC) < HL and p.y > H; ombre.position = Vector3(p.x, H + .002, p.z)
func _sert(dt: float) -> void:
	var z := sg(serv)
	if serv == moi:
		var g: Main = app.main_faible()
		if app.plat: p = raq[serv].global_transform * Vector3(0, 0, -.135) + Vector3(0, .02, -.05 * z); _raquette(serv); return
		if v == Vector3.ZERO or tenue: p = g.global_transform * Vector3(0, .02, -.06) if tenue else Vector3(-.25 * z, 1.0 + sin(t * 2) * .02, .02 if serv == 0 else ZC * 2 - .02)
		if g.prend() and not tenue: tenue = true; v = Vector3.ZERO
		elif tenue and g.lache():
			tenue = false
			v = g.elan(Vector3(0, .02, -.06)) + Vector3(0, .3, 0)
			if v.y < 1.0:
				v.y = 1.9
		elif not tenue and v != Vector3.ZERO:
			v.y -= dec.gravite() * dt
			p += v * dt
			if p.y < .5:
				v = Vector3.ZERO
		_raquette(serv)
	elif j[serv].ordi and hote():
		p = bot + Vector3(0, .1 + maxf(0, sin(clampf(t_ph - .8, 0, .7) / .7 * PI)) * .35, sg(serv) * -.06)
		if t_ph > 1.5:
			_frappe_ia(serv)
	else: p = Vector3(-.25 * z, 1.05, place(serv).z)
func _pas(h: float) -> void:
	v += (Vector3(0, -dec.gravite(), 0) + spin.cross(v) * .012 - v * v.length() * .035) * h; var a := p; p += v * h
	if a.y > H + RB and p.y <= H + RB and absf(p.x) < HW + .01 and absf(p.z - ZC) < HL + .01:
		p.y = H + RB; v.y = absf(v.y) * .88; Son.ici("pong", p, .9, 1, .02); var cote := 0 if p.z > ZC else 1
		if a_moi(vers):
			if cote == vers:
				rebonds += 1
				if rebonds >= 2:
					_point(1 - vers, "Deux rebonds")
					return
			else: _point(vers, "Faute de %s" % j[1 - vers].nom); return
	if (a.z - ZC) * (p.z - ZC) < 0 and p.y < H + .155 and p.y > H and absf(p.x) < HW + .06: v.z *= -.12; v.x *= .3; Son.ici("bande", p, .6)
	if a_moi(vers) and (p.y < .3 or absf(p.z - ZC) > 4.2 or absf(p.x) > 4 or t_ph > 6): _point(1 - vers if rebonds > 0 else vers, "Manquée" if rebonds > 0 else "Dehors")
func _raquette(i: int) -> void:
	var l: Array = hq[i]
	if l.size() < 3 or i != moi:
		return
	if app.plat: _raq_plat(i); return
	if ph == "jeu" and rebonds == 0 and ech > 0 and absf(p.z - ZC) < HL: return
	var c: Vector3 = l[-1]; var a: Vector3 = l[-2]; var vr: Vector3 = (l[-1] - l[0]) / maxf((l.size() - 1) * get_process_delta_time(), .001); var q := Geometry3D.get_closest_point_to_segment(p, a, c)
	if q.distance_to(p) < .115 and (v - vr).z * sg(i) > -.2 and (ph == "jeu" or v != Vector3.ZERO):
		var nn := (raq[i] as Node3D).global_basis.x
		if nn.z * sg(i) > 0:
			nn = -nn
		var z := sg(i); var fo := clampf(-vr.z * z, 0, 6); var cx := clampf(nn.x * .9 + vr.x * .13 + p.x * .25, -HW + .1, HW - .1); var cz := ZC - z * clampf(.45 + fo * .16 + (0.0 if nn.y > -.2 else -.2), .35, HL - .12); var h := maxf(p.y, H + .16) + clampf(.10 + nn.y * .25 - fo * .015, .05, .5); app.main_forte().vibre(clampf(.3 + fo * .12, .3, 1), .05); var tv := clampf(.62 - fo * .055, .30, .62) * tf; _envoie(i, Vector3(cx, H + RB, cz), tv, h, Vector3(clampf(-vr.y * z, -4, 4) * 6, 0, 0))
func _envoie(i: int, c: Vector3, tv: float, _h: float, s: Vector3) -> void:
	var g := dec.gravite(); var d := c - p
	for k in 14: # assez haut pour passer le filet
		var vy := d.y / tv + .5 * g * tv; var tn := tv * clampf((ZC - p.z) / (d.z if absf(d.z) > .01 else .01), 0, 1); var yn := p.y + vy * tn - .5 * g * tn * tn
		if yn > H + .19: break
		tv *= 1.08
	var vi := Vector3(d.x / tv, d.y / tv + .5 * g * tv, d.z / tv) * 1.03; envoie("fr", [i, p, vi, s, ech]); _recoit_frappe(i, p, vi, s)
func _recoit_frappe(i: int, pos: Vector3, vi: Vector3, s: Vector3) -> void:
	p = pos; v = vi; spin = s * .5; vers = 1 - i; rebonds = 0; ph = "jeu"; t_ph = 0; ech += 1; Son.ici("ping", p, 1.1); bot_c = Vector3.INF
	if j[vers].ordi: rate = randf() < [.24, .12, .04][mini(o.niv, 2)] * (1 + ech * .05)
func _bot(i: int, dt: float) -> void:
	var z := sg(i); var c := Vector3(.12, .98, ZC + z * (HL + .22))
	if ph == "jeu" and vers == i:
		if bot_c == Vector3.INF: # prévoit le point de frappe
			var q := p; var w := v; var rb := 0
			for k in 240:
				w += (Vector3(0, -dec.gravite(), 0) + spin.cross(w) * .012 - w * w.length() * .035) * .008; q += w * .008
				if q.y < H + RB and w.y < 0 and absf(q.z - ZC) < HL and absf(q.x) < HW: q.y = H + RB; w.y = absf(w.y) * .88; rb += 1
				if (q.z - ZC) * z > HL + .12: break
			bot_c = Vector3(q.x, clampf(q.y, .75, 1.5), ZC + z * (HL + .15)) + (Vector3(.35 * signf(randf() - .5), 0, 0) if rate else Vector3.ZERO)
		c = bot_c
		if a_moi(i) and rebonds == 1 and bot.distance_to(p) < .16: _frappe_ia(i)
	bot = bot.lerp(c, 1 - exp(-dt * [7.0, 9.0, 12.0][mini(o.niv, 2)]))
func _frappe_ia(i: int) -> void: var z := sg(i); var nv := mini(o.niv, 2); _envoie(i, Vector3(randf_range(-1, 1) * [.35, .5, .62][nv], H + RB, ZC - z * randf_range(.55, 1.1)), [.66, .56, .44][nv] * tf, 0, Vector3.ZERO)
func _point(g: int, tx: String) -> void: envoie("pt", [g, tx, no]); _compte(g, tx)
func _compte(g: int, tx: String) -> void:
	if ph == "fin": return
	ph = "fin"; no += 1; sc[g] += 1; v = Vector3.ZERO; Son.joue("piece" if g == moi else "erreur", .7); dit("%d - %d" % sc, tx, 1.4); affiche()
	if sc[g] >= but and absi(sc[0] - sc[1]) >= 2: termine(sc); return
	if (sc[0] + sc[1]) % 2 == 0: serv = 1 - serv
	get_tree().create_timer(1.4, false).timeout.connect(func() -> void: if not fini: _service())
func recu(_de: int, ty: String, d: Variant) -> void:
	if ty == "fr" and d is Array and d.size() == 5 and d[1] is Vector3 and d[2] is Vector3 and d[3] is Vector3 and ph != "fin": _recoit_frappe(clampi(int(d[0]), 0, 1), d[1], d[2], d[3])
	if ty == "pt" and d is Array and d.size() == 3 and d[2] == no: _compte(clampi(int(d[0]), 0, 1), str(d[1]))
func parti(i: int) -> void:
	j[i].ordi = true
	o["niv"] = 0
	if ph != "fin":
		_service()
# ---------- écran plat
func plat() -> Dictionary: return {"m": "plan", "cam": Vector3(0, 1.50, .62), "pitch": -.27, "fov": 52.0, "suit": .05, "croix": false}
func main_plat(pl: Plat, _dt: float) -> void:
	var s := sg(moi); var fr := .06 if pl.tir_d else 0.0; var c := pl.sur_plan(Plane(Vector3.BACK, ZC + s * (HL + .13))); c = Vector3(clampf(c.x, -1.3, 1.3), clampf(c.y, .7, 1.7), c.z - s * fr); var zz := Vector3(clampf(c.x * .5, -.6, .6), -1, .0).normalized(); var x := Vector3(0, 0, -s); app.main_forte().global_transform = Transform3D(Basis(x, zz.cross(x), zz), c + zz * .135); app.main_forte().vise = app.main_forte().global_transform; app.main_faible().gant.visible = false
func _raq_plat(i: int) -> void: # à l'écran, la raquette frappe seule quand elle est bien placée
	var pl: Plat = app.plat; var c: Vector3 = raq[i].global_transform * Vector3(0, 0, -.135); var z := sg(i); var cote := base_x(); var dx := pl.vcur.x * cote
	if ph == "service":
		if pl.clicp: _envoie(i, Vector3(clampf(dx * .4 + randf_range(-.2, .2), -.6, .6), H + RB, ZC - z * .8), .60 * tf, 0, Vector3.ZERO)
		return
	if rebonds < 1 or (p.z - c.z) * z < -.10 or (p.z - c.z) * z > .45 or Vector2(p.x - c.x, p.y - c.y).length() > .21: return
	var fo := 1.0 if pl.tir_d else 0.0; app.main_forte().vibre(.6, .05); _envoie(i, Vector3(clampf(p.x * .25 + dx * .55 + (p.x - c.x) * 1.6, -HW + .1, HW - .1), H + RB, ZC - z * (.75 + fo * .3)), (.60 - fo * .17) * tf, 0, Vector3(20 * fo, 0, 0))
func base_x() -> float: return 1.0 if moi == 0 else -1.0
