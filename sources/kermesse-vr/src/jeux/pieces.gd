extends JeuScore
const HM := .92; const ZA := -.72; const LM := .84; var pcs: Array[RigidBody3D] = []; var pous: AnimatableBody3D; var nb := 25; var mises := 0; var fin_t := 0.0; var att := 0.0; var cx := 0.0; var guide: MeshInstance3D; var ms: Array = []; var serie := 0; var ser_t := 0.0; var pous_v: Node3D
func zone() -> Rect2: esp = 1.7; var w := maxf(4.0, n() * esp + 1); return Rect2(-w / 2, -3.4, w, 5)
func place(i: int) -> Vector3: return Vector3(x_de(i), 0, .1)
func prepare() -> void:
	nb = [15, 25, 40][o.nb]; rec = "%d pièces" % nb; marche = false; var f := Forme.new()
	for i in n(): _meuble(f, x_de(i), coul(i))
	visuel(f); var x := x_de(maxi(moi, 0))
	for k in 3: f = Forme.new(); var c: Color = [Color(.96, .76, .24), Color(.82, .84, .88), Color(.86, .22, .40)][k]; var r: float = [.040, .040, .046][k]; f.cyl(Vector3.ZERO, r, r, .011, c, ["laque", "chrome", "laque"][k], Basis.IDENTITY, 22); f.anneau(Vector3(0, .0055, 0), r * .82, .002, c.lightened(.25), ["laque", "chrome", "laque"][k], Basis.IDENTITY, 22, 4); Kit.etoile(f, Vector3(0, .006, 0), r * .5, .003, c.lightened(.3), ["laque", "chrome", "laque"][k], Forme.rot(PI / 2)); ms.append(f.maillage())
	if moi >= 0:
		fixe(Vector3(x, HM - .05, ZA - .42), Vector3(LM, .1, .84), .35, 0); fixe(Vector3(x, HM + .5, ZA - 1.02), Vector3(LM, 1.2, .06), .3, 0)
		for s: float in [-1.0, 1.0]: fixe(Vector3(x + s * (LM / 2 + .02), HM + .3, ZA - .42), Vector3(.04, .8, 1.2), .1, 0)
		pous = AnimatableBody3D.new(); pous.sync_to_physics = false; var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = Vector3(LM - .01, .075, .5); cs.shape = bs; pous.add_child(cs); f = Forme.new(); f.bloc(Vector3.ZERO, Vector3(LM - .01, .075, .5), Color(.88, .24, .2), "laque", .008); f.boite(Vector3(0, .0, .2505), Vector3(LM - .05, .03, .002), Color(1, .85, .4), "or"); pous.add_child(f.noeud()); var pm := PhysicsMaterial.new(); pm.friction = .3; pous.physics_material_override = pm; add_child(pous); pous.position = Vector3(x, HM + .0385, ZA - .74)
		for k in 34: _piece(Vector3(x + R.randf_range(-.36, .36), HM + .02 + k * .006, ZA - .05 - R.randf() * .42), 1 if R.randf() < .12 else 0)
		for k in 7: _piece(Vector3(x + R.randf_range(-.34, .34), HM + .13 + k * .01, ZA - .62 - R.randf() * .2), 0)
		_piece(Vector3(x - .2, HM + .3, ZA - .2), 2); _piece(Vector3(x + .22, HM + .3, ZA - .25), 2); f = Forme.new(); f.cyl(Vector3.ZERO, .040, .040, .011, Color(.96, .76, .24), "laque", Forme.rot(PI / 2), 22); guide = visuel(f)
	tab = Tableau.new(1.1, .8); add_child(tab); tab.position = Vector3(-zone().size.x / 2 + .1, 1.6, -1.8); tab.rotation.y = .6; _init_score(); _info()
func _info() -> void: info = "Pièces : %d" % (nb - mises); montre()
func _meuble(f: Forme, x: float, c: Color) -> void:
	f.bloc(Vector3(x, HM / 2 - .05, ZA - .48), Vector3(LM + .2, HM - .1, 1.2), c, "laque", .03); f.boite(Vector3(x, HM - .003, ZA - .42), Vector3(LM, .006, .84), Color(.16, .36, .52), "laque"); f.boite(Vector3(x, HM + .55, ZA - .985), Vector3(LM, 1.1, .01), Color(.10, .18, .36), "laque"); f.bloc(Vector3(x, HM - .16, ZA + .14), Vector3(LM + .2, .04, .16), Color(.85, .7, .4), "or", .01); f.bloc(Vector3(x, HM - .09, ZA + .22), Vector3(LM + .2, .16, .03), c.lightened(.15), "laque", .01)
	for s: float in [-1.0, 1.0]: f.bloc(Vector3(x + s * (LM / 2 + .07), HM + .42, ZA - .48), Vector3(.06, 1.1, 1.2), c.darkened(.2), "laque", .02); f.boite(Vector3(x + s * (LM / 2 + .07), HM + .42, ZA + .125), Vector3(.025, 1.0, .006), Color(1, .88, .5), "lum")
	f.bloc(Vector3(x, HM + 1.12, ZA - .48), Vector3(LM + .24, .32, 1.24), c, "laque", .04); Kit.etiquette(self, app.f_titre, Vector3(x, HM + 1.12, ZA + .15), "CASCADE", .17, Color(1, .86, .36))
	for k in 5: Kit.etoile(f, Vector3(x - .32 + k * .16, HM + .82, ZA - .975), .05, .01, Color(1, .8, .3))
	for k in 9: f.baton(Vector3(x - .36 + k * .09, HM + .72 - (k % 2) * .09, ZA - .97), Vector3(x - .36 + k * .09, HM + .72 - (k % 2) * .09, ZA - .93), .007, Color(.9, .9, .95), "chrome", 8)
func _piece(p: Vector3, ty: int) -> RigidBody3D:
	var s := CylinderShape3D.new(); s.radius = [.040, .040, .046][ty]; s.height = .012; s.margin = .001; var b := corps(ms[ty], [s], .03, .28, .05, .1, .4); b.continuous_cd = false; b.contact_monitor = false; b.position = p; b.set_meta("ty", ty); pcs.append(b); return b
func _physics_process(_dt: float) -> void:
	if pous and not fini: pous.position.z = ZA - .72 + sin(t * 1.35) * .13
func joue(dt: float) -> void:
	att -= dt; ser_t -= dt; var m: Main = app.main_forte(); var x := x_de(moi); var act := false
	for h: Main in app.mains:
		if h.gp and not app.ui_ouverte: m = h; act = true
	cx = clampf(m.global_position.x - x, -.36, .36); guide.position = Vector3(x + cx, HM + .55, ZA - .90 + .02); guide.visible = mises < nb and att <= 0; guide.rotation.y = t * 2
	if act and mises < nb and att <= 0: mises += 1; att = .55; m.vibre(.4, .04); Son.ici("piece", guide.position, .3, 1.3); var b := _piece(guide.position + Vector3(0, 0, .03), 0 if randf() > .12 else 1); b.rotation.x = PI / 2 - .2; b.linear_velocity = Vector3(randf_range(-.15, .15), -.5, .12); _info()
	for b in pcs.duplicate():
		if b.position.y < HM - .09:
			pcs.erase(b)
			var ty: int = b.get_meta("ty")
			if ser_t < 0:
				serie = 0
			serie += 1; ser_t = 1.2; var pt: int = [1, 3, 10][ty] + (serie / 4); marque(pt, b.position + Vector3(randf_range(-.05, .05), .16, .1), "" if ty < 2 else "Jeton rubis ! +%d" % pt); Son.ici("metal", b.position, .7, 1 + serie * .05); b.queue_free()
			if randf() < .06: _piece(Vector3(x + randf_range(-.3, .3), HM + .5, ZA - .7), 2)
	if mises >= nb:
		fin_t += dt
		if fin_t > 6: fin_moi()
func plat() -> Dictionary: return {"m": "plan", "cam": Vector3(0, 1.62, .12), "pitch": -.44, "fov": 48.0, "suit": .04, "croix": false}
func main_plat(pl: Plat, _dt: float) -> void: var c := pl.sur_plan(Plane(Vector3.BACK, ZA - .4)); var m: Main = app.main_forte(); pl.tient(m, Vector3(clampf(c.x, x_de(moi) - .36, x_de(moi) + .36), HM + .74, ZA + .0), Vector3(0, -.35, -1)); m.gach = 1.0 if pl.tir_d else 0.0; app.main_faible().gant.visible = false
