extends Jeu
var nl := 3; var nc := 4; var car: Array = []; var sc: Array = []; var courant := 0; var ph := ""; var t_ph := 0.0; var ouv: Array = []; var ess := 0; var mem := {}; var sel := -1; var no := 0; var laser: MeshInstance3D; var fin_t := -1.0; var chrono := 0.0; const LI := .17; const HI := .21; const ZP := -1.15
const IM := ["petanque", "molkky", "arc", "bowling", "billard", "foot", "basket", "flipper", "fruits", "taupes", "ping", "sniper", "hockey", "haches", "chamboule"]
func zone() -> Rect2: return Rect2(-2.6, -3.6, 5.2, 5.6)
func place(i: int) -> Vector3: return Vector3((i - (n() - 1) * .5) * .7, 0, .35)
func prepare() -> void:
	var t2: Array = [[3, 4], [4, 5], [5, 6]][o.nb]; nl = t2[0]; nc = t2[1]; marche = false; var f := Forme.new(); var W := nc * (LI + .03) + .12; var Hh := nl * (HI + .03) + .12; var yc := 1.45; f.bloc(Vector3(0, yc, ZP - .05), Vector3(W, Hh, .05), Color(.10, .34, .30), "feutre", .01)
	for s: float in [-1.0, 1.0]: f.bloc(Vector3(s * W / 2, yc, ZP - .04), Vector3(.07, Hh + .12, .09), Color(.62, .40, .24), "vernis", .02); f.bloc(Vector3(0, yc + s * Hh / 2, ZP - .04), Vector3(W + .1, .07, .09), Color(.62, .40, .24), "vernis", .02); f.bloc(Vector3(s * W * .38, (yc - Hh / 2) / 2, ZP - .08), Vector3(.07, yc - Hh / 2, .07), Color(.50, .32, .19), "bois", .01)
	for k in 9: f.sphere(Vector3(-W / 2 + k * W / 8, yc + Hh / 2 + .06, ZP - .02), .03, Color(1, .88, .5), "lum", 8)
	visuel(f); R.seed = graine; var l := []; var ims := IM.duplicate()
	for k in range(ims.size() - 1, 0, -1): var z := R.randi() % (k + 1); var x: String = ims[k]; ims[k] = ims[z]; ims[z] = x
	for k in nl * nc / 2: l.append(k); l.append(k)
	for k in range(l.size() - 1, 0, -1): var z := R.randi() % (k + 1); var x: int = l[k]; l[k] = l[z]; l[z] = x
	f = Forme.new(); f.bloc(Vector3.ZERO, Vector3(LI, HI, .008), Kit.CR, "laque", .004); f.boite(Vector3(0, 0, -.0042), Vector3(LI - .02, HI - .02, .001), coul(0) if n() == 1 else Color(.82, .22, .18), "laque"); Kit.etoile(f, Vector3(0, 0, -.0048), .055, .002, Color(1, .82, .3), "or", Forme.rot(0, PI))
	for k in 4: Kit.etoile(f, Vector3((LI / 2 - .025) * (1 if k % 2 else -1), (HI / 2 - .03) * (1 if k > 1 else -1), -.0048), .013, .002, Color(1, .82, .3), "or", Forme.rot(0, PI))
	var dos := f.maillage(); var mi := {}
	for k in l.size():
		var nd := Node3D.new(); add_child(nd); var m := MeshInstance3D.new(); m.mesh = dos; nd.add_child(m); var q := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(LI - .02, HI - .02); q.mesh = qm
		if not mi.has(l[k]): var mt := StandardMaterial3D.new(); mt.albedo_texture = load("res://img/jeu_%s.webp" % ims[l[k]]); mt.uv1_scale = Vector3(.42, 1, 1); mt.uv1_offset = Vector3(.29, 0, 0); mt.roughness = .4; mt.emission_enabled = true; mt.emission_texture = mt.albedo_texture; mt.emission_energy_multiplier = .35; mi[l[k]] = mt
		q.material_override = mi[l[k]]; q.position.z = .0047; nd.add_child(q); nd.position = Vector3((k % nc - (nc - 1) * .5) * (LI + .03), yc + ((nl - 1) * .5 - k / nc) * (HI + .03), ZP); nd.rotation.y = PI; car.append({"n": nd, "v": l[k], "o": false, "g": -1, "p": nd.position, "a": PI})
	for i in n(): sc.append(0)
	laser = MeshInstance3D.new(); laser.mesh = app.laser.mesh; laser.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(laser); laser.visible = false; tab = Tableau.new(1.2, .85); add_child(tab); tab.position = Vector3(-1.9, 1.6, -1.7); tab.rotation.y = .6; affiche()
func affiche() -> void: tab.met("Paires", range(n()).map(func(i: int) -> Array: return [j[i].nom, "%d" % sc[i]]), "Coups : %d" % ess if n() == 1 else "Une paire trouvée : on rejoue", courant if n() > 1 else -1)
func demarre() -> void:
	ph = "choix"
	t_ph = 0
	if courant == moi:
		dit("À toi !", "", 1.0)
func _pointe() -> int:
	var o0: Vector3; var d: Vector3
	if app.plat: o0 = app.plat.rayon()[0]; d = app.plat.rayon()[1]
	else: var m: Main = app.main_forte(); o0 = m.vise.origin; d = -m.vise.basis.z
	var q: Variant = Plane(Vector3.BACK, ZP).intersects_ray(o0, d); laser.visible = not app.plat and q != null and courant == moi and not app.ui_ouverte
	if q == null: return -1
	if laser.visible: var l := maxf(o0.distance_to(q), .01); laser.transform = Transform3D(Forme.vers((q - o0) / l), (o0 + q) * .5); laser.scale = Vector3(1, l, 1)
	for k in car.size():
		if car[k].g < 0 and absf(q.x - car[k].p.x) < LI / 2 + .012 and absf(q.y - car[k].p.y) < HI / 2 + .012:
			return k
	return -1
func maj(dt: float) -> void:
	t_ph += dt
	if lance and not fini:
		chrono += dt
	for i in n():
		if j[i].ordi:
			app.pose_bot(i, place(i))
	for k in car.size(): var q: Dictionary = car[k]; q.a = move_toward(q.a, 0.0 if q.o else PI, dt * 11); var nd: Node3D = q.n; nd.rotation.y = q.a; var le := sin(q.a) * .10 + (.035 if k == sel and not q.o else 0.0); nd.position = nd.position.lerp(q.p + Vector3(0, 0, le), .5) if q.g < 0 else nd.position.lerp(Vector3(place(q.g).x * .8 if n() > 1 else 1.1, .9, -.9), dt * 5); nd.scale = nd.scale.lerp(Vector3.ONE * (.01 if q.g >= 0 else 1.05 if k == sel else 1.0), dt * (4 if q.g >= 0 else 14))
	if not lance or fini: return
	if fin_t >= 0:
		fin_t += dt
		if fin_t > 1.4: _finit()
		return
	var s := -1
	if ph == "choix":
		if courant == moi:
			s = _pointe()
			if s >= 0 and car[s].o:
				s = -1
			if s != sel and s >= 0: Son.joue("survol", .3)
			if s >= 0 and (app.plat.clicp if app.plat else app.main_forte().gp) and not app.ui_ouverte: envoie("r", [s, no]); _retourne(s)
		else:
			laser.visible = false
			if j[courant].ordi and hote() and t_ph > .9: var k := _ia(); envoie("r", [k, no]); _retourne(k)
			elif t_ph > 45 and hote() and not j[courant].ordi: j[courant].ordi = true
	elif ph == "voit" and t_ph > (1.15 if car[ouv[0]].v != car[ouv[1]].v else .55): _juge()
	sel = s
func _retourne(k: int) -> void:
	if car[k].o or car[k].g >= 0 or ouv.size() >= 2: return
	no += 1; car[k].o = true; ouv.append(k); mem[k] = car[k].v; t_ph = 0; Son.ici("clic", car[k].p, .9, 1.2)
	if ouv.size() == 2: ph = "voit"; ess += 1; affiche()
func _juge() -> void:
	var a: int = ouv[0]; var b: int = ouv[1]; ouv.clear(); ph = "choix"; t_ph = 0
	if car[a].v == car[b].v:
		car[a].g = courant; car[b].g = courant; sc[courant] += 1; Son.joue("piece", .8); flotte((car[a].p + car[b].p) * .5 + Vector3(0, 0, .15), "Paire !")
		for k: int in [a, b]: eclats(car[k].p, Color(1, .85, .35), 12, 2, .02)
		if car.all(func(q: Dictionary) -> bool: return q.g >= 0): fin_t = 0
	else:
		car[a].o = false
		car[b].o = false
		Son.ici("survol", car[a].p, .8)
		if n() > 1:
			courant = (courant + 1) % n()
			if courant == moi:
				dit("À toi !", "", .9)
	affiche()
func _finit() -> void:
	if n() == 1: sc[0] = maxi(10, nl * nc * 25 - (ess - nl * nc / 2) * 14 - int(chrono)); affiche(); termine(sc, false, "points", ["12", "20", "30"][o.nb] + " cartes")
	else: termine(sc, false, "paires")
func _ia() -> int:
	var lib := range(car.size()).filter(func(k: int) -> bool: return car[k].g < 0 and not car[k].o); var sait: float = [.35, .65, .92][mini(int(o.niv), 2)]
	if ouv.size() == 1:
		for k: int in lib:
			if mem.has(k) and mem[k] == car[ouv[0]].v and randf() < sait:
				return k
	else:
		for a: int in lib:
			for b: int in lib:
				if a != b and mem.has(a) and mem.has(b) and mem[a] == mem[b] and randf() < sait:
					return a
	var inc := lib.filter(func(k: int) -> bool: return not mem.has(k)); return inc.pick_random() if inc.size() else lib.pick_random()
func recu(_de: int, ty: String, d: Variant) -> void:
	if ty == "r" and d is Array and d.size() == 2 and d[0] is int and d[0] >= 0 and d[0] < car.size():
		if ph == "voit": _juge()
		_retourne(d[0])
func parti(i: int) -> void: j[i].ordi = true; o["niv"] = 1
func plat() -> Dictionary: return {"m": "plan", "abs": Vector3(0, 1.48, .45), "yaw": 0.0, "pitch": -.02, "fov": 50.0, "suit": .02}
func main_plat(pl: Plat, _dt: float) -> void: var c := pl.sur_plan(Plane(Vector3.BACK, ZP)); pl.tient(app.main_forte(), c + Vector3(.09, -.13, .22 if not pl.tir_d else .13), Vector3(-.3, .35, -1)); app.main_faible().gant.visible = false; app.main_forte().gant.visible = courant == moi
