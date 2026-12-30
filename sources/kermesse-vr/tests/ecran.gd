extends Node
## Joue sur écran plat, comme à la souris : --plat --script=ecran --jeu=a,b --lieu= --fin= --photo=t
var app: Node; var a := {}; var g: Jeu; var pl: Plat; var occ := false
func im(n := 1) -> void:
	for k in n: await get_tree().process_frame
func _ready() -> void:
	await get_tree().create_timer(.3).timeout; Sauve.d.opts = {}; Sauve.d.rec = {}; Sauve.d.force = int(a.get("force", "1")); pl = app.plat; pl.set_process_input(false); pl.tactile = a.has("tactile")
	for id: String in (a.jeu as String).split(","): await joue(id)
	get_tree().quit()
func joue(id: String) -> void:
	var brut := id; id = id.get_slice("|", 0)
	for q: String in (a.get("opts", "") as String).split(",", false):
		var z := q.split("="); Sauve.met_opt(id, z[0], int(z[1]))
	var l: String = a.get("lieu", "jardin")
	if "|" in brut: l = brut.get_slice("|", 1)
	if not l in Cat.lieux(id): l = Cat.lieux(id)[0]
	RenderingServer.render_loop_enabled = false; app.demande_jeu(id, l); await get_tree().create_timer(.7).timeout; g = app.jeu; var fin := float(a.get("fin", 40)); var ph: Array = Array((a.get("photo", "") as String).split(",", false)); var t := 0.0; occ = false; var np := 0
	while t < fin and is_instance_valid(g) and not g.fini:
		await im(); t += 1.0 / 60
		if ph.size() and t > float(ph[0]):
			ph.pop_front(); RenderingServer.render_loop_enabled = true
			if a.has("nohud"): pl.hud.modulate.a = 0; pl.rep.visible = false; pl.arc_m.clear_surfaces()
			for k in 3:
				if a.has("nohud"): pl.rep.visible = false; pl.arc_n.visible = false
				await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("/tmp/ess/e_%s_%d.png" % [id, np]); np += 1; RenderingServer.render_loop_enabled = false
		if g.lance and not occ and pl.prof.size(): _go(id)
	print("ECRAN %s : fini=%s temps=%d scores=%s" % [id, g.fini, int(t), str(g.get("pts") if g.get("pts") else g.get("sc"))]); pl.clic = false; pl.clic2 = false
	await get_tree().create_timer(3.5 if g.fini else .1).timeout; app.ferme_ui()
func _go(id: String) -> void:
	occ = true
	if has_method("e_" + id): await call("e_" + id)
	else:
		var c: Variant = g.call("cible_test") if g.has_method("cible_test") else null
		if c is Vector3: await tir(c)
		else: await im(5)
	occ = false
func vers(c: Vector3) -> void:
	if pl.prof.get("m", "") == "vise":
		var o: Vector3 = app.cam.global_position; var d := (c - o).normalized(); pl.look = Vector2(wrapf(atan2(-d.x, -d.z) - app.hist_yaw, -PI, PI), asin(d.y) - pl.prof.get("pitch", 0.0))
	elif not app.cam.is_position_behind(c): pl.cur = app.cam.unproject_position(c)
func tir(c: Vector3, f := .7) -> void: ## vise puis dose
	if not g.peut(): await im(); return
	for k in 6: vers(c); await im()
	pl.clic = true; await im(2); var n := 0
	while pl.charge < f and n < 90: vers(c); await im(); n += 1
	pl.clic = false; await im(8)
func e_petanque() -> void: await tir(g.cible_p())
func e_palet() -> void: await tir(g.cible_p())
func e_molkky() -> void: await tir(g.q[3].global_position)
func e_bowling() -> void: await tir(Vector3(.07, 0, -16))
func e_bord() -> void: await tir(Vector3(0, .86, g.zf + .12))
func e_basket() -> void: await tir(g.pan[0].global_position); await im(30)
func e_chamboule() -> void:
	for b: RigidBody3D in g.bo:
		if not b.get_meta("bas", true): await tir(b.global_position); return
	await im()
func e_haches() -> void: await tir(g.cib[0].global_position); await im(40)
func e_arc() -> void:
	var c: Vector3 = g.cib[0].global_position if g.cib[0] is Node3D else Vector3(0, 1.4, -10)
	vers(c + Vector3(0, .35, 0)); pl.clic = true; await im(70); pl.clic = false; await im(20)
func e_balltrap() -> void:
	if g.pl.size(): vers(g.pl[0].n.position + g.pl[0].v * .06); await im(2); pl.clic = true; await im(2); pl.clic = false; await im(12)
	else: await im()
func e_sniper() -> void:
	for q: Dictionary in g.cib:
		if q.mort <= 0: pl.clic2 = true; vers(q.n.global_position); await im(25); vers(q.n.global_position); await im(1); pl.clic = true; await im(2); pl.clic = false; await im(30); return
	await im()
func e_fps() -> void:
	for i: int in g.bots: vers(g.bots[i].p + Vector3(0, 1.3, 0)); pl.clic = true; await im(4); pl.clic = false; await im(6)
func e_hockey() -> void: vers(Vector3(g.pp[0].p.x, .8, maxf(g.pp[0].p.y, .3) + g.ZC + .05 - .1 * float(Engine.get_process_frames() % 40 < 12))); await im()
func e_taupes() -> void:
	for q: Dictionary in g.get("tr"):
		if q.e == 1 and q.ty != 2 and q.h > .5: vers(q.p + Vector3(0, .07, 0)); await im(2); pl.clic = true; await im(3); pl.clic = false; await im(9); return
	await im()
func e_fruits() -> void:
	for q: Dictionary in g.fr:
		if not q.b and q.n.position.y > 1.0:
			var p: Vector3 = q.n.position; vers(p + Vector3(-.25, .1, 0)); await im(2); pl.clic = true; await im(); vers(p); await im(); vers(p + Vector3(.25, 0, 0)); await im(); pl.clic = false; return
	await im()
func e_ping() -> void:
	var p: Vector3 = g.p; vers(p); pl.clic = Engine.get_process_frames() % 30 < 3; await im()
func e_flipper() -> void:
	pl.bout.erase("a")
	if Engine.get_process_frames() % 240 < 60: pl.bout["a"] = true
	pl.clic = Engine.get_process_frames() % 50 < 12; pl.clic2 = pl.clic; await im()
func e_foot() -> void:
	if g.moi == g.tireur and g.ph == "attend": vers(Vector3(1.6, 1.0, -11)); await im(5); vers(Vector3(1.6, 1.0, -11)); pl.clic = true; await im(44); pl.clic = false; await im(20)
	elif g.moi != g.tireur: vers(Vector3(g.p.x, g.p.y, -10.5)); await im()
	else: await im()
func e_billard() -> void:
	if g.ph == "vise" and g.courant == g.moi:
		var c := Vector2.ZERO
		for q: Dictionary in g.bl:
			if q.on and q.k > 0: c = q.p; break
		vers(g.w3(c)); await im(4); pl.clic = true; await im(60); pl.clic = false; await im(20)
	else: await im()
func e_anneaux() -> void: await tir(g.bout[0][[8, 14, 19, 3][g.faits % 4]][0] + Vector3(0, .28, 0)); await im(20)
func e_catapulte() -> void: await tir(g.cible_test()); await im(60)
func e_lancepierre() -> void:
	for q: Dictionary in g.bal_l:
		if q.ty != 7 and q.y > 1.0 and q.y < 2.1:
			pl.clic = true
			for k in 30:
				if is_instance_valid(q.n): vers(q.n.position + Vector3(0, q.v * .12, 0))
				await im()
			pl.clic = false; await im(6); return
	await im()
func e_stand() -> void:
	for q: Dictionary in g.cib:
		if q.mort <= 0 and q.n.visible: vers(q.n.position + Vector3(0, .05, 0)); await im(2); pl.clic = true; await im(2); pl.clic = false; await im(14); return
	await im()
func e_pieces() -> void: vers(Vector3(sin(float(Engine.get_process_frames())) * .3, 1.4, g.ZA - .4)); await im(2); pl.clic = true; await im(2); pl.clic = false; await im(40)
func e_bulles() -> void:
	for q: Dictionary in g.bu:
		if q.ty != 5 and q.e >= 1: pl.clic = true; vers(q.p); await im(3); return
	await im()
func e_baseball() -> void:
	if g.ph == "arrive":
		var ti: float = (g.z0 - g.p.z) / maxf(g.v.z, 1); vers(Vector3(g.p.x, g.h_vis, g.z0))
		if ti < .03: pl.clic = true; await im(3); pl.clic = false; await im(5)
	await im()
func e_attrape() -> void:
	var m := 9.0; var c: Variant = null
	for q: Dictionary in g.ob:
		if q.ty != 6 and q.p.y > .9 and q.p.y < m: m = q.p.y; c = q.p
	if c != null: vers(Vector3(c.x, 1.2, -.75))
	await im()
func e_rythme() -> void:
	for q: Dictionary in g.no:
		if q.ty != 3 and absf(q.t - g.tc) < .03: vers(g.voie(q.k)); pl.clic = true; await im(2); pl.clic = false; return
	await im()
func e_simon() -> void:
	if g.ph == "joue": vers(g._p(0, g.suite[g.ix])); await im(2); pl.clic = true; await im(2); pl.clic = false; await im(14)
	else: await im()
func e_paires() -> void:
	if g.ph == "choix" and g.courant == g.moi and g.fin_t < 0:
		var k: int = g._ia(); vers(g.car[k].p); await im(2); pl.clic = true; await im(2); pl.clic = false; await im(20)
	else: await im()
func e_puissance4() -> void:
	if g.ph == "choix" and g.courant == g.moi and g.t_ph > .4: var c: int = g._ia(); vers(g._pt(c, 5)); await im(3); pl.clic = true; await im(2); pl.clic = false; await im(10)
	else: await im()
func e_marteau() -> void:
	if g.ph == "pret" and g.h > .97: pl.clic = true; await im(2); pl.clic = false; await im(20)
	await im()
func e_fil() -> void:
	if not g.pris: vers(g._pt(0)); await im(8); pl.clic = true; await im(4); pl.clic = false
	else: vers(g._pt(g.u + .012)); await im()
func e_canards() -> void:
	for q: Dictionary in g.can:
		if q.e == 0 and q.ty != 5 and g.pris.is_empty() and q.n.position.z > -1.2:
			for k in 40:
				if q.e != 0: break
				vers(q.n.transform * Vector3(.045, .165, 0)); pl.clic = k > 6; await im()
			pl.clic = false; await im(14); return
	await im()
func e_tour() -> void:
	var x := absf(fmod(g.dph, 2.8) - 1.4) - .7; x *= -1.2; var c: float = g.pile[-1].p.x if g.axe == 0 else g.pile[-1].p.z
	if absf(x - c) < .012: pl.clic = true; await im(2); pl.clic = false; await im(4)
	await im()
func e_labyrinthe() -> void: ## suit le chemin le plus court
	if a.has("dbg"): print(g.p, " ", g.v, " ", g.inc, " ", g.nv_t, " ", g.but)
	var w: int = g.nc; var d := {}; var f := [Vector2i(g.but)]; d[f[0]] = 0
	while f.size():
		var q: Vector2i = f.pop_front()
		for z: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var r := q + z
			if not d.has(r) and not g._mur(r.x, r.y) and g.g[r.y][r.x] != "O": d[r] = d[q] + 1; f.append(r)
	for k in 30:
		if not is_instance_valid(g) or w != g.nc: return
		var q := Vector2i(roundi(g.p.x), roundi(g.p.y)); var b := q
		for z: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if d.get(q + z, 999) < d.get(b, 999):
				b = q + z
		var v: Vector2 = (Vector2(b) - g.p) * 1.2 - g.v * .35; pl.cur = pl.taille * (Vector2(.5, .5) + v.limit_length(.8) / 2.2); await im()
func e_luge() -> void:
	var c := 0.0; var b := 99.0
	for q: Array in g.piec:
		if q[0] > g.ps[0] + 1 and q[0] < b + g.ps[0]:
			b = q[0] - g.ps[0]
			c = q[1]
	for q: Array in g.obs:
		if q[0] > g.ps[0] and q[0] < g.ps[0] + 9 and absf(q[1] - c) < .9:
			c = q[1] + (1.4 if q[1] < 0 else -1.4)
	pl.cur.x = pl.taille.x * (.5 + clampf((c - g.x) * .5, -.3, .3)); await im()
func e_pince() -> void:
	if g.ph == "libre":
		var b: RigidBody3D = g.pel[0]
		for q: RigidBody3D in g.pel:
			if q.position.y > b.position.y:
				b = q
		for k in 90: vers(Vector3(b.position.x, .92, b.position.z)); await im()
		pl.clic = true; await im(2); pl.clic = false; await im(30)
	await im()
func e_curling() -> void:
	await tir(g.cible_p())
	for k in 200:
		if g.ph == "vol": pl.cur.x = pl.taille.x * (.5 + .2 * sin(k * .5))
		await im()
