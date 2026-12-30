extends JeuScore
var ar: MeshInstance3D; var cib: Array = []; var recul := 0.0; var t_tir := 0.0; var mc: Array = []; var serie := 0; const D := 4.6
func zone() -> Rect2: esp = 4.2; var w := maxf(5.4, n() * esp + 1.2); return Rect2(-w / 2, -D - 1.8, w, D + 3.6)
func prepare() -> void:
	duree = [45.0, 60.0, 90.0][o.t]; rec = "%d s, %s" % [duree, ["calme", "normal", "fou"][o.vit]]; var f := Forme.new()
	for i in n():
		var x := x_de(i); Kit.baraque(f, x, -.95, -D - 1.1, 3.8, coul(i), .86, 3.0); f.image(Vector3(x - 1.85, 2.95, -D - 1.05), Vector3(x + 1.85, 2.95, -D - 1.05), Vector3(x + 1.85, .5, -D - 1.05), Vector3(x - 1.85, .5, -D - 1.05), "b_panneau")
		for r in 3: # vagues en bois
			for k in 13: var c := Color(.15, .45, .75).lerp(Color(.45, .80, .90), r * .35); f.cyl(Vector3(x - 1.75 + k * .29, .80 + r * .55 - .10, -D + .25 - r * .38), .17, .17, .04, c, "laque", Forme.rot(PI / 2), 20)
			f.bloc(Vector3(x, .60 + r * .55, -D + .25 - r * .38), Vector3(3.7, .34, .04), Color(.15, .45, .75).lerp(Color(.45, .80, .90), r * .35), "laque", .01)
	visuel(f)
	for ty in 5:
		f = Forme.new()
		match ty:
			0: Kit.canard(f, Color(1, .80, .16), 1.55)
			1: Kit.canard(f, Color(.95, .42, .55), 1.15)
			2: f.sphere(Vector3.ZERO, .12, Color(.86, .80, .72), "tissu", 18, Vector3(1.4, 1, .8)); f.sphere(Vector3(.16, .08, 0), .075, Color(.90, .84, .76), "tissu", 16); f.sphere(Vector3(-.17, .03, 0), .035, Color(1, 1, 1), "tissu", 10); f.sphere(Vector3(.20, .10, .06), .011, Color(.05, .05, .05), "laque", 7); f.baton(Vector3(.13, .13, .02), Vector3(.08, .27, .03), .022, Color(.90, .82, .74), "tissu", 8); f.baton(Vector3(.14, .13, -.02), Vector3(.12, .28, -.03), .022, Color(.90, .82, .74), "tissu", 8)
			3: Kit.etoile(f, Vector3.ZERO, .15, .04, Color(1, .80, .25))
			4: f.cyl(Vector3.ZERO, .15, .15, .03, Kit.CR, "laque", Forme.rot(PI / 2), 28); f.cyl(Vector3(0, 0, .008), .10, .10, .03, Color(.86, .18, .15), "laque", Forme.rot(PI / 2), 24); f.cyl(Vector3(0, 0, .016), .045, .045, .03, Color(1, .82, .3), "laque", Forme.rot(PI / 2), 18)
		mc.append(f.maillage())
	if moi >= 0:
		for r in 3:
			for k in 5:
				_cible(r, k)
		ar = MeshInstance3D.new(); ar.mesh = _carabine(coul(moi)); add_child(ar)
	tab = Tableau.new(1.2, .85); add_child(tab); tab.position = Vector3(-zone().size.x / 2 - .1, 1.7, -2.0); tab.rotation.y = .6; _init_score(); montre()
func _carabine(c: Color) -> Mesh:
	var f := Forme.new(); f.baton(Vector3(0, .04, -.05), Vector3(0, .04, -.62), .012, Color(.22, .22, .25), "acier", 12); f.bloc(Vector3(0, .02, -.16), Vector3(.036, .045, .36), Color(.52, .31, .17), "vernis", .01); f.bloc(Vector3(0, .035, .04), Vector3(.034, .055, .16), Color(.30, .30, .33), "acier", .008); f.bloc(Vector3(0, -.015, .20), Vector3(.036, .08, .24), Color(.52, .31, .17), "vernis", .014, Forme.rot(.22)); f.bloc(Vector3(0, -.045, .32), Vector3(.038, .115, .03), c, "caoutchouc", .008); f.bloc(Vector3(0, .058, -.60), Vector3(.004, .018, .01), Color(1, .5, .2), "lum", .001); f.anneau(Vector3(0, -.012, .055), .024, .004, Color(.3, .3, .33), "acier", Forme.rot(0, 0, PI / 2), 16, 5); f.anneau(Vector3(0, .02, -.30), .026, .008, c, "laque", Forme.rot(PI / 2), 16, 6); return f.maillage()
func _cible(r: int, k: int) -> void: var m := MeshInstance3D.new(); m.mesh = mc[0]; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); var q := {"n": m, "r": r, "x": -1.9 + k * .8, "ty": 0, "mort": 0.0, "y": 0.0}; _tire_au_sort(q); cib.append(q)
func _tire_au_sort(q: Dictionary) -> void: var r := randf(); q.ty = 3 if r < .07 else 1 if r < .27 else 2 if r < .42 else 4 if r < .55 else 0; q.n.mesh = mc[q.ty]; q.mort = 0.0; q.n.rotation = Vector3.ZERO
func joue(dt: float) -> void:
	var v: float = [.45, .7, 1.1][o.vit] * (1 + (1 - reste / duree) * .5); t_tir -= dt; recul = move_toward(recul, 0, dt * 6); var m: Main = app.main_forte(); var g: Main = app.main_faible(); var b := m.vise.basis
	if not app.plat and g.pt and g.global_position.distance_to(m.global_position) > .12: var z := (m.global_position - g.global_position).normalized(); var x := b.y.cross(z).normalized(); b = Basis(x, z.cross(x), z)
	b = b * Forme.rot(recul * .05); ar.global_transform = Transform3D(b, m.global_position + b.z * recul * .03); m.gant.global_transform = Transform3D(b, ar.global_transform * Vector3(0, -.03, .06))
	for q: Dictionary in cib:
		var s := 1.0 if q.r % 2 == 0 else -1.0; q.x += s * v * (1.0 + q.r * .25) * dt
		if absf(q.x) > 2.0: q.x = -2.0 * s; _tire_au_sort(q)
		if q.mort > 0: q.mort += dt; q.n.rotation.x = -minf(q.mort * 9, PI / 2)
		q.n.position = Vector3(x_de(moi) + q.x, 1.0 + q.r * .55 + sin(t * 3 + q.x * 3) * .03 + (sin(t * 5 + q.x * 4) * .06 if q.ty == 2 else 0.0), -D + .10 - q.r * .38); q.n.visible = absf(q.x) < 1.82 and q.mort < .5; q.n.scale = Vector3(s if q.ty < 3 else 1.0, 1, 1)
		if q.ty == 3: q.n.rotation.y = t * 3
	if m.gp and not app.ui_ouverte and t_tir <= 0:
		t_tir = .28; recul = 1; m.vibre(.7, .05); Son.joue("tir", .5, 1.6); var o0 := ar.global_transform * Vector3(0, .04, -.64); var di := -b.z; envoie("t"); Armes.flash(self, o0); var best := 9.0; var qq := {}
		for q: Dictionary in cib:
			if q.mort > 0 or not q.n.visible: continue
			var r := Armes.rayon_sphere(o0, di, q.n.position + (Vector3(0, .05, 0) if q.ty < 2 else Vector3.ZERO), [.16, .125, .17, .16, .16][q.ty])
			if r > 0 and r < best: best = r; qq = q
		Armes.tracer(self, o0, o0 + di * best if best < 9 else o0 + di * 7, Color(1, .92, .6, .6), .003)
		if qq.is_empty(): serie = 0
		else: qq.mort = .001; serie += 1; var p: Vector3 = qq.n.position; var pt: int = [1, 3, 2, 8, 2][qq.ty] + mini(serie / 5, 5); Son.ici("cible", p, 1, 1.0 + serie * .04); eclats(p, Color(1, .85, .3), 8, 2, .025); marque(pt, p + Vector3(0, .2, .2), "+%d" % pt if serie % 5 else "Série de %d ! +%d" % [serie, pt])
func plat() -> Dictionary: return {"m": "vise", "pitch": .0, "fov": 50.0, "lim": .8}
func portee_vise() -> float: return 5.0
