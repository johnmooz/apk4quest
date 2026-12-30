extends JeuScore
var pts: Array[Vector3] = []; var lg: Array = []; var L := 0.0; var bo: MeshInstance3D; var pris := false; var u := 0.0; var touch := 0; var chrono := 0.0; var t_choc := 0.0; var curs: MeshInstance3D; var rayon_b := .055; var fini_f := false; var mt: Main
func zone() -> Rect2: esp = 2.4; var w := maxf(4.4, n() * esp + .8); return Rect2(-w / 2, -3.4, w, 5.2)
func _courbe(s: float) -> Vector3:
	var a := s * TAU; var c := Vector3(lerpf(-.78, .78, s), 1.18, -.78)
	match int(o.fil):
		0: return c + Vector3(0, sin(a * 1.5) * .20, 0)
		1: return c + Vector3(sin(a * 2) * .10, sin(a * 2.0) * .22 + sin(a * 5) * .05, sin(a) * .06)
	return c + Vector3(sin(a * 3) * .16, sin(a * 3 + 1) * .20 * (1 - absf(s - .5)) + sin(a * 7) * .035, sin(a * 2) * .08)
func prepare() -> void:
	rayon_b = [.075, .058, .044][o.boucle]; rec = "%s, boucle %s" % [["Vague", "Serpent", "Diabolique"][o.fil], ["large", "moyenne", "serrée"][o.boucle]]; var f := Forme.new()
	for k in 161: pts.append(_courbe(k / 160.0))
	lg.append(0.0)
	for k in 160: L += pts[k].distance_to(pts[k + 1]); lg.append(L)
	for i in n():
		var x := Vector3(x_de(i), 0, 0); Kit.table(f, Vector3(x.x, .78, -.80), Vector2(2.0, .5), Color(.62, .42, .27)); f.bloc(x + Vector3(0, .83, -.80), Vector3(1.85, .10, .36), coul(i), "laque", .03)
		for k in 160: f.baton(x + pts[k], x + pts[k + 1], .0085, Color(.93, .62, .38) if k > 6 and k < 154 else Color(.2, .75, .4), "or" if k > 6 and k < 154 else "laque", 8)
		for e in 2: var p: Vector3 = x + pts[0 if e == 0 else 160]; f.baton(Vector3(p.x, .85, p.z), p, .018, Color(.8, .82, .86), "chrome", 12); f.sphere(p, .032, Color(.25, .8, .45) if e == 0 else Color(1, .8, .25), "laque", 14)
		for k in 7: f.sphere(x + Vector3(-.6 + k * .2, .885, -.63), .022, Cat.coul([0, 2, 3, 5, 6, 7, 1][k]), "lum", 10)
	visuel(f)
	if moi >= 0: f = Forme.new(); f.anneau(Vector3(0, 0, -.16), rayon_b, .0065, Color(.85, .87, .92), "chrome", Forme.rot(0, 0, PI / 2), 30, 8); f.baton(Vector3(0, 0, -.16 + rayon_b), Vector3(0, 0, -.03), .007, Color(.85, .87, .92), "chrome", 8); f.cyl(Vector3(0, 0, .03), .017, .019, .14, coul(moi), "caoutchouc", Forme.rot(PI / 2), 16); bo = visuel(f); f = Forme.new(); f.sphere(Vector3.ZERO, .02, Color(1, .85, .3), "lum", 10); curs = visuel(f, Vector3.ZERO, false)
	tab = Tableau.new(1.2, .85); add_child(tab); tab.position = Vector3(-zone().size.x / 2 - .1, 1.7, -2.0); tab.rotation.y = .6; _init_score(); _info()
func _info() -> void: info = "Temps : %d s   Contacts : %d" % [int(chrono), touch]; montre()
func _pt(s: float) -> Vector3: var k := clampf(s, 0, 1) * 160; var a := mini(int(k), 159); return pts[a].lerp(pts[a + 1], k - a) + Vector3(x_de(moi), 0, 0)
func _tan(s: float) -> Vector3: return (_pt(s + .012) - _pt(s - .012)).normalized()
func joue(dt: float) -> void:
	t_choc -= dt; var m: Main = app.main_forte(); var tr := m.global_transform; bo.global_transform = tr; var c := tr * Vector3(0, 0, -.16); var ax := tr.basis.x
	if fini_f: return
	if not pris:
		curs.position = _pt(0) + Vector3(0, .14 + sin(t * 5) * .02, 0)
		if c.distance_to(_pt(.0)) < rayon_b + .03 and (not app.plat or app.plat.tir_d): pris = true; u = 0; chrono = 0; Son.joue("bip2", .6); dit("Avance sans toucher !", "", 1.2)
		return
	var ac := int(chrono); chrono += dt
	if int(chrono) != ac: _info()
	var best := 9.0; var bs := u # point du fil le plus proche, sans sauter
	for k in 25:
		var s := clampf(u + (k - 12) * .004, 0, 1)
		var dd := c.distance_to(_pt(s))
		if dd < best:
			best = dd
			bs = s
	u = bs; curs.position = _pt(u) + Vector3(0, .12, 0)
	var ecart := (c - _pt(u)); ecart -= _tan(u) * ecart.dot(_tan(u)); var pli := absf(ax.dot(_tan(u))); var libre := rayon_b * clampf(pli, .25, 1) - .012
	if ecart.length() > libre and t_choc <= 0:
		t_choc = .55; touch += 1; Son.ici("bumper", c, 1.0, .5); m.vibre(1, .2); eclats(_pt(u), Color(.6, .85, 1), 16, 2.4, .012, 3); flotte(_pt(u) + Vector3(0, .15, 0), "Bzzt !", Color(.6, .85, 1), .7); _info()
	if best > rayon_b * 2.6: pris = false; Son.joue("oh", .5); dit("Raté, repars du début", "", 1.6); touch += 1; return
	if u > .985: fini_f = true; var pt := maxi(5, roundi([600, 800, 1000][o.fil] * [.8, 1.0, 1.25][o.boucle] - chrono * 9 - touch * 45)); marque(pt, _pt(1) + Vector3(0, .3, 0), "%d points !" % pt); Son.joue("bravo", .7); get_tree().create_timer(1.8, false).timeout.connect(fin_moi)
	if chrono > 90 and not fini_f: fini_f = true; fin_moi()
func plat() -> Dictionary: return {"m": "plan", "cam": Vector3(0, 1.45, .75), "pitch": -.16, "fov": 48.0, "suit": .0, "croix": false}
var cp := Vector3.INF
func main_plat(pl: Plat, dt: float) -> void: ## la boucle suit le pointeur et s'aligne seule sur le fil
	var c := pl.sur_plan(Plane(Vector3.BACK, -.78)); app.main_faible().gant.visible = false
	if moi < 0: return
	if cp == Vector3.INF: cp = c
	c.z = _pt(u).z if pris else -.78; cp = cp.lerp(c, 1 - exp(-dt * 22)); var x := _tan(u if pris else 0.0); var z := (Vector3(0, -1, .5) - x * Vector3(0, -1, .5).dot(x)).normalized(); var b := Basis(x, z.cross(x), z); var m: Main = app.main_forte(); m.global_transform = Transform3D(b, cp + z * .16); m.vise = m.global_transform
func dessine(h: Control, k: float) -> void:
	if app.plat and not pris and cours and not app.ui_ouverte and not fini_f: var e: Vector2 = app.cam.unproject_position(_pt(0)); h.draw_arc(e, (34 + sin(t * 5) * 6) * k, 0, TAU, 36, Color(.35, .95, .5), 5 * k, true)
