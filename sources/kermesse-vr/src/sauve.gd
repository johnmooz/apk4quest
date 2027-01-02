extends Node
## Nom, réglages, choix par jeu et records gardés dans le casque
const F := "user://kermesse.json"
var d := {"nom": "", "coul": 0, "chap": 0, "mus": .6, "sfx": .8, "force": 1, "assis": false, "ombres": true, "gaucher": false, "quali": 1, "ecran": true, "img21": false, "opts": {}, "rec": {}, "decor": {}}
func _ready() -> void:
	d.quali = 1 if OS.has_feature("mobile") else 2
	if FileAccess.file_exists(F):
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(F))
		if j is Dictionary:
			for k: String in j:
				if d.has(k) and typeof(d[k]) == typeof(j[k]) or (d.get(k) is int and j[k] is float): d[k] = int(j[k]) if d[k] is int else j[k]
	if not d.img21: # première ouverture de cette version : image choisie selon le casque
		d.img21 = true
		if OS.has_feature("quest"): d.quali = 2 if "Quest 3" in OS.get_model_name() else 1
func garde() -> void:
	var f := FileAccess.open(F, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(d))
func opt(jeu: String, id: String, def: int) -> int:
	return int(d.opts.get(jeu, {}).get(id, def))
func met_opt(jeu: String, id: String, v: int) -> void:
	if not d.opts.has(jeu): d.opts[jeu] = {}
	d.opts[jeu][id] = v; garde()
## Renvoie vrai si c'est un nouveau record
func record(cle: String, nom: String, score: float, petit := false) -> bool:
	var r: Variant = d.rec.get(cle)
	if r == null or (score < r.s if petit else score > r.s):
		d.rec[cle] = {"s": score, "n": nom, "d": Time.get_date_string_from_system()}; garde(); return true
	return false
