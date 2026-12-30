extends JeuScore
const HE := .70; const RB := .78; var can: Array = []; var cr := Vector3.ZERO; var vc := Vector3.ZERO; var canne: MeshInstance3D; var fil_n: MeshInstance3D; var croc: MeshInstance3D; var pris := {}; var pris_n := 0; var ce := Vector3.ZERO; var plonge := 0.0; var LF := .55
func zone() -> Rect2: esp = 2.7; var w := maxf(4.4, n() * esp + .8); return Rect2(-w / 2, -3.6, w, 5.4)
func _c(i: int) -> Vector3: return Vector3(x_de(i), HE, -1.20)
func prepare() -> void:
	duree = [45.0, 60.0, 90.0][o.t]; rec = "%d s, courant %s" % [duree, ["calme", "normal", "fou"][o.vit]]; var f := Forme.new(); LF = .42
	for i in n():
		var c := _c(i); var co := coul(i); f.cyl(c - Vector3(0, HE / 2 + .02, 0), RB + .10, RB + .14, HE + .04, co, "laque", Basis.IDENTITY, 52, false); f.anneau(c + Vector3(0, .05, 0), RB + .10, .055, Kit.CR, "laque", Basis.IDENTITY, 56, 10); f.cyl(c + Vector3(0, .12, 0), .24, .24, .34, co.lightened(.12), "laque", Basis.IDENTITY, 32); f.anneau(c + Vector3(0, .29, 0), .24, .03, Color(1, .8, .3), "or", Basis.IDENTITY, 34, 8)
		f.baton(c + Vector3(0, .29, 0), c + Vector3(0, 1.35, 0), .035, Kit.CR, "laque", 14)
		for k in 12: var a := TAU * k / 12; var b := TAU * (k + 1) / 12; f.tri(c + Vector3(0, 1.65, 0), c + Vector3(cos(b) * .62, 1.30, sin(b) * .62), c + Vector3(cos(a) * .62, 1.30, sin(a) * .62), co if k % 2 else Kit.CR, "toile"); f.sphere(c + Vector3(cos(a) * .62, 1.28, sin(a) * .62), .028, Color(1, .88, .5), "lum", 8)
		for k in 16: var a := TAU * k / 16; Kit.etoile(f, c + Vector3(cos(a) * (RB + .125), -.28, sin(a) * (RB + .125)), .07, .015, Color(1, .82, .3), "laque", Forme.rot(0, PI / 2 - a))
		f.sphere(c + Vector3(0, 1.67, 0), .05, Color(1, .8, .3), "or", 12); dec.eau(c + Vector3(0, .02, 0), .02, .02, Color(.1, .5, .7)); f.disque(c + Vector3(0, .0, 0), RB + .06, Color(.20, .66, .85), "laque", Basis.IDENTITY, 48, .2)
	visuel(f); var mc: Array = []
	for k in 6:
		f = Forme.new()
		Kit.canard(f, [Color(1, .80, .16), Color(1, .80, .16), Color(.96, .45, .55), Color(.35, .70, .95), Color(.98, .72, .2), Color(.16, .15, .19)][k], .95)
		f.anneau(Vector3(.045, .165, 0), .026, .0045, Color(.8, .82, .86), "chrome", Basis.IDENTITY, 18, 6)
		f.baton(Vector3(.045, .125, 0), Vector3(.045, .142, 0), .005, Color(.8, .82, .86), "chrome", 6)
		if k == 4:
			Kit.etoile(f, Vector3(.045, .20, 0), .03, .01, Color(1, .9, .4))
		mc.append(f.maillage())
	if moi >= 0:
		for k in 15: var ty: int = [0, 0, 0, 1, 1, 2, 2, 2, 3, 3, 0, 4, 5, 5, 1][k]; var m := MeshInstance3D.new(); m.mesh = mc[ty]; add_child(m); can.append({"n": m, "a": k * TAU / 15, "r": .40 + (k % 3) * .14, "ty": ty, "ph": k * 1.7, "e": 0, "t": 0.0, "v": 1.0 - (k % 3) * .16})
		f = Forme.new(); f.cyl(Vector3(0, 0, .02), .014, .016, .20, coul(moi), "caoutchouc", Forme.rot(PI / 2), 14); f.baton(Vector3(0, 0, -.08), Vector3(0, .04, -.62), .0085, Color(.80, .60, .36), "vernis", 10, .004); canne = visuel(f); f = Forme.new(); f.cyl(Vector3(0, .5, 0), .0018, .0018, 1, Color(.95, .95, .9), "mat", Basis.IDENTITY, 5); fil_n = visuel(f); f = Forme.new(); f.anneau(Vector3(0, -.02, 0), .016, .004, Color(.85, .87, .92), "chrome", Forme.rot(PI / 2), 16, 6, PI * 1.45); f.sphere(Vector3(0, .012, 0), .013, Color(.9, .2, .16), "laque", 12); croc = visuel(f); cr = _c(moi) + Vector3(0, .5, .3)
	tab = Tableau.new(1.1, .8); add_child(tab); tab.position = Vector3(-zone().size.x / 2 - .1, 1.7, -2.4); tab.rotation.y = .6; _init_score(); montre()
func joue(dt: float) -> void:
	var c0 := _c(moi); var m: Main = app.main_forte(); canne.global_transform = m.global_transform; var bt := m.global_transform * Vector3(0, .04, -.62); var li := LF
	for s in 4:
		var h := dt / 4
		vc.y -= 9.8 * h
		vc *= 1 - 2.6 * h
		cr += vc * h
		var d := cr - bt
		if d.length() > li:
			var nd := d.normalized()
			cr = bt + nd * li
			vc -= nd * maxf(vc.dot(nd), 0)
	if app.plat: cr = cr.lerp(ce, 1 - exp(-dt * 16)); vc = Vector3.ZERO
	if cr.y < c0.y + .04: cr.y = c0.y + .04; vc *= .9
	croc.position = cr; var l := maxf(bt.distance_to(cr), .01); fil_n.global_transform = Transform3D(Forme.vers((cr - bt) / l) * Basis.from_scale(Vector3(1, l, 1)), bt)
	for q: Dictionary in can:
		if q.e == 0:
			q.a += dt * [.28, .5, .85][o.vit] * q.v; q.n.position = c0 + Vector3(cos(q.a) * q.r, .045 + sin(t * 2.4 + q.ph) * .012, sin(q.a) * q.r); q.n.rotation = Vector3(sin(t * 1.9 + q.ph) * .08, -q.a - PI / 2, 0); q.n.scale = q.n.scale.lerp(Vector3.ONE, dt * 6)
			if pris.is_empty():
				var an: Vector3 = q.n.transform * Vector3(.045, .165, 0)
				if an.distance_to(cr + Vector3(0, -.02, 0)) < (.040 if not app.plat else .062): pris = q; q.e = 1; q.t = 0; m.vibre(.7, .08); Son.ici("clic", cr, .8); eclats(cr, Color(.7, .95, 1), 10, 1.6, .015)
		elif q.e == 1:
			q.t += dt
			q.n.position = cr - Vector3(0, .185, 0) - q.n.basis.x * .045
			q.n.rotation = Vector3(0, q.n.rotation.y + dt * 2, sin(t * 7) * .15)
			if cr.y > c0.y + .36 or q.t > 2.5:
				_gagne(q)
		else:
			q.t += dt
			if q.t > 1.6:
				q.e = 0
				q.n.scale = Vector3.ONE * .01
func _gagne(q: Dictionary) -> void:
	pris = {}
	pris_n += 1
	q.e = 2
	q.t = 0
	q.n.position = Vector3(0, -5, 0)
	var pt: int = [1, 2, 3, 4, 10, -4][q.ty]
	if q.ty == 1:
		pt = 1 + randi() % 4
	marque(pt, cr + Vector3(0, .1, 0), "Canard d'or ! +10" if pt == 10 else "Oh non ! -4" if pt < 0 else ""); Son.joue("bravo" if pt == 10 else "erreur" if pt < 0 else "piece", .7); Son.ici("couic", cr, .9, 1.3)
func plat() -> Dictionary: return {"m": "plan", "cam": Vector3(0, 1.72, .12), "pitch": -.62, "fov": 50.0, "suit": .03}
func main_plat(pl: Plat, dt: float) -> void:
	var c0 := _c(maxi(moi, 0)); var c := pl.sur_plan(Plane(Vector3.UP, c0.y + .17)); var d := c - c0; d.y = 0; d = d.limit_length(RB); plonge = move_toward(plonge, 1.0 if pl.tir_d and pris.is_empty() else 0.0, dt * 7); ce = c0 + d + Vector3(0, lerpf(.42, .185, plonge), 0); var bt := ce + Vector3(.04, .34, .12); var dir := Vector3(-.10, .02, -1).normalized(); pl.tient(app.main_forte(), bt - dir * .62 - Vector3(0, .04, 0), dir); app.main_faible().gant.visible = false
