class_name JeuApproche extends JeuTours
## Le plus près de la cible gagne : pétanque, palet breton, palet au bord
var lots: Array = []; var lances: Array = []; var pts: Array = []; var manche := 0; var premier := 0; var but := 13; var nb := 3; var max_m := 0; var mk: Label3D; var rond: MeshInstance3D; var corr := {}; var rec := ""
func cree(_i: int, _k: int) -> RigidBody3D: return null
func cible_p() -> Vector3: return Vector3.ZERO
func dist(b: RigidBody3D) -> float: var d := b.global_position - cible_p(); return Vector2(d.x, d.z).length()
func valide(_b: RigidBody3D) -> bool: return true
func pose_cible(_r: RandomNumberGenerator) -> void: pass
func garage(i: int, k: int) -> Transform3D: return Transform3D(Basis.IDENTITY, Vector3(zone().end.x - .35 - k * .13, .05, zone().end.y - .4 - i * .16))
func monte_lots() -> void:
	for i in n():
		lots.append([]); lances.append(0); pts.append(0)
		for k in nb: var b := piece(cree(i, k)); lots[i].append(b); b.set_meta("de", i)
	mk = Label3D.new(); mk.font = app.f_gras; mk.font_size = 60; mk.outline_size = 18; mk.pixel_size = .0022; mk.billboard = BaseMaterial3D.BILLBOARD_ENABLED; mk.modulate = Color(1, .85, .35); mk.outline_modulate = Color(.05, .15, .15); add_child(mk); mk.visible = false
	var f := Forme.new(); f.anneau(Vector3.ZERO, 1, .035, Color(1, .75, .2), "lum", Basis.IDENTITY, 28, 5); rond = f.noeud(false); add_child(rond); rond.visible = false
func demarre() -> void: nouvelle()
func nouvelle() -> void:
	manche += 1; var r := RandomNumberGenerator.new(); r.seed = graine + manche * 77; pose_cible(r); mk.visible = false; rond.visible = false
	for i in n():
		lances[i] = 0
		for k in nb: pose(lots[i][k], garage(i, k)); lots[i][k].visible = true
	affiche(); var p := premier; attend(.6 if manche == 1 else .2, func() -> void: commence(p))
func projectile(i: int) -> RigidBody3D: return lots[i][lances[i]] if lances[i] < nb else null
func _lache(d: Dictionary) -> void: super(d); lances[courant] += 1
func recu(de: int, ty: String, d: Variant) -> void:
	if ty == "la" and courant >= 0: lances[courant] += 1
	super(de, ty, d)
func physique() -> Array:
	var l := []
	for i in n():
		for k in lances[i] + (1 if i == courant and ph != "vol" else 0):
			if k < nb:
				l.append(lots[i][k])
	return l
func joues(i: int) -> Array:
	var l := []
	for k in lances[i]:
		if valide(lots[i][k]):
			l.append(dist(lots[i][k]))
	l.sort(); return l
func applique(_d: Dictionary) -> void:
	if ph == "": return
	ph = "calme"; var best := 1e9; var bb: RigidBody3D; var bi := -1
	for i in n():
		for k in lances[i]:
			var b: RigidBody3D = lots[i][k]
			if valide(b) and dist(b) < best:
				best = dist(b)
				bb = b
				bi = i
	if j[courant].ordi: var b: RigidBody3D = lots[courant][lances[courant] - 1]; apprend(courant, b)
	if bb: mk.visible = true; mk.position = bb.global_position + Vector3(0, .22, 0); mk.text = "%s : %d cm" % [j[bi].nom, roundi(best * 100)]; rond.visible = true; rond.position = bb.global_position; rond.scale = Vector3.ONE * (.09 if id != "petanque" else .08)
	affiche(); var reste := []
	for i in n():
		if lances[i] < nb:
			reste.append(i)
	if reste.is_empty(): attend(1.6, compte_manche); return
	var ch := -1; var pire := -1.0
	for q in n():
		var i := (premier + q) % n()
		if lances[i] == 0 and i in reste: ch = i; break
	if ch < 0:
		for i: int in reste:
			var l := joues(i); var dd: float = l[0] if l.size() else 1e6
			if dd > pire: pire = dd; ch = i
	attend(1.1, func() -> void: commence(ch))
func apprend(_i: int, _b: RigidBody3D) -> void: pass
func compte_manche() -> void:
	if n() == 1:
		var s := 0
		for d: float in joues(0):
			s += 10 if d < .1 else 6 if d < .25 else 4 if d < .5 else 2 if d < 1 else 1
		pts[0] += s; dit("+%d points" % s, "Manche %d sur 3" % manche, 1.8); Son.joue("piece"); affiche()
		if manche >= 3: attend(1.5, func() -> void: termine(pts, false, "points", rec))
		else: attend(2.0, nouvelle)
		return
	var tous := []
	for i in n():
		for d: float in joues(i):
			tous.append([d, i])
	tous.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0]); var g := -1; var s := 0
	if tous.size():
		g = tous[0][1]
		for q: Array in tous:
			if q[1] != g: break
			s += 1
		pts[g] += s; premier = g; dit("%s : +%d" % [j[g].nom, s], "", 1.8); Son.joue("piece")
	else: dit("Manche nulle", "", 1.8)
	affiche(); var fin: bool = (max_m > 0 and manche >= max_m and _seul_tete()) or (max_m == 0 and g >= 0 and pts[g] >= but)
	if fin: attend(1.6, func() -> void: termine(pts))
	else: attend(2.0, nouvelle)
func _seul_tete() -> bool: var m: int = pts.max(); return pts.count(m) == 1
func affiche() -> void:
	if not tab: return
	var l := []
	for i in n():
		l.append([j[i].nom, "%d" % pts[i] + "   " + "•".repeat(nb - lances[i])])
	tab.met(Cat.jeu(id).nom, l, ("Premier à %d points" % but if max_m == 0 else "Manche %d sur %d" % [mini(manche, max_m), max_m]) if n() > 1 else "Manche %d sur 3" % manche, courant)
func bruit_ia() -> float: return [.55, .28, .12][mini(int(o.get("niv", 1)), 2)]
