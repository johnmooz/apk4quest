class_name Plat extends CanvasLayer
## Jeu sur écran plat (ordinateur, téléphone, tablette) : souris, clavier, manette ou doigt.
## Il déplace la caméra et anime les deux mains à la place des manettes du casque.
var app: Node; var cur := Vector2(640, 400); var clic := false; var clicp := false; var clicr := false; var clic2 := false; var tactile := false; var look := Vector2.ZERO; var taille := Vector2(1280, 800)
var ecran := TextureRect.new(); var hud: Hud; var prof := {}; var pour: Jeu; var charge := -1.0; var t_ch := 0.0; var t_lache := 9.0; var cible := Vector3.INF; var rep: MeshInstance3D; var arc_n: MeshInstance3D; var arc_m := ImmediateMesh.new()
var axe := Vector2.ZERO; var doigts := {}; var d_look := -1; var d_stick := -1; var stick0 := Vector2.ZERO; var stick_t := Vector2.ZERO; var bout := {}; var bout_av := {}; var der_cur := Vector2.ZERO; var vcur := Vector2.ZERO; var t := 0.0; var pad := false; var pad_a := false; var secousse := 0.0; var zoom_b := false; var fov := 60.0; var ecr_r := Rect2(); var tir_d := false; var anim_l := 0.0
const DOUX := .7 # repère vert de la jauge
func _init(a: Node) -> void: app = a; layer = 5
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; tactile = OS.has_feature("mobile"); hud = Hud.new(); hud.p = self; hud.set_anchors_preset(Control.PRESET_FULL_RECT); hud.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(hud)
	ecran.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; ecran.stretch_mode = TextureRect.STRETCH_SCALE; ecran.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(ecran); ecran.visible = false
	var f := Forme.new(); f.anneau(Vector3.ZERO, .17, .018, Color(1, .80, .25), "lum", Basis.IDENTITY, 30, 6); f.disque(Vector3(0, .004, 0), .05, Color(1, .95, .8), "lum", Basis.IDENTITY, 16); rep = f.noeud(false); app.add_child(rep); rep.visible = false
	arc_n = MeshInstance3D.new(); arc_n.mesh = arc_m; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(1, .92, .65, .8); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.disable_fog = true; arc_n.material_override = m; arc_n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; app.add_child(arc_n)
	get_viewport().size_changed.connect(_dim); _dim()
func _dim() -> void:
	taille = Vector2(get_viewport().get_visible_rect().size); var e := minf(taille.x / 1280, taille.y / 800); var s := Vector2(1280, 800) * e; ecr_r = Rect2((taille - s) / 2, s); ecran.position = ecr_r.position; ecran.size = s
	if app.ui: app.ui.size = Vector2i(s.round()); app.ui.size_2d_override = Vector2i(1280, 800); app.ui.size_2d_override_stretch = true; ecran.texture = app.ui.get_texture()
func capture() -> bool: return prof.get("m", "") == "vise" and not app.ui_ouverte and not tactile
func _ui_ev(p: Vector2, a: bool, r: bool) -> void: app.clic_ui((p - ecr_r.position) / ecr_r.size * Vector2(1280, 800), a, r)
func _input(e: InputEvent) -> void:
	if e is InputEventMouse and e.device == InputEvent.DEVICE_ID_EMULATION and prof.get("m", "") == "vise" and not app.ui_ouverte: return
	if e is InputEventMouseMotion:
		pad = false; cur = e.position
		if app.ui_ouverte: _ui_ev(cur, false, false)
		elif Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: _tourne(e.relative * .0021)
	elif e is InputEventMouseButton:
		pad = false
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED: cur = e.position
		if app.ui_ouverte:
			if e.button_index == MOUSE_BUTTON_LEFT: _ui_ev(cur, e.pressed, not e.pressed)
		else:
			if e.button_index == MOUSE_BUTTON_LEFT and not _sur_bouton(cur): clic = e.pressed
			if e.button_index == MOUSE_BUTTON_RIGHT: clic2 = e.pressed
			if e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_UP: molette = 1
			if e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_DOWN: molette = -1
		if not e.pressed and e.button_index == MOUSE_BUTTON_LEFT: clic = false
	elif e is InputEventScreenTouch:
		tactile = true
		if app.ui_ouverte: return
		if e.pressed:
			if hud.bouton_sous(e.position) == "": points[e.index] = e.position
			_doigt(e.index, e.position)
		else: points.erase(e.index); _leve(e.index)
	elif e is InputEventScreenDrag:
		if app.ui_ouverte: return
		if e.index == d_look: _tourne(e.relative * .0042 * 800 / taille.y)
		if e.index == d_stick: stick_t = ((e.position - stick0) / (taille.y * .11)).limit_length(1)
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_F11: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
		if app.ui_ouverte: app.ui.touche(e)
		elif e.keycode == KEY_ESCAPE or e.keycode == KEY_P: pause()
	elif e is InputEventJoypadButton:
		pad = true
		if app.ui_ouverte:
			if e.button_index == JOY_BUTTON_A: _ui_ev(cur, e.pressed, not e.pressed)
			if e.button_index == JOY_BUTTON_B and e.pressed: app.ui.retour()
		else:
			if e.button_index == JOY_BUTTON_A: clic = e.pressed
			if e.button_index == JOY_BUTTON_START and e.pressed: pause()
var molette := 0
func _notification(q: int) -> void:
	if q == NOTIFICATION_WM_GO_BACK_REQUEST and app:
		if app.ui_ouverte: app.ui.retour()
		else: pause()
func pause() -> void:
	if app.jeu and not app.occupe and app.ui.page != "resultats" and not app.ui_ouverte: app.demande_pause()
func _sur_bouton(p: Vector2) -> bool: return tactile and hud.bouton_sous(p) != ""
func _doigt(i: int, p: Vector2) -> void:
	var b := hud.bouton_sous(p)
	if b == "pause": pause(); return
	if b != "": doigts[i] = b; bout[b] = true; return
	if prof.get("m", "") == "vise":
		if prof.get("marche", false) and p.x < taille.x * .4 and d_stick < 0: d_stick = i; stick0 = p; stick_t = Vector2.ZERO
		elif d_look < 0: d_look = i
func _leve(i: int) -> void:
	if doigts.has(i): bout.erase(doigts[i]); doigts.erase(i)
	if i == d_look: d_look = -1
	if i == d_stick: d_stick = -1; stick_t = Vector2.ZERO
func _tourne(d: Vector2) -> void:
	var z := app.cam.fov / 60.0 as float
	look.x -= d.x * z
	look.y = clampf(look.y - d.y * z, -1.35, 1.35)
	if prof.has("lim"):
		look.x = clampf(look.x, -prof.lim, prof.lim)
func replace(yaw := 0.0) -> void: look = Vector2(0, 0) if prof.get("m", "") == "vise" else look
func hud_doigts() -> Array: return points.values()
var points := {}
func touche_t(k: Key) -> bool: return Input.is_physical_key_pressed(k)
# ------------------------------------------------ à chaque image
func maj(dt: float) -> void:
	t += dt; t_lache += dt; clicp = false; clicr = false
	if app.jeu != pour: _change()
	ecran.visible = app.ui_ouverte; hud.visible = not app.ui_ouverte or app.jeu == null
	var js := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)); var jd := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	if js.length() < .18: js = Vector2.ZERO
	if jd.length() < .18: jd = Vector2.ZERO
	if js != Vector2.ZERO or jd != Vector2.ZERO: pad = true
	axe = Vector2(float(touche_t(KEY_D) or touche_t(KEY_RIGHT)) - float(touche_t(KEY_A) or touche_t(KEY_LEFT)), float(touche_t(KEY_W) or touche_t(KEY_UP)) - float(touche_t(KEY_S) or touche_t(KEY_DOWN))) + Vector2(js.x, -js.y) + Vector2(stick_t.x, -stick_t.y); axe = axe.limit_length(1)
	var vise: bool = prof.get("m", "") == "vise"
	if pad:
		if vise and not app.ui_ouverte: _tourne(jd * jd.length() * dt * 2.6)
		else:
			cur = (cur + (js + jd) * dt * taille.y * .95).clamp(Vector2.ZERO, taille)
			if app.ui_ouverte and js + jd != Vector2.ZERO: _ui_ev(cur, false, false)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if capture() and app.jeu else (Input.MOUSE_MODE_HIDDEN if app.jeu and not app.ui_ouverte or pad else Input.MOUSE_MODE_VISIBLE)
	vcur = vcur.lerp((cur - der_cur) / maxf(dt, .001) / taille.y, 1 - exp(-dt * 25)); der_cur = cur
	var c: bool = (clic or touche_t(KEY_SPACE) or bout.has("feu") or (pad and Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT) > .5)) and not app.ui_ouverte
	if app.ui_ouverte: clic = false; clic2 = false
	clicp = c and not tir_d; clicr = tir_d and not c; tir_d = c; secousse = maxf(0, secousse - dt * 2.5)
	if app.jeu == null or prof.is_empty(): _orbite(dt); return
	var j: Jeu = app.jeu; _camera(dt, vise); var g: Main = app.main_faible(); var d: Main = app.main_forte()
	d._b(touche_t(KEY_R) or bout.has("a") or Input.is_joy_button_pressed(0, JOY_BUTTON_X), false, false); g._b(touche_t(KEY_E) or bout.has("b") or molette != 0 or Input.is_joy_button_pressed(0, JOY_BUTTON_Y), false, false); molette = 0
	zoom_b = clic2 or bout.has("zoom") or (pad and Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT) > .5); app.mains[0].stick = axe if prof.get("marche", false) else Vector2.ZERO; app.mains[1].stick = Vector2.ZERO
	repos(g); cible = Vector3.INF; charge = -1.0; arc_m.clear_surfaces()
	if not app.occupe and (not get_tree().paused): j.main_plat(self, dt)
	rep.visible = cible != Vector3.INF and prof.get("repere", true)
	if rep.visible: rep.global_position = cible; rep.scale = Vector3.ONE * clampf(cible.distance_to(app.cam.global_position) * .16, .25, 3) * (1 + sin(t * 6) * .06)
func _change() -> void:
	pour = app.jeu; prof = {}; look = Vector2.ZERO; charge = -1.0; t_ch = 0; bout.clear(); doigts.clear(); points.clear(); d_look = -1; d_stick = -1; stick_t = Vector2.ZERO; rep.visible = false; tir_d = true
	arc_m.clear_surfaces()
	for m: Main in app.mains: m.jet = Vector3.INF; m.gach = 0; m.poig = 0
	if pour and pour.tab: pour.tab.visible = false
	if pour: prof = pour.plat(); fov = prof.get("fov", 58.0); app.cam.fov = fov
func _orbite(dt: float) -> void: ## derrière les menus : la fête foraine défile doucement
	var a := t * .05
	app.cam.fov = 55
	app.cam.global_transform = Transform3D(Basis(Vector3.UP, .35 * sin(a * 2.1)) * Forme.rot(-.02), Vector3(sin(a) * 1.6, 1.75, .8))
	for m: Main in app.mains:
		m.gant.visible = false
func base() -> Transform3D: return Transform3D(Basis(Vector3.UP, app.hist_yaw), app.hist_pos)
func _camera(dt: float, vise: bool) -> void:
	var o: Vector3 = prof.get("cam", Vector3(0, 1.62, 0)); var pi: float = prof.get("pitch", -.12); var c := (cur / taille - Vector2(.5, .5)) * 2
	if not vise:
		var s: float = prof.get("suit", .16); look = look.lerp(Vector2(-c.x * s, -c.y * s * .5), 1 - exp(-dt * 7))
	var pos: Vector3 = base() * o if not prof.has("abs") else prof.abs; var b := Basis(Vector3.UP, (app.hist_yaw if not prof.has("yaw") else prof.yaw) + look.x) * Forme.rot(pi + look.y)
	if secousse > 0: b = b * Forme.rot(sin(t * 61) * .012 * secousse, sin(t * 47) * .012 * secousse, 0)
	var u := 1.0 if vise else 1 - exp(-dt * 12)
	if app.cam.global_position.distance_to(pos) > 1.5: u = 1.0
	app.cam.global_transform = Transform3D(app.cam.global_basis.orthonormalized().slerp(b, u), app.cam.global_position.lerp(pos, u)); app.cam.fov = lerpf(app.cam.fov, prof.get("fov", 58.0) if not vise or not prof.has("zoom") or not zoom_b else prof.zoom, 1 - exp(-dt * 12))
func repos(m: Main) -> void: tient(m, app.cam.global_transform * Vector3(-.42 if m == app.main_faible() else .42, -.62, -.62), -app.cam.global_basis.z); m.gach = 0; m.poig = 0
func tient(m: Main, p: Vector3, dir: Vector3, roulis := 0.0, haut := Vector3.UP) -> void:
	var z := -dir.normalized(); var up := haut if absf(z.dot(haut)) < .97 else Vector3.BACK; var x := up.cross(z).normalized(); var b := Basis(x, z.cross(x), z)
	if roulis != 0: b = b * Forme.rot(0, 0, roulis)
	m.vise = Transform3D(b, p); m.global_transform = Transform3D(b, p)
func rayon() -> Array: return [app.cam.project_ray_origin(cur), app.cam.project_ray_normal(cur)]
func sur_plan(pl: Plane) -> Vector3:
	var r := rayon(); var q: Variant = pl.intersects_ray(r[0], r[1]); return q if q != null else r[0] + r[1] * 6
func sur_monde(loin := 9.0, exclu: Array = []) -> Vector3:
	var r := rayon(); var q := PhysicsRayQueryParameters3D.create(r[0], r[0] + r[1] * 60); var x: Array[RID] = []
	for b: Variant in exclu:
		if b is CollisionObject3D: x.append(b.get_rid())
	q.exclude = x; var h: Dictionary = app.get_world_3d().direct_space_state.intersect_ray(q); return h.position if h else r[0] + r[1] * loin
## La jauge monte et descend tant qu'on appuie. Renvoie vrai quand on relâche.
func jauge(dt: float, vit := 1.0) -> bool:
	if clicp: t_ch = 0.0
	if tir_d: t_ch += dt * vit; var u := fmod(t_ch * .95, 2.0); charge = u if u < 1 else 2 - u; anim_l = charge; return false
	if clicr: t_lache = 0; charge = anim_l; return true
	return false
func precis() -> float: return [1.0, .7, .35][clampi(int(Sauve.d.force), 0, 2)]
func force(f: float) -> float: return 1.0 + (f - DOUX) * .75 * precis()
## Geste de lancer : la main arme pendant la charge puis part vers l'avant
func geste(m: Main, dt: float, bas := false) -> bool:
	var ok := jauge(dt); var a := anim_l if tir_d or clicr else 0.0; var c: Transform3D = app.cam.global_transform; var p := Vector3(.25, -.27, -.55); var l := 0.0
	if tir_d or clicr: p += Vector3(.02, -.06 if bas else .05, .20) * a
	elif t_lache < .3: l = sin(t_lache / .3 * PI); p += Vector3(-.05, .10 if bas else .04, -.24) * l
	tient(m, c * p, (c.basis * Vector3(0, .05 + (.35 * a if not bas else -.3 * a), -1)).normalized()); m.gach = 1.0 if tir_d else 0.0; return ok
## Dessine la trajectoire prévue, en pointillés
func trace(p: Vector3, v: Vector3, g: float, fin: float, duree := 1.6) -> void:
	arc_m.clear_surfaces(); arc_m.surface_begin(Mesh.PRIMITIVE_TRIANGLES); var x: Vector3 = app.cam.global_basis.x; var y: Vector3 = app.cam.global_basis.y; var n := 0
	for k in 60:
		var s := k * duree / 60 + fmod(t * .12, duree / 60); var q := p + v * s - Vector3(0, .5 * g * s * s, 0)
		if q.y < fin and v.y - g * s < 0: break
		var r := .010 + q.distance_to(app.cam.global_position) * .0018
		for w in 8:
			for z: Vector2 in [Vector2.ZERO, Vector2.from_angle(TAU * w / 8), Vector2.from_angle(TAU * (w + 1) / 8)]: arc_m.surface_add_vertex(q + (x * z.x + y * z.y) * r)
		n += 1
	if n == 0:
		for w in 3: arc_m.surface_add_vertex(p)
	arc_m.surface_end()

## Affichage tête haute : scores, temps, jauge, viseur, boutons tactiles
class Hud extends Control:
	var p: Plat; var ft: Font; var f7: Font; var ann_e := 0.0
	const VN := Color(.055, .231, .227, .86); const CR := Color(1, .957, .871); const MO := Color(.99, .76, .22)
	func _ready() -> void: ft = load("res://police/lilita-one-latin-400-normal.woff2"); f7 = load("res://police/fredoka-latin-700-normal.woff2")
	func _process(_dt: float) -> void: queue_redraw()
	func e() -> float: return minf(size.y / 800, size.x / 1100)
	func pave(r: Rect2, c: Color, ray := 18.0, bord := Color(0, 0, 0, 0)) -> void:
		var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(int(ray * e())); s.anti_aliasing_size = 1.2; s.shadow_color = Color(0, .05, .05, .28); s.shadow_size = int(5 * e()); s.shadow_offset = Vector2(0, 3 * e())
		if bord.a > 0: s.set_border_width_all(int(3 * e())); s.border_color = bord
		draw_style_box(s, r)
	func tx(q: Vector2, s: String, t: float, c := CR, f: Font = null, al := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0, bord := 0.0) -> void:
		var g := f if f else f7; var k := int(t * e()); var y := q + Vector2(0, g.get_ascent(k))
		if bord > 0: draw_string_outline(g, y, s, al, w, k, int(bord * e()), Color(.03, .13, .13, c.a))
		draw_string(g, y, s, al, w, k, c)
	func boutons() -> Array: # [id, centre, rayon, texte]
		var l := [["pause", Vector2(size.x - 46 * e(), 46 * e()), 30 * e(), "II"]]
		if not p.tactile or p.prof.is_empty(): return l
		if p.prof.get("m", "") == "vise": l.append(["feu", Vector2(size.x - 105 * e(), size.y - 120 * e()), 66 * e(), p.prof.get("feu", "Tir")])
		var k := 0
		for b: Array in p.prof.get("btn", []):
			if b[0] == "g" or b[0] == "d": l.append([b[0], Vector2(105 * e() if b[0] == "g" else size.x - 105 * e(), size.y - 120 * e()), 62 * e(), b[1]]); continue
		for b: Array in p.prof.get("btn", []):
			if b[0] == "g" or b[0] == "d": continue
			var a := PI * (.98 + k * .30); l.append([b[0], Vector2(size.x - 105 * e(), size.y - 120 * e()) + Vector2(cos(a), sin(a)) * 142 * e(), 44 * e(), b[1]]); k += 1
		return l
	func bouton_sous(q: Vector2) -> String:
		for b: Array in boutons():
			if q.distance_to(b[1]) < b[2] * 1.12: return b[0]
		return ""
	func _draw() -> void:
		var k := e(); var j: Jeu = p.app.jeu
		if p.app.ui_ouverte: return
		if j and is_instance_valid(j) and j.tab and not p.app.occupe:
			var d: Dictionary = j.tab.der
			if not d.is_empty():
				var nl: int = d.l.size(); var w := 270 * k; var h := (16 + nl * 36) * k; pave(Rect2(16 * k, 16 * k, w, h), VN)
				for i in nl:
					var y := (24 + i * 36) * k
					if i == d.a and nl > 1: pave(Rect2(21 * k, y - 3 * k, w - 10 * k, 35 * k), Color(.95, .64, .12, .9), 12)
					var c := Cat.coul(int(j.j[i].coul)) if i < j.n() and nl == j.n() else MO; draw_circle(Vector2(40 * k, y + 14 * k), 9 * k, c); draw_arc(Vector2(40 * k, y + 14 * k), 9 * k, 0, TAU, 20, CR, 2 * k, true)
					tx(Vector2(58 * k, y), str(d.l[i][0]), 23); tx(Vector2(16 * k, y), str(d.l[i][1]), 24, MO if i != d.a or nl == 1 else CR, null, HORIZONTAL_ALIGNMENT_RIGHT, w - 14 * k)
				if d.p != "":
					var yy := 24 * k + h
					for s: String in (d.p as String).split("\n"): tx(Vector2(22 * k, yy), s, 19, CR, null, HORIZONTAL_ALIGNMENT_LEFT, -1, 7); yy += 25 * k
				var lt := ft.get_string_size(d.t, HORIZONTAL_ALIGNMENT_LEFT, -1, int(38 * k)).x + 56 * k; pave(Rect2(size.x / 2 - lt / 2, 12 * k, lt, 56 * k), VN, 28); tx(Vector2(0, 19 * k), d.t, 38, MO, ft, HORIZONTAL_ALIGNMENT_CENTER, size.x)
		if j: j.dessine(self, k)
		if j and p.prof.get("m", "") != "" and not p.app.occupe:
			var vis: bool = p.prof.m == "vise"; var c := size / 2 if vis else p.cur
			if vis:
				if p.prof.get("croix", true) and not (p.zoom_b and p.prof.get("lunette", false)):
					for s: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]: draw_line(c + s * 7 * k, c + s * 19 * k, Color(0, 0, 0, .5), 6 * k, true); draw_line(c + s * 8 * k, c + s * 18 * k, Color(1, 1, 1), 2.6 * k, true)
					draw_circle(c, 2.6 * k, MO)
			elif p.prof.get("croix", true) and (not p.tactile or p.tir_d): draw_arc(c, 13 * k, 0, TAU, 28, Color(0, .08, .08, .6), 7 * k, true); draw_arc(c, 13 * k, 0, TAU, 28, CR, 3.2 * k, true); draw_circle(c, 3 * k, MO)
			if p.charge >= 0:
				var r := 48 * k; var a0 := -PI * 1.25; var a1 := PI * .25; draw_arc(c, r, a0, a1, 48, Color(.03, .13, .13, .8), 20 * k, true)
				if not p.prof.get("libre", false): draw_arc(c, r, a0 + (a1 - a0) * (Plat.DOUX - .09), a0 + (a1 - a0) * (Plat.DOUX + .09), 16, Color(.35, .86, .42), 13 * k, true)
				var u := p.charge; var cc := Color(.35, .75, 1).lerp(MO, minf(u * 1.4, 1)).lerp(Color(1, .33, .2), clampf(u * 4 - 3.1, 0, 1)); draw_arc(c, r, a0, a0 + (a1 - a0) * maxf(u, .01), 40, Color(cc, .75), 7 * k, true); var q := Vector2.from_angle(a0 + (a1 - a0) * u) * r; draw_circle(c + q, 10 * k, CR); draw_circle(c + q, 6 * k, cc)
		if p.tactile and p.prof.get("marche", false):
			var c0 := p.stick0 if p.d_stick >= 0 else Vector2(130 * k, size.y - 130 * k); draw_circle(c0, 80 * k, Color(1, 1, 1, .14)); draw_arc(c0, 80 * k, 0, TAU, 40, Color(1, 1, 1, .45), 3 * k, true); draw_circle(c0 + p.stick_t * 60 * k, 34 * k, Color(1, 1, 1, .5))
		if j:
			for b: Array in boutons():
				var a: bool = p.bout.has(b[0]); draw_circle(b[1] + Vector2(0, 4 * k), b[2], Color(0, .05, .05, .3)); draw_circle(b[1], b[2], Color(.89, .27, .18, .92) if b[0] == "feu" else VN if not a else Color(.1, .5, .47, .95)); draw_arc(b[1], b[2] - 2 * k, 0, TAU, 40, CR, 3 * k, true); var fs := 30 if b[0] == "feu" else 20 if b[0] != "pause" else 26
				tx(b[1] - Vector2(b[2], fs * .62 * k), b[3], fs, CR, null, HORIZONTAL_ALIGNMENT_CENTER, b[2] * 2)
			if j.t < 9 and not p.app.occupe:
				var al := clampf(9 - j.t, 0, 1); var s: String = Cat.jeu(j.id).get("ap2" if p.tactile else "ap", ""); var ls := s.split("\n"); var w := 0.0
				for q: String in ls: w = maxf(w, f7.get_string_size(q, HORIZONTAL_ALIGNMENT_LEFT, -1, int(24 * k)).x)
				w += 50 * k; var h := (20 + ls.size() * 31) * k; var bh := (100 * k if j.id == "fps" else 0.0); pave(Rect2(size.x / 2 - w / 2, size.y - h - 20 * k - bh, w, h), Color(VN, VN.a * al), 20)
				for i in ls.size(): tx(Vector2(0, size.y - h - 12 * k - bh + i * 31 * k), ls[i], 24, Color(CR, al), null, HORIZONTAL_ALIGNMENT_CENTER, size.x)
		if p.app.t_ann > 0:
			var a := clampf(p.app.t_ann * 4, 0, 1); var z: float = p.app.ann.scale.x; var fs := 84.0 * z; var s: String = p.app.ann.text; tx(Vector2(0, size.y * .27 - fs * .5 * k), s, fs, Color(MO, a), ft, HORIZONTAL_ALIGNMENT_CENTER, size.x, 22)
			if p.app.ann2.text != "" and not (j and j.t < 9): tx(Vector2(0, size.y * .27 + 52 * k), p.app.ann2.text, 32, Color(CR, a), f7, HORIZONTAL_ALIGNMENT_CENTER, size.x, 14)
