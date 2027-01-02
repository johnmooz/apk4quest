extends Node3D
## Cœur de Kermesse VR : casque, mains, menus, salon en ligne, passage d'un jeu à l'autre
var rig: XROrigin3D; var cam: XRCamera3D; var mains: Array[Main] = []; var ui: UI; var pan: MeshInstance3D; var laser: MeshInstance3D; var pointe: MeshInstance3D
var ui_ouverte := false; var main_ui := 1; var der_uv := Vector2(-1, -1); var appui := false
var jeu: Jeu; var dec: Decor; var spec := {}
var reseau := false; var salon: Array = []; var sel := {}; var vus := {}; var t_vie := 0.0; var t_hello := 0.0; var t_debut := 0.0; var t_pose := 0.0; var rot2 := 0; var perso_net := {}
var voile: MeshInstance3D; var ann: Label3D; var ann2: Label3D; var t_ann := 0.0; var f_titre: Font; var f_gras: Font
var xr: XRInterface; var occupe := false; var tourne_ok := true; var sim := false; var compte := 0.0; var hist_pos := Vector3.ZERO; var hist_yaw := 0.0; var tests: Node; var plat: Plat
const LP := 2.2; const HP := 1.375

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; process_priority = -10; f_titre = load("res://police/lilita-one-latin-400-normal.woff2"); f_gras = load("res://police/fredoka-latin-700-normal.woff2")
	rig = XROrigin3D.new(); add_child(rig); cam = XRCamera3D.new(); cam.near = .04; cam.far = 700; cam.position.y = 1.65; rig.add_child(cam)
	for g: bool in [true, false]:
		var m := Main.new(); m.g = g; add_child(m); m.ctl = XRController3D.new(); m.ctl.tracker = "left_hand" if g else "right_hand"; m.ctl.pose = "grip"; m.aimc = XRController3D.new(); m.aimc.tracker = m.ctl.tracker; m.aimc.pose = "aim"; rig.add_child(m.ctl); rig.add_child(m.aimc); mains.append(m)
	xr = XRServer.find_interface("OpenXR"); sim = "--sim" in OS.get_cmdline_user_args()
	if xr and xr.is_initialized():
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); get_viewport().use_xr = true
		xr.session_begun.connect(_debut_xr); xr.session_focussed.connect(func() -> void: AudioServer.set_bus_mute(0, false)); xr.session_visible.connect(func() -> void: AudioServer.set_bus_mute(0, true)); xr.pose_recentered.connect(func() -> void: _recentre())
	elif not sim: sim = true
	for m in mains: m.sim = sim and not (xr and xr.is_initialized())
	_panneau()
	if sim and (not "--sim" in OS.get_cmdline_user_args() or "--plat" in OS.get_cmdline_user_args()): plat = Plat.new(self); add_child(plat); pan.queue_free(); pan = MeshInstance3D.new(); laser.visible = false; pointe.visible = false
	Decor.casque = plat == null
	if sim:
		for q in OS.get_cmdline_user_args():
			if q.begins_with("--quali="):
				Sauve.d.quali = int(q.substr(8))
	_voile(); Son.volumes(Sauve.d.mus, Sauve.d.sfx); regle_gants(); regle()
	Net.recu.connect(_recu); Net.etat_change.connect(_etat_net)
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--serveur="): Net.serv = [[a.get_slice("=", 1), 18830, "ws://127.0.0.1:18831"]]
	salon = [fiche_moi()]; hall()
	if ResourceLoader.exists("res://tests/essai.gd") and sim: tests = load("res://tests/essai.gd").new(); tests.set("app", self); add_child(tests)
func _debut_xr() -> void:
	var o := xr as OpenXRInterface
	if o:
		var l := o.get_available_display_refresh_rates()
		if 72.0 in l: o.display_refresh_rate = 72.0; Engine.physics_ticks_per_second = 72
		elif 72.0 in l: Engine.physics_ticks_per_second = 72
	await get_tree().create_timer(.7).timeout
	if not jeu and not occupe: _recentre()
func _recentre() -> void: ## la tête n'est suivie qu'après le début de la session : on se replace face au jeu ou au menu
	await get_tree().process_frame; await get_tree().process_frame; placer(hist_pos, hist_yaw)
	if ui_ouverte: ouvre_ui()
func _panneau() -> void:
	ui = UI.new(self); add_child(ui); pan = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(LP, HP); pan.mesh = q; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = ui.get_texture(); m.albedo_color = Color(1.14, 1.13, 1.11); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.no_depth_test = true; m.render_priority = 90; m.disable_fog = true; m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR; pan.material_override = m; pan.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(pan); pan.visible = false
	laser = MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = .0016; c.bottom_radius = .0026; c.height = 1; c.radial_segments = 6; c.rings = 1; var ml := StandardMaterial3D.new(); ml.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; ml.albedo_color = Color(1, .80, .35, .85); ml.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; ml.no_depth_test = true; ml.render_priority = 100; c.material = ml; laser.mesh = c; laser.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(laser)
	pointe = MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = .010; s.height = .02; s.radial_segments = 12; s.rings = 6; var mp := ml.duplicate() as StandardMaterial3D; mp.albedo_color = Color(.89, .27, .18); mp.render_priority = 101; s.material = mp; pointe.mesh = s; add_child(pointe)
func _voile() -> void:
	voile = MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = .25; s.height = .5; s.radial_segments = 12; s.rings = 6; voile.mesh = s; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.no_depth_test = true; m.render_priority = 120; m.albedo_color = Color(.03, .09, .09, 0); m.disable_fog = true; voile.material_override = m; voile.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; voile.visible = false; cam.add_child(voile)
	for k in 2:
		var l := Label3D.new(); l.font = f_titre if k == 0 else f_gras; l.font_size = 110 if k == 0 else 56; l.pixel_size = .0021; l.outline_size = 30 if k == 0 else 20; l.modulate = Color(1, .83, .36) if k == 0 else Color(1, .97, .9); l.outline_modulate = Color(.05, .16, .16); l.no_depth_test = true; l.render_priority = 60; l.outline_render_priority = 59; add_child(l); l.visible = false
		if k == 0: ann = l
		else: ann2 = l
func fondu(a: float, d := .18) -> void:
	voile.visible = true; var w := create_tween(); w.tween_property(voile.material_override, "albedo_color:a", a, d); await w.finished
	if a == 0: voile.visible = false
func regle() -> void:
	if not plat and dec:
		if int(Sauve.d.quali) != q_av: q_av = int(Sauve.d.quali); allege = 0; cad_dec = null
		dec.regle_image()
	if plat:
		var q := int(Sauve.d.quali)
		var vp := get_viewport()
		vp.scaling_3d_scale = [.62, .85, 1.0][q] if OS.has_feature("mobile") else [.7, 1.0, 1.0][q]
		vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][q]
		if dec:
			dec.regle_image()
		if not OS.has_feature("mobile") and not "--sim" in OS.get_cmdline_user_args():
			var plein := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
			if plein != bool(Sauve.d.ecran):
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if Sauve.d.ecran else DisplayServer.WINDOW_MODE_WINDOWED)
	rig.position.y = .42 if Sauve.d.assis else 0.0
	if dec: dec.soleil.shadow_enabled = Sauve.d.ombres and not dec.interieur or (dec.interieur and Sauve.d.ombres)
	main_ui = 0 if Sauve.d.gaucher else 1
func regle_gants() -> void:
	for m in mains:
		if m.gant: m.gant.queue_free()
		m.gant = Main.fabrique_gant(Cat.coul(int(Sauve.d.coul)), m.g, plat != null); m.add_child(m.gant); m.gant.top_level = true
func main_forte() -> Main: return mains[0 if Sauve.d.gaucher else 1]
func main_faible() -> Main: return mains[1 if Sauve.d.gaucher else 0]
func vibre(f := .4, d := .04) -> void: mains[main_ui].vibre(f, d)
func pos_joueur() -> Vector3:
	if plat: return Vector3(hist_pos.x, 0, hist_pos.z)
	var p := cam.global_position; return Vector3(p.x, 0, p.z)
func placer(p: Vector3, yaw := 0.0, doux := false) -> void:
	if doux: voile.visible = true; voile.material_override.albedo_color.a = 1.0; fondu(0, .3)
	hist_pos = p; hist_yaw = yaw
	if plat: plat.replace(); return
	rig.rotation.y += yaw - _yaw(); var d := p - pos_joueur(); rig.position += Vector3(d.x, 0, d.z); rig.position.y = (.42 if Sauve.d.assis else 0.0) + p.y; rig.force_update_transform(); cam.force_update_transform()
func _yaw() -> float:
	if plat: return hist_yaw + plat.look.x
	var z := cam.global_basis.z; return atan2(z.x, z.z)
func annonce(tx: String, sous := "", d := 2.0) -> void:
	ann.text = tx; ann2.text = sous; ann2.width = 1100; ann2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; t_ann = d; ann.visible = not plat; ann2.visible = sous != "" and not plat; _place_ann(1); ann.scale = Vector3.ONE * .4; ann.modulate.a = 1; ann2.modulate.a = 1; var w := create_tween(); w.tween_property(ann, "scale", Vector3.ONE, .25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
func _place_ann(u: float) -> void:
	var f := -cam.global_basis.z; f.y = 0; f = f.normalized() if f.length() > .01 else Vector3.FORWARD; var p := cam.global_position + f * 2.7 + Vector3(0, .42, 0); ann.position = ann.position.lerp(p, u); ann2.position = ann.position - Vector3(0, .26, 0); var y := atan2(-f.x, -f.z); ann.rotation.y = lerp_angle(ann.rotation.y, y, u); ann2.rotation.y = ann.rotation.y
# ------------------------------------------------ panneau
func ouvre_ui() -> void:
	if plat: ui_ouverte = true; ui.render_target_update_mode = SubViewport.UPDATE_ALWAYS; return
	ui_ouverte = true; pan.visible = true; ui.render_target_update_mode = SubViewport.UPDATE_ALWAYS; var f := -cam.global_basis.z; f.y = 0; f = f.normalized() if f.length() > .01 else Vector3.FORWARD; pan.position = cam.global_position + f * 1.95 + Vector3(0, -.06, 0); pan.rotation = Vector3(0, atan2(-f.x, -f.z), 0); pan.scale = Vector3.ONE * .85; var w := create_tween(); w.tween_property(pan, "scale", Vector3.ONE, .18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
func ferme_ui() -> void:
	ui_ouverte = false; pan.visible = false; laser.visible = false; pointe.visible = false; ui.render_target_update_mode = SubViewport.UPDATE_DISABLED; get_tree().paused = false
func _maj_ui() -> void:
	for k in 2:
		if mains[k].gp and k != main_ui:
			main_ui = k
			mains[k].gp = false
			appui = false
	var m := mains[main_ui]; var o := m.vise.origin; var d := -m.vise.basis.z; var inv := pan.global_transform.affine_inverse(); var lo := inv * o; var ld := inv.basis * d; var ok := false; var uv := Vector2.ZERO
	if ld.z < -1e-4 and lo.z > 0: var h := lo - ld * (lo.z / ld.z); uv = Vector2(h.x / LP + .5, .5 - h.y / HP); ok = uv.x > 0 and uv.x < 1 and uv.y > 0 and uv.y < 1
	var fin := pan.global_transform * Vector3((uv.x - .5) * LP, (.5 - uv.y) * HP, 0) if ok else o + d * 1.2; laser.visible = true; pointe.visible = ok; pointe.position = fin; var l := maxf(o.distance_to(fin), .01); laser.transform = Transform3D(Forme.vers((fin - o) / l), (o + fin) * .5); laser.scale = Vector3(1, l, 1)
	if ok: clic_ui(uv * Vector2(1280, 800), m.gp, m.gr)
func clic_ui(p: Vector2, presse: bool, relache: bool) -> void:
	if p != der_uv: var e := InputEventMouseMotion.new(); e.position = p; e.global_position = p; e.relative = p - der_uv; e.button_mask = MOUSE_BUTTON_MASK_LEFT if appui else 0; der_uv = p; ui.push_input(e, true)
	if presse or relache: var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = presse; e.position = p; e.global_position = p; appui = presse; ui.push_input(e, true)
# ------------------------------------------------ boucle
var cad_t := 0.0; var cad_n := 0; var cad_mal := 0; var allege := 0; var q_av := -1; var cad_dec: Node
## Si le casque n'arrive pas à suivre, on enlève petit à petit de l'herbe, des arbres lointains, puis les ombres
func _cadence(dt: float) -> void:
	if sim or not (xr and xr.is_initialized()) or not is_instance_valid(dec): return
	if dec != cad_dec: cad_dec = dec; cad_t = -3.0; cad_n = 0; cad_mal = 0; dec.leger(allege)
	cad_t += dt; cad_n += 1
	if cad_t < 0: cad_n = 0
	if cad_t >= 2.0:
		var hz := maxf((xr as OpenXRInterface).display_refresh_rate, 60.0); cad_mal = cad_mal + 1 if cad_n / cad_t < hz * .88 else 0; cad_t = 0; cad_n = 0
		if cad_mal >= 2 and allege < 4: allege += 1; cad_mal = 0; dec.leger(allege)
func _process(dt: float) -> void:
	dt = minf(dt, .05)
	if plat: plat.maj(dt)
	for m in mains: m._maj(dt)
	_cadence(dt)
	if t_ann > 0:
		t_ann -= dt; _place_ann(1 - exp(-dt * 5)); var a := clampf(t_ann * 4, 0, 1); ann.modulate.a = a; ann.outline_modulate.a = a; ann2.modulate.a = a; ann2.outline_modulate.a = a
		if t_ann <= 0: ann.visible = false; ann2.visible = false
	_reseau(dt)
	if occupe: return
	if jeu and ui.page != "resultats":
		var bt := mains[0].bp or mains[1].bp or mains[0].mp or mains[1].mp
		if bt and not ui_ouverte:
			demande_pause()
		elif bt: ferme_ui()
	if ui_ouverte:
		if not plat: _maj_ui()
		for m in mains: m.gp = false; m.pp = false; m.ap = false
	if jeu and not get_tree().paused:
		if not ui_ouverte or reseau: _marche(dt)
		if compte > 0:
			var a := ceili(compte); compte -= dt; var b := ceili(compte)
			if b != a and b > 0: annonce(str(b), (Cat.jeu(jeu.id).aide if not plat else "") if b == 3 else ann2.text, 1.1); Son.joue("bip")
			elif compte <= 0: annonce("C'est parti !", "", 1.0); Son.joue("bip2"); jeu.lance = true; jeu.demarre()
		jeu.t += dt; jeu.maj(dt)
func demande_pause() -> void:
	ui.montre("pause"); ouvre_ui()
	if not reseau: get_tree().paused = true
func _marche(dt: float) -> void:
	var g := mains[0].stick; var d := mains[1].stick; var p0 := pos_joueur()
	if jeu.marche:
		if g.length() > .15:
			var y := _yaw(); var v := Basis(Vector3.UP, y) * Vector3(g.x, 0, -g.y) * (3.2 if jeu.id == "fps" else 2.0) * dt; var p := jeu.borne(p0 + v)
			if plat: hist_pos = Vector3(p.x, hist_pos.y, p.z); return
			rig.position += Vector3(p.x - p0.x, 0, p.z - p0.z)
		if absf(d.x) > .7 and tourne_ok: tourne_ok = false; var c := cam.global_position; rig.global_rotate(Vector3.UP, -signf(d.x) * PI / 6); rig.force_update_transform(); cam.force_update_transform(); var e := c - cam.global_position; rig.position += Vector3(e.x, 0, e.z)
		elif absf(d.x) < .3: tourne_ok = true
# ------------------------------------------------ parcours des menus
func hote() -> bool: return not reseau or Net.hote
func fiche_moi() -> Dictionary: return {"id": Net.id, "nom": Sauve.d.nom, "coul": int(Sauve.d.coul), "chap": int(Sauve.d.chap)}
func hall() -> void:
	_vide(); dec = Decor.new(); add_child(dec); dec.monte("foire", Rect2(-3, -5, 6, 7), 0, Sauve.d.ombres); Son.musique("menu"); Son.ambiance("foule"); placer(Vector3(0, 0, .5), 0)
	if Sauve.d.nom == "": ui.montre("nom")
	else: ui.montre("accueil")
	ouvre_ui()
func _vide() -> void:
	get_tree().paused = false; compte = 0
	if jeu: jeu.queue_free(); jeu = null
	if dec: dec.queue_free(); dec = null
	for q: Dictionary in spec.get("j", []):
		if q.has("av") and is_instance_valid(q.av): q.av.queue_free()
	spec = {}
	for m in mains: m.tient = false; m.gant.visible = true
func accueil() -> void:
	regle_gants()
	ui.montre("accueil")
	if not ui_ouverte:
		ouvre_ui()
func solo() -> void: reseau = false; Net.ferme(); salon = [fiche_moi()]; ui.montre("jeux")
func heberge() -> void: reseau = true; salon = [fiche_moi()]; sel = {}; vus = {}; perso_net = {}; ui.montre("attente", "Création de la partie…"); Net.heberger()
func rejoint(c: String) -> void: reseau = true; salon = []; sel = {}; t_debut = Net.now(); ui.montre("attente", "Connexion à la partie %s…" % c); Net.rejoindre(c)
func quitte_reseau() -> void:
	if reseau: Net.envoie("bye"); Net.ferme()
	reseau = false; salon = [fiche_moi()]
	if jeu: await fondu(1); hall(); await fondu(0)
	else: accueil()
func _etat_net(e: String) -> void:
	if not reseau: return
	if e == "ok" and Net.hote and not jeu and ui.page == "attente": Son.joue("valide"); ui.montre("salon")
	elif e == "echec": reseau = false; Net.ferme(); salon = [fiche_moi()]; ui.montre("message", "Impossible de joindre le serveur. Vérifie la connexion internet du casque, puis réessaie.")
func _coupe(tx: String) -> void:
	Net.ferme(); reseau = false; salon = [fiche_moi()]
	if jeu: hall()
	ui.montre("message", tx)
	if not ui_ouverte:
		ouvre_ui()
func annonce_sel(id: String) -> void:
	sel = {"jeu": id, "cours": false}
	if reseau and Net.hote:
		Net.envoie("sel", sel)
func maj_perso() -> void:
	if reseau and not Net.hote and sel.has("jeu"):
		Net.envoie("perso", [sel.jeu, mon_perso(sel.jeu)])
func mon_perso(id: String) -> Dictionary:
	var d := {}
	for q: Dictionary in Cat.jeu(id).opts:
		if q.p:
			d[q.id] = Sauve.opt(id, q.id, q.def)
	return d
func demande_jeu(id: String, lieu: String) -> void:
	var jn := Cat.jeu(id); var os := {}; var l := []
	for q: Dictionary in jn.opts:
		if not q.p:
			os[q.id] = Sauve.opt(id, q.id, q.def)
	var ps: Array = salon.duplicate(true)
	if ps.size() > jn.max:
		for k in rot2 % ps.size():
			ps.append(ps.pop_front())
	rot2 += 1; ps = ps.slice(0, jn.max)
	for p: Dictionary in ps: p["ordi"] = false; p["perso"] = mon_perso(id) if p.id == Net.id else perso_net.get(p.id, {}).get(id, {}); l.append(p)
	var nb := 0
	if jn.bots == 1 and l.size() < 2 and os.get("niv", 0) < 3: nb = 1
	elif jn.bots == 2:
		nb = [0, 1, 2, 3, 5][os.bots]
		if l.size() < 2 and nb == 0:
			nb = 1
	var ns := Cat.NOMS.duplicate(); ns.shuffle()
	for k in nb:
		if l.size() >= maxi(jn.max, 6 if jn.bots == 2 else 0): break
		var pb := {}
		for q: Dictionary in jn.opts:
			if q.p:
				pb[q.id] = randi() % q.val.size()
		if l[0].perso.has("coul"):
			while pb.coul == l[0].perso.coul:
				pb.coul = randi() % 12
		l.append({"id": -k - 1, "nom": ns[k], "coul": randi() % 12, "chap": 1 + randi() % 6, "ordi": true, "perso": pb})
	var s := {"jeu": id, "lieu": lieu, "o": os, "graine": randi() & 0xffffff, "j": l}
	if reseau: sel = {"jeu": id, "cours": true}; Net.envoie("go", s)
	lance_jeu(s)
func relance() -> void:
	if spec.has("jeu"):
		demande_jeu(spec.jeu, spec.lieu)
func retour_salon() -> void:
	if reseau: Net.envoie("salonr"); sel = {}
	_retour()
func _retour() -> void:
	await fondu(1); hall(); ui.montre("jeux" if hote() else "salon"); fondu(0)
func lance_jeu(s: Dictionary) -> void:
	if occupe: return
	occupe = true; ferme_ui(); Son.joue("valide"); await fondu(1, .2); _vide(); spec = s; await get_tree().process_frame
	var g: Jeu = load("res://src/jeux/" + s.jeu + ".gd").new(); g.app = self; g.id = s.jeu; g.o = s.o; g.graine = s.graine; g.R.seed = s.graine; g.j = s.j; g.moi = -1
	for k in g.j.size():
		g.j[k]["slot"] = k
		if g.j[k].id == Net.id:
			g.moi = k
	dec = Decor.new(); g.dec = dec; dec.id = s.lieu; dec.i = Decor.L[s.lieu]; dec.interieur = dec.i.get("int", false); add_child(dec); dec.monte(s.lieu, g.zone(), g.couloir(), Sauve.d.ombres); PhysicsServer3D.area_set_param(get_viewport().world_3d.space, PhysicsServer3D.AREA_PARAM_GRAVITY, 9.81)
	jeu = g; g.plat_m = g.plat().get("m", "lance"); add_child(g); g.process_mode = Node.PROCESS_MODE_PAUSABLE; dec.process_mode = Node.PROCESS_MODE_PAUSABLE
	for k in g.j.size():
		if k == g.moi: continue
		var a := Avatar.new(g.j[k]); add_child(a); g.j[k]["av"] = a
	g.prepare()
	for k in g.j.size():
		if g.j[k].ordi:
			_pose_repos(k)
	placer(g.place(g.moi) if g.moi >= 0 else Vector3(g.zone().end.x + 1.5, 0, 0), g.angle(g.moi) if g.moi >= 0 else .6); Son.musique(s.lieu); Son.ambiance(dec.i.amb); await get_tree().process_frame; await get_tree().process_frame; occupe = false; compte = 3.001; annonce(Cat.jeu(s.jeu).nom, Cat.jeu(s.jeu).aide if not plat else "", 4); fondu(0, .4)
func _pose_repos(k: int) -> void: pose_bot(k, jeu.place(k), jeu.angle(k))
func pose_bot(k: int, p: Vector3, yaw := 0.0, g := Vector3(-.24, 1.0, -.22), d := Vector3(.24, 1.0, -.22), h := 1.62) -> void:
	if not jeu.j[k].has("av"): return
	var b := Basis(Vector3.UP, yaw); var q := b.get_rotation_quaternion(); jeu.j[k].av.recoit([p + Vector3(0, h, 0), q, p + b * g, q, p + b * d, q])
func resultats(sc: Array, petit: bool, unite: String, rec: String) -> void:
	var l := []
	for k in jeu.j.size(): l.append({"nom": jeu.j[k].nom, "s": sc[k], "k": k, "tx": "%s %s" % [str(int(sc[k])), unite]})
	l.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.s < b.s if petit else a.s > b.s)
	for k in l.size(): l[k]["rang"] = k + 1 if k == 0 or l[k].s != l[k - 1].s else l[k - 1].rang
	var nr := false; var mo: int = jeu.moi
	if mo >= 0 and rec != "" and sc[mo] > 0: nr = Sauve.record(jeu.id + "|" + rec, Sauve.d.nom, sc[mo], petit)
	var gagne: bool = l.size() == 1 or l[0].k == mo; var titre: String = "Bien joué !" if l.size() == 1 else ("Égalité !" if l[1].rang == 1 else ("Tu as gagné !" if gagne else "%s a gagné" % l[0].nom))
	annonce(titre, "", 2.4); Son.joue("victoire" if gagne else "defaite", .8)
	if gagne: Son.joue("bravo", .7); confettis()
	var jj := jeu; await get_tree().create_timer(2.6).timeout
	if not is_instance_valid(jj) or not jeu or jeu != jj or occupe: return
	if reseau and Net.hote: sel = {"jeu": jeu.id, "cours": false}; Net.envoie("sel", sel)
	ui.montre("resultats", {"l": l, "titre": titre, "rec": nr}); ouvre_ui()
func confettis() -> void:
	for c: int in [0, 2, 4, 7]:
		var q := CPUParticles3D.new(); var m := QuadMesh.new(); m.size = Vector2(.035, .022); var mt := (Mat.couleur(Cat.coul(c), "uni") as StandardMaterial3D).duplicate() as StandardMaterial3D; mt.cull_mode = BaseMaterial3D.CULL_DISABLED; m.material = mt; q.mesh = m; q.one_shot = true; q.amount = 40; q.lifetime = 3.2; q.explosiveness = .85; q.direction = Vector3.UP; q.spread = 35; q.initial_velocity_min = 2; q.initial_velocity_max = 4.5; q.gravity = Vector3(0, -2.4, 0); q.damping_min = .4; q.damping_max = 1; q.angular_velocity_max = 500; q.angle_max = 360; jeu.add_child(q); var f := -cam.global_basis.z; q.global_position = pos_joueur() + Vector3(f.x, 0, f.z).normalized() * 2.2 + Vector3(0, .6, 0); q.emitting = true; q.finished.connect(q.queue_free)
# ------------------------------------------------ réseau
func envoie_jeu(ty: String, d: Variant) -> void:
	if reseau:
		Net.envoie("j", [ty, d])
func _rang(id: int) -> int:
	if jeu:
		for k in jeu.j.size():
			if jeu.j[k].id == id:
				return k
	return -1
func _reseau(dt: float) -> void:
	if not reseau or Net.etat != "ok": return
	var t := Net.now(); t_vie += dt
	if Net.hote:
		if t_vie > 2.5:
			t_vie = 0; Net.envoie("salon", salon)
			for q: Dictionary in salon.duplicate():
				if q.id != Net.id and t - vus.get(q.id, t) > 20:
					_depart(q.id)
	else:
		var dedans := salon.any(func(q: Dictionary) -> bool: return q.id == Net.id)
		if not dedans:
			t_hello += dt
			if t_hello > 1.2: t_hello = 0; Net.envoie("hello", fiche_moi())
			if t - t_debut > 14: _coupe("Aucune partie trouvée avec ce code. Vérifie les chiffres et que ton ami a bien hébergé la partie.")
		elif t_vie > 2.5: t_vie = 0; Net.envoie("vie")
		if dedans and t - vus.get("h", t) > 25: _coupe("La connexion avec l'hôte est perdue.")
	if jeu and jeu.moi >= 0:
		t_pose += dt
		if t_pose > .083: t_pose = 0; Net.envoie("p", [cam.global_position if not plat else hist_pos + Vector3(0, 1.62, 0), cam.global_basis.get_rotation_quaternion(), mains[0].global_position, mains[0].vise.basis.get_rotation_quaternion(), mains[1].global_position, mains[1].vise.basis.get_rotation_quaternion()])
func _depart(id: int) -> void:
	salon = salon.filter(func(q: Dictionary) -> bool: return q.id != id); Net.envoie("salon", salon); var k := _rang(id)
	if k >= 0: annonce("%s est parti" % jeu.j[k].nom, "", 2); jeu.j[k].id = -99 - k; jeu.parti(k)
	if ui.page == "salon": ui.montre("salon")
func _propre(d: Variant) -> Dictionary:
	if not d is Dictionary: return {}
	return {"id": 0, "nom": str(d.get("nom", "?")).left(12), "coul": clampi(int(d.get("coul", 0)), 0, 11), "chap": clampi(int(d.get("chap", 0)), 0, 6)}
func _recu(ty: String, de: int, d: Variant) -> void:
	if not reseau: return
	vus[de] = Net.now()
	if ty == "p":
		var k := _rang(de)
		if k >= 0 and jeu.j[k].has("av"): jeu.j[k].av.recoit(d)
		return
	if ty == "j":
		if jeu and d is Array and d.size() == 2 and d[0] is String:
			var k := _rang(de)
			if k >= 0:
				jeu.recu(k, d[0], d[1])
		return
	if Net.hote:
		match ty:
			"hello":
				if not salon.any(func(q: Dictionary) -> bool: return q.id == de):
					if salon.size() >= 6: Net.envoie("plein", de); return
					var f := _propre(d)
					if f.is_empty():
						return
					f.id = de
					salon.append(f)
					Son.joue("piece")
					if ui.page == "salon":
						ui.montre("salon")
				Net.envoie("salon", salon); Net.envoie("sel", sel)
			"perso":
				if d is Array and d.size() == 2 and d[1] is Dictionary:
					if not perso_net.has(de):
						perso_net[de] = {}
			"bye": _depart(de)
		if ty == "perso" and perso_net.has(de): perso_net[de][str(d[0])] = d[1]
		return
	var hid: int = salon[0].id if salon.size() else 0
	if ty == "salon" and d is Array and d.size() > 0 and d[0] is Dictionary and d[0].get("id") == de:
		vus["h"] = Net.now(); var av := salon.size(); var etait := salon.any(func(q: Dictionary) -> bool: return q.id == Net.id); salon = d; var suis := salon.any(func(q: Dictionary) -> bool: return q.id == Net.id)
		if suis and not etait: Son.joue("valide"); ui.montre("salon")
		elif suis and av != d.size() and ui.page == "salon": ui.montre("salon")
		elif etait and not suis: t_debut = Net.now()
		if etait and suis and av > d.size() and jeu:
			for k in jeu.j.size():
				var i: int = jeu.j[k].id
				if i > 0 and i != Net.id and not salon.any(func(q: Dictionary) -> bool: return q.id == i):
					jeu.j[k].id = -99 - k
					jeu.parti(k)
		return
	if ty == "plein" and d == Net.id: _coupe("Cette partie est déjà complète (6 joueurs)."); return
	if de != hid: return
	match ty:
		"sel":
			if d is Dictionary:
				var ch: bool = sel.get("jeu", "") != d.get("jeu", ""); sel = d
				if sel.has("jeu") and Cat.jeu(str(sel.jeu)).is_empty(): sel = {}
				if ch: maj_perso()
				if ui.page in ["salon", "perso"] and ch: ui.montre("salon")
		"go":
			if d is Dictionary and not Cat.jeu(str(d.get("jeu", ""))).is_empty() and Decor.L.has(d.get("lieu", "")) and d.get("j") is Array:
				sel = {"jeu": d.jeu, "cours": true}
				lance_jeu(d)
		"salonr":
			sel = {}
			if jeu:
				_retour()
		"bye": _coupe("L'hôte a quitté la partie.")
