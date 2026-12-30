extends JeuScore
var tr: Array = []; var mar: Array = []; var av := {}; var proch := .8; const HT := .72
func zone() -> Rect2: esp = 2.4; var w := maxf(4.0, n() * esp + .6); return Rect2(-w / 2, -4, w, 6)
func place(i: int) -> Vector3: return Vector3(x_de(i), 0, .12)
func _trou(i: int, k: int) -> Vector3: return Vector3(x_de(i) + (k % 3 - 1) * .34, HT + (2 - k / 3) * .05, -.42 - (2 - k / 3) * .29)
func prepare() -> void:
	duree = [45.0, 60.0, 90.0][o.t]; rec = "%d s, %s" % [duree, ["calme", "normal", "fou"][o.vit]]; var f := Forme.new()
	for i in n():
		var x := x_de(i); var c := coul(i); f.bloc(Vector3(x, HT / 2 - .04, -.72), Vector3(1.14, HT - .06, .98), c.darkened(.15), "laque", .03)
		for r in 3: f.bloc(Vector3(x, HT - .035 + r * .05, -.42 - r * .29), Vector3(1.10, .07, .30), Color(.62, .78, .36), "herbe", .02)
		f.bloc(Vector3(x, HT + .55, -1.27), Vector3(1.14, 1.1, .08), c, "laque", .03); f.image(Vector3(x - .49, HT + .98, -1.224), Vector3(x + .49, HT + .98, -1.224), Vector3(x + .49, HT + .22, -1.224), Vector3(x - .49, HT + .22, -1.224), "b_panneau")
		for k in 9: f.sphere(Vector3(x - .5 + k * .125, HT + 1.12, -1.24), .024, Color(1, .88, .5), "lum", 8)
		for k in 9: var p := _trou(i, k); f.disque(p + Vector3(0, .002, 0), .10, Color(.10, .07, .05), "mat", Basis.IDENTITY, 24); f.anneau(p, .105, .02, Color(.42, .28, .18), "gravier", Basis.IDENTITY, 22, 7)
	visuel(f)
	if moi >= 0:
		for k in 9:
			var l := []
			for ty in 3:
				var m := _bete(ty)
				add_child(m)
				m.visible = false
				l.append(m)
			tr.append({"p": _trou(moi, k), "h": 0.0, "e": 0, "t": 0.0, "ty": 0, "l": l})
		for m: Main in app.mains:
			f = Forme.new()
			f.cyl(Vector3(0, 0, -.10), .012, .013, .36, Color(.82, .62, .40), "vernis", Forme.rot(PI / 2), 12)
			f.cyl(Vector3(0, 0, -.30), .045, .045, .13, coul(moi), "plastique", Basis.IDENTITY, 20)
			for s: float in [-1.0, 1.0]:
				f.cyl(Vector3(0, s * .068, -.30), .051, .051, .02, Color(1, .95, .85), "caoutchouc", Basis.IDENTITY, 20)
			var v := f.noeud(); add_child(v); mar.append(v)
	tab = Tableau.new(); add_child(tab); tab.position = Vector3(-zone().size.x / 2 + .1, 1.8, -2.6); tab.rotation.y = .5; _init_score(); montre()
func _bete(ty: int) -> Node3D:
	var f := Forme.new(); var c := [Color(.46, .32, .24), Color(.95, .74, .25), Color(.52, .40, .30)][ty] as Color; f.tour([Vector2(.078, -.16), Vector2(.078, .02), Vector2(.070, .06), Vector2(.045, .092), Vector2(0, .102)], Vector3.ZERO, c, "tissu" if ty != 1 else "or", 20); f.sphere(Vector3(0, .015, .07), .036, c.lightened(.45), "tissu", 12, Vector3(1.2, .8, .7)); f.sphere(Vector3(0, .03, .10), .014, Color(.95, .45, .5) if ty != 2 else Color(.1, .1, .1), "laque", 10)
	for s: float in [-1.0, 1.0]: f.sphere(Vector3(s * .028, .05, .062), .010, Color(.05, .05, .05), "laque", 8); f.sphere(Vector3(s * .031, .054, .069), .003, Color(1, 1, 1), "lum", 5); f.sphere(Vector3(s * .055, -.02, .07), .02, Color(.95, .70, .62), "mat", 8, Vector3(1, .6, 1)); f.boite(Vector3(s * .006, -.002, .096), Vector3(.009, .014, .004), Color(1, 1, 1))
	if ty == 2:
		for k in 70:
			var a := k * 2.4
			var h := (k % 14) / 14.0
			var d := Vector3(cos(a) * sin(.35 + h * 1.5), cos(.35 + h * 1.5), sin(a) * sin(.35 + h * 1.5))
			if d.z > .55:
				continue
			f.baton(d * .07 + Vector3(0, .01, 0), d * .115 + Vector3(0, .015, 0), .004, Color(.25, .17, .12), "mat", 4, .0005)
	var n2 := Node3D.new(); n2.add_child(f.noeud()); return n2
func joue(dt: float) -> void:
	var a := 1 - reste / duree; var v: float = [.75, 1.0, 1.4][o.vit] * (1 + a * .7); proch -= dt
	if proch < 0:
		proch = randf_range(.45, .95) / v; var l := tr.filter(func(q: Dictionary) -> bool: return q.e == 0)
		if l.size() > 3: var q: Dictionary = l.pick_random(); var r := randf(); q.ty = 1 if r < .08 else 2 if r < .24 else 0; q.e = 1; q.t = randf_range(.9, 1.5) / v * (.6 if q.ty == 1 else 1.0); Son.ici("survol", q.p, .8)
	for q: Dictionary in tr:
		match q.e:
			1:
				q.h = move_toward(q.h, 1, dt * 7)
				if q.h >= 1:
					q.t -= dt
					if q.t < 0:
						q.e = 2
			2:
				q.h = move_toward(q.h, 0, dt * 6)
				if q.h <= 0:
					q.e = 0
			3:
				q.h = move_toward(q.h, 0, dt * 3)
				if q.h <= 0:
					q.e = 0
		for ty in 3: q.l[ty].visible = q.h > .01 and ty == q.ty
		q.l[q.ty].position = q.p + Vector3(0, -.11 + q.h * .15, 0); q.l[q.ty].scale = Vector3(1.25, .6, 1.25) if q.e == 3 else Vector3.ONE
	for k in mar.size():
		var m: Main = app.mains[k]; mar[k].global_transform = m.global_transform; var ok := false
		for s: float in [-1.0, 1.0]:
			var p := m.global_transform * Vector3(0, s * .078, -.30); var cle := k * 2 + int(s > 0); var pa: Vector3 = av.get(cle, p); av[cle] = p; var vy := (p.y - pa.y) / maxf(dt, .001)
			if vy > -.7 or ok: continue
			for q: Dictionary in tr:
				var c: Vector3 = q.p + Vector3(0, -.01 + q.h * .15, 0)
				if q.e in [1, 2] and q.h > .35 and Vector2(p.x - c.x, p.z - c.z).length() < .115 and p.y < c.y + .02 and pa.y > c.y - .08:
					ok = true; q.e = 3; m.vibre(1, .07); Son.ici("bonk", c, 1.3); Son.ici("couic", c, .8, 1.3 if q.ty == 1 else 1.0); eclats(c + Vector3(0, .1, 0), Color(1, .9, .4), 8, 1.6, .02); var d: int = [1, 5, -3][q.ty]; marque(d, c + Vector3(0, .22, 0), "Aïe ! -3" if q.ty == 2 else ""); break
# ---------- écran plat
var coup_t := 9.0
func plat() -> Dictionary: return {"m": "plan", "cam": Vector3(0, 1.62, .34), "pitch": -.62, "fov": 50.0, "suit": .04}
func main_plat(pl: Plat, dt: float) -> void:
	coup_t += dt
	if pl.clicp: coup_t = 0
	var c := pl.sur_plan(Plane(Vector3.UP, HT + .08)); var h := .26 if coup_t > .16 else lerpf(.26, .04, clampf(coup_t / .07, 0, 1)); pl.tient(app.main_forte(), c + Vector3(.05, h + .06, .30), Vector3(-.05 / .3, -.05 if coup_t > .16 else -.16, -1)); app.main_faible().global_position = Vector3(0, -3, 0)
	if mar.size() == 2: mar[0 if app.main_faible().g else 1].visible = false; app.main_faible().gant.visible = false
