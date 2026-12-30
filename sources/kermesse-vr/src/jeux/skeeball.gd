extends JeuPiste
const TR := [[0.0, .30, .245, 20], [0.0, .43, .135, 30], [0.0, .62, .085, 40], [0.0, .83, .075, 50], [-.27, 1.05, .07, 100], [.27, 1.05, .07, 100]] # x, hauteur, rayon, valeur
func zone() -> Rect2: esp = 1.5; var w := maxf(4.0, n() * esp + .8); return Rect2(-w / 2, -5.2, w, 7)
func prepare() -> void:
	nb = [9, 12, 18][o.nb]; mot = "Boules"; rec = "%d boules" % nb; var f := Forme.new()
	for i in n():
		_piste(f, i); var x := x_de(i); var c := coul(i); f.pousse(tr_pan(i)); f.bloc(Vector3(0, -.03, -.62), Vector3(LP + .12, .05, 1.36), Color(.10, .24, .40), "laque", .01)
		for q: Array in TR: var p := Vector3(q[0], .0, -q[1]); f.disque(p + Vector3(0, .003 + q[3] * .00002, 0), q[2], Color(.05, .05, .07) if q[3] >= 40 else Color(.82, .30, .22) if q[3] == 20 else Color(.95, .74, .25), "laque", Basis.IDENTITY, 36); f.anneau(p + Vector3(0, .03, 0), q[2] + .008, .011, Kit.CR if q[3] < 100 else Color(1, .8, .25), "laque" if q[3] < 100 else "or", Basis.IDENTITY, 40, 8); f.cyl(p + Vector3(0, .015, 0), q[2] + .009, q[2] + .009, .03, Kit.CR, "laque", Basis.IDENTITY, 36, false)
		f.retire(); f.bloc(Vector3(x, 2.02, ZT - 1.56), Vector3(LP + .3, .55, .10), c, "laque", .03); f.bloc(Vector3(x, 1.2, ZT - 1.60), Vector3(LP + .2, 1.5, .08), c.darkened(.4), "laque", .02)
		for s: float in [-1.0, 1.0]: f.bloc(Vector3(x + s * (LP / 2 + .1), .95, ZT - .95), Vector3(.05, 1.9, 1.3), c.darkened(.15), "laque", .02)
		for k in 9: f.sphere(Vector3(x - LP / 2 - .1 + k * (LP + .2) / 8, 2.33, ZT - 1.53), .03, Color(1, .88, .5), "lum", 8)
		Kit.etiquette(self, app.f_titre, Vector3(x, 2.02, ZT - 1.50), "ROULE-BOULE", .13, Color(1, .85, .35))
		for q: Array in TR: var l := Kit.etiquette(self, app.f_gras, tr_pan(i) * Vector3(q[0], .04, -q[1] + q[2] + .03) if q[3] != 20 else tr_pan(i) * Vector3(0, .04, -.11), str(q[3]), .055, Kit.CR); l.basis = tr_pan(i).basis * Forme.rot(-PI / 2)
	visuel(f); tab = Tableau.new(1.1, .8); add_child(tab); tab.position = Vector3(-zone().size.x / 2 - .1, 1.6, -2.4); tab.rotation.y = .6; _init_score(); arme_jets()
func trou(i: int, c: Vector2) -> Array:
	for k in range(5, -1, -1):
		var q: Array = TR[k]
		if Vector2(c.x - q[0], c.y - q[1]).length() < q[2]: return [q[3], tr_pan(i) * Vector3(q[0], 0, -q[1]), ""]
	return [10, tr_pan(i) * Vector3(0, 0, .02), ""]
func atterrit(q: Dictionary, tr2: Array) -> void:
	if not q.m: return
	marque(tr2[0], tr2[1] + Vector3(0, .25, .1)); Son.joue("bravo" if tr2[0] == 100 else "piece", .5 + tr2[0] * .003)
func cible_test() -> Vector3: return tr_pan(0) * Vector3(0, 0, -.83)
