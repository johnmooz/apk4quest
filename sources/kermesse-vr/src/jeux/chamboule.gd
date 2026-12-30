extends JeuScore
var bo: Array[RigidBody3D] = []; var ba: Array[RigidBody3D] = []; var tenu := {}; var nb := 15; var jete := 0; var d := 4.0; var vague := 0; var fin_t := 0.0; var pause := 0.0; const HT := .95
func zone() -> Rect2: d = [3.0, 4.0, 5.0][o.dist]; esp = 3.0; var w := maxf(5.0, n() * esp + 1); return Rect2(-w / 2, -d - 2.2, w, d + 4.5)
func prepare() -> void:
	nb = [9, 15, 21][o.nb]; rec = "%d balles, %d m" % [nb, d]; var f := Forme.new()
	for i in n():
		var x := x_de(i); var c := coul(i); f.bloc(Vector3(x, HT / 2, -d - .2), Vector3(2.5, HT, .7), Color(.93, .86, .72), "bois", .02); f.boite(Vector3(x, .5, -d + .16), Vector3(2.5, .3, .02), c, "laque"); f.boite(Vector3(x, 1.5, -d - 1.2), Vector3(2.7, 3, .08), c.darkened(.45), "tissu")
		for s: float in [-1.0, 1.0]: f.boite(Vector3(x + s * 1.33, 1.45, -d - .5), Vector3(.07, 2.9, 1.5), c.darkened(.3), "bois"); f.boite(Vector3(x + s * 1.33, 1.45, -d + .3), Vector3(.1, 2.9, .1), Color(1, .95, .86), "bois")
		for k in 9: var w := 2.9 / 9; var a := x - 1.45 + k * w; var cc := c if k % 2 == 0 else Color(1, .96, .88); f.quad(Vector3(a, 3.35, -d - 1.2), Vector3(a + w, 3.35, -d - 1.2), Vector3(a + w, 2.8, -d + .7), Vector3(a, 2.8, -d + .7), cc, "toile"); f.quad(Vector3(a, 2.8, -d + .7), Vector3(a + w, 2.8, -d + .7), Vector3(a + w, 2.5, -d + .72), Vector3(a, 2.5, -d + .72), cc, "toile"); f.sphere(Vector3(a + w / 2, 2.47, -d + .73), .035, Color(1, .88, .5), "lum", 7)
		f.bloc(Vector3(x + .62, .78, -.32), Vector3(.5, .05, .4), Color(.6, .42, .28), "bois", .01); f.baton(Vector3(x + .62, 0, -.32), Vector3(x + .62, .76, -.32), .04, Color(.6, .42, .28), "bois")
		fixe(Vector3(x, HT / 2, -d - .2), Vector3(2.5, HT, .7), .5, .1, Basis.IDENTITY, "table"); fixe(Vector3(x, 1.5, -d - 1.25), Vector3(2.7, 3, .1), .8, 0)
	visuel(f)
	if moi >= 0:
		for k in 30: bo.append(_boite(k)); bo[k].freeze = true; bo[k].visible = false; bo[k].position = Vector3(0, -5, 0)
		for k in 6: ba.append(_balle()); ba[k].freeze = true; ba[k].position = _rang(k)
		_vague()
	tab = Tableau.new(); add_child(tab); tab.position = Vector3(-zone().size.x / 2 - .2, 1.8, -d * .7); tab.rotation.y = .7; info = "Balles : %d" % nb; _init_score(); montre()
func _rang(k: int) -> Vector3: return Vector3(x_de(moi) + .47 + (k % 3) * .15, .85, -.39 + (k / 3) * .15)
func _boite(k: int) -> RigidBody3D:
	var f := Forme.new(); var c := Cat.coul([0, 2, 4, 5, 1, 7][k % 6]); f.tour([Vector2(0, -.058), Vector2(.036, -.058), Vector2(.040, -.054), Vector2(.040, .054), Vector2(.036, .058), Vector2(.034, .055), Vector2(0, .055)], Vector3.ZERO, Color(.82, .83, .86), "chrome", 18); f.cyl(Vector3.ZERO, .0405, .0405, .088, c, "laque", Basis.IDENTITY, 18, false); f.cyl(Vector3.ZERO, .0408, .0408, .024, Color(1, .96, .88), "laque", Basis.IDENTITY, 18, false)
	var s := CylinderShape3D.new(); s.radius = .040; s.height = .116; s.margin = .004; var b := corps(f.maillage(), [s], .09, .5, .1, .05, .3); bruit(b, "fer", "fer", .5); return b
func _balle() -> RigidBody3D:
	var t2 := perso(moi, "balle"); var f := Forme.new(); f.sphere(Vector3.ZERO, .042, coul(moi), ["tissu", "caoutchouc", "acier"][t2], 18); f.anneau(Vector3.ZERO, .0422, .0016, Color(1, .95, .9), "mat", Basis.IDENTITY, 26, 4); var s := SphereShape3D.new(); s.radius = .042; var b := corps(f.maillage(), [s], [.12, .2, .45][t2], .6, .25, .03, .3); bruit(b, "rebond", "fer", .5); return b
func _vague() -> void:
	vague += 1; var l := []; var p := func(x: float, base: int) -> void:
		for r in base:
			for k in base - r:
				l.append(Vector3(x + (k - (base - r - 1) * .5) * .086, HT + .0585 + r * .1165, -d - .12))
	match (vague - 1) % 4:
		0: p.call(0.0, 4)
		1: p.call(-.6, 3); p.call(.6, 3)
		2: p.call(-.8, 2); p.call(0.0, 4); p.call(.8, 2)
		3:
			for k in 5:
				for r in 4:
					l.append(Vector3((k - 2) * .4, HT + .0585 + r * .1165, -d - .12))
	for k in bo.size():
		var b := bo[k]; b.linear_velocity = Vector3.ZERO; b.angular_velocity = Vector3.ZERO; b.freeze = true
		if k < l.size(): b.position = l[k] + Vector3(x_de(moi), 0, 0); b.rotation = Vector3(0, randf() * 6, 0); b.visible = true; b.set_meta("bas", false); b.set_deferred("freeze", false); b.set_deferred("sleeping", true)
		else: b.visible = false; b.position = Vector3(0, -5 - k * .3, 0); b.set_meta("bas", true)
func joue(dt: float) -> void:
	for m: Main in app.mains:
		if tenu.has(m):
			var b: RigidBody3D = tenu[m]; var pr := Vector3(0, 0, -.04); b.global_transform = m.global_transform * Transform3D(Basis.IDENTITY, pr)
			if m.lache(): tenu.erase(m); m.tient = false; b.freeze = false; b.linear_velocity = m.elan(pr) * gain() * 1.25; b.set_meta("tt", t); jete += 1; info = "Balles : %d" % (nb - jete); montre(); Son.ici("lancer", b.global_position, .7)
		elif m.prend() and not app.ui_ouverte and jete + tenu.size() < nb:
			for b in ba:
				if b.freeze and not b in tenu.values():
					tenu[m] = b
					m.tient = true
					m.vibre(.3, .03)
					break
	for b in ba:
		if not b.freeze and t - float(b.get_meta("tt")) > 2.2:
			b.freeze = true
			b.position = _rang(ba.find(b))
	var reste := 0
	for b in bo:
		if b.get_meta("bas", true): continue
		if b.position.y < HT - .1: b.set_meta("bas", true); marque(1, b.position + Vector3(0, .5, .3))
		else: reste += 1
	if reste == 0 and pause <= 0: pause = 1.3; marque(5, Vector3(x_de(moi), 1.7, -d), "Tout par terre ! +5"); Son.joue("bravo", .7)
	if pause > 0:
		pause -= dt
		if pause <= 0:
			_vague()
	if jete >= nb and tenu.is_empty():
		fin_t += dt
		if fin_t > 2.6:
			fin_moi()
# ---------- écran plat
func plat() -> Dictionary: return {"m": "lance", "pitch": -.08, "fov": 52.0, "suit": .10}
func fac() -> float: return gain() * 1.25
func jet(p: Vector3, c: Vector3, f: float) -> Vector3: return tendu(p, c, 10.5, dec.gravite()) * f
