extends JeuScore
var d := 3.0; var nb := 6; var faits := 0; var cib: Array = []; var tenue: MeshInstance3D; var mt: Main; var vol: Array = []; var fin_t := 0.0; var ms: Array = []; const RC := .55
func zone() -> Rect2: d = [3.0, 4.0, 5.0][o.dist]; esp = 2.2; var w := maxf(4.0, n() * esp + .8); return Rect2(-w / 2, -d - 2, w, d + 4)
func prepare() -> void:
	nb = [6, 10, 15][o.nb]; rec = "%d lancers, %d m, %s" % [nb, d, ["fixe", "mobile", "tournante"][o.cible]]; var f := Forme.new()
	for i in n():
		var x := x_de(i); f.boite(Vector3(x, .01, -.3), Vector3(1.5, .02, .06), coul(i))
		for k in 7: f.bloc(Vector3(x + (k - 3) * .26, 1.35, -d - .22), Vector3(.25, 2.7, .09), Color(.66, .50, .38).darkened(.07 * (k % 3)), "bois", .01)
		f.bloc(Vector3(x + .55, .42, -.1), Vector3(.42, .06, .42), Color(.5, .34, .22), "bois"); f.cyl(Vector3(x + .55, .2, -.1), .2, .22, .4, Color(.45, .32, .22), "ecorce")
	visuel(f)
	for i in n():
		var nd := Node3D.new(); add_child(nd); nd.position = Vector3(x_de(i), 1.45, -d); f = Forme.new(); f.cyl(Vector3(0, 0, -.07), RC + .05, RC + .05, .14, Color(.52, .36, .23), "ecorce", Forme.rot(PI / 2), 30, false); f.disque(Vector3(0, 0, .001), RC + .05, Color(.86, .68, .46), "fil", Forme.rot(PI / 2), 32)
		for k in 5: var r := RC * (5 - k) / 5.0; f.anneau(Vector3(0, 0, .003), r, .007, [Color(.2, .3, .5), Color(.2, .3, .5), Color(.2, .5, .4), Color(.85, .2, .15), Color(.85, .2, .15)][k], "mat", Forme.rot(PI / 2), 36, 4)
		f.disque(Vector3(0, 0, .004), RC / 5, Color(.87, .22, .16), "mat", Forme.rot(PI / 2), 24); nd.add_child(f.noeud()); cib.append(nd); ms.append(_arme(coul(i), perso(i, "arme")))
	tenue = MeshInstance3D.new(); tenue.mesh = ms[maxi(moi, 0)]; add_child(tenue); tenue.visible = moi >= 0; tab = Tableau.new(); add_child(tab); tab.position = Vector3(-zone().size.x / 2 - .4, 1.8, -d * .8); tab.rotation.y = .7; info = "Lancers : %d" % nb; _init_score(); montre()
## manche le long de Z (poignée à l'origine, tête en -Z), tranchant vers -Y puis +Y
func _arme(c: Color, k: int) -> Mesh:
	var f := Forme.new(); var ac := Color(.80, .82, .86)
	if k == 0: f.modele("hachette", Transform3D(Basis(Vector3(-1.45, 0, 0), Vector3(0, 0, -1.45), Vector3(0, -1.45, 0)), Vector3(0, -.036, .08))); f.cyl(Vector3(0, 0, -.16), .0165, .0165, .02, c, "tissu", Forme.rot(PI / 2), 12, false)
	elif k == 1: f.bloc(Vector3(0, 0, .0), Vector3(.018, .028, .12), c, "laque", .007); f.bloc(Vector3(0, 0, -.065), Vector3(.02, .05, .012), ac, "acier", .003); f.plaque(PackedVector2Array([Vector2(-.0, .016), Vector2(.15, .014), Vector2(.22, 0), Vector2(.15, -.014), Vector2(0, -.016)]), .005, Vector3(0, 0, -.07), ac, "chrome", Forme.rot(0, PI / 2))
	else:
		var p := PackedVector2Array()
		for q in 12:
			var r := .085 if q % 2 == 0 else .032
			p.append(Vector2(cos(TAU * q / 12) * r, sin(TAU * q / 12) * r))
		f.plaque(p, .006, Vector3(0, 0, -.06), ac, "chrome", Forme.rot(0, PI / 2)); f.cyl(Vector3(0, 0, -.06), .018, .018, .009, c, "laque", Forme.rot(0, 0, PI / 2), 16)
	return f.maillage()
func maj(dt: float) -> void:
	super(dt)
	for i in cib.size():
		if o.cible == 1: cib[i].position.x = x_de(i) + sin(t * 1.2 + i) * .55
		if o.cible == 2: cib[i].rotation.z = t * .9
	for q: Dictionary in vol.duplicate():
		q.v += Vector3(0, -dec.gravite(), 0) * dt; q.p += q.v * dt; q.t += dt; q.b = (Basis(q.ax, q.w * dt) * (q.b as Basis)).orthonormalized(); q.n.global_transform = Transform3D(q.b, q.p); var c: Vector3 = cib[q.i].global_position
		if q.p.z < c.z + .22 and q.p.z > c.z - .2:
			var r := Vector2(q.p.x - c.x, q.p.y - c.y).length()
			if r < RC + .06:
				var ok: bool = q.arme == 2 or _angle(q) < 1.25; vol.erase(q)
				if ok:
					var bb := Basis(Vector3.RIGHT, 0.0) if q.arme == 1 else Forme.rot(PI / 2 - .25) if q.arme == 0 else Basis.IDENTITY; q.n.global_transform = Transform3D(bb, Vector3(q.p.x, q.p.y - (.0 if q.arme else .29), c.z + [.115, .25, .07][q.arme])); q.n.reparent(cib[q.i]); Son.ici("planter", c, 1.5)
					if q.m:
						var pt: int = [10, 6, 4, 2, 1][clampi(int(r / RC * 5), 0, 4)]
						marque(pt * (1 if o.cible == 0 else 2), Vector3(q.p.x, q.p.y + .2, c.z + .2))
						if pt == 10:
							Son.joue("bravo", .6)
				else:
					Son.ici("bois", c, 1.2)
					_tombe(q)
					if q.m:
						flotte(c + Vector3(0, .5, .2), "Elle rebondit", Color(1, .6, .4), 1)
		if q in vol and (q.p.y < .02 or q.p.z < -d - .35 or q.t > 4): vol.erase(q); Son.ici("bois", q.p, .8); _tombe(q)
func _angle(q: Dictionary) -> float: # écart entre la lame et la cible
	var b: Basis = q.b; var l := -b.z if q.arme == 1 else (-b.z - b.y).normalized(); return acos(clampf(l.dot((q.v as Vector3).normalized()), -1, 1))
func _tombe(q: Dictionary) -> void: var w := create_tween(); w.tween_property(q.n, "global_position", Vector3(q.p.x, .03, q.p.z + .5), .35); w.tween_interval(1); w.tween_callback(q.n.queue_free)
func joue(dt: float) -> void:
	if mt == null:
		tenue.global_position = Vector3(x_de(moi) + .55, .62 + sin(t * 2) * .015, -.1); tenue.rotation = Vector3(PI / 2 - .3, t * .6, 0); tenue.visible = faits < nb
		for m: Main in app.mains:
			if m.prend() and faits < nb and not app.ui_ouverte:
				mt = m
				m.tient = true
				m.vibre(.5, .05)
				Son.ici("clic", m.global_position, .5)
				break
	else:
		tenue.global_transform = mt.global_transform
		if mt.lache():
			var v := mt.elan(Vector3(0, 0, -.16)) * gain()
			var w := mt.rotation_elan()
			mt.tient = false
			var m := mt
			mt = null
			if v.length() < 1.2:
				return
			faits += 1; m.vibre(.8, .06); Son.ici("lancer", tenue.global_position, 1); var ax := Vector3.LEFT; var tv := (tenue.global_position.z + d) / maxf(-v.z, .8); var vit := maxf(w.length(), 6.0) * .8
			var q := {"i": moi, "p": tenue.global_position, "b": tenue.global_basis, "v": v, "ax": ax, "w": vit, "t": 0.0, "m": true, "arme": perso(moi, "arme")}
			if v.z < -.8:
				q.w = _cale(q, tv)
			_vole(q); envoie("h", [q.p, q.b.get_rotation_quaternion(), q.v, q.w]); info = "Lancers : %d" % (nb - faits); montre()
	if faits >= nb and vol.is_empty():
		fin_t += dt
		if fin_t > 1.2:
			fin_moi()
func _cale(q: Dictionary, tv: float) -> float: # aide : choisit la rotation la plus proche qui amène la lame devant
	var best: float = q.w; var be := 9.0
	for k in 60:
		var w: float = q.w * (.6 + k * .018); var r := {"b": (Basis(q.ax, w * tv) * (q.b as Basis)), "v": q.v + Vector3(0, -dec.gravite() * tv, 0), "arme": q.arme}; var e := _angle(r) + absf(k * .018 - .4) * 1.1
		if e < be: be = e; best = w
	return best
func _vole(q: Dictionary) -> void: var n2 := MeshInstance3D.new(); n2.mesh = ms[q.i]; add_child(n2); q["n"] = n2; vol.append(q)
func recu(de: int, ty: String, x: Variant) -> void:
	if ty == "h" and x is Array and x.size() == 4 and x[0] is Vector3 and x[1] is Quaternion and x[2] is Vector3 and x[3] is float: _vole({"i": de, "p": x[0], "b": Basis(x[1].normalized()), "v": x[2], "ax": Vector3.LEFT, "w": x[3], "t": 0.0, "m": false, "arme": perso(de, "arme")})
	super(de, ty, x)
# ---------- écran plat
func plat() -> Dictionary: return {"m": "lance", "pitch": -.02, "fov": 50.0, "suit": .10}
func vise_point(pl: Plat) -> Vector3: return pl.sur_plan(Plane(Vector3.BACK, cib[moi].global_position.z + .05))
func jet(p: Vector3, c: Vector3, f: float) -> Vector3: return tendu(p, c, 7.0, dec.gravite()) * (1 + (f - 1) * .7)
func jet_w() -> Vector3: return Vector3(-14, 0, 0)
