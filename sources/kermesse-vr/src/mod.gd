class_name Mod
## Objets photoscannés (Poly Haven, CC0), allégés pour le casque
static var idx := {}
static var mailles := {}
static var mats := {}
static func infos(n: String) -> Dictionary:
	if idx.is_empty(): idx = JSON.parse_string(FileAccess.get_file_as_string("res://mod/index.json"))
	return idx.get(n, {})
static func noms(pre: String) -> Array:
	infos(""); var l := []
	for k: String in idx:
		if k.begins_with(pre): l.append(k)
	return l
static func _mat(s: Dictionary) -> Material:
	var cle := JSON.stringify(s)
	if mats.has(cle): return mats[cle]
	var r: Material
	if s.a:
		var m := ShaderMaterial.new(); m.shader = load("res://src/feuille.gdshader"); m.set_shader_parameter("image", load("res://mod/" + s.tex)); m.set_shader_parameter("souple", .5); m.set_shader_parameter("taille", 700.0); r = m
	else:
		var m := StandardMaterial3D.new(); m.roughness = s.r; m.metallic = s.m; m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC; m.metallic_specular = .4
		if s.tex != "": m.albedo_texture = load("res://mod/" + s.tex)
		else: m.albedo_color = Color(s.c[0], s.c[1], s.c[2])
		if s.n != "": m.normal_enabled = true; m.normal_texture = load("res://mod/" + s.n)
		if s.orm != "":
			var o: Texture2D = load("res://mod/" + s.orm); m.roughness = 1.0; m.roughness_texture = o; m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN; m.metallic = .85 if s.m > 0 else 0.0
			if s.m > 0: m.metallic_texture = o; m.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
		r = m
	mats[cle] = r; return r
static func maille(n: String) -> ArrayMesh:
	if mailles.has(n): return mailles[n]
	var i := infos(n); var m := ArrayMesh.new()
	if i.is_empty(): push_error("modèle absent : " + n); return m
	var b := FileAccess.get_file_as_bytes("res://mod/" + n + ".bin"); var ns := b.decode_u32(0); var o := 4
	for k in ns:
		var nv := b.decode_u32(o); var ni := b.decode_u32(o + 4); o += 8; var a := []; a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = b.slice(o, o + nv * 12).to_vector3_array(); o += nv * 12; a[Mesh.ARRAY_NORMAL] = b.slice(o, o + nv * 12).to_vector3_array(); o += nv * 12
		a[Mesh.ARRAY_TEX_UV] = b.slice(o, o + nv * 8).to_vector2_array(); o += nv * 8; a[Mesh.ARRAY_INDEX] = b.slice(o, o + ni * 4).to_int32_array(); o += ni * 4
		var s: Dictionary = i.s[k]
		if s.n != "" and not s.a: var st := SurfaceTool.new(); st.create_from_arrays(a); st.generate_tangents(); a = st.commit_to_arrays()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); m.surface_set_material(k, _mat(s))
	mailles[n] = m; return m
## Copie un modèle (ou sa moitié basse) dans un autre maillage
static func greffe(m: ArrayMesh, n: String, t: Transform3D, moitie := false) -> void:
	var o := maille(n); var nb := t.basis.inverse().transposed()
	for k in o.get_surface_count():
		var a := o.surface_get_arrays(k); var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var N: PackedVector3Array = a[Mesh.ARRAY_NORMAL]; var U: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]; var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var tg := a[Mesh.ARRAY_TANGENT] != null
		if moitie:
			var v2 := PackedVector3Array(); var n2 := PackedVector3Array(); var u2 := PackedVector2Array(); var i2 := PackedInt32Array()
			for q in range(0, I.size(), 3):
				var p := []
				for z in 3:
					var i := I[q + z]; var j := I[q + (z + 1) % 3]; var yi := V[i].y; var yj := V[j].y
					if yi <= 0: p.append([V[i], N[i], U[i]])
					if (yi < 0 and yj > 0) or (yi > 0 and yj < 0): var w := yi / (yi - yj); p.append([V[i].lerp(V[j], w), N[i].lerp(N[j], w), U[i].lerp(U[j], w)])
				if p.size() < 3: continue
				var b := v2.size()
				for e: Array in p: v2.append(e[0]); n2.append(e[1]); u2.append(e[2])
				for z in p.size() - 2: i2.append(b); i2.append(b + z + 1); i2.append(b + z + 2)
			V = v2; N = n2; U = u2; I = i2
		for i in V.size(): V[i] = t * V[i]; N[i] = (nb * N[i]).normalized()
		var r := []; r.resize(Mesh.ARRAY_MAX); r[Mesh.ARRAY_VERTEX] = V; r[Mesh.ARRAY_NORMAL] = N; r[Mesh.ARRAY_TEX_UV] = U; r[Mesh.ARRAY_INDEX] = I
		if tg: var st := SurfaceTool.new(); st.create_from_arrays(r); st.generate_tangents(); r = st.commit_to_arrays()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, r); m.surface_set_material(m.get_surface_count() - 1, o.surface_get_material(k))
static func noeud(n: String, ombre := true) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = maille(n); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ombre else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return m
