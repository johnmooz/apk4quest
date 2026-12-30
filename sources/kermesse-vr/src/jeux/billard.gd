extends Jeu
const H := .80; var A := 2.1; var B := 1.05; const R0b := .0286; var rp := .062; var ZC := -1.7; var bl: Array = []; var courant := -1; var ph := ""; var queue: MeshInstance3D; var fil: MeshInstance3D; var fantome: MeshInstance3D; var m_im: ImmediateMesh; var verrou := false; var dirq := Vector2(0, -1); var h0 := Vector3.ZERO; var tire_max := 0.0; var t_ph := 0.0; var t_env := 0.0; var pts: Array = []; var grp: Array = [-1, -1, -1, -1]; var prem := -1; var tombees: Array = []; var bandes := 0; var touches: Array = []; var fr := false; var casse := true; var cibl: Array = []; var offs := 0.0; var ov := 0.0; var tour_ok := true; var coups := 0
const CB := [Color(.97, .95, .90), Color(.97, .76, .12), Color(.12, .28, .70), Color(.85, .15, .12), Color(.42, .18, .55), Color(.95, .45, .10), Color(.10, .45, .25), Color(.50, .12, .12), Color(.08, .08, .09)]
func zone() -> Rect2: A = [1.8, 2.1, 2.54][o.taille]; B = A / 2; ZC = -A / 2 - .75; return Rect2(-B / 2 - 1.8, ZC - A / 2 - 1.6, B + 3.6, A + 3.9)
func place(i: int) -> Vector3: return Vector3((i - (n() - 1) * .5) * .9, 0, .45)
func w3(p: Vector2, h := 0.0) -> Vector3: return Vector3(p.x, H + h, p.y + ZC)
func prepare() -> void:
	fr = o.mode == 1
	for i in n():
		pts.append(0)
	var f := Forme.new(); var bois := Color(.36, .18, .10); var tp := [Color(.06, .42, .24), Color(.08, .28, .58), Color(.55, .10, .12), Color(.32, .14, .46)][o.tapis] as Color; f.pousse(Forme.pl(Vector3(0, 0, ZC))); f.boite(Vector3(0, H - .02, 0), Vector3(B + .1, .04, A + .1), tp, "feutre")
	var poches := _poches(); var cz := .05
	for s: float in [-1.0, 1.0]:
		var l := B if fr else B - .13; f.bloc(Vector3(0, H + .018, s * (A / 2 + cz / 2)), Vector3(l, .036, cz), tp.lightened(.08), "feutre", .008); f.bloc(Vector3(0, H + .008, s * (A / 2 + cz + .055)), Vector3(B + .32, .07, .11), bois, "vernis", .014)
		if fr: f.bloc(Vector3(s * (B / 2 + cz / 2), H + .018, 0), Vector3(cz, .036, A), tp.lightened(.08), "feutre", .008)
		else:
			for q: float in [-1.0, 1.0]:
				f.bloc(Vector3(s * (B / 2 + cz / 2), H + .018, q * (A / 4 + .0)), Vector3(cz, .036, A / 2 - .13), tp.lightened(.08), "feutre", .008)
		f.bloc(Vector3(s * (B / 2 + cz + .055), H + .008, 0), Vector3(.11, .07, A + .12), bois, "vernis", .014); f.bloc(Vector3(s * (B / 2 + .02), H - .13, 0), Vector3(.05, .20, A + .05), bois.darkened(.2), "vernis", .01); f.bloc(Vector3(0, H - .13, s * (A / 2 + .02)), Vector3(B + .05, .20, .05), bois.darkened(.2), "vernis", .01)
		for q: float in [-1.0, 1.0]: f.tour([Vector2(.05, 0), Vector2(.06, .05), Vector2(.04, .12), Vector2(.07, .38), Vector2(.075, .60)], Vector3(s * (B / 2 - .1), 0, q * (A / 2 - .12)), bois, "vernis", 14)
		for k: int in [-3, -2, -1, 1, 2, 3]: f.disque(Vector3(s * (B / 2 + cz + .055), H + .0436, k * A / 8), .007, Color(.95, .93, .85), "laque", Basis.IDENTITY, 8)
	if not fr:
		for q: Vector2 in poches:
			f.disque(Vector3(q.x, H + .0009, q.y), rp * .86, Color(.01, .01, .01), "lum", Basis.IDENTITY, 22)
			f.anneau(Vector3(q.x, H + .042, q.y), rp * .9, .009, Color(.75, .6, .3), "or", Basis.IDENTITY, 22, 5)
	f.disque(Vector3(0, H + .001, A / 4), .008, Color(1, 1, 1), "mat", Basis.IDENTITY, 10); f.retire(); visuel(f)
	var nbb := 3 if fr else 16
	for k in nbb: var m := _boule(k); bl.append({"p": Vector2.ZERO, "v": Vector2.ZERO, "on": true, "n": m, "k": k}); cibl.append(Vector2.ZERO)
	_range(); queue = MeshInstance3D.new(); f = Forme.new(); var c := coul(maxi(moi, 0)); f.cyl(Vector3(0, 0, .55), .0052, .0095, 1.1, Color(.90, .76, .52), "vernis", Forme.rot(PI / 2), 12); f.cyl(Vector3(0, 0, 1.25), .0096, .014, .30, c, "laque", Forme.rot(PI / 2), 12); f.cyl(Vector3(0, 0, 1.10), .0098, .0098, .012, Color(.95, .93, .85), "laque", Forme.rot(PI / 2), 12); f.cyl(Vector3(0, 0, .006), .0052, .0052, .014, Color(.2, .4, .7), "mat", Forme.rot(PI / 2), 10); queue.mesh = f.maillage(); add_child(queue); queue.visible = false
	fil = MeshInstance3D.new(); m_im = ImmediateMesh.new(); fil.mesh = m_im; fil.material_override = Mat.couleur(Color(1, .95, .8, .7), "voile"); fil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(fil); tab = Tableau.new(1.4, .9); add_child(tab); tab.position = Vector3(-B / 2 - 1.4, 1.7, ZC - A * .5 - .6); tab.rotation.y = .5; affiche()
func _poches() -> Array: var e := .012; return [Vector2(-B / 2 - e, -A / 2 - e), Vector2(B / 2 + e, -A / 2 - e), Vector2(-B / 2 - e, A / 2 + e), Vector2(B / 2 + e, A / 2 + e), Vector2(-B / 2 - .03, 0), Vector2(B / 2 + .03, 0)]
func _boule(k: int) -> Node3D:
	var f := Forme.new(); var c: Color = [CB[0], CB[1], CB[3]][k] if fr else (CB[k] if k < 9 else CB[0]); f.sphere(Vector3.ZERO, R0b, c, "laque", 22)
	if not fr and k > 8:
		var l := []
		for q in 9:
			var a := lerpf(-.62, .62, q / 8.0)
			l.append(Vector2(cos(a), sin(a)) * R0b * 1.004)
		f.tour(l, Vector3.ZERO, CB[k - 8], "laque", 22)
	var nd := Node3D.new(); nd.add_child(f.noeud())
	if not fr and k > 0:
		for s: float in [-1.0, 1.0]: f = Forme.new(); f.disque(Vector3(0, 0, 0), .011, CB[0], "laque", Forme.rot(PI / 2 * s), 14); var m := f.noeud(false); m.position = Vector3(0, 0, s * R0b * .985); nd.add_child(m); var la := Label3D.new(); la.text = str(k); la.font = app.f_gras; la.font_size = 48; la.outline_size = 0; la.pixel_size = .00027; la.modulate = Color(.05, .05, .05); la.position = Vector3(0, 0, s * (R0b * .985 + .0006)); la.rotation.y = 0.0 if s > 0 else PI; nd.add_child(la)
	add_child(nd); return nd
func _range() -> void:
	bl[0].p = Vector2(0, A / 4)
	if fr:
		bl[1].p = Vector2(-.15, A / 4 + .02)
		bl[2].p = Vector2(0, -A / 4)
	else:
		var od := [1, 9, 2, 10, 8, 3, 11, 4, 12, 5, 13, 6, 14, 7, 15]
		var i := 0
		for r in 5:
			for k in r + 1:
				bl[od[i]].p = Vector2((k - r * .5) * R0b * 2.03, -A / 4 - r * R0b * 1.76)
				i += 1
	for q: Dictionary in bl: q.v = Vector2.ZERO; q.on = true
	for k in bl.size(): cibl[k] = bl[k].p
	_pose(0)
func _pose(dt: float) -> void:
	for q: Dictionary in bl:
		var np := w3(q.p, R0b); var d: Vector3 = np - q.n.position; q.n.visible = q.on; q.n.position = np
		if d.length() > .0004 and d.length() < .3: q.n.rotate(Vector3(d.z, 0, -d.x).normalized(), d.length() / R0b)
func demarre() -> void: _tour(0)
func affiche() -> void:
	var l := []
	for i in n():
		var s := "%d" % pts[i]
		if not fr:
			s = "pleines" if grp[_eq(i)] == 0 else "rayées" if grp[_eq(i)] == 1 else ""
			if grp[_eq(i)] >= 0:
				s += "  %d" % _reste(grp[_eq(i)])
		l.append([j[i].nom, s])
	tab.met("Billard", l, "Touche les deux autres boules. Premier à 10." if fr else ("Coups : %d" % coups if n() == 1 else "Empoche ta série, puis la noire"), courant)
func _eq(i: int) -> int: return i % 2
func _reste(g: int) -> int:
	var s := 0
	for q: Dictionary in bl:
		if q.on and ((g == 0 and q.k > 0 and q.k < 8) or (g == 1 and q.k > 8)):
			s += 1
	return s
func _blanche() -> int: return (_eq(courant) if fr else 0)
func _tour(i: int) -> void:
	courant = i; ph = "vise"; t_ph = 0; verrou = false; prem = -1; tombees = []; bandes = 0; touches = []; offs = 0; affiche()
	if i == moi: dit("À toi, %s !" % j[i].nom, "", 1.3); Son.joue("bip2", .4); _derriere(Vector2.ZERO)
	elif n() > 1: dit("Au tour de %s" % j[i].nom, "", 1.1)
func _derriere(cible: Vector2) -> void: var c: Vector2 = bl[_blanche()].p; var d := (cible - c).normalized() if cible.distance_to(c) > .1 else Vector2(0, -1); dirq = d; var p := c - d * .74; app.placer(Vector3(p.x, 0, p.y + ZC), atan2(-d.x, -d.y), true)
func maj(dt: float) -> void:
	if not lance or fini: return
	t_ph += dt; queue.visible = ph == "vise" and courant == moi and not app.ui_ouverte; m_im.clear_surfaces()
	if ph == "vise":
		if courant == moi: _vise(dt)
		elif j[courant].ordi and hote():
			app.pose_bot(courant, w3(bl[_blanche()].p - dirq * .9) * Vector3(1, 0, 1), atan2(-dirq.x, -dirq.y))
			if t_ph > 1.6:
				_ia()
		elif t_ph > 60 and hote() and not j[courant].ordi: j[courant].ordi = true
	elif ph == "roule":
		if a_moi(courant):
			var bouge := false
			for s in 10:
				bouge = _pas(dt / 10) or bouge
			t_env += dt
			if t_env > .07 and app.reseau:
				t_env = 0
				envoie("b", bl.map(func(q: Dictionary) -> Vector2: return q.p if q.on else Vector2(99, 0)))
			if not bouge and t_ph > .3: var d := {"b": bl.map(func(q: Dictionary) -> Vector2: return q.p if q.on else Vector2(99, 0)), "pr": prem, "to": tombees, "ba": bandes, "tu": touches}; envoie("fin", d); _juge(d)
		else:
			for k in bl.size():
				if bl[k].on:
					bl[k].p = (bl[k].p as Vector2).lerp(cibl[k], 1 - exp(-dt * 14))
	_pose(dt)
func _vise(dt: float) -> void:
	if app.plat: _vise_ecran(dt); return
	var m: Main = app.main_forte(); var c: Vector2 = bl[_blanche()].p; var h := Vector2(m.global_position.x, m.global_position.z - ZC); var sx: float = app.mains[1].stick.x
	if not verrou:
		if absf(sx) > .25: var cp: Vector3 = app.pos_joueur(); var o2 := Vector3(c.x, 0, c.y + ZC); app.rig.global_transform = Transform3D(Basis.IDENTITY, o2) * Transform3D(Basis(Vector3.UP, sx * dt * 1.3), Vector3.ZERO) * Transform3D(Basis.IDENTITY, -o2) * app.rig.global_transform
		var d := c - h
		if d.length() > .08:
			var u := d.normalized()
			dirq = dirq.slerp(u, 1 - exp(-dt * 9)) if dirq.dot(u) > -.9 else u
		if m.gp and not app.ui_ouverte: verrou = true; h0 = m.global_position; offs = 0; tire_max = 0; m.vibre(.3, .03)
	else:
		var s := Vector2(m.global_position.x - h0.x, m.global_position.z - h0.z).dot(dirq); var av := offs; offs = clampf(s, -.45, .2); ov = lerpf(ov, (offs - av) / maxf(dt, .001), .5); tire_max = minf(tire_max, offs)
		if offs > .045 and ov > .08 and tire_max < -.015: m.vibre(.9, .06); _tape(dirq, clampf(ov * 1.9, .25, 6.5)); return
		if not m.gt: verrou = false; offs = 0
	var tip := c - dirq * (R0b + .045 - offs); var bz := Vector3(-dirq.x, .10, -dirq.y).normalized(); var bx := Vector3.UP.cross(bz).normalized(); queue.global_transform = Transform3D(Basis(bx, bz.cross(bx), bz), w3(tip, R0b + .002)); _lignes(c)
func _lignes(c: Vector2) -> void:
	if o.aide == 2: return
	var d := dirq; var best := 9.0; var hit := -1
	for q: Dictionary in bl:
		if not q.on or q.k == _blanche(): continue
		var r: Vector2 = q.p - c
		var b := r.dot(d)
		if b <= 0:
			continue
		var e := r.length_squared() - b * b
		var rr := 4 * R0b * R0b
		if e < rr:
			var t2 := b - sqrt(rr - e)
			if t2 < best:
				best = t2
				hit = q.k
	var tb := 9.0
	if d.x != 0:
		tb = minf(tb, ((B / 2 - R0b) * signf(d.x) - c.x) / d.x)
	if d.y != 0: tb = minf(tb, ((A / 2 - R0b) * signf(d.y) - c.y) / d.y)
	var l := minf(best, tb)
	if o.aide == 1:
		l = minf(l, .4)
	m_im.surface_begin(Mesh.PRIMITIVE_TRIANGLES); _bande(c + d * R0b * 1.5, c + d * l, .0025)
	if l == best and hit >= 0:
		var g := c + d * best
		for k in 20:
			_bande(g + Vector2.from_angle(TAU * k / 20) * R0b, g + Vector2.from_angle(TAU * (k + 1) / 20) * R0b, .0014)
		var u: Vector2 = (bl[hit].p - g).normalized(); _bande(bl[hit].p, bl[hit].p + u * .28, .0025)
	m_im.surface_end()
func _bande(a: Vector2, b: Vector2, e: float) -> void:
	var w := (b - a).orthogonal().normalized() * e
	for p: Vector2 in [a - w, b - w, b + w, a - w, b + w, a + w]:
		m_im.surface_add_vertex(w3(p, .004))
func _tape(d: Vector2, v: float) -> void: bl[_blanche()].v = d * v; ph = "roule"; t_ph = 0; coups += 1; Son.ici("billard", w3(bl[_blanche()].p), clampf(v * .3, .3, 1.2)); envoie("tape", [d, v])
func _pas(h: float) -> bool:
	var bouge := false; var bi := _blanche()
	for q: Dictionary in bl:
		if not q.on: continue
		var s: float = q.v.length()
		if s < .012:
			q.v = Vector2.ZERO
			continue
		bouge = true; q.v -= q.v / s * minf(s, (.16 + s * .10) * h * (1.0 if dec.id != "lune" else .7)); q.p += q.v * h; var pris := false
		if not fr:
			for z: Vector2 in _poches():
				if q.p.distance_to(z) < rp * .92:
					pris = true
		if pris: q.on = false; q.v = Vector2.ZERO; tombees.append(q.k); Son.ici("poche", w3(q.p), 1); continue
		var pp := fr
		if not fr:
			pp = true
			for z: Vector2 in _poches():
				if q.p.distance_to(z) < rp * 1.25:
					pp = false
		if pp:
			if absf(q.p.x) > B / 2 - R0b: q.p.x = clampf(q.p.x, -B / 2 + R0b, B / 2 - R0b); q.v.x *= -.78; q.v.y *= .97; bandes += 1; Son.ici("bande", w3(q.p), clampf(s * .4, .05, .8))
			if absf(q.p.y) > A / 2 - R0b: q.p.y = clampf(q.p.y, -A / 2 + R0b, A / 2 - R0b); q.v.y *= -.78; q.v.x *= .97; bandes += 1; Son.ici("bande", w3(q.p), clampf(s * .4, .05, .8))
	for a in bl.size():
		if not bl[a].on: continue
		for b in range(a + 1, bl.size()):
			if not bl[b].on: continue
			var d: Vector2 = bl[b].p - bl[a].p; var l := d.length()
			if l < 2 * R0b and l > 1e-6:
				var u := d / l; var e := (2 * R0b - l) / 2 + 1e-5; bl[a].p -= u * e; bl[b].p += u * e; var vn: float = (bl[a].v - bl[b].v).dot(u)
				if vn > 0:
					var im := vn * .97
					bl[a].v -= u * im
					bl[b].v += u * im
					Son.ici("billard", w3(bl[a].p), clampf(vn * .35, .03, 1.1), 1, .012)
					bouge = true
					if a == bi or b == bi:
						var au := b if a == bi else a
						if prem < 0:
							prem = au
						if not au in touches: touches.append(au)
	return bouge
func _juge(d: Dictionary) -> void:
	ph = "calme"
	for k in bl.size():
		var p: Vector2 = d.b[k]
		bl[k].on = p.x < 50
		bl[k].v = Vector2.ZERO
		if bl[k].on:
			bl[k].p = p
	var to: Array = d.to; var i := courant; var garde_t := false; var tx := ""
	if fr:
		var ok: bool = d.tu.size() >= 2
		if ok:
			pts[i] += 1
			garde_t = true
			tx = "Carambole ! +1"
			Son.joue("piece")
		affiche()
		if tx != "":
			dit(tx, "", 1.2)
		if n() == 1:
			if coups >= 20:
				termine(pts, false, "points", "Français, 20 coups")
				return
		elif pts[i] >= 10: termine(pts); return
	else:
		var e := _eq(i)
		var gg: int = grp[e]
		var pr: int = d.pr
		var faute: bool = 0 in to or pr < 0
		if gg >= 0 and pr > 0 and n() > 1:
			var fin8 := _reste(gg) + to.filter(func(k: int) -> bool: return k != 0 and k != 8 and (0 if k < 8 else 1) == gg).size() == 0
			if not fin8 and (pr == 8 or (0 if pr < 8 else 1) != gg):
				faute = true
		var bonnes: Array = to.filter(func(k: int) -> bool: return k != 0 and k != 8)
		if 8 in to:
			var ok := (gg >= 0 and _reste(gg) == 0 and not faute) if n() > 1 else _reste(0) + _reste(1) == 0
			if n() == 1: termine([coups] if ok else [99], true, "coups", "Huit boules, seul"); return
			var r := []
			for k in n():
				r.append(1 if (_eq(k) == e) == ok else 0)
			dit("La noire est tombée", "Bien joué" if ok else "Trop tôt : partie perdue", 2); termine(r, false, "manche"); return
		if gg < 0 and bonnes.size() and not faute: grp[e] = 0 if bonnes[0] < 8 else 1; grp[1 - e] = 1 - grp[e]; gg = grp[e]; tx = "%s joue les %s" % [j[i].nom, "pleines" if gg == 0 else "rayées"]
		garde_t = not faute and bonnes.any(func(k: int) -> bool: return (0 if k < 8 else 1) == gg)
		if 0 in to:
			bl[0].on = true
			bl[0].p = Vector2(0, A / 4)
			for t2 in 30:
				if bl.any(func(q: Dictionary) -> bool: return q.k > 0 and q.on and q.p.distance_to(bl[0].p) < R0b * 2.1):
					bl[0].p.x += R0b * .8 if t2 < 12 else -R0b * 1.7
		if faute: tx = "Faute" if n() > 1 or 0 in to else ""; Son.joue("erreur", .5)
		if tx != "": dit(tx, "", 1.3)
	for k in bl.size(): cibl[k] = bl[k].p
	var s := i if garde_t else (i + 1) % n(); get_tree().create_timer(1.1, false).timeout.connect(func() -> void: if not fini: _tour(s))
func _ia() -> void:
	var bi := _blanche(); var c: Vector2 = bl[bi].p; var nv := mini(o.niv, 2); var best := -1.0; var bd := Vector2.ZERO; var bv := 2.0; var gg: int = grp[_eq(courant)]
	if fr: var a := 1 - bi; var q: Vector2 = bl[a].p; var r: Vector2 = bl[2].p; var u := (q - c).normalized(); var s := signf(u.cross(r - q)); bd = (q + u.orthogonal() * s * R0b * -1.0 - c).normalized(); bv = 2.4; best = 1
	else:
		for q: Dictionary in bl:
			if not q.on or q.k == 0: continue
			if gg >= 0:
				if _reste(gg) > 0:
					if q.k == 8 or (0 if q.k < 8 else 1) != gg:
						continue
				elif q.k != 8: continue
			elif q.k == 8: continue
			for z: Vector2 in _poches():
				var u: Vector2 = (z - q.p).normalized()
				var g: Vector2 = q.p - u * 2 * R0b
				var d := (g - c).normalized()
				var ca := d.dot(u)
				if ca < .25:
					continue
				if not _libre(c, g, [0, q.k]) or not _libre(q.p, z, [0, q.k]): continue
				var sc2: float = ca / (1 + g.distance_to(c) * .4 + z.distance_to(q.p) * .8)
				if sc2 > best:
					best = sc2
					bd = d
					bv = clampf(1.0 + (g.distance_to(c) + z.distance_to(q.p) / ca) * .75, 1.2, 4.2)
		if best < 0:
			var l := bl.filter(func(q: Dictionary) -> bool: return q.on and q.k > 0 and (gg < 0 or _reste(gg) == 0 or (q.k != 8 and (0 if q.k < 8 else 1) == gg)))
			if l.size():
				bd = (l[randi() % l.size()].p - c).normalized()
			else: bd = Vector2(0, -1)
			bv = 2.5
		if coups == 0: bd = Vector2(randfn(0, .01), -1).normalized(); bv = 5.5
	dirq = bd.rotated(randfn(0, deg_to_rad([1.7, .7, .22][nv]))); _tape(dirq, bv)
func _libre(a: Vector2, b: Vector2, sauf: Array) -> bool:
	for q: Dictionary in bl:
		if q.on and not q.k in sauf and Geometry2D.get_closest_point_to_segment(q.p, a, b).distance_to(q.p) < R0b * 1.95:
			return false
	return true
func recu(_de: int, ty: String, d: Variant) -> void:
	match ty:
		"tape":
			if d is Array:
				ph = "roule"
				t_ph = 0
				coups += 1
				Son.ici("billard", w3(bl[_blanche()].p), .8)
		"b", "fin":
			var l: Variant = d.get("b") if d is Dictionary else d
			if l is Array and l.size() == bl.size():
				for k in l.size():
					if not l[k] is Vector2: continue
					if l[k].x < 50: cibl[k] = l[k]
					elif bl[k].on: bl[k].on = false; Son.ici("poche", w3(bl[k].p), 1)
			if ty == "fin" and d is Dictionary: _juge(d)
func parti(i: int) -> void: j[i].ordi = true
# ---------- écran plat
var dir0 := Vector2(0, -1); var tour_v := -1
func plat() -> Dictionary: return {"m": "lance", "pitch": -.62, "fov": 48.0, "suit": .0, "repere": false, "libre": true}
func main_plat(pl: Plat, dt: float) -> void:
	if courant < 0: return
	if tour_v != offs_t(): tour_v = offs_t(); dir0 = dirq if courant == moi else Vector2(0, -1)
	if ph == "vise" and courant == moi and not pl.tir_d:
		dir0 = dir0.rotated(pl.axe.x * dt * 1.4)
		if pl.clic2: dir0 = dir0.slerp(dirq, 1 - exp(-dt * 5)) if dir0.dot(dirq) > -.95 else dirq
	var c := Vector2.ZERO if ph != "vise" or courant != moi else (bl[_blanche()].p as Vector2) * .55; var d := dir0 if courant == moi else Vector2(0, -1); pl.prof["abs"] = w3(c - d * 1.35) + Vector3(0, 1.05, 0); pl.prof["yaw"] = atan2(-d.x, -d.y)
func offs_t() -> int: return courant * 1000 + coups
func _vise_ecran(dt: float) -> void:
	var pl: Plat = app.plat; var c: Vector2 = bl[_blanche()].p; var q := pl.sur_plan(Plane(Vector3.UP, w3(c, R0b).y)); var h := Vector2(q.x, q.z - ZC) - c
	if h.length() > .05 and not pl.tir_d: dirq = h.normalized()
	var ok := pl.jauge(dt, .8); var a := pl.anim_l if pl.tir_d else 0.0
	if ok: _tape(dirq, .35 + pow(pl.charge, 1.5) * 5.8); return
	var tip := c - dirq * (R0b + .03 + a * .30); var bz := Vector3(-dirq.x, .10, -dirq.y).normalized(); var bx := Vector3.UP.cross(bz).normalized(); queue.global_transform = Transform3D(Basis(bx, bz.cross(bx), bz), w3(tip, R0b + .002)); _lignes(c)
