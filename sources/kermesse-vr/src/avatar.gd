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
func _init(j: Dictionary) -> void:
	var c: Color = Cat.COUL[int(j.coul) % Cat.COUL.size()][1]; var f := Forme.new(); var sl := int(j.get("slot", 0)); var p: Color = [Color(.96, .77, .62), Color(.80, .58, .43), Color(.98, .82, .70), Color(.55, .37, .27)][sl % 4]; var ch: Color = [Color(.30, .19, .11), Color(.10, .08, .08), Color(.80, .58, .28), Color(.16, .11, .09)][sl % 4]
	# tête sculptée, yeux de verre, cheveux
	f.sculpte("tete", "peau", p, p.lerp(Color(.70, .24, .24), .62), p.lerp(Color(.92, .36, .30), .42))
	for s: float in [-1.0, 1.0]:
		var o := Vector3(s * .0365, .018, -.0815); f.sphere(o, .0205, Color(.96, .955, .94), "oeil", 20); var iris: Color = [Color(.34, .21, .11), Color(.24, .42, .58), Color(.28, .46, .30), Color(.20, .12, .07)][sl % 4]
		f.sphere(o + Vector3(-s * .0004, 0, -.0118), .0102, iris, "oeil", 18, Vector3(1, 1, .93)); f.sphere(o + Vector3(-s * .0004, 0, -.0155), .0069, iris.darkened(.92), "oeil", 14, Vector3(.78, .78, .94)); f.sphere(o + Vector3(.0034, .0046, -.0206), .0017, Color(1, 1, 1), "lum", 6)
		for k in 5:
			var u0 := k / 5.0
			var u1 := (k + 1) / 5.0
			var q := func(u: float) -> Vector3: return Vector3(s * lerpf(.017, .061, u), .0475 + sin(u * PI * .85 + .3) * .0075, -.1035 + u * u * .026)
			f.baton(q.call(u0), q.call(u1), lerpf(.0044, .0026, u0), ch.darkened(.15), "cheveux", 8, lerpf(.0044, .0022, u1))
			f.sphere(q.call(u0), lerpf(.0044, .0026, u0), ch.darkened(.15), "cheveux", 8)
	f.sculpte("cheveux%d" % (1 if sl in [1, 2, 5] else 0), "cheveux", ch); f.pousse(Transform3D(Basis.from_scale(Vector3.ONE * (1.14 if int(j.chap) == 1 else 1.05)), Vector3(0, .026, .010))); chapeau(f, int(j.chap), c); f.retire(); tete.add_child(f.noeud()); add_child(tete)
	f = Forme.new(); f.sculpte("buste", "maille", c, c.lightened(.35))
	for k in 3: f.sphere(Vector3(0, -.062 - k * .036, -.108 - k * .006), .0055, Color(.96, .95, .92), "laque", 8)
	corps.add_child(f.noeud()); add_child(corps)
	f = Forme.new(); f.sculpte("jambes", "maille", Color(.21, .30, .45), Color(.38, .48, .62))
	for s: float in [-1.0, 1.0]: f.pousse(Transform3D(Forme.rot(0, -s * .12), Vector3(s * .084, -.888, -.030))); f.sculpte("basket", "peau", c.lerp(Color(.2, .2, .22), .25), Color(.95, .95, .93), Color(.97, .97, .97)); f.retire()
	jambes.add_child(f.noeud()); add_child(jambes); mg = Main.fabrique_gant(c, true); md = Main.fabrique_gant(c, false); add_child(mg); add_child(md)
	for k in 2:
		var l := []
		for z in 2:
			f = Forme.new(); f.sphere(Vector3.ZERO, .054 if z == 0 else .042, c, "maille", 14)
			f.tour([Vector2(.054, 0), Vector2(.048, .5), Vector2(.043, 1)] if z == 0 else [Vector2(.043, 0), Vector2(.040, .4), Vector2(.034, 1)], Vector3.ZERO, c, "maille", 14)
			var m := f.noeud(); add_child(m); l.append(m)
		bras.append(l)
	nom.text = str(j.nom); nom.font = load("res://police/fredoka-latin-700-normal.woff2"); nom.font_size = 56; nom.outline_size = 16; nom.pixel_size = .0016; nom.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y; nom.modulate = Color(1, .97, .9); nom.outline_modulate = Color(.06, .16, .16); nom.position = Vector3(0, .42, 0); add_child(nom)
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
	corps.position = tete.position + Vector3(0, -.2, 0) + tete.basis.z * Vector3(.07, 0, .07); var a := atan2(tete.basis.z.x, tete.basis.z.z); corps.rotation.y = lerp_angle(corps.rotation.y, a, u); var hh := corps.position.y - .58; jambes.position = corps.position - Vector3(0, .58, 0); jambes.rotation.y = corps.rotation.y; jambes.scale = Vector3(1, clampf(hh / .97, .15, 1.6), 1); jambes.visible = hh > .12
	for k in 2:
		var ep := corps.transform * Vector3(-.170 if k == 0 else .170, -.098, .003); var g: Node3D = mg if k == 0 else md; var po := g.transform * Vector3(0, 0, .075); var v := po - ep; var L := v.length(); var lo := maxf(.29, L * .505); var coude := (ep + po) * .5 + (Vector3.DOWN * .8 + corps.basis.x * (-.5 if k == 0 else .5) + corps.basis.z * .35).normalized() * sqrt(maxf(lo * lo - L * L * .25, 0))
		_os(bras[k][0], ep, coude); _os(bras[k][1], coude, po)
	nom.position = tete.position + Vector3(0, .44, 0)
func _os(m: Node3D, a: Vector3, b: Vector3) -> void:
	var d := b - a; var l := maxf(d.length(), .01); var q := Forme.vers(d / l); m.transform = Transform3D(Basis(q.x, q.y * l, q.z), a)
func _process(dt: float) -> void: _pose(1 - exp(-dt * 14))
