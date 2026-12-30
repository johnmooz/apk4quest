extends JeuScore
const BPM := {"jardin": 104.0, "plage": 112.0, "camping": 116.0, "paris": 132.0, "bretagne": 118.0, "montagne": 84.0, "egypte": 96.0, "japon": 76.0, "foire": 128.0, "lune": 80.0, "bar": 118.0, "neon": 120.0}; const ZF := -13.0; const ZT := -.62; const TV := 1.9
var no: Array = []; var bt := .5; var ph0 := 0.0; var der_b := -1; var mg: Array = []; var combo := 0; var maxc := 0; var av := {}; var flash := [0.0, 0.0, 0.0, 0.0]; var pads: Array = []; var tc := 0.0; var halo: Array = []
func zone() -> Rect2: esp = 2.6; var w := maxf(5.0, n() * esp + 1); return Rect2(-w / 2, -14.5, w, 16.5)
func voie(k: int) -> Vector3: return Vector3(x_de(maxi(moi, 0)) + [-.52, -.24, .24, .52][k], [1.02, 1.42, 1.42, 1.02][k], ZT)
func prepare() -> void:
	duree = [45.0, 60.0, 90.0][o.t]; rec = "%d s, %s" % [duree, ["facile", "moyen", "expert"][o.dif]]; bt = 60.0 / BPM.get(dec.id, 110.0)
	while bt > .62: bt *= .5
	if o.dif == 0: bt *= 2 if bt < .42 else 1
	var f := Forme.new()
	for i in n():
		var x := x_de(i); var c := coul(i); f.bloc(Vector3(x, .05, -6.6), Vector3(1.9, .1, 12.0), Color(.11, .10, .20), "laque", .02)
		for s: float in [-1.0, 1.0]: f.boite(Vector3(x + s * .93, .108, -6.6), Vector3(.05, .012, 12.0), c, "lum"); f.boite(Vector3(x + s * .02, .104, -6.6), Vector3(.012, .006, 12.0), Color(.5, .5, .75), "lum")
		for k in 12: f.boite(Vector3(x, .103, -1.0 - k), Vector3(1.8, .004, .02), Color(.30, .28, .52), "lum")
		for s: float in [-1.0, 1.0]:
			for k in 4:
				f.bloc(Vector3(x + s * 1.12, .55 + (k % 2) * .25, -2.5 - k * 3.0), Vector3(.18, 1.1 + (k % 2) * .5, .18), Color(.16, .14, .28), "laque", .03)
				f.sphere(Vector3(x + s * 1.12, 1.18 + (k % 2) * .5, -2.5 - k * 3.0), .10, Cat.coul([0, 5, 7, 4][k]).lightened(.3), "lum", 14)
	visuel(f)
	for k in 5:
		f = Forme.new(); var c: Color = [Color(1, .32, .30), Color(.25, .62, 1), Color(1, .84, .3), Color(.15, .13, .2), Color.WHITE][k]
		if k < 3: f.bloc(Vector3.ZERO, Vector3(.21, .21, .16), c, "laque", .045); f.anneau(Vector3(0, 0, .082), .058, .012, Color(1, 1, 1), "lum", Forme.rot(PI / 2), 24, 6); f.sphere(Vector3(0, 0, .08), .02, Color(1, 1, 1), "lum", 10)
		elif k == 3:
			f.sphere(Vector3.ZERO, .09, c, "laque", 16)
			for a in 14:
				var d := Vector3(cos(a * 2.4) * sin(.4 + a * .18), cos(.4 + a * .18), sin(a * 2.4) * sin(.4 + a * .18))
				f.cyl(d * .10, .022, .002, .06, Color(.75, .77, .82), "chrome", Forme.vers(d), 8)
		mg.append(f.maillage())
	if moi >= 0:
		for k in 4: f = Forme.new(); var c: Color = Color(1, .45, .42) if k < 2 else Color(.4, .72, 1); f.anneau(Vector3.ZERO, .145, .012, c, "lum", Forme.rot(PI / 2), 34, 6); var m := f.noeud(false); add_child(m); m.position = voie(k); pads.append(m)
	tab = Tableau.new(1.1, .8); add_child(tab); tab.position = Vector3(-zone().size.x / 2 - .1, 1.7, -2.6); tab.rotation.y = .6; _init_score(); montre()
func demarre() -> void:
	super(); R.seed = graine; tc = 0; ph0 = fmod(Son.mus.get_playback_position(), bt) if Son.mus.playing else 0.0; der_b = int(TV / bt)
func _note(b: int) -> void:
	var pr: float = [.62, .80, .95][o.dif]
	if R.randf() > pr and b % 4 != 0: return
	var k := R.randi() % 4; var ty := 0 if k < 2 else 1
	if o.dif > 0 and R.randf() < .08: ty = 3
	elif R.randf() < .06: ty = 2
	_pose_n(k, ty, b)
	if o.dif > 0 and ty < 3 and R.randf() < [.0, .12, .28][o.dif]: _pose_n(3 - k, 1 if ty == 0 else 0 if ty == 1 else 2, b)
func _pose_n(k: int, ty: int, b: int) -> void: var m := MeshInstance3D.new(); m.mesh = mg[ty]; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); no.append({"n": m, "k": k, "ty": ty, "t": b * bt - ph0, "ok": false}); m.position = Vector3(0, -5, 0)
func joue(dt: float) -> void:
	tc += dt; var b := int((tc + TV + ph0) / bt)
	while der_b < b:
		der_b += 1
		if der_b * bt - ph0 < duree - .3:
			_note(der_b)
	for q: Dictionary in no.duplicate():
		var u: float = 1 - (q.t - tc) / TV; var c := voie(q.k); q.n.position = Vector3(c.x, c.y, lerpf(ZF, ZT, u)); q.n.scale = Vector3.ONE * clampf(u * 6, .01, 1) * (1 + .06 * maxf(0, 1 - fmod(tc + ph0, bt) / bt * 3)); q.n.rotation.z = (1 - u) * 3 if u < 1 else 0.0
		if tc - q.t > .20:
			no.erase(q)
			q.n.queue_free()
			if q.ty != 3:
				combo = 0
				Son.ici("sol", c, .2)
	for k in 4: flash[k] = maxf(0, flash[k] - dt * 5); pads[k].scale = Vector3.ONE * (1 + flash[k] * .35 + .05 * maxf(0, 1 - fmod(tc + ph0, bt) / bt * 3))
	if app.plat: return
	for i in 2:
		var m: Main = app.mains[i]; var p := m.global_transform * Vector3(0, 0, -.05); var a: Vector3 = av.get(i, p); av[i] = p; var vit := (p - a).length() / maxf(dt, .001)
		for q: Dictionary in no:
			if q.n.position.z > ZT - .7 and Geometry3D.get_closest_point_to_segment(q.n.position, a, p).distance_to(q.n.position) < .17 and vit > .5: _touche(q, i, clampf(vit / 2.5, .4, 1)); m.vibre(.7, .05); break
func _touche(q: Dictionary, main_i: int, force_c := 1.0) -> void:
	no.erase(q); q.n.queue_free(); flash[q.k] = 1.0; var p: Vector3 = q.n.position; var c: Color = [Color(1, .32, .30), Color(.25, .62, 1), Color(1, .84, .3), Color(.3, .3, .35)][q.ty]; eclats(p, c, 14, 3, .035)
	if q.ty == 3: combo = 0; marque(-5, p, "Piège ! -5"); Son.joue("erreur", .7); return
	if q.ty < 2 and main_i >= 0 and main_i != q.ty: combo = 0; flotte(p, "Mauvaise main", Color(1, .6, .5), .6); Son.joue("erreur", .4); return
	var e := absf(tc - q.t); var ex := e < .07; combo += 1; maxc = maxi(maxc, combo); var pt := (3 if ex else 2 if e < .13 else 1) * (2 if q.ty == 2 else 1) + mini(combo / 10, 5); marque(pt, p, ("Parfait ! +%d" if ex else "+%d") % pt); Son.joue("bonk", .55 * force_c, 1.0 + (q.k % 3) * .12); info = "Série : %d" % combo
func plat() -> Dictionary: return {"m": "plan", "cam": Vector3(0, 1.62, 1.0), "pitch": -.16, "fov": 56.0, "suit": .0, "croix": false}
var av_t := [false, false, false, false]
func main_plat(pl: Plat, _dt: float) -> void:
	var ks := [[KEY_D, KEY_LEFT], [KEY_F, KEY_UP], [KEY_J, KEY_DOWN], [KEY_K, KEY_RIGHT]]; var js := [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_X, JOY_BUTTON_Y, JOY_BUTTON_B]; var ap := [false, false, false, false]
	for k in 4:
		for q: Key in ks[k]:
			if pl.touche_t(q):
				ap[k] = true
		if Input.is_joy_button_pressed(0, js[k]): ap[k] = true
		var e: Vector2 = app.cam.unproject_position(voie(k)); var r := pl.taille.y * .13
		if pl.tactile:
			for q: Vector2 in pl.hud_doigts():
				if q.distance_to(e) < r:
					ap[k] = true
		elif pl.tir_d and pl.cur.distance_to(e) < r: ap[k] = true
		if ap[k] and not av_t[k] and cours:
			flash[k] = maxf(flash[k], .6); var best := {}; var bd := .22
			for q: Dictionary in no:
				if q.k == k and absf(q.t - tc) < bd:
					bd = absf(q.t - tc)
					best = q
			if not best.is_empty(): _touche(best, -1)
		av_t[k] = ap[k]
	for i in 2: var k := (0 if flash[0] > flash[1] else 1) if i == 0 else (3 if flash[3] > flash[2] else 2); var f: float = flash[k]; pl.tient(app.mains[i], voie(k) + Vector3(0, -.06 * (1 - f), .42 - .30 * f), Vector3(0, 0, -1)); app.mains[i].gant.visible = true
func dessine(h: Control, k: float) -> void:
	if app.ui_ouverte: return
	if app.plat and not app.plat.tactile and lance:
		for i in 4: var e: Vector2 = app.cam.unproject_position(voie(i) + Vector3(0, -.26, 0)); h.tx(e - Vector2(40 * k, 10 * k), ["D", "F", "J", "K"][i], 30, Color(1, 1, 1, .85), null, HORIZONTAL_ALIGNMENT_CENTER, 80 * k, 8)
	if combo > 4: h.tx(Vector2(0, h.size.y * .15), "×%d" % combo, 46, Color(1, .84, .3), h.ft, HORIZONTAL_ALIGNMENT_CENTER, h.size.x, 14)
