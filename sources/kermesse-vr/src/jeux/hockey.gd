extends Jeu
## Table commune : le joueur 0 est du côté +Z. Chaque casque calcule le palet quand il est dans sa moitié.
const H := .80; const W := .56; const LG := 1.06; const ZC := -1.22; const RP := .037; const BUT := .20
var sc := [0, 0]; var pp: Array = []; var raq: Array = []; var rn: Array = []; var rv: Array = []; var rr := [.05, .05]; var but := 7; var vmax := 4.0; var t_env := 0.0; var pause := 0.0; var bot_t := 0.0
func zone() -> Rect2: return Rect2(-2, -3.6, 4, 5)
func place(i: int) -> Vector3: return Vector3(0, 0, .15) if i == 0 else Vector3(0, 0, ZC * 2 - .15)
func angle(i: int) -> float: return 0.0 if i == 0 else PI
func prepare() -> void:
	but = [5, 7, 11][o.pts]; vmax = [2.6, 3.8, 5.6][o.vit]; marche = false; var f := Forme.new(); var bois := Color(.14, .16, .22)
	f.pousse(Forme.pl(Vector3(0, 0, ZC))); f.boite(Vector3(0, H - .01, 0), Vector3(W * 2, .02, LG * 2), Color(.93, .96, .99), "laque")
	for s: float in [-1.0, 1.0]:
		f.bloc(Vector3(s * (W + .035), H - .02, 0), Vector3(.07, .12, LG * 2 + .14), bois, "vernis", .012); f.boite(Vector3(s * (W + .001), H + .012, 0), Vector3(.004, .022, LG * 2), Color(.85, .87, .9), "chrome")
		for q: float in [-1.0, 1.0]: f.bloc(Vector3(q * (W + BUT) / 2, H - .02, s * (LG + .035)), Vector3(W - BUT, .12, .07), bois, "vernis", .012)
		f.bloc(Vector3(0, H - .06, s * (LG + .035)), Vector3(BUT * 2, .06, .07), bois.darkened(.4), "vernis", .005); f.bloc(Vector3(0, H - .13, s * (LG + .11)), Vector3(BUT * 2 + .06, .14, .1), coul(0 if s > 0 else 1).darkened(.2), "plastique", .015)
		f.boite(Vector3(0, H + .0006, s * LG * .5), Vector3(W * 2, .001, .012), Color(.85, .2, .18), "mat"); f.anneau(Vector3(0, H, s * LG), BUT, .004, coul(0 if s > 0 else 1), "mat", Basis.IDENTITY, 30, 4)
		for q: float in [-1.0, 1.0]: f.bloc(Vector3(q * .42, (H - .16) / 2, s * .8), Vector3(.12, H - .16, .12), bois, "vernis", .015)
	f.bloc(Vector3(0, H - .13, 0), Vector3(W * 2 + .06, .16, LG * 2 + .06), bois.lightened(.08), "vernis", .02); f.boite(Vector3(0, H + .0006, 0), Vector3(W * 2, .001, .02), Color(.15, .35, .75), "mat"); f.anneau(Vector3(0, H, 0), .17, .004, Color(.15, .35, .75), "mat", Basis.IDENTITY, 34, 4)
	for x in 17:
		for z in 33:
			f.boite(Vector3((x - 8) * .066, H + .0004, (z - 16) * .065), Vector3(.0045, .0006, .0045), Color(.45, .5, .56), "mat", Basis.IDENTITY, 1, 16)
	f.retire(); visuel(f)
	for i in 2:
		rr[i] = [.042, .050, .060][perso(i, "taille")]; f = Forme.new(); var c := coul(i); var r: float = rr[i]; f.tour([Vector2(0, 0), Vector2(r - .004, 0), Vector2(r, .004), Vector2(r, .018), Vector2(r - .005, .026), Vector2(r * .72, .024), Vector2(r * .40, .03), Vector2(.015, .046), Vector2(.0155, .066), Vector2(.021, .076), Vector2(.019, .088), Vector2(0, .093)], Vector3.ZERO, c, "plastique", 26); f.anneau(Vector3(0, .025, 0), r * .86, .003, c.lightened(.45), "plastique", Basis.IDENTITY, 28, 5); rn.append(visuel(f)); var p := Vector2(0, .75 if i == 0 else -.75); raq.append(p); rv.append(Vector2.ZERO)
	for k in [1, 2][o.nb]:
		f = Forme.new(); f.cyl(Vector3(0, .007, 0), RP, RP, .012, [Color(.90, .18, .15), Color(.98, .75, .15)][k], "plastique", Basis.IDENTITY, 28); f.anneau(Vector3(0, .0135, 0), RP * .7, .0016, Color(1, 1, 1), "plastique", Basis.IDENTITY, 26, 4); pp.append({"p": Vector2(0, .25 if k == 0 else -.25), "v": Vector2.ZERO, "n": visuel(f), "c": -1})
	tab = Tableau.new(1.2, .8)
	add_child(tab)
	tab.position = Vector3(-1.9, 1.6, ZC - .9)
	tab.rotation.y = .75 if moi != 1 else PI - .75
	affiche()
	if moi == 1:
		tab.position.z = 2 * ZC - tab.position.z
func affiche() -> void: tab.met("%d - %d" % sc, range(n()).map(func(i: int) -> Array: return [j[i].nom, sc[i]]), "Premier à %d" % but)
func demarre() -> void: _engage(0)
func _engage(i: int) -> void:
	for k in pp.size():
		pp[k].p = Vector2(0, (.28 if (i + k) % 2 == 0 else -.28))
		pp[k].v = Vector2.ZERO
		pp[k].c = -1
func proprio(q: Dictionary) -> int: return 0 if q.p.y >= 0 else 1
func maj(dt: float) -> void:
	for i in 2:
		var av: Vector2 = raq[i]; var np := av; var s := 1.0 if i == 0 else -1.0
		if i == moi and not app.ui_ouverte:
			var h: Vector3 = app.main_forte().global_position
			var pm := app.main_faible() as Main
			if absf(pm.global_position.y - H) < .12 and absf(h.y - H) > .2:
				h = pm.global_position
			np = Vector2(h.x, h.z - ZC)
		elif j[i].ordi and hote() and lance: np = _bot(i, av, dt)
		elif i != moi and j[i].has("av") and not j[i].ordi:
			var h: Vector3 = j[i].av.md.position
			if absf(j[i].av.mg.position.y - H) < absf(h.y - H):
				h = j[i].av.mg.position
			np = av.lerp(Vector2(h.x, h.z - ZC), .6)
		var r: float = rr[i]
		np = Vector2(clampf(np.x, -W + r, W - r), clampf(np.y * s, r * .3, LG - r) * s)
		if (np - av).length() > .35 * (dt / .011):
			np = av + (np - av).limit_length(.35 * dt / .011)
		rv[i] = (rv[i] as Vector2).lerp((np - av) / maxf(dt, .001), .5); raq[i] = np; rn[i].position = Vector3(np.x, H, np.y + ZC)
		if i == moi: var m: Main = app.main_forte(); m.gant.global_transform = Transform3D(m.vise.basis, Vector3(np.x, H + .10, np.y + ZC))
		elif j[i].ordi: app.pose_bot(i, place(i), angle(i), Vector3(-.24, 1, -.2), Basis(Vector3.UP, -angle(i)) * (Vector3(np.x, H + .09, np.y + ZC) - place(i)))
	if not lance or fini: return
	pause -= dt
	for k in pp.size(): _sim(k, dt)
	t_env += dt
	if t_env > .045:
		t_env = 0
		for k in pp.size():
			if a_moi(proprio(pp[k])) and app.reseau:
				envoie("pk", [k, pp[k].p, pp[k].v])
func _sim(k: int, dt: float) -> void:
	var q: Dictionary = pp[k]; var st := 6; var h := dt / st; var ma := a_moi(proprio(q))
	if q.has("cor"): q.p += q.cor * .25; q.cor *= .75
	for s in st:
		q.p += q.v * h; q.v *= 1 - .22 * h
		if absf(q.p.x) > W - RP: q.p.x = clampf(q.p.x, -W + RP, W - RP); q.v.x = -q.v.x * .92; _choc(q, absf(q.v.x))
		if absf(q.p.y) > LG - RP:
			if absf(q.p.x) < BUT - RP * .5:
				if absf(q.p.y) > LG + RP and ma and pause <= 0: var g := 1 if q.p.y > 0 else 0; envoie("but", g); _but(g); return
			else: q.p.y = clampf(q.p.y, -LG + RP, LG - RP); q.v.y = -q.v.y * .92; _choc(q, absf(q.v.y))
		for i in 2:
			if not a_moi(i) and app.reseau: continue
			var d: Vector2 = q.p - raq[i]; var rm: float = rr[i] + RP
			if d.length() < rm and d.length() > 1e-5:
				var nn := d.normalized()
				q.p = raq[i] + nn * rm
				q.p.x = clampf(q.p.x, -W + RP, W - RP)
				if absf(q.p.x) > BUT:
					q.p.y = clampf(q.p.y, -LG + RP, LG - RP)
				var rel: Vector2 = q.v - rv[i]; var vn := rel.dot(nn)
				if vn < 0:
					q.v -= nn * vn * 1.75
					q.v = (q.v as Vector2).limit_length(vmax)
					_choc(q, -vn * 1.5)
					if i == moi:
						app.main_forte().vibre(clampf(-vn * .3, .1, 1), .04)
				if app.reseau: envoie("pk", [k, q.p, q.v])
	if q.v.length() < .03 and ma and absf(q.p.y) < .1: q.v.y += (.1 if q.p.y >= 0 else -.1)
	q.n.position = Vector3(q.p.x, H + .001, q.p.y + ZC)
func _choc(q: Dictionary, v: float) -> void:
	if v > .15:
		Son.ici("hockey", Vector3(q.p.x, H, q.p.y + ZC), clampf(v * .4, .1, 1.2))
func _but(g: int) -> void:
	if fini or pause > 0: return
	sc[g] += 1; pause = .6; affiche(); Son.joue("piece" if g == moi else "oh", .8); Son.ici("poche", Vector3(0, H, ZC), 1); dit("%d - %d" % sc, "But de %s" % j[g].nom, 1.4); _engage(1 - g)
	if sc[g] >= but: termine(sc, false, "buts")
func _bot(i: int, av: Vector2, dt: float) -> Vector2:
	var s := 1.0 if i == 0 else -1.0; var nv := mini(o.niv, 2); var c := Vector2(0, .78 * s); var best := {}
	for q: Dictionary in pp:
		if q.p.y * s > -.05 and (best.is_empty() or q.p.y * s > best.p.y * s):
			best = q
	if not best.is_empty():
		var q: Vector2 = best.p; var v: Vector2 = best.v
		if q.y * s > av.y * s - .02: c = Vector2(q.x * .4, LG * s - .1 * s)
		elif v.y * s > .5: c = Vector2(clampf(q.x + v.x * .12, -.4, .4), .75 * s)
		else: c = q + Vector2(sin(t * 3) * .015, -.02 * s)
	else:
		for q: Dictionary in pp: c.x = clampf(q.p.x * .5, -.2, .2)
	c += Vector2(sin(t * 2.3), cos(t * 1.7)) * [.05, .025, .01][nv]; return av.move_toward(c, dt * [.85, 1.35, 2.3][nv])
func recu(_de: int, ty: String, d: Variant) -> void:
	if ty == "pk" and d is Array and d.size() == 3 and d[0] is int and d[0] < pp.size() and d[1] is Vector2:
		var q: Dictionary = pp[d[0]]
		var pr: Vector2 = d[1] + d[2] * .05
		q["cor"] = pr - q.p if (pr - q.p).length() < .3 else Vector2.ZERO
		q.v = d[2]
		if (pr - q.p).length() >= .3:
			q.p = pr
	if ty == "but" and d is int: _but(clampi(d, 0, 1))
func parti(i: int) -> void: j[i].ordi = true; o["niv"] = 0
# ---------- écran plat
func plat() -> Dictionary: return {"m": "plan", "cam": Vector3(0, 1.78, .30), "pitch": -.66, "fov": 50.0, "suit": .0, "repere": false}
func main_plat(pl: Plat, _dt: float) -> void: pl.tient(app.main_forte(), pl.sur_plan(Plane(Vector3.UP, H + .02)), app.cam.global_basis.z * Vector3(-1, 0, -1)); pl.tient(app.main_faible(), app.cam.global_transform * Vector3(-.6, -1.2, -.3), Vector3.FORWARD)
