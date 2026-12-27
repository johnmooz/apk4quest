extends JeuScore
var bs: Array[RigidBody3D] = []; var pan: Array = []; var tenu: Dictionary = {}; var H := 2.6; var dist := 4.0; var bk := 0; var serie := 0; const RP := .26; const RB := .118
func _d0() -> float: return [2.6, 4.0, 6.0, 2.4][o.dist]
func zone() -> Rect2: esp = 3.0; var w := maxf(5.0, n() * esp + 1); return Rect2(-w / 2, -9.5, w, 12)
func prepare() -> void:
	duree = [45.0, 60.0, 90.0][o.t]; H = [2.3, 2.6, 3.05][o.h]; dist = _d0(); rec = "%d s, %s, %s" % [duree, ["fixe", "mobile"][o.pan], ["près", "moyen", "loin", "qui recule"][o.dist]]; var f := Forme.new(); var w := zone().size.x
	f.quad(Vector3(-w / 2, .012, -8.8), Vector3(w / 2, .012, -8.8), Vector3(w / 2, .012, 1.8), Vector3(-w / 2, .012, 1.8), Color(.72, .46, .28), "parquet")
	for i in n():
		var x := x_de(i)
		f.anneau(Vector3(x, .014, -.2), .9, .025, Color(1, 1, 1), "mat", Basis.IDENTITY, 36, 4)
		f.boite(Vector3(x, .016, -4.2), Vector3(2.0, .004, .05), Color(1, 1, 1))
		f.bloc(Vector3(x + .75, .5, -.25), Vector3(.5, .05, .5), Color(.2, .22, .26), "acier", .01)
		for s: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
			f.baton(Vector3(x + .75 + s.x * .22, 0, -.25 + s.y * .22), Vector3(x + .75 + s.x * .22, .5, -.25 + s.y * .22), .014, Color(.2, .22, .26), "acier", 6)
	visuel(f)
	for i in n(): pan.append(_panier(i))
	if moi >= 0:
		for k in 5:
			bs.append(_ballon(coul(moi)))
			bs[k].freeze = true
			bs[k].position = _rang(k)
	tab = Tableau.new(); add_child(tab); tab.position = Vector3(-w / 2 + .3, 1.9, -5.5); tab.rotation.y = .5; _init_score(); montre()
func _rang(k: int) -> Vector3: return Vector3(x_de(moi) + .75 + (.12 if k % 2 else -.12), .645 + (k / 4) * .19, -.25 + ((.12 if k % 4 > 1 else -.12) if k < 4 else 0.0))
func _ballon(c: Color) -> RigidBody3D:
	var f := Forme.new(); f.sphere(Vector3.ZERO, RB, c, "caoutchouc", 24); var l := Color(.08, .06, .06); f.anneau(Vector3.ZERO, RB, .0022, l, "mat", Basis.IDENTITY, 32, 4); f.anneau(Vector3.ZERO, RB, .0022, l, "mat", Forme.rot(PI / 2), 32, 4)
	for s: float in [-1.0, 1.0]: f.anneau(Vector3(s * RB * .93, 0, 0), RB * .75, .0022, l, "mat", Forme.rot(0, 0, PI / 2), 28, 4) if false else f.anneau(Vector3(s * RB * .55, 0, 0), RB * .836, .0022, l, "mat", Forme.rot(0, 0, PI / 2), 28, 4)
	var s := SphereShape3D.new(); s.radius = RB; var b := corps(f.maillage(), [s], .6, .7, .62, .0, .6); bruit(b, "rebond", "rebond", .8); b.body_entered.connect(func(x: Node) -> void: if x.has_meta("cercle"): b.set_meta("touche", true); Son.ici("cercle", b.global_position, .5)); return b
func _panier(i: int) -> AnimatableBody3D:
	var a := AnimatableBody3D.new()
	a.sync_to_physics = false
	a.set_meta("cercle", true)
	var f := Forme.new()
	f.bloc(Vector3(0, .42, -.36), Vector3(1.3, .85, .04), Color(.93, .95, .96), "plastique", .01)
	for q: Array in [[0, .42, .60, .012], [0, .02 + .0, .60, .012]]:
		pass
	for s: float in [-1.0, 1.0]: f.boite(Vector3(s * .28, .30, -.337), Vector3(.03, .4, .004), Color(.88, .2, .15)); f.boite(Vector3(0, .30 + s * .2, -.337), Vector3(.59, .03, .004), Color(.88, .2, .15)); f.boite(Vector3(s * .635, .42, -.337), Vector3(.03, .85, .004), coul(i))
	f.anneau(Vector3.ZERO, RP, .010, Color(.93, .33, .12), "laque", Basis.IDENTITY, 32, 8); f.bloc(Vector3(0, 0, -.29), Vector3(.14, .03, .12), Color(.93, .33, .12), "laque", .005); f.bloc(Vector3(0, .3 - H / 2, -.62), Vector3(.13, H + .8, .13), Color(.22, .28, .34), "acier", .01); f.baton(Vector3(0, .4, -.62), Vector3(0, .4, -.36), .04, Color(.22, .28, .34), "acier")
	for k in 12: # filet
		for r in 4:
			for s: float in [-1.0, 1.0]:
				var u0 := r / 4.0
				var u1 := (r + 1) / 4.0
				f.baton(_maille(u0, TAU * (k + .5 * (r % 2)) / 12), _maille(u1, TAU * (k + .5 * (r % 2) + s * .5) / 12), .0025, Color(1, 1, 1), "mat", 3)
	a.add_child(f.noeud())
	for k in 14: var c := CollisionShape3D.new(); var cs := CapsuleShape3D.new(); cs.radius = .012; cs.height = .12; c.shape = cs; var an := TAU * k / 14; c.transform = Transform3D(Forme.vers(Vector3(-sin(an), 0, cos(an))), Vector3(cos(an) * RP, 0, sin(an) * RP)); a.add_child(c)
	var c2 := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(1.3, .85, .04); c2.shape = bx; c2.position = Vector3(0, .42, -.36); a.add_child(c2); var pm := PhysicsMaterial.new(); pm.bounce = .0; pm.friction = .5; a.physics_material_override = pm; add_child(a); a.position = Vector3(x_de(i), H, -_d0()); return a
func maj(dt: float) -> void:
	super(dt)
	for i in pan.size(): var dz := dist if i == moi else _d0(); var v := Vector3(x_de(i) + (sin(t * .9 + i) * .8 if o.pan == 1 else 0.0), H, -dz); pan[i].position = v if o.pan == 1 and absf(pan[i].position.z + dz) < .01 else pan[i].position.lerp(v, 1 - exp(-dt * 3))
func joue(_dt: float) -> void:
	for m: Main in app.mains:
		if tenu.has(m):
			var b: RigidBody3D = tenu[m]; var pr := Vector3(0, 0, -RB * .8); b.global_transform = m.global_transform * Transform3D(Basis.IDENTITY, pr)
			if m.lache():
				tenu.erase(m); m.tient = false; var v := m.elan(pr) * (gain() * .92 + .12); b.freeze = false; b.linear_velocity = _aide(b.global_position, v); b.angular_velocity = m.rotation_elan() * .5; b.set_meta("py", b.global_position); b.set_meta("touche", false); b.set_meta("vif", true); b.set_meta("tt", t); Son.ici("lancer", b.global_position, .6); envoie("bl", [b.global_position, b.linear_velocity])
		elif m.prend() and not app.ui_ouverte:
			var b := _libre()
			if b:
				b.freeze = true
				b.set_meta("vif", false)
				tenu[m] = b
				m.tient = true
				m.vibre(.4, .04)
				Son.ici("clic", m.global_position, .4)
	var pc: Vector3 = pan[moi].global_position
	for b in bs:
		if b.freeze: continue
		var a: Vector3 = b.get_meta("py", b.global_position); var p := b.global_position; b.set_meta("py", p)
		if b.get_meta("vif", false) and a.y > pc.y and p.y <= pc.y and p.y < a.y:
			var ip := a.lerp(p, (a.y - pc.y) / maxf(a.y - p.y, 1e-4))
			if Vector2(ip.x - pc.x, ip.z - pc.z).length() < RP - .02:
				b.set_meta("vif", false)
				serie += 1
				var pt := 3 if dist > 4.4 else 2
				var net: bool = not b.get_meta("touche", false)
				if net:
					pt += 1
				Son.ici("filet", pc, 1.6)
				b.linear_velocity *= Vector3(.3, .7, .3)
				marque(pt, pc + Vector3(0, .4, 0), "+%d%s" % [pt, " Net !" if net else ""])
				if serie % 5 == 0:
					Son.joue("bravo", .6)
				if o.dist == 3: dist = minf(dist + .35, 7.2)
		if t - float(b.get_meta("tt", t)) > 2.6 or p.y < -1: _range(b)
func _aide(p: Vector3, v: Vector3) -> Vector3: # petite aide : on rapproche la vitesse de celle qui entre dans le panier
	var c: Vector3 = pan[moi].global_position
	var h := Vector2(v.x, v.z)
	if h.length() < .8 or v.y < 0:
		return v
	var g := dec.gravite(); var m := v; var err := 1e9
	for k in 12:
		var i := bal(p, c, .25 + k * .22, g)
		if (i - v).length() < err:
			err = (i - v).length()
			m = i
	return v.lerp(m, clampf(.75 - err * .22, 0, .75))
func _libre() -> RigidBody3D:
	for b in bs:
		if b.freeze and not b in tenu.values():
			return b
	return null
func _range(b: RigidBody3D) -> void:
	if b.get_meta("vif", false): serie = 0
	b.freeze = true; b.linear_velocity = Vector3.ZERO; b.angular_velocity = Vector3.ZERO; b.position = _rang(bs.find(b)); b.set_meta("vif", false)
func recu(de: int, ty: String, d: Variant) -> void:
	if ty == "bl" and d is Array and d.size() == 2 and d[0] is Vector3 and d[1] is Vector3: var b := _ballon(coul(de)); b.global_position = d[0]; b.linear_velocity = d[1]; get_tree().create_timer(2.5).timeout.connect(b.queue_free)
	super(de, ty, d)

func _maille(u: float, a: float) -> Vector3:
	var rr := lerpf(RP, .13, pow(u, .7))
	return Vector3(cos(a) * rr, -.42 * u, sin(a) * rr)
