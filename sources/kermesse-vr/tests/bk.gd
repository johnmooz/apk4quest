extends "res://tests/robot.gd"
var np := 0
func _process(_d: float) -> void:
	np += 1
	if not g or not g.lance or np % 30: return
	match g.id:
		"ping": print(g.ph, " serv ", g.serv, " vers ", g.vers, " reb ", g.rebonds, " p ", g.p, " v ", g.v, " tenue ", g.tenue, " raq ", g.hq[0].back(), " sc ", g.sc)
		"flipper": print("bil ", g.bil.map(func(b: Dictionary) -> Array: return [b.p, b.v]), " ch ", g.charge, " a ", d.a, " rest ", g.restant)
		"billard": print(g.ph, " c ", g.courant, " t ", g.t_ph, " verrou ", g.verrou, " offs ", g.offs, " ov ", g.ov, " max ", g.tire_max)
		"balltrap":
			if g.pl.size():
				print(g.pl[0].n.position, g.pl[0].v, " gun ", g.fus.global_position, -g.fus.global_basis.z, " coups ", g.coups, " gach ", d.gach)
