extends JeuJets
var bouees: Array = []; var ronds: Array = []; var mr: Mesh; var m_eau: Material
func zone() -> Rect2: esp = 2.2; var w := maxf(16.0, n() * esp + 8); return Rect2(-w / 2, -62, w, 64)
func couloir() -> float: return 0.0
func prepare() -> void:
	nb = [5, 8, 12][o.nb]; mot = "Galets"; rec = "%d galets, %s" % [nb, ["mare calme", "petites vagues", "houle"][o.vagues]]; var w := zone().size.x; dec.eau(Vector3(0, .10, -31.5), w, 60.6, Color(.10, .42, .46) if dec.id != "lune" else Color(.35, .36, .45)); var f := Forme.new(); R.seed = graine
	for k in int(w * 2.2) + 210: # rive de galets
		var s := k < int(w * 2.2); var p := Vector3(-w / 2 + k / 2.2, 0, -1.15 + R.randf_range(-.18, .22)) if s else Vector3((1 if k % 2 else -1) * (w / 2 + R.randf_range(-.1, .3)), 0, -1.2 - (k - int(w * 2.2)) * .29); var e := R.randf_range(.10, .30); f.sphere(p, e, Color(.62, .60, .57).darkened(R.randf() * .35), "pierre", 9, Vector3(1.3, .5, 1), Forme.rot(0, R.randf() * 6), .05, k)
	for i in n(): f.boite(Vector3(x_de(i), .012, .25), Vector3(1.2, .02, .8), Color(.60, .42, .28), "planches"); f.boite(Vector3(x_de(i), .025, -.12), Vector3(1.2, .01, .05), coul(i), "laque")
	for k in 7:
		var z := -9.0 - k * 6.5; var x := R.randf_range(-w * .28, w * .28); var q := MeshInstance3D.new(); var g := Forme.new(); var c := Cat.coul([0, 2, 5, 7, 1, 4, 3][k]); g.anneau(Vector3(0, .06, 0), 1.05, .13, c, "laque", Basis.IDENTITY, 36, 10)
		for a in 6: g.anneau(Vector3(cos(a * TAU / 6) * 1.05, .06, sin(a * TAU / 6) * 1.05), .135, .02, Kit.CR, "laque", Forme.rot(0, -a * TAU / 6) , 14, 5)
		q.mesh = g.maillage(); add_child(q); q.position = Vector3(x, .09, z); bouees.append(q); Kit.etiquette(q, app.f_gras, Vector3(0, .75, 0), "+%d" % (3 + k), .5, Color(1, .9, .4)).billboard = BaseMaterial3D.BILLBOARD_ENABLED
	for k in 5: Kit.etiquette(self, app.f_gras, Vector3(-w / 2 + .2, .8, -10.0 - k * 10), "%d m" % ((k + 1) * 10), .5 + k * .1, Kit.CR, .5)
	visuel(f); f = Forme.new(); f.anneau(Vector3.ZERO, 1, .05, Color(.9, 1, 1, .8), "voile", Basis.IDENTITY, 28, 4); mr = f.maillage(); tab = Tableau.new(1.2, .85); add_child(tab); tab.position = Vector3(-3.2, 1.7, -2.2); tab.rotation.y = .7; _init_score(); arme_jets()
func objet(i: int) -> Mesh: var f := Forme.new(); f.sphere(Vector3.ZERO, .045, coul(i).lerp(Color(.6, .58, .55), .35), "pierre", 18, Vector3(1.15, .32, 1)); return f.maillage()
func mul() -> float: return 1.9
func regle_jet(q: Dictionary) -> void: q["b0"] = 0; q["bon"] = 0; q["pp"] = q.p
func _onde(p: Vector3, e := 1.0) -> void:
	var m := MeshInstance3D.new(); m.mesh = mr; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); m.position = Vector3(p.x, .125, p.z); m.scale = Vector3(.05, 1, .05); var w := create_tween(); w.tween_property(m, "scale", Vector3(e, 1, e), 1.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC); w.parallel().tween_property(m, "transparency", 1.0, 1.1); w.tween_callback(m.queue_free); eclats(p + Vector3(0, .05, 0), Color(.85, .97, 1), 8, 1.8 * e, .025, 5)
func pas(q: Dictionary, dt: float) -> bool:
	q.v.y -= dec.gravite() * dt; q.p += q.v * dt; q.b = Forme.rot(.12, q.t * 22, .1)
	if q.p.y < .11 and q.v.y < 0 and q.p.z < -1.2:
		var h := Vector2(q.v.x, q.v.z).length(); var a := atan2(-q.v.y, h); var ch: float = [0.0, .05, .11][o.vagues]
		if h > 3.2 and a < deg_to_rad(27) - randf() * ch * 3:
			q.b0 += 1; q.p.y = .11; q.v.y = maxf(-q.v.y * .74, .75) * randf_range(1 - ch, 1 + ch); q.v.x *= .87; q.v.z *= .87; _onde(q.p, .5 + h * .06); Son.ici("pong", q.p.normalized() * minf(q.p.length(), 9), 1.0, .8 + q.b0 * .07)
			if q.m: flotte(q.p + Vector3(0, .5, 0), str(q.b0), Color(.8, 1, 1), 1.0 + absf(q.p.z) * .09)
			for k in bouees.size():
				if Vector2(q.p.x - bouees[k].position.x, q.p.z - bouees[k].position.z).length() < 1.1: q.bon += 3 + k; Son.joue("piece", .8); eclats(bouees[k].position + Vector3(0, .3, 0), Color(1, .85, .3), 14, 3, .06)
			return true
		_onde(q.p, 1.4); Son.ici("poche", q.p.normalized() * minf(q.p.length(), 9), 1.0); q["coule"] = true; return false
	return q.p.y > .01 and q.p.z > -62 and q.t < 14
func fini_vol(q: Dictionary) -> void:
	if q.m:
		if q.b0 > 0:
			marque(q.b0 + q.bon + int(-q.p.z / 10), Vector3(q.p.x, 1.0, q.p.z), "%d rebonds, +%d" % [q.b0, q.b0 + q.bon + int(-q.p.z / 10)])
			if q.b0 >= 8:
				Son.joue("bravo", .6)
		else: flotte(Vector3(q.p.x, .8, q.p.z), "Plouf !", Color(.6, .9, 1), 1.4)
	q.n.queue_free()
func maj(dt: float) -> void:
	super(dt)
	for k in bouees.size(): bouees[k].position.y = .09 + sin(t * 1.3 + k) * .03 * (1 + o.vagues); bouees[k].rotation.x = sin(t * 1.1 + k) * .04 * (1 + o.vagues)
func plat() -> Dictionary: return {"m": "lance", "pitch": -.10, "fov": 50.0, "suit": .10}
func bas_jet() -> float: return .55
func vise_point(pl: Plat) -> Vector3:
	var c := pl.sur_plan(Plane(Vector3.UP, .10))
	var h := Vector3(c.x - x_de(moi), 0, minf(c.z, -1.5))
	if h.z > 0 or c.y > .2:
		h = Vector3(0, 0, -7)
	return Vector3(x_de(moi), .10, 0) + h.normalized() * clampf(h.length(), 4.0, 7.5)
func jet(p: Vector3, c: Vector3, f: float) -> Vector3: return tendu(p, c, 14.5, dec.gravite()) * (1 - absf(f - 1) * 1.1)
func cible_test() -> Vector3: return Vector3(x_de(0) - .3, .05, -6.5)
