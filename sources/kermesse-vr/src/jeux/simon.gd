extends JeuScore
const TON := [1.0, 1.26, 1.5, 2.0, 1.68, .75]; var np := 4; var suite: Array = []; var ph := "montre"; var ix := 0; var t_ph := -.6; var pads: Array = []; var al := {}; var vies := 1; var av := {}; var cen := Vector3.ZERO; var mats: Array = []
func zone() -> Rect2: esp = 2.2; var w := maxf(4.0, n() * esp + .8); return Rect2(-w / 2, -3.4, w, 5.2)
func _p(i: int, k: int) -> Vector3: var a := PI / 2 + TAU * (k + (.5 if np == 4 else 0.0)) / np; return Vector3(x_de(i), 1.30, -.88) + Forme.rot(-.35) * Vector3(cos(a) * .30, sin(a) * .30, 0)
func prepare() -> void:
	np = [4, 5, 6][o.nb]; vies = [1, 3][o.vies]; rec = "%d touches, %s" % [np, "une vie" if vies == 1 else "trois vies"]; unite = "notes"; var f := Forme.new(); var bi := Forme.rot(-.35)
	for i in n():
		var c := Vector3(x_de(i), 1.30, -.88); f.cyl(c - bi.z * .06, .56, .56, .08, Color(.13, .13, .17), "plastique", bi * Forme.rot(PI / 2), 48); f.anneau(c - bi.z * .02, .555, .028, coul(i), "laque", bi * Forme.rot(PI / 2), 52, 9); f.baton(Vector3(c.x, 0, c.z - .08), c - bi.z * .10, .055, Color(.2, .2, .25), "acier", 14); f.cyl(Vector3(c.x, .03, c.z - .08), .36, .30, .06, coul(i), "laque", Basis.IDENTITY, 36); f.cyl(c - bi.z * .01, .10, .10, .04, Kit.CR, "laque", bi * Forme.rot(PI / 2), 26); Kit.etoile(f, c + bi.z * .015, .07, .01, Color(1, .8, .25), "or", bi)
		var l := []
		for k in np:
			var g := Forme.new(); var co := Cat.coul([0, 5, 3, 2, 7, 6][k]); g.sphere(Vector3.ZERO, .128 if np == 4 else .115 if np == 5 else .10, Color(1, 1, 1), "uni", 26, Vector3(1, 1, .34)); var m := g.noeud(); var mt := StandardMaterial3D.new(); mt.albedo_color = co.darkened(.25); mt.roughness = .15; mt.emission_enabled = true; mt.emission = co; mt.emission_energy_multiplier = .12; mt.rim_enabled = true; mt.rim = .6; m.material_override = mt; add_child(m); m.position = _p(i, k); m.basis = bi; l.append(m); g = Forme.new(); g.anneau(Vector3.ZERO, .13 if np == 4 else .117 if np == 5 else .102, .012, Color(.75, .77, .82), "chrome", Forme.rot(PI / 2), 30, 7); var an := g.noeud(false); add_child(an); an.position = _p(i, k); an.basis = bi
		pads.append(l)
	visuel(f); R.seed = graine; tab = Tableau.new(1.1, .8); add_child(tab); tab.position = Vector3(-zone().size.x / 2 - .1, 1.7, -2.0); tab.rotation.y = .6; _init_score(); montre()
func _allume(i: int, k: int, d := .32, son := true) -> void:
	al[i * 10 + k] = d
	if son:
		Son.ici("bip2", _p(i, k), .8 if i == moi else .25, TON[k], .0)
func maj(dt: float) -> void:
	super(dt)
	for i in n():
		for k in np:
			var c: float = maxf(0, al.get(i * 10 + k, 0.0) - dt)
			al[i * 10 + k] = c
			var m: MeshInstance3D = pads[i][k]
			var mt: StandardMaterial3D = m.material_override
			mt.emission_energy_multiplier = lerpf(mt.emission_energy_multiplier, 1.7 if c > 0 else .12, .45)
			m.scale = Vector3.ONE * lerpf(m.scale.x, 1.10 if c > 0 else 1.0, .4)
func joue(dt: float) -> void:
	t_ph += dt; var pasd: float = maxf(.62 - suite.size() * .02, .26) * [1.25, 1.0, .7][o.vit]
	if ph == "montre":
		if suite.is_empty() or ix < 0: suite.append(R.randi() % np); ix = 0; info = "Écoute bien…" + (("   Vies : %d" % vies) if vies > 1 else ""); montre()
		if t_ph > pasd:
			t_ph = 0
			if ix < suite.size(): _allume(moi, suite[ix], pasd * .6); ix += 1
			else: ph = "joue"; ix = 0; info = "À toi !" + (("   Vies : %d" % vies) if vies > 1 else ""); montre()
	else:
		var k := _appui()
		if k >= 0:
			t_ph = 0; _allume(moi, k, .22, k == suite[ix]); envoie("a", k); app.vibre(.5, .05)
			if k == suite[ix]:
				ix += 1
				if ix >= suite.size(): sc[moi] = suite.size(); envoie("s", sc[moi]); flotte(Vector3(x_de(moi), 1.95, -.9), ["Bien !", "Super !", "Bravo !", "Quelle mémoire !"][mini(suite.size() / 4, 3)]); Son.joue("valide", .5); ph = "montre"; ix = -1; t_ph = -.5
			else: _rate()
		elif t_ph > 6: _rate()
func _rate() -> void:
	Son.joue("erreur", .9); vies -= 1; flotte(Vector3(x_de(moi), 1.95, -.9), "Raté !", Color(1, .5, .4))
	for k in np: al[moi * 10 + k] = .4
	if vies <= 0: fin_moi()
	else: ph = "montre"; ix = 0; t_ph = -.9
func _appui() -> int:
	if app.plat:
		if not app.plat.clicp: return -1
		var r: Array = app.plat.rayon(); var best := .16; var kk := -1
		for k in np:
			var u := (_p(moi, k) - (r[0] as Vector3)).cross(r[1]).length()
			if u < best:
				best = u
				kk = k
		return kk
	for i in 2:
		var p: Vector3 = app.mains[i].global_transform * Vector3(0, 0, -.09); var kk := -1
		for k in np:
			var l: Vector3 = Forme.rot(-.35).inverse() * (p - _p(moi, k))
			if Vector2(l.x, l.y).length() < .125 and l.z < .055 and l.z > -.2:
				kk = k
		var a: int = av.get(i, -1); av[i] = kk
		if kk >= 0 and a < 0: return kk
	return -1
func recu(de: int, ty: String, d: Variant) -> void:
	if ty == "a" and d is int and de >= 0 and de < n() and d >= 0 and d < np: _allume(de, d, .2); return
	super(de, ty, d)
func plat() -> Dictionary: return {"m": "plan", "cam": Vector3(0, 1.60, .25), "pitch": -.24, "fov": 50.0, "suit": .02}
func main_plat(pl: Plat, _dt: float) -> void: var bi := Forme.rot(-.35); var c := pl.sur_plan(Plane(bi.z, Vector3(0, 1.30, -.88))); pl.tient(app.main_forte(), c + bi.z * (.10 if pl.tir_d else .20) + Vector3(.05, -.10, .06), Vector3(-.2, .3, -1)); app.main_faible().gant.visible = false
