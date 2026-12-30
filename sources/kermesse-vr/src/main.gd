class_name Main extends Node3D
## Une main : position, visée, boutons, élan pour les lancers. Le nœud suit la poignée de la manette.
var g := false # main gauche
var ctl: XRController3D
var aimc: XRController3D
var vise := Transform3D.IDENTITY # visée (monde), -Z vers l'avant
var gach := 0.0
var poig := 0.0
var stick := Vector2.ZERO
var gp := false; var gr := false; var gt := false # gâchette pressée / relâchée / tenue
var pp := false; var pr := false; var pt := false # poignée
var a := false; var ap := false; var b := false; var bp := false; var menu := false; var mp := false; var js := false; var jp := false
var hist: Array = []
var gant: Node3D
var sim := false
var actif := false
var jet := Vector3.INF # vitesse imposée (jeu à l'écran)
var jet_w := Vector3.ZERO
var tient := false # une chose est tenue : le gant se ferme
func _maj(dt: float) -> void:
	if not sim:
		actif = ctl.get_is_active(); var x := ctl.global_transform; global_transform = Transform3D(x.basis.orthonormalized(), x.origin); var v := aimc.global_transform; vise = Transform3D(v.basis.orthonormalized(), x.origin)
		gach = ctl.get_float("trigger"); poig = ctl.get_float("grip"); stick = ctl.get_vector2("primary")
		_b(ctl.is_button_pressed("ax_button"), ctl.is_button_pressed("by_button"), ctl.is_button_pressed("menu_button"), ctl.is_button_pressed("primary_click"))
	else: actif = true
	var t := gach > (.35 if gt else .55); gp = t and not gt; gr = gt and not t; gt = t
	t = poig > (.35 if pt else .55); pp = t and not pt; pr = pt and not t; pt = t
	hist.append([Time.get_ticks_usec() * 1e-6 if not sim else (hist[-1][0] + dt if hist.size() else 0.0), global_transform])
	while hist.size() > 14: hist.pop_front()
	if gant: gant.global_transform = vise
func _b(na: bool, nb: bool, nm: bool, nj := false) -> void:
	ap = na and not a; a = na; bp = nb and not b; b = nb; mp = nm and not menu; menu = nm; jp = nj and not js; js = nj
## saisir : gâchette ou poignée
func prend() -> bool: return gp or pp
func lache() -> bool: return (gr and not pt) or (pr and not gt)
func tenu() -> bool: return gt or pt
## Vitesse d'un point fixé à la main, par régression sur les derniers instants
func elan(local := Vector3.ZERO, duree := .075) -> Vector3:
	if jet != Vector3.INF: return jet
	if hist.size() < 3: return Vector3.ZERO
	var tf: float = hist[-1][0]; var n := 0; var st := 0.0; var sp := Vector3.ZERO; var stt := 0.0; var stp := Vector3.ZERO
	for h: Array in hist:
		var t: float = h[0] - tf
		if t < -duree: continue
		var p: Vector3 = h[1] * local; n += 1; st += t; sp += p; stt += t * t; stp += p * t
	var d := n * stt - st * st
	return (stp * n - sp * st) / d if n > 2 and d > 1e-9 else Vector3.ZERO
func rotation_elan() -> Vector3:
	if jet != Vector3.INF: return jet_w
	if hist.size() < 5: return Vector3.ZERO
	var h0: Array = hist[-5]; var h1: Array = hist[-1]; var dt: float = h1[0] - h0[0]
	if dt <= 0: return Vector3.ZERO
	var q: Quaternion = ((h1[1] as Transform3D).basis * (h0[1] as Transform3D).basis.inverse()).get_rotation_quaternion()
	var an := q.get_angle()
	if an > PI:
		an -= TAU
	return q.get_axis() * an / dt if absf(an) > 1e-4 else Vector3.ZERO
func vibre(force := .5, duree := .05) -> void:
	if ctl and not sim: ctl.trigger_haptic_pulse("haptic", 0, force, duree, 0)
static func fabrique_gant(c: Color, gauche: bool, manche := false) -> Node3D:
	var f := Forme.new(); var s := -1.0 if gauche else 1.0; var bl := Color(.97, .95, .91)
	f.sphere(Vector3(0, 0, .015), .046, bl, "maille", 14, Vector3(.92, .62, 1.12))
	for k in 4:
		var x := (-.030 + k * .020) * s; var l: float = [.040, .047, .044, .034][k]; var o := Vector3(x, .004, -.028); var p := o + Vector3(x * .15, -.004, -l * .6); var q := p + Vector3(0, -.014, -l * .42)
		f.baton(o, p, .0115, bl, "maille", 9); f.sphere(p, .0117, bl, "maille", 9); f.baton(p, q, .0112, bl, "maille", 9, .0095); f.sphere(q, .0097, bl, "maille", 9)
	var t0 := Vector3(-.036 * s, .002, .012); var t1 := t0 + Vector3(-.016 * s, .008, -.026); var t2 := t1 + Vector3(-.001 * s, .003, -.022); f.baton(t0, t1, .0135, bl, "maille", 9, .012); f.sphere(t1, .0122, bl, "maille", 9); f.baton(t1, t2, .0118, bl, "maille", 9, .010); f.sphere(t2, .0102, bl, "maille", 9)
	f.tour([Vector2(.034, 0), Vector2(.037, .012), Vector2(.038, .035), Vector2(.035, .038), Vector2(.031, .036), Vector2(.0, .02)], Vector3(0, 0, .055), [c, c, c, c.darkened(.2), Color(.1, .09, .09), Color(.05, .05, .05)], "maille", 16, Forme.rot(PI / 2)); f.anneau(Vector3(0, 0, .062), .038, .006, c.lightened(.3), "maille", Forme.rot(PI / 2), 18, 6)
	for k in 3: f.baton(Vector3((-.018 + k * .018) * s, .029, -.004), Vector3((-.015 + k * .015) * s, .028, .024), .0022, Color(.3, .28, .26), "mat", 5)
	if manche: f.tour([Vector2(0, .06), Vector2(.030, .06), Vector2(.034, .10), Vector2(.040, .22), Vector2(.050, .42), Vector2(.052, .6)], Vector3.ZERO, c.darkened(.08), "maille", 16, Forme.rot(PI / 2)); f.anneau(Vector3(0, 0, .105), .035, .006, c.lightened(.35), "maille", Forme.rot(PI / 2), 18, 6)
	var n := Node3D.new(); n.add_child(f.noeud()); return n
