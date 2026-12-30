extends JeuScore
const T := .092; const RB := .019; const RT := .030; const HB := 1.02; const PL := ["#########|#S....O.#|#.#####.#|#...#...#|###.#.###|#O....F.#|#########", "###########|#S..#....O#|#.#.#.###.#|#.#...#...#|#.#####.#.#|#...O#..#.#|###.##.##.#|#O......F.#|###########", "#############|#S...O#....O#|####.##.###.#|#....#..#...#|#.####.##.#.#|#......#..#.#|#.####.#.##.#|#....#O#....#|####.#####.##|#O.......F.O#|#############"]
var g: Array = []; var nc := 9; var nl := 7; var p := Vector2.ZERO; var v := Vector2.ZERO; var dep := Vector2.ZERO; var but := Vector2.ZERO; var trous: Array = []; var plt: Node3D; var bi: MeshInstance3D; var inc := Vector2.ZERO; var chutes := 0; var chrono := 0.0; var tombe := 0.0; var autres := {}; var niv := 0; var nv_t := 0.0; var et: Array = []; var tot := 0; var zero := Basis.IDENTITY; var cal := false; var t_env := 0.0
func zone() -> Rect2: esp = 1.9; var w := maxf(4.0, n() * esp + .8); return Rect2(-w / 2, -3.2, w, 5)
func prepare() -> void:
	niv = o.niv0; duree = [90.0, 120.0, 180.0][o.t]; rec = "%s, %d s" % [["Débutant", "Moyen", "Expert"][o.niv0], duree]; var f := Forme.new()
	for i in n(): var x := x_de(i); f.cyl(Vector3(x, .04, -.72), .34, .28, .08, coul(i), "laque", Basis.IDENTITY, 40); f.cyl(Vector3(x, .48, -.72), .05, .07, .84, Color(.75, .77, .82), "chrome", Basis.IDENTITY, 20); f.sphere(Vector3(x, .92, -.72), .075, Color(1, .8, .3), "or", 18)
	visuel(f)
	if moi >= 0: _charge()
	tab = Tableau.new(1.1, .8); add_child(tab); tab.position = Vector3(-zone().size.x / 2 - .1, 1.7, -2.0); tab.rotation.y = .6; _init_score(); _info()
func _info() -> void: info = "Plateau %d   Chutes : %d" % [tot + 1, chutes]; montre()
func _pt(q: Vector2, h := 0.0) -> Vector3: return Vector3((q.x - (nc - 1) * .5) * T, h, (q.y - (nl - 1) * .5) * T)
func _charge() -> void:
	if plt: plt.queue_free()
	g = Array((PL[niv % 3] as String).split("|"))
	nl = g.size()
	nc = g[0].length()
	trous.clear()
	et.clear()
	var miroir := (tot / 3) % 2 == 1
	if miroir:
		g = g.map(func(s: String) -> String: return s.reverse())
	plt = Node3D.new(); add_child(plt); plt.position = Vector3(x_de(moi), HB, -.72); var f := Forme.new(); var W := nc * T; var Hh := nl * T; f.bloc(Vector3(0, -.012, 0), Vector3(W, .024, Hh), Color(.93, .78, .55), "vernis", .004)
	for l in nl:
		for c in nc:
			var q := Vector2(c, l); var ch: String = g[l][c]
			if ch == "#": f.bloc(_pt(q, .022), Vector3(T, .044, T), coul(moi) if l == 0 or c == 0 or l == nl - 1 or c == nc - 1 else Color(.66, .43, .26), "laque" if l == 0 or c == 0 or l == nl - 1 or c == nc - 1 else "vernis", .006)
			elif ch == "O": trous.append(q); f.disque(_pt(q, .0008), RT, Color(.04, .03, .03), "mat", Basis.IDENTITY, 26); f.anneau(_pt(q, .001), RT + .002, .0035, Color(.8, .25, .2), "laque", Basis.IDENTITY, 28, 5)
			elif ch == "S": dep = q; f.anneau(_pt(q, .001), .032, .003, Color(.3, .8, .45), "laque", Basis.IDENTITY, 26, 5)
			elif ch == "F": but = q; f.disque(_pt(q, .001), .040, Color(.25, .75, .4), "laque", Basis.IDENTITY, 28); Kit.etoile(f, _pt(q, .002), .032, .002, Color(1, .85, .3), "or", Forme.rot(-PI / 2))
			elif (c * 3 + l * 5) % 7 == 0: et.append({"q": q, "n": null})
	plt.add_child(f.noeud())
	for e: Dictionary in et: f = Forme.new(); Kit.etoile(f, Vector3.ZERO, .022, .006, Color(1, .82, .25)); var m := f.noeud(false); plt.add_child(m); m.position = _pt(e.q, .026); e.n = m
	f = Forme.new(); f.sphere(Vector3.ZERO, RB, Color(.88, .90, .94), "chrome", 18); bi = f.noeud(); plt.add_child(bi); p = dep; v = Vector2.ZERO; inc = Vector2.ZERO; nv_t = 0; cal = false
func joue(dt: float) -> void:
	chrono += dt; nv_t += dt; var cib := Vector2.ZERO
	if app.plat: var c: Vector2 = (app.plat.cur / app.plat.taille - Vector2(.5, .5)) * 2.2 + Vector2(app.plat.axe.x, -app.plat.axe.y); cib = c.limit_length(1)
	else: ## on incline le plateau en inclinant la manette
		var m: Main = app.main_forte()
		var up := m.global_basis.y
		if not cal:
			zero = m.global_basis
			cal = true
		if m.gp or m.pp: zero = m.global_basis
		var u: Vector3 = zero.inverse() * up; cib = Vector2(u.x, u.z).limit_length(.45) / .45
	if nv_t < .5: cib = Vector2.ZERO
	inc = inc.lerp(cib, 1 - exp(-dt * 10)); plt.rotation = Vector3(inc.y * .22, 0, -inc.x * .22)
	if tombe > 0:
		tombe -= dt; bi.position.y -= dt * .3; bi.scale = Vector3.ONE * maxf(tombe / .6, .05)
		if tombe <= 0: p = dep; v = Vector2.ZERO; bi.scale = Vector3.ONE
		return
	for s in 6: _pas(dt / 6)
	bi.position = _pt(p, RB); bi.rotate(Vector3(v.y, 0, -v.x).normalized() if v.length() > .01 else Vector3.RIGHT, v.length() * T * dt / RB)
	for e: Dictionary in et.duplicate():
		e.n.rotation.y += dt * 2.5
		if p.distance_to(e.q) < .42: et.erase(e); var pw: Vector3 = plt.global_transform * _pt(e.q, .08); e.n.queue_free(); marque(5, pw); Son.ici("piece", pw, .5, 1.4)
	for q: Vector2 in trous:
		if p.distance_to(q) < RT / T * .82: tombe = .6; chutes += 1; bi.position = _pt(q, .005); Son.ici("poche", plt.position, .9); app.vibre(.6, .1); marque(-3, plt.position + Vector3(0, .2, 0), "Plouf ! -3"); _info(); return
	if p.distance_to(but) < .40:
		var b := 40 + maxi(0, 40 - int(nv_t)); marque(b, plt.global_transform * _pt(but, .2), "Arrivée ! +%d" % b); Son.joue("bravo", .6); tot += 1; niv += 1; _info(); _charge()
func _mur(x: int, y: int) -> bool: return x < 0 or y < 0 or x >= nc or y >= nl or g[y][x] == "#"
func _pas(h: float) -> void:
	v += inc * 13.0 * h; v *= 1 - .9 * h; p += v * h; var r := RB / T
	for y in range(int(p.y - 1), int(p.y) + 3):
		for x in range(int(p.x - 1), int(p.x) + 3):
			if not _mur(x, y): continue
			var c := Vector2(clampf(p.x, x - .5, x + .5), clampf(p.y, y - .5, y + .5)); var d := p - c; var l := d.length()
			if l < r and l > 1e-5:
				var nn := d / l
				p = c + nn * r
				var vn := v.dot(nn)
				if vn < 0:
					v -= nn * vn * 1.35
					if vn < -1.6:
						Son.ici("billard", plt.position, clampf(-vn * .08, .05, .5), .8, .06)
func plat() -> Dictionary: return {"m": "plan", "cam": Vector3(0, 1.98, .02), "pitch": -.92, "fov": 48.0, "suit": .0}
func main_plat(pl: Plat, _dt: float) -> void:
	for m: Main in app.mains:
		m.gant.visible = false
func dessine(h: Control, k: float) -> void:
	if app.plat and app.plat.tactile and not app.ui_ouverte:
		h.draw_circle(app.plat.cur, 26 * k, Color(1, 1, 1, .25))
