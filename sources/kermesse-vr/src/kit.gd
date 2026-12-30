class_name Kit
## Morceaux de décor réutilisés par plusieurs jeux : baraque foraine, étiquettes, objets simples
const CR := Color(1, .96, .88); const BO := Color(.62, .42, .27)
## Baraque : comptoir au premier plan (zc), fond en zf, auvent rayé, guirlande d'ampoules
static func baraque(f: Forme, x: float, zc: float, zf: float, w: float, c: Color, comptoir := .82, h := 2.9) -> void:
	var fond := c.darkened(.42); f.boite(Vector3(x, h / 2, zf), Vector3(w, h, .08), fond, "tissu")
	for k in int(w / .5) + 1: f.boite(Vector3(x - w / 2 + .25 + k * .5, h / 2, zf + .045), Vector3(.05, h, .012), fond.lightened(.10), "laque") if x - w / 2 + .25 + k * .5 < x + w / 2 else null
	for s: float in [-1.0, 1.0]: f.bloc(Vector3(x + s * w / 2, h / 2, (zc + zf) / 2), Vector3(.08, h, absf(zc - zf)), c.darkened(.18), "laque", .015); f.bloc(Vector3(x + s * w / 2, h / 2, zc), Vector3(.13, h, .13), CR, "laque", .02); f.sphere(Vector3(x + s * w / 2, h + .12, zc), .1, Color(1, .8, .3), "or", 14)
	if comptoir > 0: f.bloc(Vector3(x, comptoir / 2, zc), Vector3(w, comptoir, .34), c, "laque", .02); f.bloc(Vector3(x, comptoir + .02, zc), Vector3(w + .1, .05, .44), BO, "vernis", .015); f.boite(Vector3(x, comptoir * .5, zc + .175), Vector3(w * .94, .10, .012), CR, "laque")
	var nb := maxi(5, int(w / .3)) | 1
	for k in nb:
		var l := w + .3; var a := x - l / 2 + l * k / nb; var b := a + l / nb; var cc := c if k % 2 == 0 else CR; f.quad(Vector3(a, h + .5, zf), Vector3(b, h + .5, zf), Vector3(b, h, zc + .5), Vector3(a, h, zc + .5), cc, "toile")
		var pts := 5
		for i in pts: var u0 := float(i) / pts; var u1 := (i + 1.0) / pts; f.quad(Vector3(lerpf(a, b, u0), h, zc + .5), Vector3(lerpf(a, b, u1), h, zc + .5), Vector3(lerpf(a, b, u1), h - .14 - .10 * sin(u1 * PI), zc + .52), Vector3(lerpf(a, b, u0), h - .14 - .10 * sin(u0 * PI), zc + .52), cc, "toile")
		f.sphere(Vector3((a + b) / 2, h - .28, zc + .52), .035, Color(1, .88, .5), "lum", 8)
static func etiquette(par: Node3D, police: Font, p: Vector3, tx: String, t := .1, c := CR, yaw := 0.0, bord := true) -> Label3D:
	var l := Label3D.new(); l.text = tx; l.font = police; l.font_size = 72; l.pixel_size = t / 72; l.modulate = c; l.outline_size = 16 if bord else 0; l.outline_modulate = Color(.05, .15, .15); par.add_child(l); l.position = p; l.rotation.y = yaw; return l
static func table(f: Forme, c: Vector3, t: Vector2, coul: Color, mat := "vernis") -> void:
	f.bloc(Vector3(c.x, c.y - .025, c.z), Vector3(t.x, .05, t.y), coul, mat, .015)
	for s: float in [-1.0, 1.0]:
		for q: float in [-1.0, 1.0]:
			f.bloc(Vector3(c.x + s * (t.x / 2 - .06), (c.y - .05) / 2, c.z + q * (t.y / 2 - .06)), Vector3(.07, c.y - .05, .07), coul.darkened(.15), mat, .01)
static func canard(f: Forme, c: Color, e := 1.0) -> void: # canard de bain, tourné vers +X
	f.pousse(Transform3D(Basis.from_scale(Vector3.ONE * e), Vector3.ZERO)); f.sphere(Vector3.ZERO, .07, c, "plastique", 20, Vector3(1.25, .72, .95)); f.sphere(Vector3(-.075, .028, 0), .032, c, "plastique", 12, Vector3(1.2, .8, .9), Forme.rot(0, 0, -.6)); f.sphere(Vector3(.045, .085, 0), .046, c, "plastique", 18); f.sphere(Vector3(.092, .078, 0), .018, Color(.96, .45, .12), "laque", 10, Vector3(1.4, .55, 1.2))
	for s: float in [-1.0, 1.0]: f.sphere(Vector3(.075, .10, s * .026), .0095, Color(.05, .05, .06), "laque", 9); f.sphere(Vector3(.0815, .103, s * .029), .003, Color(1, 1, 1), "lum", 5); f.sphere(Vector3(-.01, .012, s * .058), .036, c.darkened(.06), "plastique", 12, Vector3(1.3, .65, .4))
	f.retire()
static func bonhomme(f: Forme, c: Color) -> void: # bonhomme de neige, 1,3 m, tourné vers +Z
	var bl := Color(.86, .90, .97); f.sphere(Vector3(0, .32, 0), .36, bl, "neige", 22, Vector3(1, .92, 1), Basis.IDENTITY, .02); f.sphere(Vector3(0, .80, 0), .26, bl, "neige", 20, Vector3.ONE, Basis.IDENTITY, .015); f.sphere(Vector3(0, 1.16, 0), .19, bl, "neige", 20)
	for s: float in [-1.0, 1.0]: f.sphere(Vector3(s * .065, 1.21, .172), .021, Color(.07, .07, .08), "laque", 10); f.baton(Vector3(s * .22, .86, 0), Vector3(s * .52, 1.08, .06), .018, Color(.36, .24, .15), "ecorce", 6, .010); f.baton(Vector3(s * .42, 1.0, .04), Vector3(s * .47, 1.14, .02), .009, Color(.36, .24, .15), "ecorce", 5)
	f.cyl(Vector3(0, 1.15, .235), .028, .003, .16, Color(.98, .50, .14), "plastique", Forme.rot(PI / 2), 12)
	for k in 5: var a := (k - 2) * .28; f.sphere(Vector3(sin(a) * .10, 1.09 - cos(a) * .02 + absf(a) * .035, .172 - absf(a) * .012), .011, Color(.07, .07, .08), "laque", 7)
	for k in 3: f.sphere(Vector3(0, .92 - k * .11, .245 + k * .012), .02, Color(.07, .07, .08), "laque", 8)
	f.anneau(Vector3(0, 1.0, 0), .165, .042, c, "maille", Basis.IDENTITY, 24, 9); f.bloc(Vector3(.10, .84, .235), Vector3(.085, .28, .03), c, "maille", .01, Forme.rot(-.1, 0, .12)); f.cyl(Vector3(0, 1.325, 0), .20, .20, .022, Color(.12, .11, .14), "tissu", Basis.IDENTITY, 24); f.cyl(Vector3(0, 1.43, 0), .125, .135, .2, Color(.12, .11, .14), "tissu", Basis.IDENTITY, 24); f.cyl(Vector3(0, 1.36, 0), .128, .129, .05, c, "tissu", Basis.IDENTITY, 24, false)
static func ballon(f: Forme, c: Color, r := .14) -> void:
	f.tour([Vector2(0, -r * 1.25), Vector2(r * .16, -r * 1.2), Vector2(r * .10, -r * 1.1), Vector2(r * .45, -r * .85), Vector2(r * .86, -r * .35), Vector2(r, r * .12), Vector2(r * .88, r * .62), Vector2(r * .5, r * .95), Vector2(0, r * 1.05)], Vector3.ZERO, c, "laque", 22); f.sphere(Vector3(-r * .38, r * .45, r * .62), r * .16, Color(1, 1, 1, 1), "lum", 8, Vector3(1, 1.4, .5), Forme.rot(-.4, -.5))
static func etoile(f: Forme, p: Vector3, r: float, ep: float, c: Color, mat := "laque", b := Basis.IDENTITY) -> void:
	var l := PackedVector2Array()
	for k in 10: l.append(Vector2.from_angle(PI / 2 + TAU * k / 10) * (r if k % 2 == 0 else r * .5))
	f.plaque(l, ep, p, c, mat, b)
