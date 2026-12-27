extends Node
## Musiques, ambiances et bruitages
var mus: AudioStreamPlayer
var amb: AudioStreamPlayer
var pool: Array[AudioStreamPlayer3D] = []
var plat: Array[AudioStreamPlayer] = []
var c := {}
var ip := 0
var i2 := 0
var courante := ""
var v_mus := .6
var v_sfx := .9
var der := {}
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mus = AudioStreamPlayer.new(); add_child(mus); amb = AudioStreamPlayer.new(); add_child(amb)
	for i in 20:
		var p := AudioStreamPlayer3D.new(); p.unit_size = 5; p.max_db = 3; p.attenuation_filter_cutoff_hz = 20500; p.max_polyphony = 1; add_child(p); pool.append(p)
	for i in 6:
		var p := AudioStreamPlayer.new(); add_child(p); plat.append(p)
func _flux(n: String) -> AudioStream:
	if not c.has(n): c[n] = load("res://son/" + n + ".ogg") if ResourceLoader.exists("res://son/" + n + ".ogg") else null
	return c[n]
func volumes(m: float, s: float) -> void:
	v_mus = m; v_sfx = s; mus.volume_db = linear_to_db(max(.0001, m * .55)); amb.volume_db = linear_to_db(max(.0001, s * .35))
func musique(n: String) -> void:
	if n == courante: return
	courante = n; var f := _flux("mus_" + n)
	if f: f.loop = true; mus.stream = f; volumes(v_mus, v_sfx); mus.play()
	else: mus.stop()
func ambiance(n: String) -> void:
	var f := _flux("amb_" + n) if n != "" else null
	if f: f.loop = true; amb.stream = f; amb.play()
	else: amb.stop()
func joue(n: String, v := 1.0, h := 1.0) -> void:
	var f := _flux(n)
	if not f:
		return
	var p := plat[i2]; i2 = (i2 + 1) % plat.size(); p.stream = f; p.volume_db = linear_to_db(max(.0001, v * v_sfx)); p.pitch_scale = h; p.play()
func ici(n: String, pos: Vector3, v := 1.0, h := 1.0, mini := .04) -> void:
	var t := Time.get_ticks_msec() * .001
	if t - der.get(n, -9.0) < mini: return
	der[n] = t
	var f := _flux(n)
	if not f:
		return
	var p := pool[ip]; ip = (ip + 1) % pool.size(); p.stream = f; p.position = pos; p.volume_db = linear_to_db(clampf(v * v_sfx, .0001, 2)); p.pitch_scale = h * randf_range(.96, 1.04); p.play()
