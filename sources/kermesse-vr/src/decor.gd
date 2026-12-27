class_name Decor extends Node3D
## Les douze lieux : sol, ciel, lumière, objets, musique, et ce qui change la partie (frottement, gravité, vent)
const L := {
	"jardin": {"nom": "Mon jardin", "sol": "herbe", "csol": Color(.46, .62, .32), "amb": "oiseaux", "frot": .75, "am": 1.6, "vent": .4, "soleil": Color(1, .95, .85), "e": 1.15, "el": 48.0, "ambi": Color(.62, .72, .80), "horizon": Color(.72, .86, .96), "terrain": "gravier", "cter": Color(.86, .76, .60)},
	"plage": {"nom": "La plage", "sol": "sable", "csol": Color(.80, .69, .49), "amb": "mer", "frot": .95, "am": 3.4, "vent": 1.0, "soleil": Color(1, .96, .86), "e": 1.25, "el": 56.0, "ambi": Color(.66, .76, .84), "horizon": Color(.70, .88, .97), "terrain": "sable", "cter": Color(.70, .57, .38)},
	"camping": {"nom": "Le camping", "sol": "herbe", "csol": Color(.50, .60, .30), "amb": "feu", "frot": .8, "am": 1.8, "vent": .3, "soleil": Color(1, .72, .45), "e": 1.15, "el": 20.0, "ambi": Color(.58, .50, .56), "horizon": Color(.96, .68, .46), "terrain": "gravier", "cter": Color(.72, .60, .45)},
	"paris": {"nom": "Paris, tour Eiffel", "sol": "herbe", "csol": Color(.46, .66, .32), "amb": "foule", "frot": .7, "am": 1.2, "vent": .5, "soleil": Color(1, .86, .66), "e": 1.15, "el": 34.0, "ambi": Color(.62, .62, .70), "horizon": Color(.97, .85, .72), "terrain": "gravier", "cter": Color(.90, .82, .68)},
	"bretagne": {"nom": "Port breton", "sol": "pierre", "csol": Color(.70, .69, .67), "amb": "mer", "frot": .65, "am": .9, "vent": 2.2, "soleil": Color(.96, .95, .92), "e": 1.0, "el": 42.0, "ambi": Color(.64, .70, .75), "horizon": Color(.82, .88, .90), "terrain": "sable", "cter": Color(.72, .66, .55)},
	"montagne": {"nom": "Station de ski", "sol": "neige", "csol": Color(.76, .80, .87), "amb": "vent", "frot": .45, "am": 2.2, "vent": 1.6, "soleil": Color(1, .97, .9), "e": 1.05, "el": 44.0, "ambi": Color(.62, .72, .88), "horizon": Color(.72, .86, .97), "terrain": "neige", "cter": Color(.62, .69, .80)},
	"egypte": {"nom": "Pyramides", "sol": "sable", "csol": Color(.76, .58, .35), "amb": "vent", "frot": .95, "am": 3.0, "vent": 1.3, "soleil": Color(1, .90, .70), "e": 1.3, "el": 46.0, "ambi": Color(.72, .66, .58), "horizon": Color(.97, .87, .68), "terrain": "sable", "cter": Color(.64, .46, .27)},
	"japon": {"nom": "Jardin japonais", "sol": "herbe", "csol": Color(.48, .62, .36), "amb": "oiseaux", "frot": .7, "am": 1.4, "vent": .5, "soleil": Color(1, .82, .74), "e": 1.1, "el": 26.0, "ambi": Color(.70, .62, .72), "horizon": Color(1, .82, .80), "terrain": "gravier", "cter": Color(.84, .82, .78)},
	"foire": {"nom": "Fête foraine", "sol": "gravier", "csol": Color(.42, .40, .44), "amb": "foule", "frot": .7, "am": 1.2, "vent": .2, "soleil": Color(.55, .60, .95), "e": .45, "el": 50.0, "ambi": Color(.46, .38, .52), "horizon": Color(.12, .08, .20), "terrain": "gravier", "cter": Color(.62, .56, .52)},
	"lune": {"nom": "Base lunaire", "sol": "lune", "csol": Color(.62, .62, .64), "amb": "machine", "frot": .85, "am": 1.5, "vent": 0.0, "soleil": Color(1, 1, .97), "e": 1.7, "el": 30.0, "ambi": Color(.24, .25, .30), "horizon": Color(0, 0, .01), "g": 3.2, "terrain": "lune", "cter": Color(.74, .74, .76)},
	"bar": {"nom": "Le bistrot", "sol": "parquet", "csol": Color(.55, .36, .22), "amb": "foule", "frot": .5, "am": .5, "vent": 0.0, "soleil": Color(1, .84, .62), "e": .55, "el": 62.0, "ambi": Color(.62, .48, .38), "horizon": Color(.1, .07, .05), "int": true, "terrain": "parquet", "cter": Color(.7, .5, .32)},
	"neon": {"nom": "Salle néon", "sol": "moquette", "csol": Color(.15, .11, .24), "amb": "machine", "frot": .55, "am": .6, "vent": 0.0, "soleil": Color(.72, .70, 1), "e": .5, "el": 65.0, "ambi": Color(.42, .36, .62), "horizon": Color(.05, .03, .1), "int": true, "terrain": "moquette", "cter": Color(.24, .16, .42)}}
const ORDRE := ["jardin", "plage", "camping", "paris", "bretagne", "montagne", "egypte", "japon", "foire", "lune", "bar", "neon"]
const DEHORS := ["jardin", "plage", "camping", "paris", "bretagne", "montagne", "egypte", "japon", "foire", "lune"]
var id := "jardin"
var i := {}
var zone := Rect2(-4, -10, 8, 13)   # surface de jeu à laisser libre (x, z)
var couloir := 0.0                  # longueur dégagée vers -Z (sniper)
var R := RandomNumberGenerator.new()
var anim: Array = []
var t := 0.0
var soleil: DirectionalLight3D
var env: Environment
var interieur := false
var piece := Rect2()
var f: Forme

func monte(nom: String, z: Rect2, cl := 0.0, ombres := true) -> void:
	id = nom; i = L[nom]; zone = z; couloir = cl; R.seed = hash(nom) + 5; interieur = i.get("int", false)
	env = Environment.new(); env.background_mode = Environment.BG_SKY; var sk := Sky.new()
	if interieur:
		env.background_mode = Environment.BG_COLOR; env.background_color = i.horizon
	else:
		var pm := PanoramaSkyMaterial.new(); pm.panorama = Mat.texture("ciel_" + nom, false); sk.sky_material = pm; sk.radiance_size = Sky.RADIANCE_SIZE_128; env.sky = sk
		env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	if interieur:
		var g := GradientTexture2D.new(); var gr := Gradient.new(); g.fill_from = Vector2(0, 0); g.fill_to = Vector2(0, 1); g.width = 64; g.height = 64
		gr.offsets = PackedFloat32Array([0, .18, .24, .45, .5, .56, 1]); var a: Color = i.ambi
		gr.colors = PackedColorArray([a.lightened(.55), Color(1, .93, .8), a, a.darkened(.35), a.lightened(.3), a.darkened(.5), a.darkened(.6)]); g.gradient = gr
		var pm := PanoramaSkyMaterial.new(); pm.panorama = g; sk.sky_material = pm; sk.radiance_size = Sky.RADIANCE_SIZE_128; env.sky = sk; env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = i.ambi; env.ambient_light_energy = .66
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC; env.tonemap_white = 2.2; env.tonemap_exposure = 1.0 if interieur or nom in ['foire', 'lune'] else .84
	if not interieur and nom != "lune":
		env.fog_enabled = true; env.fog_light_color = i.horizon; env.fog_density = .0016 if nom != "foire" else .004; env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	soleil = DirectionalLight3D.new(); soleil.light_color = i.soleil; soleil.light_energy = i.e * (.62 if not interieur else 1.0); soleil.rotation = Vector3(-deg_to_rad(i.el), deg_to_rad(-36), 0)
	soleil.shadow_enabled = ombres; soleil.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; soleil.directional_shadow_max_distance = 22; soleil.shadow_bias = .04; soleil.shadow_normal_bias = 1.2; soleil.shadow_opacity = .8; add_child(soleil)
	f = Forme.new(); _sol(); call("_" + nom)
	var n := f.noeud(); add_child(n); f = null

func gravite() -> float: return i.get("g", 9.81)
func pris(x: float, z: float, m := 1.5) -> bool:
	if zone.grow(m).has_point(Vector2(x, z)): return true
	return couloir > 0 and z < 3 and z > -couloir and absf(x) < 11 + m - z * .05
func _process(dt: float) -> void:
	t += dt
	for a: Callable in anim: a.call(t, dt)
func _sol() -> void:
	var c := StaticBody3D.new(); var s := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = Vector3(900, 2, 900); s.shape = b; s.position.y = -1; c.add_child(s)
	var pm := PhysicsMaterial.new(); pm.friction = i.frot; pm.bounce = .12; c.physics_material_override = pm; c.set_meta("sol", true); add_child(c)
	if interieur:
		_piece(); return
	# sol en couronnes avec variations de teinte
	var g := Forme.new(); var ray := [0.0, 4.0, 9.0, 15.0, 24.0, 40.0, 70.0, 130.0, 260.0, 420.0]; var cs: Color = i.csol; var sg := 28
	var cc := func(r: float, k: int) -> Color:
		var a := TAU * (k % sg) / sg; var v := 0.0 if r < 5 else sin(r * .31 + a * 3) * .05 + sin(r * .17 - a * 5 + 1) * .05
		return cs.lightened(v) if v > 0 else cs.darkened(-v)
	for q in ray.size() - 1:
		for k in sg:
			var p := func(r: float, z: int) -> Vector3: return Vector3(cos(TAU * z / sg) * r, 0, sin(TAU * z / sg) * r)
			var s0 := g._s(i.sol); var n0: int = s0[0].size()
			g.quad(p.call(ray[q + 1], k), p.call(ray[q + 1], k + 1), p.call(ray[q], k + 1), p.call(ray[q], k), cs, i.sol)
			if s0[0].size() > n0: s0[2][n0] = cc.call(ray[q + 1], k); s0[2][n0 + 1] = cc.call(ray[q + 1], k + 1); s0[2][n0 + 2] = cc.call(ray[q], k + 1); s0[2][n0 + 3] = cc.call(ray[q], k)
	var sol := g.noeud(false); add_child(sol)

# ---------- objets
func semer(m: Mesh, n: int, r0: float, r1: float, e0 := .8, e1 := 1.25, marge := 1.5, filtre := Callable(), ombre := true) -> void:
	var tr: Array[Transform3D] = []; var essais := 0
	while tr.size() < n and essais < n * 12:
		essais += 1; var a := R.randf() * TAU; var r := sqrt(R.randf_range(r0 * r0, r1 * r1)); var x := cos(a) * r + zone.get_center().x; var z := sin(a) * r + zone.get_center().y
		if pris(x, z, marge) or (filtre.is_valid() and not filtre.call(x, z)): continue
		var e := R.randf_range(e0, e1); tr.append(Transform3D(Basis(Vector3.UP, R.randf() * TAU).scaled(Vector3(e, e * R.randf_range(.9, 1.12), e)), Vector3(x, 0, z)))
	multi(m, tr, ombre)
func multi(m: Mesh, tr: Array[Transform3D], ombre := true) -> void:
	if tr.is_empty(): return
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = m; mm.instance_count = tr.size()
	for k in tr.size(): mm.set_instance_transform(k, tr[k])
	var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ombre else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n)
static func m_arbre(c := Color(.42, .62, .26), h := 5.0, g := 1.0) -> Mesh:
	var f := Forme.new(); var br := Color(.45, .34, .25)
	f.tour([Vector2(.26, 0), Vector2(.17, .4), Vector2(.13, h * .45), Vector2(.05, h * .7)], Vector3.ZERO, br, "ecorce", 8)
	f.baton(Vector3(0, h * .36, 0), Vector3(.8, h * .56, .2), .06, br, "ecorce", 6, .03); f.baton(Vector3(0, h * .4, 0), Vector3(-.7, h * .6, -.3), .06, br, "ecorce", 6, .03)
	for q: Array in [[0, .74, 0, 1.25], [.85, .62, .3, .9], [-.8, .64, -.35, .95], [.15, .62, -.85, .85], [-.25, .6, .85, .88], [.1, .92, .05, .8]]:
		f.sphere(Vector3(q[0], h * q[1], q[2]), q[3], c.darkened(R0.randf() * .12), "feuille", 11, Vector3(1, .82, 1), Basis.IDENTITY, .13, g + q[0] * 3)
	return f.maillage()
static var R0 := RandomNumberGenerator.new()
static func m_sapin(c := Color(.20, .40, .24), neige := false, h := 6.0) -> Mesh:
	var f := Forme.new(); f.cyl(Vector3(0, .5, 0), .16, .12, 1.0, Color(.40, .30, .22), "ecorce", Basis.IDENTITY, 7, false)
	for k in 6:
		var y := .7 + k * (h - .7) / 6.4; var r := (1.55 - k * .23); var dh := h / 6.4 * 1.75
		var p := []
		for z in 3:
			p.append(Vector2([r, r * .52, .02][z], y + [0.0, dh * .42, dh][z]))
		f.tour([Vector2(r * .3, y + .1)] + p, Vector3.ZERO, [c.darkened(.45), c.darkened(.1), c, c.lightened(.1)], "feuille", 9, Forme.rot(0, k * .7, 0))
		if neige: f.tour([Vector2(r * .9, y + .09), Vector2(r * .5, y + dh * .45), Vector2(.02, y + dh * 1.02)], Vector3.ZERO, Color(.95, .97, 1), "neige", 9, Forme.rot(0, k * .7, 0))
	return f.maillage()
static func m_palmier(h := 6.0) -> Mesh:
	var f := Forme.new(); var p := Vector3.ZERO; var br := Color(.62, .48, .34)
	for k in 8:
		var q := Vector3(pow((k + 1) / 8.0, 2) * 1.1, (k + 1) * h / 8, 0); f.baton(p, q + Vector3(0, .05, 0), .17 - k * .009, br.darkened(.12 * (k % 2)), "ecorce", 8, .13 - k * .008); p = q
	for k in 11:
		var a := TAU * k / 11 + .2; var d := Vector3(cos(a), 0, sin(a)); var o := p; var w := Vector3(-d.z, 0, d.x); var lp := .06
		for s in 6:
			var u := (s + 1) / 6.0; var n := p + d * u * 2.5 + Vector3.UP * (.75 * u - 1.95 * u * u * (1.0 + .25 * (k % 3))); var l := sin(PI * minf(u * .93 + .05, 1)) * .42
			var cv := Color(.33, .56, .22).lightened(.1 * (k % 3))
			for sg: float in [-1.0, 1.0]:
				var A: Vector3 = o; var B: Vector3 = n; var C: Vector3 = n + w * sg * l - Vector3.UP * l * .35; var D: Vector3 = o + w * sg * lp - Vector3.UP * lp * .35
				f.quad(A, B, C, D, cv, "toile", 1, .7)
			o = n; lp = l
	for k in 4: f.sphere(p + Vector3(cos(k * 1.6) * .2, -.15, sin(k * 1.6) * .2), .13, Color(.42, .28, .16), "uni", 8)
	return f.maillage()
static func m_buisson(c: Color, fl := Color(0, 0, 0, 0)) -> Mesh:
	var f := Forme.new()
	for q: Array in [[0, .4, 0, .55], [.45, .32, .1, .42], [-.4, .3, -.15, .42], [.05, .3, .42, .4]]: f.sphere(Vector3(q[0], q[1], q[2]), q[3], c, "feuille", 10, Vector3(1, .85, 1), Basis.IDENTITY, .12, q[0] * 7)
	if fl.a > 0:
		for k in 22: var a := k * 2.4; var r := .25 + (k % 5) * .13; f.sphere(Vector3(cos(a) * r, .74 - r * r * .55, sin(a) * r), .05, fl.lightened(.1 * (k % 3)), "mat", 6)
	return f.maillage()
static func m_touffe(c: Color, n := 9, h := .22, fl := Color(0, 0, 0, 0)) -> Mesh:
	var f := Forme.new()
	for k in n:
		var a := k * 2.4; var r := .04 + (k % 4) * .035; var p := Vector3(cos(a) * r, 0, sin(a) * r); var d := Vector3(cos(a), 0, sin(a)); var w := Vector3(-d.z, 0, d.x) * .012; var y := h * (.6 + .4 * ((k * 7) % 5) / 4.0)
		var hau := p + Vector3(d.x * h * .4, y, d.z * h * .4); f.tri(p - w, hau, p + w, c.lightened(.08 * (k % 3)), "toile")
		if fl.a > 0 and k % 3 == 0:
			for z in 5: f.sphere(hau + Vector3(cos(z * 1.257) * .022, .005, sin(z * 1.257) * .022), .014, fl, "mat", 5)
			f.sphere(hau + Vector3(0, .01, 0), .013, Color(1, .8, .2), "mat", 5)
	return f.maillage()
static func m_rocher(c: Color, g := 1.0, mat := "pierre") -> Mesh:
	var f := Forme.new(); f.sphere(Vector3(0, .25, 0), .6, c, mat, 11, Vector3(1.1, .7, .9), Basis.IDENTITY, .14, g); return f.maillage()
func maison(p: Vector3, yaw: float, l: float, pr: float, h: float, mur: Color, toit: Color, mmur := "crepi", colombage := false, volets := Color(.25, .42, .55)) -> void:
	f.pousse(Forme.pl(p, yaw)); f.boite(Vector3(0, h * .5, 0), Vector3(l, h, pr), mur, mmur); f.boite(Vector3(0, .18, 0), Vector3(l + .12, .36, pr + .12), mur.darkened(.35), "pierre")
	var ht := pr * .42; var a := Vector3(l * .5 + .3, h - .12, pr * .5 + .35); var tm := "brique"
	f.quad(Vector3(-a.x, h + ht, 0), Vector3(a.x, h + ht, 0), Vector3(a.x, a.y, a.z), Vector3(-a.x, a.y, a.z), toit, tm); f.quad(Vector3(a.x, h + ht, 0), Vector3(-a.x, h + ht, 0), Vector3(-a.x, a.y, -a.z), Vector3(a.x, a.y, -a.z), toit, tm)
	f.quad(Vector3(-a.x, a.y, a.z), Vector3(a.x, a.y, a.z), Vector3(a.x, h + ht - .16, 0), Vector3(-a.x, h + ht - .16, 0), toit.darkened(.5), "uni")
	for s: float in [-1.0, 1.0]:
		var x := s * l * .5
		if s > 0: f.tri(Vector3(x, h + ht - .1, 0), Vector3(x, h, -pr * .5), Vector3(x, h, pr * .5), mur, mmur)
		else: f.tri(Vector3(x, h + ht - .1, 0), Vector3(x, h, pr * .5), Vector3(x, h, -pr * .5), mur, mmur)
	f.boite(Vector3(l * .28, h + ht * .9, -pr * .12), Vector3(.6, 1.3, .6), mur.darkened(.25), "brique")
	var z := pr * .5; f.bloc(Vector3(0, 1.05, z + .02), Vector3(1.05, 2.1, .1), volets.darkened(.1), "bois"); f.sphere(Vector3(.38, 1.05, z + .1), .04, Color(.9, .75, .35), "or", 8); f.boite(Vector3(0, 2.2, z + .06), Vector3(1.3, .14, .2), mur.lightened(.2), "pierre")
	for et in maxi(1, int(h / 2.7)):
		for k: int in ([-1, 1] if et == 0 else [-1, 0, 1]):
			var q := Vector3(k * l * .3, 1.5 + et * 2.6, z)
			if q.y + .7 > h: continue
			f.boite(q + Vector3(0, 0, .015), Vector3(1.0, 1.2, .08), Color(.95, .95, .92)); f.boite(q + Vector3(0, 0, .03), Vector3(.86, 1.06, .08), Color(.30, .40, .48), "laque")
			f.boite(q + Vector3(0, 0, .05), Vector3(.05, 1.06, .08), Color(.95, .95, .92)); f.boite(q + Vector3(0, .1, .05), Vector3(.86, .05, .08), Color(.95, .95, .92)); f.boite(q + Vector3(0, -.68, .08), Vector3(1.2, .08, .22), mur.lightened(.15), "pierre")
			for s: float in [-1.0, 1.0]: f.bloc(q + Vector3(s * .78, 0, .05), Vector3(.5, 1.22, .06), volets, "bois")
	if colombage:
		for k in 5: f.boite(Vector3(-l * .5 + l * k / 4, h * .5, z + .01), Vector3(.14, h, .06), Color(.35, .22, .14), "bois")
		for y: float in [h * .52, h - .1]: f.boite(Vector3(0, y, z + .02), Vector3(l, .14, .06), Color(.35, .22, .14), "bois")
	f.retire()
func immeuble(p: Vector3, yaw: float, l: float, et: int) -> void: # haussmannien
	f.pousse(Forme.pl(p, yaw)); var h := 4.0 + et * 3.2; var c := Color(.90, .83, .70); f.boite(Vector3(0, h * .5, 0), Vector3(l, h, 9), c, "crepi")
	var zz := Color(.42, .47, .54); f.quad(Vector3(-l * .5 + .2, h + 3, 3.2), Vector3(l * .5 - .2, h + 3, 3.2), Vector3(l * .5, h, 4.6), Vector3(-l * .5, h, 4.6), zz, "uni"); f.quad(Vector3(-l * .5, h + 3, -4), Vector3(l * .5, h + 3, -4), Vector3(l * .5 - .2, h + 3, 3.2), Vector3(-l * .5 + .2, h + 3, 3.2), zz.darkened(.2))
	for s: float in [-1.0, 1.0]: f.boite(Vector3(s * (l * .5 - .1), h + 1.4, 0), Vector3(.25, 2.8, 8.4), c.darkened(.12), "brique")
	var n := int(l / 2.4)
	for e in et + 1:
		var y := 2.0 + e * 3.2
		f.boite(Vector3(0, y + 1.75, 4.62), Vector3(l, .16, .3), c.lightened(.2))
		if e in [1, et]: f.boite(Vector3(0, y - .62, 4.95), Vector3(l, .75, .05), Color(.10, .10, .12, 1), "uni")
		for k in n:
			var x := (k - (n - 1) * .5) * 2.4
			f.boite(Vector3(x, y, 4.52), Vector3(1.05 if e else 1.7, 2.0 if e else 2.6, .1), Color(.23, .30, .36) if (k * 7 + e * 3) % 5 else Color(.95, .82, .5), "laque")
			f.boite(Vector3(x, y, 4.55), Vector3(.06, 2.0, .1), Color(.93, .92, .88))
			if e == et: f.boite(Vector3(x, h + 1.3, 4.0), Vector3(1.1, 1.5, .8), Color(.88, .84, .74)); f.boite(Vector3(x, h + 1.3, 4.42), Vector3(.8, 1.2, .05), Color(.25, .32, .38), "laque")
	for k in n:
		if k % 3 == 1: f.quad(Vector3((k - n * .5) * 2.4, 3.6, 4.6), Vector3((k - n * .5 + 2) * 2.4, 3.6, 4.6), Vector3((k - n * .5 + 2) * 2.4, 2.9, 6.2), Vector3((k - n * .5) * 2.4, 2.9, 6.2), Color(.70, .16, .14), "toile")
	f.retire()
func relief(c: Color, h: float, r: float, g: float, neige := 0.0, plis := 40, dents := 1.0) -> void:
	var m := "lum"; var p := []; var hh := []; var hz: Color = i.horizon; c = c.lerp(hz, .5)
	for k in plis + 1:
		var a := TAU * (k % plis) / plis; var y := (absf(sin(a * 2 + g)) * .45 + absf(sin(a * 5 + g * 2)) * .3 + absf(sin(a * 11 + g * 3)) * .18 * dents + .16 * absf(sin(a * 23 + g)) * dents) * h; p.append(Vector3(cos(a) * r, -1, sin(a) * r)); hh.append(y)
	var q := Forme.new()
	for k in plis:
		var e := .72; var a: Vector3 = p[k]; var b: Vector3 = p[k + 1]; var A: Vector3 = a * 1.12 + Vector3.UP * hh[k]; var B: Vector3 = b * 1.12 + Vector3.UP * hh[k + 1]; var md := Vector3(1, 1, 1)
		var am := a.lerp(A, e); var bm := b.lerp(B, e); var o := .82 + .18 * sin(k * 2.3 + g)
		var ch := Color(.93, .96, 1).lerp(hz, .25) if neige > 0 else c.lightened(.08)
		q.quad(am, bm, b, a, c * Color(o, o, o), m); q.quad(A, B, bm, am, ch * Color(o, o, o), m)
	var n := q.noeud(false); add_child(n)
func eau(p: Vector3, l: float, pr: float, c: Color) -> void:
	var n := MeshInstance3D.new(); var pl := PlaneMesh.new(); pl.size = Vector2(l, pr); pl.subdivide_width = 24; pl.subdivide_depth = 24; n.mesh = pl; n.position = p; var s := ShaderMaterial.new(); s.shader = load("res://src/eau.gdshader"); s.set_shader_parameter("teinte", c); s.set_shader_parameter("relief", Mat.texture("neige_n")); s.set_shader_parameter("ciel", i.horizon); n.material_override = s; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n)
func guirlande(a: Vector3, b: Vector3, n := 14, cols := [Color(1, .85, .5)], creux := .9) -> void:
	var o := a
	for k in n:
		var u := (k + 1.0) / n; var p := a.lerp(b, u) - Vector3.UP * sin(PI * u) * creux; f.baton(o, p, .012, Color(.12, .1, .1), "mat", 4); o = p
		if k < n - 1: f.sphere(p - Vector3(0, .09, 0), .06, cols[k % cols.size()], "lum", 8); f.cyl(p - Vector3(0, .025, 0), .03, .02, .05, Color(.1, .1, .1), "mat", Basis.IDENTITY, 6)
func fanions(a: Vector3, b: Vector3, n := 16) -> void:
	var o := a; var cs := [Color(.89, .28, .2), Color(1, .95, .85), Color(.96, .72, .18), Color(.12, .45, .42)]
	for k in n:
		var u := (k + 1.0) / n; var p := a.lerp(b, u) - Vector3.UP * sin(PI * u) * .7; f.baton(o, p, .008, Color(.9, .9, .85), "mat", 4); f.tri(o, p, (o + p) * .5 - Vector3.UP * .34, cs[k % 4], "toile"); o = p
func reverbere(p: Vector3, c := Color(.10, .22, .18)) -> void:
	f.tour([Vector2(.18, 0), Vector2(.18, .15), Vector2(.09, .3), Vector2(.06, .9), Vector2(.05, 3.1), Vector2(.12, 3.25)], p, c, "fonte", 10); f.tour([Vector2(.10, 3.28), Vector2(.17, 3.62)], p, Color(1, .92, .7), "lum", 6); f.tour([Vector2(.22, 3.62), Vector2(.02, 3.85)], p, c, "fonte", 6)
func banc(p: Vector3, yaw: float) -> void:
	f.pousse(Forme.pl(p, yaw))
	for k in 4: f.bloc(Vector3(0, .45, -.18 + k * .12), Vector3(1.7, .035, .1), Color(.45, .62, .35).darkened(.4), "bois"); f.bloc(Vector3(0, .58 + k * .11, -.27 - k * .02), Vector3(1.7, .09, .03), Color(.45, .62, .35).darkened(.4), "bois")
	for s: float in [-.7, .7]: f.boite(Vector3(s, .22, 0), Vector3(.06, .44, .4), Color(.12, .14, .14), "fonte"); f.boite(Vector3(s, .7, -.3), Vector3(.05, .55, .05), Color(.12, .14, .14), "fonte")
	f.retire()
func table_pn(p: Vector3, yaw := 0.0) -> void:
	f.pousse(Forme.pl(p, yaw)); var c := Color(.70, .52, .34)
	for k in 5: f.bloc(Vector3(0, .74, -.32 + k * .16), Vector3(1.9, .045, .15), c, "bois")
	for s: float in [-1.0, 1.0]:
		for k in 2: f.bloc(Vector3(0, .45, s * (.72 + k * .16)), Vector3(1.9, .045, .15), c, "bois")
		f.bloc(Vector3(s * .7, .42, 0), Vector3(.07, .07, 1.7), c.darkened(.15), "bois")
		for q: float in [-1.0, 1.0]: f.baton(Vector3(s * .7, 0, q * .68), Vector3(s * .7, .73, q * .22), .045, c.darkened(.15), "bois", 5)
	f.retire()
func parasol(p: Vector3, c: Color, e := 1.0) -> void:
	f.pousse(Forme.pl(p, R.randf() * 3, e)); f.cyl(Vector3(0, 1.1, 0), .025, .025, 2.2, Color(.92, .9, .85), "uni", Basis.IDENTITY, 8)
	for k in 10:
		var a := TAU * k / 10
		var b := TAU * (k + 1) / 10
		var q := func(r: float, y: float, z: float) -> Vector3: return Vector3(cos(z) * r, y, sin(z) * r)
		var cc := c if k % 2 else Color(.98, .96, .9)
		f.tri(q.call(.0, 2.32, a), q.call(.8, 2.18, a), q.call(.8, 2.18, b), cc, "toile"); f.quad(q.call(.8, 2.18, b), q.call(.8, 2.18, a), q.call(1.35, 1.86, a), q.call(1.35, 1.86, b), cc, "toile"); f.quad(q.call(1.35, 1.86, b), q.call(1.35, 1.86, a), q.call(1.35, 1.72, a), q.call(1.35, 1.72, b), cc, "toile")
	f.retire()
func tente(p: Vector3, yaw: float, c: Color) -> void:
	f.pousse(Forme.pl(p, yaw)); var w := 1.25; var l := 1.7; var h := 1.55
	for s: float in [-1.0, 1.0]:
		var pts := [Vector3(0, h, -l), Vector3(0, h + .05, l), Vector3(s * w * .62, h * .62, l), Vector3(s * w * .62, h * .62, -l)]; var bs := [Vector3(s * w * .62, h * .62, -l), Vector3(s * w * .62, h * .62, l), Vector3(s * w, 0, l), Vector3(s * w, 0, -l)]
		f._qs(pts, s < 0, c, "toile", 1); f._qs(bs, s < 0, c.darkened(.08), "toile", 1)
		f.baton(Vector3(s * w, .02, l), Vector3(s * (w + .7), .02, l + .5), .008, Color(.95, .95, .9), "uni", 4)
	f.tri(Vector3(0, h, -l), Vector3(w, 0, -l), Vector3(-w, 0, -l), c.darkened(.15), "toile"); f.tri(Vector3(0, h, l - .1), Vector3(-w * .9, 0, l - .1), Vector3(-w * .1, 0, l + .1), c.darkened(.2), "toile"); f.tri(Vector3(0, h, l - .1), Vector3(w * .1, 0, l + .1), Vector3(w * .9, 0, l - .1), c.darkened(.2), "toile")
	f.boite(Vector3(0, .5, l - .5), Vector3(.9, 1, .02), Color(.12, .1, .1), "mat"); f.retire()
func caravane(p: Vector3, yaw: float, c: Color) -> void:
	f.pousse(Forme.pl(p, yaw)); var pts := PackedVector2Array(); 
	for q: Vector2 in [Vector2(-2.1, .45), Vector2(-2.25, 1.2), Vector2(-1.95, 2.2), Vector2(-1.5, 2.45), Vector2(1.5, 2.45), Vector2(1.95, 2.2), Vector2(2.25, 1.2), Vector2(2.1, .45)]: pts.append(q)
	f.plaque(pts, 2.1, Vector3.ZERO, Color(.96, .95, .92), "plastique"); f.boite(Vector3(0, 1.0, 1.06), Vector3(4.35, .22, .02), c, "plastique")
	f.bloc(Vector3(-.9, 1.68, 1.05), Vector3(1.1, .7, .06), Color(.25, .35, .42), "laque", .03); f.bloc(Vector3(1.25, 1.4, 1.05), Vector3(.75, 1.75, .06), Color(.88, .88, .85), "plastique", .03); f.bloc(Vector3(1.25, 1.8, 1.09), Vector3(.45, .5, .03), Color(.25, .35, .42), "laque")
	for s: float in [-1.0, 1.0]: f.cyl(Vector3(-.1, .34, s * .95), .34, .34, .22, Color(.1, .1, .1), "caoutchouc", Forme.rot(PI / 2), 16); f.cyl(Vector3(-.1, .34, s * 1.07), .18, .18, .02, Color(.8, .8, .8), "acier", Forme.rot(PI / 2), 12)
	f.baton(Vector3(-2.2, .5, 0), Vector3(-3.1, .45, 0), .05, Color(.3, .3, .3), "acier")
	f.quad(Vector3(-1.6, 2.35, 1.05), Vector3(1.8, 2.35, 1.05), Vector3(1.8, 2.05, 3.0), Vector3(-1.6, 2.05, 3.0), c.lightened(.15), "toile")
	for s: float in [-1.6, 1.8]: f.baton(Vector3(s, 0, 3), Vector3(s, 2.05, 3), .02, Color(.8, .8, .8), "acier", 6)
	f.retire()
func bateau(p: Vector3, yaw: float, c: Color, voile := false) -> Node3D:
	var g := Forme.new(); var n := 9; var o: Array = []
	for k in n + 1:
		var u := float(k) / n; var w := .85 * pow(sin(PI * clampf(u * .72 + .28, 0, 1)), .7); var z := (u - .5) * 5.2; o.append([Vector3(w, .85 + pow(1 - u, 3) * .35, z), Vector3(w * .72, .2, z * .95), Vector3(0, -.15, z * .9)])
	for k in n:
		for q in 2:
			for s: float in [1.0, -1.0]:
				var m := Vector3(s, 1, 1); g._qs([o[k][q] * m, o[k + 1][q] * m, o[k + 1][q + 1] * m, o[k][q + 1] * m], s < 0, c if q == 0 else c.darkened(.45), "bois", 1)
		g.quad(o[k][0] * Vector3(-.93, .85, 1), o[k][0] * Vector3(.93, .85, 1), o[k + 1][0] * Vector3(.93, .85, 1), o[k + 1][0] * Vector3(-.93, .85, 1), Color(.72, .56, .38), "bois")
	g.quad(o[n][0] * Vector3(-1, 1, 1), o[n][0], o[n][2], o[n][2], c.darkened(.1), "bois")
	if voile:
		g.cyl(Vector3(0, 3.6, -.5), .06, .04, 6, Color(.8, .65, .45), "bois"); g.tri(Vector3(.02, 6.4, -.45), Vector3(.35, 1.4, 2.3), Vector3(.02, 1.4, -.4), Color(.80, .30, .20), "toile"); g.tri(Vector3(0, 5.8, -.6), Vector3(0, 1.2, -.6), Vector3(.2, 1.2, -2.6), Color(.97, .94, .86), "toile")
	else: g.bloc(Vector3(0, 1.45, .7), Vector3(1.1, 1.3, 1.3), Color(.96, .96, .93), "bois", .05); g.boite(Vector3(0, 1.75, .04), Vector3(.9, .45, .02), Color(.2, .3, .36), "laque"); g.boite(Vector3(0, 2.13, .7), Vector3(1.3, .08, 1.5), c, "bois"); g.cyl(Vector3(0, 2.9, .9), .03, .02, 1.6, Color(.8, .8, .8), "acier", Basis.IDENTITY, 6)
	var m := g.noeud(); m.position = p; m.rotation.y = yaw; add_child(m); var h := R.randf() * 6
	anim.append(func(tt: float, _d: float) -> void: m.position.y = p.y + sin(tt * .9 + h) * .07; m.rotation.z = sin(tt * .7 + h) * .035)
	return m
func particules(n: int, c: Color, chute: float, boite: Vector3, taille := .03, deriv := .3, haut := 4.0) -> void:
	var p := CPUParticles3D.new(); var q := QuadMesh.new(); q.size = Vector2(taille, taille); var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = c; m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; m.cull_mode = BaseMaterial3D.CULL_DISABLED; q.material = m; p.mesh = q
	p.amount = n; p.lifetime = 9; p.preprocess = 9; p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; p.emission_box_extents = boite; p.position = Vector3(zone.get_center().x, haut, zone.get_center().y); p.direction = Vector3(deriv, -1, deriv * .4); p.spread = 20; p.gravity = Vector3.ZERO; p.initial_velocity_min = chute * .7; p.initial_velocity_max = chute * 1.3; p.angle_max = 360; p.angular_velocity_max = 90; p.scale_amount_min = .5; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(p)
func lueur(p: Vector3, c: Color, e := 1.2, r := 8.0) -> OmniLight3D:
	var l := OmniLight3D.new(); l.position = p; l.light_color = c; l.light_energy = e; l.omni_range = r; add_child(l); return l
func _c() -> Vector2: return zone.get_center()
func _bord(a: float, r: float) -> Vector3: # point au-delà de la zone dans la direction a
	var c := _c(); var d := Vector2(cos(a), sin(a)); var k := minf((zone.size.x * .5 + r) / maxf(absf(d.x), .001), (zone.size.y * .5 + r) / maxf(absf(d.y), .001)); return Vector3(c.x + d.x * k, 0, c.y + d.y * k)
func _loin() -> float: return maxf(couloir, 0.0)

# ---------- lieux
func _jardin() -> void:
	var b := _bord(0, 0).x; var zf := zone.position.y; var zb := zone.end.y
	semer(m_touffe(Color(.42, .62, .24)), 260, 1, 26, .8, 1.5, .3, Callable(), false); semer(m_touffe(Color(.42, .62, .24), 12, .26, Color(1, 1, 1)), 50, 3, 22, .8, 1.3, .5, Callable(), false); semer(m_touffe(Color(.42, .62, .24), 12, .3, Color(.93, .3, .25)), 40, 3, 22, .8, 1.3, .5, Callable(), false)
	semer(m_buisson(Color(.36, .56, .24), Color(.95, .45, .62)), 9, 6, 18); semer(m_buisson(Color(.34, .54, .22), Color(.98, .85, .35)), 7, 6, 18)
	semer(m_arbre(Color(.44, .64, .26), 5, 1), 9, 11, 24, .85, 1.2, 3); semer(m_arbre(Color(.54, .66, .28), 7, 4), 90, 34, 95, .9, 1.7, 5)
	maison(Vector3(0, 0, zb + 13), PI, 13, 8, 5.4, Color(.97, .92, .82), Color(.72, .36, .24), "crepi", false, Color(.30, .50, .55)); maison(Vector3(b + 26, 0, _c().y - 6), -PI / 2, 10, 7, 3.2, Color(.88, .80, .70), Color(.55, .30, .24)); maison(Vector3(-b - 27, 0, _c().y + 4), PI / 2, 10, 7, 5.4, Color(.93, .88, .80), Color(.48, .34, .30), "brique")
	# barrière, balançoire, potager, barbecue
	if couloir == 0:
		for k in 46: var x := -b - 14 + k * (2 * b + 28) / 45.0; f.bloc(Vector3(x, .55, zf - 13), Vector3(.14, 1.1, .035), Color(.97, .97, .94), "bois")
		for y: float in [.35, .8]: f.bloc(Vector3(0, y, zf - 13.04), Vector3(2 * b + 28, .08, .04), Color(.93, .93, .9), "bois")
		f.pousse(Forme.pl(Vector3(b + 5.5, 0, zf + 1), .5)); var r := Color(.80, .25, .18)
		for s: float in [-1.6, 1.6]: f.baton(Vector3(s, 0, -.8), Vector3(s, 2.4, 0), .05, r, "laque"); f.baton(Vector3(s, 0, .8), Vector3(s, 2.4, 0), .05, r, "laque")
		f.baton(Vector3(-1.7, 2.4, 0), Vector3(1.7, 2.4, 0), .05, r, "laque")
		for s: float in [-.7, .7]:
			for q: float in [-.22, .22]: f.baton(Vector3(s + q, 2.4, 0), Vector3(s + q, .55, 0), .01, Color(.7, .7, .7), "acier", 5)
			f.bloc(Vector3(s, .53, 0), Vector3(.52, .04, .2), Color(.96, .75, .2), "bois")
		f.retire()
	table_pn(Vector3(-b - 4.5, 0, zb - 1.5), .3); parasol(Vector3(-b - 4.5, 0, zb - .2), Color(.86, .30, .22), 1.15)
	f.pousse(Forme.pl(Vector3(-b - 4, 0, zb - 5.5), .8)); f.sphere(Vector3(0, .85, 0), .34, Color(.13, .13, .14), "fonte", 16, Vector3(1, .75, 1)); 
	for k in 3: f.baton(Vector3(cos(k * 2.1) * .18, .7, sin(k * 2.1) * .18), Vector3(cos(k * 2.1) * .42, 0, sin(k * 2.1) * .42), .018, Color(.6, .6, .6), "acier", 6)
	f.retire()
func _plage() -> void:
	var b := _bord(0, 0).x; var zf := zone.position.y; var zb := zone.end.y; var m := -b - 9.0
	eau(Vector3(m - 150, .05, -60), 300, 700, Color(.05, .47, .60)); f.quad(Vector3(m - 1, .02, -400), Vector3(m + 2.6, .02, -400), Vector3(m + 2.6, .02, 300), Vector3(m - 1, .02, 300), Color(.74, .60, .40), "sable")
	var dr := func(x: float, _z: float) -> bool: return x > m + 5
	semer(m_palmier(6), 14, 9, 34, .8, 1.25, 3, dr); semer(m_palmier(7), 36, 36, 100, .9, 1.4, 6, dr); semer(m_touffe(Color(.62, .66, .34), 12, .5), 90, 8, 40, .8, 1.6, 1, func(x: float, _z: float) -> bool: return x > b + 5, false); semer(m_rocher(Color(.66, .60, .52), 2), 12, 10, 40, .5, 1.6, 2)
	var cs := [Color(.89, .28, .2), Color(.15, .55, .62), Color(.96, .72, .18), Color(.90, .45, .55)]
	for k in 7:
		var p := Vector3(-b - 3.6 - (k % 2) * 1.4, 0, zb + 2 - k * 4.6)
		if pris(p.x, p.z, 1):
			continue
		parasol(p, cs[k % 4]); f.bloc(p + Vector3(.9, .02, .3), Vector3(.9, .02, 1.8), cs[(k + 1) % 4], "tissu", .01); f.bloc(p + Vector3(.9, .05, -.45), Vector3(.5, .08, .25), Color(1, 1, .95), "tissu")
		if k % 3 == 0: f.sphere(p + Vector3(1.9, .2, .6), .2, cs[(k + 2) % 4], "plastique", 14)
	# cabane du surveillant, château de sable
	f.pousse(Forme.pl(Vector3(b + 6, 0, zf + 2), -1.1))
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]: f.baton(Vector3(s.x * 1.3, 0, s.y * 1.3), Vector3(s.x, 1.9, s.y), .07, Color(.85, .78, .66), "bois")
	f.bloc(Vector3(0, 1.95, 0), Vector3(3, .12, 3), Color(.85, .78, .66), "bois"); f.bloc(Vector3(0, 3, -.2), Vector3(2.1, 2, 1.9), Color(.95, .95, .92), "bois"); f.boite(Vector3(0, 3.1, .77), Vector3(1.5, .9, .05), Color(.2, .32, .38), "laque"); f.bloc(Vector3(0, 4.1, 0), Vector3(3, .1, 3), Color(.88, .28, .2), "bois", .02, Forme.rot(.12)); 
	for k in 7: f.bloc(Vector3(0, .25 + k * .27, 2.9 - k * .21), Vector3(.8, .05, .16), Color(.85, .78, .66), "bois")
	f.retire()
	f.pousse(Forme.pl(Vector3(b + 2.2, 0, zb - 2.4), .4)); var cs2 := Color(.86, .70, .46); f.boite(Vector3(0, .12, 0), Vector3(.7, .24, .7), cs2, "sable")
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]: f.cyl(Vector3(s.x * .36, .2, s.y * .36), .13, .11, .4, cs2, "sable"); f.cyl(Vector3(s.x * .36, .47, s.y * .36), .13, .01, .16, cs2.darkened(.1), "sable")
	f.cyl(Vector3(0, .35, 0), .17, .14, .5, cs2, "sable"); f.baton(Vector3(0, .6, 0), Vector3(0, .85, 0), .008, Color(.9, .9, .9)); f.tri(Vector3(0, .85, 0), Vector3(.16, .79, 0), Vector3(0, .72, 0), Color(.9, .2, .2), "toile"); f.retire()
	bateau(Vector3(m - 26, .1, -20), .7, Color(.95, .95, .92), true); bateau(Vector3(m - 50, .1, 12), 2.2, Color(.2, .4, .6), true); relief(Color(.42, .62, .60), 26, 330, 1.2, 0, 60)
func _camping() -> void:
	var b := _bord(0, 0).x; var zf := zone.position.y; var zb := zone.end.y
	semer(m_sapin(Color(.24, .40, .22), false, 7), 26, 13, 30, .8, 1.3, 4); semer(m_sapin(Color(.20, .34, .20), false, 9), 150, 32, 100, .9, 1.7, 6); semer(m_touffe(Color(.48, .58, .26)), 240, 1, 26, .8, 1.5, .3, Callable(), false); semer(m_rocher(Color(.56, .53, .50), 3), 10, 8, 26, .4, 1, 1)
	var cs := [Color(.90, .45, .16), Color(.18, .48, .50), Color(.85, .70, .22), Color(.55, .24, .30), Color(.30, .50, .28)]
	for k in 5:
		var p := _bord([.5, 2.75, 3.6, -.35, 2.2][k], 4.6)
		if not pris(p.x, p.z, 1.8):
			tente(p, atan2(_c().x - p.x, _c().y - p.z), cs[k])
	caravane(Vector3(b + 7.5, 0, zb + 2), -1.0, Color(.86, .42, .2)); caravane(Vector3(-b - 8.5, 0, zb + 3), .9, Color(.2, .5, .52)); table_pn(Vector3(b + 3.6, 0, zb + 3.2), .4)
	# feu de camp
	var q := Vector3(-b - 3.6, 0, zb + 1.2)
	for k in 9: f.sphere(q + Vector3(cos(k * .7) * .5, .06, sin(k * .7) * .5), .13, Color(.45, .43, .42), "pierre", 8)
	for k in 5: f.baton(q + Vector3(cos(k * 1.26) * .36, .02, sin(k * 1.26) * .36), q + Vector3(cos(k * 1.26) * -.04, .42, sin(k * 1.26) * -.04), .05, Color(.28, .18, .12), "ecorce", 7)
	for k in 3: f.cyl(q + Vector3(cos(k * 2 + .4) * 1.5, .2, sin(k * 2 + .4) * 1.5), .2, .2, .4, Color(.5, .36, .24), "ecorce", Basis.IDENTITY, 12); f.disque(q + Vector3(cos(k * 2 + .4) * 1.5, .402, sin(k * 2 + .4) * 1.5), .19, Color(.85, .68, .45), "fil", Basis.IDENTITY, 12)
	var p := CPUParticles3D.new(); var sm := SphereMesh.new(); sm.radius = .09; sm.height = .2; sm.radial_segments = 6; sm.rings = 3; var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.vertex_color_use_as_albedo = true; sm.material = mt; p.mesh = sm; p.amount = 26; p.lifetime = .8; p.position = q + Vector3(0, .15, 0); p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius = .16; p.direction = Vector3.UP; p.spread = 12; p.gravity = Vector3(0, .6, 0); p.initial_velocity_min = .5; p.initial_velocity_max = 1.1; var cu := Curve.new(); cu.add_point(Vector2(0, 1)); cu.add_point(Vector2(1, .05)); p.scale_amount_curve = cu; var g := Gradient.new(); g.colors = PackedColorArray([Color(1, .85, .3), Color(.9, .25, .05)]); p.color_ramp = g; add_child(p)
	var l := lueur(q + Vector3(0, .8, 0), Color(1, .55, .2), 1.6, 7); anim.append(func(tt: float, _d: float) -> void: l.light_energy = 1.5 + sin(tt * 11) * .2 + sin(tt * 17.3) * .2)
	for s: float in [-1.0, 1.0]: f.cyl(Vector3(s * (b + 2.6), 1.7, zf - 1), .05, .04, 3.4, Color(.45, .33, .22), "ecorce"); f.cyl(Vector3(s * (b + 2.6), 1.7, zb), .05, .04, 3.4, Color(.45, .33, .22), "ecorce"); guirlande(Vector3(s * (b + 2.6), 3.3, zf - 1), Vector3(s * (b + 2.6), 3.3, zb), 18)
	eau(Vector3(b + 75, .03, -30), 90, 120, Color(.30, .30, .42)); relief(Color(.42, .34, .40), 60, 340, 2.2)
func _paris() -> void:
	var b := _bord(0, 0).x; var zf := zone.position.y; var zb := zone.end.y; var gr := Color(.90, .82, .68); var lz := maxf(couloir + 30, 95.0)
	for s: float in [-1.0, 1.0]: f.quad(Vector3(s * (b + 4.5) - 2.2, .015, -lz - 60), Vector3(s * (b + 4.5) + 2.2, .015, -lz - 60), Vector3(s * (b + 4.5) + 2.2, .015, 60), Vector3(s * (b + 4.5) - 2.2, .015, 60), gr, "gravier")
	# tour Eiffel
	var g := Forme.new(); var c := Color(.50, .39, .30); var pr := func(y: float) -> float: return 6.2 * exp(-y * .048) - .12 + (0.0 if y > 20 else pow(1 - y / 20.0, 2) * 3.4)
	var ny := 26
	for q in 4:
		var B := Basis(Vector3.UP, q * PI / 2)
		for k in ny:
			var y0 := pow(float(k) / ny, 1.25) * 88; var y1 := pow(float(k + 1) / ny, 1.25) * 88; var w0: float = pr.call(y0); var w1: float = pr.call(y1); var e0 := minf(w0, 2.5 * w0 / 9.5 + .3); var e1 := minf(w1, 2.5 * w1 / 9.5 + .3); var r := .20 if y0 < 40 else .11
			var P := func(u: float, w: float, y: float) -> Vector3: return B * Vector3(u, y, w)
			for s: float in [-1.0, 1.0]:
				g.baton(P.call(s * w0, w0, y0), P.call(s * w1, w1, y1), r, c, "uni", 4)
				if y0 < 34:
					g.baton(P.call(s * (w0 - 2 * e0), w0, y0), P.call(s * (w1 - 2 * e1), w1, y1), r, c, "uni", 4); g.baton(P.call(s * w0, w0, y0), P.call(s * (w1 - 2 * e1), w1, y1), r * .5, c, "uni", 3); g.baton(P.call(s * (w0 - 2 * e0), w0, y0), P.call(s * w1, w1, y1), r * .5, c, "uni", 3); g.baton(P.call(s * (w1 - 2 * e1), w1, y1), P.call(s * w1, w1, y1), r * .5, c, "uni", 3)
			if y0 >= 30: g.baton(P.call(-w0, w0, y0), P.call(w1, w1, y1), r * .6, c, "uni", 3); g.baton(P.call(w0, w0, y0), P.call(-w1, w1, y1), r * .6, c, "uni", 3); g.baton(P.call(-w1, w1, y1), P.call(w1, w1, y1), r * .6, c, "uni", 3)
		for k in 12: # arche
			var a0 := PI * k / 12; var a1 := PI * (k + 1) / 12; g.baton(B * Vector3(cos(a0) * 5.4, 2.5 + sin(a0) * 6.4, pr.call(4.0 + sin(a0) * 5)), B * Vector3(cos(a1) * 5.4, 2.5 + sin(a1) * 6.4, pr.call(4.0 + sin(a1) * 5)), .22, c.lightened(.1), "uni", 4)
	for q: Array in [[14.0, 1.1], [30.0, .9], [82.0, .8]]: var w: float = pr.call(q[0]) + .7; g.boite(Vector3(0, q[0], 0), Vector3(w * 2, q[1], w * 2), c.darkened(.1)); g.boite(Vector3(0, q[0] + q[1] * .8, 0), Vector3(w * 2 - .6, .5, w * 2 - .6), c.lightened(.12))
	g.cyl(Vector3(0, 86, 0), 1.0, .5, 5, c); g.cyl(Vector3(0, 93, 0), .16, .04, 10, c)
	var te := g.noeud(false); te.position = Vector3(0, 0, -lz); te.scale = Vector3.ONE * (1.0 if couloir == 0 else 1.6); add_child(te)
	var tr: Array[Transform3D] = []
	for k in 22:
		for s: float in [-1.0, 1.0]:
			var z := zb + 14 - k * 6.5
			if couloir > 0 and k > 3 and absf(b + 9) < 11 - z * .05:
				continue
			tr.append(Transform3D(Basis(Vector3.UP, k * 1.3).scaled(Vector3.ONE * (1 + .1 * (k % 3))), Vector3(s * (b + 9), 0, z)))
	multi(m_arbre(Color(.42, .58, .25), 6, 2), tr)
	for s: float in [-1.0, 1.0]:
		for k in 8: immeuble(Vector3(s * (b + 34), 0, zb + 20 - k * 21), -s * PI / 2, 20, 4 + k % 2)
		for k in 4:
			if couloir == 0 or k < 2:
				reverbere(Vector3(s * (b + 2.1), 0, zb + 2 - k * 7))
				banc(Vector3(s * (b + 6.2), 0, zb - 1.5 - k * 7), -s * PI / 2)
	for k in 4: immeuble(Vector3(-33 + k * 22, 0, zb + 42), PI, 21, 4)
	semer(m_buisson(Color(.30, .48, .22), Color(.93, .35, .35)), 14, 6, 26, .7, 1, 1.5)
	# kiosque
	f.pousse(Forme.pl(Vector3(-b - 5, 0, zb + 5), 2.4)); var v := Color(.10, .28, .20); f.tour([Vector2(1.2, 0), Vector2(1.2, 2.2), Vector2(1.6, 2.35), Vector2(1.6, 2.5), Vector2(.5, 3.1), Vector2(.35, 3.4), Vector2(0, 3.8)], Vector3.ZERO, v, "laque", 6); f.boite(Vector3(0, 1.4, 1.06), Vector3(1.0, 1.0, .06), Color(.95, .9, .75)); 
	for k in 6: f.boite(Vector3(-.33 + (k % 3) * .33, 1.62 - (k / 3) * .45, 1.1), Vector3(.26, .38, .02), [Color(.9, .3, .2), Color(.2, .4, .7), Color(.95, .8, .2), Color(1, 1, 1), Color(.3, .6, .4), Color(.7, .3, .6)][k])
	f.retire()
func _bretagne() -> void:
	var b := _bord(0, 0).x; var zf := zone.position.y; var zb := zone.end.y; var q := maxf(b + 7, 9.0) if couloir == 0 else 26.0
	eau(Vector3(-q - 200, .06, -100), 400, 900, Color(.10, .32, .38)); f.boite(Vector3(-q, .1, -80), Vector3(1.2, .4, 320), Color(.60, .58, .56), "pierre")
	for k in 9: f.tour([Vector2(.16, 0), Vector2(.14, .4), Vector2(.22, .5), Vector2(.18, .62), Vector2(0, .66)], Vector3(-q, .3, zb + 4 - k * 5), Color(.16, .17, .18), "fonte", 12)
	var cs := [Color(.16, .36, .58), Color(.80, .24, .18), Color(.95, .80, .25), Color(.20, .50, .40), Color(.94, .94, .92)]
	for k in 6: bateau(Vector3(-q - 4 - (k % 3) * 4.6, .05, zb + 1 - k * 6.5), .3 * (k % 3 - 1) + PI * (k % 2), cs[k % 5], k % 3 == 1)
	for k in 5: maison(Vector3(b + 13 if couloir == 0 else 36.0, 0, zb + 5 - k * 11.5), -PI / 2, 10, 7, 5.3 if k % 2 else 3.4, Color(.72, .70, .67) if k % 3 else Color(.95, .94, .90), Color(.26, .29, .34), "pierre" if k % 3 else "crepi", false, cs[k % 4])
	maison(Vector3(-3, 0, zb + 15), PI, 11, 7, 5.4, Color(.95, .94, .9), Color(.26, .29, .34), "crepi", false, Color(.16, .36, .58))
	# phare
	var P := Vector3(-q - 34, -1, minf(zf - 40, -52)); var g := Forme.new()
	g.sphere(Vector3(0, -1, 0), 9, Color(.45, .43, .40), "pierre", 14, Vector3(1.3, .5, 1), Basis.IDENTITY, .14, 2)
	for k in 6: g.cyl(Vector3(0, 4.5 + k * 3.4, 0), 2.7 - k * .22, 2.7 - (k + 1) * .22, 3.4, Color(.86, .20, .16) if k % 2 else Color(.97, .96, .93), "crepi", Basis.IDENTITY, 18, false)
	g.cyl(Vector3(0, 23.4, 0), 2.1, 2.1, .3, Color(.2, .2, .22), "fonte", Basis.IDENTITY, 18); g.cyl(Vector3(0, 24.6, 0), 1.1, 1.1, 2.2, Color(1, .95, .7), "lum", Basis.IDENTITY, 12); g.cyl(Vector3(0, 26.4, 0), 1.5, .1, 1.5, Color(.8, .2, .16), "laque", Basis.IDENTITY, 12); g.anneau(Vector3(0, 24.4, 0), 2.0, .05, Color(.2, .2, .22), "fonte")
	var n := g.noeud(false); n.position = P; add_child(n); relief(Color(.42, .52, .46), 18, 330, 4.1, 0, 60, .5)
	for k in 5: f.pousse(Forme.pl(Vector3(b + 2.6 + (k % 2) * .7, 0, zb + .5 - k * 1.1), k)); f.bloc(Vector3(0, .2, 0), Vector3(.7, .4, .5), Color(.62, .50, .36), "bois"); f.retire()
	f.anneau(Vector3(b + 3, .12, zf + 1), .32, .07, Color(.86, .74, .5), "tissu"); f.anneau(Vector3(b + 3, .25, zf + 1), .29, .07, Color(.86, .74, .5), "tissu")
	for k in 4: _mouette(k)
func _mouette(k: int) -> void:
	var g := Forme.new(); var bl := Color(.97, .97, .97); g.sphere(Vector3.ZERO, .1, bl, "mat", 8, Vector3(1, 1, 2.6)); g.cyl(Vector3(0, .02, -.3), .025, .005, .1, Color(.95, .7, .2), "mat", Forme.rot(-PI / 2), 5); var n := Node3D.new(); n.add_child(g.noeud(false)); var ai: Array[MeshInstance3D] = []
	for s: float in [-1.0, 1.0]: var h := Forme.new(); h.quad(Vector3(0, .03, -.1), Vector3(s * .55, .05, -.03), Vector3(s * .5, .05, .1), Vector3(0, .03, .12), Color(.75, .78, .82), "toile"); h.tri(Vector3(s * .5, .05, -.04), Vector3(s * .85, .02, .14), Vector3(s * .48, .05, .1), Color(.2, .2, .22), "toile"); var a := h.noeud(false); n.add_child(a); ai.append(a)
	add_child(n); var r := 12.0 + k * 5; var y := 8.0 + k * 1.7; var v := .22 + k * .03
	anim.append(func(tt: float, _d: float) -> void:
		var a := tt * v + k * 2; n.position = Vector3(cos(a) * r, y + sin(tt * .5 + k), sin(a) * r - 6); n.rotation.y = -a - PI if v > 0 else 0.0; var w := sin(tt * 6 + k) * .35 * clampf(sin(tt * .4 + k) + .5, 0, 1); ai[0].rotation.z = -w; ai[1].rotation.z = w)
func _montagne() -> void:
	var b := _bord(0, 0).x; var zf := zone.position.y; var zb := zone.end.y
	semer(m_sapin(Color(.18, .36, .26), true, 6), 24, 11, 30, .7, 1.3, 3.5); semer(m_sapin(Color(.18, .36, .26), true, 8), 120, 34, 110, .8, 1.6, 6); semer(m_rocher(Color(.55, .57, .62), 2), 10, 9, 30, .5, 1.4, 2)
	relief(Color(.40, .47, .60), 150, 350, .7, 1, 64); relief(Color(.62, .70, .82), 62, 260, 3.3, 1, 50)
	for k in 4:
		var p := [Vector3(b + 14, 0, zb - 2), Vector3(-b - 15, 0, zb + 3), Vector3(b + 19, 0, zf - 6), Vector3(3, 0, zb + 17)][k] as Vector3
		if pris(p.x, p.z, 4):
			continue
		maison(p, [-1.3, 1.2, -.9, PI][k], 8, 7, 4.6, Color(.55, .36, .22), Color(.95, .97, 1), "bois", true, Color(.70, .20, .16))
	# bonhomme de neige, skis, télésiège
	f.pousse(Forme.pl(Vector3(b + 2.4, 0, zf + 3), -1.0)); var bl := Color(.97, .98, 1); f.sphere(Vector3(0, .42, 0), .45, bl, "neige", 16); f.sphere(Vector3(0, 1.02, 0), .32, bl, "neige", 16); f.sphere(Vector3(0, 1.48, 0), .23, bl, "neige", 16); f.cyl(Vector3(0, 1.48, .3), .035, .005, .26, Color(.95, .5, .15), "mat", Forme.rot(PI / 2), 8)
	for s: float in [-.08, .08]: f.sphere(Vector3(s, 1.55, .2), .025, Color(.1, .1, .1), "mat", 6)
	for k in 3: f.sphere(Vector3(0, .9 + k * .12, .32 - k * .01), .025, Color(.1, .1, .1), "mat", 6)
	f.cyl(Vector3(0, 1.68, 0), .26, .26, .03, Color(.15, .15, .17), "tissu"); f.cyl(Vector3(0, 1.84, 0), .16, .17, .3, Color(.15, .15, .17), "tissu"); f.anneau(Vector3(0, 1.28, 0), .2, .05, Color(.85, .2, .16), "tissu"); f.baton(Vector3(.3, 1.05, 0), Vector3(.8, 1.4, .1), .018, Color(.35, .25, .18), "ecorce", 5); f.baton(Vector3(-.3, 1.05, 0), Vector3(-.8, 1.3, .1), .018, Color(.35, .25, .18), "ecorce", 5); f.retire()
	for k in 5: f.bloc(Vector3(-b - 3 - k * .28, .85, zb + .2), Vector3(.1, 1.8, .03), [Color(.9, .3, .2), Color(.2, .5, .7), Color(.95, .8, .2)][k % 3], "laque", .01, Forme.rot(-.15))
	f.bloc(Vector3(-b - 3.6, .9, zb), Vector3(2, .08, .08), Color(.5, .35, .22), "bois")
	if couloir == 0:
		for k in 4: var p := Vector3(-b - 24, 0, 20 - k * 26); f.cyl(p + Vector3(0, 4.5, 0), .22, .16, 9, Color(.45, .50, .55), "acier", Basis.IDENTITY, 10); f.boite(p + Vector3(0, 9, 0), Vector3(3.4, .2, .3), Color(.45, .5, .55), "acier")
		for s: float in [-1.6, 1.6]: f.baton(Vector3(-b - 24 + s, 9.1, 40), Vector3(-b - 24 + s, 9.1, -90), .03, Color(.15, .15, .15), "mat", 4)
		var g := Forme.new(); g.baton(Vector3(0, 0, 0), Vector3(0, -2, 0), .03, Color(.3, .3, .3), "acier"); g.bloc(Vector3(0, -2.1, 0), Vector3(1.5, .08, .5), Color(.85, .25, .18), "plastique"); g.bloc(Vector3(0, -1.8, -.25), Vector3(1.5, .6, .06), Color(.85, .25, .18), "plastique"); var m := g.maillage()
		for k in 10:
			var n := MeshInstance3D.new(); n.mesh = m; add_child(n); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; anim.append(func(tt: float, _d: float) -> void: var u := fposmod(tt * 1.6 + k * 26, 260); n.position = Vector3(-b - 24 + (1.6 if u < 130 else -1.6), 9.1, 40 - u if u < 130 else -90 + u - 130))
	particules(260, Color(1, 1, 1), .8, Vector3(12, .5, 12), .035, .35, 7)
func _egypte() -> void:
	var b := _bord(0, 0).x; var zf := zone.position.y; var zb := zone.end.y; var c := Color(.88, .70, .46); var g := Forme.new()
	for q: Array in [[-70, -170, 62], [45, -210, 84], [150, -150, 48], [-160, 60, 40]]:
		var e: float = q[2]; var n := 26; g.pousse(Forme.pl(Vector3(q[0], 0, q[1]), .3))
		for k in n: var w := e * (1 - float(k) / n); var h := e * .64 / n; g.boite(Vector3(0, (k + .5) * h, 0), Vector3(w * 2 * .5 + 1, h, w + 1), c.darkened(.03 * (k % 3)), "pierre", Basis.IDENTITY, .35, 31)
		g.retire()
	add_child(g.noeud(false)); g = Forme.new() # sphinx
	var s := c.darkened(.08); g.bloc(Vector3(0, 1.6, -3), Vector3(3.6, 3.2, 9), s, "pierre", .5); 
	for x: float in [-1.5, 1.5]: g.bloc(Vector3(x, .6, 3.6), Vector3(1, 1.2, 5.4), s, "pierre", .25)
	g.bloc(Vector3(0, 3.0, 1.0), Vector3(2.8, 3.2, 1.6), s, "pierre", .4); g.sphere(Vector3(0, 5.4, 1.2), 1.15, s, "pierre", 16, Vector3(.9, 1.15, .95)); g.plaque(PackedVector2Array([Vector2(-1.1, 6.4), Vector2(1.1, 6.4), Vector2(1.7, 5), Vector2(1.9, 3.5), Vector2(-1.9, 3.5), Vector2(-1.7, 5)]), 1.1, Vector3(0, 0, .6), s.lightened(.05), "pierre", Basis.IDENTITY, Color(.35, .45, .55))
	g.bloc(Vector3(0, 5.3, 2.3), Vector3(.26, .5, .25), s, "pierre", .08)
	for x: float in [-.42, .42]:
		g.sphere(Vector3(x, 5.65, 2.16), .14, s.darkened(.45), "pierre", 8, Vector3(1.4, .7, .5))
	g.bloc(Vector3(0, 4.86, 2.16), Vector3(.6, .1, .15), s.darkened(.35), "pierre", .03)
	var n := g.noeud(false); n.position = _bord(-2.2, 24) if couloir == 0 else Vector3(-34, 0, -60); n.rotation.y = .7; n.scale = Vector3.ONE * 1.5; add_child(n)
	semer(m_palmier(6), 11, 9, 28, .8, 1.2, 3); semer(m_rocher(Color(.80, .62, .42), 5), 18, 7, 40, .4, 1.6, 1.5); semer(m_touffe(Color(.70, .62, .34), 10, .45), 60, 6, 30, .7, 1.4, 1, Callable(), false)
	for k in 4: # colonnes
		var p := Vector3((b + 4) * (1 if k % 2 else -1), 0, zb - 1 - (k / 2) * (zone.size.y - 2)); var h := 4.2 if k != 2 else 2.1; f.bloc(p + Vector3(0, .25, 0), Vector3(1.6, .5, 1.6), c, "pierre", .06); f.tour([Vector2(.55, .5), Vector2(.5, .8), Vector2(.46, h)], p, c, "pierre", 14); f.boite(p + Vector3(0, h * .55, 0), Vector3(.001, .001, .001), c)
		for y: float in [1.4, 1.75]: f.cyl(p + Vector3(0, y, 0), .52, .52, .12, [Color(.2, .45, .55), Color(.80, .30, .18)][int(y > 1.5)], "crepi", Basis.IDENTITY, 14)
		if k != 2: f.tour([Vector2(.46, h), Vector2(.8, h + .7), Vector2(.8, h + .8), Vector2(0, h + .8)], p, c.lightened(.05), "pierre", 14); f.bloc(p + Vector3(0, h + 1, 0), Vector3(1.3, .4, 1.3), c, "pierre", .05)
	relief(Color(.86, .68, .45), 26, 340, 1.9, 0, 50, .3)
func _japon() -> void:
	var b := _bord(0, 0).x; var zf := zone.position.y; var zb := zone.end.y; var g := Forme.new(); var pf := []
	for k in 13: var u := k / 12.0; pf.append(Vector2(190 * pow(1 - u, 1.75) + 14, u * 120))
	var cs := []
	for k in 13:
		cs.append(Color(.66, .58, .70) if k < 8 else Color(.98, .92, .95))
	g.tour(pf, Vector3(-70, -4, -330), cs, "lum", 30); add_child(g.noeud(false)); relief(Color(.55, .52, .62), 26, 250, 2.7, 0, 44)
	var rose := Color(1, .74, .82); semer(m_arbre(rose, 5, 3), 12, 8, 24, .8, 1.15, 2.8); semer(m_arbre(rose.lightened(.1), 6, 6), 40, 28, 80, .9, 1.4, 5); semer(m_arbre(Color(.36, .52, .28), 6, 8), 60, 34, 95, .9, 1.5, 5); semer(m_buisson(Color(.34, .50, .26)), 16, 5, 22, .7, 1.3, 1.2); semer(m_rocher(Color(.55, .55, .56), 4), 14, 5, 20, .4, 1.1, 1)
	var r := Color(.82, .20, .13) # torii
	f.pousse(Forme.pl(Vector3(0, 0, zf - 7) if couloir == 0 else Vector3(0, 0, -couloir - 4), 0, 1.5 if couloir == 0 else 4.0))
	for s: float in [-1.0, 1.0]: f.cyl(Vector3(s * 1.7, 2, 0), .19, .16, 4, r, "laque", Forme.rot(0, 0, s * .03), 16); f.cyl(Vector3(s * 1.74, .2, 0), .24, .24, .4, Color(.12, .12, .13), "laque", Basis.IDENTITY, 16)
	f.bloc(Vector3(0, 3.2, 0), Vector3(4.2, .26, .2), r, "laque"); f.bloc(Vector3(0, 3.62, 0), Vector3(.4, .55, .12), Color(.15, .13, .12), "laque")
	for k in 8: var x := -2.5 + k * .625 + .3125; var y := 4.1 + pow(absf(x) / 2.5, 2.4) * .3; f.bloc(Vector3(x, y, 0), Vector3(.66, .24, .32), r, "laque", .01, Forme.rot(0, 0, signf(x) * .2 * pow(absf(x) / 2.5, 1.4))); f.bloc(Vector3(x, y + .18, 0), Vector3(.68, .14, .44), Color(.13, .12, .13), "laque", .01, Forme.rot(0, 0, signf(x) * .2 * pow(absf(x) / 2.5, 1.4)))
	f.retire()
	f.pousse(Forme.pl(Vector3(b + 20, 0, zf - 12), .4)) # pagode
	for k in 5:
		var w := 6.4 - k * .85
		var y := k * 3.0
		f.boite(Vector3(0, y + 1.2, 0), Vector3(w * .62, 2.4, w * .62), Color(.70, .64, .57), "crepi")
		f.pousse(Transform3D(Forme.rot(0, PI / 4), Vector3(0, y, 0)))
		f.tour([Vector2(w * .74, 2.55), Vector2(w * .70, 2.42), Vector2(w * .52, 2.75), Vector2(w * .3, 3.35)], Vector3.ZERO, Color(.25, .29, .32), "brique", 4, Basis.IDENTITY, 1, true)
		f.retire()
		for s: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
			f.boite(Vector3(s.x * w * .31, y + 1.2, s.y * w * .31), Vector3(.25, 2.4, .25), r, "laque")
	f.cyl(Vector3(0, 17, 0), .12, .03, 3.5, Color(.8, .65, .3), "or"); f.retire()
	for k in 6: # lanternes de pierre
		var p := Vector3((b + 1.9) * (1 if k % 2 else -1), 0, zb - .8 - (k / 2) * zone.size.y * .42); var c := Color(.62, .62, .60); f.pousse(Forme.pl(p, .2)); f.cyl(Vector3(0, .08, 0), .3, .26, .16, c, "pierre", Basis.IDENTITY, 6); f.cyl(Vector3(0, .5, 0), .1, .09, .7, c, "pierre", Basis.IDENTITY, 8); f.cyl(Vector3(0, .9, 0), .14, .24, .12, c, "pierre", Basis.IDENTITY, 6); f.bloc(Vector3(0, 1.08, 0), Vector3(.2, .24, .2), Color(1, .86, .55), "lum"); f.cyl(Vector3(0, 1.28, 0), .36, .07, .2, c, "pierre", Basis.IDENTITY, 6); f.sphere(Vector3(0, 1.43, 0), .07, c, "pierre", 8); f.retire()
	eau(Vector3(-b - 16, .03, _c().y), 14, 24, Color(.24, .40, .42)); particules(110, Color(1, .78, .86), .35, Vector3(11, 1, 11), .045, .7, 5)
func _foire() -> void:
	var b := _bord(0, 0).x; var zf := zone.position.y; var zb := zone.end.y; var cols := [Color(1, .35, .3), Color(1, .85, .35), Color(.35, .85, 1), Color(.55, 1, .5), Color(1, .5, .9)]
	# grande roue
	var g := Forme.new(); var RR := 15.0
	for s: float in [-1.0, 1.0]:
		g.anneau(Vector3(0, 0, s), RR, .12, Color(.85, .85, .9), "acier", Forme.rot(PI / 2), 40, 5); g.anneau(Vector3(0, 0, s), RR * .62, .08, Color(.85, .85, .9), "acier", Forme.rot(PI / 2), 30, 5)
		for k in 16:
			var a := TAU * k / 16
			g.baton(Vector3(0, 0, s), Vector3(cos(a) * RR, sin(a) * RR, s), .06, Color(.75, .75, .85), "acier", 4)
			for q in 7:
				g.sphere(Vector3(cos(a) * RR * (q + 1) / 7, sin(a) * RR * (q + 1) / 7, s * 1.12), .15, cols[(k + q) % 5], "lum", 6)
		for k in 48: var a := TAU * k / 48; g.sphere(Vector3(cos(a) * RR, sin(a) * RR, s * 1.15), .17, cols[k % 5], "lum", 6)
	var roue := Node3D.new(); roue.add_child(g.noeud(false)); roue.position = Vector3(-18, 17.5, zf - 30) if couloir == 0 else Vector3(-46, 17.5, -40); add_child(roue); var na: Array[Node3D] = []
	for k in 16: g = Forme.new(); g.tour([Vector2(.2, -1.9), Vector2(.8, -1.6), Vector2(.85, -.9)], Vector3.ZERO, cols[k % 5], "laque", 10); g.tour([Vector2(.95, -.1), Vector2(.05, .3)], Vector3.ZERO, cols[(k + 1) % 5], "laque", 10); g.cyl(Vector3(0, -.5, 0), .04, .04, 1, Color(.8, .8, .8), "acier"); var n := g.noeud(false); add_child(n); na.append(n)
	anim.append(func(tt: float, _d: float) -> void:
		roue.rotation.z = tt * .12
		for k in 16: var a := tt * .12 + TAU * k / 16; na[k].position = roue.position + Vector3(cos(a) * RR, sin(a) * RR, 0))
	for s: float in [-1.0, 1.0]:
		for q: float in [-1.0, 1.0]:
			f.baton(roue.position + Vector3(0, 0, s * 1.6), Vector3(roue.position.x + q * 7, 0, roue.position.z + s * 3), .22, Color(.80, .25, .22), "laque", 8)
	# manège
	g = Forme.new(); g.cyl(Vector3(0, .3, 0), 4.2, 4.2, .3, Color(.75, .55, .35), "bois", Basis.IDENTITY, 24); g.cyl(Vector3(0, 2.2, 0), .8, .8, 3.8, Color(.95, .85, .65), "or", Basis.IDENTITY, 12)
	for k in 24:
		var a := TAU * k / 24
		var e := TAU * (k + 1) / 24
		var P := func(r: float, y: float, z: float) -> Vector3: return Vector3(cos(z) * r, y, sin(z) * r)
		g.tri(Vector3(0, 6, 0), P.call(4.6, 4.2, a), P.call(4.6, 4.2, e), Color(.88, .22, .2) if k % 2 else Color(1, .95, .85), "toile")
		g.quad(P.call(4.6, 4.2, e), P.call(4.6, 4.2, a), P.call(4.6, 3.6, a), P.call(4.6, 3.6, e), Color(1, .85, .4) if k % 2 else Color(.15, .45, .45), "toile")
		g.sphere(P.call(4.65, 3.6, a), .08, cols[k % 5], "lum", 6)
	for k in 8:
		var a := TAU * k / 8; g.pousse(Transform3D(Forme.rot(0, -a), Vector3(cos(a) * 3.2, 1.35 + .25 * sin(k * 2.0), sin(a) * 3.2))); var ch := [Color(.97, .95, .9), Color(.45, .3, .2), Color(.25, .25, .28)][k % 3] as Color
		g.sphere(Vector3.ZERO, .28, ch, "laque", 10, Vector3(.8, .9, 1.7))
		g.baton(Vector3(0, .1, .35), Vector3(0, .6, .62), .13, ch, "laque", 8, .1)
		g.sphere(Vector3(0, .65, .75), .13, ch, "laque", 8, Vector3(.8, .8, 1.6))
		for s: Vector2 in [Vector2(-.13, .35), Vector2(.13, .35), Vector2(-.13, -.35), Vector2(.13, -.35)]:
			g.baton(Vector3(s.x, -.15, s.y), Vector3(s.x, -.7, s.y * 1.4), .05, ch, "laque", 6)
		g.bloc(Vector3(0, .24, 0), Vector3(.35, .08, .4), Color(.85, .2, .2), "laque"); g.retire(); g.cyl(Vector3(cos(a) * 3.2, 2.2, sin(a) * 3.2), .035, .035, 3.8, Color(.95, .8, .4), "or", Basis.IDENTITY, 6)
	var ma := g.noeud(false); ma.position = Vector3(b + 11, 0, zf + 1) if couloir == 0 else Vector3(17, 0, 5); add_child(ma); anim.append(func(tt: float, _d: float) -> void: ma.rotation.y = -tt * .35)
	for k in 7: # stands
		var a: float = [2.7, 3.35, 2.1, 1.1, 1.65, 3.9, -.9][k]
		var p := _bord(a, 6.5)
		if pris(p.x, p.z, 2.2) or p.distance_to(ma.position) < 7:
			continue
		f.pousse(Forme.pl(p, atan2(_c().x - p.x, _c().y - p.z))); var c1 := [Color(.88, .24, .2), Color(.12, .45, .45), Color(.93, .66, .15)][k % 3] as Color; f.bloc(Vector3(0, .5, 1.1), Vector3(3.6, 1, .5), Color(.95, .88, .75), "bois"); f.boite(Vector3(0, 1.4, -1.2), Vector3(3.6, 2.8, .1), c1.darkened(.5), "bois")
		for s: float in [-1.75, 1.75]: f.boite(Vector3(s, 1.35, 1.2), Vector3(.1, 2.7, .1), Color(1, .95, .85), "bois"); f.boite(Vector3(s, 1.35, 0), Vector3(.06, 2.7, 2.4), c1.darkened(.35), "bois")
		for q in 8: var x := -2 + q * .5; f.quad(Vector3(x, 3.3, -1.3), Vector3(x + .5, 3.3, -1.3), Vector3(x + .5, 2.7, 1.7), Vector3(x, 2.7, 1.7), c1 if q % 2 else Color(1, .95, .85), "toile"); f.quad(Vector3(x, 2.7, 1.7), Vector3(x + .5, 2.7, 1.7), Vector3(x + .5, 2.35, 1.72), Vector3(x, 2.35, 1.72), c1 if q % 2 else Color(1, .95, .85), "toile"); f.sphere(Vector3(x + .25, 2.32, 1.74), .055, cols[q % 5], "lum", 6)
		for q in 5: f.sphere(Vector3(-1.3 + q * .65, 1.75, -.9), .22, cols[(q + k) % 5].darkened(.2), "tissu", 9); f.sphere(Vector3(-1.3 + q * .65, 2.05, -.88), .14, cols[(q + k) % 5].darkened(.2), "tissu", 8)
		f.retire()
	for s: float in [-1.0, 1.0]:
		for z: float in [zf - 1.5, zb + 1]:
			f.cyl(Vector3(s * (b + 1.8), 2, z), .06, .05, 4, Color(.85, .22, .2), "laque")
	for s: float in [-1.0, 1.0]: guirlande(Vector3(s * (b + 1.8), 3.95, zf - 1.5), Vector3(s * (b + 1.8), 3.95, zb + 1), 22, cols)
	guirlande(Vector3(-b - 1.8, 3.95, zf - 1.5), Vector3(b + 1.8, 3.95, zf - 1.5), 18, cols); guirlande(Vector3(-b - 1.8, 3.95, zb + 1), Vector3(b + 1.8, 3.95, zb + 1), 18, cols)
	lueur(Vector3(_c().x, 4.2, zb - 1.5), Color(1, .82, .6), 1.6, 13); lueur(Vector3(_c().x, 4.2, maxf(zf + 2, zb - 12)), Color(1, .75, .65), 1.6, 13)
	semer(m_arbre(Color(.14, .20, .14), 6, 1), 40, 45, 90, 1, 1.6, 8, Callable(), false)
func _lune() -> void:
	var b := _bord(0, 0).x; var zf := zone.position.y; var zb := zone.end.y; var gr := Color(.66, .66, .68)
	semer(m_rocher(gr, 2, "lune"), 40, 5, 40, .2, 1.4, .8); semer(m_rocher(gr, 5, "lune"), 40, 40, 120, 1, 4, 5); relief(Color(.42, .42, .44), 46, 260, 1.4, 0, 60, 1.4)
	for k in 9:
		var p := _bord(k * .75 + .3, 9 + (k % 3) * 6)
		if pris(p.x, p.z, 4):
			continue
		var r := 1.6 + (k % 3)
		f.tour([Vector2(r * 1.7, 0), Vector2(r * 1.2, .32), Vector2(r, .36), Vector2(r * .75, .1), Vector2(0, .04)], p, gr, "lune", 20)
	# module
	f.pousse(Forme.pl(Vector3(b + 9, 0, zf + 1), -.5)); f.tour([Vector2(1.9, 1.2), Vector2(1.9, 2.5)], Vector3.ZERO, Color(.92, .72, .28), "or", 8, Basis.IDENTITY, 1, true); f.disque(Vector3(0, 2.5, 0), 1.9, Color(.9, .7, .28), "or", Basis.IDENTITY, 8); f.tour([Vector2(1.2, 2.5), Vector2(1.45, 3.2), Vector2(1.3, 4.1), Vector2(.6, 4.5), Vector2(0, 4.5)], Vector3.ZERO, Color(.86, .87, .9), "acier", 8, Basis.IDENTITY, 1, true)
	for k in 4: var a := TAU * k / 4 + .39; var d := Vector3(cos(a), 0, sin(a)); f.baton(d * 1.8 + Vector3(0, 1.9, 0), d * 3.2 + Vector3(0, .1, 0), .08, Color(.92, .72, .28), "or"); f.cyl(d * 3.2 + Vector3(0, .06, 0), .4, .4, .08, Color(.92, .72, .28), "or")
	f.cyl(Vector3(0, .95, 0), .75, .35, .6, Color(.2, .2, .22), "fonte"); f.baton(Vector3(0, 4.5, 0), Vector3(.3, 5.5, 0), .02, Color(.9, .9, .9), "acier"); f.disque(Vector3(.3, 5.4, 0), .35, Color(.95, .95, .95), "toile", Forme.rot(.8)); f.retire()
	# dômes de la base et rover
	for k in 3:
		var p := Vector3(-b - 14 - k * 3, 0, zb - k * 10)
		f.sphere(p, 4 - k * .4, Color(.92, .93, .95), "plastique", 22)
		f.anneau(p + Vector3(0, .3, 0), 4 - k * .4, .15, Color(.95, .5, .15), "plastique")
		for q in 4:
			f.sphere(p + Vector3(cos(q * .5 - .7) * (3.6 - k * .4), 1.7, sin(q * .5 - .7) * (3.6 - k * .4)), .32, Color(1, .92, .65), "lum", 10)
	f.pousse(Forme.pl(Vector3(-b - 4, 0, zf + 2), .7))
	f.bloc(Vector3(0, .65, 0), Vector3(1.3, .15, 2.5), Color(.85, .86, .88), "acier")
	for s: float in [-.35, .35]:
		f.bloc(Vector3(s, .95, -.2), Vector3(.5, .08, .5), Color(.25, .25, .28), "tissu")
		f.bloc(Vector3(s, 1.25, -.45), Vector3(.5, .6, .07), Color(.25, .25, .28), "tissu")
	for s: Vector2 in [Vector2(-.8, -.95), Vector2(.8, -.95), Vector2(-.8, .95), Vector2(.8, .95)]: f.anneau(Vector3(s.x, .4, s.y), .3, .11, Color(.55, .55, .58), "acier", Forme.rot(0, 0, PI / 2), 18, 8)
	f.retire()
	f.baton(Vector3(b + 3, 0, zb - 1), Vector3(b + 3, 2.6, zb - 1), .025, Color(.9, .9, .9), "acier")
	for k in 3:
		f.quad(Vector3(b + 3.02 + k * .42, 2.58, zb - 1), Vector3(b + 3.44 + k * .42, 2.58, zb - 1), Vector3(b + 3.44 + k * .42, 1.7, zb - 1), Vector3(b + 3.02 + k * .42, 1.7, zb - 1), [Color(.12, .25, .65), Color(.97, .97, .97), Color(.85, .18, .2)][k], "toile")
func _piece() -> void:
	piece = zone.grow(2.2)
	if piece.size.x < 11:
		piece = piece.grow_individual((11 - piece.size.x) * .5, 0, (11 - piece.size.x) * .5, 0)
	if piece.size.y < 12: piece = piece.grow_individual(0, 0, 0, 12 - piece.size.y)
	var a := piece.position; var e := piece.end; f.quad(Vector3(a.x, 0, a.y), Vector3(e.x, 0, a.y), Vector3(e.x, 0, e.y), Vector3(a.x, 0, e.y), i.csol, i.sol)
	for w: Array in [[Vector3((a.x + e.x) / 2, 3, a.y - .5), Vector3(piece.size.x + 2, 6, 1)], [Vector3((a.x + e.x) / 2, 3, e.y + .5), Vector3(piece.size.x + 2, 6, 1)], [Vector3(a.x - .5, 3, (a.y + e.y) / 2), Vector3(1, 6, piece.size.y + 2)], [Vector3(e.x + .5, 3, (a.y + e.y) / 2), Vector3(1, 6, piece.size.y + 2)]]:
		var c := StaticBody3D.new(); var s := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = w[1]; s.shape = bx; c.position = w[0]; c.add_child(s); add_child(c)
func _murs(h: float, bas: Color, haut: Color, mb: String, mh: String, plafond: Color) -> void:
	var a := piece.position; var e := piece.end; var ch := 1.15; var P := [Vector3(a.x, 0, a.y), Vector3(e.x, 0, a.y), Vector3(e.x, 0, e.y), Vector3(a.x, 0, e.y)]
	for k in 4:
		var p: Vector3 = P[k]; var q: Vector3 = P[(k + 1) % 4]; var u := Vector3.UP; f.quad(p + u * ch, q + u * ch, q, p, bas, mb); f.quad(p + u * h, q + u * h, q + u * ch, p + u * ch, haut, mh)
		var d := (q - p).normalized(); var n := Vector3(-d.z, 0, d.x); var m := (p + q) * .5; var l := p.distance_to(q); var B := Basis(d, u, n); f.bloc(m + u * ch + n * .03, Vector3(l, .09, .07), bas.lightened(.1), "vernis", .015, B); f.bloc(m + u * .08 + n * .02, Vector3(l, .16, .05), bas.darkened(.3), "vernis", .01, B); f.bloc(m + u * (h - .08) + n * .05, Vector3(l, .16, .1), bas.lightened(.1), "vernis", .02, B)
	f.quad(Vector3(a.x, h, e.y), Vector3(e.x, h, e.y), Vector3(e.x, h, a.y), Vector3(a.x, h, a.y), plafond, "crepi")
func _bar() -> void:
	var H := 4.6; var a := piece.position; var e := piece.end; var b := Color(.42, .25, .15); _murs(H, b, Color(.30, .44, .36), "bois", "crepi", Color(.80, .72, .60))
	for k in int(piece.size.y / 2.6): f.bloc(Vector3((a.x + e.x) / 2, H - .12, a.y + 1.3 + k * 2.6), Vector3(piece.size.x, .22, .2), b.darkened(.3), "bois")
	# comptoir côté droit au fond derrière le joueur
	var x := e.x - .55; var z0 := e.y - 5.4; f.bloc(Vector3(x - .8, .55, z0 + 2.5), Vector3(.5, 1.1, 4.6), b, "bois"); f.bloc(Vector3(x - .85, 1.13, z0 + 2.5), Vector3(.72, .07, 4.8), Color(.62, .38, .22), "vernis"); f.baton(Vector3(x - 1.13, .25, z0 + .2), Vector3(x - 1.13, .25, z0 + 4.8), .025, Color(.95, .75, .4), "or")
	for k in 4: var p := Vector3(x - 1.65, 0, z0 + .8 + k * 1.15); f.cyl(p + Vector3(0, .76, 0), .2, .2, .08, Color(.70, .18, .14), "laque", Basis.IDENTITY, 14); f.cyl(p + Vector3(0, .36, 0), .03, .03, .72, Color(.9, .9, .9), "chrome"); f.cyl(p + Vector3(0, .02, 0), .2, .18, .04, Color(.9, .9, .9), "chrome")
	for y in 3:
		f.bloc(Vector3(e.x - .16, 1.35 + y * .55, z0 + 2.5), Vector3(.3, .04, 4.4), Color(.55, .34, .2), "vernis")
		for k in 17: var bc := [Color(.12, .35, .16), Color(.55, .28, .08), Color(.85, .75, .4), Color(.45, .08, .1), Color(.8, .88, .9)][(k * 3 + y) % 5] as Color; f.tour([Vector2(.04, 0), Vector2(.042, .2), Vector2(.015, .27), Vector2(.015, .34)], Vector3(e.x - .16, 1.37 + y * .55, z0 + .5 + k * .25), bc, "laque", 8)
	f.quad(Vector3(e.x - .01, 3.0, z0 + .3), Vector3(e.x - .01, 3.0, z0 + 4.7), Vector3(e.x - .01, 1.2, z0 + 4.7), Vector3(e.x - .01, 1.2, z0 + .3), Color(.62, .66, .68), "chrome")
	# juke-box
	f.pousse(Forme.pl(Vector3(a.x + .45, 0, e.y - 2.2), PI / 2)); f.bloc(Vector3(0, .7, 0), Vector3(.9, 1.4, .6), Color(.55, .16, .12), "vernis", .06); f.anneau(Vector3(0, 1.35, .3), .4, .05, Color(1, .7, .2), "lum", Forme.rot(PI / 2), 18, 6, PI + .001); f.anneau(Vector3(0, 1.35, .28), .3, .04, Color(.3, 1, .7), "lum", Forme.rot(PI / 2), 18, 6, PI + .001); f.disque(Vector3(0, 1.35, .3), .27, Color(.95, .85, .6), "uni", Forme.rot(PI / 2)); f.boite(Vector3(0, .95, .31), Vector3(.7, .2, .02), Color(1, .92, .7), "lum")
	for k in 7: f.boite(Vector3(-.3 + k * .1, .45, .31), Vector3(.03, .6, .02), Color(.95, .8, .45), "or")
	f.retire(); var cadres := [Color(.75, .3, .2), Color(.2, .4, .5), Color(.85, .7, .3), Color(.35, .5, .3)]
	for k in 8:
		var s := -1.0 if k % 2 else 1.0
		var z := a.y + 1.6 + (k / 2) * minf(3.1, piece.size.y / 5)
		if s > 0 and z > z0 - .6:
			continue
		var p := Vector3((a.x + .04) if s < 0 else (e.x - .04), 2.4, z)
		f.bloc(p, Vector3(.06, .85, 1.15), Color(.22, .14, .1), "vernis")
		f.boite(p - Vector3(-.03 * -s, 0, 0) * -1, Vector3(.04, .7, 1.0), Color(.93, .88, .76))
		f.boite(p + Vector3(-s * .03, 0, 0), Vector3(.04, .42, .7), cadres[k % 4])
	for k in maxi(2, int(piece.size.y / 6)): # suspensions
		var p := Vector3((a.x + e.x) / 2, H - 1.3, a.y + (k + .5) * piece.size.y / maxi(2, int(piece.size.y / 6)))
		f.baton(p, p + Vector3(0, 1.3, 0), .01, Color(.1, .1, .1), "mat", 4)
		f.tour([Vector2(.34, 0), Vector2(.26, .14), Vector2(.08, .24), Vector2(.03, .3)], p, Color(.10, .32, .26), "laque", 18)
		f.sphere(p + Vector3(0, .05, 0), .1, Color(1, .92, .72), "lum", 10)
		f.disque(p + Vector3(0, .01, 0), .33, Color(1, .9, .7), "lum", Forme.rot(PI), 18)
		if k < 4:
			lueur(p - Vector3(0, .1, 0), Color(1, .80, .55), 1.5, 9)
	fanions(Vector3(a.x + .1, H - .5, a.y + .2), Vector3(e.x - .1, H - .5, a.y + .2), 18)
func _neon() -> void:
	var a := piece.position; var e := piece.end; var H := 5.0; var rose := Color(1, .22, .62); var cy := Color(.15, .92, 1); var ja := Color(1, .85, .2); var gr := piece.size.x > 24
	_murs(H, Color(.16, .10, .26), Color(.20, .14, .36), "plastique", "crepi", Color(.10, .07, .18))
	for k in 4:
		var p := [Vector3(a.x, 0, a.y), Vector3(e.x, 0, a.y), Vector3(e.x, 0, e.y), Vector3(a.x, 0, e.y)]; var A: Vector3 = p[k]; var B: Vector3 = p[(k + 1) % 4]; var d := (B - A).normalized(); var n := Vector3(-d.z, 0, d.x) * .07
		f.baton(A + n + Vector3(0, H - .35, 0), B + n + Vector3(0, H - .35, 0), .03, [rose, cy][k % 2], "lum", 6); f.baton(A + n + Vector3(0, 1.28, 0), B + n + Vector3(0, 1.28, 0), .02, [cy, rose][k % 2], "lum", 6)
	var dz := func(q: Array, c: Color, w: Vector3) -> void:
		for k in q.size() - 1: f.baton(w + Vector3(0, q[k].y, q[k].x), w + Vector3(0, q[k + 1].y, q[k + 1].x), .025, c, "lum", 6)
	var et := []
	for k in 11:
		var r := .62 if k % 2 == 0 else .27
		et.append(Vector2(sin(PI * k / 5) * r, cos(PI * k / 5) * r))
	var ec := [Vector2(0, .6), Vector2(-.3, 0), Vector2(.02, .02), Vector2(-.12, -.6), Vector2(.32, .12), Vector2(.03, .1), Vector2(.25, .6), Vector2(0, .6)]
	for k in 6: var z := a.y + 2 + k * (piece.size.y - 4) / 5; dz.call(et if k % 2 else ec, [rose, ja, cy][k % 3], Vector3(a.x + .08, 2.9, z)); dz.call(ec if k % 2 else et, [cy, rose, ja][k % 3], Vector3(e.x - .08, 2.9, z))
	var nb := int((piece.size.y - 2) / 1.5) # bornes d'arcade le long du mur gauche et du mur droit
	for k in mini(nb, 12):
		for s: float in [-1.0, 1.0]:
			if zone.size.x > piece.size.x - 4 and k < nb - 3: continue
			var c := [Color(.85, .2, .3), Color(.15, .5, .75), Color(.95, .7, .15), Color(.4, .25, .75)][(k + int(s > 0)) % 4] as Color; f.pousse(Forme.pl(Vector3(a.x + .5 if s < 0 else e.x - .5, 0, e.y - 1.2 - k * 1.5), PI / 2 * -s)); var pts := PackedVector2Array([Vector2(-.42, 0), Vector2(.36, 0), Vector2(.36, .85), Vector2(.5, .95), Vector2(.24, 1.05), Vector2(.12, 1.55), Vector2(.36, 1.62), Vector2(.36, 1.88), Vector2(-.42, 1.88)])
			for x: float in [-.37, .37]: f.plaque(pts, .04, Vector3(x, 0, 0), c, "laque", Forme.rot(0, -PI / 2))
			f.boite(Vector3(0, .94, -.03), Vector3(.72, 1.86, .7), Color(.1, .08, .14), "plastique"); f.quad(Vector3(-.33, 1.55, .325), Vector3(.33, 1.55, .325), Vector3(.33, 1.08, .325), Vector3(-.33, 1.08, .325), [cy, ja, rose, Color(.4, 1, .5)][k % 4] * Color(.75, .75, .75), "lum"); f.boite(Vector3(0, 1.75, .33), Vector3(.7, .2, .03), [ja, rose, cy][k % 3], "lum"); f.boite(Vector3(0, .93, .42), Vector3(.7, .05, .22), Color(.18, .16, .22), "plastique"); f.baton(Vector3(-.18, .95, .42), Vector3(-.18, 1.05, .42), .012, Color(.8, .8, .8), "chrome"); f.sphere(Vector3(-.18, 1.07, .42), .03, Color(1, .2, .2), "laque", 8)
			for q in 3: f.cyl(Vector3(.05 + q * .09, .965, .42), .025, .025, .02, [ja, cy, rose][q], "lum", Basis.IDENTITY, 8)
			f.retire()
	lueur(Vector3((a.x + e.x) / 2 - 2, 3.8, e.y - 4), rose, 1.2, 12); lueur(Vector3((a.x + e.x) / 2 + 2, 3.8, a.y + 4), cy, 1.2, 12)
	for k in 3: f.cyl(Vector3((a.x + e.x) / 2, H - .04, a.y + (k + .5) * piece.size.y / 3), .5, .5, .04, Color(.9, .88, 1), "lum", Basis.IDENTITY, 20)
