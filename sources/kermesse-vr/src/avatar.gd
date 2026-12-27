class_name Avatar extends Node3D
## Un autre joueur (ou un ordinateur) : tête, chapeau, corps, mains et nom
var tete := Node3D.new(); var corps := Node3D.new(); var mg: Node3D; var md: Node3D; var nom := Label3D.new()
var cible: Array = []; var vu := false
const CHAP := ["Aucun", "Casquette", "Paille", "Gibus", "Béret", "Couronne", "Fête"]
static func chapeau(f: Forme, k: int, c: Color) -> void:
	match k:
		1: f.sphere(Vector3(0, .055, .01), .122, c, "tissu", 16, Vector3(1, .85, 1.05)); f.bloc(Vector3(0, .062, -.16), Vector3(.17, .014, .13), c.darkened(.2), "tissu", .006, Forme.rot(-.12)); f.sphere(Vector3(0, .16, .01), .012, c.darkened(.2), "tissu", 6)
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
	var c: Color = Cat.COUL[int(j.coul) % Cat.COUL.size()][1]; var f := Forme.new(); var p := Color(.98, .80, .64)
	f.sphere(Vector3.ZERO, .118, p, "mat", 20, Vector3(.92, 1.12, 1)); f.sphere(Vector3(0, -.015, -.118), .019, p.darkened(.06), "mat", 10)
	for s: float in [-1.0, 1.0]:
		f.sphere(Vector3(s * .042, .02, -.098), .023, Color(1, 1, 1), "laque", 12, Vector3(1, 1.2, .5)); f.sphere(Vector3(s * .042, .02, -.110), .012, Color(.13, .10, .10), "laque", 10, Vector3(1, 1.25, .5)); f.baton(Vector3(s * .025, .057, -.106), Vector3(s * .062, .06, -.095), .005, Color(.35, .22, .14), "mat", 6); f.sphere(Vector3(s * .11, 0, .005), .026, p.darkened(.04), "mat", 8, Vector3(.5, 1, .8)); f.sphere(Vector3(s * .062, -.03, -.090), .018, Color(1, .62, .55), "mat", 8, Vector3(1, .7, .3))
	for k in 6: var x0 := -.036 + k * .012; var x1 := x0 + .012; f.baton(Vector3(x0, -.052 - .016 * (1 - pow(x0 / .036, 2)), -.107 + absf(x0) * .22), Vector3(x1, -.052 - .016 * (1 - pow(x1 / .036, 2)), -.107 + absf(x1) * .22), .0045, Color(.60, .20, .18), "mat", 5)
	f.sphere(Vector3(0, .04, .02), .122, [Color(.32, .2, .12), Color(.12, .1, .1), Color(.85, .62, .3), Color(.6, .28, .14)][int(j.get("slot", 0)) % 4], "mat", 16, Vector3(.95, 1, .98)); chapeau(f, int(j.chap), c); tete.add_child(f.noeud()); add_child(tete)
	f = Forme.new(); f.tour([Vector2(0, -.62), Vector2(.12, -.61), Vector2(.17, -.5), Vector2(.165, -.3), Vector2(.18, -.12), Vector2(.13, -.02), Vector2(.05, .02), Vector2(.045, .08)], Vector3.ZERO, c, "tissu", 18)
	for k in 4: f.sphere(Vector3(0, -.14 - k * .1, -.178 + .006 * k), .012, Color(1, .95, .85), "laque", 8)
	corps.add_child(f.noeud()); add_child(corps); mg = Main.fabrique_gant(c, true); md = Main.fabrique_gant(c, false); add_child(mg); add_child(md)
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
	corps.position = tete.position + Vector3(0, -.2, 0) + tete.basis.z * Vector3(.07, 0, .07); var a := atan2(tete.basis.z.x, tete.basis.z.z); corps.rotation.y = lerp_angle(corps.rotation.y, a, u); nom.position = tete.position + Vector3(0, .44, 0)
func _process(dt: float) -> void: _pose(1 - exp(-dt * 14))
