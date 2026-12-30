class_name JeuTours extends Jeu
## Chacun son tour. Le casque du joueur actif calcule la physique, les autres la reçoivent.
var courant := -1; var pieces: Array[RigidBody3D] = []; var cibles: Array = []; var ph := "" # prend, tient, vol, calme
var proj: RigidBody3D; var main_t: Main; var prise := Vector3.ZERO; var prise_b := Basis.IDENTITY; var t_ph := 0.0; var t_env := 0.0; var t_calme := 0.0; var t_max := 9.0; var der := {}; var ia_t := 0.0; var recu_fin := false; var tour_no := 0; var retard: Array = []
func piece(b: RigidBody3D) -> RigidBody3D: b.freeze = true; b.set_meta("k", pieces.size()); pieces.append(b); cibles.append(b.global_transform); return b
func pose(b: RigidBody3D, tr: Transform3D) -> void:
	b.linear_velocity = Vector3.ZERO; b.angular_velocity = Vector3.ZERO; b.global_transform = tr; PhysicsServer3D.body_set_state(b.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, tr); cibles[b.get_meta("k")] = tr
func peut() -> bool: return courant == moi and ph in ["prend", "tient"] and lance and not fini
func par_dessous() -> bool: return true
## à définir par chaque jeu
func projectile(_i: int) -> RigidBody3D: return null
func presente(i: int) -> Transform3D: return Transform3D(Basis.IDENTITY, place(i) + Vector3(.32, .95, -.38))
func ia(_i: int) -> Dictionary: return {}
func resout() -> Dictionary: return {}
func applique(_d: Dictionary) -> void: pass
func regle_lancer(v: Vector3, w: Vector3) -> Array: return [v, w]
func pendant_vol(_dt: float) -> void: pass
func physique() -> Array: return pieces
func texte_tour(i: int) -> String: return "À toi, %s !" % j[i].nom if i == moi else "Au tour de %s" % j[i].nom
func commence(i: int) -> void:
	if fini: return
	if courant < 0 and retard.size(): _rattrape.call_deferred()
	courant = i; tour_no += 1; ph = "prend"; t_ph = 0; recu_fin = false; proj = projectile(i); main_t = null; ia_t = R.randf_range(1.1, 1.9); affiche()
	for b in pieces: b.freeze = true
	if proj: pose(proj, presente(i)); proj.visible = true
	if i == moi:
		dit(texte_tour(i), "", 1.6); Son.joue("bip2", .5); app.vibre(.4, .1)
		if app.pos_joueur().distance_to(place(i)) > 1.1: app.placer(place(i), angle(i), true)
	elif n() > 1: dit(texte_tour(i), "", 1.2)
func affiche() -> void: pass
func maj(dt: float) -> void:
	if not lance or fini: return
	t_ph += dt
	if a_moi(courant): _actif(dt)
	else: _suit(dt)
func tenue(m: Main) -> Transform3D: return m.global_transform * Transform3D(prise_b, prise)
func _actif(dt: float) -> void:
	match ph:
		"prend":
			if j[courant].ordi:
				if t_ph > ia_t: _lache(ia(courant))
			elif proj:
				proj.rotate_y(dt * .8)
				for m: Main in app.mains:
					if m.prend() and not app.ui_ouverte:
						if app.pos_joueur().distance_to(place(courant)) > 1.3: app.placer(place(courant), angle(courant), true)
						main_t = m; m.tient = true; ph = "tient"; prise_a(m); m.vibre(.5, .05); Son.ici("clic", proj.global_position, .5); break
		"tient":
			var tr := tenue(main_t); pose(proj, tr)
			if main_t.lache():
				var v := main_t.elan(prise) * gain(); main_t.tient = false
				if v.length() < .55: ph = "prend"; pose(proj, presente(courant)); return
				var r := regle_lancer(v, main_t.rotation_elan()); Son.ici("lancer", tr.origin, .8); main_t.vibre(.7, .08); _lache({"pos": tr, "v": r[0], "w": r[1]})
		"vol":
			pendant_vol(dt); var bouge := false
			for b in physique():
				if not b.freeze and (b.linear_velocity.length() > .035 or b.angular_velocity.length() > .35) and b.global_position.y > -2: bouge = true
			t_calme = 0.0 if bouge else t_calme + dt
			if (t_calme > .35 and t_ph > .7) or t_ph > t_max:
				ph = "calme"
				for b in pieces:
					b.freeze = true
				var d := resout(); d["c"] = pieces.map(func(b: RigidBody3D) -> Array: return [b.global_position, b.quaternion]); envoie("fl", d); applique(d)
	if ph in ["tient", "vol"]:
		t_env += dt
		if t_env > .075: t_env = 0; _diffuse()
func prise_a(_m: Main) -> void: prise = Vector3(0, 0, -.02); prise_b = Basis.IDENTITY
func _diffuse() -> void:
	if not app.reseau: return
	var l := []
	for b in pieces:
		var k: int = b.get_meta("k"); var p := b.global_position
		if b.visible and p.distance_to(der.get(k, Vector3.INF)) > .002: der[k] = p; l.append([k, p, b.quaternion])
	if l.size(): envoie("c", l)
func _lache(d: Dictionary) -> void:
	ph = "vol"; t_ph = 0; t_calme = 0
	for b in physique(): b.freeze = false; b.sleeping = false
	if proj: pose(proj, d.pos); proj.freeze = false; proj.sleeping = false; proj.linear_velocity = d.v; proj.angular_velocity = d.get("w", Vector3.ZERO); PhysicsServer3D.body_set_state(proj.get_rid(), PhysicsServer3D.BODY_STATE_LINEAR_VELOCITY, d.v); PhysicsServer3D.body_set_state(proj.get_rid(), PhysicsServer3D.BODY_STATE_ANGULAR_VELOCITY, d.get("w", Vector3.ZERO))
	if j[courant].ordi: Son.ici("lancer", d.pos.origin, .7)
	envoie("la")
func _suit(dt: float) -> void:
	for k in pieces.size(): var b := pieces[k]; b.global_transform = b.global_transform.interpolate_with(cibles[k], 1 - exp(-dt * 13))
	if t_ph > 45 and hote() and not j[courant].ordi: j[courant].ordi = true; j[courant].nom += " (ordi)"; envoie("ordi", courant); commence(courant)
func recu(de: int, ty: String, d: Variant) -> void:
	if courant < 0 and ty != "ordi":
		if retard.size() < 400: retard.append([de, ty, d])
		return
	match ty:
		"c":
			if d is Array and not a_moi(courant):
				t_ph = minf(t_ph, 20)
				for q: Variant in d:
					if q is Array and q.size() == 3 and q[0] is int and q[0] < pieces.size() and q[1] is Vector3 and q[2] is Quaternion:
						cibles[q[0]] = Transform3D(Basis((q[2] as Quaternion).normalized()), q[1]); pieces[q[0]].visible = true
		"la": t_ph = 0
		"fl":
			if d is Dictionary and d.has("c") and d.c.size() == pieces.size():
				for k in pieces.size(): pose(pieces[k], Transform3D(Basis(d.c[k][1] as Quaternion), d.c[k][0]))
				applique(d)
		"ordi":
			if d is int and d < n() and de == 0:
				j[d].ordi = true
				t_ph = 0
func parti(i: int) -> void:
	j[i].ordi = true
	if hote() and i == courant and ph != "vol": commence(i)
func attend(s: float, f: Callable) -> void:
	get_tree().create_timer(s, false).timeout.connect(func() -> void: if is_inside_tree() and not fini: f.call())

func _rattrape() -> void:
	var l := retard; retard = []
	for q: Array in l: recu(q[0], q[1], q[2])
