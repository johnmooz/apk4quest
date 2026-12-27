extends Node
var app: Node; var a := {}
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for x: String in OS.get_cmdline_user_args():
		if x.begins_with("--"): a[x.get_slice("=", 0).substr(2)] = x.substr(x.find("=") + 1) if "=" in x else "1"
	go.call_deferred()
func photo(n: String) -> void:
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("/tmp/ess/" + n + ".png")
func mains_repos() -> void:
	var c: Transform3D = app.cam.global_transform
	for m: Main in app.mains:
		var s := -1.0 if m.g else 1.0; m.global_transform = c * Transform3D(Basis(), Vector3(s * .22, -.42, -.42)); m.vise = Transform3D(c.basis, m.global_position)
func go() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/ess"); Sauve.d.nom = a.get("nom", "Jonathan"); app.salon = [app.fiche_moi()]
	if a.has("script"):
		var n: Node = load("res://tests/" + a.script + ".gd").new(); n.set("app", app); n.set("a", a); add_child(n)
