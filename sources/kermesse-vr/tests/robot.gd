extends Node
## Joue avec de fausses mains, comme une personne : --jeu=a,b --lieu= --fin=secondes --photo=t1,t2
var app: Node; var a := {}; var g: Jeu; var d: Main; var gg: Main; var occ := false; var tps := 0.0; var ph := 0
func pose_m(m: Main, p: Vector3, dir := Vector3.FORWARD, trig := -1.0, grip := -1.0) -> void:
	var z := -dir.normalized(); var up := Vector3.UP if absf(z.y) < .95 else Vector3.BACK; var x := up.cross(z).normalized(); m.vise = Transform3D(Basis(x, z.cross(x), z), p); m.global_transform = Transform3D(m.vise.basis * Forme.rot(.7), p)
	if trig >= 0: m.gach = trig
	if grip >= 0: m.poig = grip
func im() -> Signal: return get_tree().process_frame
func _ready() -> void:
	await get_tree().create_timer(.2).timeout; Sauve.d.opts = {}; Sauve.d.rec = {}; Sauve.d.force = 1; d = app.main_forte(); gg = app.main_faible()
	for id: String in (a.jeu as String).split(","): await joue(id)
	get_tree().quit()
func joue(id: String) -> void:
	for q: String in (a.get("opts", "") as String).split(",", false): var z := q.split("="); Sauve.met_opt(id, z[0], int(z[1]))
	var l: String = a.get("lieu", "jardin")
	if not l in Cat.lieux(id):
		l = "jardin"
	app.reseau = false; app.salon = [app.fiche_moi()]; app.demande_jeu(id, l); await get_tree().create_timer(.7).timeout; g = app.jeu; var fin := float(a.get("fin", 60)); var ps: Array = Array((a.get("photo", "") as String).split(",", false)); tps = 0; occ = false; RenderingServer.render_loop_enabled = false
	while tps < fin and not g.fini:
		await im(); tps += get_process_delta_time()
		if ps.size() and tps > float(ps[0]):
			ps.pop_front()
			if a.has("vue"):
				var v: PackedStringArray = a.vue.split(",")
				app.cam.global_position = Vector3(float(v[0]), float(v[1]), float(v[2]))
				app.cam.look_at(Vector3(float(v[3]), float(v[4]), float(v[5])))
				if g.id == "fps":
					for q: Dictionary in g.get("bots").values():
						if q.mort <= 0: app.cam.global_position = q.p + Vector3(0, 1.6, 0) + Basis(Vector3.UP, q.y) * Vector3(.7, .1, -1.7); app.cam.look_at(q.p + Vector3(0, 1.3, 0)); break
				pass
				if not a.has("ann"):
					app.ann.visible = false
					app.ann2.visible = false
			RenderingServer.render_loop_enabled = true
			for k in 3:
				await RenderingServer.frame_post_draw
			print("TRI ", id, " ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), " appels ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
			get_viewport().get_texture().get_image().save_png("/tmp/ess/r_%s_%d.png" % [id, ps.size()])
			RenderingServer.render_loop_enabled = false
			if a.has("vue"):
				app.cam.position = Vector3(0, 1.65, 0)
				app.cam.rotation = Vector3.ZERO
		if g.lance and not occ and has_method("j_" + id): occ = true; await call("j_" + id); occ = false
	print("%s : fini=%s temps=%d scores=%s" % [id, g.fini, int(tps), str(g.get("pts") if g.get("pts") else g.get("sc"))])
	await get_tree().create_timer(3.5 if g.fini else .1).timeout; app.ferme_ui()
func lancer(m: Main, fin: Vector3, v: Vector3, w := 0.0, dur := .22) -> void: ## prend au départ puis lâche en « fin » avec la vitesse v
	var dt := 1.0 / 60; var k := int(dur / dt); m.gach = 0; pose_m(m, fin - v * dur); await im(); await im(); m.gach = 1; await im(); await im()
	for i in k + 1:
		pose_m(m, fin - v * (dur - i * dt), Vector3.FORWARD.rotated(Vector3.RIGHT, w * (dur - i * dt)))
		if i == k:
			m.gach = 0
		await im()
	for i in 4: await im()
func tours() -> void:
	if g.courant != g.moi or g.ph != "prend" or g.t_ph < .5: return
	var q: Dictionary = g.ia(g.moi); var v: Vector3 = q.v
	match g.id:
		"bowling": v /= 1.25 * g.gain()
		"bord": v /= .95
		_: v /= g.gain()
	var p: Vector3 = q.pos.origin - Vector3(0, 0, 0); await lancer(d, p, v, 0.0, .15 if g.id == "bord" else .22)
func j_petanque() -> void: await tours()
func j_molkky() -> void: await tours()
func j_palet() -> void: await tours()
func j_bord() -> void: await tours()
func j_bowling() -> void: await tours()
func j_arc() -> void:
	var b := Vector3(.0, 1.45, -.35); var c: Vector3 = g.cib[g.moi].global_position if g.o.cible != 2 else (g.ball.filter(func(x: Node3D) -> bool: return x.visible) + [g.cib[0]])[0].global_position; var v := 9 + .6 * 46.0; var L := b.distance_to(c); var tv := L / v; var dir := (c + Vector3(-g.ventv.x * .5 * tv * tv, .5 * g.dec.gravite() * tv * tv, 0) - b).normalized(); pose_m(gg, b, dir); d.gach = 0
	pose_m(d, b - dir * .19); await im(); await im(); d.gach = 1; await im(); await im()
	for k in 16: pose_m(d, b - dir * (.19 + .6 * k / 15.0)); await im()
	for k in 5: await im()
	d.gach = 0
	for k in 50:
		await im()
func j_basket() -> void:
	var c: Vector3 = g.pan[g.moi].global_position
	var p := Vector3(g.x_de(g.moi) + .1, 1.9, -.35)
	var v := g.bal(p, c + Vector3(0, .0, 0), .7, g.dec.gravite())
	await lancer(d, p, v / (g.gain() * .92 + .12))
	for k in 12:
		await im()
func j_chamboule() -> void:
	var c := Vector3.ZERO
	for b: RigidBody3D in g.bo:
		if not b.get_meta("bas", true) and b.position.y < 1.2:
			c = b.position
	if c == Vector3.ZERO: return
	var p := Vector3(.1, 1.5, -.4)
	var v := (c - p).normalized() * 9
	var tv := p.distance_to(c) / 9
	v.y += 4.9 * tv
	await lancer(d, p, v / (g.gain() * 1.25))
	for k in 40:
		await im()
func j_haches() -> void:
	var p := Vector3(.05, 1.65, -.45)
	var c := Vector3(0, 1.45 + (.29 if g.perso(0, "arme") == 0 else 0.0), -g.d)
	var s := 6.5
	var v := (c - p).normalized() * s
	v.y += .5 * 9.8 * p.distance_to(c) / s
	await lancer(d, p, v / g.gain(), 9)
	for k in 60:
		await im()
func j_fruits() -> void:
	var q := {}
	for f: Dictionary in g.fr:
		if not f.b and f.n.position.z > -1.35 and f.n.position.y > .8:
			q = f
	if q.is_empty(): return
	var c: Vector3 = q.n.position + q.v * .07; var h := Vector3(c.x, 1.0, c.z + .5)
	for k in 9: var u := (k - 4) / 4.0; var dir := (c + Vector3(u * .35, 0, 0) - h).normalized(); pose_m(d, h, dir); d.global_transform = d.vise; await im()
func j_taupes() -> void:
	for q: Dictionary in g.get("tr"):
		if q.e in [1, 2] and q.ty != 2 and q.h > .7:
			var c: Vector3 = q.p + Vector3(0, .13, 0)
			for k in 7:
				var y := .30 - k * .055
				d.global_transform = Transform3D(Basis.IDENTITY, c + Vector3(0, y + .078, .30))
				d.vise = d.global_transform
				await im()
			return
func j_sniper() -> void:
	var q := {}
	for z: Dictionary in g.cib:
		if z.mort <= 0:
			q = z
			break
	if q.is_empty() or g.t_rech > 0: return
	var p := Vector3(.05, 1.52, -.33)
	for k in 45: var c: Vector3 = q.n.global_position; var dir := (c - (p + Vector3(0, .115, 0))).normalized(); pose_m(d, p, dir, 0); pose_m(gg, p + dir * .4, dir, 0, 1); await im()
	d.gach = 1; await im(); d.gach = 0; await im()
func j_balltrap() -> void:
	if g.pl.is_empty(): return
	var q: Dictionary = g.pl[0]
	if q.n.position.y < 2.5:
		return
	var p := Vector3(.05, 1.5, -.3)
	for k in 5:
		if not is_instance_valid(q.n):
			return
		var c: Vector3 = q.n.position; c += q.v * (c.distance_to(p) / 260.0 + .016); pose_m(d, p, c - p - Vector3(0, .054, 0), 0); await im()
	d.gach = 1; await im(); d.gach = 0; await im()
func j_foot() -> void:
	if g.ph == "attend" and g.tireur == g.moi and g.t_ph > 1:
		var v := Vector3(randf_range(-.3, .3), .0, -4.2)
		for k in 16:
			pose_m(d, Vector3(.0, .80, .55) + v * k / 60.0, v)
			await im()
	elif g.ph == "vol" and g.tireur != g.moi:
		var c: Vector3 = g.p + g.v * .05
		if g.p.z < -g.D + 2.5:
			pose_m(d, d.global_position.lerp(Vector3(c.x, c.y, -g.D + .8), .4), Vector3.BACK)
	else: pose_m(d, Vector3(.2, 1.1, app.pos_joueur().z - .2))
func j_hockey() -> void:
	var q: Dictionary = g.pp[0]
	var c := Vector2(q.p.x * .5, .75)
	if q.p.y > .02 and q.v.y < .8:
		c = q.p + Vector2(0, -.02)
	var p := Vector3(c.x, .85, c.y + g.ZC); pose_m(d, d.global_position.move_toward(p, .03))
func j_ping() -> void:
	if g.ph == "service" and g.serv == g.moi:
		pose_m(gg, Vector3(-.1, 1.0, -.1))
		gg.gach = 1
		await im()
		await im()
		await im()
		for k in 6:
			pose_m(gg, Vector3(-.1, 1.0 + k * .03, -.1))
			if k == 5:
				gg.gach = 0
			await im()
		for k in 60:
			if g.v.y < 0 and g.p.y < 1.15:
				for z in 8:
					rk(Vector3(g.p.x, g.p.y, g.p.z + .15 - z * .05), 0)
					await im()
				return
			await im()
	elif g.ph == "jeu" and g.vers == g.moi and g.rebonds == 1 and g.p.z > g.ZC + g.HL - .1:
		for z in 8:
			rk(Vector3(g.p.x, g.p.y, g.p.z + .22 - z * .06), 0)
			await im()
	else: rk(Vector3(g.p.x, 1.0, .3), 0)
func j_flipper() -> void:
	d.gach = 0; gg.gach = 0
	for b: Dictionary in g.bil:
		if b.p.x > g.LX - .036 and b.p.y < .06 and b.v.length() < .2:
			d.a = true
			for k in 40:
				await im()
			d.a = false; await im(); return
		if b.p.y < .135 and b.p.y > .06 and b.v.y < .1:
			if b.p.x < -.018:
				gg.gach = 1
			else: d.gach = 1
			for k in 8: await im()
func j_billard() -> void:
	if g.ph != "vise" or g.courant != g.moi or g.t_ph < .5: return
	var c: Vector2 = g.bl[g._blanche()].p
	var q := {}
	for z: Dictionary in g.bl:
		if z.on and z.k != g._blanche() and (g.fr or z.k != 8):
			q = z
			break
	if q.is_empty(): q = g.bl[8]
	var dir := (q.p - c as Vector2).normalized()
	var dd := Vector3(dir.x, 0, dir.y)
	var h := Vector3(c.x, .95, c.y + g.ZC) - dd * .45
	d.gach = 0
	for k in 30:
		pose_m(d, h, dd)
		await im()
	d.gach = 1
	for k in 12:
		pose_m(d, h - dd * .012 * k, dd)
		await im()
	for k in 12: pose_m(d, h - dd * (.144 - k * .035), dd); await im()
	d.gach = 0; await im()
func j_fps() -> void:
	var o0: Vector3 = app.cam.global_position + Vector3(.1, -.2, -.1); var best := -1; var bd := 99.0
	for i: int in g.bots:
		if g.vivant(i):
			var t: Vector3 = g.tete(i)
			var dv := t - o0
			if dv.length() < bd and g._mur(o0, dv.normalized(), 60) > dv.length():
				bd = dv.length()
				best = i
	if best >= 0 and g.t_rech <= 0: pose_m(d, o0, g.tete(best) - Vector3(0, .3, 0) - o0, 1); await im(); d.gach = 0; await im(); await im()
	else: pose_m(d, o0, Vector3.FORWARD, 0); gg.stick = Vector2(sin(tps * .3), cos(tps * .5))

func rk(p: Vector3, _vz: float) -> void:
	d.global_transform = Transform3D(Forme.rot(0, PI / 2, 0), Vector3.ZERO); d.global_position = p - d.global_basis * Vector3(0, 0, -.135); d.vise = d.global_transform

# --- nouveaux jeux, au casque
func jets() -> void:
	if not g.peut(): return
	var p: Vector3 = g.place(g.moi) + Vector3(.25, g.bas_jet() if g.bas_jet() > 0 else 1.25, -.45); var v: Vector3 = g.jet(p + g.prise_o().origin, g.cible_test(), 1.0) / g.fac(); await lancer(d, p, v, 0.0, .15)
	for k in 20: await im()
func j_flechettes() -> void: await jets()
func j_anneaux() -> void: await jets()
func j_ricochets() -> void: await jets()
func j_frisbee() -> void: await jets()
func j_neige() -> void: await jets()
func j_skeeball() -> void: await jets()
func j_course() -> void: await jets()
func j_curling() -> void:
	await tours()
	for k in 60: pose_m(d, Vector3(.2 * sin(k * .8), 1, -.4)); await im()
func j_catapulte() -> void:
	if g.tirs >= g.nb or g.repos_t < 1.7: return
	var c: Vector3 = g.bras.global_transform * Vector3(0, 1.45, 0); pose_m(d, c); await im(); d.gach = 1; await im(); await im()
	for k in 20: pose_m(d, c.lerp(Vector3(0, .9, .62), k / 19.0), Vector3.FORWARD, 1.0); await im()
	d.gach = 0; await im()
	for k in 60: await im()
func j_lancepierre() -> void:
	for q: Dictionary in g.bal_l:
		if q.ty != 7 and q.y > 1.0 and q.y < 2.1:
			var o0 := Vector3(-.1, 1.35, -.5); var c: Vector3 = q.n.position + Vector3(0, q.v * .4 + .05, 0); var di := (c - o0).normalized(); pose_m(gg, o0, di); await im(); pose_m(d, gg.vise * Vector3(0, .18, .03), di); await im(); d.gach = 1; await im(); await im()
			for k in 12: pose_m(d, gg.vise * Vector3(0, .18, -.03 + .5 * k / 11.0), di, 1.0); await im()
			d.gach = 0; await im(); await im(); return
func j_stand() -> void:
	for q: Dictionary in g.cib:
		if q.mort <= 0 and q.n.visible and absf(q.x) < 1.5:
			pose_m(d, Vector3(.1, 1.4, -.3), q.n.position + Vector3(0, .02, 0) - Vector3(.1, 1.4, -.3), 0)
			await im()
			d.gach = 1
			await im()
			d.gach = 0
			for k in 16:
				await im()
			return
func j_pieces() -> void:
	pose_m(d, Vector3(sin(tps * 3) * .3, 1.4, -.7), Vector3.FORWARD, 0)
	await im()
	d.gach = 1
	await im()
	d.gach = 0
	for k in 40:
		await im()
func j_pince() -> void:
	if g.ph != "libre": return
	var b: RigidBody3D = g.pel[g.faits % g.pel.size()]
	for k in 120:
		var e := Vector2(b.position.x - g.x_de(0) - g.pi.x, b.position.z - g.ZC - g.pi.z); d.stick = Vector2(e.x, -e.y).limit_length(.1) * 10; await im()
	d.stick = Vector2.ZERO; d.gach = 1; await im(); d.gach = 0; await im()
func j_canards() -> void:
	for q: Dictionary in g.can:
		if q.e == 0 and q.ty != 5 and g.pris.is_empty() and q.n.position.z > -1.0:
			for k in 60:
				if q.e != 0: break
				var a: Vector3 = q.n.transform * Vector3(.045, .165, 0); pose_m(d, a + Vector3(0, .42 + maxf(0, .3 - k * .012), .62) - Vector3(0, .04, 0)); d.global_transform = d.vise; await im()
			for k in 30: d.vise.origin.y += .015; d.global_transform = d.vise; await im()
			return
func j_marteau() -> void:
	if g.ph != "pret" or g.faits >= g.nb: return
	for k in 14: var u := k / 13.0; pose_m(d, Vector3(0, lerpf(1.5, .72, u * u), -.27), Vector3(0, lerpf(1.2, -.45, u), -1)); d.global_transform = d.vise; await im()
func j_bulles() -> void:
	for q: Dictionary in g.bu:
		if q.ty != 5 and q.e >= 1:
			var a: Vector3 = d.global_position
			for k in 6:
				pose_m(d, a.lerp(q.p + Vector3(0, 0, .07), k / 5.0))
				d.global_transform = d.vise
				await im()
			return
func j_attrape() -> void:
	var m := 9.0
	for q: Dictionary in g.ob:
		if q.ty != 6 and q.p.y > .95 and q.p.y < m:
			m = q.p.y
			pose_m(d, Vector3(q.p.x, .93, -.62))
			pose_m(gg, Vector3(-2, 1, 0))
func j_rythme() -> void:
	for q: Dictionary in g.no:
		if q.ty != 3 and absf(q.t - g.tc) < .06:
			var m: Main = app.mains[0] if q.ty == 0 or (q.ty == 2 and q.k < 2) else app.mains[1]
			for k in 4:
				pose_m(m, g.voie(q.k) + Vector3(0, 0, .35 - k * .11))
				m.global_transform = m.vise
				await im()
			return
func j_simon() -> void:
	if g.ph != "joue": return
	var c: Vector3 = g._p(0, g.suite[g.ix])
	for z: float in [.4, .25, .1, .1, .4]:
		pose_m(d, c + Vector3(0, .02, z))
		d.global_transform = d.vise
		await im()
	for k in 10: await im()
func j_paires() -> void:
	if g.ph == "choix" and g.courant == g.moi and g.fin_t < 0:
		var k: int = g._ia()
		pose_m(d, Vector3(.2, 1.2, 0), g.car[k].p - Vector3(.2, 1.2, 0), 0)
		await im()
		await im()
		d.gach = 1
		await im()
		d.gach = 0
		for z in 10:
			await im()
func j_puissance4() -> void:
	if g.ph == "choix" and g.courant == g.moi and g.t_ph > .4: var c: int = g._ia(); pose_m(d, Vector3(.2, 1.3, 0), g._pt(c, 5) - Vector3(.2, 1.3, 0), 0); await im(); await im(); d.gach = 1; await im(); d.gach = 0; await im()
func j_tour() -> void:
	var x := absf(fmod(g.dph, 2.8) - 1.4) - .7; x *= -1.2; var c: float = g.pile[-1].p.x if g.axe == 0 else g.pile[-1].p.z
	if absf(x - c) < .012: d.gach = 1; await im(); await im(); d.gach = 0; await im()
func j_fil() -> void:
	if not g.pris: pose_m(d, Vector3(0, 1.5, -.3))
	var x: Vector3 = g._tan(g.u if g.pris else 0.0); var z := (Vector3(0, -1, .5) - x * Vector3(0, -1, .5).dot(x)).normalized(); var b := Basis(x, z.cross(x), z); d.global_transform = Transform3D(b, g._pt(g.u + .010 if g.pris else 0.0) + z * .16); d.vise = d.global_transform
func j_labyrinthe() -> void: d.global_basis = Forme.rot(.25 * sin(tps), 0, .25 * cos(tps * 1.3))
func j_baseball() -> void:
	if g.ph != "arrive": return
	var ti: float = (g.z0 - g.p.z) / maxf(g.v.z, 1); pose_m(d, Vector3(-.55, g.h_vis, -.25), Vector3(1, 0, .8)); d.global_transform = d.vise
	if ti < .14:
		for k in 14:
			var an := lerpf(.7, -1.6, k / 13.0)
			pose_m(d, Vector3(-.55, g.h_vis - .03, -.25), Vector3(cos(an), .0, sin(an)))
			d.global_transform = d.vise
			await im()
func j_luge() -> void:
	var c := 0.0
	for q: Array in g.obs:
		if q[0] > g.ps[0] and q[0] < g.ps[0] + 9 and absf(q[1] - g.x) < .9:
			c = q[1] + (1.4 if q[1] < 0 else -1.4)
	d.stick = Vector2(clampf(c - g.x, -1, 1), 0)
