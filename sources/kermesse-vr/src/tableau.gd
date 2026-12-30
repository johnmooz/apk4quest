class_name Tableau extends Node3D
## Panneau de score en bois
var ti := Label3D.new(); var noms := Label3D.new(); var val := Label3D.new(); var info := Label3D.new(); var w := 1.5; var h := 1.05
var der := {}
func _init(larg := 1.5, haut := 1.05, pied := true) -> void:
	w = larg; h = haut; var f := Forme.new(); var b := Color(.62, .40, .24)
	f.bloc(Vector3(0, 0, -.03), Vector3(w, h, .04), Color(.09, .22, .21), "mat", .01)
	for s: float in [-1.0, 1.0]: f.bloc(Vector3(s * w * .5, 0, -.01), Vector3(.07, h + .1, .09), b, "vernis", .012); f.bloc(Vector3(0, s * h * .5, -.01), Vector3(w + .1, .07, .09), b, "vernis", .012)
	if pied:
		for s: float in [-1.0, 1.0]: f.bloc(Vector3(s * w * .4, -h * .5 - .6, -.06), Vector3(.07, 1.3, .07), b.darkened(.2), "bois", .01)
	add_child(f.noeud())
	var gr: Font = load("res://police/fredoka-latin-700-normal.woff2"); var tf: Font = load("res://police/lilita-one-latin-400-normal.woff2")
	for q: Array in [[ti, tf, 112, Color(1, .80, .30), 0, 1, h * .5 - .06], [noms, gr, 62, Color(1, .96, .88), -1, 1, h * .5 - .25], [val, gr, 62, Color(1, .96, .88), 1, 1, h * .5 - .25], [info, gr, 54, Color(.72, .88, .84), 0, -1, -h * .5 + .05]]:
		var l: Label3D = q[0]; l.font = q[1]; l.font_size = q[2]; l.pixel_size = .0014; l.modulate = q[3]; l.outline_size = 0; l.vertical_alignment = VERTICAL_ALIGNMENT_TOP if q[5] > 0 else VERTICAL_ALIGNMENT_BOTTOM; l.position = Vector3(q[4] * (w * .5 - .09), q[6], .0); l.horizontal_alignment = [HORIZONTAL_ALIGNMENT_LEFT, HORIZONTAL_ALIGNMENT_CENTER, HORIZONTAL_ALIGNMENT_RIGHT][q[4] + 1]; add_child(l)
	info.width = (w - .2) / .0014; info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
func met(titre: String, lignes: Array, pied := "", actif := -1) -> void:
	der = {"t": titre, "l": lignes, "p": pied, "a": actif}
	ti.text = titre; var a := ""; var b := ""; var i := 0
	for l: Array in lignes: a += ("> " if i == actif else "") + str(l[0]) + "\n"; b += str(l[1]) + "\n"; i += 1
	noms.text = a; val.text = b; info.text = pied; var e := .0021 * minf(1, 3.9 / maxf(lignes.size(), 1)) * minf(1.0, h / 1.05); noms.pixel_size = e; val.pixel_size = e
