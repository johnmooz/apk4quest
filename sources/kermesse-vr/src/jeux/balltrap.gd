extends JeuScore
var fus: MeshInstance3D; var pl: Array = []; var nb := 20; var sortis := 0; var proch := 1.5; var coups := 2; var mp: Mesh; var recul := 0.0; var fin_t := 0.0; var casses := 0
func zone() -> Rect2: esp = 2.0; var w := maxf(6.0, n() * esp + 1.5); return Rect2(-w / 2, -14, w, 17)
func prepare() -> void:
	nb = [10, 20, 30][o.nb]; rec = "%d plateaux, %s" % [nb, ["lent", "normal", "rapide"][o.vit]]; marche = false; var f := Forme.new()
	for i in n(): f.bloc(Vector3(x_de(i), .015, 0), Vector3(1.1, .03, 1.1), Color(.8, .78, .72), "pierre", .01); f.boite(Vector3(x_de(i), .035, -.5), Vector3(1.0, .01, .06), coul(i))
	var w := zone().size.x / 2
	for s: float in [-1.0, 1.0]:
		f.bloc(Vector3(s * (w - .6), 1.1, -11), Vector3(1.5, 2.2, 1.5), Color(.25, .42, .32), "bois", .03)
		f.bloc(Vector3(s * (w - .6), 2.26, -11), Vector3(1.8, .12, 1.8), Color(.5, .3, .22), "bois", .02)
		f.boite(Vector3(s * (w - 1.36), 1.5, -11), Vector3(.02, .4, .7), Color(.05, .05, .05))
	visuel(f); f = Forme.new(); f.tour([Vector2(0, -.012), Vector2(.075, -.012), Vector2(.085, 0), Vector2(.07, .012), Vector2(.05, .024), Vector2(0, .026)], Vector3.ZERO, Color(1, .42, .10), "mat", 20); f.anneau(Vector3(0, .004, 0), .08, .006, Color(.12, .12, .12), "mat", Basis.IDENTITY, 20, 5); mp = f.maillage()
	fus = MeshInstance3D.new(); fus.mesh = Armes.superpose(coul(maxi(moi, 0))); add_child(fus); fus.visible = moi >= 0; tab = Tableau.new(); add_child(tab); tab.position = Vector3(-w - .2, 1.8, -4); tab.rotation.y = .5; _init_score(); info = "Plateaux : %d" % nb; montre()
func _sort(gauche: bool) -> void:
	var s := -1.0 if gauche else 1.0; var w := zone().size.x / 2; var v: float = [9.0, 12.0, 15.5][o.vit]; var p := MeshInstance3D.new(); p.mesh = mp; p.scale = Vector3.ONE * 2.2; p.position = Vector3(s * (w - 1.4), 1.6, -11); add_child(p); var a := deg_to_rad(randf_range(28, 42)); var b := deg_to_rad(randf_range(-10, 40)); var d := Vector3(-s * cos(b), 0, -sin(b)) * cos(a) + Vector3.UP * sin(a); pl.append({"n": p, "v": d * v, "t": 0.0}); sortis += 1; Son.ici("flip", p.position, 1.6); info = "Plateaux : %d" % (nb - sortis); montre()
func joue(dt: float) -> void:
	var m: Main = app.main_forte(); var g: Main = app.main_faible(); recul = move_toward(recul, 0, dt * 4); var b := m.vise.basis
	if g.pt or g.global_position.distance_to(m.global_position - b.z * .35) < .16: var z := (m.global_position - g.global_position).normalized(); var x := b.y.cross(z).normalized(); b = Basis(x, z.cross(x), z)
	b = b * Forme.rot(recul * .10); fus.global_transform = Transform3D(b, m.global_position + b.z * recul * .05); m.gant.global_transform = Transform3D(b, fus.global_transform * Vector3(0, -.03, .04)); proch -= dt
	if proch < 0 and sortis < nb and pl.is_empty():
		coups = 2
		var gg := randf() < .5
		_sort(gg)
		if sortis < nb and randf() < [.3, 0.0, .7][o.dbl]:
			_sort(not gg)
	if m.gp and not app.ui_ouverte and coups > 0:
		coups -= 1; recul = 1; m.vibre(1, .12); Son.joue("pompe", .9); envoie("t"); var o0 := fus.global_transform * Vector3(0, .054, -.84); var d := -b.z; Armes.flash(self, o0)
		for k in 5: Armes.tracer(self, o0, o0 + (d + Vector3(randfn(0, .012), randfn(0, .012), randfn(0, .012))) * 45, Color(1, .9, .6, .4), .004)
		for q: Dictionary in pl.duplicate():
			var p: Vector3 = q.n.position; var ds := p.distance_to(o0); var pf: Vector3 = p + q.v * ds / 260.0; var c := pf - o0; var ec := (c - d * c.dot(d)).length()
			if c.dot(d) > 0 and ec < .30 + ds * .022: pl.erase(q); Son.ici("eclate", p, 1.6); eclats(p, Color(1, .45, .12), 26, 4, .07); casses += 1; marque(2 if coups == 1 else 1, p); q.n.queue_free(); proch = 1.3
	elif m.gp and coups == 0 and not app.ui_ouverte: Son.joue("vide", .6)
	if sortis >= nb and pl.is_empty():
		fin_t += dt
		if fin_t > 1.4:
			fin_moi()
func maj(dt: float) -> void:
	super(dt)
	for q: Dictionary in pl.duplicate():
		q.v.y -= dec.gravite() * .62 * dt; q.v *= 1 - .10 * dt; q.n.position += q.v * dt; q.n.rotate_y(dt * 14)
		if q.n.position.y < .05: pl.erase(q); Son.ici("sol", q.n.position, .7); q.n.queue_free(); proch = 1.2
func recu(de: int, ty: String, d: Variant) -> void:
	if ty == "t": Son.ici("pompe", place(de) + Vector3(0, 1.4, -.5), .6)
	super(de, ty, d)
# ---------- écran plat
func plat() -> Dictionary: return {"m": "vise", "pitch": .15, "fov": 58.0, "lim": 1.4}
func portee_vise() -> float: return 24.0
