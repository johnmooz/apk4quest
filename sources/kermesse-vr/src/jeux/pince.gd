extends JeuScore
## Machine à pince : on place la pince au-dessus d'une peluche, elle descend, serre et ramène
const W := 1.0; const HB := .80; const HT := 1.02; const ZC := -.95; var pel: Array[RigidBody3D] = []; var ph := "libre"; var t_ph := 0.0; var pi := Vector3.ZERO; var nd: Node3D; var gr: Array = []; var cab: MeshInstance3D; var pris: RigidBody3D; var nb := 8; var faits := 0; var ouv := 1.0; var ms := {}; var fin_t := 0.0; var chance := 1.0; var joy: MeshInstance3D; var pq: Array = []
func zone() -> Rect2: esp = 1.9; var w := maxf(4.0, n() * esp + .8); return Rect2(-w / 2, -3.4, w, 5.2)
func prepare() -> void:
	nb = [5, 8, 12][o.nb]; rec = "%d essais, pince %s" % [nb, ["ferme", "normale", "molle"][o.dur]]; marche = false; var f := Forme.new()
	for i in n(): _borne(f, x_de(i), coul(i))
	visuel(f); var x := x_de(maxi(moi, 0)); f = Forme.new()
	for a: Array in [[Vector3(0, HB + HT / 2, -W / 2), Vector3(W, HT, .01)], [Vector3(-W / 2, HB + HT / 2, 0), Vector3(.01, HT, W)], [Vector3(W / 2, HB + HT / 2, 0), Vector3(.01, HT, W)]]: pass
	if moi >= 0:
		fixe(Vector3(x, HB - .05, ZC), Vector3(W, .1, W), .8, .05)
		for q: Array in [[Vector3(x, HB + .4, ZC - W / 2 - .03), Vector3(W + .1, 1.0, .06)], [Vector3(x, HB + .4, ZC + W / 2 + .03), Vector3(W + .1, 1.0, .06)], [Vector3(x - W / 2 - .03, HB + .4, ZC), Vector3(.06, 1.0, W)], [Vector3(x + W / 2 + .03, HB + .4, ZC), Vector3(.06, 1.0, W)], [Vector3(x - W / 2 + .30, HB + .11, ZC + W / 2 - .14), Vector3(.02, .22, .28)], [Vector3(x - W / 2 + .15, HB + .11, ZC + W / 2 - .29), Vector3(.30, .22, .02)]]: fixe(q[0], q[1], .3, .1)
		for k in 22: _peluche(k)
		nd = Node3D.new(); add_child(nd); f = Forme.new(); f.cyl(Vector3(0, .03, 0), .055, .045, .09, Color(.80, .82, .86), "chrome", Basis.IDENTITY, 24); f.sphere(Vector3(0, .08, 0), .045, coul(moi), "laque", 16); f.cyl(Vector3(0, -.02, 0), .03, .035, .03, Color(1, .8, .3), "or", Basis.IDENTITY, 20); nd.add_child(f.noeud())
		for k in 3:
			var g := Node3D.new(); nd.add_child(g); g.position = Vector3(cos(k * TAU / 3) * .035, -.02, sin(k * TAU / 3) * .035); g.rotation.y = -k * TAU / 3; f = Forme.new(); f.baton(Vector3.ZERO, Vector3(.05, -.055, 0), .009, Color(.80, .82, .86), "chrome", 9); f.sphere(Vector3(.05, -.055, 0), .012, Color(1, .8, .3), "or", 10); f.baton(Vector3(.05, -.055, 0), Vector3(.032, -.125, 0), .009, Color(.80, .82, .86), "chrome", 9); f.baton(Vector3(.032, -.125, 0), Vector3(.004, -.145, 0), .008, Color(.80, .82, .86), "chrome", 9, .004); var b := Node3D.new(); b.add_child(f.noeud()); g.add_child(b); gr.append(b)
		f = Forme.new(); f.cyl(Vector3(0, .5, 0), .005, .005, 1, Color(.3, .3, .33), "acier", Basis.IDENTITY, 7); cab = visuel(f, Vector3.ZERO, false); f = Forme.new(); f.baton(Vector3.ZERO, Vector3(0, .13, 0), .012, Color(.8, .82, .86), "chrome", 12); f.sphere(Vector3(0, .15, 0), .034, Color(.9, .18, .15), "laque", 18); joy = visuel(f); joy.position = Vector3(x - .16, HB + .015, ZC + W / 2 + .17); pi = Vector3(-W / 2 + .15, .86, W / 2 - .15)
	tab = Tableau.new(1.1, .8); add_child(tab); tab.position = Vector3(-zone().size.x / 2 - .1, 1.7, -1.9); tab.rotation.y = .6; _init_score(); _info()
func _info() -> void: info = "Essais : %d" % (nb - faits); montre()
func _borne(f: Forme, x: float, c: Color) -> void:
	f.bloc(Vector3(x, HB / 2 - .02, ZC), Vector3(W + .12, HB - .04, W + .12), c, "laque", .05); f.boite(Vector3(x, HB + .001, ZC), Vector3(W, .004, W), Color(.98, .86, .52), "feutre"); f.bloc(Vector3(x, HB + HT + .14, ZC), Vector3(W + .16, .30, W + .16), c, "laque", .06); f.boite(Vector3(x, HB + HT - .012, ZC), Vector3(W, .01, W), Color(1, .96, .82), "lum"); f.boite(Vector3(x, HB + HT / 2, ZC - W / 2 - .02), Vector3(W, HT, .02), Color(.45, .75, .92), "laque")
	for k in 6: Kit.etoile(f, Vector3(x - .42 + k * .17, HB + .55 + (k % 3) * .13, ZC - W / 2 - .008), .045 + .02 * (k % 2), .006, Color(1, .92, .6))
	for a: float in [-1.0, 1.0]:
		for b: float in [-1.0, 1.0]: f.bloc(Vector3(x + a * (W / 2 + .03), HB + HT / 2, ZC + b * (W / 2 + .03)), Vector3(.05, HT, .05), Kit.CR, "laque", .012)
	f.quad(Vector3(x - W / 2, HB + HT, ZC + W / 2 + .03), Vector3(x + W / 2, HB + HT, ZC + W / 2 + .03), Vector3(x + W / 2, HB, ZC + W / 2 + .03), Vector3(x - W / 2, HB, ZC + W / 2 + .03), Color(.85, .95, 1, .10), "verre")
	f.boite(Vector3(x - W / 2 + .15, HB + .004, ZC + W / 2 - .15), Vector3(.28, .004, .28), Color(.06, .06, .08), "mat"); f.boite(Vector3(x - W / 2 + .30, HB + .11, ZC + W / 2 - .14), Vector3(.012, .22, .28), Color(.8, .9, 1, .25), "verre"); f.boite(Vector3(x - W / 2 + .15, HB + .11, ZC + W / 2 - .29), Vector3(.30, .22, .012), Color(.8, .9, 1, .25), "verre")
	f.bloc(Vector3(x, HB - .03, ZC + W / 2 + .17), Vector3(W * .8, .08, .24), c.lightened(.12), "laque", .03); f.cyl(Vector3(x + .16, HB + .02, ZC + W / 2 + .17), .045, .045, .03, Color(.25, .85, .45), "laque", Basis.IDENTITY, 24); f.anneau(Vector3(x + .16, HB + .015, ZC + W / 2 + .17), .05, .008, Color(.8, .82, .86), "chrome", Basis.IDENTITY, 24, 6); f.bloc(Vector3(x - W / 2 + .2, .34, ZC + W / 2 + .065), Vector3(.34, .30, .02), Color(.08, .08, .1), "laque", .02); f.anneau(Vector3(x - W / 2 + .2, .34, ZC + W / 2 + .08), .0, .0, c)
	for k in 10: f.sphere(Vector3(x - W / 2 + k * W / 9, HB + HT + .30, ZC + W / 2 + .06), .028, Color(1, .9, .55), "lum", 8)
	Kit.etiquette(self, app.f_titre, Vector3(x, HB + HT + .13, ZC + W / 2 + .09), "À LA PINCE", .17, Color(1, .88, .4))
const VAL := [2, 2, 3, 3, 5, 10]
func _peluche(k: int) -> void:
	var ty: int = [0, 1, 2, 3, 0, 1, 2, 0, 1, 3, 4, 2, 0, 1, 5, 3, 0, 4, 2, 1, 0, 1][k % 22]; var co := Cat.coul([1, 7, 5, 3, 2, 6, 4, 0][k % 8]); var cle := ty * 10 + (k % 8)
	if not ms.has(cle):
		var f := Forme.new(); var yeux := func(y: float, z: float, e: float) -> void:
			for s: float in [-1.0, 1.0]: f.sphere(Vector3(s * e, y, z), .0095, Color(.05, .05, .06), "laque", 9); f.sphere(Vector3(s * e + .003, y + .004, z + .008), .003, Color(1, 1, 1), "lum", 5)
		match ty:
			0: # ourson
				f.sphere(Vector3(0, -.035, 0), .058, co, "tissu", 16); f.sphere(Vector3(0, .040, 0), .052, co, "tissu", 16); f.sphere(Vector3(0, .028, .045), .022, co.lightened(.45), "tissu", 10); f.sphere(Vector3(0, .036, .065), .008, Color(.15, .1, .1), "laque", 8); yeux.call(.055, .045, .02)
				for s: float in [-1.0, 1.0]: f.sphere(Vector3(s * .042, .082, 0), .02, co.darkened(.12), "tissu", 10); f.sphere(Vector3(s * .058, -.02, .02), .022, co, "tissu", 9); f.sphere(Vector3(s * .035, -.08, .03), .026, co.lightened(.2), "tissu", 9)
			1: # poussin
				f.sphere(Vector3.ZERO, .070, co.lerp(Color(1, .85, .3), .5), "tissu", 18, Vector3(1, 1.05, 1)); f.cyl(Vector3(0, .012, .075), .014, .002, .03, Color(1, .5, .15), "laque", Forme.rot(PI / 2), 10); yeux.call(.030, .060, .026)
				for s: float in [-1.0, 1.0]: f.sphere(Vector3(s * .068, -.01, 0), .032, co.lerp(Color(1, .8, .25), .4), "tissu", 10, Vector3(.45, .8, 1))
				f.sphere(Vector3(0, .078, 0), .014, co, "tissu", 8)
			2: # lapin
				f.sphere(Vector3(0, -.03, 0), .055, co.lightened(.35), "tissu", 16); f.sphere(Vector3(0, .038, 0), .046, co.lightened(.35), "tissu", 16); yeux.call(.050, .040, .018); f.sphere(Vector3(0, .036, .046), .006, Color(.95, .4, .5), "laque", 7); f.sphere(Vector3(0, -.03, -.055), .018, Color(1, 1, 1), "tissu", 8)
				for s: float in [-1.0, 1.0]: f.baton(Vector3(s * .018, .075, 0), Vector3(s * .028, .135, -.01), .013, co.lightened(.35), "tissu", 9); f.sphere(Vector3(s * .03, -.075, .03), .022, co.lightened(.5), "tissu", 9)
			3: f.globe(Vector3.ZERO, .065, co.lerp(Color(1, 1, 1), .2), "b_foot", 20)
			4: Kit.etoile(f, Vector3.ZERO, .088, .05, Color(1, .82, .25), "tissu"); yeux.call(.012, .027, .018)
			5: f.bloc(Vector3.ZERO, Vector3(.11, .10, .11), Color(.86, .18, .35), "laque", .012); f.bloc(Vector3.ZERO, Vector3(.024, .104, .114), Color(1, .84, .35), "or", .003); f.bloc(Vector3.ZERO, Vector3(.114, .104, .024), Color(1, .84, .35), "or", .003); f.anneau(Vector3(-.02, .06, 0), .018, .006, Color(1, .84, .35), "or", Forme.rot(0, 0, .6), 14, 6); f.anneau(Vector3(.02, .06, 0), .018, .006, Color(1, .84, .35), "or", Forme.rot(0, 0, -.6), 14, 6)
		ms[cle] = f.maillage()
	var s: Shape3D
	if ty == 5: s = BoxShape3D.new(); s.size = Vector3(.11, .10, .11)
	else: s = SphereShape3D.new(); s.radius = .066
	var b := corps(ms[cle], [s], .12, .9, .1, .2, 1.4); b.continuous_cd = false; b.position = Vector3(x_de(moi) + R.randf_range(-.34, .42), HB + .1 + k * .035, ZC + R.randf_range(-.42, .12)); b.rotation = Vector3(R.randf_range(-.5, .5), R.randf() * 6, 0); b.set_meta("v", VAL[ty]); pel.append(b)
func _cmd() -> Vector2:
	if app.plat: return Vector2.ZERO
	var a: Vector2 = app.mains[0].stick + app.mains[1].stick; return Vector2(a.x, -a.y).limit_length(1)
func joue(dt: float) -> void:
	t_ph += dt; var x := x_de(moi); var lim := W / 2 - .12; var act := false
	for m: Main in app.mains:
		if (m.gp or m.ap) and not app.ui_ouverte:
			act = true
	match ph:
		"libre":
			var c := _cmd(); joy.rotation = Vector3(c.y * .35, 0, -c.x * .35)
			if app.plat: var q := Vector2(cible_c.x - pi.x, cible_c.y - pi.z).limit_length(1); var dep := (q * 6).limit_length(1); joy.rotation = Vector3(dep.y * .35, 0, -dep.x * .35); pi.x += dep.x * dt * .62; pi.z += dep.y * dt * .62
			else: pi.x += c.x * dt * .5; pi.z += c.y * dt * .5
			pi.x = clampf(pi.x, -lim, lim); pi.z = clampf(pi.z, -lim, lim); pi.y = move_toward(pi.y, .86, dt); ouv = move_toward(ouv, 1, dt * 3)
			if act and faits < nb and t_ph > .4: ph = "descend"; t_ph = 0; faits += 1; _info(); Son.ici("flip", nd.global_position, .8, .7)
		"descend":
			pi.y -= dt * .55; var bas := .155; var pp := Vector3(x + pi.x, HB + pi.y, ZC + pi.z)
			for b in pel:
				var d2 := Vector2(b.position.x - pp.x, b.position.z - pp.z).length()
				if d2 < .055:
					bas = maxf(bas, b.position.y - HB + .125)
			if pi.y <= bas: ph = "serre"; t_ph = 0; Son.ici("clic", pp, .8)
		"serre":
			ouv = move_toward(ouv, 0, dt * 2.4)
			if t_ph > .55:
				var pp := Vector3(x + pi.x, HB + pi.y - .10, ZC + pi.z); var best := .092; pris = null
				for b in pel:
					var d3 := Vector2(b.position.x - pp.x, b.position.z - pp.z).length()
					if d3 < best and absf(b.position.y - pp.y) < .10:
						best = d3
						pris = b
				if pris: pris.freeze = true; chance = clampf(1.15 - best * [3.0, 7.0, 10.0][o.dur] - (.12 if pris.get_meta("v") == 10 else 0.0), .15, 1); app.vibre(.6, .1)
				ph = "monte"; t_ph = 0
		"monte":
			pi.y = move_toward(pi.y, .86, dt * .5); ouv = .25 if pris else 0.0
			if pris and pi.y > .5 and randf() < (1 - chance) * dt * 1.6: _lache_p("Ça glisse…")
			if pi.y >= .86: ph = "ramene"; t_ph = 0
		"ramene":
			pi.x = move_toward(pi.x, -W / 2 + .15, dt * .6); pi.z = move_toward(pi.z, W / 2 - .15, dt * .6)
			if pris and randf() < (1 - chance) * dt * .7: _lache_p("Oh non !")
			if absf(pi.x + W / 2 - .15) < .01 and absf(pi.z - W / 2 + .15) < .01 and t_ph > .3:
				ph = "libre"; t_ph = 0
				if pris: pq.append(pris); pris.freeze = false; pris.set_meta("gagne", true); pris = null
	nd.position = Vector3(x + pi.x + sin(t * 3) * .004, HB + pi.y, ZC + pi.z); var l := maxf(HT - pi.y - .08, .01); cab.position = nd.position + Vector3(0, .08, 0); cab.scale = Vector3(1, l, 1)
	for g: Node3D in gr: g.rotation.z = ouv * .62
	if pris: pris.global_transform = Transform3D(pris.basis, nd.position + Vector3(0, -.115, 0)); PhysicsServer3D.body_set_state(pris.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, pris.global_transform)
	for b in pel.duplicate():
		if b != pris and b.position.x < x - W / 2 + .29 and b.position.z > ZC + W / 2 - .28 and b.position.y < HB + .10:
			pel.erase(b); var v: int = b.get_meta("v"); marque(v, Vector3(x - .1, HB + .5, ZC + W / 2 + .1), "Gagné ! +%d" % v if v < 10 else "Le cadeau ! +10"); Son.joue("bravo" if v >= 5 else "piece", .7); b.queue_free()
			if pel.size() < 16: _peluche(randi() % 22); pel[-1].position = Vector3(x + randf_range(-.1, .4), HB + .8, ZC - .2)
	if faits >= nb and ph == "libre" and t_ph > 1.0:
		fin_t += dt
		if fin_t > 1.2: fin_moi()
func _lache_p(tx: String) -> void: pris.freeze = false; pris.linear_velocity = Vector3.ZERO; flotte(pris.position + Vector3(0, .15, .1), tx, Color(1, .7, .5), .6); Son.joue("oh", .4); pris = null; ouv = .3
var cible_c := Vector2.ZERO
func plat() -> Dictionary: return {"m": "plan", "cam": Vector3(0, 1.72, .12), "pitch": -.30, "fov": 54.0, "suit": .04}
func main_plat(pl: Plat, dt: float) -> void:
	var x := x_de(maxi(moi, 0))
	var c := pl.sur_plan(Plane(Vector3.UP, HB + .12))
	cible_c = Vector2(clampf(c.x - x, -.38, .38), clampf(c.z - ZC, -.38, .38))
	for m: Main in app.mains:
		m.gant.visible = false
	app.main_forte().gach = 1.0 if pl.tir_d else 0.0
