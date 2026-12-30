class_name JeuJets extends JeuScore
## Jeux d'adresse : on prend un objet au présentoir, on le lance, on marque. Chacun a son nombre d'essais.
var nb := 10; var faits := 0; var vol: Array = []; var tenus := {}; var offert: Node3D; var fin_t := 0.0; var pret_t := 0.0; var mot := "Lancers"
## à définir : le maillage d'un objet, l'endroit où il attend, son vol
func objet(_i: int) -> Mesh: return null
func offre() -> Transform3D: return Transform3D(Basis.IDENTITY, Vector3(x_de(moi) + .38, .98, -.32))
func prise_o() -> Transform3D: return Transform3D(Basis.IDENTITY, Vector3(0, 0, -.05))
func mul() -> float: return 1.0
func fac() -> float: return gain() * mul()
func regle_jet(_q: Dictionary) -> void: pass
func pas(q: Dictionary, dt: float) -> bool: q.v.y -= dec.gravite() * dt; q.p += q.v * dt; return q.p.y > 0 and q.t < 6 # faux : fini
func fini_vol(q: Dictionary) -> void: q.n.queue_free()
func prets() -> bool: return pret_t <= 0
var mo: Array = []
func arme_jets() -> void:
	for i in n(): mo.append(objet(i))
	if moi >= 0: offert = MeshInstance3D.new(); (offert as MeshInstance3D).mesh = mo[moi]; add_child(offert)
	compteur()
func compteur() -> void: info = "%s : %d" % [mot, nb - faits]; montre()
func joue(dt: float) -> void:
	pret_t -= dt; offert.visible = faits + tenus.size() < nb and prets() and not (app.plat and tenus.size() > 0); var of := offre()
	if app.plat and tenus.is_empty(): of = app.main_forte().global_transform * prise_o()
	else: of.origin.y += sin(t * 2.2) * .012; of.basis = of.basis * Basis(Vector3.UP, 0.0)
	offert.global_transform = of
	for m: Main in app.mains:
		if tenus.has(m):
			var h: Node3D = tenus[m]; h.global_transform = m.global_transform * prise_o()
			if m.lache():
				var v := m.elan(prise_o().origin) * gain() * mul(); var w := m.rotation_elan(); m.tient = false; tenus.erase(m)
				if v.length() < .9 * minf(mul(), 1.0): h.queue_free(); continue
				faits += 1; pret_t = .25; m.vibre(.7, .06); Son.ici("lancer", h.global_position, .8); var q := {"i": moi, "n": h, "p": h.global_position, "b": h.global_basis.orthonormalized(), "v": v, "w": w, "t": 0.0, "m": true}; regle_jet(q); vol.append(q); envoie("j", [q.p, q.b.get_rotation_quaternion(), q.v, q.w]); compteur()
		elif m.prend() and offert.visible and not app.ui_ouverte: var h := MeshInstance3D.new(); h.mesh = mo[moi]; add_child(h); tenus[m] = h; m.tient = true; m.vibre(.4, .04); Son.ici("clic", m.global_position, .4)
	if faits >= nb and vol.is_empty() and tenus.is_empty():
		fin_t += dt
		if fin_t > 1.3: fin_moi()
	else: fin_t = 0
func maj(dt: float) -> void:
	super(dt)
	for q: Dictionary in vol.duplicate():
		q.t += dt; var ok := pas(q, dt)
		if is_instance_valid(q.n): q.n.global_transform = Transform3D(q.b, q.p)
		if not ok: vol.erase(q); fini_vol(q)
func recu(de: int, ty: String, d: Variant) -> void:
	if ty == "j" and de >= 0 and de < n() and d is Array and d.size() == 4 and d[0] is Vector3 and d[1] is Quaternion and d[2] is Vector3 and d[3] is Vector3:
		var h := MeshInstance3D.new(); h.mesh = mo[de]; add_child(h); var q := {"i": de, "n": h, "p": d[0], "b": Basis((d[1] as Quaternion).normalized()), "v": d[2], "w": d[3], "t": 0.0, "m": false}; regle_jet(q); vol.append(q); return
	super(de, ty, d)
func peut() -> bool: return cours and lance and (faits < nb) and prets()
func gagne(q: Dictionary, k: int, p: Vector3, tx := "") -> void: ## points seulement pour le lanceur
	if q.m: marque(k, p, tx)
func reste_la(q: Dictionary, s := 4.0) -> void: ## l'objet reste planté un moment puis disparaît
	if not is_instance_valid(q.n): return
	q.n.global_transform = Transform3D(q.b, q.p); var w := create_tween(); w.tween_interval(s); w.tween_property(q.n, "scale", Vector3.ONE * .01, .25); w.tween_callback(q.n.queue_free)
func depart_jet(m: Main) -> Vector3: return (m.global_transform * prise_o()).origin
