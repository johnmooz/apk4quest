extends JeuTours
const ZQ := -15.0; const W := 1.05; var q: Array[RigidBody3D] = []; var bo: Array = []; var fr: Array = []; var nt := 5; var deb := []; var sc: Array = []; var rb := .108; var son_r: AudioStreamPlayer3D; var ramasse := false
func zone() -> Rect2: return Rect2(-3, ZQ - 2.8, 6, 21)
func place(i: int) -> Vector3: return Vector3(0, 0, .55) if i == courant or n() == 1 or courant < 0 and i == 0 else Vector3(-1.35 - (i % 3) * .75, 0, 1.0 + (i / 3) * .9)
func _pq(k: int) -> Vector3:
	var r := 0
	var c := k
	while c > r:
		c -= r + 1
		r += 1
	return Vector3((c - r * .5) * .305, .19, ZQ - r * .264)
func prepare() -> void:
	nt = [3, 5, 10][o.tours]; var f := Forme.new(); var bl := Color(1, .84, .62); var zb := ZQ - 1.6; var zc := (-.0 + zb) / 2
	for k in 8: f.quad(Vector3(-W / 2, .03, lerpf(0, zb, (k + 1) / 8.0)), Vector3(W / 2, .03, lerpf(0, zb, (k + 1) / 8.0)), Vector3(W / 2, .03, lerpf(0, zb, k / 8.0)), Vector3(-W / 2, .03, lerpf(0, zb, k / 8.0)), bl, "lattes")
	f.quad(Vector3(-2.4, .03, .0), Vector3(1.6, .03, .0), Vector3(1.6, .03, 3), Vector3(-2.4, .03, 3), bl.darkened(.14), "lattes"); f.boite(Vector3(0, .0305, -.02), Vector3(W, .002, .03), Color(.15, .1, .1), "mat")
	for k in 7: var x := (k - 3) * .16; var z := -4.2 - (3 - absf(k - 3)) * .28; f.pousse(Forme.pl(Vector3(x, .0315, z))); f.tri(Vector3(0, 0, -.13), Vector3(.035, 0, .05), Vector3(-.035, 0, .05), Color(.35, .18, .12), "mat"); f.retire()
	for s: float in [-1.0, 1.0]:
		f.quad(Vector3(s * (W / 2 + .13) - .13, .004, zb), Vector3(s * (W / 2 + .13) + .13, .004, zb), Vector3(s * (W / 2 + .13) + .13, .004, 0), Vector3(s * (W / 2 + .13) - .13, .004, 0), Color(.16, .16, .19), "plastique"); f.bloc(Vector3(s * (W / 2 + .32), .06, zc), Vector3(.12, .12, -zb), Color(.36, .20, .14), "vernis", .01); f.bloc(Vector3(s * (W / 2 + .38), .75, ZQ - .5), Vector3(.12, 1.5, 2.2), Color(.18, .30, .34), "laque", .02); fixe(Vector3(s * (W / 2 + .32), .1, zc), Vector3(.12, .24, -zb), .3, .2); fixe(Vector3(s * (W / 2 + .38), .75, ZQ - .5), Vector3(.12, 1.5, 2.2), .4, .3)
		if o.bar == 1: f.baton(Vector3(s * (W / 2 + .03), .13, -.4), Vector3(s * (W / 2 + .03), .13, ZQ + .6), .03, Color(.95, .7, .2), "plastique", 8); fixe(Vector3(s * (W / 2 + .05), .14, (ZQ + .2) / 2), Vector3(.06, .22, -ZQ - .8), .05, .5)
	f.bloc(Vector3(0, 1.45, ZQ - .1), Vector3(W + .9, .75, .12), Color(.12, .10, .20), "laque", .02); f.image(Vector3(-W / 2 - .40, 1.79, ZQ - .037), Vector3(W / 2 + .40, 1.79, ZQ - .037), Vector3(W / 2 + .40, 1.11, ZQ - .037), Vector3(-W / 2 - .40, 1.11, ZQ - .037), "lum_t_fronton1", Rect2(0, .22, 1, .45)); f.boite(Vector3(0, .75, zb - .05), Vector3(W + .8, 1.5, .1), Color(.07, .07, .09), "tissu"); fixe(Vector3(0, .75, zb - .1), Vector3(W + .8, 1.5, .1), .9, 0)
	for s: float in [-1.0, 1.0]: f.baton(Vector3(s * (W / 2 + .41), .05, ZQ + .62), Vector3(s * (W / 2 + .41), 1.5, ZQ + .62), .02, Color(.3, .95, 1) if s > 0 else Color(1, .35, .75), "lum", 8); f.baton(Vector3(s * (W / 2 + .265), .05, .0), Vector3(s * (W / 2 + .265), .05, ZQ), .008, Color(.3, .95, 1) if s > 0 else Color(1, .35, .75), "lum", 6)
	# rampe de retour des boules
	f.bloc(Vector3(1.15, .35, .9), Vector3(.5, .55, 1.3), Color(.20, .22, .26), "laque", .04)
	for s: float in [-.13, .13]:
		f.baton(Vector3(1.15 + s, .67, .35), Vector3(1.15 + s, .67, 1.45), .02, Color(.85, .85, .88), "chrome", 8)
	visuel(f); fixe(Vector3(0, -.47, zc), Vector3(W, 1, -zb), .07, .05, Basis.IDENTITY); fixe(Vector3(-.4, -.47, 1.5), Vector3(4, 1, 3), .5, .05)
	for k in 10:
		f = Forme.new()
		var pf := []
		for z: Array in [[0, -.19], [.026, -.19], [.030, -.182], [.045, -.13], [.0595, -.075], [.0605, -.062], [.055, -.01], [.036, .05], [.0245, .095], [.0235, .112], [.028, .135], [.0322, .158], [.029, .177], [.016, .188], [0, .19]]:
			pf.append(Vector2(z[0], z[1]))
		f.tour(pf, Vector3.ZERO, Color(.97, .96, .93), "laque", 18)
		for y: float in [.084, .103]:
			f.cyl(Vector3(0, y, 0), .0275 if y < .1 else .0255, .0265 if y < .1 else .0252, .009, Color(.85, .15, .12), "laque", Basis.IDENTITY, 18, false)
		var c1 := CylinderShape3D.new(); c1.radius = .030; c1.height = .06; var c2 := SphereShape3D.new(); c2.radius = .0602; var c3 := CapsuleShape3D.new(); c3.radius = .027; c3.height = .26
		var b := corps(f.maillage(), [[c1, Transform3D(Basis.IDENTITY, Vector3(0, -.16, 0))], [c2, Transform3D(Basis.IDENTITY, Vector3(0, -.068, 0))], [c3, Transform3D(Basis.IDENTITY, Vector3(0, .06, 0))]], 1.5, .45, .35, .05, .5); b.center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM; b.center_of_mass = Vector3(0, -.045, 0); bruit(b, "bois", "quille", .8); piece(b); q.append(b); deb.append(false); pose(b, Transform3D(Basis.IDENTITY, _pq(k) + Vector3(0, .031, 0)))
	for i in n():
		f = Forme.new(); var c := coul(i); var mo := perso(i, "motif"); f.globe(Vector3.ZERO, rb, c.lightened(.12), "b_marbre", 30) if mo != 2 else f.sphere(Vector3.ZERO, rb, c, "laque", 28)
		if mo == 2:
			for z in (26 if mo == 1 else 40):
				var v := Vector3(sin(z * 2.4) * cos(z * 1.3), cos(z * 2.4), sin(z * 2.4) * sin(z * 1.3)).normalized()
				f.sphere(v * rb * .93, rb * (.12 + .08 * (z % 3) if mo == 1 else .085), c.lightened(.35) if z % 2 else c.darkened(.35), "laque", 7) if mo == 1 else f.sphere(v * rb * .945, rb * .085, Color(1, .95, .7), "laque", 5)
		for z in 3: f.cyl(Vector3([-.018, .018, 0][z], rb - .003, [0.0, 0.0, .042][z]), .0115, .0115, .008, Color(.05, .05, .05), "mat", Basis.IDENTITY, 10)
		var s := SphereShape3D.new(); s.radius = rb; var b := corps(f.maillage(), [s], [4.0, 5.5, 7.2][perso(i, "poids")], .6, .05, .0, .02); bruit(b, "sol", "quille", .8); piece(b); bo.append(b); fr.append([]); sc.append(0); pose(b, _rang(i))
	son_r = AudioStreamPlayer3D.new(); var fl: AudioStream = load("res://son/roule.ogg"); fl.loop = true; son_r.stream = fl; son_r.unit_size = 4; son_r.volume_db = -80; add_child(son_r)
	tab = Tableau.new(2.2, .95, false); add_child(tab); tab.position = Vector3(-1.9, 1.75, -3.2); tab.rotation.y = .42; affiche()
func _rang(i: int) -> Transform3D: return Transform3D(Basis.IDENTITY, Vector3(1.15, .78, 1.38 - i * .22))
func demarre() -> void: attend(.4, func() -> void: commence(0))
func projectile(i: int) -> RigidBody3D: return bo[i]
func presente(_i: int) -> Transform3D: return Transform3D(Basis.IDENTITY, Vector3(.36, .95, .05))
func commence(i: int) -> void:
	var av := courant; super(i)
	if av >= 0 and av != i and moi >= 0 and i != moi and not j[i].ordi: app.placer(place(moi), 0, true)
	for k in n():
		if j[k].ordi:
			app.pose_bot(k, Vector3(-1.1, 0, .7 + k * .5))
func prise_a(_m: Main) -> void: prise = Vector3(0, -.02, -.05); prise_b = Basis.IDENTITY
func physique() -> Array:
	var l := []
	for k in 10:
		if not deb[k]:
			l.append(q[k])
	l.append(proj); return l
func regle_lancer(v: Vector3, w: Vector3) -> Array:
	v = v * 1.25
	if v.z > -2:
		v.z = -2.0
	return [Vector3(v.x * .75, clampf(v.y, -2, .8), clampf(v.z, -11, -2)), Vector3(v.z / rb * .35, clampf(w.y, -9, 9) * .5, clampf(w.z, -9, 9) * 1.6)]
func pendant_vol(_dt: float) -> void:
	var p := proj.global_position; t_max = 16
	if p.z > ZQ and p.y < rb - .02 and absf(p.x) > W / 2 and not ramasse: ramasse = true; Son.joue("oh", .35)
	if p.z < ZQ - 1.3 and proj.linear_velocity.length() < .4 and t_ph > 1: proj.linear_velocity = Vector3.ZERO; proj.angular_velocity = Vector3.ZERO
	if absf(proj.linear_velocity.z) < .15 and p.z > ZQ and t_ph > 1.5: proj.linear_velocity.z = -1.2
func maj(dt: float) -> void:
	super(dt)
	if son_r and proj:
		var v := proj.linear_velocity.length() if ph == "vol" else (4.0 if not a_moi(courant) and proj.global_position.distance_to(cibles[proj.get_meta("k")].origin) > .05 else 0.0); var r := v > .5 and proj.global_position.y < .25; son_r.position = proj.global_position
		if r and not son_r.playing: son_r.play()
		son_r.volume_db = linear_to_db(clampf(v * .09, 0.0001, .8) * Son.v_sfx) if r else -80.0
func resout() -> Dictionary:
	var l := []
	for k in 10:
		if not deb[k] and (q[k].global_basis.y.y < .85 or q[k].global_position.y < .12):
			l.append(k)
	return {"t": l}
func applique(e: Dictionary) -> void:
	ph = "calme"
	ramasse = false
	var t0: Array = e.get("t", [])
	for k: int in t0:
		deb[k] = true
	var i := courant; var F: Array = fr[i]
	if F.is_empty() or _pleine(F[-1], F.size() == nt): F.append([])
	F[-1].append(t0.size()); var der2: bool = F.size() == nt; sc[i] = _score(F); var tx := "%d quille%s" % [t0.size(), "s" if t0.size() > 1 else ""]; var tot: int = deb.count(true)
	if tot == 10:
		tx = "STRIKE !" if F[-1].size() == 1 or (der2 and t0.size() == 10) else "Spare !"
		Son.joue("bravo", .8)
		if i == moi:
			app.confettis()
	elif t0.is_empty(): tx = "Dans le vide"
	dit(tx, "", 1.5); affiche(); var fini_t := _pleine(F[-1], der2); attend(1.2, func() -> void:
		for k in 10:
			if deb[k]:
				q[k].visible = false
				pose(q[k], Transform3D(Basis.IDENTITY, Vector3(0, -3, ZQ)))
		pose(bo[i], _rang(i))
		if fini_t or deb.count(true) == 10:
			for k in 10: deb[k] = false; q[k].visible = true; pose(q[k], Transform3D(Basis.IDENTITY, _pq(k) + Vector3(0, .031, 0)))
		if fini_t:
			var s := (i + 1) % n()
			if s == 0 and fr[n() - 1].size() == nt and _pleine(fr[n() - 1][-1], true):
				termine(sc, false, "points", "%d manches" % nt)
				return
			commence(s)
		else: commence(i))
func _pleine(f: Array, der2: bool) -> bool:
	if not der2: return f.size() == 2 or (f.size() == 1 and f[0] == 10)
	return f.size() == 3 or (f.size() == 2 and f[0] + f[1] < 10)
func _score(F: Array) -> int:
	var s := 0
	var pl := []
	for a: Array in F:
		pl.append_array(a)
	var k := 0
	for a in F.size():
		var f: Array = F[a]
		if a == nt - 1:
			for z: int in f:
				s += z
		elif f[0] == 10: s += 10 + (pl[k + 1] if k + 1 < pl.size() else 0) + (pl[k + 2] if k + 2 < pl.size() else 0)
		else:
			for z: int in f:
				s += z
		if a < nt - 1 and f.size() == 2 and f[0] + f[1] == 10: s += pl[k + 2] if k + 2 < pl.size() else 0
		k += f.size()
	return s
func affiche() -> void:
	if not tab: return
	var l := []
	for i in n():
		var s := ""
		for f: Array in fr[i].slice(-5):
			for k in f.size():
				s += "X" if f[k] == 10 and (k == 0 or fr[i].size() == nt) else "/" if k == 1 and f[0] + f[1] == 10 else "-" if f[k] == 0 else str(f[k])
			s += "  "
		l.append([j[i].nom, s + "   %d" % sc[i]])
	tab.met("Bowling", l, "Manche %d sur %d" % [maxi(1, fr[maxi(courant, 0)].size()), nt], courant)
func ia(_i: int) -> Dictionary:
	var deb2 := range(10).filter(func(k: int) -> bool: return not deb[k]); var c := _pq(deb2[0]) if deb2.size() else Vector3(0, 0, ZQ); var e: float = [.20, .10, .045][mini(int(o.niv), 2)]; var x := (.06 if deb2.size() == 10 else 0.0) + c.x + randfn(0, e); return {"pos": Transform3D(Basis.IDENTITY, Vector3(0, .25, -.2)), "v": Vector3(x / 15.0 * 7.5, 0, -7.5), "w": Vector3(-30, 0, 0)}
# ---------- écran plat
func plat() -> Dictionary: return {"m": "lance", "cam": Vector3(0, 1.6, .7), "pitch": -.16, "fov": 42.0, "suit": .05}
func bas_jet() -> float: return .30
func fac() -> float: return gain() * 1.25
func vise_point(pl: Plat) -> Vector3: var c := pl.sur_plan(Plane(Vector3.UP, .01)); return Vector3(clampf(c.x, -.6, .6), .01, ZQ)
func jet(p: Vector3, c: Vector3, f: float) -> Vector3: var d := (c - p) * Vector3(1, 0, 1); var v := d.normalized() * 7.6 * (1 + (f - 1) * 2.2); return Vector3((v.x + (f - 1) * 1.1) / .75, 0, v.z)
