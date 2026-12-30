class_name Jeu extends Node3D
## Base de tous les jeux
var app: Node
var id := ""
var o := {}           # options de la partie
var dec: Decor
var j: Array = []     # participants : {id, nom, coul, chap, slot, ordi, perso, av}
var moi := 0          # mon rang, -1 si spectateur
var R := RandomNumberGenerator.new()
var graine := 0
var lance := false
var fini := false
var t := 0.0
var marche := true    # déplacement au joystick permis
var tab: Tableau
func zone() -> Rect2: return Rect2(-3, -8, 6, 11)
func couloir() -> float: return 0.0
func prepare() -> void: pass
func demarre() -> void: pass
func maj(_dt: float) -> void: pass
func recu(_de: int, _t: String, _d: Variant) -> void: pass
func parti(_i: int) -> void: pass
func place(i: int) -> Vector3: return Vector3((i - (j.size() - 1) * .5) * .95, 0, .5)
func angle(_i: int) -> float: return 0.0
func borne(p: Vector3) -> Vector3:
	if dec.interieur: var r := dec.piece.grow(-.6); return Vector3(clampf(p.x, r.position.x, r.end.x), 0, clampf(p.z, r.position.y, r.end.y))
	var z := zone().grow(9); return Vector3(clampf(p.x, z.position.x, z.end.x), 0, clampf(p.z, z.position.y, z.end.y))
func n() -> int: return j.size()
# ------------------------------------------------ jeu sur écran plat (souris, manette, doigt)
## m : « lance » (viser puis doser), « vise » (regard et tir), « plan » (la main suit le pointeur)
func plat() -> Dictionary: return {"m": "lance"}
func peut() -> bool: return moi >= 0 and not fini
func vise_point(pl: Plat) -> Vector3: return pl.sur_monde()
func haut_jet() -> float: return .5
func depart_jet(m: Main) -> Vector3: return m.global_position
func bas_jet() -> float: return 0.0 # hauteur de la main au moment du lancer
func fac() -> float: return gain() # ce que le jeu multiplie déjà
func jet(p: Vector3, c: Vector3, f: float) -> Vector3: return bal(p, c, haut_jet(), dec.gravite()) * f
func jet_w() -> Vector3: return Vector3.ZERO
func par_dessous() -> bool: return false
func main_plat(pl: Plat, dt: float) -> void:
	var m: Main = app.main_forte()
	if plat_m == "vise": _vise_plat(pl, m)
	else:
		if not peut(): pl.repos(m); return
		var ok := pl.geste(m, dt, par_dessous())
		if (ok or pl.tir_d) and bas_jet() > 0: pl.tient(m, Vector3(m.global_position.x, bas_jet(), m.global_position.z), -m.global_basis.z)
		pl.cible = vise_point(pl); var p := depart_jet(m)
		if ok: m.jet = jet(p, pl.cible, pl.force(pl.charge)) / fac(); m.jet_w = jet_w(); app.create_tween().tween_callback(func() -> void: m.jet = Vector3.INF).set_delay(.15)
		if pl.tir_d or ok: pl.trace(p, jet(p, pl.cible, 1.0), dec.gravite(), minf(pl.cible.y, p.y) - .05)
var plat_m := "lance"
func _vise_plat(pl: Plat, m: Main) -> void:
	var c: Transform3D = app.cam.global_transform; var o0 := c * Vector3(.13, -.15, -.32); pl.tient(m, o0, c * Vector3(0, 0, -portee_vise()) - o0); m.gach = 1.0 if pl.tir_d else 0.0
	pl.tient(app.main_faible(), c * Vector3(-.03, -.21, -.62), -c.basis.z); (app.main_faible() as Main).poig = 0.0
func portee_vise() -> float: return 20.0
func dessine(_h: Control, _k: float) -> void: pass
func perso(i: int, k: String) -> int:
	var v: Variant = (j[i].get("perso", {}) as Dictionary).get(k)
	if v is int or v is float:
		return int(v)
	for q: Dictionary in Cat.jeu(id).opts:
		if q.id == k:
			return q.def
	return 0
func coul(i: int, k := "coul") -> Color: return Cat.coul(perso(i, k))
func hote() -> bool: return app.hote()
func a_moi(i: int) -> bool: return i >= 0 and i < j.size() and (i == moi or (j[i].ordi and hote()))
func envoie(ty: String, d: Variant = null) -> void: app.envoie_jeu(ty, d)
func gain() -> float: return [1.0, 1.25, 1.55][clampi(int(Sauve.d.force), 0, 2)]
func termine(sc: Array, petit := false, unite := "points", rec := "") -> void:
	if fini: return
	fini = true; app.resultats(sc, petit, unite, rec)
func dit(tx: String, sous := "", d := 2.2) -> void: app.annonce(tx, sous, d)
## Corps physique
func corps(mesh: Mesh, formes: Array, masse: float, frot := .6, reb := .2, lin := .05, ang := .4) -> RigidBody3D:
	var b := RigidBody3D.new(); var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.name = "m"; b.add_child(mi)
	for f: Variant in formes:
		var c := CollisionShape3D.new()
		if f is Array: c.shape = f[0]; c.transform = f[1]
		else: c.shape = f
		b.add_child(c)
	var pm := PhysicsMaterial.new(); pm.friction = frot; pm.bounce = reb; b.physics_material_override = pm; b.mass = masse; b.linear_damp = lin; b.angular_damp = ang; b.linear_damp_mode = RigidBody3D.DAMP_MODE_REPLACE; b.angular_damp_mode = RigidBody3D.DAMP_MODE_REPLACE; b.gravity_scale = dec.gravite() / 9.81
	b.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC; b.continuous_cd = true; b.contact_monitor = true; b.max_contacts_reported = 3; add_child(b); return b
func fixe(p: Vector3, taille: Vector3, frot := .6, reb := .2, b := Basis.IDENTITY, meta := "") -> StaticBody3D:
	var s := StaticBody3D.new(); var c := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = taille; c.shape = x; s.add_child(c); s.transform = Transform3D(b, p); var pm := PhysicsMaterial.new(); pm.friction = frot; pm.bounce = reb; s.physics_material_override = pm
	if meta != "": s.set_meta(meta, true)
	add_child(s); return s
func bruit(b: RigidBody3D, sol: String, choc: String, v := 1.0) -> void:
	b.body_entered.connect(func(x: Node) -> void:
		var s := b.linear_velocity.length()
		if x is RigidBody3D: s = (b.linear_velocity - (x as RigidBody3D).linear_velocity).length()
		if s > .25: Son.ici(choc if x is RigidBody3D or x.has_meta("choc") else sol, b.global_position, clampf(s * .28, .06, 1.2) * v))
func visuel(f: Forme, p := Vector3.ZERO, ombre := true) -> MeshInstance3D: var m := f.noeud(ombre); m.position = p; add_child(m); return m
static func tendu(p: Vector3, c: Vector3, vit: float, g := 9.81) -> Vector3: # tir tendu : arrive en c à peu près à la vitesse demandée
	var u := maxf(p.distance_to(c) / vit, .05); return (c - p) / u + Vector3(0, g * u * .5, 0)
static func bal(p: Vector3, c: Vector3, haut: float, g := 9.81) -> Vector3:
	## vitesse pour aller de p à c en montant de « haut » au-dessus du point le plus haut
	var h := maxf(p.y, c.y) + haut; var t1 := sqrt(2 * (h - p.y) / g); var t2 := sqrt(2 * (h - c.y) / g); var d := c - p; return Vector3(d.x / (t1 + t2), g * t1, d.z / (t1 + t2))
func eclats(p: Vector3, c: Color, nb := 14, v := 2.5, taille := .03, g := 6.0) -> void:
	var q := CPUParticles3D.new(); var m := BoxMesh.new(); m.size = Vector3(taille, taille * .5, taille * .8); m.material = Mat.couleur(c, "uni"); q.mesh = m; q.one_shot = true; q.amount = nb; q.lifetime = .9; q.explosiveness = 1; q.direction = Vector3.UP; q.spread = 180; q.initial_velocity_min = v * .4; q.initial_velocity_max = v; q.gravity = Vector3(0, -g, 0); q.angular_velocity_max = 600; q.scale_amount_min = .4; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(q); q.global_position = p; q.emitting = true; q.finished.connect(q.queue_free)
func flotte(p: Vector3, tx: String, c := Color(1, .9, .4), taille := 1.0) -> void:
	var l := Label3D.new(); l.text = tx; l.font = app.f_titre; l.font_size = 72; l.outline_size = 20; l.pixel_size = .0022 * taille * (app.cam.fov / 60.0 if app.plat else 1.0); l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.no_depth_test = true; l.modulate = c; l.outline_modulate = Color(.05, .14, .14); add_child(l); l.global_position = p
	var w := create_tween(); l.scale = Vector3.ONE * .3; w.tween_property(l, "scale", Vector3.ONE, .15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); w.parallel().tween_property(l, "position:y", l.position.y + .35 * taille, 1.1); w.parallel().tween_property(l, "modulate:a", 0.0, .4).set_delay(.7); w.parallel().tween_property(l, "outline_modulate:a", 0.0, .4).set_delay(.7); w.tween_callback(l.queue_free)
