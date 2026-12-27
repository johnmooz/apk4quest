class_name Armes
## Modèles tenus en main, avant vers -Z, poignée à l'origine
const N := Color(.13, .13, .15); const G := Color(.42, .43, .46); const B := Color(.46, .28, .17)
static func sniper(c: Color, t := 1) -> Mesh:
	var f := Forme.new(); var lg: float = [.52, .64, .78][t]; f.bloc(Vector3(0, .035, -.10), Vector3(.045, .055, .36), c, "plastique", .008); f.bloc(Vector3(0, .02, .19), Vector3(.04, .075, .24), c, "plastique", .012, Forme.rot(-.06)); f.bloc(Vector3(0, .012, .315), Vector3(.042, .115, .025), N, "caoutchouc", .008)
	f.bloc(Vector3(0, -.045, .025), Vector3(.034, .11, .045), N, "caoutchouc", .01, Forme.rot(.32)); f.bloc(Vector3(0, .02, -.36), Vector3(.04, .04, .26), c.darkened(.15), "plastique", .01); f.cyl(Vector3(0, .045, -.28 - lg * .5), .0125, .010, lg, N, "acier", Forme.rot(-PI / 2), 12); f.cyl(Vector3(0, .045, -.28 - lg - .04), .019, .019, .09, N, "acier", Forme.rot(PI / 2), 12)
	f.bloc(Vector3(0, -.03, -.13), Vector3(.03, .08, .07), N, "acier", .005); f.anneau(Vector3(0, -.012, -.035), .022, .003, N, "acier", Forme.rot(0, 0, PI / 2), 16, 5); f.baton(Vector3(.02, .05, -.02), Vector3(.075, .035, .0), .006, G, "chrome", 8); f.sphere(Vector3(.078, .034, .001), .011, N, "laque", 10)
	f.tour([Vector2(.036, -.02), Vector2(.036, .03), Vector2(.021, .06), Vector2(.021, .17), Vector2(.031, .20), Vector2(.034, .26)], Vector3(0, .115, .06), N, "acier", 20, Forme.rot(-PI / 2)); f.cyl(Vector3(0, .142, -.045), .012, .012, .02, N, "acier", Basis.IDENTITY, 12)
	for z: float in [-.10, .0]: f.bloc(Vector3(0, .083, z), Vector3(.02, .035, .022), N, "acier", .003)
	for s: float in [-1.0, 1.0]: f.baton(Vector3(s * .015, .02, -.44), Vector3(s * .11, -.19, -.47), .006, N, "acier", 6)
	return f.maillage()
static func pistolet(c: Color) -> Mesh:
	var f := Forme.new(); f.bloc(Vector3(0, .038, -.065), Vector3(.030, .034, .185), c, "acier", .005); f.bloc(Vector3(0, .014, -.055), Vector3(.027, .02, .16), N, "plastique", .004); f.bloc(Vector3(0, -.045, .012), Vector3(.030, .105, .045), N, "caoutchouc", .008, Forme.rot(.22)); f.cyl(Vector3(0, .040, -.165), .0085, .0085, .025, G, "acier", Forme.rot(PI / 2), 10); f.anneau(Vector3(0, -.006, -.035), .018, .003, N, "acier", Forme.rot(0, 0, PI / 2), 14, 5)
	for k in 5: f.boite(Vector3(0, .040, .005 + k * .005), Vector3(.0315, .026, .002), N)
	f.boite(Vector3(0, .058, -.148), Vector3(.004, .008, .006), Color(1, .4, .2), "lum")
	for s: float in [-1.0, 1.0]:
		f.boite(Vector3(s * .008, .058, .018), Vector3(.005, .008, .006), N)
	return f.maillage()
static func mitraillette(c: Color) -> Mesh:
	var f := Forme.new(); f.bloc(Vector3(0, .035, -.08), Vector3(.042, .062, .30), c, "plastique", .007); f.cyl(Vector3(0, .042, -.30), .012, .012, .17, N, "acier", Forme.rot(PI / 2), 12); f.cyl(Vector3(0, .042, -.27), .021, .021, .08, N, "acier", Forme.rot(PI / 2), 8); f.bloc(Vector3(0, -.048, .015), Vector3(.032, .105, .042), N, "caoutchouc", .008, Forme.rot(.25)); f.bloc(Vector3(0, -.06, -.09), Vector3(.026, .15, .038), N, "acier", .004, Forme.rot(-.12)); f.bloc(Vector3(0, -.035, -.185), Vector3(.026, .075, .03), N, "caoutchouc", .008)
	f.baton(Vector3(.012, .045, .07), Vector3(.012, .045, .22), .005, G, "acier", 6); f.baton(Vector3(-.012, .045, .07), Vector3(-.012, .045, .22), .005, G, "acier", 6); f.bloc(Vector3(0, .02, .225), Vector3(.034, .09, .018), N, "caoutchouc", .006); f.bloc(Vector3(0, .083, -.05), Vector3(.028, .034, .05), N, "acier", .004); f.disque(Vector3(0, .085, -.024), .010, Color(1, .3, .2), "lum", Forme.rot(PI / 2), 12); return f.maillage()
static func pompe(c: Color) -> Mesh:
	var f := Forme.new(); f.bloc(Vector3(0, .032, -.06), Vector3(.040, .058, .22), G, "acier", .008); f.bloc(Vector3(0, .0, .16), Vector3(.036, .07, .26), c, "vernis", .014, Forme.rot(-.16)); f.bloc(Vector3(0, -.022, .295), Vector3(.038, .115, .02), N, "caoutchouc", .006, Forme.rot(-.1)); f.bloc(Vector3(0, -.02, .028), Vector3(.032, .06, .06), c, "vernis", .014, Forme.rot(.5))
	for y: float in [.050, .020]: f.cyl(Vector3(0, y, -.42 if y > .03 else -.36), .0125, .0125, .54 if y > .03 else .40, N, "acier", Forme.rot(PI / 2), 14)
	f.bloc(Vector3(0, .018, -.32), Vector3(.044, .042, .17), c, "vernis", .014); f.sphere(Vector3(0, .066, -.685), .005, Color(1, .75, .3), "lum", 8); return f.maillage()
static func superpose(c: Color) -> Mesh:
	var f := Forme.new(); f.bloc(Vector3(0, .034, -.05), Vector3(.040, .066, .15), Color(.72, .70, .66), "chrome", .008); f.bloc(Vector3(0, .002, .16), Vector3(.038, .072, .27), c, "vernis", .015, Forme.rot(-.15)); f.bloc(Vector3(0, -.018, .30), Vector3(.040, .12, .02), N, "caoutchouc", .006, Forme.rot(-.1)); f.bloc(Vector3(0, -.018, .03), Vector3(.034, .06, .06), c, "vernis", .014, Forme.rot(.5))
	for y: float in [.054, .026]: f.cyl(Vector3(0, y, -.48), .0125, .0115, .72, N, "acier", Forme.rot(-PI / 2), 14)
	f.bloc(Vector3(0, .018, -.25), Vector3(.042, .036, .25), c, "vernis", .012); f.boite(Vector3(0, .070, -.48), Vector3(.008, .006, .72), N, "acier"); f.sphere(Vector3(0, .076, -.835), .005, Color(1, .4, .2), "lum", 8); return f.maillage()
static func tracer(par: Node3D, a: Vector3, b: Vector3, c := Color(1, .85, .4), r := .006) -> void:
	var m := MeshInstance3D.new(); var y := CylinderMesh.new(); y.top_radius = r; y.bottom_radius = r; y.height = 1; y.radial_segments = 5; y.rings = 1; var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = c; mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; y.material = mt; m.mesh = y; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; par.add_child(m); var d := b - a; var l := maxf(d.length(), .01); m.global_transform = Transform3D(Forme.vers(d / l) * Basis.from_scale(Vector3(1, l, 1)), (a + b) * .5); var w := par.create_tween(); w.tween_property(mt, "albedo_color:a", 0.0, .12); w.tween_callback(m.queue_free)
static func flash(par: Node3D, p: Vector3) -> void:
	var m := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = .035; s.height = .07; s.radial_segments = 7; s.rings = 4; s.material = Mat.couleur(Color(1, .85, .45), "lum"); m.mesh = s; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; par.add_child(m); m.global_position = p; var w := par.create_tween(); w.tween_property(m, "scale", Vector3.ONE * .1, .07); w.tween_callback(m.queue_free)
static func rayon_sphere(o: Vector3, d: Vector3, c: Vector3, r: float) -> float: # distance ou -1
	var m := c - o
	var b := m.dot(d)
	if b < 0:
		return -1.0
	var q := m.length_squared() - b * b; return b - sqrt(maxf(r * r - q, 0)) if q < r * r else -1.0
