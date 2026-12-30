class_name JeuPiste extends JeuJets
## Rouler une boule sur une piste qui finit en tremplin : skeeball et course de chevaux
const HP := .62; const ZD := -.55; const ZT := -2.55; const LP := .74; const HT := .30; const PB := .62 # pente du panneau
func tr_pan(i: int) -> Transform3D: return Transform3D(Forme.rot(PB), Vector3(x_de(i), HP + .16, ZT - .42)) # x : travers, -z : vers le haut du panneau
func _piste(f: Forme, i: int) -> void:
	var x := x_de(i); var c := coul(i); f.bloc(Vector3(x, HP - .06, (ZD + ZT) / 2), Vector3(LP, .10, absf(ZT - ZD)), Color(.90, .70, .46), "vernis", .01); f.bloc(Vector3(x, (HP - .11) / 2, (ZD + ZT) / 2), Vector3(LP + .1, HP - .11, absf(ZT - ZD)), c.darkened(.35), "laque", .02)
	for s: float in [-1.0, 1.0]: f.bloc(Vector3(x + s * (LP / 2 + .05), HP + .02, (ZD + ZT) / 2 - .1), Vector3(.10, .20, absf(ZT - ZD) + .3), c, "laque", .02); f.boite(Vector3(x + s * (LP / 2 + .05), HP + .122, (ZD + ZT) / 2 - .1), Vector3(.03, .006, absf(ZT - ZD) + .2), Color(1, .88, .5), "lum")
	for k in 7: var u0 := k / 7.0; var u1 := (k + 1) / 7.0; f.quad(Vector3(x - LP / 2, HP - .01 + u0 * u0 * .16, ZT - u0 * .34), Vector3(x + LP / 2, HP - .01 + u0 * u0 * .16, ZT - u0 * .34), Vector3(x + LP / 2, HP - .01 + u1 * u1 * .16, ZT - u1 * .34), Vector3(x - LP / 2, HP - .01 + u1 * u1 * .16, ZT - u1 * .34), Color(.80, .58, .36), "vernis")
	for k in 3: f.plaque(PackedVector2Array([Vector2(-.05, 0), Vector2(0, .10), Vector2(.05, 0), Vector2(0, .03)]), .002, Vector3(x, HP - .008, ZD - .5 - k * .35), c, "laque", Forme.rot(-PI / 2))
func objet(i: int) -> Mesh: var f := Forme.new(); f.sphere(Vector3.ZERO, .045, coul(i).lerp(Color(.7, .45, .28), .25), "vernis", 20); f.anneau(Vector3.ZERO, .0452, .0025, Kit.CR, "vernis", Forme.rot(.4), 26, 5); return f.maillage()
func offre() -> Transform3D: return Transform3D(Basis.IDENTITY, Vector3(x_de(moi) + LP / 2 + .05, HP + .17, ZD - .1))
func mul() -> float: return 1.25
func regle_jet(q: Dictionary) -> void: q["ph"] = 0; q["r"] = 0.0; q.v = Vector3(q.v.x * .7, q.v.y, minf(q.v.z, -1.2))
## 0 : en l'air vers la piste ; 1 : roule ; 2 : vole vers le panneau ; 3 : tombe dans le trou
func pas(q: Dictionary, dt: float) -> bool:
	var x := x_de(q.i); var a: Vector3 = q.p
	match int(q.ph):
		0:
			q.v.y -= dec.gravite() * dt; q.p += q.v * dt
			if q.p.y < HP + .036 and absf(q.p.x - x) < LP / 2 + .1 and q.p.z < ZD + .1: q.p.y = HP + .036; q.ph = 1; q.v = Vector3(q.v.x, 0, -minf(Vector2(q.v.x, q.v.z).length(), 9.0)); Son.ici("bois", q.p, .5); Son.ici("roule", q.p, .7)
			elif q.p.y < .05: return false
		1:
			q.v *= 1 - .12 * dt; q.p += q.v * dt; var lx := LP / 2 - .045
			if absf(q.p.x - x) > lx: q.p.x = x + signf(q.p.x - x) * lx; q.v.x *= -.6; Son.ici("bande", q.p, .3)
			if q.p.z < ZT:
				q.ph = 2
				q.t0 = q.t
				var v := absf(q.v.z)
				var s := (v * v - 6.0) * .038
				q["c"] = Vector2(clampf(q.p.x - x + q.v.x * .25, -.33, .33), s)
				q["o"] = q.p
				q["du"] = clampf(.28 + s * .22, .25, .6)
				if s < 0:
					q.v.z = 1.0
					q.ph = 4
					Son.ici("oh", q.p, .25)
		2:
			var u: float = minf((q.t - q.t0) / q.du, 1); var c: Vector2 = q.c; var haut := longueur(); var ar := tr_pan(q.i) * Vector3(c.x, .045, -minf(c.y, haut)); q.p = (q.o as Vector3).lerp(ar, u) + Vector3(0, sin(u * PI) * (.12 + c.y * .16), 0)
			if u >= 1:
				q.ph = 3
				q.t0 = q.t
				Son.ici("bois", q.p, .7)
				var tr2 := trou(q.i, c)
				q["tr"] = tr2
				if q.m or j[q.i].ordi:
					atterrit(q, tr2)
		3:
			var u: float = (q.t - q.t0) / .35; var c3: Vector3 = q.tr[1]; q.p = q.p.lerp(c3 + Vector3(0, -.06 * u, 0), 1 - exp(-dt * 14)); return u < 1.3
		4: q.p += q.v * dt; q.v.y = -.2; return q.p.z < ZD + .1 and q.t < 6
	q.b = (Basis(Vector3.RIGHT, -Vector2(q.p.x - a.x, q.p.z - a.z).length() / .045) * (q.b as Basis)).orthonormalized(); return q.t < 8
func longueur() -> float: return 1.25
func trou(_i: int, _c: Vector2) -> Array: return [0, Vector3.ZERO, ""] # [valeur, point monde, texte]
func atterrit(_q: Dictionary, _t: Array) -> void: pass
func plat() -> Dictionary: return {"m": "lance", "cam": Vector3(0, 1.62, .25), "pitch": -.30, "fov": 46.0, "suit": .04}
func bas_jet() -> float: return HP + .10
func jet(p: Vector3, c: Vector3, f: float) -> Vector3:
	var q := tr_pan(moi).affine_inverse() * c; var s := clampf(-q.z, .0, longueur()); var v := sqrt(maxf(s / .038 + 6.0, 6.3)) * (1 + .12 * .25); var tz := absf(ZT - p.z) / v; return Vector3((clampf(q.x, -.3, .3) + x_de(moi) - p.x) / (tz + .25) / .7, .2, -v * (1 + (f - 1) * .8))
func vise_point(pl: Plat) -> Vector3: var tp := tr_pan(moi); var c := pl.sur_plan(Plane(tp.basis.y, tp.origin)); var q := tp.affine_inverse() * c; return tp * Vector3(clampf(q.x, -.33, .33), .01, clampf(q.z, -longueur(), .0))
