class_name Mat
## Matières partagées. La couleur vient des sommets, le grain et le relief des textures.
static var cache := {}
static var tex := {}
# nom : [texture, répétition par mètre, rugosité, métal, relief]
const RIM := {"laque": .30, "plastique": .35, "tissu": .45, "maille": .5, "peau": .45, "caoutchouc": .3, "vernis": .2, "uni": .25, "cheveux": .4}
const D := {
	"uni": ["", 1.0, .62, 0.0, 0.0], "mat": ["", 1.0, .95, 0.0, 0.0], "laque": ["", 1.0, .18, 0.0, 0.0], "vitre": ["", 1.0, .04, .55, 0.0], "plastique": ["", 1.0, .35, 0.0, 0.0],
	"chrome": ["", 1.0, .10, .92, 0.0], "acier": ["", 1.0, .32, .85, 0.0], "fonte": ["uni", 3.0, .5, .6, .7], "or": ["", 1.0, .24, .9, 0.0],
	"herbe": ["herbe", .5, .95, 0.0, .9], "pre": ["pre", .4, .95, 0.0, .9], "sable": ["sable", .45, .97, 0.0, 1.0], "greve": ["greve", .4, .97, 0.0, 1.0], "gravier": ["gravier", .7, .95, 0.0, 1.0], "neige": ["neige", .3, .6, 0.0, 1.8],
	"bois": ["bois", 1.1, .62, 0.0, .9], "fil": ["fil", 1.2, .5, 0.0, .6], "vernis": ["fil", 1.2, .16, 0.0, .15], "parquet": ["parquet", .42, .17, 0.0, .35], "planches": ["planches", .5, .75, 0.0, 1.0], "planche2": ["planche2", .5, .8, 0.0, 1.0],
	"pierre": ["pierre", .5, .9, 0.0, 1.0], "moellon": ["moellon", .4, .9, 0.0, 1.0], "gres": ["gres", .35, .92, 0.0, 1.0], "pave": ["pave", .42, .7, 0.0, 1.0], "tuile": ["tuile", .4, .85, 0.0, 1.0], "ardoise": ["ardoise", .3, .6, 0.0, 1.0],
	"brique": ["brique", .42, .9, 0.0, 1.0], "feutre": ["feutre", 3.0, 1.0, 0.0, .7], "lune": ["lune", .12, 1.0, 0.0, .7], "damier": ["damier", .5, .15, 0.0, .4],
	"ecorce": ["ecorce", .8, .95, 0.0, 1.0], "palme": ["palme", .6, .95, 0.0, 1.0], "tissu": ["tissu", 3.0, .95, 0.0, .8], "crepi": ["uni", .45, .95, 0.0, 1.0], "caoutchouc": ["caoutchouc", 4.0, .8, 0.0, .8], "moquette": ["moquette", 1.0, 1.0, 0.0, 1.0], "lattes": ["lattes", .42, .16, 0.0, .25],
	"peau": ["", 1.0, .55, 0.0, 0.0], "oeil": ["", 1.0, .06, 0.0, 0.0], "cheveux": ["", 1.0, .55, 0.0, 0.0], "maille": ["tissu", 5.0, .92, 0.0, .55], "cuir": ["", 1.0, .5, 0.0, 0.0],
	"b_foot": ["t_foot", 1.0, .38, 0.0, 1.0], "b_basket": ["t_basket", 1.0, .75, 0.0, 1.0], "b_marbre": ["t_marbre", 1.0, .06, 0.0, 0.0], "b_fruits": ["t_fruits", 1.0, .30, 0.0, 1.0], "b_panneau": ["t_panneau", 1.0, .9, 0.0, 0.0],
	"b_plateau0": ["t_plateau0", 1.0, .12, 0.0, 0.0], "b_plateau1": ["t_plateau1", 1.0, .12, 0.0, 0.0], "b_plateau2": ["t_plateau2", 1.0, .12, 0.0, 0.0], "b_plateau3": ["t_plateau3", 1.0, .12, 0.0, 0.0]}
# teinte de sommet qui redonne la couleur de la photo d'origine
const VRAI := {"herbe": Color(0.58, 0.65, 0.30), "pre": Color(0.86, 0.79, 0.56), "sable": Color(0.84, 0.78, 0.71), "greve": Color(0.76, 0.67, 0.54), "gravier": Color(0.90, 0.88, 0.82), "neige": Color(0.94, 1.00, 1.00), "bois": Color(0.90, 0.71, 0.49), "fil": Color(0.81, 0.61, 0.47), "planches": Color(0.47, 0.40, 0.34), "parquet": Color(0.86, 0.66, 0.45), "pierre": Color(0.90, 0.84, 0.76), "moellon": Color(0.90, 0.81, 0.69), "gres": Color(0.90, 0.81, 0.69), "brique": Color(0.90, 0.62, 0.46), "tuile": Color(0.88, 0.48, 0.27), "ardoise": Color(0.67, 0.65, 0.62), "uni": Color(0.90, 0.86, 0.84), "feutre": Color(0.11, 0.55, 0.63), "tissu": Color(0.64, 0.75, 0.90), "ecorce": Color(0.72, 0.61, 0.48), "palme": Color(0.52, 0.45, 0.40), "lune": Color(0.73, 0.69, 0.63), "moquette": Color(0.90, 0.75, 0.57), "damier": Color(0.72, 0.66, 0.64), "pave": Color(0.87, 0.83, 0.77), "caoutchouc": Color(0.68, 0.36, 0.31), "planche2": Color(0.57, 0.45, 0.35), "lattes": Color(0.75, 0.56, 0.39)}
static func texture(n: String) -> Texture2D:
	if tex.has(n): return tex[n]
	var t: Texture2D = load("res://tex/" + n + (".png" if n.begins_with("f_") else ".jpg"))
	tex[n] = t; return t
static var _effets := {}
static func _effet(n: String) -> ShaderMaterial:
	if not _effets.has(n): var m := ShaderMaterial.new(); m.shader = load("res://src/%s.gdshader" % n); m.render_priority = 2; _effets[n] = m
	return _effets[n]
static func halo() -> ShaderMaterial: return _effet("halo")
static func rai() -> ShaderMaterial: return _effet("rai")
static func poussiere() -> ShaderMaterial: return _effet("poussiere")
static func relief(k: String) -> bool:
	return D.has(k) and D[k][0] != "" and D[k][4] > 0
static func de(k: String) -> Material:
	if cache.has(k): return cache[k]
	if k.begins_with("f_"):
		var fe := ShaderMaterial.new(); fe.shader = load("res://src/feuille.gdshader"); fe.set_shader_parameter("image", texture(k)); cache[k] = fe; return fe
	var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true
	if k.begins_with("lum"): # lumineux : lum, lum2…
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		if k.begins_with("lum_"): m.albedo_texture = texture(k.substr(4))
	elif k == "verre":
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.roughness = .05; m.metallic = .1; m.metallic_specular = .9
	elif k == "voile":
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.cull_mode = BaseMaterial3D.CULL_DISABLED
	elif k == "toile":
		m.roughness = .95; m.albedo_texture = texture("tissu"); m.uv1_scale = Vector3.ONE * 2.0; m.cull_mode = BaseMaterial3D.CULL_DISABLED
	elif k == "grille":
		m.albedo_texture = texture("grille"); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.uv1_scale = Vector3.ONE * .25
	else:
		var d: Array = D.get(k, D["uni"]); m.roughness = d[2]; m.metallic = d[3]; m.metallic_specular = .5 if d[2] < .6 else .25
		if k in RIM: m.rim_enabled = true; m.rim = RIM[k]; m.rim_tint = .55
		if d[0] != "":
			m.albedo_texture = texture(d[0]); m.uv1_scale = Vector3.ONE * d[1]; m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			if d[4] > 0: m.normal_enabled = true; m.normal_texture = texture(d[0] + "_n"); m.normal_scale = d[4]
			if ResourceLoader.exists("res://tex/" + d[0] + "_r.jpg"): var ru := texture(d[0] + "_r"); m.roughness = d[2] / .7; m.roughness_texture = ru; m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN; m.ao_enabled = true; m.ao_texture = ru; m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED; m.ao_light_affect = .35
	cache[k] = m; return m
static func couleur(c: Color, k := "uni", lum := 0.0) -> StandardMaterial3D:
	var cle := k + c.to_html() + str(lum)
	if cache.has(cle): return cache[cle]
	var m: StandardMaterial3D = de(k).duplicate(); m.vertex_color_use_as_albedo = false; m.albedo_color = c
	if lum > 0: m.emission_enabled = true; m.emission = c; m.emission_energy_multiplier = lum
	cache[cle] = m; return m
