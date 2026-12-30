class_name JeuScore extends Jeu
## Chacun joue de son côté en même temps ; le tableau montre tous les scores
var sc: Array = []; var arr: Array = []; var duree := 0.0; var reste := 0.0; var esp := 2.4; var rec := ""; var unite := "points"; var cours := false; var attente := 0.0; var bip := 99; var info := ""
func x_de(i: int) -> float: return (i - (n() - 1) * .5) * esp
func place(i: int) -> Vector3: return Vector3(x_de(i), 0, .3)
func _init_score() -> void:
	for k in n(): sc.append(0); arr.append(false)
func peut() -> bool: return cours and lance
func montre() -> void:
	var l := []
	for k in n(): l.append([j[k].nom, str(sc[k])])
	var p := info
	var r: Variant = Sauve.d.rec.get(id + "|" + rec)
	if r != null:
		p += ("\n" if p != "" else "") + "Record : %s (%s)" % [str(int(r.s)), r.n]
	if tab: tab.met(("%d s" % ceili(maxf(reste, 0))) if duree > 0 else Cat.jeu(id).nom, l, p)
func demarre() -> void:
	if sc.is_empty(): _init_score()
	reste = duree; cours = moi >= 0; montre()
func marque(d: int, p := Vector3.INF, tx := "") -> void:
	if moi < 0 or not cours: return
	sc[moi] = maxi(0, sc[moi] + d); envoie("s", sc[moi]); montre()
	if p != Vector3.INF: flotte(p, tx if tx != "" else ("+%d" % d if d > 0 else str(d)), Color(1, .9, .4) if d > 0 else Color(1, .4, .35), clampf(p.distance_to(app.cam.global_position) * .35, .5, 14))
func fin_moi() -> void:
	if not cours: return
	cours = false; arr[moi] = true; envoie("f", sc[moi]); Son.joue("sifflet"); montre(); _tous()
	if not fini: dit("Terminé", "On attend les autres…", 3)
func _tous() -> void:
	for k in n():
		if not arr[k]:
			return
	termine(sc, false, unite, rec)
func recu(de: int, ty: String, d: Variant) -> void:
	if de < 0 or de >= sc.size(): return
	if (ty == "s" or ty == "f") and d is int:
		sc[de] = d
		montre()
		if ty == "f":
			arr[de] = true
			_tous()
func parti(i: int) -> void:
	if i < arr.size(): arr[i] = true; _tous()
func maj(dt: float) -> void:
	if not lance or fini: return
	if duree > 0 and reste > 0:
		reste -= dt; var s := ceili(reste)
		if s != bip:
			bip = s
			montre()
			if s <= 5 and s > 0 and cours:
				Son.joue("bip", .6)
		if reste <= 0: fin_moi()
	if cours: joue(dt)
	else:
		attente += dt
		if attente > 45 and hote() and not fini and moi >= 0:
			for k in n():
				arr[k] = true
	if attente > 46 and not fini: _tous()
func joue(_dt: float) -> void: pass
