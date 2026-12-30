extends JeuScore
const D := 15.0; var bl: Array[RigidBody3D] = []; var boulets: Array[RigidBody3D] = []; var nb := 5; var tirs := 0; var bras: Node3D; var socle: Node3D; var mt: Main; var a0 := 0.0; var tire := 0.0; var cote := 0.0; var fin_t := 0.0; var repos_t := 0.0; var ma := {}; var boulet: MeshInstance3D; var niv := 0
func zone() -> Rect2: esp = 9.0; var w := maxf(11.0, n() * esp + 2); return Rect2(-w / 2, -D - 5, w, D + 8)
func place(i: int) -> Vector3: return Vector3(x_de(i) - .75, 0, .75)
func prepare() -> void:
	nb = [4, 6, 9][o.nb]; rec = "%s, %d boulets" % [["Tour", "Château", "Forteresse"][o.fort], nb]; niv = o.fort; info = "Boulets : %d" % nb; var f := Forme.new()
	for i in n(): var x := x_de(i); f.bloc(Vector3(x, .03, -D - .6), Vector3(7.4, .06, 6.0), Color(.60, .54, .46), "pave", .02); f.anneau(Vector3(x, .02, -D - .6), 4.6, .06, coul(i), "laque", Basis.IDENTITY, 50, 5); _cata(i)
	visuel(f)
	for i in n():
		if i == moi or not app.reseau:
			_chateau(i)
	if moi >= 0:
		var g := Forme.new(); g.sphere(Vector3.ZERO, .17, Color(.45, .45, .47), "pierre", 18, Vector3.ONE, Basis.IDENTITY, .04); var mb := g.maillage()
		for k in 9: var s := SphereShape3D.new(); s.radius = .17; var b := corps(mb, [s], 22, .7, .15, .0, .4); bruit(b, "sol", "bois", 1.4); b.freeze = true; b.position = Vector3(0, -8 - k, 0); boulets.append(b)
		boulet = MeshInstance3D.new(); boulet.mesh = mb; bras.add_child(boulet); boulet.position = Vector3(0, 1.62, .10)
	fixe(Vector3(0, .03, -D - .6), Vector3(zone().size.x, .06, 6.0), .8, .05, Basis.IDENTITY); tab = Tableau.new(1.2, .85); add_child(tab); tab.position = Vector3(-3.4, 1.7, -2.8); tab.rotation.y = .7; _init_score(); montre()
func _cata(i: int) -> void:
	var s := Node3D.new(); add_child(s); s.position = Vector3(x_de(i), 0, 0); var f := Forme.new(); var bo := Color(.55, .36, .21); var c := coul(i)
	for q: float in [-1.0, 1.0]:
		f.bloc(Vector3(q * .42, .30, -.2), Vector3(.14, .18, 1.9), bo, "bois", .02); f.baton(Vector3(q * .42, .3, -.85), Vector3(q * .42, 1.25, -.12), .055, bo, "bois", 8); f.baton(Vector3(q * .42, .3, .45), Vector3(q * .42, 1.25, -.12), .055, bo, "bois", 8); f.sphere(Vector3(q * .42, 1.25, -.12), .085, Color(.35, .35, .38), "acier", 12)
		for z: float in [-.85, .5]: f.cyl(Vector3(q * .56, .24, z), .24, .24, .09, bo.darkened(.2), "planche2", Forme.rot(0, 0, PI / 2), 22); f.anneau(Vector3(q * .56, .24, z), .24, .03, Color(.3, .3, .32), "acier", Forme.rot(0, 0, PI / 2), 24, 6); f.cyl(Vector3(q * .62, .24, z), .05, .05, .06, c, "laque", Forme.rot(0, 0, PI / 2), 12)
	f.baton(Vector3(-.42, 1.25, -.12), Vector3(.42, 1.25, -.12), .06, Color(.75, .3, .22), "tissu", 10); f.bloc(Vector3(0, .3, -1.05), Vector3(1.0, .16, .14), bo, "bois", .02); f.bloc(Vector3(0, .3, .65), Vector3(1.0, .16, .14), bo, "bois", .02); f.baton(Vector3(-.42, .36, -.12), Vector3(.42, .36, -.12), .07, Color(.8, .7, .5), "tissu", 12)
	f.baton(Vector3(.42, 1.25, -.12), Vector3(.42, 2.0, -.12), .02, bo, "bois", 6); f.plaque(PackedVector2Array([Vector2(0, 0), Vector2(.45, .13), Vector2(0, .26)]), .012, Vector3(.42, 1.72, -.12), c, "tissu", Basis.IDENTITY); s.add_child(f.noeud()); var b := Node3D.new(); s.add_child(b); b.position = Vector3(0, .36, -.12); f = Forme.new(); f.bloc(Vector3(0, .75, 0), Vector3(.10, 1.5, .10), bo.lightened(.1), "bois", .02); f.tour([Vector2(0, -.06), Vector2(.12, -.05), Vector2(.20, .02), Vector2(.22, .09), Vector2(.19, .09), Vector2(.16, .03), Vector2(0, -.01)], Vector3(0, 1.62, 0.06), bo.darkened(.1), "bois", 20, Forme.rot(PI / 2 - .2)); f.anneau(Vector3(0, 1.35, 0), .08, .02, c, "tissu", Basis.IDENTITY, 14, 6); b.add_child(f.noeud())
	if i == moi or (moi < 0 and i == 0): bras = b; socle = s
	j[i]["bras"] = b
func _bloc(p: Vector3, t: Vector3, c: Color, mat: String, masse: float, v: int, ty := 0) -> void:
	var cle := str(t, c, mat, ty)
	if not ma.has(cle):
		var f := Forme.new()
		if ty == 0: f.bloc(Vector3.ZERO, t, c, mat, .025)
		elif ty == 1: f.cyl(Vector3.ZERO, t.x / 2, t.x / 2, t.y, c, mat, Basis.IDENTITY, 18)
		elif ty == 2: f.cyl(Vector3.ZERO, t.x * .62, .02, t.y, c, mat, Basis.IDENTITY, 18); f.sphere(Vector3(0, t.y / 2, 0), .06, Color(1, .8, .3), "or", 10)
		else: # garde
			f.cyl(Vector3(0, -.08, 0), .17, .13, .40, c, "tissu", Basis.IDENTITY, 18); f.sphere(Vector3(0, .20, 0), .13, Color(.95, .76, .62), "peau", 18); f.tour([Vector2(.142, .20), Vector2(.145, .26), Vector2(.10, .34), Vector2(0, .37)], Vector3.ZERO, Color(.72, .74, .78), "acier", 18); f.sphere(Vector3(0, .20, .13), .025, Color(.95, .66, .52), "peau", 8)
			for s: float in [-1.0, 1.0]: f.sphere(Vector3(s * .05, .235, .115), .018, Color(.05, .05, .06), "laque", 8); f.sphere(Vector3(s * .18, .02, .05), .055, Color(.95, .76, .62), "peau", 10)
		ma[cle] = f.maillage()
	var s: Shape3D
	if ty == 0: s = BoxShape3D.new(); s.size = t
	elif ty == 3: s = CapsuleShape3D.new(); s.radius = .15; s.height = .62
	else: s = CylinderShape3D.new(); s.radius = t.x / 2; s.height = t.y
	var b := corps(ma[cle], [s], masse, .75, .05, .05, .3); b.position = p; b.set_meta("v", v); b.set_meta("p0", p); b.set_meta("fait", false); b.sleeping = true; bruit(b, "sol", "bois", .8); bl.append(b)
func _chateau(i: int) -> void:
	if i != moi: return
	var x := x_de(i); var z := -D; var pi := Color(.80, .73, .62); var y0 := .06; var cc := coul(i); var tour_f := func(px: float, pz: float, h: int, e := .95) -> void:
		for k in h: _bloc(Vector3(px, y0 + .3 + k * .6, pz), Vector3(e, .6, e), pi.darkened(.08 * (k % 2)), "moellon", 9, 1)
		_bloc(Vector3(px, y0 + h * .6 + .4, pz), Vector3(e, .8, e), cc, "tuile", 4, 2, 2)
	var mur := func(x0: float, x1: float, pz: float, h: int) -> void:
		var nn := roundi((x1 - x0) / .72); var l := (x1 - x0) / nn
		for r in h:
			for k in nn: _bloc(Vector3(x0 + (k + .5) * l, y0 + .22 + r * .44, pz), Vector3(l - .01, .44, .5), pi.lightened(.05 * ((k + r) % 2)), "moellon", 6, 1)
	match niv:
		0: tour_f.call(x, z, 4, 1.3); _garde(x - 1.3, y0, z + .4); _garde(x + 1.3, y0, z + .4); mur.call(x - 2.2, x - .8, z - .5, 1); mur.call(x + .8, x + 2.2, z - .5, 1); _garde(x - 1.5, y0 + .44, z - .5); _garde(x + 1.5, y0 + .44, z - .5)
		1: tour_f.call(x - 1.9, z, 3); tour_f.call(x + 1.9, z, 3); mur.call(x - 1.42, x + 1.42, z, 2); _garde(x - .7, y0 + .88, z); _garde(x + .7, y0 + .88, z); _garde(x, y0 + .88, z); _garde(x, y0, z - 1.4)
		2: tour_f.call(x - 2.4, z, 3); tour_f.call(x + 2.4, z, 3); mur.call(x - 1.9, x + 1.9, z, 2); tour_f.call(x, z - 2.0, 5, 1.2); _garde(x - 1.0, y0 + .88, z); _garde(x + 1.0, y0 + .88, z); _garde(x, y0 + .88, z); _garde(x - 1.4, y0, z - 1.9); _garde(x + 1.4, y0, z - 1.9)
func _garde(x: float, y: float, z: float) -> void: _bloc(Vector3(x, y + .31, z), Vector3(.3, .62, .3), Color(.85, .2, .2), "tissu", 3, 5, 3)
func _tir(p: float, c: float) -> void:
	tirs += 1; info = "Boulets : %d" % (nb - tirs); montre(); boulet.visible = false; repos_t = 0; Son.ici("corde", socle.position, 1.3, .6); var b := boulets[(tirs - 1) % 9]; var dep := socle.position + Vector3(0, 2.0, -.25); b.freeze = false; b.global_position = dep; b.reset_physics_interpolation(); var v := _vit(p, c); b.linear_velocity = v; b.angular_velocity = Vector3(-4, 0, 0); PhysicsServer3D.body_set_state(b.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, Transform3D(Basis.IDENTITY, dep)); PhysicsServer3D.body_set_state(b.get_rid(), PhysicsServer3D.BODY_STATE_LINEAR_VELOCITY, v); envoie("t"); app.vibre(1, .15)
	if app.plat: app.plat.secousse = 1.0
	_bascule(bras)
	for q in bl: q.sleeping = false
func _bascule(b: Node3D) -> void: var w := create_tween(); w.tween_property(b, "rotation:x", -.35, .09); w.tween_property(b, "rotation:x", .0, .5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
func _vit(p: float, c: float) -> Vector3: var s := 6.5 + p * 11.0; return Vector3(sin(c) * cos(.62), sin(.62), -cos(c) * cos(.62)) * s * sqrt(dec.gravite() / 9.81)
func joue(dt: float) -> void:
	repos_t += dt; var peut_t := tirs < nb and repos_t > 1.6; boulet.visible = peut_t
	var tete_b: Vector3 = bras.global_transform * Vector3(0, 1.45, 0)
	if mt == null:
		for m: Main in app.mains:
			if peut_t and m.prend() and not app.ui_ouverte and (app.plat or m.global_position.distance_to(tete_b) < .45): mt = m; m.tient = true; m.vibre(.5, .05); Son.ici("tension", tete_b, 1); break
	else:
		var l: Vector3 = mt.global_position - socle.global_position; tire = clampf((l.z - .05) / .85, 0, 1) if not app.plat else pp; cote = clampf(-l.x * .32, -.35, .35) if not app.plat else pc; bras.rotation.x = tire * 1.15; socle.rotation.y = -cote
		if mt.lache():
			mt.tient = false; mt = null
			if tire > .08: _tir(tire, cote)
			else: bras.rotation.x = 0
	var som := 0
	for b in bl:
		if not b.get_meta("fait"):
			var p0: Vector3 = b.get_meta("p0"); var bas: bool = b.position.distance_to(p0) > .75 or b.basis.y.y < .55
			if bas and tirs > 0:
				b.set_meta("fait", true)
				marque(b.get_meta("v"), b.position + Vector3(0, .5, .4))
				if int(b.get_meta("v")) == 5:
					Son.ici("oh", b.position * .5, .7, 1.5)
		if not b.get_meta("fait"): som += 1
	if som == 0 and fin_t == 0.0: marque((nb - tirs) * 10 + 20, Vector3(x_de(moi), 3.2, -D), "Tout est rasé ! +%d" % ((nb - tirs) * 10 + 20)); Son.joue("bravo", .8); tirs = nb
	if tirs >= nb:
		fin_t += dt
		if fin_t > 5: fin_moi()
func recu(de: int, ty: String, x: Variant) -> void:
	if ty == "t" and de >= 0 and de < n() and j[de].has("bras"): _bascule(j[de].bras); return
	super(de, ty, x)
var pp := 0.0; var pc := 0.0
func plat() -> Dictionary: return {"m": "lance", "cam": Vector3(.95, 2.5, 2.3), "pitch": -.10, "fov": 48.0, "suit": .05}
func peut() -> bool: return cours and lance and tirs < nb and repos_t > 1.6
func main_plat(pl: Plat, dt: float) -> void:
	var m: Main = app.main_forte()
	if not peut():
		pl.repos(m)
		return
	var c := pl.sur_monde(20.0, boulets)
	if c.z > -5:
		c.z = -5.0
	pl.cible = c; var o0 := socle.position + Vector3(0, 2.0, -.25); pc = clampf(atan2(c.x - o0.x, -(c.z - o0.z)), -.35, .35); var dh := Vector2(c.x - o0.x, c.z - o0.z).length(); var g := dec.gravite(); var ca := cos(.62); var s2 := g * dh * dh / (2 * ca * ca * maxf(dh * tan(.62) - (c.y - o0.y), .5)); var ideal := clampf((sqrt(s2) / sqrt(g / 9.81) - 6.5) / 11.0, .1, 1.0); var ok := pl.jauge(dt)
	if pl.tir_d or ok: pp = clampf(ideal * pl.force(pl.charge), .09, 1.05); pl.trace(o0, _vit(ideal, pc), g, 0.0, 2.6)
	pl.tient(m, bras.global_transform * Vector3(.06, 1.35, .06), Vector3(0, 0, -1)); m.gach = 1.0 if pl.tir_d else 0.0
func cible_test() -> Vector3: return Vector3(x_de(0) + [0, -1.5, 1.5][tirs % 3], .9, -D + .2)
