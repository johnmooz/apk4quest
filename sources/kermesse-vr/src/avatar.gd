class_name Avatar extends Node3D
## Un autre joueur (ou un ordinateur) : tête, chapeau, corps, mains et nom
var tete := Node3D.new(); var corps := Node3D.new(); var mg: Node3D; var md: Node3D; var nom := Label3D.new()
var jambes := Node3D.new(); var bras: Array = [] # [épaule, haut du bras, avant-bras] par côté
var cible: Array = []; var vu := false
const CHAP := ["Aucun", "Casquette", "Paille", "Gibus", "Béret", "Couronne", "Fête"]
static func chapeau(f: Forme, k: int, c: Color) -> void:
	match k:
		1: f.sphere(Vector3(0, .055, .01), .122, c, "tissu", 24, Vector3(1, .85, 1.02)); f.bloc(Vector3(0, .062, -.16), Vector3(.17, .014, .13), c.darkened(.2), "tissu", .006, Forme.rot(-.12)); f.sphere(Vector3(0, .16, .01), .012, c.darkened(.2), "tissu", 6)
		2: f.tour([Vector2(.23, .058), Vector2(.13, .07), Vector2(.12, .13), Vector2(.095, .175), Vector2(0, .185)], Vector3.ZERO, Color(.90, .76, .47), "tissu", 20); f.cyl(Vector3(0, .09, 0), .129, .125, .035, c, "tissu", Basis.IDENTITY, 20, false)
		3: f.tour([Vector2(.18, .062), Vector2(.18, .07), Vector2(.112, .074), Vector2(.12, .29), Vector2(0, .29)], Vector3.ZERO, Color(.11, .10, .12), "tissu", 20); f.cyl(Vector3(0, .1, 0), .117, .118, .045, c, "tissu", Basis.IDENTITY, 20, false)
		4: f.sphere(Vector3(.02, .11, 0), .15, c, "tissu", 18, Vector3(1.05, .38, 1.05), Forme.rot(0, 0, -.15)); f.cyl(Vector3(.02, .175, 0), .007, .006, .03, c.darkened(.3), "tissu", Basis.IDENTITY, 6)
		5:
			f.cyl(Vector3(0, .1, 0), .112, .118, .05, Color(1, .78, .25), "or", Basis.IDENTITY, 20, false)
			for i in 8: f.pousse(Transform3D(Forme.rot(0, TAU * i / 8), Vector3.ZERO)); f.cyl(Vector3(0, .148, .117), .024, .002, .055, Color(1, .78, .25), "or", Basis.IDENTITY, 6); f.sphere(Vector3(0, .18, .117), .011, [Color(.9, .2, .2), Color(.2, .5, .9)][i % 2], "laque", 6); f.retire()
		6:
			f.cyl(Vector3(0, .19, 0), .085, .003, .22, c, "laque", Basis.IDENTITY, 18)
			f.sphere(Vector3(0, .305, 0), .024, Color(1, .95, .85), "tissu", 8)
			for i in 3:
				f.anneau(Vector3(0, .1 + i * .06, 0), .083 - i * .023, .006, Color(1, .95, .85), "laque", Basis.IDENTITY, 16, 5)
func _init(j: Dictionary) -> void: ## petit personnage rond et souriant
	var c: Color = Cat.COUL[int(j.coul) % Cat.COUL.size()][1]; var f := Forme.new(); var sl := int(j.get("slot", 0)) + (int(j.coul) if j.get("ordi", false) else 0); var p: Color = [Color(1.0, .80, .64), Color(.84, .60, .43), Color(1.0, .85, .72), Color(.55, .36, .25)][sl % 4]; var ch: Color = [Color(.36, .20, .10), Color(.10, .08, .09), Color(.95, .68, .26), Color(.17, .11, .09), Color(.72, .26, .12), Color(.45, .30, .20)][sl % 6]
	f.sphere(Vector3(0, 0, .03), .165, p, "peau", 30, Vector3(1, .96, .96)); f.sphere(Vector3(0, -.055, -.02), .115, p, "peau", 22, Vector3(1.05, .75, .95))
	for s: float in [-1.0, 1.0]:
		f.sphere(Vector3(s * .163, -.005, .035), .034, p, "peau", 12, Vector3(.55, 1, .85)); f.sphere(Vector3(s * .052, .012, -.1165), .0215, Color(.07, .05, .06), "oeil", 18, Vector3(.80, 1.32, .55)); f.sphere(Vector3(s * .052 + .006, .024, -.1275), .0062, Color(1, 1, 1), "lum", 8); f.sphere(Vector3(s * .052 - .005, .001, -.1275), .0032, Color(1, 1, 1), "lum", 6); f.sphere(Vector3(s * .088, -.034, -.098), .021, p.lerp(Color(1, .36, .34), .42), "peau", 12, Vector3(1.1, .7, .35), Forme.rot(0, -s * .62))
		for k in 5:
			var u0 := k / 5.0; var u1 := (k + 1) / 5.0; var q := func(u: float) -> Vector3: return Vector3(s * lerpf(.030, .080, u), .058 + sin(u * PI) * .009, -.1165 + u * u * .026)
			f.baton(q.call(u0), q.call(u1), .0062, ch.darkened(.2), "cheveux", 7); f.sphere(q.call(u0), .0062, ch.darkened(.2), "cheveux", 7); f.sphere(q.call(u1), .0062, ch.darkened(.2), "cheveux", 7)
	f.sphere(Vector3(0, -.018, -.136), .0165, p.lerp(Color(.95, .5, .42), .22), "peau", 12)
	for k in 8:
		var a0 := (k - 4) / 4.0; var a1 := (k - 3) / 4.0; var b := func(a: float) -> Vector3: return Vector3(a * .036, -.060 + a * a * .017, -.1295 + a * a * .009)
		f.baton(b.call(a0), b.call(a1), .0052, Color(.52, .16, .14), "peau", 7); f.sphere(b.call(a1), .0052, Color(.52, .16, .14), "peau", 7)
	match sl % 5: # coiffures
		0: f.sphere(Vector3(0, .045, .058), .168, ch, "cheveux", 24, Vector3(1.02, .92, .98)); f.sphere(Vector3(.045, .128, -.058), .062, ch, "cheveux", 14, Vector3(1.5, .7, .9), Forme.rot(0, 0, -.25)); f.sphere(Vector3(-.055, .118, -.058), .05, ch, "cheveux", 14, Vector3(1.3, .7, .9), Forme.rot(0, 0, .35))
		1:
			f.sphere(Vector3(0, .045, .058), .170, ch, "cheveux", 24, Vector3(1.03, .92, .98))
			for k in 7: f.cyl(Vector3((k - 3) * .036, .175 - absf(k - 3) * .012, -.035 + (k % 2) * .05), .036, .004, .09, ch, "cheveux", Forme.rot(-.35, 0, -(k - 3) * .16), 9)
		2: f.sphere(Vector3(0, .045, .060), .172, ch, "cheveux", 24, Vector3(1.04, .94, .98)); f.sphere(Vector3(0, -.075, .105), .135, ch, "cheveux", 20, Vector3(1.12, 1.15, .72)); f.sphere(Vector3(.05, .118, -.062), .06, ch, "cheveux", 14, Vector3(1.5, .6, .8), Forme.rot(0, 0, -.35)); f.sphere(Vector3(-.075, .10, -.05), .045, ch, "cheveux", 12, Vector3(1, .8, .9))
		3:
			for k in 26:
				var a := k * 2.4
				var h := .02 + (k / 26.0) * .16
				var r := sqrt(maxf(.165 * .165 - (h - .01) * (h - .01), 0)) * .98
				var q := Vector3(cos(a) * r, h, .045 + sin(a) * r)
				if q.z > -.06 or q.y > .10:
					f.sphere(q, .05, ch, "cheveux", 11)
		4: f.sphere(Vector3(0, .045, .058), .169, ch, "cheveux", 24, Vector3(1.03, .92, .98)); f.sphere(Vector3(0, .17, .12), .065, ch, "cheveux", 16); f.anneau(Vector3(0, .135, .095), .042, .013, c, "tissu", Forme.rot(.7), 18, 7); f.sphere(Vector3(0, .115, -.075), .055, ch, "cheveux", 14, Vector3(1.9, .5, .7))
	f.pousse(Transform3D(Basis.from_scale(Vector3.ONE * 1.46), Vector3(0, .040, .034))); chapeau(f, int(j.chap), c); f.retire(); tete.add_child(f.noeud()); add_child(tete)
	f = Forme.new(); f.pousse(Transform3D(Basis.from_scale(Vector3(1.06, 1, .84)), Vector3.ZERO)); var pan := Color(.20, .32, .58) if sl % 3 == 0 else Color(.30, .27, .33) if sl % 3 == 1 else Color(.72, .56, .36)
	f.tour([Vector2(0, -.66), Vector2(.10, -.65), Vector2(.148, -.60), Vector2(.158, -.50), Vector2(.157, -.485)], Vector3.ZERO, pan, "tissu", 26); f.tour([Vector2(.157, -.485), Vector2(.163, -.47), Vector2(.166, -.40), Vector2(.158, -.28), Vector2(.143, -.17), Vector2(.112, -.095), Vector2(.06, -.055), Vector2(0, -.045)], Vector3.ZERO, c, "tissu", 28); f.tour([Vector2(.1662, -.40), Vector2(.1652, -.345), Vector2(.1628, -.31)], Vector3.ZERO, c.lerp(Color(1, 1, 1), .75), "tissu", 28); f.anneau(Vector3(0, -.082, 0), .098, .020, c.lerp(Color(1, 1, 1), .75), "tissu", Basis.IDENTITY, 24, 8); f.retire()
	f.cyl(Vector3(0, -.05, .0), .05, .05, .10, p, "peau", Basis.IDENTITY, 16); Kit.etoile(f, Vector3(-.065, -.215, -.121), .026, .008, Color(1, .86, .35), "laque", Forme.rot(.12, PI + .35)); corps.add_child(f.noeud()); add_child(corps)
	f = Forme.new()
	for s: float in [-1.0, 1.0]: f.tour([Vector2(.0, -.84), Vector2(.060, -.84), Vector2(.064, -.80), Vector2(.066, -.4), Vector2(.074, .02), Vector2(0, .05)], Vector3(s * .078, 0, 0), pan, "tissu", 16); f.sphere(Vector3(s * .080, -.895, -.035), .075, c.lerp(Color(.15, .15, .2), .15), "plastique", 18, Vector3(.95, .78, 1.45)); f.bloc(Vector3(s * .080, -.945, -.035), Vector3(.108, .026, .185), Color(.97, .97, .95), "caoutchouc", .012); f.baton(Vector3(s * .080 - .03, -.852, -.075), Vector3(s * .080 + .03, -.852, -.075), .008, Color(1, 1, 1), "tissu", 6)
	jambes.add_child(f.noeud()); add_child(jambes); mg = Main.fabrique_gant(c, true); md = Main.fabrique_gant(c, false); add_child(mg); add_child(md)
	for k in 2:
		var l := []
		for z in 2:
			f = Forme.new(); f.sphere(Vector3.ZERO, .050 if z == 0 else .042, c, "tissu", 14); f.tour([Vector2(.050, 0), Vector2(.046, .5), Vector2(.042, 1)] if z == 0 else [Vector2(.042, 0), Vector2(.039, .4), Vector2(.035, 1)], Vector3.ZERO, c, "tissu", 14); var m := f.noeud(); add_child(m); l.append(m)
		bras.append(l)
	nom.text = str(j.nom); nom.font = load("res://police/fredoka-latin-700-normal.woff2"); nom.font_size = 56; nom.outline_size = 16; nom.pixel_size = .0016; nom.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y; nom.modulate = Color(1, .97, .9); nom.outline_modulate = Color(.06, .16, .16); nom.position = Vector3(0, .46, 0); add_child(nom)
	visible = false
## p : [tête pos, tête quat, g pos, g quat, d pos, d quat]
func recoit(p: Variant) -> void:
	if not (p is Array and p.size() == 6): return
	for k in 6:
		if (k % 2 == 0 and not p[k] is Vector3) or (k % 2 == 1 and not p[k] is Quaternion): return
	cible = p
	if not vu: vu = true; visible = true; _pose(1)
func _pose(u: float) -> void:
	if cible.is_empty(): return
	var q := [tete, mg, md]
	for k in 3: q[k].position = q[k].position.lerp(cible[k * 2], u); q[k].quaternion = q[k].quaternion.slerp((cible[k * 2 + 1] as Quaternion).normalized(), u)
	corps.position = tete.position + Vector3(0, -.165, 0) + tete.basis.z * Vector3(.07, 0, .07); var a := atan2(tete.basis.z.x, tete.basis.z.z); corps.rotation.y = lerp_angle(corps.rotation.y, a, u); var hh := corps.position.y - .58; jambes.position = corps.position - Vector3(0, .58, 0); jambes.rotation.y = corps.rotation.y; jambes.scale = Vector3(1, clampf(hh / .97, .15, 1.6), 1); jambes.visible = hh > .12
	for k in 2:
		var ep := corps.transform * Vector3(-.135 if k == 0 else .135, -.128, .003); var g: Node3D = mg if k == 0 else md; var po := g.transform * Vector3(0, 0, .075); var v := po - ep; var L := v.length(); var lo := maxf(.29, L * .505); var coude := (ep + po) * .5 + (Vector3.DOWN * .8 + corps.basis.x * (-.5 if k == 0 else .5) + corps.basis.z * .35).normalized() * sqrt(maxf(lo * lo - L * L * .25, 0))
		_os(bras[k][0], ep, coude); _os(bras[k][1], coude, po)
	nom.position = tete.position + Vector3(0, .50, 0)
func _os(m: Node3D, a: Vector3, b: Vector3) -> void:
	var d := b - a; var l := maxf(d.length(), .01); var q := Forme.vers(d / l); m.transform = Transform3D(Basis(q.x, q.y * l, q.z), a)
func _process(dt: float) -> void: _pose(1 - exp(-dt * 14))
