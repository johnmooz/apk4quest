class_name Mat
## Matières partagées. La couleur vient des sommets, le grain et le relief des textures.
static var cache := {}
static var tex := {}
# nom : [texture, répétition par mètre, rugosité, métal, relief]
const D := {
	"uni": ["", 1.0, .62, 0.0, 0.0], "mat": ["", 1.0, .95, 0.0, 0.0], "laque": ["", 1.0, .18, 0.0, 0.0], "plastique": ["", 1.0, .35, 0.0, 0.0],
	"chrome": ["", 1.0, .16, .72, 0.0], "acier": ["", 1.0, .34, .6, 0.0], "fonte": ["uni", 3.0, .55, .45, .6], "or": ["", 1.0, .26, .65, 0.0],
	"herbe": ["herbe", .55, .95, 0.0, .8], "sable": ["sable", .4, .97, 0.0, .8], "gravier": ["gravier", 1.1, .95, 0.0, 1.0], "neige": ["neige", .3, .75, 0.0, .8],
	"bois": ["bois", 1.4, .7, 0.0, .8], "fil": ["fil", 1.6, .55, 0.0, .5], "vernis": ["fil", 1.6, .16, 0.0, .15], "parquet": ["parquet", 1.0, .14, 0.0, .12], "pierre": ["pierre", .55, .9, 0.0, 1.0],
	"brique": ["brique", .75, .9, 0.0, 1.0], "feutre": ["feutre", 3.0, 1.0, 0.0, .5], "feuille": ["feuille", .8, .9, 0.0, .9], "lune": ["lune", .16, 1.0, 0.0, 1.2], "damier": ["damier", .5, .3, 0.0, .2],
	"ecorce": ["ecorce", 1.0, .95, 0.0, 1.0], "tissu": ["feutre", 2.0, .95, 0.0, .8], "crepi": ["uni", .6, .95, 0.0, 1.0], "caoutchouc": ["uni", 6.0, .85, 0.0, .9], "moquette": ["feutre", 1.0, 1.0, 0.0, 1.0]}
static func texture(n: String, mip := true) -> Texture2D:
	if tex.has(n): return tex[n]
	var t: Texture2D = load("res://tex/" + n + ".jpg")
	if mip and t:
		var i := t.get_image()
		if i.is_compressed():
			i.decompress()
		i.generate_mipmaps(); t = ImageTexture.create_from_image(i)
	tex[n] = t; return t
static func relief(k: String) -> bool:
	return D.has(k) and D[k][0] != "" and D[k][4] > 0
static func de(k: String) -> Material:
	if cache.has(k): return cache[k]
	var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true
	if k.begins_with("lum"): # lumineux : lum, lum2…
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	elif k == "verre":
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.roughness = .05; m.metallic = .1; m.metallic_specular = .9
	elif k == "voile":
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.cull_mode = BaseMaterial3D.CULL_DISABLED
	elif k == "toile":
		m.roughness = .95; m.cull_mode = BaseMaterial3D.CULL_DISABLED
	elif k == "grille":
		m.albedo_texture = texture("grille"); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.uv1_scale = Vector3.ONE * .25
	else:
		var d: Array = D.get(k, D["uni"]); m.roughness = d[2]; m.metallic = d[3]; m.metallic_specular = .5 if d[2] < .6 else .25
		if d[0] != "":
			m.albedo_texture = texture(d[0]); m.uv1_scale = Vector3.ONE * d[1]; m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			if d[4] > 0: m.normal_enabled = true; m.normal_texture = texture(d[0] + "_n"); m.normal_scale = d[4]
	cache[k] = m; return m
static func couleur(c: Color, k := "uni", lum := 0.0) -> StandardMaterial3D:
	var cle := k + c.to_html() + str(lum)
	if cache.has(cle): return cache[cle]
	var m: StandardMaterial3D = de(k).duplicate(); m.vertex_color_use_as_albedo = false; m.albedo_color = c
	if lum > 0: m.emission_enabled = true; m.emission = c; m.emission_energy_multiplier = lum
	cache[cle] = m; return m
