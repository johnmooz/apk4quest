class_name Decor extends Node3D
## Les douze lieux : sol, ciel, lumière, objets, musique, et ce qui change la partie (frottement, gravité, vent)
const L := {
	"jardin": {"nom": "Mon jardin", "sol": "herbe", "csol": Color(0.56, 0.66, 0.33), "loin": Color(0.4, 0.46, 0.24), "amb": "oiseaux", "frot": .75, "am": 1.6, "vent": .4, "soleil": Color(1, 0.95, 0.86), "e": .82, "rot": -160.0, "az": -124.0, "el": 40.0, "ambi": Color(.62, .72, .80), "horizon": Color(0.62, 0.74, 0.8), "terrain": "gravier", "cter": Color(.80, .71, .57)},
	"plage": {"nom": "La plage", "sol": "sable", "csol": Color(.84, .75, .60), "loin": Color(0.8, 0.72, 0.58), "amb": "mer", "frot": .95, "am": 3.4, "vent": 1.0, "soleil": Color(1, 0.95, 0.86), "e": .76, "rot": -160.0, "az": -126.0, "el": 46.0, "ambi": Color(.66, .76, .84), "horizon": Color(0.74, 0.8, 0.88), "terrain": "sable", "cter": Color(.84, .72, .54)},
	"camping": {"nom": "Le camping", "sol": "pre", "csol": Color(0.74, 0.76, 0.5), "loin": Color(0.24, 0.25, 0.15), "amb": "feu", "frot": .8, "am": 1.8, "vent": .3, "soleil": Color(1, 0.74, 0.5), "e": .85, "rot": 60.0, "az": 118.0, "el": 20.0, "ambi": Color(.58, .50, .56), "horizon": Color(0.62, 0.6, 0.62), "terrain": "gravier", "cter": Color(.72, .60, .45)},
	"paris": {"nom": "Paris, tour Eiffel", "sol": "gravier", "csol": Color(.78, .70, .58), "loin": Color(0.62, 0.56, 0.48), "amb": "foule", "frot": .7, "am": 1.2, "vent": .5, "soleil": Color(1, 0.82, 0.6), "e": .78, "rot": -88.0, "az": -50.0, "el": 42.0, "ambi": Color(.62, .62, .70), "horizon": Color(0.8, 0.76, 0.74), "terrain": "gravier", "cter": Color(.80, .72, .58)},
	"bretagne": {"nom": "Port breton", "sol": "pave", "csol": Color(.70, .68, .65), "loin": Color(.48, .49, .47), "amb": "mer", "frot": .65, "am": .9, "vent": 2.2, "soleil": Color(1, 0.96, 0.9), "e": .62, "rot": -160.0, "az": -124.0, "el": 42.0, "ambi": Color(.64, .70, .75), "horizon": Color(0.76, 0.8, 0.78), "terrain": "sable", "cter": Color(.72, .66, .55)},
	"montagne": {"nom": "Station de ski", "sol": "neige", "csol": Color(.70, .76, .85), "loin": Color(.66, .72, .80), "amb": "vent", "frot": .45, "am": 2.2, "vent": 1.6, "soleil": Color(1, 0.95, 0.88), "e": .42, "rot": -150.0, "az": -114.0, "el": 30.0, "ambi": Color(.62, .72, .88), "horizon": Color(0.72, 0.8, 0.9), "terrain": "neige", "cter": Color(.76, .84, .95)},
	"egypte": {"nom": "Pyramides", "sol": "sable", "csol": Color(.86, .66, .44), "loin": Color(0.72, 0.56, 0.38), "amb": "vent", "frot": .95, "am": 3.0, "vent": 1.3, "soleil": Color(1, 0.92, 0.76), "e": .80, "rot": -165.0, "az": -126.0, "el": 44.0, "ambi": Color(.72, .66, .58), "horizon": Color(0.86, 0.76, 0.62), "terrain": "sable", "cter": Color(.82, .60, .37)},
	"japon": {"nom": "Jardin japonais", "sol": "herbe", "csol": Color(0.52, 0.62, 0.36), "loin": Color(0.3, 0.35, 0.3), "amb": "oiseaux", "frot": .7, "am": 1.4, "vent": .5, "soleil": Color(1, 0.8, 0.62), "e": .85, "rot": 0.0, "az": 73.0, "el": 24.0, "ambi": Color(.70, .62, .72), "horizon": Color(0.66, 0.66, 0.72), "terrain": "gravier", "cter": Color(.84, .82, .78)},
	"foire": {"nom": "Fête foraine", "sol": "pave", "csol": Color(0.52, 0.5, 0.52), "loin": Color(0.07, 0.06, 0.09), "amb": "foule", "frot": .7, "am": 1.2, "vent": .2, "soleil": Color(0.55, 0.62, 1), "e": 0.35, "rot": 0.0, "az": -60.0, "el": 48.0, "ambi": Color(.46, .38, .52), "horizon": Color(0.1, 0.09, 0.16), "terrain": "gravier", "cter": Color(.62, .56, .52)},
	"lune": {"nom": "Base lunaire", "sol": "lune", "csol": Color(0.74, 0.73, 0.71), "loin": Color(0.36, 0.355, 0.35), "amb": "machine", "frot": .85, "am": 1.5, "vent": 0.0, "soleil": Color(1, 1, 0.97), "e": 1.3, "rot": 0.0, "az": -140.0, "el": 30.0, "ambi": Color(.24, .25, .30), "horizon": Color(0, 0, .01), "g": 3.2, "terrain": "lune", "cter": Color(.74, .74, .76)},
	"bar": {"nom": "Le bistrot", "sol": "parquet", "csol": Color(.72, .56, .43), "amb": "foule", "frot": .5, "am": .5, "vent": 0.0, "soleil": Color(1, .84, .62), "e": .34, "el": 89.0, "ambi": Color(.62, .48, .38), "horizon": Color(.1, .07, .05), "int": true, "terrain": "parquet", "cter": Color(.7, .5, .32)},
	"neon": {"nom": "Salle néon", "sol": "damier", "csol": Color(.30, .26, .46), "amb": "machine", "frot": .55, "am": .6, "vent": 0.0, "soleil": Color(.72, .70, 1), "e": .5, "el": 89.0, "ambi": Color(.52, .46, .78), "horizon": Color(.05, .03, .1), "int": true, "terrain": "moquette", "cter": Color(.24, .16, .42)}}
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
	env = Environment.new(); env.background_mode = Environment.BG_SKY; var sk := Sky.new(); var pm := PanoramaSkyMaterial.new(); pm.panorama = Mat.texture(("refl_" if interieur and not rd() else "ciel_") + nom); pm.energy_multiplier = 1.25 if interieur and not rd() else 1.0; sk.sky_material = pm; sk.radiance_size = Sky.RADIANCE_SIZE_128; env.sky = sk; env.sky_rotation = Vector3(0, PI - deg_to_rad(i.get("rot", 0.0)), 0)
	if interieur and not rd(): env.sky_rotation = Vector3.ZERO
	if interieur: env.background_mode = Environment.BG_COLOR; env.background_color = i.horizon
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY; env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; env.ambient_light_sky_contribution = {"foire": .25, "lune": .1, "bar": .2, "neon": .35}.get(nom, .72); env.ambient_light_color = i.ambi; env.ambient_light_energy = {"foire": .8, "lune": .5, "bar": .85, "neon": 1.1}.get(nom, .72)
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC; env.tonemap_white = 3.0; env.tonemap_exposure = EXPO.get(nom, 1.0)
	if not interieur and nom != "lune":
		env.fog_enabled = true; env.fog_light_color = i.horizon; env.fog_density = .0014 if nom != "foire" else .004; env.fog_sky_affect = 0.0
	_belle_image()
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	soleil = DirectionalLight3D.new(); soleil.light_color = i.soleil; soleil.light_energy = i.e; soleil.rotation = Vector3(-deg_to_rad(i.el), PI - deg_to_rad(i.get("az", -144.0)), 0); soleil.light_angular_distance = .5
	soleil.shadow_enabled = ombres; soleil.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; soleil.directional_shadow_max_distance = 26; soleil.shadow_bias = .04; soleil.shadow_normal_bias = 1.2; soleil.shadow_opacity = .92; add_child(soleil)
	_belle_ombre()
	f = Forme.new(); _sol(); call("_" + nom)
	var n := f.noeud()
	add_child(n)
	f = null
	regroupe(); _lumieres(); regle_image()
## Écran plat : couleurs vives, halo doux, contacts ombrés. Le casque garde l'image simple, pour rester fluide.
static var casque := false
static func riche() -> bool: return not casque
static func rd() -> bool: return RenderingServer.get_current_rendering_method() == "forward_plus"
static func quali() -> int: return clampi(int(Sauve.d.quali), 0, 2)
func _belle_image() -> void:
	if not riche(): return
	env.adjustment_color_correction = lut(id)
	env.adjustment_enabled = true; env.adjustment_saturation = 1.06; env.adjustment_contrast = 1.02; env.adjustment_brightness = 1.02
	env.glow_intensity = .55; env.glow_strength = .95; env.glow_bloom = .02; env.glow_hdr_threshold = 1.0; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	if rd():
		env.ssao_enabled = true; env.ssao_radius = .7; env.ssao_intensity = 2.2; env.ssao_power = 1.4; env.ssao_light_affect = .15; env.ssil_enabled = true; env.ssil_intensity = .7; env.ssil_radius = 3.0; env.ambient_light_energy *= 1.35
		env.volumetric_fog_density = {"foire": .018, "bar": .016, "neon": .022, "camping": .010, "japon": .008, "lune": 0.0}.get(id, .004); env.volumetric_fog_albedo = Color(.9, .92, 1); env.volumetric_fog_length = 48; env.volumetric_fog_anisotropy = .5; env.volumetric_fog_ambient_inject = .25; env.volumetric_fog_sky_affect = 0.0
var sans_post := false # le casque peine : on garde les halos, on retire la passe plein écran
func regle_image() -> void: ## selon le réglage « Image »
	if not env: return
	var q := quali(); var nuit: float = {"foire": 1.0, "neon": .85, "bar": .7, "lune": .6, "camping": .55}.get(id, .28)
	Mat.halo().set_shader_parameter("force", nuit if q > 0 else 0.0); Mat.rai().set_shader_parameter("force", (1.0 if not rd() else .6) if q > 0 else 0.0)
	for n: Node3D in effets: n.visible = q > 0
	if riche():
		if rd(): env.ssao_enabled = q > 0; env.ssil_enabled = q > 1; env.glow_enabled = q > 0; env.volumetric_fog_enabled = q > 1 and id != "lune"; soleil.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if q > 1 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
		return
	# casque : jamais de passe finale (en stéréo elle sort une image noire) ; l'étalonnage est un voile, le bloom vient des halos
	for n in voiles: n.visible = q > 0 and not sans_post and (n.get_meta("rang") == 0 or q > 1)
	Mat.halo().set_shader_parameter("ample", 1.45 if q > 1 and not sans_post else 1.0); Mat.halo().set_shader_parameter("force", nuit * (1.25 if q > 1 else 1.0) if q > 0 else 0.0)
var voiles: Array[MeshInstance3D] = []
func _filmique(x: float) -> float: return (x * (.88 * x + .06) + .002) / (x * (.88 * x + .6) + .06) - .01 / .30
func _avant(y: float) -> float: ## couleur à donner au voile pour obtenir y après la courbe filmique
	var l := pow(y, 2.2) if y > .04 else y / 12.92; var a := 0.0; var b := 1.0; var w := _filmique(3.0 * 2.0)
	for k in 24:
		var m := (a + b) * .5
		if _filmique(m * 6.0) / w < l: a = m
		else: b = m
	return a * 3.0 / env.tonemap_exposure
func _voiles() -> void:
	var g: Array = GRADE.get(id, GRADE.jardin); var h: Color = g[1]; var mx := maxf(h.r, maxf(h.g, h.b))
	for k in 2:
		var c: Color = Color(h.r / mx, h.g / mx, h.b / mx) if k == 0 else g[0] * .8
		var s := ShaderMaterial.new(); s.shader = load("res://src/%s.gdshader" % ["teinte", "ombre"][k]); s.render_priority = 126 + k; s.set_shader_parameter("gain", Vector3(_avant(c.r), _avant(c.g), _avant(c.b)))
		var n := MeshInstance3D.new(); var q := QuadMesh.new(); n.mesh = q; n.material_override = s; n.custom_aabb = AABB(Vector3(-900, -900, -900), Vector3(1800, 1800, 1800)); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.set_meta("rang", k); add_child(n); voiles.append(n)
# ---------- instancing : les objets identiques partent ensemble à la carte graphique
var seuls: Array[MeshInstance3D] = []
func regroupe() -> void:
	var g := {}
	for n in seuls:
		var k := "%d_%d" % [n.mesh.get_instance_id(), n.cast_shadow]
		if not g.has(k): g[k] = []
		g[k].append(n)
	for k: String in g:
		if g[k].size() < 2: continue
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = g[k][0].mesh; mm.instance_count = g[k].size()
		for z in g[k].size(): mm.set_instance_transform(z, g[k][z].transform)
		var m := MultiMeshInstance3D.new(); m.multimesh = mm; m.cast_shadow = g[k][0].cast_shadow; add_child(m)
		for n: Node in g[k]: n.queue_free()
	seuls.clear()
# ---------- étalonnage : une table de couleurs par lieu, comme au cinéma
## ombres (teinte ajoutée en bas), lumières (gain en haut), saturation, contraste
const GRADE := {"jardin": [Color(0, .010, .030), Color(1.03, 1.01, .96), 1.10, .10], "plage": [Color(0, .018, .035), Color(1.04, 1.01, .96), 1.12, .10], "camping": [Color(.012, 0, .045), Color(1.035, 1.005, .955), 1.12, .14], "paris": [Color(.012, .006, .030), Color(1.03, 1.0, .96), 1.08, .12], "bretagne": [Color(0, .014, .030), Color(1.01, 1.01, .99), 1.10, .12], "montagne": [Color(0, .010, .045), Color(1.02, 1.01, 1.0), 1.08, .10], "egypte": [Color(.018, .004, .022), Color(1.035, 1.005, .955), 1.10, .12], "japon": [Color(.016, .0, .035), Color(1.05, .99, .94), 1.12, .12], "foire": [Color(.0, .004, .050), Color(1.05, 1.0, .95), 1.18, .18], "lune": [Color(0, .004, .016), Color(1.01, 1.0, .98), .96, .18], "bar": [Color(.018, .004, .010), Color(1.035, 1.005, .955), 1.10, .16], "neon": [Color(.010, 0, .050), Color(1.03, .99, 1.04), 1.20, .16]}
static var tables := {}
static func lut(n: String) -> Texture3D:
	if tables.has(n): return tables[n]
	var g: Array = GRADE.get(n, GRADE.jardin); var N := 17; var im: Array[Image] = []; var o: Color = g[0]; var h: Color = g[1]
	for b in N:
		var d := PackedByteArray(); d.resize(N * N * 3); var k := 0
		for v in N:
			for u in N:
				var c := Vector3(u, v, b) / (N - 1.0); var l := c.dot(Vector3(.299, .587, .114)); c = Vector3.ONE * l + (c - Vector3.ONE * l) * float(g[2])
				for z in 3:
					var x := clampf(c[z], 0, 1); x = lerpf(x, x * x * (3 - 2 * x), g[3]); x = x * lerpf(1.0, h[z], smoothstep(.2, .9, l)) + o[z] * (1 - l) * (1 - l); d[k] = clampi(roundi(x * 255), 0, 255); k += 1
		im.append(Image.create_from_data(N, N, false, Image.FORMAT_RGB8, d))
	var t3 := ImageTexture3D.new(); t3.create(Image.FORMAT_RGB8, N, N, N, false, im); tables[n] = t3; return t3
# ---------- reflets, rayons et poussières
var effets: Array[Node3D] = []; var RL: Array = []
func rayon(a: Vector3, b: Vector3, r: float, c: Color) -> void: Forme.quatre(RL, a, b - a, r, Color(c.r, c.g, c.b, fposmod(a.x * .37 + a.z * .71 + b.x * .13, 1.0)), true)
func _vide() -> Array: return [PackedVector3Array(), PackedColorArray(), PackedVector2Array(), PackedFloat32Array(), PackedInt32Array()]
func _pose_rayons(par: Node3D = null) -> MeshInstance3D:
	var m := ArrayMesh.new(); Forme.lumineux(RL, m, Mat.rai()); var n := MeshInstance3D.new(); n.mesh = m; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.extra_cull_margin = 3; (par if par else self).add_child(n); effets.append(n); RL = _vide(); return n
func _lumieres() -> void:
	var c := _c(); var H0 := 4.6 if id == "bar" else 5.0
	# sonde : chromes, laques, boules et sols vernis reflètent vraiment le lieu
	# hors Windows la sonde grésille : le ciel, ou l'image à 360° de la pièce, fait les reflets
	if casque: _voiles()
	var so := ReflectionProbe.new(); so.update_mode = ReflectionProbe.UPDATE_ONCE; so.ambient_mode = ReflectionProbe.AMBIENT_DISABLED; so.enable_shadows = false; so.mesh_lod_threshold = 4; so.intensity = 1.0
	if interieur: so.size = Vector3(piece.size.x, H0, piece.size.y); so.position = Vector3(piece.get_center().x, H0 / 2, piece.get_center().y); so.origin_offset = Vector3(0, 1.5 - H0 / 2, 0); so.box_projection = true; so.interior = true
	else: so.size = Vector3(maxf(zone.size.x + 24, 40), 24, zone.size.y + 24); so.position = Vector3(c.x, 8, c.y); so.origin_offset = Vector3(0, -6.2, 0); so.max_distance = 120
	so.cull_mask = 1
	if not rd(): so.free()
	else: add_child(so)
	RL = _vide(); var cs := Color(i.soleil); var ds := soleil.basis.z
	match id:
		"jardin", "camping", "paris", "japon", "montagne", "bretagne", "plage", "egypte":
			var fo: float = {"camping": .34, "japon": .28, "jardin": .15, "paris": .17}.get(id, .055); var nb: int = {"jardin": 11, "camping": 12, "japon": 12, "paris": 9}.get(id, 6)
			for k in nb:
				var a := TAU * (k + R.randf() * .6) / nb; var p := _bord(a, R.randf_range(1.5, 7.0)); var lg := R.randf_range(9, 14); var dv := (ds + Vector3(R.randf_range(-.05, .05), 0, R.randf_range(-.05, .05))).normalized()
				if dv.y < .35: dv = Vector3(dv.x, .35, dv.z).normalized()
				rayon(p + dv * lg, p - dv * .5, R.randf_range(.35, .95), cs * fo * R.randf_range(.6, 1.1))
			_pose_rayons()
		"foire":
			for s: float in [-1.0, 1.0]:
				for z: float in [zone.position.y - 1.5, zone.end.y + 1]:
					rayon(Vector3(s * (_bord(0, 0).x + 1.8), 3.9, z), Vector3(s * (_bord(0, 0).x + .6), 0, z + .6), 1.3, Color(1, .74, .42) * .16)
			_pose_rayons(); var cl := [Color(.55, .7, 1), Color(1, .55, .8), Color(.6, 1, .85), Color(1, .85, .5)]
			for k in 4: # projecteurs qui balaient le ciel
				var pv := Node3D.new(); add_child(pv); pv.position = Vector3([-34, 30, -12, 46][k], .5, zone.position.y - [34, 42, 60, 20][k]); rayon(Vector3.ZERO, Vector3(0, 46, 0), 2.6, cl[k] * .30); _pose_rayons(pv)
				anim.append(func(tt: float, _d: float) -> void: pv.rotation = Vector3(.35 * sin(tt * .31 + k * 2), 0, .45 * sin(tt * .23 + k * 1.3)))
		"bar":
			var nb := maxi(2, int(piece.size.y / 6))
			for k in nb: var p := Vector3(piece.get_center().x, H0 - 1.25, piece.position.y + (k + .5) * piece.size.y / nb); rayon(p, p - Vector3(0, 3.3, 0), 1.15, Color(1, .78, .48) * .20)
			_pose_rayons()
		"neon":
			var cl := [Color(1, .22, .62), Color(.15, .85, 1), Color(.6, .35, 1), Color(1, .75, .25)]
			for k in 6: # lyres de discothèque
				var pv := Node3D.new(); add_child(pv); pv.position = Vector3(piece.get_center().x + (1 if k % 2 else -1) * piece.size.x * .28, H0 - .15, piece.position.y + (k / 2 + .5) * piece.size.y / 3); rayon(Vector3.ZERO, Vector3(0, -6.0, 0), .85, cl[k % 4] * .42); _pose_rayons(pv)
				anim.append(func(tt: float, _d: float) -> void: pv.rotation = Vector3(.5 * sin(tt * .6 + k * 1.1), 0, .5 * sin(tt * .47 + k * 2.3)))
		"lune":
			for k in 3: var p := _bord(.8 + k * 1.5, 6); rayon(p + Vector3(0, 4.2, 0), p + (Vector3(c.x, 0, c.y) - p) * .35, 1.0, Color(.7, .82, 1) * .07)
			_pose_rayons()
	var co: Dictionary = {"jardin": Color(1, .95, .7) * .55, "camping": Color(1, .75, .4) * .8, "japon": Color(1, .8, .75) * .75, "foire": Color(1, .8, .5) * .55, "bar": Color(1, .82, .55) * .6, "neon": Color(.8, .6, 1) * .55, "egypte": Color(1, .88, .6) * .6, "paris": Color(1, .9, .7) * .4}
	if co.has(id):
		var l := _vide(); var z := zone.grow(1.5)
		for k in 110: var q: Color = co[id]; q.a = R.randf(); Forme.quatre(l, Vector3(R.randf_range(z.position.x, z.end.x), R.randf() * 3, R.randf_range(maxf(z.position.y, -11), z.end.y)), Vector3.ZERO, R.randf_range(.004, .009), q)
		var m := ArrayMesh.new(); Forme.lumineux(l, m, Mat.poussiere()); var n := MeshInstance3D.new(); n.mesh = m; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.extra_cull_margin = 3; add_child(n); effets.append(n)
func _belle_ombre() -> void:
	if not riche(): return
	if rd(): soleil.light_energy *= 2.15; soleil.shadow_blur = 1.4; soleil.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS; soleil.directional_shadow_max_distance = 70; soleil.shadow_opacity = .95
	elif not OS.has_feature("mobile"): soleil.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS; soleil.directional_shadow_max_distance = 45
const EXPO := {"jardin": 1.0}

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
	add_child(tapis(i.sol, i.csol, 430.0, Vector3.ZERO, i.loin))
func tapis(mat: String, c: Color, r: float, p := Vector3.ZERO, loin := Color(0, 0, 0, 0), taille := Vector2.ZERO) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	if taille == Vector2.ZERO: var d := CylinderMesh.new(); d.top_radius = r; d.bottom_radius = r; d.height = .02; d.radial_segments = 40; d.rings = 0; d.cap_bottom = false; n.mesh = d; n.position = p - Vector3(0, .01, 0)
	else: var q := PlaneMesh.new(); q.size = taille; n.mesh = q; n.position = p
	var s := ShaderMaterial.new(); s.shader = load("res://src/sol.gdshader"); var d: Array = Mat.D[mat]; s.set_shader_parameter("image", Mat.texture(d[0])); s.set_shader_parameter("relief", Mat.texture(d[0] + "_n")); s.set_shader_parameter("matiere", Mat.texture(d[0] + "_r")); s.set_shader_parameter("teinte", c); s.set_shader_parameter("loin", loin if loin.a > 0 else c); s.set_shader_parameter("rep", d[1]); s.set_shader_parameter("bosse", d[4]); s.set_shader_parameter("rug", d[2])
	if loin.a == 0: s.set_shader_parameter("d0", 900.0); s.set_shader_parameter("d1", 1000.0)
	n.material_override = s; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return n
func pose(nom: String, p: Vector3, yaw := 0.0, ech := 1.0, ombre := true) -> MeshInstance3D:
	var n := Mod.noeud(nom, ombre); n.transform = Forme.pl(p, yaw, ech); add_child(n); seuls.append(n); return n
func poses(nom: String, l: Array, ombre := true) -> void: # l : [position, angle, échelle]
	var tr: Array[Transform3D] = []
	for q: Array in l: tr.append(Forme.pl(q[0], q[1], q[2] if q.size() > 2 else 1.0))
	multi(Mod.maille(nom), tr, ombre)

# ---------- objets
var herbier: Array = [] # tout ce qui est semé, pour alléger si le casque peine
## 0 : tout, 1 : moins d'herbe, 2 : beaucoup moins, 3 : sans ombres
func leger(n0: int) -> void: ## d'abord la passe plein écran, puis l'herbe, puis les ombres
	sans_post = n0 > 0; regle_image(); var niv := maxi(n0 - 1, 0)
	for q: Array in herbier: (q[0] as MultiMeshInstance3D).multimesh.visible_instance_count = -1 if niv == 0 else int(q[1] * ([1.0, .5, .25, .15][niv] if not q[2] else [1.0, 1.0, .75, .55][niv]))
	if niv >= 3 and soleil: soleil.shadow_enabled = false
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
	var n := MultiMeshInstance3D.new(); n.multimesh = mm; herbier.append([n, tr.size(), ombre]); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ombre else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n)
static var R0 := RandomNumberGenerator.new()
static func _coin(k: int) -> Rect2: return Rect2((k % 2) * .5 + .004, (k / 2 % 2) * .5 + .004, .492, .492)
## Arbre : tronc et branches en écorce, houppier en rameaux photographiés
static func m_arbre(h := 6.0, graine := 1, mat := "f_arbre", c := Color(1, 1, 1), nb := 120, ouvert := 1.0, ec := Color(.72, .61, .48)) -> Mesh:
	var f := Forme.new(); R0.seed = graine * 77 + 3; var o := Vector3(0, -.05, 0); var bouts: Array = []; var y0 := h * .30; var rt := h * .028; var loin := nb < 70
	var haut := Vector3(R0.randf_range(-.06, .06), .52, R0.randf_range(-.06, .06)) * h; var mi := Vector3(R0.randf_range(-.04, .04) * h, y0, R0.randf_range(-.04, .04) * h)
	if not loin: f.tour([Vector2(rt * 1.9, -.05), Vector2(rt * 1.3, h * .025), Vector2(rt * 1.08, h * .07)], Vector3.ZERO, ec, "ecorce", 9)
	f.baton(o, mi, rt * 1.1, ec, "ecorce", 5 if loin else 9, rt * .85); f.baton(mi, haut, rt * .85, ec, "ecorce", 5 if loin else 8, rt * .4)
	var cen := Vector3(0, h * .66, 0); var ray := h * .34 * ouvert; var nbr := 5 if loin else 8
	for k in nbr:
		var a := TAU * k / nbr + R0.randf() * .5; var u := R0.randf_range(.1, .95); var p := mi.lerp(haut, u); var d := Vector3(cos(a), R0.randf_range(.35, 1.0) + u * .4, sin(a)).normalized(); var e := p + d * ray * R0.randf_range(.65, .95); f.baton(p, e, rt * .42, ec, "ecorce", 4 if loin else 6, rt * .14); bouts.append([p, e])
		if not loin:
			for z in 2: var q := p.lerp(e, R0.randf_range(.4, .7)); var e2 := q + (d + Vector3(R0.randf_range(-1, 1), R0.randf_range(-.2, .6), R0.randf_range(-1, 1)) * .8).normalized() * ray * .55; f.baton(q, e2, rt * .2, ec, "ecorce", 4, rt * .08); bouts.append([q, e2])
	var L0 := h * (.30 if not loin else .42)
	for k in nb:
		var g := (k + .5) / nb; var fi := acos(1 - 1.72 * g); var a := k * 2.39996 + R0.randf() * .3; var dir := Vector3(sin(fi) * cos(a), cos(fi), sin(fi) * sin(a)); var rr := R0.randf_range(.45, .98) if k % 4 else R0.randf_range(.15, .5)
		var bos := 1 + .16 * sin(a * 3 + graine) + .10 * sin(fi * 5 + graine * 2); var p := cen + dir * Vector3(ray, ray * .92, ray) * rr * bos; var ax := (dir + Vector3(R0.randf_range(-.7, .7), R0.randf_range(-.35, .55), R0.randf_range(-.7, .7))).normalized(); var w := ax.cross(Vector3(R0.randf() - .5, R0.randf() - .5, R0.randf() - .5).normalized()).normalized()
		var l := L0 * R0.randf_range(.8, 1.15); var om := clampf(.42 + .52 * rr * bos + dir.y * .16, .35, 1.08); var t := R0.randf_range(.9, 1.08); f.carte(p - ax * l * .45, ax, w, l, l, mat, _coin(R0.randi()), Color(c.r * om * t, c.g * om, c.b * om * t), cen - Vector3(0, ray * .3, 0))
	return f.maillage()
static func m_sapin(h := 7.0, graine := 1, mat := "f_sapin", nb := 78) -> Mesh:
	var f := Forme.new(); R0.seed = graine * 31 + 9; var loin := nb < 50; f.cyl(Vector3(0, h * .46, 0), h * .020, h * .004, h * .92, Color(.60, .50, .42), "ecorce", Basis.IDENTITY, 5 if loin else 8, false)
	for k in nb:
		var u := pow((k + .5) / nb, .82); var y := h * (.09 + .84 * u); var a := k * 2.39996 + R0.randf() * .4; var l := h * (.27 * (1 - u) + .045) * R0.randf_range(.88, 1.12) * (1.25 if loin else 1.0); var ax := Vector3(cos(a), lerpf(-.28, .55, u), sin(a)).normalized(); var w := Vector3(-sin(a), 0, cos(a)); w = w.rotated(ax, R0.randf_range(-.35, .35)); var om := R0.randf_range(.82, 1.05)
		f.carte(Vector3(0, y, 0), ax, w, l, l * (.62 if not loin else .8), mat, Rect2(.5 * (k % 2) + .004, .004, .492, .992), Color(om, om, om), Vector3(0, y - h * .12, 0), -.16, .35)
	for k in 2: f.carte(Vector3(0, h * .84, 0), Vector3.UP, Vector3(cos(k * 1.57), 0, sin(k * 1.57)), h * .17, h * .10, mat, Rect2(.5 * k + .004, .004, .492, .6), Color(1, 1, 1), Vector3(0, h * .5, 0), 0, .2)
	return f.maillage()
static func m_palmier(h := 6.0, graine := 1) -> Mesh:
	var f := Forme.new(); R0.seed = graine * 13 + 5; var p := Vector3(0, -.05, 0); var pen := R0.randf_range(.5, 1.5)
	for k in 9:
		var q := Vector3(pow((k + 1) / 9.0, 2) * pen, (k + 1) * h / 9, 0); f.baton(p, q + Vector3(0, .03, 0), .19 - k * .010, Color(.62, .53, .45), "palme", 10, .165 - k * .009); p = q
	f.sphere(p, .2, Color(.5, .42, .3), "palme", 10, Vector3(1, 1.5, 1))
	for k in 20:
		var a := k * 2.39996; var u := float(k) / 20; var el := lerpf(1.1, -.35, u); var o := p + Vector3(cos(a), 0, sin(a)) * .08 + Vector3(0, .12, 0); var l := R0.randf_range(2.3, 2.9); var d := Vector3(cos(a) * cos(el), sin(el), sin(a) * cos(el)); var w := Vector3(-sin(a), 0, cos(a)); var s := f._s("f_palme"); var ns := 5; var q := o; var om := lerpf(1.05, .72, u)
		for sd: float in [-1.0, 1.0]:
			q = o; var dd := d; var b: int = s[0].size()
			for j in ns + 1:
				var v := float(j) / ns; var n := dd.cross(w).normalized()
				if n.y < 0: n = -n
				for z in 2: s[0].append(q + (w * sd * cos(.45) - n * sin(.45)) * .52 * z); s[1].append((n + Vector3.UP * .4 + w * sd * z * .3).normalized()); s[2].append(Color(om, om, om, 1 - v * .8)); s[3].append(Vector2(.5 + sd * .5 * z, .995 - v * .99))
				q += dd * l / ns; dd = (dd + Vector3.DOWN * (.20 + .06 * j)).normalized()
			for j in ns:
				for z: int in [0, 1, 3, 0, 3, 2]: s[4].append(b + j * 2 + z)
	for k in 6: f.sphere(p + Vector3(cos(k * 1.05) * .22, -.12 - (k % 2) * .12, sin(k * 1.05) * .22), .12, Color(.45, .52, .22) if k % 2 else Color(.48, .34, .2), "bois", 10, Vector3(1, 1.2, 1))
	return f.maillage()
static func m_buisson(mat := "f_buis", r := .8, h := 1.0, nb := 46, c := Color(1, 1, 1), graine := 1) -> Mesh:
	var f := Forme.new(); R0.seed = graine * 7 + 2; var cen := Vector3(0, h * .25, 0)
	for k in nb:
		var g := (k + .5) / nb; var fi := acos(1 - 1.05 * g); var a := k * 2.39996; var dir := Vector3(sin(fi) * cos(a), cos(fi), sin(fi) * sin(a)); var rr := R0.randf_range(.55, .92); var p := cen + Vector3(dir.x * r, dir.y * h * .75, dir.z * r) * rr; var ax := (dir + Vector3(R0.randf_range(-.5, .5), .35, R0.randf_range(-.5, .5))).normalized(); var w := ax.cross(Vector3(R0.randf() - .5, R0.randf() - .5, R0.randf() - .5).normalized()).normalized(); var l := r * R0.randf_range(.62, .85); var om := .5 + .5 * rr + dir.y * .08; f.carte(p - ax * l * .5, ax, w, l, l, mat, _coin(R0.randi()), Color(c.r * om, c.g * om, c.b * om), cen, .15, .35)
	return f.maillage()
## Haie taillée : panneaux de rameaux serrés autour d'un cœur sombre
func haie(p: Vector3, yaw: float, l: float, h := 1.6, ep := .7, mat := "f_buis") -> void:
	f.pousse(Forme.pl(p, yaw)); f.boite(Vector3(0, h * .47, 0), Vector3(l, h * .9, ep * .75), Color(.10, .16, .06), "mat"); var pas := .42; var nx := int(l / pas)
	for ix in nx:
		var x := -l * .5 + (ix + .5) * pas
		for iy in int(h / pas) + 1:
			for s: float in [-1.0, 1.0]:
				var q := Vector3(x + R.randf_range(-.1, .1), .1 + iy * pas * .95, s * ep * .36); var om := .62 + .4 * iy * pas / h; f.carte(q, Vector3(R.randf_range(-.5, .5), .9, s * .45).normalized(), Vector3(1, R.randf_range(-.3, .3), -s * R.randf_range(-.3, .3)).normalized(), .62, .62, mat, _coin(R.randi()), Color(om, om, om), Vector3(q.x, q.y - .2, 0), .1, .12)
		for z in 2: f.carte(Vector3(x, h * .9, (z - .5) * ep * .5), Vector3(R.randf_range(-.6, .6), .5, R.randf_range(-.6, .6)).normalized(), Vector3(R.randf() - .5, 0, R.randf() - .5).normalized(), .5, .5, mat, _coin(R.randi()), Color(1.05, 1.05, 1.05), Vector3(x, 0, 0), .1, .12)
	for s: float in [-1.0, 1.0]:
		for iy in int(h / pas) + 1:
			for z in 2: var om2 := .62 + .4 * iy * pas / h; f.carte(Vector3(s * (l * .5 - .05), .1 + iy * pas * .95, (z - .5) * ep * .5), Vector3(s * .45, .9, R.randf_range(-.4, .4)).normalized(), Vector3(R.randf_range(-.3, .3), 0, 1).normalized(), .62, .62, mat, _coin(R.randi()), Color(om2, om2, om2), Vector3(0, iy * pas, 0), .1, .12)
	f.retire()
static func m_herbe(l := .55, h := .34, c := Color(1, 1, 1)) -> Mesh:
	var f := Forme.new()
	for k in 3:
		var a := k * PI / 3 + .3; f.carte(Vector3(-sin(a) * .05, -.01, cos(a) * .05), Vector3(sin(a * 3) * .2, 1, cos(a * 2) * .2).normalized(), Vector3(cos(a), 0, sin(a)), h, l, "f_herbe", Rect2(.5 * (k % 2) + .004, .004, .492, .99), c, Vector3(0, -1, 0), .1, .5)
	return f.maillage()
func herbes(n: int, r0: float, r1: float, e0 := .8, e1 := 1.5, marge := .3, filtre := Callable(), c := Color(1, 1, 1)) -> void:
	semer(m_herbe(.55, .30, c), n * 3, r0, r1, e0 * .6, e1 * .75, marge, filtre, false)
func fleurs(noms: Array, n: int, r0: float, r1: float, e0 := .9, e1 := 1.5, marge := .4) -> void:
	for k: String in noms: semer(Mod.maille(k), n, r0, r1, e0, e1, marge, Callable(), false)
func rochers(noms: Array, n: int, r0: float, r1: float, e0: float, e1: float, marge := 1.5) -> void:
	for k: String in noms: semer(Mod.maille(k), n, r0, r1, e0, e1, marge)

func maison(p: Vector3, yaw: float, l: float, pr: float, h: float, mur: Color, toit: Color, mmur := "crepi", colombage := false, volets := Color(.25, .42, .55)) -> void:
	f.pousse(Forme.pl(p, yaw)); f.boite(Vector3(0, h * .5, 0), Vector3(l, h, pr), mur, mmur); f.boite(Vector3(0, .18, 0), Vector3(l + .12, .36, pr + .12), mur.darkened(.35), "pierre")
	var ht := pr * .42; var a := Vector3(l * .5 + .3, h - .12, pr * .5 + .35); var tm := "ardoise" if toit.b > toit.r * .75 else "tuile"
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
			f.boite(q + Vector3(0, 0, .015), Vector3(1.0, 1.2, .08), Color(.95, .95, .92)); f.boite(q + Vector3(0, 0, .03), Vector3(.86, 1.06, .08), Color(.10, .13, .16), "vitre")
			f.boite(q + Vector3(0, 0, .05), Vector3(.05, 1.06, .08), Color(.95, .95, .92)); f.boite(q + Vector3(0, .1, .05), Vector3(.86, .05, .08), Color(.95, .95, .92)); f.boite(q + Vector3(0, -.68, .08), Vector3(1.2, .08, .22), mur.lightened(.15), "pierre")
			for s: float in [-1.0, 1.0]: f.bloc(q + Vector3(s * .78, 0, .05), Vector3(.5, 1.22, .06), volets, "bois")
	if colombage:
		for k in 5: f.boite(Vector3(-l * .5 + l * k / 4, h * .5, z + .01), Vector3(.14, h, .06), Color(.35, .22, .14), "bois")
		for y: float in [h * .52, h - .1]: f.boite(Vector3(0, y, z + .02), Vector3(l, .14, .06), Color(.35, .22, .14), "bois")
	f.retire()
func immeuble(p: Vector3, yaw: float, l: float, et: int) -> void: # haussmannien
	f.pousse(Forme.pl(p, yaw)); var h := 4.0 + et * 3.2; var c := Color(.90, .83, .70); f.boite(Vector3(0, h * .5, 0), Vector3(l, h, 9), c, "crepi"); f.boite(Vector3(0, 1.9, .06), Vector3(l + .04, 3.8, 9), Color(.93, .86, .74), "gres")
	var zz := Color(.52, .56, .62); f.quad(Vector3(-l * .5 + .2, h + 3, 3.2), Vector3(l * .5 - .2, h + 3, 3.2), Vector3(l * .5, h, 4.6), Vector3(-l * .5, h, 4.6), zz, "ardoise"); f.quad(Vector3(-l * .5, h + 3, -4), Vector3(l * .5, h + 3, -4), Vector3(l * .5 - .2, h + 3, 3.2), Vector3(-l * .5 + .2, h + 3, 3.2), zz.darkened(.2))
	for s: float in [-1.0, 1.0]: f.boite(Vector3(s * (l * .5 - .1), h + 1.4, 0), Vector3(.25, 2.8, 8.4), c.darkened(.12), "brique")
	var n := int(l / 2.4)
	for e in et + 1:
		var y := 2.0 + e * 3.2
		f.boite(Vector3(0, y + 1.75, 4.62), Vector3(l, .16, .3), c.lightened(.2))
		if e in [1, et]: f.boite(Vector3(0, y - .62, 4.95), Vector3(l, .75, .05), Color(.10, .10, .12, 1), "uni")
		for k in n:
			var x := (k - (n - 1) * .5) * 2.4
			f.boite(Vector3(x, y, 4.52), Vector3(1.05 if e else 1.7, 2.0 if e else 2.6, .1), Color(.10, .12, .15) if (k * 7 + e * 3) % 7 else Color(.55, .42, .25), "vitre")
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
	var n := MeshInstance3D.new(); var pl := PlaneMesh.new(); pl.size = Vector2(l, pr); pl.subdivide_width = 24; pl.subdivide_depth = 24; n.mesh = pl; n.position = p; var s := ShaderMaterial.new(); s.shader = load("res://src/eau.gdshader"); s.set_shader_parameter("teinte", c); s.set_shader_parameter("relief", Mat.texture("sable_n")); s.set_shader_parameter("ciel", i.horizon); n.material_override = s; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n)
func guirlande(a: Vector3, b: Vector3, n := 14, cols := [Color(1, .85, .5)], creux := .9) -> void:
	var o := a
	for k in n:
		var u := (k + 1.0) / n; var p := a.lerp(b, u) - Vector3.UP * sin(PI * u) * creux; f.baton(o, p, .012, Color(.12, .1, .1), "mat", 4); o = p
		if k < n - 1: f.sphere(p - Vector3(0, .09, 0), .06, cols[k % cols.size()], "lum", 8); f.cyl(p - Vector3(0, .025, 0), .03, .02, .05, Color(.1, .1, .1), "mat", Basis.IDENTITY, 6)
func fanions(a: Vector3, b: Vector3, n := 16) -> void:
	var o := a; var cs := [Color(.89, .28, .2), Color(1, .95, .85), Color(.96, .72, .18), Color(.12, .45, .42)]
	for k in n:
		var u := (k + 1.0) / n; var p := a.lerp(b, u) - Vector3.UP * sin(PI * u) * .7; f.baton(o, p, .008, Color(.9, .9, .85), "mat", 4); f.tri(o, p, (o + p) * .5 - Vector3.UP * .34, cs[k % 4], "toile"); o = p
func reverbere(p: Vector3, _c := Color(.10, .22, .18)) -> void:
	pose("reverbere", p, R.randf() * .3); f.tour([Vector2(.075, 3.28), Vector2(.13, 3.56)], p, Color(1, .92, .72), "lum", 6)
func banc(p: Vector3, yaw: float) -> void:
	f.pousse(Forme.pl(p, yaw))
	for k in 4: f.bloc(Vector3(0, .45, -.18 + k * .12), Vector3(1.7, .035, .1), Color(.45, .62, .35).darkened(.4), "bois"); f.bloc(Vector3(0, .58 + k * .11, -.27 - k * .02), Vector3(1.7, .09, .03), Color(.45, .62, .35).darkened(.4), "bois")
	for s: float in [-.7, .7]: f.boite(Vector3(s, .22, 0), Vector3(.06, .44, .4), Color(.12, .14, .14), "fonte"); f.boite(Vector3(s, .7, -.3), Vector3(.05, .55, .05), Color(.12, .14, .14), "fonte")
	f.retire()
func table_pn(p: Vector3, yaw := 0.0) -> void: pose("table_pn", p, yaw + PI / 2, .8)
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
func _ecran(tr: Transform3D, taille: Vector2, jeu: String) -> void:
	var n := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = taille; n.mesh = q; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = load("res://img/jeu_%s.webp" % jeu); m.uv1_scale = Vector3(.72, 1, 1); m.uv1_offset = Vector3(.14, 0, 0); m.albedo_color = Color(1.15, 1.15, 1.15); n.material_override = m; n.transform = tr; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n)
func _c() -> Vector2: return zone.get_center()
func _bord(a: float, r: float) -> Vector3: # point au-delà de la zone dans la direction a
	var c := _c(); var d := Vector2(cos(a), sin(a)); var k := minf((zone.size.x * .5 + r) / maxf(absf(d.x), .001), (zone.size.y * .5 + r) / maxf(absf(d.y), .001)); return Vector3(c.x + d.x * k, 0, c.y + d.y * k)
func _loin() -> float: return maxf(couloir, 0.0)

# ---------- lieux
func _jardin() -> void:
	var b := _bord(0, 0).x; var zf := zone.position.y; var zb := zone.end.y
	herbes(330, 1, 22, 1.0, 1.9, .2); fleurs(["pissenlit_0", "celandine_1", "fleur2_1", "fleur2_3"], 16, 3, 18, 1.0, 1.5); fleurs(["pissenlit_2", "fleur3_0"], 22, 3, 20, 1.0, 1.6)
	semer(m_buisson("f_buis", .9, 1.1, 50, Color(1, 1, 1), 1), 7, 7, 18, .8, 1.3); semer(m_buisson("f_clair", .8, 1.2, 46, Color(1, 1, 1), 2), 6, 7, 18, .8, 1.3); semer(m_buisson("f_cerisier", .7, .9, 46, Color(1, .92, .95), 3), 5, 6, 16, .8, 1.1); semer(Mod.maille("fougere_0"), 8, 5, 16, .9, 1.3)
	semer(m_arbre(6.5, 1, "f_arbre"), 5, 11, 23, .85, 1.2, 3); semer(m_arbre(6, 5, "f_clair"), 4, 11, 24, .9, 1.2, 3); semer(m_arbre(9, 4, "f_arbre", Color(.95, .95, .9), 60), 50, 32, 90, .9, 1.6, 5); semer(m_arbre(8, 9, "f_clair", Color(.95, .95, .9), 60), 30, 32, 90, .9, 1.6, 5)
	if couloir == 0: haie(Vector3(0, 0, zf - 14.2), 0, 2 * b + 30, 1.9, .9)
	pose("nain", Vector3(b + 1.5, 0, zf + 1.6), -.7, .8); pose("arrosoir", Vector3(-b - 1.7, 0, zb - 3.4), 1.0, 1.0); pose("jardiniere", Vector3(-b - 3.2, 0, zf - 1.5), .3); pose("pot2", Vector3(-b - 2.0, 0, zf - 1.1), 1.0); pose("pot1", Vector3(b + 2.6, 0, zf - .8), 2.0, .8); rochers(["rocs_1", "rocs_4"], 2, 7, 18, .25, .45)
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
	semer(m_palmier(6.5, 1), 8, 9, 34, .8, 1.2, 3, dr); semer(m_palmier(7.5, 2), 7, 10, 36, .8, 1.2, 3, dr); semer(m_palmier(8, 3), 34, 36, 100, .9, 1.4, 6, dr); semer(Mod.maille("herbe2_4"), 60, 8, 34, 1.2, 2.2, 1, func(x: float, _z: float) -> bool: return x > b + 5, false); semer(m_buisson("f_clair", 1.2, 1.1, 46, Color(.95, .95, .85), 4), 18, 14, 50, .8, 1.6, 2, dr)
	var bo := func(x: float, _z: float) -> bool: return x > b + 3
	semer(Mod.maille("rocs_3"), 5, 10, 34, .4, .9, 2, bo); semer(Mod.maille("rocs_5"), 5, 10, 34, .4, .9, 2, bo); pose("tronc", Vector3(-b - 4.2, .12, zf - 2.5), .8, .9); pose("coquillage", Vector3(b + .8, .02, zb - .8), 1.0, 1.6); pose("coquillage", Vector3(-b - .9, .02, zf + 1.4), 3.0, 1.4); pose("bouee", Vector3(b + 4.45, 1.15, zf + 3.1), 1.9, .9)
	var cs := [Color(.89, .28, .2), Color(.15, .55, .62), Color(.96, .72, .18), Color(.90, .45, .55)]
	for k in 7:
		var p := Vector3(-b - 3.6 - (k % 2) * 1.4, 0, zb + 2 - k * 4.6)
		if pris(p.x, p.z, 1):
			continue
		parasol(p, cs[k % 4]); f.bloc(p + Vector3(.9, .02, .3), Vector3(.9, .02, 1.8), cs[(k + 1) % 4], "tissu", .01); f.bloc(p + Vector3(.9, .05, -.45), Vector3(.5, .08, .25), Color(1, 1, .95), "tissu"); pose("seau", p + Vector3(.2, 0, .9), k, .8)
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
	bateau(Vector3(m - 26, .1, -20), .7, Color(.95, .95, .92), true); bateau(Vector3(m - 50, .1, 12), 2.2, Color(.2, .4, .6), true); pose("balise", Vector3(m - 12, -.5, -6), .4, 1.2, false)
func _camping() -> void:
	var b := _bord(0, 0).x; var zf := zone.position.y; var zb := zone.end.y
	semer(m_sapin(8, 1), 14, 13, 30, .8, 1.3, 4); semer(m_sapin(7, 2), 10, 12, 30, .8, 1.3, 4); semer(m_sapin(11, 3, "f_sapin", 40), 150, 32, 105, .9, 1.6, 6); herbes(360, 1, 22, 1.0, 1.9, .3); semer(Mod.maille("fougere_1"), 16, 7, 24, .9, 1.5, 1); fleurs(["fleur3_1", "celandine_0"], 14, 3, 18); rochers(["rocm_0", "rocm_3"], 3, 10, 28, .35, .7, 2); pose("souche", Vector3(b + 5.0, 0, zf - 1.5), .4, .9); pose("tronc", Vector3(-b - 6.5, .1, zf - 1), 1.9)
	var cs := [Color(.90, .45, .16), Color(.18, .48, .50), Color(.85, .70, .22), Color(.55, .24, .30), Color(.30, .50, .28)]
	for k in 5:
		var p := _bord([.5, 2.75, 3.6, -.35, 2.2][k], 4.6)
		if not pris(p.x, p.z, 1.8):
			tente(p, atan2(_c().x - p.x, _c().y - p.z), cs[k])
	caravane(Vector3(b + 7.5, 0, zb + 2), -1.0, Color(.86, .42, .2)); caravane(Vector3(-b - 8.5, 0, zb + 3), .9, Color(.2, .5, .52)); table_pn(Vector3(b + 3.6, 0, zb + 3.2), .4)
	# feu de camp
	var q := Vector3(-b - 3.6, 0, zb + 1.2)
	pose("foyer", q, 0, .8); pose("ukulele", q + Vector3(1.25, .43, 1.05), .6); pose("lanterne", Vector3(b + 3.5, .6, zb + 3.0), .4, .7); pose("chaise", q + Vector3(-1.5, 0, -.9), 1.0); pose("jerrycan", Vector3(b + 4.8, 0, zb + 1.2), .7)
	for k in 5: f.baton(q + Vector3(cos(k * 1.26) * .36, .02, sin(k * 1.26) * .36), q + Vector3(cos(k * 1.26) * -.04, .42, sin(k * 1.26) * -.04), .05, Color(.28, .18, .12), "ecorce", 7)
	for k in 3: f.cyl(q + Vector3(cos(k * 2 + .4) * 1.5, .2, sin(k * 2 + .4) * 1.5), .2, .2, .4, Color(.5, .36, .24), "ecorce", Basis.IDENTITY, 12); f.disque(q + Vector3(cos(k * 2 + .4) * 1.5, .402, sin(k * 2 + .4) * 1.5), .19, Color(.85, .68, .45), "fil", Basis.IDENTITY, 12)
	var p := CPUParticles3D.new(); var sm := SphereMesh.new(); sm.radius = .09; sm.height = .2; sm.radial_segments = 6; sm.rings = 3; var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.vertex_color_use_as_albedo = true; sm.material = mt; p.mesh = sm; p.amount = 26; p.lifetime = .8; p.position = q + Vector3(0, .15, 0); p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius = .16; p.direction = Vector3.UP; p.spread = 12; p.gravity = Vector3(0, .6, 0); p.initial_velocity_min = .5; p.initial_velocity_max = 1.1; var cu := Curve.new(); cu.add_point(Vector2(0, 1)); cu.add_point(Vector2(1, .05)); p.scale_amount_curve = cu; var g := Gradient.new(); g.colors = PackedColorArray([Color(1, .85, .3), Color(.9, .25, .05)]); p.color_ramp = g; add_child(p)
	var l := lueur(q + Vector3(0, .8, 0), Color(1, .55, .2), 1.6, 7); anim.append(func(tt: float, _d: float) -> void: l.light_energy = 1.5 + sin(tt * 11) * .2 + sin(tt * 17.3) * .2)
	for s: float in [-1.0, 1.0]: f.cyl(Vector3(s * (b + 2.6), 1.7, zf - 1), .05, .04, 3.4, Color(.45, .33, .22), "ecorce"); f.cyl(Vector3(s * (b + 2.6), 1.7, zb), .05, .04, 3.4, Color(.45, .33, .22), "ecorce"); guirlande(Vector3(s * (b + 2.6), 3.3, zf - 1), Vector3(s * (b + 2.6), 3.3, zb), 18)
	eau(Vector3(b + 75, .03, -30), 90, 120, Color(.16, .20, .24))
func _paris() -> void:
	var b := _bord(0, 0).x; var zf := zone.position.y; var zb := zone.end.y; var gr := Color(.90, .82, .68); var lz := maxf(couloir + 30, 95.0)
	for s: float in [-1.0, 1.0]: add_child(tapis("herbe", Color(.52, .66, .34), 0, Vector3(s * (b + 17.5), .012, -30), Color(0, 0, 0, 0), Vector2(16, 190)))
	if couloir == 0 and zone.size.x < 14: add_child(tapis("herbe", Color(.52, .66, .34), 0, Vector3(0, .012, zf - 48), Color(0, 0, 0, 0), Vector2(2 * b + 6, 78)))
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
			tr.append(Transform3D(Basis(Vector3.UP, k * 1.3).scaled(Vector3.ONE * (1 + .1 * (k % 3))), Vector3(s * (b + 11), 0, z)))
	multi(m_arbre(8, 2, "f_arbre", Color(1, 1, 1), 100, .85), tr)
	for s: float in [-1.0, 1.0]:
		for k in 8: immeuble(Vector3(s * (b + 34), 0, zb + 20 - k * 21), -s * PI / 2, 20, 4 + k % 2)
		for k in 4:
			if couloir == 0 or k < 2:
				reverbere(Vector3(s * (b + 2.1), 0, zb + 2 - k * 7))
				banc(Vector3(s * (b + 6.2), 0, zb - 1.5 - k * 7), -s * PI / 2)
	for k in 4: immeuble(Vector3(-33 + k * 22, 0, zb + 42), PI, 21, 4)
	semer(m_buisson("f_buis", .7, 1.0, 46), 10, 6, 24, .8, 1.1, 1.5)
	for s: float in [-1.0, 1.0]: haie(Vector3(s * (b + 9.2), 0, _c().y), PI / 2, zone.size.y + 6, .8, .6); pose("pot1", Vector3(s * (b + 1.6), 0, zf - .6), s, .9); pose("canon", Vector3(s * (b + 6.5), 0, zf - 3), PI + s * .3, .9) if false else null
	# kiosque
	f.pousse(Forme.pl(Vector3(-b - 5, 0, zb + 5), 2.4)); var v := Color(.10, .28, .20); f.tour([Vector2(1.2, 0), Vector2(1.2, 2.2), Vector2(1.6, 2.35), Vector2(1.6, 2.5), Vector2(.5, 3.1), Vector2(.35, 3.4), Vector2(0, 3.8)], Vector3.ZERO, v, "laque", 6); f.boite(Vector3(0, 1.4, 1.06), Vector3(1.0, 1.0, .06), Color(.95, .9, .75)); 
	for k in 6: f.boite(Vector3(-.33 + (k % 3) * .33, 1.62 - (k / 3) * .45, 1.1), Vector3(.26, .38, .02), [Color(.9, .3, .2), Color(.2, .4, .7), Color(.95, .8, .2), Color(1, 1, 1), Color(.3, .6, .4), Color(.7, .3, .6)][k])
	f.retire()
func _bretagne() -> void:
	var b := _bord(0, 0).x; var zf := zone.position.y; var zb := zone.end.y; var q := maxf(b + 7, 9.0) if couloir == 0 else 26.0
	eau(Vector3(-q - 200, .06, -100), 400, 900, Color(.10, .32, .38)); f.boite(Vector3(-q, .1, -80), Vector3(1.2, .4, 320), Color(.80, .77, .73), "gres")
	for k in 9: f.tour([Vector2(.16, 0), Vector2(.14, .4), Vector2(.22, .5), Vector2(.18, .62), Vector2(0, .66)], Vector3(-q, .3, zb + 4 - k * 5), Color(.16, .17, .18), "fonte", 12)
	var cs := [Color(.16, .36, .58), Color(.80, .24, .18), Color(.95, .80, .25), Color(.20, .50, .40), Color(.94, .94, .92)]
	for k in 6: bateau(Vector3(-q - 4 - (k % 3) * 4.6, .05, zb + 1 - k * 6.5), .3 * (k % 3 - 1) + PI * (k % 2), cs[k % 5], k % 3 == 1)
	for k in 5: maison(Vector3(b + 13 if couloir == 0 else 36.0, 0, zb + 5 - k * 11.5), -PI / 2, 10, 7, 5.3 if k % 2 else 3.4, Color(.86, .82, .76) if k % 3 else Color(.95, .94, .90), Color(.50, .54, .60), "moellon" if k % 3 else "crepi", false, cs[k % 4])
	maison(Vector3(-3, 0, zb + 15), PI, 11, 7, 5.4, Color(.95, .94, .9), Color(.50, .54, .60), "crepi", false, Color(.16, .36, .58))
	# phare
	var P := Vector3(-q - 34, -1, minf(zf - 40, -52)); var g := Forme.new()
	g.sphere(Vector3(0, -1, 0), 9, Color(.45, .43, .40), "pierre", 14, Vector3(1.3, .5, 1), Basis.IDENTITY, .14, 2)
	for k in 6: g.cyl(Vector3(0, 4.5 + k * 3.4, 0), 2.7 - k * .22, 2.7 - (k + 1) * .22, 3.4, Color(.86, .20, .16) if k % 2 else Color(.97, .96, .93), "crepi", Basis.IDENTITY, 18, false)
	g.cyl(Vector3(0, 23.4, 0), 2.1, 2.1, .3, Color(.2, .2, .22), "fonte", Basis.IDENTITY, 18); g.cyl(Vector3(0, 24.6, 0), 1.1, 1.1, 2.2, Color(1, .95, .7), "lum", Basis.IDENTITY, 12); g.cyl(Vector3(0, 26.4, 0), 1.5, .1, 1.5, Color(.8, .2, .16), "laque", Basis.IDENTITY, 12); g.anneau(Vector3(0, 24.4, 0), 2.0, .05, Color(.2, .2, .22), "fonte")
	var n := g.noeud(false); n.position = P; add_child(n); pose("voilier", Vector3(-q - 46, -1.6, zf - 34), 2.2, 1.1, false) if couloir == 0 else null; pose("balise", Vector3(-q - 17, -.4, zf - 9), 0, 1.3, false); pose("canon", Vector3(b + 2.4, 0, zf - 2.6), PI + .9, .9); pose("tonneau", Vector3(b + 2.3, 0, zb + .9), 0); pose("tonneau", Vector3(b + 3.1, 0, zb + 1.2), 1.0); pose("caisse", Vector3(b + 2.6, 0, zb - .4), .3, .9); pose("caisse", Vector3(b + 2.7, .42, zb - .35), .5, .85); pose("bouee", Vector3(-b - 1.6, .02, zb - 1), .3); herbes(60, 4, 14, .9, 1.4, 2.5, func(x: float, _z: float) -> bool: return x > b + 6)
	pass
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
	semer(m_sapin(7, 1, "f_sapin_neige"), 13, 11, 30, .7, 1.3, 3.5); semer(m_sapin(8, 2, "f_sapin_neige"), 11, 11, 30, .7, 1.2, 3.5); semer(m_sapin(11, 3, "f_sapin_neige", 40), 130, 34, 110, .8, 1.5, 6); rochers(["lune2", "lune4"], 5, 9, 30, .5, 1.3, 2)

	for k in 4:
		var p := [Vector3(b + 14, 0, zb - 2), Vector3(-b - 15, 0, zb + 3), Vector3(b + 19, 0, zf - 6), Vector3(3, 0, zb + 17)][k] as Vector3
		if pris(p.x, p.z, 4):
			continue
		maison(p, [-1.3, 1.2, -.9, PI][k], 8, 7, 4.6, Color(.78, .56, .40), Color(.55, .60, .68), "planches", true, Color(.70, .20, .16))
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
	var b := _bord(0, 0).x; var zf := zone.position.y; var zb := zone.end.y; var c := Color(.96, .78, .55); var g := Forme.new()
	for q: Array in [[-70, -170, 62], [45, -210, 84], [150, -150, 48], [-160, 60, 40]]:
		var e: float = q[2]; var n := 26; g.pousse(Forme.pl(Vector3(q[0], 0, q[1]), .3))
		for k in n: var w := e * (1 - float(k) / n); var h := e * .64 / n; g.boite(Vector3(0, (k + .5) * h, 0), Vector3(w * 2 * .5 + 1, h, w + 1), c.darkened(.03 * (k % 3)), "gres", Basis.IDENTITY, .5, 31)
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
	semer(m_palmier(6.5, 1), 6, 9, 28, .8, 1.2, 3); semer(m_palmier(7, 2), 5, 9, 28, .8, 1.2, 3); rochers(["roc2", "roc3"], 7, 9, 46, .3, .9, 1.5); semer(Mod.maille("aloes"), 7, 7, 26, .8, 1.3, 1.5); semer(Mod.maille("herbe2_4"), 50, 6, 28, .9, 1.7, 1, Callable(), false); pose("coffre", Vector3(b + 2.4, 0, zb - 1.6), -.9)
	for k in 4: # colonnes
		var p := Vector3((b + 4) * (1 if k % 2 else -1), 0, zb - 1 - (k / 2) * (zone.size.y - 2)); var h := 4.2 if k != 2 else 2.1; f.bloc(p + Vector3(0, .25, 0), Vector3(1.6, .5, 1.6), c, "pierre", .06); f.tour([Vector2(.55, .5), Vector2(.5, .8), Vector2(.46, h)], p, c, "pierre", 14); f.boite(p + Vector3(0, h * .55, 0), Vector3(.001, .001, .001), c)
		for y: float in [1.4, 1.75]: f.cyl(p + Vector3(0, y, 0), .52, .52, .12, [Color(.2, .45, .55), Color(.80, .30, .18)][int(y > 1.5)], "crepi", Basis.IDENTITY, 14)
		if k != 2: f.tour([Vector2(.46, h), Vector2(.8, h + .7), Vector2(.8, h + .8), Vector2(0, h + .8)], p, c.lightened(.05), "pierre", 14); f.bloc(p + Vector3(0, h + 1, 0), Vector3(1.3, .4, 1.3), c, "pierre", .05)
func _japon() -> void:
	var b := _bord(0, 0).x; var zf := zone.position.y; var zb := zone.end.y
	semer(m_arbre(6, 3, "f_cerisier", Color(1, 1, 1), 125, 1.15, Color(.55, .46, .42)), 7, 8, 24, .85, 1.15, 2.8); semer(m_arbre(5.5, 7, "f_cerisier", Color(1, .97, .98), 120, 1.2, Color(.55, .46, .42)), 6, 8, 24, .85, 1.15, 2.8); var vue := func(x: float, z: float) -> bool: return z > 0 or absf(x + z * -.27) > 13.0
	semer(m_arbre(8, 6, "f_cerisier", Color(1, .97, .98), 60, 1.1), 34, 28, 80, .9, 1.4, 5, vue); semer(m_arbre(9, 8, "f_arbre", Color(.9, .9, .85), 60), 46, 34, 95, .9, 1.5, 5, vue); semer(m_buisson("f_buis", .9, 1.0, 50), 14, 5, 22, .7, 1.3, 1.2); rochers(["rocs_0", "rocs_2", "rocs_6"], 4, 5, 20, .35, .8, 1); herbes(260, 1, 20, .9, 1.6, .3); semer(Mod.maille("fougere_2"), 12, 4, 16, .9, 1.4, .8)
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
		f.tour([Vector2(w * .40, 2.42), Vector2(w * .86, 2.62)], Vector3.ZERO, Color(.45, .16, .10), "bois", 4, Basis.IDENTITY, 1, true)
		f.tour([Vector2(w * .86, 2.62), Vector2(w * .87, 2.76), Vector2(w * .66, 2.86), Vector2(w * .48, 3.10), Vector2(w * .30, 3.55)], Vector3.ZERO, Color(.42, .46, .50), "ardoise", 4, Basis.IDENTITY, 1, true)
		for q in 4: var aa := TAU * q / 4; f.baton(Vector3(cos(aa) * w * .88, 2.86, sin(aa) * w * .88), Vector3(cos(aa) * w * .32, 3.6, sin(aa) * w * .32), .09, Color(.28, .31, .34), "uni", 6)
		f.cyl(Vector3(0, .12, 0), w * .52, w * .52, .12, Color(.45, .16, .10), "laque", Basis.IDENTITY, 4)
		f.retire()
		for s: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
			f.boite(Vector3(s.x * w * .31, y + 1.2, s.y * w * .31), Vector3(.25, 2.4, .25), r, "laque")
	f.cyl(Vector3(0, 17, 0), .12, .03, 3.5, Color(.8, .65, .3), "or"); f.retire()
	for k in 6: # lanternes de pierre
		var p := Vector3((b + 1.9) * (1 if k % 2 else -1), 0, zb - .8 - (k / 2) * zone.size.y * .42); var c := Color(.62, .62, .60); f.pousse(Forme.pl(p, .2)); f.cyl(Vector3(0, .08, 0), .3, .26, .16, c, "pierre", Basis.IDENTITY, 6); f.cyl(Vector3(0, .5, 0), .1, .09, .7, c, "pierre", Basis.IDENTITY, 8); f.cyl(Vector3(0, .9, 0), .14, .24, .12, c, "pierre", Basis.IDENTITY, 6); f.bloc(Vector3(0, 1.08, 0), Vector3(.2, .24, .2), Color(1, .86, .55), "lum"); f.cyl(Vector3(0, 1.28, 0), .36, .07, .2, c, "pierre", Basis.IDENTITY, 6); f.sphere(Vector3(0, 1.43, 0), .07, c, "pierre", 8); f.retire()
	eau(Vector3(-b - 16, .03, _c().y), 14, 24, Color(.24, .40, .42)); pose("lampion", Vector3(0, 3.0, zf - 7), 0, 1.0) if couloir == 0 else null; particules(110, Color(1, .78, .86), .35, Vector3(11, 1, 11), .045, .7, 5)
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
	var che: Array[Transform3D] = []
	for k in 8:
		var a := TAU * k / 8; che.append(Transform3D(Forme.rot(0, -a + PI / 2).scaled(Vector3.ONE * 5.6), Vector3(cos(a) * 3.2, .75 + .2 * sin(k * 2.0), sin(a) * 3.2)))
		g.cyl(Vector3(cos(a) * 3.2, 2.2, sin(a) * 3.2), .035, .035, 3.8, Color(.95, .8, .4), "or", Basis.IDENTITY, 6)
	var ma := g.noeud(false); ma.position = Vector3(b + 11, 0, zf + 1) if couloir == 0 else Vector3(17, 0, 5); add_child(ma); var mc := MultiMeshInstance3D.new(); mc.multimesh = MultiMesh.new(); mc.multimesh.transform_format = MultiMesh.TRANSFORM_3D; mc.multimesh.mesh = Mod.maille("cheval"); mc.multimesh.instance_count = 8
	for k in 8: mc.multimesh.set_instance_transform(k, che[k])
	ma.add_child(mc); anim.append(func(tt: float, _d: float) -> void: ma.rotation.y = -tt * .35)
	for k in 7: # stands
		var a: float = [2.7, 3.35, 2.1, 1.1, 1.65, 3.9, -.9][k]
		var p := _bord(a, 6.5)
		if pris(p.x, p.z, 2.2) or p.distance_to(ma.position) < 7:
			continue
		f.pousse(Forme.pl(p, atan2(_c().x - p.x, _c().y - p.z))); var c1 := [Color(.88, .24, .2), Color(.12, .45, .45), Color(.93, .66, .15)][k % 3] as Color; f.bloc(Vector3(0, .5, 1.1), Vector3(3.6, 1, .5), Color(.95, .88, .75), "bois"); f.boite(Vector3(0, 1.4, -1.2), Vector3(3.6, 2.8, .1), c1.darkened(.5), "bois")
		for s: float in [-1.75, 1.75]: f.boite(Vector3(s, 1.35, 1.2), Vector3(.1, 2.7, .1), Color(1, .95, .85), "bois"); f.boite(Vector3(s, 1.35, 0), Vector3(.06, 2.7, 2.4), c1.darkened(.35), "bois")
		for q in 8: var x := -2 + q * .5; f.quad(Vector3(x, 3.3, -1.3), Vector3(x + .5, 3.3, -1.3), Vector3(x + .5, 2.7, 1.7), Vector3(x, 2.7, 1.7), c1 if q % 2 else Color(1, .95, .85), "toile"); f.quad(Vector3(x, 2.7, 1.7), Vector3(x + .5, 2.7, 1.7), Vector3(x + .5, 2.35, 1.72), Vector3(x, 2.35, 1.72), c1 if q % 2 else Color(1, .95, .85), "toile"); f.sphere(Vector3(x + .25, 2.32, 1.74), .055, cols[q % 5], "lum", 6)
		for q in 5:
			var lo := Mod.noeud("canard" if (q + k) % 2 else "nain"); lo.transform = Forme.pl(p, atan2(_c().x - p.x, _c().y - p.z)) * Forme.pl(Vector3(-1.3 + q * .65, 1.62, -.9), 0.0, 1.4 if (q + k) % 2 else .72); add_child(lo); seuls.append(lo)
		f.bloc(Vector3(0, 1.58, -.9), Vector3(3.4, .06, .5), Color(.85, .68, .48), "bois")
		f.retire()
	for s: float in [-1.0, 1.0]:
		for z: float in [zf - 1.5, zb + 1]:
			f.cyl(Vector3(s * (b + 1.8), 2, z), .06, .05, 4, Color(.85, .22, .2), "laque")
	for s: float in [-1.0, 1.0]: guirlande(Vector3(s * (b + 1.8), 3.95, zf - 1.5), Vector3(s * (b + 1.8), 3.95, zb + 1), 22, cols)
	guirlande(Vector3(-b - 1.8, 3.95, zf - 1.5), Vector3(b + 1.8, 3.95, zf - 1.5), 18, cols); guirlande(Vector3(-b - 1.8, 3.95, zb + 1), Vector3(b + 1.8, 3.95, zb + 1), 18, cols)
	lueur(Vector3(_c().x, 4.2, zb - 1.5), Color(1, .82, .6), 1.6, 13); lueur(Vector3(_c().x, 4.2, maxf(zf + 2, zb - 12)), Color(1, .75, .65), 1.6, 13)
	semer(m_arbre(8, 1, "f_arbre", Color(.55, .58, .62), 60), 40, 45, 90, 1, 1.6, 8, Callable(), false); pose("baril2", Vector3(b + 2.6, 0, zf - 1), 0); pose("tonneau", Vector3(-b - 2.5, 0, zb - .5), 0); pose("caisse", Vector3(-b - 2.6, 0, zf - .4), .4)
func _lune() -> void:
	var b := _bord(0, 0).x; var zf := zone.position.y; var zb := zone.end.y; var gr := Color(.66, .66, .68)
	rochers(["lune1", "lune2", "lune3", "lune4"], 12, 5, 40, .15, 1.1, .8); rochers(["lune2", "lune4"], 18, 40, 120, 1.5, 6, 5)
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
	var H := 4.6; var a := piece.position; var e := piece.end; var b := Color(.42, .25, .15); _murs(H, Color(.62, .44, .32), Color(.86, .68, .58), "planches", "brique", Color(.90, .84, .74))
	var po := Forme.new()
	for k in int(piece.size.y / 2.6): po.bloc(Vector3((a.x + e.x) / 2, H - .12, a.y + 1.3 + k * 2.6), Vector3(piece.size.x, .22, .2), Color(.42, .29, .20), "bois")
	add_child(po.noeud(false))
	# comptoir côté droit au fond derrière le joueur
	var x := e.x - .55; var z0 := e.y - 5.4; f.bloc(Vector3(x - .8, .55, z0 + 2.5), Vector3(.5, 1.1, 4.6), b, "bois"); f.bloc(Vector3(x - .85, 1.13, z0 + 2.5), Vector3(.72, .07, 4.8), Color(.62, .38, .22), "vernis"); f.baton(Vector3(x - 1.13, .25, z0 + .2), Vector3(x - 1.13, .25, z0 + 4.8), .025, Color(.95, .75, .4), "or")
	for k in 4: pose("tabouret", Vector3(x - 1.65, 0, z0 + .8 + k * 1.15), k * 1.3, .95)
	pose("horloge", Vector3((a.x + e.x) / 2, 3.3, e.y - .04), PI, 1.5, false); pose("canape", Vector3(a.x + .62, 0, e.y - 4.6), PI / 2); pose("table_ronde", Vector3(a.x + 1.75, 0, e.y - 4.6), 0, .62); pose("fauteuil", Vector3(a.x + 1.5, 0, e.y - 6.4), .5, .85); pose("pot1", Vector3(a.x + .55, 0, e.y - 6.3), 0, 1.0); pose("pot2", Vector3(a.x + .6, 0, a.y + .6), 0, 1.2); pose("tonneau", Vector3(e.x - .6, 0, a.y + .6), 0); pose("tonneau", Vector3(e.x - 1.4, 0, a.y + .55), 1); pose("flechettes", Vector3(e.x - .03, 1.75, a.y + 2.4), -PI / 2, 1.0, false)
	for y in 3:
		f.bloc(Vector3(e.x - .16, 1.35 + y * .55, z0 + 2.5), Vector3(.3, .04, 4.4), Color(.55, .34, .2), "vernis")
		for k in 17:
			if (k + y) % 3 != 0: pose("bouteilles_%d" % ((k * 3 + y) % 4), Vector3(e.x - .16, 1.37 + y * .55, z0 + .5 + k * .25), k, 1.0, false); continue
			var bc := [Color(.12, .35, .16), Color(.55, .28, .08), Color(.85, .75, .4), Color(.45, .08, .1), Color(.8, .88, .9)][(k * 3 + y) % 5] as Color; f.tour([Vector2(.04, 0), Vector2(.042, .2), Vector2(.015, .27), Vector2(.015, .34)], Vector3(e.x - .16, 1.37 + y * .55, z0 + .5 + k * .25), bc, "laque", 8)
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
		pose(["cadre1", "cadre2", "cadre3"][k % 3], Vector3(p.x, 1.95, z), PI / 2 * -s, [1.7, 1.25, 1.35][k % 3], false)
	for k in maxi(2, int(piece.size.y / 6)): # suspensions
		var p := Vector3((a.x + e.x) / 2, H - 1.3, a.y + (k + .5) * piece.size.y / maxi(2, int(piece.size.y / 6)))
		pose("lampe", p - Vector3(0, .05, 0), 0, 1.0, false); f.disque(p + Vector3(0, .02, 0), .16, Color(1, .92, .74), "lum", Forme.rot(PI), 18)
		if k < 4:
			lueur(p - Vector3(0, .1, 0), Color(1, .86, .68), 1.5, 9)
	fanions(Vector3(a.x + .1, H - .5, a.y + .2), Vector3(e.x - .1, H - .5, a.y + .2), 18)
func _neon() -> void:
	var a := piece.position; var e := piece.end; var H := 5.0; var rose := Color(1, .22, .62); var cy := Color(.15, .92, 1); var ja := Color(1, .85, .2); var gr := piece.size.x > 24
	_murs(H, Color(.26, .18, .42), Color(.34, .26, .58), "planches", "crepi", Color(.22, .16, .36))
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
			f.boite(Vector3(0, .94, -.03), Vector3(.72, 1.86, .7), Color(.1, .08, .14), "plastique"); _ecran(f.T * Transform3D(Basis.IDENTITY, Vector3(0, 1.315, .327)), Vector2(.66, .47), ["basket", "flipper", "taupes", "fruits", "hockey", "fps", "bowling", "foot"][(k * 2 + int(s > 0)) % 8]); f.boite(Vector3(0, 1.75, .33), Vector3(.7, .2, .03), [ja, rose, cy][k % 3], "lum"); f.boite(Vector3(0, .93, .42), Vector3(.7, .05, .22), Color(.18, .16, .22), "plastique"); f.baton(Vector3(-.18, .95, .42), Vector3(-.18, 1.05, .42), .012, Color(.8, .8, .8), "chrome"); f.sphere(Vector3(-.18, 1.07, .42), .03, Color(1, .2, .2), "laque", 8)
			for q in 3: f.cyl(Vector3(.05 + q * .09, .965, .42), .025, .025, .02, [ja, cy, rose][q], "lum", Basis.IDENTITY, 8)
			f.retire()
	lueur(Vector3((a.x + e.x) / 2 - 2, 3.8, e.y - 4), rose, 1.2, 12); lueur(Vector3((a.x + e.x) / 2 + 2, 3.8, a.y + 4), cy, 1.2, 12)
	for k in 3: f.disque(Vector3((a.x + e.x) / 2, H - .04, a.y + (k + .5) * piece.size.y / 3), .5, Color(.9, .88, 1), "lum", Forme.rot(PI), 24)
