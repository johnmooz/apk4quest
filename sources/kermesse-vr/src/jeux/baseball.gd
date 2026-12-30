extends JeuScore
var batte: MeshInstance3D; var ba: MeshInstance3D; var p := Vector3.ZERO; var v := Vector3.ZERO; var ph := "attend"; var t_ph := 0.0; var nb := 10; var faits := 0; var av: Array = []; var tour_b := 9.0; var vit := 14.0; var z0 := -.55; var h_vis := 1.1; const D := 15.0; var dmax := 0.0; var bras: Node3D; var effet := 0.0; var trs: Array = []
func zone() -> Rect2: esp = 3.4; var w := maxf(8.0, n() * esp + 2); return Rect2(-w / 2, -D - 2, w, D + 4)
func couloir() -> float: return 70.0
func place(i: int) -> Vector3: return Vector3(x_de(i) - .62, 0, -.3)
func angle(_i: int) -> float: return -.25
func prepare() -> void:
	nb = [10, 15, 20][o.nb]; vit = [11.0, 14.5, 19.0][o.vit]; rec = "%d balles, %s" % [nb, ["lente", "normale", "rapide"][o.vit]]; var f := Forme.new(); var te := Color(.70, .44, .28)
	for i in n():
		var x := x_de(i); f.disque(Vector3(x, .012, z0), 1.5, te, "gravier", Basis.IDENTITY, 40); f.plaque(PackedVector2Array([Vector2(-.2, .2), Vector2(.2, .2), Vector2(.2, -.03), Vector2(0, -.22), Vector2(-.2, -.03)]), .02, Vector3(x, .02, z0), Color(1, 1, 1), "caoutchouc", Forme.rot(-PI / 2)); f.disque(Vector3(x, .012, -D), .9, te, "gravier", Basis.IDENTITY, 30)
		f.bloc(Vector3(x, .5, -D), Vector3(.7, .7, .8), coul(i), "laque", .06); f.cyl(Vector3(x, 1.05, -D), .16, .14, .5, Color(.35, .36, .4), "acier", Basis.IDENTITY, 20); f.cyl(Vector3(x, 1.25, -D + .2), .09, .11, .7, Color(.75, .77, .8), "chrome", Forme.rot(PI / 2), 22)
		for s: float in [-1.0, 1.0]: f.cyl(Vector3(x + s * .38, .24, -D), .24, .24, .10, Color(.13, .13, .14), "caoutchouc", Forme.rot(0, 0, PI / 2), 22); f.sphere(Vector3(x + s * .13, .72, -D + .40), .05, Color(1, .9, .4), "lum", 12)
	for k in 5: var r := 20.0 + k * 12; Kit.etiquette(self, app.f_gras, Vector3(-r * .30, 1.2 + k * .4, -r), "%d m" % r, .9 + k * .35, Kit.CR); f.boite(Vector3(0, .02, -r), Vector3(16 + k * 3, .01, .14), Color(1, 1, 1, 1))
	visuel(f); f = Forme.new(); f.sphere(Vector3.ZERO, .045, Color(.97, .95, .90), "cuir", 18)
	for s: float in [-1.0, 1.0]: f.anneau(Vector3(s * .022, 0, 0), .0405, .0022, Color(.85, .15, .15), "mat", Forme.rot(0, 0, PI / 2), 22, 4)
	ba = visuel(f); ba.visible = false
	if moi >= 0: f = Forme.new(); f.tour([Vector2(0, -.02), Vector2(.022, -.02), Vector2(.024, 0), Vector2(.015, .02), Vector2(.0145, .28), Vector2(.022, .45), Vector2(.033, .62), Vector2(.034, .80), Vector2(.026, .845), Vector2(0, .85)], Vector3(0, 0, .10), [Color(.8, .6, .38), Color(.8, .6, .38), Color(.8, .6, .38), Color(.12, .12, .13), Color(.12, .12, .13), Color(.8, .6, .38), coul(moi), coul(moi), coul(moi), coul(moi)], "vernis", 20, Forme.rot(-PI / 2)); batte = visuel(f)
	tab = Tableau.new(1.2, .85); add_child(tab); tab.position = Vector3(-3.4, 1.7, -3.2); tab.rotation.y = .7; _init_score(); _info()
func _info() -> void: info = "Balles : %d" % (nb - faits) + ("\nMeilleure frappe : %d m" % roundi(dmax) if dmax > 0 else ""); montre()
func joue(dt: float) -> void:
	t_ph += dt; tour_b += dt; var m: Main = app.main_forte(); batte.global_transform = m.global_transform; var x := x_de(moi)
	var a := m.global_transform * Vector3(0, 0, -.25); var b := m.global_transform * Vector3(0, 0, -.74); var l: Array = av if av.size() else [a, b]; av = [a, b]
	match ph:
		"attend":
			if faits >= nb:
				if t_ph > 1.0:
					fin_moi()
				return
			if t_ph > 1.3: ph = "arrive"; t_ph = 0; faits += 1; _info(); p = Vector3(x, 1.25, -D + .6); var c := Vector3(x + randf_range(-.18, .18), randf_range(.85, 1.35), z0); h_vis = c.y; v = tendu(p, c, vit * randf_range(.9, 1.08), dec.gravite()); effet = randf_range(-1, 1) * [0.0, .6, 1.4][o.vit]; Son.ici("flip", p * .4, 1.4); ba.visible = true; ba.position = p
		"arrive":
			for s in 3:
				var h := dt / 3; v.y -= dec.gravite() * h; v.x += effet * h; p += v * h
				for u: float in [.33, .66, 1.0]:
					var a1: Vector3 = l[0].lerp(a, u); var b1: Vector3 = l[1].lerp(b, u); var q := Geometry3D.get_closest_point_to_segment(p, a1, b1)
					if q.distance_to(p) < .085 and ph == "arrive": _frappe((b - l[1]) / maxf(dt, .001), q, a1, b1)
			ba.position = p
			if ph == "arrive" and p.z > z0 + 1.0: ph = "attend"; t_ph = 0; ba.visible = false; Son.joue("oh", .35); flotte(Vector3(x, 1.4, -2), "Manquée", Color(1, .6, .5), 1.0)
		"part":
			v.y -= dec.gravite() * dt; v *= 1 - .10 * dt; p += v * dt; ba.position = p; ba.scale = Vector3.ONE * (1 + p.length() * .05)
			if p.y < .05 or t_ph > 7: _tombe()
func _frappe(vb: Vector3, q: Vector3, a1: Vector3, b1: Vector3) -> void:
	var f := clampf(vb.length(), 0, 16)
	if f < 1.5:
		v *= -.15
		v.y = 1
		ph = "part"
		t_ph = 0
		return
	var d := (vb.normalized() + Vector3(0, .32 + (p.y - q.y) * 4.5, 0)); d = (d + Vector3(0, 0, -.25)).normalized(); var bon := 1 - absf(q.distance_to(a1) / maxf(a1.distance_to(b1), .01) - .72) * .8; _envole(d * (vit * .35 + f * 1.55 * gain()) * bon)
func _envole(vv: Vector3) -> void:
	v = vv
	ph = "part"
	t_ph = 0
	Son.ici("bois", p, 1.6, .8)
	Son.ici("frappe", p, .8)
	app.main_forte().vibre(1, .12)
	if vv.length() > 24:
		Son.joue("bravo", .5)
func _tombe() -> void:
	ph = "attend"; t_ph = 0; ba.visible = false; ba.scale = Vector3.ONE; var d := Vector2(p.x - x_de(moi), p.z - z0).length()
	if p.z > -3 or absf(p.x - x_de(moi)) > -p.z * 1.05: flotte(Vector3(x_de(moi), 1.6, -4), "Hors jeu", Color(1, .6, .5), 1.3); return
	dmax = maxf(dmax, d); marque(roundi(d / 2), Vector3(p.x, 1.5 + d * .03, p.z), "%d m !" % roundi(d)); _info(); eclats(Vector3(p.x, .2, p.z), Color(.8, .7, .5), 14, 4, .1)
func plat() -> Dictionary: return {"m": "plan", "abs": Vector3(x_de(maxi(moi, 0)), 1.65, 1.7), "yaw": 0.0, "pitch": -.06, "fov": 48.0, "suit": .03}
func main_plat(pl: Plat, _dt: float) -> void:
	var x := x_de(maxi(moi, 0)); var c := pl.sur_plan(Plane(Vector3.BACK, z0)); c = Vector3(clampf(c.x, x - .5, x + .5), clampf(c.y, .5, 1.8), z0); var m: Main = app.main_forte(); app.main_faible().gant.visible = false
	if pl.clicp and tour_b > .45:
		tour_b = 0
		if ph == "arrive": # moment et hauteur de frappe
			var ti := (z0 - p.z) / maxf(v.z, 1); var pr := p + v * ti - Vector3(0, .5 * dec.gravite() * ti * ti, 0); var ec := Vector2(pr.x - c.x, pr.y - c.y).length(); var tol: float = [.13, .17, .22][clampi(int(Sauve.d.force), 0, 2)]
			if absf(ti) < tol * 1.3 and ec < .30: p = Vector3(pr.x, pr.y, z0); var qu := clampf(1 - absf(ti) / (tol * 1.5) * .75 - ec * 1.1, .2, 1); var az := clampf(ti * 5.0, -.75, .75); _envole(Vector3(sin(az), clampf(.42 + (pr.y - c.y) * 1.6, .05, 1.1), -cos(az)).normalized() * (13 + 21 * qu)); flotte(Vector3(x, 1.9, -2.5), "Parfait !" if qu > .85 else "Bien !" if qu > .55 else "De justesse", Color(1, .9, .4), .9)
	var u := clampf(tour_b / .16, 0, 1); var an := lerpf(1.9, -1.7, u) if tour_b < .5 else 1.9; var pv := Vector3(x - .55, c.y + .08, z0 + .30); var dir := Vector3(sin(an + PI * .5) * 1.0, .0 if tour_b < .5 else .9, -cos(an + PI * .5)); pl.tient(m, pv, Vector3(cos(an), .75 if tour_b > .5 else -.05, sin(an))); trs = [dir]
func dessine(h: Control, k: float) -> void:
	if app.ui_ouverte or not app.plat or ph != "arrive": return
	var c: Vector2 = app.cam.unproject_position(Vector3(p.x, h_vis, z0)); var ti := maxf((z0 - p.z) / maxf(v.z, 1), 0); h.draw_arc(c, (16 + ti * 130) * k, 0, TAU, 40, Color(1, .85, .3, clampf(1 - ti, .2, 1)), 4 * k, true)
func cible_test() -> Vector3: return p
