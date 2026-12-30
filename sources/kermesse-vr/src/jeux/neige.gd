extends JeuScore
var bh: Array = []; var vol: Array = []; var tenus := {}; var ms: Mesh; var proch := 1.0; var gel := 0.0; var pench := 0.0; var serie := 0
func zone() -> Rect2: esp = 3.4; var w := maxf(9.0, n() * esp + 3); return Rect2(-w / 2, -11, w, 13)
func prepare() -> void:
	duree = [60.0, 90.0, 120.0][o.t]; rec = "%d s, %s" % [duree, ["calme", "normal", "fou"][o.vit]]; var f := Forme.new(); var w := zone().size.x
	for k in 60: var a := R.randf_range(-w / 2, w / 2); var z := R.randf_range(-10.5, -2.2); f.sphere(Vector3(a, -.02, z), R.randf_range(.15, .5), Color(.66, .73, .84), "neige", 10, Vector3(1.4, .22, 1.2))
	f.quad(Vector3(-w / 2 - 1, .035, -11.5), Vector3(w / 2 + 1, .035, -11.5), Vector3(w / 2 + 1, .035, 1.6), Vector3(-w / 2 - 1, .035, 1.6), Color(.62, .69, .80), "neige")
	for i in n(): # rempart de chacun
		for k in 7:
			f.bloc(Vector3(x_de(i) - .96 + k * .32, .20, -.75), Vector3(.31, .40, .34), Color(.80, .87, .98), "neige", .05)
			if k < 6:
				f.bloc(Vector3(x_de(i) - .80 + k * .32, .56, -.75), Vector3(.31, .32, .32), Color(.84, .90, 1), "neige", .05)
	if moi >= 0:
		for k in 7:
			var q := {"x": x_de(moi) + (k % 4 - 1.5) * 2.0 + (1.0 if k > 3 else 0.0), "z": -4.6 - (k / 4) * 3.0 - (k % 2) * .8, "h": 0.0, "e": 0, "t": 0.0, "tire": 0.0, "n": Node3D.new(), "or": false}; f.bloc(Vector3(q.x, .3, q.z + .42), Vector3(1.15, .6, .32), Color(.76, .84, .97), "neige", .10); f.bloc(Vector3(q.x - .3, .66, q.z + .42), Vector3(.5, .2, .28), Color(.82, .88, .98), "neige", .08); var g := Forme.new(); Kit.bonhomme(g, Cat.coul([0, 5, 3, 1, 6, 4, 7][k])); (q.n as Node3D).add_child(g.noeud()); add_child(q.n); q.n.position = Vector3(q.x, -1.6, q.z); bh.append(q)
	visuel(f); f = Forme.new(); f.sphere(Vector3.ZERO, .05, Color(.97, .98, 1), "neige", 12, Vector3.ONE, Basis.IDENTITY, .06); ms = f.maillage(); tab = Tableau.new(1.2, .85); add_child(tab); tab.position = Vector3(-3.6, 1.7, -2.0); tab.rotation.y = .7; _init_score(); montre()
func _boule(p: Vector3, v: Vector3, k: int) -> void: var m := MeshInstance3D.new(); m.mesh = ms; add_child(m); m.global_position = p; vol.append({"n": m, "p": p, "v": v, "k": k, "t": 0.0}) # k : 1 moi, 0 un autre joueur, 2 un bonhomme
func joue(dt: float) -> void:
	proch -= dt; gel -= dt; var av := 1 - reste / duree; var nv: float = [.75, 1.0, 1.45][o.vit]
	if proch < 0:
		proch = randf_range(.7, 1.4) / nv * (1 - av * .35); var l := bh.filter(func(q: Dictionary) -> bool: return q.e == 0)
		if l.size() > 2: var q: Dictionary = l.pick_random(); q.e = 1; q.t = randf_range(2.0, 3.2) / nv; q.tire = randf_range(.8, 1.4) / nv; q.or = randf() < .1
	for q: Dictionary in bh:
		if q.e == 1:
			q.h = move_toward(q.h, 1, dt * 4); q.t -= dt; q.tire -= dt
			if q.tire < 0 and q.h >= 1: q.tire = 9; var p := Vector3(q.x + .4, 1.2, q.z + .3); var c: Vector3 = app.pos_joueur() + Vector3(randfn(0, .22), 1.45 + randfn(0, .12), 0); _boule(p, bal(p, c, .35, dec.gravite()), 2); Son.ici("lancer", p, 1)
			if q.t < 0: q.e = 0
		elif q.h > 0:
			q.h = move_toward(q.h, 0, dt * (3 if q.e == 0 else 1.4))
			if q.h <= 0:
				q.e = 0
				q.n.rotation = Vector3.ZERO
		q.n.position = Vector3(q.x + sin(t * 3 + q.z) * .05 * q.h, -1.65 + q.h * 1.65, q.z); q.n.scale = Vector3.ONE * (1.2 if q.or else 1.0)
		if q.e == 2: q.n.rotation.x = lerpf(q.n.rotation.x, -1.0, dt * 6)
	for m: Main in app.mains:
		if tenus.has(m):
			var b: Node3D = tenus[m]; b.global_position = m.global_transform * Vector3(0, 0, -.06)
			if m.lache():
				tenus.erase(m)
				b.queue_free()
				m.tient = false
				var v := m.elan(Vector3(0, 0, -.06)) * gain() * 1.35
				if v.length() > 1.5:
					_boule(b.global_position, v, 1)
					envoie("b", [b.global_position, v])
					Son.ici("lancer", b.global_position, .7)
		elif m.prend() and not app.ui_ouverte: var b := MeshInstance3D.new(); b.mesh = ms; add_child(b); b.global_position = m.global_position; tenus[m] = b; m.tient = true; m.vibre(.3, .03); Son.ici("sol", m.global_position, .3, 1.8)
func maj(dt: float) -> void:
	super(dt)
	for b: Dictionary in vol.duplicate():
		b.t += dt; var a: Vector3 = b.p; b.v.y -= dec.gravite() * dt; b.p += b.v * dt; b.n.position = b.p; var fin: bool = b.p.y < .03 or b.t > 4
		if b.k == 1 and cours:
			for q: Dictionary in bh:
				if q.e != 1 or q.h < .4: continue
				var c := Vector3(q.x, -1.65 + q.h * 1.65 + .95, q.z)
				if Geometry3D.get_closest_point_to_segment(c, a, b.p).distance_to(c) < .46:
					q.e = 2; fin = true; serie += 1; var pt: int = (5 if q.or else 2) + mini(serie / 3, 3); marque(pt, c + Vector3(0, .5, .2), "+%d" % pt if serie % 3 else "Série de %d ! +%d" % [serie, pt]); Son.ici("oh", c, .5, 1.7); break
		elif b.k == 2 and cours:
			var te: Vector3 = app.cam.global_position if not app.plat else app.hist_pos + Vector3(0, 1.5, 0)
			if b.p.z > te.z - .25 and a.z <= te.z - .25 or b.p.distance_to(te) < .22:
				if Vector2(b.p.x - te.x, 0).length() < .24 and b.p.y > te.y - .75 and b.p.y < te.y + .22 and gel < 0: fin = true; gel = .8; serie = 0; marque(-2, te + Vector3(0, .1, -.6), "Splash ! -2"); app.vibre(.9, .15); app.voile.visible = true; app.voile.material_override.albedo_color = Color(.93, .96, 1, .85); app.create_tween().tween_property(app.voile.material_override, "albedo_color", Color(.93, .96, 1, 0), .8)
		if fin: vol.erase(b); b.n.queue_free(); eclats(b.p, Color(.96, .98, 1), 14, 2, .035); Son.ici("sol", b.p, .5, 1.6)
func recu(de: int, ty: String, x: Variant) -> void:
	if ty == "b" and x is Array and x.size() == 2 and x[0] is Vector3 and x[1] is Vector3: _boule(x[0], x[1], 0); return
	super(de, ty, x)
func plat() -> Dictionary: return {"m": "lance", "pitch": -.05, "fov": 58.0, "suit": .10, "btn": [["d", "Droite"], ["g", "Gauche"]]}
func main_plat(pl: Plat, dt: float) -> void:
	pench = lerpf(pench, pl.axe.x if not pl.tactile else (-1.0 if pl.bout.has("g") else 1.0 if pl.bout.has("d") else 0.0), 1 - exp(-dt * 9)); app.hist_pos.x = x_de(maxi(moi, 0)) + pench * .75; super(pl, dt)
func vise_point(pl: Plat) -> Vector3:
	var r := pl.rayon(); var best := .7; var c := pl.sur_monde(8)
	for q: Dictionary in bh:
		if q.e == 1 and q.h > .3:
			var p := Vector3(q.x, .95, q.z)
			var u := (p - (r[0] as Vector3)).cross(r[1]).length()
			if u < best:
				best = u
				c = p
	return c
func fac() -> float: return gain() * 1.35
func jet(p: Vector3, c: Vector3, f: float) -> Vector3: return tendu(p, c, 12.5, dec.gravite()) * (1 + (f - 1) * .8)
func cible_test() -> Vector3:
	for q: Dictionary in bh:
		if q.e == 1 and q.h > .5: return Vector3(q.x, .95, q.z)
	return Vector3(0, 1, -6)
