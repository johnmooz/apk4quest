extends JeuScore
## Plateau 2D (x en travers, y vers le fond) calculé à part, puis posé sur la table inclinée
const LX := .27; const LY := 1.02; const RB := .0135; const HB := .86; const PENTE := .115
var plat := Node3D.new(); var segs: Array = []; var bil: Array = []; var nb := 3; var restant := 3; var bump: Array = []; var cib: Array = []; var bat: Array = []; var g := 1.25; var mult := 1; var charge := 0.0; var tilt := 0; var t_sauve := 0.0; var couloirs: Array = []; var trou := Vector2(-.13, .80); var t_trou := 0.0; var pist: MeshInstance3D; var af: Label3D; var fin_t := 0.0; var pal: Array = []; var spin_a := 0.0; var spin_v := 0.0; var spn: MeshInstance3D; var fr := .0
func zone() -> Rect2: esp = 1.25; var w := maxf(4.0, n() * esp + 1.2); return Rect2(-w / 2, -3.4, w, 5.2)
func place(i: int) -> Vector3: return Vector3(x_de(i), 0, .05)
func pt(p: Vector2, h := 0.0) -> Vector3: return Vector3(p.x, h, -p.y)
func seg(a: Vector2, b: Vector2, reb := .45, k := "") -> void: segs.append({"a": a, "b": b, "r": reb, "k": k, "t": 0.0})
func arc(c: Vector2, r: float, a0: float, a1: float, nn := 10, reb := .4) -> void:
	for k in nn:
		seg(c + Vector2.from_angle(lerpf(a0, a1, float(k) / nn)) * r, c + Vector2.from_angle(lerpf(a0, a1, (k + 1.0) / nn)) * r, reb)
func prepare() -> void:
	nb = [3, 5][o.nb]; restant = nb; g = [.95, 1.3, 1.75][o.vit]; marche = false; rec = "%d billes, pente %s" % [nb, ["douce", "normale", "raide"][o.vit]]
	# parois
	seg(Vector2(-LX, .16), Vector2(-LX, LY - .2)); arc(Vector2(-LX + .2, LY - .2), .2, PI, PI / 2); seg(Vector2(-LX + .2, LY), Vector2(LX - .2, LY)); arc(Vector2(LX - .2, LY - .2), .2, PI / 2, 0); seg(Vector2(LX, LY - .2), Vector2(LX, 0)); seg(Vector2(LX - .036, 0), Vector2(LX - .036, .70)); seg(Vector2(LX - .036, .70), Vector2(LX, .735), .3, "porte")
	seg(Vector2(-LX, .235), Vector2(-.105, .108)); seg(Vector2(LX - .036, .235), Vector2(.069, .108)) # guides vers les batteurs
	for s: float in [-1.0, 1.0]: var cx := -.018; seg(Vector2(cx + s * .185, .39), Vector2(cx + s * .185, .275), .3); seg(Vector2(cx + s * .185, .275), Vector2(cx + s * .125, .235), .3); seg(Vector2(cx + s * .125, .235), Vector2(cx + s * .185, .39), .5, "fronde")
	bump = [{"p": Vector2(-.075, .72), "r": .032, "t": 0.0}, {"p": Vector2(.075, .74), "r": .032, "t": 0.0}, {"p": Vector2(.0, .62), "r": .032, "t": 0.0}]
	for k in 4: cib.append({"a": Vector2(-LX + .012, .47 + k * .045), "b": Vector2(-LX + .012, .505 + k * .045), "on": true, "n": null})
	for k in 3: couloirs.append({"p": Vector2(-.10 + k * .085, .915), "on": false, "n": null})
	for k in 4: seg(Vector2(-.1425 + k * .085, .885), Vector2(-.1425 + k * .085, .945), .3)
	bat = [{"p": Vector2(-.100, .098), "s": 1.0, "a": 0.0, "v": 0.0, "n": null}, {"p": Vector2(.064, .098), "s": -1.0, "a": 0.0, "v": 0.0, "n": null}]
	for i in n(): _machine(i)
	tab = Tableau.new(1.2, .85, true); add_child(tab); tab.position = Vector3(-zone().size.x / 2 + .1, 1.7, -2.6); tab.rotation.y = .5; _init_score(); _infos()
func _infos() -> void:
	info = "Billes : %d%s" % [restant, "   Bonus x%d" % mult if mult > 1 else ""]
	montre()
	if af and moi >= 0:
		af.text = "%d\nBILLE %d   x%d" % [sc[moi], mini(nb, nb - restant + 1), mult]
func montre() -> void:
	super()
	if af and moi >= 0 and sc.size():
		af.text = "%d\nBILLE %d   x%d" % [sc[moi], mini(nb, nb - restant + 1), mult]
func _machine(i: int) -> void:
	var th: Array = [[Color(.75, .14, .16), Color(1, .82, .35), Color(.10, .42, .42), Color(1, .95, .85)], [Color(.10, .10, .32), Color(.40, .85, 1), Color(.55, .25, .75), Color(.95, .95, 1)], [Color(.04, .32, .46), Color(.35, .95, .80), Color(.95, .55, .35), Color(.92, 1, 1)], [Color(.22, .07, .07), Color(1, .50, .12), Color(.80, .16, .10), Color(1, .90, .70)]][perso(i, "theme")]; var nd := plat if i == moi else Node3D.new(); add_child(nd); nd.position = Vector3(x_de(i), HB, -.22); nd.rotation.x = PENTE; var f := Forme.new(); var bois := (th[0] as Color).darkened(.35); var w := LX + .012
	f.boite(Vector3(0, -.006, -LY / 2), Vector3(w * 2, .012, LY + .02), (th[0] as Color).darkened(.1), "plastique")
	for k in 9: var a := k * TAU / 9 + .2; tri2(f, pt(Vector2(-.018, .55), .0012), pt(Vector2(-.018, .55) + Vector2.from_angle(a) * .22, .0012), pt(Vector2(-.018, .55) + Vector2.from_angle(a + .3) * .22, .0012), (th[2] as Color), "mat")
	f.anneau(pt(Vector2(-.018, .55), .0014), .235, .004, th[1], "lum", Basis.IDENTITY, 40, 4); f.anneau(pt(Vector2(-.018, .33), .0014), .05, .003, th[1], "lum", Basis.IDENTITY, 28, 4)
	for k in 7: f.pousse(Forme.pl(pt(Vector2(-.018, .20 + k * .03), .002))); tri2(f, Vector3(0, 0, -.011), Vector3(.009, 0, .006), Vector3(-.009, 0, .006), th[3], "lum"); f.retire()
	for s: float in [-1.0, 1.0]: f.bloc(Vector3(s * (w + .012), .02, -LY / 2), Vector3(.026, .11, LY + .07), bois, "vernis", .006); f.bloc(Vector3(s * (w + .012), .078, -LY / 2), Vector3(.030, .006, LY + .07), Color(.85, .85, .88), "chrome", .002); f.bloc(Vector3(s * (w + .02), -.09, -LY / 2), Vector3(.02, .16, LY + .07), th[2], "laque", .004)
	f.bloc(Vector3(0, -.03, .018), Vector3(w * 2 + .05, .12, .03), bois, "vernis", .008); f.bloc(Vector3(0, .02, -LY - .012), Vector3(w * 2 + .05, .11, .026), bois, "vernis", .006); f.bloc(Vector3(0, -.10, -LY / 2), Vector3(w * 2 + .02, .16, LY), Color(.12, .12, .14), "plastique")
	for s: float in [-1.0, 1.0]:
		for z: float in [-.05, -LY + .05]:
			f.baton(Vector3(s * w, -.12, z), Vector3(s * (w + .02), -HB + .02 + (z * -PENTE), z), .018, Color(.8, .8, .83), "chrome", 10)
	for q: Dictionary in segs: # parois visibles
		var a := pt(q.a)
		var b := pt(q.b)
		var m := (a + b) / 2 + Vector3(0, .012, 0)
		var d := b - a
		if q.k == "" and absf(q.a.x) > LX - .001 and absf(q.b.x) > LX - .001:
			continue
		f.boite(m, Vector3(.0045, .024, d.length() + .003), Color(.85, .86, .9) if q.k == "" else th[1], "chrome" if q.k == "" else "lum", Basis(Vector3.UP, atan2(d.x, d.z)))
	for s: float in [-1.0, 1.0]: tri2(f, pt(Vector2(-.018 + s * .185, .39), .022), pt(Vector2(-.018 + s * (.185 if s > 0 else .125), .275 if s > 0 else .235), .022), pt(Vector2(-.018 + s * (.125 if s > 0 else .185), .235 if s > 0 else .275), .022), th[2], "plastique")
	f.anneau(pt(trou, .001), .02, .004, th[1], "lum", Basis.IDENTITY, 22, 5); f.disque(pt(trou, .0015), .018, Color(.02, .02, .02), "mat", Basis.IDENTITY, 20)
	# fronton
	f.boite(Vector3(0, .34, -LY - .07), Vector3(w * 2 + .10, .58, .10), bois, "vernis"); f.boite(Vector3(0, .36, -LY - .018), Vector3(w * 2 + .02, .46, .004), th[0], "mat"); f.boite(Vector3(0, .19, -LY - .013), Vector3(.40, .11, .004), Color(.04, .04, .05), "mat")
	for k in 14: f.sphere(Vector3(-w - .01 + k * (w * 2 + .02) / 13, .615, -LY - .014), .009, th[1], "lum", 8)
	match perso(i, "theme"):
		0:
			for k in 7:
				tri2(f, Vector3(0, .57, -LY - .012), Vector3(-.21 + k * .06, .30, -LY - .012), Vector3(-.21 + k * .06 + .06, .30, -LY - .012), th[1] if k % 2 else th[3], "mat")
		1:
			for k in 30:
				f.sphere(Vector3(sin(k * 7.3) * .25, .42 + cos(k * 3.1) * .14, -LY - .012), .002 + (k % 3) * .0015, Color(1, 1, 1), "lum", 5)
				f.sphere(Vector3(.1, .45, -LY - .013), .07, th[2], "lum", 20, Vector3(1, 1, .05))
				f.anneau(Vector3(.1, .45, -LY - .010), .1, .005, th[1], "lum", Forme.rot(PI / 2 - .3, 0, .4), 30, 4)
		2:
			for k in 5:
				f.anneau(Vector3(-.2 + k * .1, .32, -LY - .012), .05, .006, th[1], "lum", Forme.rot(PI / 2), 14, 4, -PI)
				f.sphere(Vector3(0, .47, -LY - .012), .05, th[2], "lum", 14, Vector3(1.6, 1, .05))
				tri2(f, Vector3(-.07, .47, -LY - .009), Vector3(-.13, .52, -LY - .009), Vector3(-.13, .42, -LY - .009), th[2], "lum")
		3:
			tri2(f, Vector3(0, .54, -LY - .012), Vector3(.18, .28, -LY - .012), Vector3(-.18, .28, -LY - .012), Color(.3, .2, .2), "mat")
			for k in 5:
				tri2(f, Vector3(-.04 + k * .02, .60 - absf(k - 2) * .03, -LY - .010), Vector3(-.02 + k * .02, .47, -LY - .010), Vector3(-.06 + k * .02, .47, -LY - .010), th[1] if k % 2 else Color(1, .85, .3), "lum")
	var la := Label3D.new(); la.text = "KERMESSE"; la.font = app.f_titre; la.font_size = 90; la.outline_size = 26; la.pixel_size = .00085; la.position = Vector3(0, .30, -LY - .006); la.modulate = th[3]; la.outline_modulate = (th[0] as Color).darkened(.5); nd.add_child(la)
	nd.add_child(f.noeud()); var c := coul(i)
	for k in 2:
		var q: Dictionary = bat[k]
		f = Forme.new()
		f.bloc(Vector3(.034, .012, 0), Vector3(.062, .018, .013), c, "plastique", .004)
		f.cyl(Vector3(0, .012, 0), .0105, .0105, .02, c.lightened(.3), "plastique")
		f.cyl(Vector3(.066, .012, 0), .0062, .0062, .018, c, "plastique")
		var m := f.noeud()
		nd.add_child(m)
		m.position = pt(q.p)
		m.rotation.y = (-.5 if q.s > 0 else PI + .5)
		if i == moi:
			q.n = m
	for q: Dictionary in bump:
		f = Forme.new()
		f.cyl(Vector3(0, .012, 0), q.r * .8, q.r * .8, .024, th[3], "plastique", Basis.IDENTITY, 20)
		f.anneau(Vector3(0, .012, 0), q.r * .86, .004, Color(.9, .9, .92), "caoutchouc", Basis.IDENTITY, 24, 6)
		f.tour([Vector2(q.r * 1.05, .026), Vector2(q.r, .034), Vector2(0, .040)], Vector3.ZERO, th[2], "laque", 22)
		f.sphere(Vector3(0, .038, 0), q.r * .45, th[1], "lum", 12, Vector3(1, .4, 1))
		var m := f.noeud()
		nd.add_child(m)
		m.position = pt(q.p)
		if i == moi:
			q["n"] = m
	for q: Dictionary in cib:
		f = Forme.new()
		f.bloc(Vector3(0, .012, 0), Vector3(.006, .026, .032), th[1], "plastique", .002)
		var m := f.noeud()
		nd.add_child(m)
		m.position = pt((q.a + q.b) / 2)
		if i == moi:
			q.n = m
	for q: Dictionary in couloirs:
		f = Forme.new()
		f.disque(Vector3(0, .002, 0), .012, th[1], "lum", Basis.IDENTITY, 14)
		var m := f.noeud(false)
		nd.add_child(m)
		m.position = pt(q.p)
		if i == moi:
			q.n = m
			m.scale = Vector3.ONE * .45
	f = Forme.new()
	f.cyl(Vector3(0, .012, .012), .004, .004, .10, Color(.85, .85, .88), "chrome", Forme.rot(PI / 2), 8)
	f.sphere(Vector3(0, .012, .065), .013, Color(.9, .2, .15), "laque", 12)
	var pi := f.noeud()
	nd.add_child(pi)
	pi.position = pt(Vector2(LX - .018, .0))
	if i == moi:
		pist = pi
	f = Forme.new()
	f.boite(Vector3(0, 0, 0), Vector3(.04, .022, .002), th[1], "lum")
	var sp := f.noeud(false)
	nd.add_child(sp)
	sp.position = pt(Vector2(.20, .56), .016)
	if i == moi:
		spn = sp
	if i == moi: af = Label3D.new(); af.font = app.f_gras; af.font_size = 64; af.outline_size = 0; af.pixel_size = .00065; af.modulate = Color(1, .55, .12); af.position = Vector3(0, .19, -LY - .009); nd.add_child(af)
func demarre() -> void: super(); _nouvelle()
func _bille(p: Vector2, v: Vector2) -> void: var f := Forme.new(); f.sphere(Vector3.ZERO, RB, Color(.88, .89, .92), "chrome", 16); var m := f.noeud(); plat.add_child(m); bil.append({"p": p, "v": v, "n": m, "w": 0.0})
func _nouvelle() -> void:
	if moi >= 0:
		_bille(Vector2(LX - .018, .035), Vector2.ZERO)
		tilt = 0
		t_sauve = 9
		charge = 0
		_infos()
func _pts(k: int) -> void: sc[moi] += k * mult; envoie("s", sc[moi]); montre()
func joue(dt: float) -> void:
	t_sauve -= dt; var mg: Main = app.mains[0]; var md: Main = app.mains[1]
	for k in 2:
		var m: Main = app.mains[k]
		var q: Dictionary = bat[k]
		var but := .95 if m.gt and tilt < 3 and not app.ui_ouverte else 0.0
		var av: float = q.a
		q.a = move_toward(q.a, but, dt * (20 if but > 0 else 10))
		q.v = (q.a - av) / maxf(dt, .001)
		if m.gp:
			Son.ici("flip", plat.global_position, .7)
			m.vibre(.4, .03)
		(q.n as Node3D).rotation.y = (-.5 + q.a) if q.s > 0 else (PI + .5 - q.a)
		if m.pp and not app.ui_ouverte:
			tilt += 1
			m.vibre(1, .1)
			Son.ici("bande", plat.global_position, 1)
			for b: Dictionary in bil:
				b.v += Vector2((1 if k == 0 else -1) * .22, .18)
			if tilt == 3: dit("TILT !", "Tu as trop secoué", 1.5); Son.joue("erreur")
	var tir := mg.a or md.a or mg.stick.y < -.6 or md.stick.y < -.6; var att := {}
	for b: Dictionary in bil:
		if b.p.x > LX - .036 and b.p.y < .06 and b.v.length() < .25:
			att = b
	if tir: charge = minf(charge + dt * 1.1, 1)
	elif charge > 0:
		if not att.is_empty():
			att.v = Vector2(0, (1.15 + charge * 1.0) * sqrt(g / .95))
			Son.ici("corde", plat.global_position, .8)
			vib()
		charge = 0
	pist.position = pt(Vector2(LX - .018, -charge * .045))
	for s in 8:
		for k in range(bil.size() - 1, -1, -1): _pas(bil[k], dt / 8, k)
	for b: Dictionary in bil: b.n.position = pt(b.p, RB); (b.n as Node3D).rotate(Vector3(b.v.y, 0, b.v.x).normalized() if b.v.length() > .01 else Vector3.RIGHT, -b.v.length() * dt / RB)
	for q: Dictionary in bump: q.t = maxf(0, q.t - dt * 6); q.n.scale = Vector3(1 + q.t * .18, 1 - q.t * .15, 1 + q.t * .18)
	for q: Dictionary in cib: q.n.position.y = move_toward(q.n.position.y, 0.0 if q.on else -.03, dt * .3)
	spin_v *= 1 - dt * 1.2
	var a0 := spin_a
	spin_a += spin_v * dt
	if int(a0 / PI) != int(spin_a / PI):
		_pts(10)
		Son.ici("bip", plat.global_position, .15)
	spn.rotation.x = spin_a
	if bil.is_empty():
		fin_t += dt
		if fin_t > .9:
			fin_t = 0
			_perdue()
func vib() -> void:
	for m: Main in app.mains:
		m.vibre(.6, .06)
func _perdue() -> void:
	restant -= 1; mult = 1
	if restant <= 0: _infos(); fin_moi()
	else: Son.joue("oh", .4); dit("Bille %d sur %d" % [nb - restant + 1, nb], "", 1.4); _nouvelle()
func _pas(b: Dictionary, h: float, ix: int) -> void:
	if b.w > 0:
		b.w -= h; b.v = Vector2.ZERO; b.p = trou
		if b.w <= 0: b.v = Vector2(.25, -.55); b["ex"] = .5; Son.ici("corde", plat.global_position, .7)
		return
	b["ex"] = b.get("ex", 0.0) - h; b.v.y -= g * h; b.v *= 1 - .10 * h; b.p += b.v * h; var p: Vector2 = b.p
	for q: Dictionary in segs:
		if q.k == "porte" and (b.v.y > 0 or p.y < .70 + (p.x - LX + .036) - RB * .3): continue
		var c := Geometry2D.get_closest_point_to_segment(p, q.a, q.b); var d := p - c; var l := d.length()
		if l < RB + .002 and l > 1e-6:
			var nn := d / l; p = c + nn * (RB + .002); var vn: float = b.v.dot(nn)
			if vn < 0:
				b.v -= nn * vn * (1 + q.r)
				if q.k == "fronde" and vn < -.12:
					b.v += nn * .95
					_pts(10)
					Son.ici("bumper", plat.to_global(pt(p)), .7, 1.2)
					vib()
				elif vn < -.5: Son.ici("flip", plat.to_global(pt(p)), clampf(-vn * .25, .05, .4), 1.4)
	for q: Dictionary in bump:
		var d: Vector2 = p - q.p
		if d.length() < q.r + RB:
			var nn := d.normalized()
			p = q.p + nn * (q.r + RB)
			var vn: float = b.v.dot(nn)
			b.v -= nn * minf(vn, 0) * 1.6
			b.v += nn * 1.05
			q.t = 1.0
			_pts(50)
			Son.ici("bumper", plat.to_global(pt(p)), 1.1)
			vib()
	for q: Dictionary in cib:
		if not q.on: continue
		var c := Geometry2D.get_closest_point_to_segment(p, q.a, q.b); var d := p - c
		if d.length() < RB + .003:
			b.v.x = absf(b.v.x) * .5
			q.on = false
			_pts(100)
			Son.ici("cible", plat.to_global(pt(p)), 1)
			if cib.all(func(x: Dictionary) -> bool: return not x.on):
				_pts(1000)
				mult = mini(mult + 1, 6)
				dit("Cibles tombées !", "Bonus x%d" % mult, 1.4)
				Son.joue("piece")
				get_tree().create_timer(1.2, false).timeout.connect(func() -> void: for z: Dictionary in cib: z.on = true)
	for q: Dictionary in couloirs:
		if not q.on and p.distance_to(q.p) < .022:
			q.on = true
			q.n.scale = Vector3.ONE * 1.1
			_pts(50)
			Son.ici("cible", plat.to_global(pt(p)), .8, 1.3)
			if couloirs.all(func(x: Dictionary) -> bool: return x.on):
				_pts(500)
				mult = mini(mult + 1, 6)
				dit("Bonus x%d" % mult, "", 1.2)
				Son.joue("piece")
				for z: Dictionary in couloirs:
					z.on = false
					z.n.scale = Vector3.ONE * .45
	if absf(p.y - .56) < .012 and absf(p.x - .20) < .028 and absf(b.v.y) > .1: spin_v = b.v.y * 60
	if b.ex <= 0 and p.distance_to(trou) < .017 and b.v.length() < 1.3:
		b.w = 1.0
		b.ex = 1.5
		_pts(250)
		Son.ici("poche", plat.to_global(pt(p)), 1)
		if bil.size() < 2 and randf() < .5:
			dit("Multibille !", "", 1.4)
			Son.joue("gong", .6)
			get_tree().create_timer(1.0, false).timeout.connect(func() -> void: if cours: _bille(Vector2(LX - .018, .05), Vector2(0, 1.9 * sqrt(g / .95))))
	for q: Dictionary in bat:
		var a: float = (-.5 + q.a) if q.s > 0 else (PI + .5 - q.a); var dir := Vector2.from_angle(a); var e: Vector2 = q.p + dir * .066; var c := Geometry2D.get_closest_point_to_segment(p, q.p, e); var d := p - c; var r := RB + .0068
		if d.length() < r and d.length() > 1e-6:
			var nn := d.normalized()
			if nn.y < -.2 and q.v <= 0:
				nn = -nn if d.length() < .004 else nn
			p = c + nn * r; var w: float = q.v * q.s; var vs := Vector2(-(c.y - q.p.y), c.x - q.p.x) * w; var rel: Vector2 = b.v - vs; var vn := rel.dot(nn)
			if vn < 0: b.v -= nn * vn * (1.28 if absf(q.v) < 1 else 1.55)
	b.p = p; b.v = (b.v as Vector2).limit_length(3.4)
	if p.y < -.03 or absf(p.x) > LX + .05 or p.y > LY + .05:
		if p.x > LX - .036 and p.y < 0 and p.y > -.05: b.p = Vector2(LX - .018, .015); b.v = Vector2.ZERO; return
		b.n.queue_free(); bil.remove_at(ix)
		if t_sauve > 0 and bil.is_empty(): dit("Bille sauvée", "", 1); _bille(Vector2(LX - .018, .035), Vector2.ZERO); t_sauve = 0

func tri2(f: Forme, a: Vector3, b: Vector3, c: Vector3, k: Color, m: String) -> void: f.tri(a, b, c, k, m); f.tri(a, c, b, k, m)
