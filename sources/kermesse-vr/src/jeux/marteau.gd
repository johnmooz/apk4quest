extends JeuScore
const HT := 5.0; var mail: MeshInstance3D; var pal: Array = []; var haut: Array = []; var nb := 5; var faits := 0; var ph := "pret"; var t_ph := 0.0; var cible_h := 0.0; var h := 0.0; var av := Vector3.INF; var coup_t := 9.0; var lum: Array = []; var autres := {}
func zone() -> Rect2: esp = 2.4; var w := maxf(4.6, n() * esp + 1); return Rect2(-w / 2, -4, w, 6)
func prepare() -> void:
	nb = [3, 5, 8][o.nb]; rec = "%d coups, %s" % [nb, ["enfant", "costaud", "champion"][o.dif]]; var f := Forme.new()
	for i in n():
		var x := x_de(i); var c := coul(i); f.bloc(Vector3(x, .16, -1.05), Vector3(1.0, .32, .9), c, "laque", .04); f.bloc(Vector3(x, HT / 2 + .3, -1.62), Vector3(.62, HT + .6, .16), c.darkened(.3), "laque", .03); f.bloc(Vector3(x, HT / 2 + .3, -1.53), Vector3(.34, HT, .02), Kit.CR, "laque", .005); f.boite(Vector3(x, HT / 2 + .3, -1.515), Vector3(.03, HT - .1, .012), Color(.25, .25, .3), "acier")
		for k in 10: Kit.etiquette(self, app.f_gras, Vector3(x + .20 * (1 if k % 2 else -1), .55 + (k + .5) * HT / 10, -1.51), str((k + 1) * 10), .13, Color(.16, .18, .2), 0, false)
		for s: float in [-1.0, 1.0]:
			for k in 13:
				f.sphere(Vector3(x + s * .26, .5 + k * HT / 13, -1.525), .035, Color(1, .85, .45), "lum", 8)
		f.tour([Vector2(0, .26), Vector2(.03, .26), Vector2(.09, .22), Vector2(.15, .10), Vector2(.20, .0), Vector2(.17, .0), Vector2(0, .04)], Vector3(x, HT + .50, -1.50), Color(1, .78, .25), "or", 28); Kit.etoile(f, Vector3(x, HT + 1.05, -1.6), .32, .06, Color(1, .8, .25))
		for q: Array in [["MAUVIETTE", .16], ["PAS MAL", .42], ["COSTAUD", .66], ["CHAMPION", .88]]: Kit.etiquette(self, app.f_titre, Vector3(x + .62, .3 + q[1] * HT, -1.5), q[0], .15, Color(1, .86, .4))
		var g := Forme.new(); g.cyl(Vector3.ZERO, .26, .24, .10, Color(.14, .14, .16), "caoutchouc", Basis.IDENTITY, 32); g.cyl(Vector3(0, .055, 0), .19, .19, .02, Color(.9, .2, .17), "caoutchouc", Basis.IDENTITY, 30); g.cyl(Vector3(0, .067, 0), .09, .09, .01, Kit.CR, "caoutchouc", Basis.IDENTITY, 24); var p := g.noeud(); add_child(p); p.position = Vector3(x, .38, -.95); pal.append(p)
		g = Forme.new(); g.cyl(Vector3.ZERO, .075, .075, .10, Color(.9, .18, .15), "laque", Basis.IDENTITY, 20); g.anneau(Vector3.ZERO, .076, .014, Color(1, .8, .3), "or", Basis.IDENTITY, 22, 6); var u := g.noeud(); add_child(u); u.position = Vector3(x, .4, -1.46); haut.append(u)
	visuel(f)
	if moi >= 0:
		f = Forme.new()
		f.cyl(Vector3(0, 0, -.28), .017, .019, .84, Color(.78, .56, .34), "vernis", Forme.rot(PI / 2), 14)
		f.cyl(Vector3(0, 0, -.68), .085, .085, .24, coul(moi), "laque", Basis.IDENTITY, 28)
		for s: float in [-1.0, 1.0]:
			f.cyl(Vector3(0, s * .125, -.68), .094, .094, .03, Color(.95, .93, .86), "caoutchouc", Basis.IDENTITY, 28)
			f.anneau(Vector3(0, s * .08, -.68), .087, .008, Color(1, .8, .3), "or", Basis.IDENTITY, 28, 6)
	if moi >= 0: mail = visuel(f)
	tab = Tableau.new(1.2, .85); add_child(tab); tab.position = Vector3(-zone().size.x / 2 - .2, 1.7, -2.0); tab.rotation.y = .6; _init_score(); _info()
func _info() -> void: info = "Coups : %d" % (nb - faits); montre()
func _monte(i: int, p: float) -> void: autres[i] = {"c": p, "t": 0.0}
func maj(dt: float) -> void:
	super(dt)
	for i: int in autres.keys():
		var q: Dictionary = autres[i]; q.t += dt; var c: float = q.c; var tm := .35 + c * .45; var y: float = c * (1 - pow(1 - minf(q.t / tm, 1), 2)) if q.t < tm else maxf(0, c - pow(q.t - tm - .5, 2) * 1.6 if q.t > tm + .5 else c); haut[i].position.y = .4 + y * (HT + .05); pal[i].position.y = .38 - .05 * maxf(0, 1 - q.t * 6)
		if q.t - dt < tm and q.t >= tm:
			if c >= .995:
				Son.ici("gong", haut[i].position, 1.5, 1.8)
				Son.joue("bravo", .7)
				eclats(haut[i].position, Color(1, .85, .3), 40, 6, .06)
				if app.plat:
					app.plat.secousse = 1
			else: Son.ici("bip2", haut[i].position, .5, .6 + c)
			if i == moi: var pt := roundi(minf(c, 1) * 100); marque(pt, haut[i].position + Vector3(0, .3, .3), "Ding ! 100" if pt >= 100 else ["Mauviette ! %d", "Pas mal, %d", "Costaud ! %d", "Champion ! %d"][mini(int(c * 4.4), 3)] % pt)
		if q.t > tm + 1.6: autres.erase(i); haut[i].position.y = .4
func _coup(p: float) -> void:
	faits += 1
	_info()
	ph = "monte"
	t_ph = 0
	envoie("m", p)
	_monte(moi, p)
	Son.ici("bonk", pal[moi].position, 1.6, .6)
	app.vibre(1, .2)
	eclats(pal[moi].position + Vector3(0, .08, 0), Color(1, .9, .5), 14, 3, .04)
	if app.plat:
		app.plat.secousse = p
func joue(dt: float) -> void:
	t_ph += dt; var m: Main = app.main_forte(); var tr := m.global_transform; var pm := app.main_faible() as Main
	if not app.plat and pm.pt and pm.global_position.distance_to(m.global_position) < .7 and pm.global_position.distance_to(m.global_position) > .1: var z := (m.global_position - pm.global_position).normalized(); z = -(-z if (m.global_position - pm.global_position).dot(-m.global_basis.z) < 0 else z); var x := m.global_basis.y.cross(z).normalized(); tr = Transform3D(Basis(x, z.cross(x), z), m.global_position)
	mail.global_transform = tr; var te := tr * Vector3(0, 0, -.68); var a := te if av == Vector3.INF else av; av = te
	if ph == "monte":
		if t_ph > 2.8:
			ph = "pret"
			if faits >= nb:
				fin_moi()
		return
	var v := (te - a) / maxf(dt, .001); var pp: Vector3 = pal[moi].position
	if not app.plat and v.y < -1.6 and te.y < pp.y + .20 and a.y >= pp.y + .10 and Vector2(te.x - pp.x, te.z - pp.z).length() < .30: _coup(clampf(-v.y * gain() / [7.0, 10.0, 13.5][o.dif] * (1 - Vector2(te.x - pp.x, te.z - pp.z).length() * .8), .05, 1.0))
func recu(de: int, ty: String, d: Variant) -> void:
	if ty == "m" and d is float and de >= 0 and de < n(): _monte(de, clampf(d, 0, 1)); return
	super(de, ty, d)
func plat() -> Dictionary: return {"m": "plan", "cam": Vector3(0, 1.9, 3.9), "pitch": .13, "fov": 58.0, "suit": .0, "croix": false}
func main_plat(pl: Plat, dt: float) -> void:
	coup_t += dt; var m: Main = app.main_forte(); app.main_faible().gant.visible = false; var x := x_de(maxi(moi, 0))
	if ph == "pret" and cours and lance:
		var u := .5 + .5 * sin(t * [3.4, 4.8, 6.6][o.dif] - PI / 2); h = u * u * (3 - 2 * u)
		if pl.clicp: coup_t = 0; cible_h = h
		if coup_t < .5 and coup_t >= .12 and cible_h >= 0: _coup(clampf(cible_h * 1.04 if cible_h > .96 else cible_h, .04, 1)); cible_h = -1
	var an := 1.25 if coup_t > .7 else lerpf(1.25, -.02, clampf(coup_t / .12, 0, 1)); pl.tient(m, Vector3(x, .62, -.27), Vector3(0, sin(an), -cos(an)))
func dessine(hd: Control, k: float) -> void:
	if app.ui_ouverte or not app.plat or ph != "pret" or not cours or not lance: return
	var r := Rect2(hd.size.x * .5 - 330 * k, hd.size.y * .30, 46 * k, 330 * k); hd.pave(r.grow(6 * k), Color(.055, .231, .227, .9), 20); hd.pave(Rect2(r.position, Vector2(r.size.x, r.size.y * .10)), Color(.35, .86, .42), 12); var y := r.end.y - r.size.y * h; hd.pave(Rect2(r.position.x, y, r.size.x, maxf(r.end.y - y, 14 * k)), Color(.35, .75, 1).lerp(Color(1, .33, .2), h), 12); hd.draw_circle(Vector2(r.get_center().x, y), 15 * k, Color(1, .957, .871))
