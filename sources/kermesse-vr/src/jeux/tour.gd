extends JeuScore
const H := .10; var pile: Array = []; var cur_n: MeshInstance3D; var cur_t := Vector3.ZERO; var cur_p := Vector3.ZERO; var axe := 0; var v := .8; var dph := 0.0; var parf := 0; var chute: Array = []; var racine: Node3D; var bas := 0.0; var fin_b := false; var piles_a := {}; const BY := .75; const ZC := -1.25
func zone() -> Rect2: esp = 2.0; var w := maxf(4.0, n() * esp + .8); return Rect2(-w / 2, -3.6, w, 5.4)
func prepare() -> void:
	rec = ["Tranquille", "Normal", "Rapide"][o.vit]; unite = "étages"; v = [.65, .95, 1.35][o.vit]; var f := Forme.new()
	for i in n():
		var x := x_de(i); f.cyl(Vector3(x, .06, ZC), .62, .55, .12, coul(i), "laque", Basis.IDENTITY, 48); f.cyl(Vector3(x, .38, ZC), .40, .44, .54, Kit.CR, "laque", Basis.IDENTITY, 44); f.cyl(Vector3(x, BY - .08, ZC), .50, .46, .10, coul(i), "laque", Basis.IDENTITY, 48); f.anneau(Vector3(x, BY - .04, ZC), .47, .018, Color(1, .8, .3), "or", Basis.IDENTITY, 48, 7)
		for k in 14: f.sphere(Vector3(x + cos(k * TAU / 14) * .44, .38, ZC + sin(k * TAU / 14) * .44), .03, Cat.coul([0, 2, 3, 5, 6, 7, 1][k % 7]), "lum", 9)
	visuel(f); racine = Node3D.new(); add_child(racine); racine.position = Vector3(x_de(maxi(moi, 0)), BY - .03, ZC)
	if moi >= 0: _bloc(Vector3(0, H / 2, 0), Vector3(.56, H, .56), 0); _suivant()
	for i in n():
		if i != moi:
			var r := Node3D.new()
			add_child(r)
			r.position = Vector3(x_de(i), BY - .03, ZC)
			piles_a[i] = r
			_bloc_a(r, Vector3(0, H / 2, 0), Vector3(.56, H, .56), 0)
	tab = Tableau.new(1.1, .8); add_child(tab); tab.position = Vector3(-zone().size.x / 2 - .1, 1.7, -2.0); tab.rotation.y = .6; _init_score(); info = "Empile le plus haut possible"; montre()
func teinte(k: int) -> Color: return Color.from_hsv(fmod(.02 + k * .035, 1.0), .62, .96)
func _mesh(t2: Vector3, k: int) -> MeshInstance3D: var f := Forme.new(); f.bloc(Vector3.ZERO, t2, teinte(k), "laque", minf(.012, minf(t2.x, t2.z) * .3)); return f.noeud()
func _bloc(p: Vector3, t2: Vector3, k: int) -> void: var m := _mesh(t2, k); racine.add_child(m); m.position = p; pile.append({"p": p, "t": t2, "n": m})
func _bloc_a(r: Node3D, p: Vector3, t2: Vector3, k: int) -> void: var m := _mesh(t2, k); r.add_child(m); m.position = p; r.position.y = BY - .03 - maxf(0, p.y - .75)
func _suivant() -> void:
	var d: Dictionary = pile[-1]; axe = pile.size() % 2; cur_t = d.t; cur_p = d.p + Vector3(0, H, 0); dph = 0; cur_n = _mesh(cur_t, pile.size()); racine.add_child(cur_n); cur_n.position = cur_p + Vector3(-1.0 if axe == 0 else 0.0, 0, -1.0 if axe == 1 else 0.0)
func joue(dt: float) -> void:
	dph += dt * v * (1 + minf(pile.size(), 40) * .018); var x := absf(fmod(dph, 2.8) - 1.4) - .7; x *= -1.2; bas = lerpf(bas, maxf(0, pile[-1].p.y - .62), dt * 5); racine.position.y = BY - .03 - bas
	if fin_b: return
	var pos := cur_p
	if axe == 0:
		pos.x = x
	else: pos.z = x
	cur_n.position = pos
	if (app.mains[0].gp or app.mains[1].gp) and not app.ui_ouverte: _pose_b(x)
func _pose_b(x: float) -> void:
	var d: Dictionary = pile[-1]; var c: float = d.p.x if axe == 0 else d.p.z; var l: float = cur_t.x if axe == 0 else cur_t.z; var e := x - c; app.vibre(.5, .05)
	if absf(e) >= l:
		_tombe(cur_n.position, cur_t, pile.size(), signf(e)); cur_n.queue_free(); fin_b = true; Son.joue("oh", .7); dit("%d étages !" % (pile.size() - 1), "", 2.0); get_tree().create_timer(1.8, false).timeout.connect(fin_moi); return
	var p := cur_p
	if absf(e) < .014:
		parf += 1
		if axe == 0:
			p.x = c
		else: p.z = c
		if parf >= 3:
			if axe == 0:
				cur_t.x = minf(cur_t.x + .03, .56)
			else: cur_t.z = minf(cur_t.z + .03, .56)
		Son.ici("bip2", racine.position + p, .8, minf(1.0 + parf * .12, 2.2)); flotte(racine.position + p + Vector3(0, .12, .3), "Parfait !" if parf < 2 else "Parfait ×%d" % parf, Color(.6, 1, .8), .8); eclats(racine.position + p, Color(1, .95, .7), 16, 2.0, .02)
	else:
		parf = 0; var nl2 := l - absf(e); var m := c + e / 2; var chu := absf(e); var pc := m + signf(e) * (nl2 / 2 + chu / 2); var tc := cur_t; var pch := cur_p
		if axe == 0: p.x = m; cur_t.x = nl2; tc.x = chu; pch.x = pc
		else: p.z = m; cur_t.z = nl2; tc.z = chu; pch.z = pc
		_tombe(pch, tc, pile.size(), signf(e)); Son.ici("bois", racine.position + p, .9)
	cur_n.queue_free(); _bloc(p, cur_t, pile.size()); envoie("b", [p, cur_t]); sc[moi] = pile.size() - 1; envoie("s", sc[moi]); montre(); _suivant()
func _tombe(p: Vector3, t2: Vector3, k: int, s: float) -> void: var m := _mesh(t2, k); add_child(m); m.position = racine.position + p; chute.append({"n": m, "v": Vector3(s * .5 if axe == 0 else 0.0, .3, s * .5 if axe == 1 else 0.0), "w": Vector3(-s * 3 if axe == 1 else 0.0, 0, -s * 3 if axe == 0 else 0.0) * Vector3(-1, 1, 1)})
func maj(dt: float) -> void:
	super(dt)
	for q: Dictionary in chute.duplicate():
		q.v.y -= 9.8 * dt; q.n.position += q.v * dt; q.n.rotation += q.w * dt
		if q.n.position.y < -.2: chute.erase(q); q.n.queue_free()
func recu(de: int, ty: String, d: Variant) -> void:
	if ty == "b" and piles_a.has(de) and d is Array and d.size() == 2 and d[0] is Vector3 and d[1] is Vector3: _bloc_a(piles_a[de], d[0], d[1], piles_a[de].get_child_count()); return
	super(de, ty, d)
func plat() -> Dictionary: return {"m": "plan", "cam": Vector3(.95, 1.95, .35), "pitch": -.36, "fov": 48.0, "suit": .0, "croix": false}
func angle(_i: int) -> float: return .0 if not app.plat else .55
func main_plat(pl: Plat, _dt: float) -> void: app.main_faible().gant.visible = false; app.main_forte().gant.visible = false; app.main_forte().gach = 1.0 if pl.tir_d else 0.0
