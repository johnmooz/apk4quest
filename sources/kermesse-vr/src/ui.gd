class_name UI extends SubViewport
## Tous les menus, dessinés dans une image affichée sur un grand panneau
const CR := Color(1, .957, .871); const VN := Color(.055, .231, .227); const TO := Color(.886, .271, .176); const MO := Color(.953, .702, .165); const EN := Color(.125, .188, .184); const TU := Color(.10, .47, .45)
var app: Node; var rac := Control.new(); var th := Theme.new(); var f5: Font; var f7: Font; var ft: Font; var page := ""; var corps: Control; var jsel := ""; var lsel := ""; var saisie := ""; var der_survol: Object
func _init(a: Node) -> void:
	app = a; size = Vector2i(1280, 800); transparent_bg = true; render_target_update_mode = SubViewport.UPDATE_ALWAYS; msaa_2d = Viewport.MSAA_DISABLED; gui_embed_subwindows = true; handle_input_locally = true
	f5 = load("res://police/fredoka-latin-500-normal.woff2"); f7 = load("res://police/fredoka-latin-700-normal.woff2"); ft = load("res://police/lilita-one-latin-400-normal.woff2")
	th.default_font = f5; th.default_font_size = 28; rac.theme = th; rac.set_anchors_preset(Control.PRESET_FULL_RECT); rac.size = Vector2(1280, 800); add_child(rac)
func boite(c: Color, r := 20, bas := Color(0, 0, 0, 0), ep := 0, m := 14) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(r); s.set_content_margin_all(m); s.anti_aliasing_size = 1.2
	if ep > 0: s.border_width_bottom = ep; s.border_color = bas
	return s
static func tranche(img: String, c: Color, marge: float, dg: float, dh: float, db: float, m := 14.0) -> StyleBoxTexture:
	var s := StyleBoxTexture.new(); s.texture = load("res://menu/" + img + ".png"); s.set_texture_margin_all(marge); s.modulate_color = c; s.expand_margin_left = dg; s.expand_margin_right = dg; s.expand_margin_top = dh; s.expand_margin_bottom = db; s.set_content_margin_all(m); return s
static func bombe(c: Color, bas := false) -> StyleBoxTexture: return tranche("bouton_bas" if bas else "bouton", c, 27, 5, 4, 8)
static func carte(c := Color(1, 1, 1)) -> StyleBoxTexture: return tranche("carte", c, 20, 4, 4, 6)
func bouton(tx: String, f: Callable, c := TO, txt := CR, fs := 30, mini := Vector2(0, 76)) -> Button:
	var b := Button.new(); b.text = tx; b.custom_minimum_size = mini; b.add_theme_font_override("font", f7); b.add_theme_font_size_override("font_size", fs); b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("normal", bombe(c.lightened(.06))); b.add_theme_stylebox_override("hover", bombe(c.lightened(.24))); b.add_theme_stylebox_override("pressed", bombe(c, true)); b.add_theme_stylebox_override("disabled", bombe(Color(.80, .76, .69))); b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for q: String in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(q, txt)
	b.add_theme_color_override("font_disabled_color", Color(.5, .47, .42)); b.pressed.connect(func() -> void: Son.joue("clic", .8); f.call()); b.mouse_entered.connect(func() -> void: Son.joue("survol", .5); app.vibre(.12, .015)); return b
func texte(tx: String, fs := 28, c := EN, pol: Font = null, al := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new(); l.text = tx; l.add_theme_font_size_override("font_size", fs); l.add_theme_color_override("font_color", c); l.horizontal_alignment = al
	if pol: l.add_theme_font_override("font", pol)
	return l
func pos(c: Control, x: float, y: float, w := 0.0, h := 0.0) -> Control:
	c.position = Vector2(x, y)
	if w > 0: c.custom_minimum_size = Vector2(w, h); c.size = Vector2(w, h)
	corps.add_child(c); return c
func image(ch: String, r := 16) -> Control:
	var t := TextureRect.new(); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(ch): t.texture = load(ch)
	var p := Panel.new(); p.add_theme_stylebox_override("panel", boite(VN.lightened(.2), r)); p.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW; p.mouse_filter = Control.MOUSE_FILTER_IGNORE; t.set_anchors_preset(Control.PRESET_FULL_RECT); p.add_child(t); return p
func photo(ch: String, r := 0) -> Control:
	var i := image("res://menu/" + ch, r); return i
func fond(titre: String, retour := Callable(), h := 800.0) -> void:
	for c in rac.get_children(): c.queue_free()
	corps = Control.new(); corps.size = Vector2(1280, 800); rac.add_child(corps); pos(photo("fond.jpg", 40), 4, 40, 1272, h - 44)
	var p := Panel.new(); p.add_theme_stylebox_override("panel", tranche("papier", Color(1, 1, 1), 60, 14, 12, 18)); pos(p, 24, 58, 1232, h - 82)
	var am := Ampoules.new(); pos(am, 0, 0, 1280, h); var s := TextureRect.new(); s.texture = load("res://menu/store.png"); s.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; s.mouse_filter = Control.MOUSE_FILTER_IGNORE; pos(s, 0, 0, 1280, 122)
	var lt := clampf(ft.get_string_size(titre, HORIZONTAL_ALIGNMENT_LEFT, -1, 50).x + 90, 340, 860); var en := Panel.new(); en.add_theme_stylebox_override("panel", bombe(VN)); pos(en, 640 - lt / 2, 8, lt, 76)
	var l := texte(titre, 50, Color(1, .86, .45), ft, HORIZONTAL_ALIGNMENT_CENTER); l.add_theme_color_override("font_shadow_color", Color(0, .05, .05, .8)); l.add_theme_constant_override("shadow_offset_y", 3); l.add_theme_constant_override("shadow_offset_x", 0); pos(l, 640 - lt / 2, 13, lt, 62)
	if retour.is_valid(): pos(bouton("Retour", retour, VN, CR, 26, Vector2(150, 58)), 34, 14, 150, 58)
## Guirlande d'ampoules qui courent autour du panneau
class Ampoules extends Control:
	var t := 0.0; var der := -1
	func _init() -> void: mouse_filter = MOUSE_FILTER_IGNORE
	func _process(dt: float) -> void:
		t += dt
		if int(t * 4) != der: der = int(t * 4); queue_redraw()
	func _draw() -> void:
		var l := []
		for k in 14: l.append(Vector2(14, size.y - 40 - k * 48)); l.append(Vector2(1266, size.y - 40 - k * 48))
		for k in 25: l.append(Vector2(40 + k * 50, size.y - 12))
		for k in l.size():
			var v := 1.0 if (k / 2 + der) % 3 == 0 else .55; var p: Vector2 = l[k]
			draw_circle(p, 10, Color(1, .72, .25, .18 * v)); draw_circle(p, 6.5, Color(.32, .18, .06)); draw_circle(p, 5.2, Color(1, .78 + .15 * v, .38 + .3 * v) * Color(v * .45 + .55, v * .45 + .55, v * .45 + .55)); draw_circle(p + Vector2(-1.4, -1.6), 1.6, Color(1, 1, .92, v))
# ------------------------------------------------ pages
func montre(p: String, d: Variant = null) -> void: page = p; call("p_" + p, d)
func _touches(maxi: int, valide: Callable) -> void:
	var champ := Panel.new(); champ.add_theme_stylebox_override("panel", carte()); pos(champ, 60, 190, 560, 84); var l := texte(saisie + "|", 46, EN, f7, HORIZONTAL_ALIGNMENT_CENTER); pos(l, 60, 200, 560, 64)
	var maj := func() -> void: l.text = saisie + "|"
	var rang := ["AZERTYUIOP", "QSDFGHJKLM", "WXCVBN-'É", "0123456789"]; var y := 440.0
	for r: String in rang:
		var x := 640 - r.length() * 48.0
		for c in r: pos(bouton(c, func() -> void:
			if saisie.length() < maxi: saisie += c if saisie == "" else c.to_lower()
			maj.call(), Color(1, 1, 1), EN, 34, Vector2(88, 72)), x, y, 88, 72); x += 96
		y += 82
	pos(bouton("Effacer", func() -> void: saisie = saisie.left(-1); maj.call(), MO, EN, 24, Vector2(140, 72)), 1090, 440 + 164, 140, 72)
	pos(bouton("Au hasard", func() -> void: saisie = Cat.NOMS.pick_random(); maj.call(), VN, CR, 26, Vector2(190, 76)), 640, 194, 190, 76)
	pos(bouton("Valider", valide, TO, CR, 32, Vector2(250, 76)), 850, 194, 250, 76)
func p_nom(_d: Variant) -> void:
	if saisie == "": saisie = Sauve.d.nom if Sauve.d.nom != "" else Cat.NOMS.pick_random()
	fond("Comment t'appelles-tu ?", app.accueil if Sauve.d.nom != "" else Callable()); pos(texte("Ton nom s'affichera au-dessus de ta tête et sur les tableaux de score.", 26, EN), 64, 130)
	pos(texte("Couleur", 26, EN, f7), 64, 292)
	for k in 12: _pastille(180 + k * 58, 284, Cat.coul(k), int(Sauve.d.coul) == k, func() -> void: Sauve.d.coul = k; Sauve.garde(); montre("nom"))
	pos(texte("Chapeau", 26, EN, f7), 64, 364)
	for k in Avatar.CHAP.size(): pos(bouton(Avatar.CHAP[k], func() -> void: Sauve.d.chap = k; Sauve.garde(); montre("nom"), TU if int(Sauve.d.chap) == k else Color(.90, .85, .75), CR if int(Sauve.d.chap) == k else EN, 21, Vector2(140, 54)), 180 + k * 150, 356, 140, 54)
	_touches(12, func() -> void:
		if saisie.strip_edges() == "": Son.joue("erreur"); return
		Sauve.d.nom = saisie.strip_edges(); saisie = ""; Sauve.garde(); Son.joue("valide"); app.accueil())
func _pastille(x: float, y: float, c: Color, sel: bool, f: Callable, t := 50.0) -> void:
	var b := bouton("", f, c, CR, 10, Vector2(t, t)); var s := boite(c, int(t / 2), EN, 0, 2)
	if sel: s.set_border_width_all(6); s.border_color = EN
	b.add_theme_stylebox_override("normal", s); var h := s.duplicate() as StyleBoxFlat; h.set_border_width_all(4 if not sel else 6); h.border_color = EN; b.add_theme_stylebox_override("hover", h); b.add_theme_stylebox_override("pressed", h); pos(b, x, y, t, t)
func p_accueil(_d: Variant) -> void:
	fond("Kermesse VR"); pos(texte("Salut %s ! On joue comment ?" % Sauve.d.nom, 38, EN, f7, HORIZONTAL_ALIGNMENT_CENTER), 140, 128, 1000, 50)
	var q := [["Jouer seul", "Contre l'ordinateur ou pour battre tes records", TO, func() -> void: app.solo()], ["Héberger", "Crée une partie et donne le code à tes amis", TU, func() -> void: app.heberge()], ["Rejoindre", "Tape le code reçu d'un ami", MO, func() -> void: saisie = ""; montre("code")]]
	for k in 3:
		var c: Color = q[k][2]; var tx := EN if k == 2 else CR; var b := bouton("", q[k][3], c, tx, 40, Vector2(370, 352)); pos(b, 60 + k * 395, 190, 370, 352); var im := photo(["solo.jpg", "heberge.jpg", "rejoint.jpg"][k], 14); im.position = Vector2(9, 9); im.size = Vector2(352, 190); b.add_child(im)
		var l := texte(q[k][0], 46, tx, ft, HORIZONTAL_ALIGNMENT_CENTER); l.position = Vector2(10, 206); l.size = Vector2(350, 56); l.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(l)
		var m := texte(q[k][1], 24, tx, f5, HORIZONTAL_ALIGNMENT_CENTER); m.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; m.position = Vector2(30, 264); m.size = Vector2(310, 70); m.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(m)
	pos(texte("Gratuit, sans compte ni abonnement. Il faut seulement une connexion internet pour jouer à plusieurs.", 24, EN.lightened(.25), f5, HORIZONTAL_ALIGNMENT_CENTER), 90, 560, 1100, 40)
	pos(bouton("Nom et tenue", func() -> void: saisie = Sauve.d.nom; montre("nom"), VN, CR, 28), 120, 620, 330, 80); pos(bouton("Records", func() -> void: montre("records"), VN, CR, 28), 475, 620, 330, 80); pos(bouton("Réglages", func() -> void: montre("reglages", "accueil"), VN, CR, 28), 830, 620, 330, 80)
func p_code(_d: Variant) -> void:
	fond("Rejoindre une partie", app.accueil); pos(texte("Tape le code à 5 chiffres que ton ami voit dans son casque.", 30, EN, f5, HORIZONTAL_ALIGNMENT_CENTER), 140, 130, 1000, 40)
	var ls: Array[Label] = []
	for k in 5: var p := Panel.new(); p.add_theme_stylebox_override("panel", carte()); pos(p, 90 + k * 108, 300, 96, 130); var l := texte("", 84, EN, f7, HORIZONTAL_ALIGNMENT_CENTER); pos(l, 90 + k * 108, 306, 96, 110); ls.append(l)
	var ok := bouton("Rejoindre", func() -> void: app.rejoint(saisie), TO, CR, 36, Vector2(420, 90)); pos(ok, 144, 500, 420, 90)
	var maj := func() -> void:
		for k in 5: ls[k].text = saisie[k] if k < saisie.length() else ""
		ok.disabled = saisie.length() < 5
	for k in 12:
		var tx: String = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "Effacer", "0", "Vider"][k]
		pos(bouton(tx, func() -> void:
			if tx == "Effacer": saisie = saisie.left(-1)
			elif tx == "Vider": saisie = ""
			elif saisie.length() < 5: saisie += tx
			maj.call(), Color(1, 1, 1) if k != 9 and k != 11 else MO, EN, 44 if tx.length() == 1 else 25, Vector2(150, 118)), 720 + (k % 3) * 164, 190 + (k / 3) * 132, 150, 118)
	maj.call()
func p_attente(d: Variant) -> void: fond("Connexion", app.quitte_reseau); pos(texte(str(d), 40, EN, f7, HORIZONTAL_ALIGNMENT_CENTER), 140, 340, 1000, 60)
func p_message(d: Variant) -> void:
	fond("Oups"); var l := texte(str(d), 36, EN, f7, HORIZONTAL_ALIGNMENT_CENTER); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; pos(l, 190, 270, 900, 160); pos(bouton("D'accord", app.accueil, TO, CR, 34), 480, 520, 320, 90)
func _joueurs(x: float, y: float, w: float, l: Array) -> void:
	for k in l.size():
		var p := Panel.new(); p.add_theme_stylebox_override("panel", carte()); pos(p, x, y + k * 68, w, 60); var r := ColorRect.new(); r.color = Cat.coul(int(l[k].coul)); pos(r, x + 16, y + k * 68 + 16, 28, 28); pos(texte(l[k].nom + ("  (toi)" if l[k].id == Net.id else "") + ("  hôte" if k == 0 else ""), 28, EN, f7), x + 60, y + k * 68 + 12)
func p_salon(_d: Variant) -> void:
	fond("Salon", app.quitte_reseau); var h: bool = app.hote(); pos(texte("Code à donner à tes amis" if h else "Tu as rejoint la partie", 30, EN), 70, 124)
	for k in Net.code.length(): var p := Panel.new(); p.add_theme_stylebox_override("panel", bombe(VN)); pos(p, 70 + k * 112, 172, 100, 134); pos(texte(Net.code[k], 92, MO, f7, HORIZONTAL_ALIGNMENT_CENTER), 70 + k * 112, 176, 100, 116)
	pos(texte("Joueurs (%d sur 6)" % app.salon.size(), 30, EN, f7), 720, 124); _joueurs(720, 172, 490, app.salon)
	if h: pos(bouton("Choisir un jeu", func() -> void: montre("jeux"), TO, CR, 38), 70, 600, 560, 110); pos(texte("Tes amis ouvrent Kermesse VR,\nchoisissent Rejoindre et tapent ce code.", 28, EN), 70, 340); pos(texte("Tu peux commencer même s'il manque des joueurs.", 24, EN.lightened(.25)), 70, 550)
	else:
		var jn: Dictionary = Cat.jeu(app.sel.get("jeu", "")); pos(texte("L'hôte choisit le jeu…" if jn.is_empty() else "Prochain jeu : " + jn.nom, 34, EN, f7), 70, 350)
		if app.sel.get("cours", false): pos(texte("Une partie est en cours, tu joueras à la suivante.", 26, EN), 70, 410)
		if not jn.is_empty(): pos(bouton("Personnaliser mon matériel", func() -> void: jsel = app.sel.jeu; montre("perso"), TU, CR, 30), 70, 480, 560, 90)
func p_jeux(_d: Variant) -> void:
	fond("Choisis un jeu", func() -> void:
		if app.reseau: montre("salon")
		else: app.accueil())
	var l := Cat.jeux()
	for k in l.size() + 1:
		var x := 36 + (k % 5) * 243.0; var y := 118 + (k / 5) * 164.0; var der := k == l.size(); var id: String = "" if der else l[k].id
		var b := bouton("", func() -> void: choisit(l.pick_random().id if der else id), MO if der else VN, CR, 20, Vector2(232, 154)); pos(b, x, y, 232, 154)
		if not der: var im := image("res://img/jeu_" + id + ".webp", 14); im.position = Vector2(6, 6); im.size = Vector2(220, 102); b.add_child(im)
		var t := texte("Au hasard" if der else l[k].nom, 25, EN if der else CR, f7, HORIZONTAL_ALIGNMENT_CENTER); t.position = Vector2(0, 58 if der else 111); t.size = Vector2(232, 32); t.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(t)
func choisit(id: String) -> void:
	jsel = id; var li := Cat.lieux(id); lsel = Sauve.d.decor.get(id, li[0])
	if not lsel in li: lsel = li[0]
	app.annonce_sel(id); montre("fiche")
func p_perso(_d: Variant) -> void: fond("Mon matériel", func() -> void: montre("salon")); _options(70, 150, 1140, true, false)
func _options(x: float, y: float, w: float, perso: bool, salle: bool, pasy := 74.0) -> float:
	for o: Dictionary in Cat.jeu(jsel).opts:
		if (o.p and not perso) or (not o.p and not salle): continue
		if o.id == "niv" and app.reseau and app.salon.size() > 1: continue
		var v := Sauve.opt(jsel, o.id, o.def); pos(texte(o.nom, 24, EN, f7), x, y + 14); var x0 := x + 236; var wd := w - 236
		if o.c:
			for k in 12: _pastille(x0 + k * wd / 12.0, y + 8, Cat.coul(k), v == k, func() -> void: _met(o.id, k), minf(44, wd / 12.0 - 5))
		else:
			var tot := 0.0
			for s: String in o.val:
				tot += s.length() + 4.0
			var xx := x0
			for k: int in o.val.size():
				var bw: float = (wd + 8) * (o.val[k].length() + 4.0) / tot - 8; pos(bouton(o.val[k], func() -> void: _met(o.id, k), TU if v == k else Color(.90, .85, .75), CR if v == k else EN, 21, Vector2(bw, 56)), xx, y, bw, 56); xx += bw + 8
		y += pasy
	return y
func _met(id: String, k: int) -> void: Sauve.met_opt(jsel, id, k); app.maj_perso(); montre(page)
func p_fiche(_d: Variant) -> void:
	var jn := Cat.jeu(jsel); fond(jn.nom, func() -> void: montre("jeux")); pos(image("res://img/jeu_" + jsel + ".webp"), 40, 120, 400, 190); var l := texte(jn.desc, 23, EN); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; pos(l, 40, 322, 400, 100); var m := texte(jn.aide, 21, TU.darkened(.25)); m.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; pos(m, 40, 424, 400, 130)
	var no: int = jn.opts.size(); _options(470, 118, 776, true, true, minf(74, 440.0 / no))
	var li := Cat.lieux(jsel); var n := li.size()
	for k in n:
		var id: String = li[k]; var s := id == lsel; var x := 40 + (k % 6) * 158.0; var y := 562 + (k / 6) * 104.0; var b := bouton("", func() -> void: lsel = id; Sauve.d.decor[jsel] = id; Sauve.garde(); montre("fiche"), TO if s else Color(.90, .85, .75), CR, 20, Vector2(150, 96)); var im := image("res://img/lieu_" + id + ".webp", 12); im.position = Vector2(5, 5); im.size = Vector2(140, 58); b.add_child(im)
		var t := texte(Decor.L[id].nom, 17, CR if s else EN, f7, HORIZONTAL_ALIGNMENT_CENTER); t.position = Vector2(0, 64); t.size = Vector2(150, 22); t.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(t); pos(b, x, y, 150, 96)
	pos(bouton("Jouer", func() -> void: app.demande_jeu(jsel, lsel), TO, CR, 48), 1000, 600, 246, 130)
func p_reglages(d: Variant) -> void:
	var ret: String = d if d is String else "accueil"
	fond("Réglages", func() -> void:
		if ret == "accueil": app.accueil()
		else: montre(ret))
	var y := 140.0
	for q: Array in [["mus", "Musique"], ["sfx", "Bruitages"]]:
		pos(texte(q[1], 30, EN, f7), 80, y + 14)
		for k in 6: var v := k / 5.0; var s := roundi(float(Sauve.d[q[0]]) * 5) == k; pos(bouton(["Coupé", "20 %", "40 %", "60 %", "80 %", "100 %"][k], func() -> void: Sauve.d[q[0]] = v; Sauve.garde(); Son.volumes(Sauve.d.mus, Sauve.d.sfx); montre("reglages", ret), TU if s else Color(.90, .85, .75), CR if s else EN, 23, Vector2(136, 62)), 380 + k * 144, y, 136, 62)
		y += 88
	for q: Array in [["force", "Force des lancers", ["Réelle", "Aidée", "Très aidée"]], ["gaucher", "Main principale", ["Droite", "Gauche"]], ["assis", "Position", ["Debout", "Assis (te rehausse)"]], ["ombres", "Ombres", ["Sans (plus fluide)", "Avec"]]]:
		pos(texte(q[1], 30, EN, f7), 80, y + 14); var nb: int = q[2].size(); var bw := 860.0 / nb - 8
		for k in nb:
			var s := int(Sauve.d[q[0]]) == k
			pos(bouton(q[2][k], func() -> void: Sauve.d[q[0]] = k if q[0] == "force" else k == 1; Sauve.garde(); app.regle(); montre("reglages", ret), TU if s else Color(.90, .85, .75), CR if s else EN, 24, Vector2(bw, 62)), 380 + k * (bw + 8), y, bw, 62)
		y += 88
	pos(texte("Pour te recentrer, garde le bouton Meta de la manette droite appuyé.", 24, EN.lightened(.2)), 80, y + 8)
func p_records(_d: Variant) -> void:
	fond("Records", app.accueil); var l := []
	for q: String in Sauve.d.rec:
		var p := q.split("|"); var jn := Cat.jeu(p[0])
		if not jn.is_empty(): l.append([jn.nom, p[1], Sauve.d.rec[q]])
	if l.is_empty(): pos(texte("Pas encore de record. À toi de jouer !", 34, EN, f7, HORIZONTAL_ALIGNMENT_CENTER), 140, 360, 1000, 50); return
	l.sort_custom(func(a: Array, b: Array) -> bool: return a[0] + a[1] < b[0] + b[1])
	for k in mini(l.size(), 24): var x := 50 + (k / 12) * 600; var y := 124 + (k % 12) * 53.0; pos(texte(l[k][0], 24, EN, f7), x, y); pos(texte(l[k][1], 20, EN.lightened(.2)), x + 200, y + 3); pos(texte("%d" % int(l[k][2].s), 26, TO, f7, HORIZONTAL_ALIGNMENT_RIGHT), x + 370, y, 90, 30); pos(texte(l[k][2].n, 20, EN.lightened(.2)), x + 474, y + 4)
func p_pause(_d: Variant) -> void:
	fond("Pause"); var h: bool = app.hote(); var y := 150.0; pos(texte(Cat.jeu(app.jeu.id).aide if app.jeu else "", 26, EN, f5, HORIZONTAL_ALIGNMENT_CENTER), 120, 128, 1040, 90); (corps.get_child(-1) as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; y = 244
	var q := [["Reprendre", func() -> void: app.ferme_ui(), TO, CR]]
	if h: q.append(["Recommencer", func() -> void: app.relance(), MO, EN]); q.append(["Changer de jeu", func() -> void: app.retour_salon(), TU, CR])
	q.append(["Réglages", func() -> void: montre("reglages", "pause"), VN, CR]); q.append(["Quitter la partie", func() -> void: app.quitte_reseau(), VN, CR])
	for k in q.size(): pos(bouton(q[k][0], q[k][1], q[k][2], q[k][3], 34), 390, y + k * 100, 500, 86)
func p_resultats(d: Variant) -> void:
	fond("Résultats"); var l: Array = d.l; var y := 176.0; pos(texte(d.titre, 44, TO, ft, HORIZONTAL_ALIGNMENT_CENTER), 120, 112, 1040, 56)
	for k in l.size():
		var p := Panel.new(); p.add_theme_stylebox_override("panel", boite(MO if k == 0 and l.size() > 1 else Color(1, 1, 1), 18)); pos(p, 240, y, 800, 66); pos(texte("%d" % l[k].rang, 40, TO if k else EN, ft), 270, y + 9); pos(texte(l[k].nom, 34, EN, f7), 340, y + 11); pos(texte(l[k].tx, 34, EN, f7, HORIZONTAL_ALIGNMENT_RIGHT), 640, y + 11, 370, 44); y += 74
	if d.rec: pos(texte("Nouveau record !", 36, TU, ft, HORIZONTAL_ALIGNMENT_CENTER), 240, y + 4, 800, 44)
	if app.hote(): pos(bouton("Rejouer", func() -> void: app.relance(), TO, CR, 34), 90, 666, 350, 92); pos(bouton("Changer de jeu", func() -> void: app.retour_salon(), TU, CR, 34), 465, 666, 350, 92)
	else: pos(texte("L'hôte choisit la suite…", 30, EN, f7), 120, 690)
	pos(bouton("Quitter", func() -> void: app.quitte_reseau(), VN, CR, 34), 840, 666, 350, 92)
