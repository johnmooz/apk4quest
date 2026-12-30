extends JeuScore
var fus: MeshInstance3D; var oeil: SubViewport; var cam2: Camera3D; var verre: MeshInstance3D; var ret: Control; var zoom := 6.0; var zmax := 10.0; var balles := 5; var char := 5; var t_rech := 0.0; var t_tir := 0.0; var vis := Basis.IDENTITY; var cib: Array = []; var coups := 0; var recul := 0.0; var prise := false; var m_c := {}
const ZC := 270.0
class Reticule extends Control:
	func _draw() -> void:
		var c := Color(.03, .03, .04); var m := Vector2(256, 256); draw_line(Vector2(0, 256), Vector2(226, 256), c, 5); draw_line(Vector2(286, 256), Vector2(512, 256), c, 5); draw_line(Vector2(256, 286), Vector2(256, 512), c, 5); draw_line(Vector2(256, 0), Vector2(256, 226), c, 2); draw_line(Vector2(226, 256), Vector2(286, 256), c, 1.5); draw_line(Vector2(256, 226), Vector2(256, 286), c, 1.5)
		for k in 4: draw_line(Vector2(248 - k * 2, 300 + k * 28), Vector2(264 + k * 2, 300 + k * 28), c, 2)
		draw_circle(m, 3, Color(.95, .15, .1)); draw_arc(m, 262, 0, TAU, 64, Color(0, 0, 0), 30)
func zone() -> Rect2: esp = 1.9; var w := maxf(5.0, n() * esp + 1.5); return Rect2(-w / 2, -3, w, 5.5)
func couloir() -> float: return ZC
func prepare() -> void:
	duree = [60.0, 90.0, 120.0][o.t]; rec = "%d s, %s" % [duree, ["plaques", "mobiles", "bouteilles", "mélange"][o.mode]]; marche = false; var a := perso(maxi(moi, 0), "arme"); zmax = [6.0, 10.0, 16.0][a]; char = [8, 5, 3][a]; balles = char; var f := Forme.new()
	for i in n():
		var x := x_de(i)
		f.bloc(Vector3(x, .92, -.75), Vector3(1.5, .07, .55), Color(.55, .38, .24), "bois", .01)
		for s: float in [-.65, .65]:
			f.bloc(Vector3(x + s, .45, -.75), Vector3(.09, .9, .45), Color(.45, .30, .2), "bois", .01)
		for k in 3: f.sphere(Vector3(x + (k - 1) * .30, 1.01, -.86), .13, Color(.72, .62, .42), "tissu", 12, Vector3(1.25, .55, .8))
	for d: int in [50, 100, 150, 200, 250]:
		for s: float in [-1.0, 1.0]:
			f.bloc(Vector3(s * (9 + d * .03), .7, -d), Vector3(.9, 1.4, .12), Color(.85, .25, .2) if d % 100 == 0 else Color(.95, .92, .85), "bois")
	visuel(f)
	for k in 5: var l := Label3D.new(); l.text = "%d m" % ((k + 1) * 50); l.font = app.f_gras; l.font_size = 96; l.outline_size = 24; l.pixel_size = .012 + k * .006; l.position = Vector3(9 + (k + 1) * 1.5, 2.0 + k * .4, -(k + 1) * 50); l.outline_modulate = Color(.05, .15, .15); add_child(l); l.add_to_group("reperes")
	fus = MeshInstance3D.new(); fus.mesh = Armes.sniper(coul(maxi(moi, 0)), a); add_child(fus); fus.visible = moi >= 0
	oeil = SubViewport.new(); oeil.size = Vector2i(512, 512); oeil.world_3d = get_viewport().world_3d; oeil.render_target_update_mode = SubViewport.UPDATE_DISABLED; oeil.msaa_3d = Viewport.MSAA_2X; add_child(oeil); cam2 = Camera3D.new(); cam2.near = 1.2; cam2.far = 600; oeil.add_child(cam2); cam2.make_current(); ret = Reticule.new(); ret.size = Vector2(512, 512); oeil.add_child(ret)
	verre = MeshInstance3D.new(); verre.mesh = _rond(.034); var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = oeil.get_texture(); m.albedo_color = Color(1, 1, 1); m.disable_fog = true; verre.material_override = m; fus.add_child(verre); verre.position = Vector3(0, .115, .0815); verre.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if moi >= 0:
		for k in 9:
			var q := {"n": Node3D.new(), "r": .5, "pts": 1, "mort": 0.0, "k": k, "mob": 0.0}
			add_child(q.n)
			cib.append(q)
			_place_c(q)
	tab = Tableau.new(); add_child(tab); tab.position = Vector3(-zone().size.x / 2 - .3, 1.7, -2.6); tab.rotation.y = .6; _init_score(); _info()
static func _rond(r: float) -> ArrayMesh:
	var v := PackedVector3Array([Vector3.ZERO]); var u := PackedVector2Array([Vector2(.5, .5)]); var ix := PackedInt32Array(); var nn := PackedVector3Array([Vector3.BACK])
	for k in 41: var a := TAU * k / 40; v.append(Vector3(cos(a), sin(a), 0) * r); u.append(Vector2(.5 + cos(a) * .5, .5 - sin(a) * .5)); nn.append(Vector3.BACK)
	for k in 40: ix.append_array([0, k + 2, k + 1])
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_NORMAL] = nn; ar[Mesh.ARRAY_TEX_UV] = u; ar[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); return m
func _info() -> void: info = "Chargeur : %d sur %d" % [balles, char] if t_rech <= 0 else "Rechargement…"; montre()
func _modele(ty: int) -> Node3D:
	if not m_c.has(ty):
		var f := Forme.new()
		if ty == 0:
			f.cyl(Vector3.ZERO, .5, .5, .05, Color(.95, .95, .92), "laque", Forme.rot(PI / 2), 28)
			f.cyl(Vector3(0, 0, .015), .33, .33, .05, Color(.86, .2, .15), "laque", Forme.rot(PI / 2), 28)
			f.cyl(Vector3(0, 0, .03), .16, .16, .05, Color(1, .85, .3), "laque", Forme.rot(PI / 2), 24)
			f.baton(Vector3(-.4, .3, 0), Vector3(-.55, 1.0, -.1), .02, Color(.3, .3, .3), "mat", 5)
			f.baton(Vector3(.4, .3, 0), Vector3(.55, 1.0, -.1), .02, Color(.3, .3, .3), "mat", 5)
			f.baton(Vector3(-.7, 1.0, -.1), Vector3(.7, 1.0, -.1), .035, Color(.35, .35, .38), "acier", 8)
			for s: float in [-.7, .7]:
				f.baton(Vector3(s, 1.0, -.1), Vector3(s, -3, -.1), .035, Color(.35, .35, .38), "acier", 8)
		elif ty == 1: f.plaque(PackedVector2Array([Vector2(-.42, -.1), Vector2(-.3, .12), Vector2(.05, .2), Vector2(.2, .38), Vector2(.42, .38), Vector2(.56, .26), Vector2(.36, .16), Vector2(.3, -.1), Vector2(.1, -.26), Vector2(-.2, -.26)]), .06, Vector3.ZERO, Color(.96, .75, .2), "laque"); f.sphere(Vector3(.33, .28, .04), .04, Color(.1, .1, .1), "laque", 8); f.cyl(Vector3(-.02, 0, .035), .13, .13, .02, Color(.86, .2, .15), "laque", Forme.rot(PI / 2), 18); f.baton(Vector3(0, -.2, -.03), Vector3(0, -2.5, -.03), .03, Color(.35, .35, .38), "acier", 6)
		else: var v := [Color(.15, .5, .25), Color(.6, .3, .1), Color(.2, .4, .65)][ty - 2] as Color; f.tour([Vector2(0, -.42), Vector2(.16, -.42), Vector2(.165, .08), Vector2(.06, .28), Vector2(.055, .46), Vector2(.07, .47), Vector2(.0, .5)], Vector3.ZERO, v, "laque", 16); f.cyl(Vector3(0, -.12, 0), .168, .168, .2, Color(.97, .93, .82), "mat", Basis.IDENTITY, 16, false); f.bloc(Vector3(0, -.48, 0), Vector3(1.0, .1, .4), Color(.5, .35, .22), "bois"); f.bloc(Vector3(0, -1.6, 0), Vector3(.14, 2.2, .14), Color(.45, .3, .2), "bois")
		m_c[ty] = f.maillage()
	var m := MeshInstance3D.new(); m.mesh = m_c[ty]; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return m
func _place_c(q: Dictionary) -> void:
	for c in q.n.get_children(): c.queue_free()
	var ty: int = [0, 1, 2 + randi() % 3, [0, 0, 1, 1, 2 + randi() % 3].pick_random()][o.mode]; var d: float = 40.0 + q.k * 25 + randf_range(-6, 10); var w: float = 5 + d * .028; q.n.position = Vector3(randf_range(-w, w), 1.5 + d * .012, -d); q["x0"] = q.n.position.x; q["ty"] = ty; q.r = .5 if ty < 2 else .3; q.pts = 1 + int(d / 45) + (1 if ty == 1 else 0) + (1 if ty > 1 else 0); q.mob = randf_range(.5, 1.1) if ty == 1 else 0.0; q["amp"] = 2 + d * .015; q["ph"] = randf() * 6; q.n.scale = Vector3.ONE * (1.0 + d / 400); q.n.add_child(_modele(ty)); q.n.rotation = Vector3.ZERO; q.mort = 0.0
func joue(dt: float) -> void:
	var m: Main = app.main_forte(); var g: Main = app.main_faible(); t_tir -= dt; recul = move_toward(recul, 0, dt * 2.2); var av := -m.vise.basis.z; prise = g.pt or g.global_position.distance_to(m.global_position + av * .35) < .16
	var but := m.vise.basis
	if prise and g.global_position.distance_to(m.global_position) > .12: var z := (m.global_position - g.global_position + Vector3(0, .0, 0)).normalized(); var x := m.vise.basis.y.cross(z).normalized(); but = Basis(x, z.cross(x), z)
	var pres := cam_loin() < .30; var l := lerpf(28, 7 if prise else 11, clampf((zoom - 2) / 10, 0, 1)) if pres else 30.0; vis = vis.orthonormalized().slerp(but.orthonormalized(), 1 - exp(-dt * l)); var souf := (.0011 if prise else .0032) * Vector2(sin(t * 1.3), cos(t * 1.9)); var b := vis * Basis.from_euler(Vector3(souf.y + recul * .09, souf.x, 0)); fus.global_transform = Transform3D(b, m.global_position + b.z * recul * .06); m.gant.global_transform = Transform3D(b, fus.global_transform * Vector3(0, -.04, .03))
	if app.plat: b = _plat_lunette(b)
	if prise: g.gant.global_transform = Transform3D(b, fus.global_transform * Vector3(0, -.02, -.34))
	for h: Main in app.mains:
		if absf(h.stick.y) > .25:
			zoom = clampf(zoom * (1 + h.stick.y * dt * 1.6), 2, zmax)
	oeil.render_target_update_mode = SubViewport.UPDATE_ALWAYS if cam_loin() < .55 else SubViewport.UPDATE_DISABLED; (verre.material_override as StandardMaterial3D).albedo_color = Color(1, 1, 1) if cam_loin() < .55 else Color(.1, .14, .18)
	if not app.plat: cam2.global_transform = Transform3D(b, fus.global_transform * Vector3(0, .115, -.1)); cam2.fov = 38.0 / zoom
	if t_rech > 0:
		t_rech -= dt
		if t_rech <= 0:
			balles = char
			_info()
	elif (m.ap or g.ap or balles == 0) and balles < char: t_rech = 1.7; Son.ici("recharge", m.global_position, 1); _info()
	if m.gp and not app.ui_ouverte and t_tir <= 0 and t_rech <= 0 and balles > 0: _tir(b, m)
	for q: Dictionary in cib:
		if q.mort > 0:
			q.mort -= dt
			q.n.rotation.x = move_toward(q.n.rotation.x, -PI / 2, dt * 7) if q.ty < 2 else 0.0
			if q.mort <= 0:
				_place_c(q)
		elif q.mob > 0: q.n.position.x = q.x0 + sin(t * q.mob + q.ph) * q.amp; q.n.scale.x = q.n.scale.y * (1.0 if cos(t * q.mob + q.ph) > 0 else -1.0)
func cam_loin() -> float: return app.cam.global_position.distance_to(verre.global_position)
func _tir(b: Basis, m: Main) -> void:
	balles -= 1; coups += 1; t_tir = .45; recul = 1; m.vibre(1, .12); Son.joue("sniper", 1); var o0: Vector3 = cam2.global_position; var d := -b.z; var fin := o0 + d * 320; Armes.flash(self, fus.global_transform * Vector3(0, .045, -1.0)); envoie("t"); var mieux := 1e9; var qq := {}
	for q: Dictionary in cib:
		if q.mort > 0: continue
		var c: Vector3 = q.n.global_position; var dd := c.distance_to(o0); var ch := (.5 * 9.8 * pow(dd / 430.0, 2) * 3.2) if o.chute == 1 else 0.0; var r := Armes.rayon_sphere(o0, d, c + Vector3(0, ch, 0), q.r * q.n.scale.y)
		if r > 0 and r < mieux: mieux = r; qq = q
	if not qq.is_empty():
		var c: Vector3 = qq.n.global_position
		qq.mort = 1.4
		fin = c
		Son.ici("cible" if qq.ty < 2 else "verre", c.normalized() * minf(c.length(), 9), 1.5)
		eclats(c, Color(1, .8, .3) if qq.ty < 2 else Color(.4, .8, .6), 20, 5, .1)
		marque(qq.pts, c + Vector3(0, .8, 0))
		if qq.ty >= 2:
			qq.n.get_child(0).visible = false
	Armes.tracer(self, fus.global_transform * Vector3(0, .045, -1), fin, Color(1, .9, .6, .5), .008); _info()
func fin_moi() -> void: oeil.render_target_update_mode = SubViewport.UPDATE_DISABLED; super()
func recu(de: int, ty: String, d: Variant) -> void:
	if ty == "t": Son.ici("sniper", place(de) + Vector3(0, 1.4, -.5), .6)
	super(de, ty, d)
# ---------- écran plat
func plat() -> Dictionary: return {"m": "vise", "pitch": 0.0, "fov": 50.0, "lim": .9, "zoom": 8.0, "lunette": true, "btn": [["zoom", "Zoom"], ["a", "Charger"]]}
func _plat_lunette(_b: Basis) -> Basis:
	var pl: Plat = app.plat; var c: Transform3D = app.cam.global_transform; zoom = clampf(zoom * (1 + pl.axe.y * .02), 2, zmax); pl.prof.zoom = 38.0 / zoom
	if pl.zoom_b: pl.look += Vector2(sin(t * 1.3), cos(t * 1.9)) * .00005
	var b := c.basis; cam2.global_transform = c; fus.global_transform = Transform3D(b * Forme.rot(recul * .09), c * Vector3(.15, -.19, -.30 + recul * .05)); fus.visible = not pl.zoom_b; get_tree().call_group("reperes", "set_visible", not pl.zoom_b); oeil.render_target_update_mode = SubViewport.UPDATE_DISABLED
	for m: Main in app.mains: m.gant.visible = not pl.zoom_b
	app.main_forte().gant.global_transform = Transform3D(b, fus.global_transform * Vector3(0, -.04, .03)); app.main_faible().gant.global_transform = Transform3D(b, fus.global_transform * Vector3(0, -.02, -.34)); prise = false; return b
func dessine(h: Control, k: float) -> void:
	if not app.plat.zoom_b or app.ui_ouverte: return
	var c := h.size / 2; var r := h.size.y * .46; var n2 := 72; var no := Color(.01, .02, .02)
	for i in n2:
		var a := Vector2.from_angle(TAU * i / n2); var b := Vector2.from_angle(TAU * (i + 1) / n2); h.draw_colored_polygon(PackedVector2Array([c + a * r, c + b * r, c + b * h.size.x, c + a * h.size.x]), no)
	h.draw_arc(c, r, 0, TAU, 90, Color(.1, .2, .2), 8 * k, true)
	for s: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]: h.draw_line(c + s * r, c + s * r * .35, no, 5 * k, true); h.draw_line(c + s * r * .35, c + s * 5 * k, no, 1.6 * k, true)
	for i in 4: h.draw_line(c + Vector2(-9 * k, (i + 1) * r * .075), c + Vector2(9 * k, (i + 1) * r * .075), no, 1.6 * k, true)
	h.draw_circle(c, 2.4 * k, Color(1, .2, .1)); h.tx(Vector2(0, h.size.y - 60 * k), "x %.1f" % zoom, 26, Color(1, .957, .871), null, HORIZONTAL_ALIGNMENT_CENTER, h.size.x)
