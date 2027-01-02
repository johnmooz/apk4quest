class_name Forme
## Petit fabricant de maillages : on ajoute des volumes colorés, il sort un seul objet par matière.
const FIBRE := {"bois": 1, "fil": 1, "vernis": 1}
var S := {}
## Halos des parties lumineuses, dessinés avec l'objet (un seul appel de dessin en plus)
var H := [PackedVector3Array(), PackedColorArray(), PackedVector2Array(), PackedFloat32Array(), PackedInt32Array()]
static func quatre(l: Array, c: Vector3, s: Vector3, r: float, coul: Color, bas := false) -> void:
	var b: int = l[0].size()
	for k in 4:
		l[0].append(c); l[1].append(coul); l[2].append(Vector2(-1 if k == 0 or k == 3 else 1, (0.0 if bas else -1.0) if k < 2 else 1.0))
		for x: float in [s.x, s.y, s.z, r]: l[3].append(x)
	for k: int in [0, 1, 2, 0, 2, 3]: l[4].append(b + k)
static func lumineux(l: Array, m: ArrayMesh, mat: Material) -> void:
	if l[0].is_empty(): return
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = l[0]; a[Mesh.ARRAY_COLOR] = l[1]; a[Mesh.ARRAY_TEX_UV] = l[2]; a[Mesh.ARRAY_CUSTOM0] = l[3]; a[Mesh.ARRAY_INDEX] = l[4]
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); m.surface_set_material(m.get_surface_count() - 1, mat)
func halo(c: Vector3, r: float, coul: Color, demi := Vector3.ZERO) -> void:
	var e := T.basis.get_scale().x; quatre(H, T * c, T.basis * demi, (r * 2.6 + .05) * e, coul)
var T := Transform3D.IDENTITY
var pile: Array[Transform3D] = []

func _s(mat: String) -> Array:
	if not S.has(mat): S[mat] = [PackedVector3Array(), PackedVector3Array(), PackedColorArray(), PackedVector2Array(), PackedInt32Array()]
	return S[mat]
func pousse(t: Transform3D) -> void:
	pile.append(T); T = T * t
func retire() -> void:
	T = pile.pop_back()
static func pl(p: Vector3, yaw := 0.0, ech := 1.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * ech), p)
static func rot(x := 0.0, y := 0.0, z := 0.0) -> Basis:
	return Basis.from_euler(Vector3(x, y, z))

func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, coul: Color, mat := "uni", uv := 1.0, ombre := 1.0) -> void:
	# a b c d dans le sens horaire vu de face
	var s := _s(mat); var V: PackedVector3Array = s[0]; var i := V.size()
	var nl := (c - a).cross(b - a)
	if nl.length_squared() < 1e-14: nl = (d - a).cross(c - a)
	var dec := Vector2(fposmod(T.origin.x * .37 + T.origin.y * 1.7, 7.0), fposmod(T.origin.z * .71 + T.origin.y * .9, 7.0)) if not pile.is_empty() else Vector2.ZERO
	var U := [_uv(a, nl), _uv(b, nl), _uv(c, nl), _uv(d, nl)]
	if FIBRE.has(mat) and absf(U[2].x - U[0].x) > absf(U[2].y - U[0].y) * 1.05:
		for k in 4: U[k] = Vector2(U[k].y, U[k].x)
	a = T * a; b = T * b; c = T * c; d = T * d
	var n := (c - a).cross(b - a)
	if n.length_squared() < 1e-14: n = (d - a).cross(c - a)
	n = n.normalized()
	s[0].append(a); s[0].append(b); s[0].append(c); s[0].append(d)
	var c2 := Color(coul.r * ombre, coul.g * ombre, coul.b * ombre, coul.a)
	for k in 4: s[1].append(n)
	s[2].append(coul); s[2].append(coul); s[2].append(c2); s[2].append(c2)
	for k in 4: s[3].append(U[k] * uv + dec)
	for k: int in [0, 1, 2, 0, 2, 3]: s[4].append(i + k)
static func _uv(p: Vector3, n: Vector3) -> Vector2:
	var q := n.abs()
	if q.y >= q.x and q.y >= q.z: return Vector2(p.x, p.z)
	return Vector2(p.z, -p.y) if q.x > q.z else Vector2(p.x, -p.y)
func tri(a: Vector3, b: Vector3, c: Vector3, coul: Color, mat := "uni") -> void:
	var s := _s(mat); var i: int = s[0].size()
	a = T * a; b = T * b; c = T * c
	var n := (c - a).cross(b - a).normalized()
	for p: Vector3 in [a, b, c]:
		s[0].append(p); s[1].append(n); s[2].append(coul); s[3].append(_uv(p, n)); s[4].append(s[0].size() - 1)

func boite(c: Vector3, t: Vector3, coul: Color, mat := "uni", b := Basis.IDENTITY, uv := 1.0, faces := 63) -> void:
	if mat == "lum":
		var g := maxf(t.x, maxf(t.y, t.z)); var m := t.x + t.y + t.z - g - minf(t.x, minf(t.y, t.z))
		if m > .012 and m < .35: halo(c, m * .5 + .02, coul, b * (Vector3.RIGHT if g == t.x else Vector3.UP if g == t.y else Vector3.BACK) * (g - m) * .5)
	pousse(Transform3D(b, c)); var h := t * .5
	var p := [Vector3(-h.x, -h.y, h.z), Vector3(h.x, -h.y, h.z), Vector3(h.x, h.y, h.z), Vector3(-h.x, h.y, h.z), Vector3(-h.x, -h.y, -h.z), Vector3(h.x, -h.y, -h.z), Vector3(h.x, h.y, -h.z), Vector3(-h.x, h.y, -h.z)]
	if faces & 1: quad(p[3], p[2], p[1], p[0], coul, mat, uv)
	if faces & 2: quad(p[6], p[7], p[4], p[5], coul, mat, uv)
	if faces & 4: quad(p[2], p[6], p[5], p[1], coul, mat, uv)
	if faces & 8: quad(p[7], p[3], p[0], p[4], coul, mat, uv)
	if faces & 16: quad(p[7], p[6], p[2], p[3], coul, mat, uv)
	if faces & 32: quad(p[0], p[1], p[5], p[4], coul, mat, uv)
	retire()
## Boîte à arêtes adoucies : un chanfrein qui accroche la lumière
func bloc(c: Vector3, t: Vector3, coul: Color, mat := "uni", ch := 0.012, b := Basis.IDENTITY, uv := 1.0) -> void:
	pousse(Transform3D(b, c)); var h := t * .5; ch = min(ch, min(h.x, min(h.y, h.z)) * .9); var k := h - Vector3.ONE * ch
	var cl := coul.lightened(.12)
	for s: float in [-1.0, 1.0]:
		quad(Vector3(s * h.x, k.y, s * k.z), Vector3(s * h.x, k.y, -s * k.z), Vector3(s * h.x, -k.y, -s * k.z), Vector3(s * h.x, -k.y, s * k.z), coul, mat, uv)
		quad(Vector3(-s * k.x, k.y, s * h.z), Vector3(s * k.x, k.y, s * h.z), Vector3(s * k.x, -k.y, s * h.z), Vector3(-s * k.x, -k.y, s * h.z), coul, mat, uv)
		quad(Vector3(-k.x, s * h.y, -s * k.z), Vector3(k.x, s * h.y, -s * k.z), Vector3(k.x, s * h.y, s * k.z), Vector3(-k.x, s * h.y, s * k.z), coul, mat, uv)
		for r: float in [-1.0, 1.0]:
			var a := [Vector3(-k.x, s * h.y, r * k.z), Vector3(k.x, s * h.y, r * k.z), Vector3(k.x, s * k.y, r * h.z), Vector3(-k.x, s * k.y, r * h.z)]
			_qs(a, s * r > 0, cl, mat, uv)
			a = [Vector3(r * k.x, s * h.y, k.z), Vector3(r * k.x, s * h.y, -k.z), Vector3(r * h.x, s * k.y, -k.z), Vector3(r * h.x, s * k.y, k.z)]
			_qs(a, s * r > 0, cl, mat, uv)
			a = [Vector3(s * h.x, k.y, r * k.z), Vector3(s * k.x, k.y, r * h.z), Vector3(s * k.x, -k.y, r * h.z), Vector3(s * h.x, -k.y, r * k.z)]
			_qs(a, s * r < 0, cl, mat, uv)
	retire()
func _qs(a: Array, sens: bool, coul: Color, mat: String, uv: float) -> void:
	if sens: quad(a[0], a[1], a[2], a[3], coul, mat, uv)
	else: quad(a[3], a[2], a[1], a[0], coul, mat, uv)

## Solide de révolution autour de Y. profil : (rayon, hauteur) de bas en haut
func tour(profil: Array, c: Vector3, coul: Variant, mat := "uni", seg := 16, b := Basis.IDENTITY, uvx := 1.0, dur := false) -> void:
	pousse(Transform3D(b, c)); var s := _s(mat); var m := profil.size()
	var ns: Array[Vector2] = []
	for i in m:
		var d1: Vector2 = profil[i] - profil[max(i - 1, 0)]; var d2: Vector2 = profil[min(i + 1, m - 1)] - profil[i]
		var d := d1.normalized() + d2.normalized()
		if d.length() < .01:
			d = d2 if d2.length() > 0 else d1
		ns.append(Vector2(d.y, -d.x).normalized())
	var bn := T.basis.orthonormalized(); var lon := 0.0
	for i in m - 1:
		var p1: Vector2 = profil[i]
		var p2: Vector2 = profil[i + 1]
		if p1.is_equal_approx(p2):
			continue
		var q := (p2 - p1).normalized(); var nf := Vector2(q.y, -q.x)
		var n1: Vector2 = nf if dur or ns[i].dot(nf) < .75 else ns[i]; var n2: Vector2 = nf if dur or ns[i + 1].dot(nf) < .75 else ns[i + 1]
		var base: int = s[0].size(); var l2 := lon + p1.distance_to(p2)
		var c1: Color = coul[i] if coul is Array else coul; var c2: Color = coul[min(i + 1, coul.size() - 1)] if coul is Array and not dur else c1
		for k in seg + 1:
			var a := TAU * k / seg; var ca := cos(a); var sa := sin(a)
			s[0].append(T * Vector3(p1.x * ca, p1.y, p1.x * sa)); s[0].append(T * Vector3(p2.x * ca, p2.y, p2.x * sa))
			s[1].append(bn * Vector3(n1.x * ca, n1.y, n1.x * sa)); s[1].append(bn * Vector3(n2.x * ca, n2.y, n2.x * sa))
			s[2].append(c1); s[2].append(c2)
			var u: float = float(k) / seg * uvx * maxf(1.0, roundf(TAU * maxf(p1.x, p2.x))); s[3].append(Vector2(u, -lon)); s[3].append(Vector2(u, -l2))
			if k < seg:
				var o := base + k * 2
				for z: int in [0, 3, 1, 0, 2, 3]: s[4].append(o + z)
		lon = l2
	retire()
func cyl(c: Vector3, rb: float, rh: float, h: float, coul: Color, mat := "uni", b := Basis.IDENTITY, seg := 14, bouts := true) -> void:
	var p := [Vector2(rb, -h * .5), Vector2(rh, h * .5)]
	if bouts: p = [Vector2(0, -h * .5)] + p + [Vector2(0, h * .5)]
	tour(p, c, coul, mat, seg, b, 1.0, bouts)
func baton(a: Vector3, z: Vector3, r: float, coul: Color, mat := "uni", seg := 8, r2 := -1.0) -> void:
	if mat == "lum" and r >= .012: halo((a + z) * .5, r + .03, coul, (z - a) * .5)
	var d := z - a
	var l := d.length()
	if l < 1e-5:
		return
	cyl((a + z) * .5, r, r if r2 < 0 else r2, l, coul, mat, vers(d / l), seg)
static func vers(y: Vector3) -> Basis:
	var x := y.cross(Vector3.BACK if absf(y.z) < .9 else Vector3.RIGHT).normalized()
	return Basis(x, y, x.cross(y))
func sphere(c: Vector3, r: float, coul: Color, mat := "uni", seg := 14, ech := Vector3.ONE, b := Basis.IDENTITY, bosse := 0.0, graine := 0.0) -> void:
	if mat == "lum" and r >= .022: halo(c, r, coul)
	pousse(Transform3D(b * Basis.from_scale(ech), c)); var s := _s(mat); var base: int = s[0].size(); var an := maxi(4, seg / 2)
	var inv := T.basis.inverse().transposed()
	for j in an + 1:
		var f := PI * j / an
		for i in seg + 1:
			var a := TAU * i / seg; var n := Vector3(sin(f) * cos(a), cos(f), sin(f) * sin(a)); var q := r
			var o := 1.0
			if bosse > 0:
				var w := sin(n.x * 5.1 + graine) * sin(n.y * 4.3 + graine * 1.7) + sin(n.z * 6.2 + graine * 2.3) * .7 + sin(n.x * 11 + n.y * 9 + graine) * .35
				q *= 1 + w * bosse; o = clampf(.80 + n.y * .20 + w * bosse * 1.1, .45, 1.15)
			s[0].append(T * (n * q)); s[1].append((inv * n).normalized()); s[2].append(Color(coul.r * o, coul.g * o, coul.b * o, coul.a)); s[3].append(Vector2(float(i) / seg * max(1.0, round(TAU * r)), f * r))
			if i < seg and j < an:
				var k: int = base + j * (seg + 1) + i
				for z: int in [k, k + seg + 2, k + 1, k, k + seg + 1, k + seg + 2]: s[4].append(z)
	retire()
## Boule habillée d'une image panoramique (ballons, boules de bowling)
func globe(c: Vector3, r: float, coul: Color, mat: String, seg := 28, b := Basis.IDENTITY) -> void:
	var n0: int = _s(mat)[0].size(); sphere(c, r, coul, mat, seg, Vector3.ONE, b); var s := _s(mat); var an := maxi(4, seg / 2)
	for j in an + 1:
		for i in seg + 1: s[3][n0 + j * (seg + 1) + i] = Vector2(float(i) / seg, float(j) / an)
## Image plaquée sur un rectangle a b c d (haut gauche, haut droit, bas droit, bas gauche)
func image(a: Vector3, b: Vector3, c: Vector3, d: Vector3, mat: String, uv := Rect2(0, 0, 1, 1), coul := Color(1, 1, 1)) -> void:
	quad(a, b, c, d, coul, mat); var s := _s(mat); var n: int = s[3].size(); s[3][n - 4] = uv.position; s[3][n - 3] = uv.position + Vector2(uv.size.x, 0); s[3][n - 2] = uv.end; s[3][n - 1] = uv.position + Vector2(0, uv.size.y)
## Rondelle avec image (chair d'un fruit coupé), face vers +Y
func rondelle(c: Vector3, r: float, mat: String, uv: Rect2, seg := 28) -> void:
	var s := _s(mat); var b: int = s[0].size(); var bn := T.basis.orthonormalized()
	for k in seg + 1:
		var a := TAU * k / seg; var o := Vector3(cos(a), 0, sin(a)) if k < seg else Vector3.RIGHT
		s[0].append(T * (c + o * r)); s[1].append(bn * Vector3.UP); s[2].append(Color(1, 1, 1)); s[3].append(uv.get_center() + Vector2(o.x, o.z) * uv.size * .494)
	s[0].append(T * c); s[1].append(bn * Vector3.UP); s[2].append(Color(1, 1, 1)); s[3].append(uv.get_center())
	for k in seg: s[4].append(b + seg + 1); s[4].append(b + k); s[4].append(b + k + 1)
func anneau(c: Vector3, R: float, r: float, coul: Color, mat := "uni", b := Basis.IDENTITY, seg := 24, sr := 8, arc := TAU) -> void:
	if mat == "lum" and r >= .010:
		for k in 8: var a0 := arc * k / 8; var a1 := arc * (k + 1) / 8; var p0 := c + b * Vector3(cos(a0), 0, sin(a0)) * R; var p1 := c + b * Vector3(cos(a1), 0, sin(a1)) * R; halo((p0 + p1) * .5, r + .02, coul, (p1 - p0) * .5)
	pousse(Transform3D(b, c)); var s := _s(mat); var base: int = s[0].size(); var bn := T.basis.orthonormalized()
	for i in seg + 1:
		var a := arc * i / seg; var e := Vector3(cos(a), 0, sin(a))
		for j in sr + 1:
			var f := TAU * j / sr; var n := e * cos(f) + Vector3.UP * sin(f)
			s[0].append(T * (e * R + n * r)); s[1].append(bn * n); s[2].append(coul); s[3].append(Vector2(a * R, f * r))
			if i < seg and j < sr:
				var k: int = base + i * (sr + 1) + j
				for z: int in [k, k + sr + 2, k + 1, k, k + sr + 1, k + sr + 2]: s[4].append(z)
	retire()
func disque(c: Vector3, r: float, coul: Color, mat := "uni", b := Basis.IDENTITY, seg := 28, r0 := 0.0) -> void:
	if mat == "lum" and r0 == 0.0 and r >= .1: halo(c, r * .6, coul)
	tour([Vector2(r, 0), Vector2(r0, 0)], c, coul, mat, seg, b, 1.0, true)
## Carte de feuillage : rameau photographié posé sur deux facettes légèrement pliées. centre = cœur du houppier (pour un éclairage doux)
func carte(p: Vector3, axe: Vector3, w: Vector3, l: float, larg: float, mat: String, uv: Rect2, c: Color, centre: Vector3, pli := .18, souplesse := .5) -> void:
	var s := _s(mat); var base: int = s[0].size(); var n := axe.cross(w).normalized(); var bn := T.basis.orthonormalized()
	for j in 3:
		var u := j * .5; var q := p + axe * l * u + n * l * pli * (u * u - u * .3)
		for k in 2:
			var a := q + w * larg * (k - .5); s[0].append(T * a); var o := (a - centre).normalized().lerp(Vector3.UP, .25).normalized(); s[1].append(bn * o); s[2].append(Color(c.r, c.g, c.b, 1 - souplesse * u)); s[3].append(Vector2(uv.position.x + uv.size.x * k, uv.end.y - uv.size.y * u))
	for j in 2:
		for z: int in [0, 1, 3, 0, 3, 2]: s[4].append(base + j * 2 + z)
## Contour plat (dans le plan XY) extrudé en Z
func plaque(pts: PackedVector2Array, ep: float, c: Vector3, coul: Color, mat := "uni", b := Basis.IDENTITY, cote := Color(0, 0, 0, 0)) -> void:
	if Geometry2D.is_polygon_clockwise(pts): pts = pts.duplicate(); pts.reverse()
	pousse(Transform3D(b, c)); var ix := Geometry2D.triangulate_polygon(pts); var e := ep * .5; var cc := coul if cote.a == 0 else cote
	for i in range(0, ix.size(), 3):
		var p: Array[Vector2] = [pts[ix[i]], pts[ix[i + 1]], pts[ix[i + 2]]]
		if (p[1] - p[0]).cross(p[2] - p[0]) > 0: p.reverse()
		tri(Vector3(p[0].x, p[0].y, e), Vector3(p[1].x, p[1].y, e), Vector3(p[2].x, p[2].y, e), coul, mat)
		tri(Vector3(p[2].x, p[2].y, -e), Vector3(p[1].x, p[1].y, -e), Vector3(p[0].x, p[0].y, -e), coul, mat)
	for i in pts.size():
		var a := pts[i]; var z := pts[(i + 1) % pts.size()]
		quad(Vector3(z.x, z.y, e), Vector3(z.x, z.y, -e), Vector3(a.x, a.y, -e), Vector3(a.x, a.y, e), cc, mat)
	retire()
func maillage() -> ArrayMesh:
	var m := ArrayMesh.new()
	for k: String in S:
		var s: Array = S[k]
		if s[0].is_empty():
			continue
		var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = s[0]; a[Mesh.ARRAY_NORMAL] = s[1]; a[Mesh.ARRAY_COLOR] = s[2]; a[Mesh.ARRAY_TEX_UV] = s[3]; a[Mesh.ARRAY_INDEX] = s[4]
		if Mat.relief(k):
			var st := SurfaceTool.new(); st.create_from_arrays(a); st.generate_tangents(); a = st.commit_to_arrays()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); m.surface_set_material(m.get_surface_count() - 1, Mat.de(k))
	lumineux(H, m, Mat.halo())
	for q: Array in greffes: Mod.greffe(m, q[0], T0 * q[1], q[2])
	return m
## Volume sculpté du personnage : masques U et V de l'image servent à mélanger trois couleurs
func sculpte(nom: String, mat: String, c0: Color, c1 := Color(0, 0, 0, 0), c2 := Color(0, 0, 0, 0)) -> void:
	var a := Mod.maille(nom).surface_get_arrays(0); var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var N: PackedVector3Array = a[Mesh.ARRAY_NORMAL]; var U: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]; var s := _s(mat); var b: int = s[0].size(); var bn := T.basis.orthonormalized()
	for i in V.size():
		var c := c0
		if c1.a > 0: c = c.lerp(c1, U[i].x)
		if c2.a > 0: c = c.lerp(c2, U[i].y)
		s[0].append(T * V[i]); s[1].append(bn * N[i]); s[2].append(c); var n := N[i].abs(); s[3].append(Vector2(V[i].x, -V[i].y) if n.z > n.x else Vector2(V[i].z, -V[i].y))
	for i: int in a[Mesh.ARRAY_INDEX]: s[4].append(b + i)
## Ajoute un modèle photoscanné au maillage
var greffes: Array = []
const T0 := Transform3D.IDENTITY
func modele(nom: String, t := Transform3D.IDENTITY, moitie := false) -> void: greffes.append([nom, T * t, moitie])
func noeud(ombre := true) -> MeshInstance3D:
	var n := MeshInstance3D.new(); n.mesh = maillage()
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ombre else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n
