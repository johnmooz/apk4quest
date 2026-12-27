extends Node
## Réseau gratuit sans compte : les casques se retrouvent sur un serveur de messages public grâce au code.
## Le premier chiffre du code indique le serveur, les suivants le salon.
signal recu(type: String, de: int, data: Variant)
signal etat_change(e: String)
const SERV := [["broker.hivemq.com", 1883, "wss://broker.hivemq.com:8884/mqtt"], ["broker.emqx.io", 1883, "wss://broker.emqx.io:8084/mqtt"], ["test.mosquitto.org", 1883, "wss://test.mosquitto.org:8081/mqtt"]]
var serv: Array = SERV
var id := 0
var code := ""
var hote := false
var etat := "off" # off, connexion, ok, echec
var tcp: StreamPeerTCP
var ws: WebSocketPeer
var buf := PackedByteArray()
var phase := ""
var t0 := 0.0
var tping := 0.0
var trx := 0.0
var essais: Array = []
var ess := 0
var q_dns := -1
var retour := false
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; randomize(); id = randi() & 0x7fffffff | 1
func now() -> float: return Time.get_ticks_msec() * .001
func heberger() -> void:
	ferme(); hote = true; essais.clear()
	for s in serv.size(): essais.append([s, 0]); 
	for s in serv.size(): essais.append([s, 1])
	ess = 0; code = ""; _essaie()
func rejoindre(c: String) -> void:
	ferme(); hote = false; code = c; var s := int(c[0]) - 1
	if s < 0 or s >= serv.size(): _etat("echec"); return
	essais = [[s, 0], [s, 1], [s, 0]]; ess = 0; _essaie()
func _etat(e: String) -> void:
	if e != etat: etat = e; etat_change.emit(e)
func ferme() -> void:
	if phase == "ok":
		_brut(PackedByteArray([0xE0, 0]))
		if tcp:
			tcp.poll()
			if ws:
				ws.poll()
	if tcp: tcp.disconnect_from_host()
	if ws: ws.close()
	tcp = null; ws = null; phase = ""; buf.clear(); etat = "off"; retour = false
func _essaie() -> void:
	if tcp: tcp.disconnect_from_host()
	if ws: ws.close()
	tcp = null; ws = null; buf.clear()
	if ess >= essais.size():
		if retour: ess = 0
		else: phase = ""; _etat("echec"); return
	_etat("connexion"); t0 = now(); var e: Array = essais[ess]; var s: Array = serv[e[0]]
	if e[1] == 0: phase = "dns"; q_dns = IP.resolve_hostname_queue_item(s[0], IP.TYPE_IPV4)
	else:
		ws = WebSocketPeer.new(); ws.supported_protocols = PackedStringArray(["mqtt"]); ws.inbound_buffer_size = 1 << 18; ws.outbound_buffer_size = 1 << 18
		if ws.connect_to_url(s[2]) != OK: ess += 1; _essaie.call_deferred(); return
		phase = "tcp"
func _process(_dt: float) -> void:
	if phase == "": return
	var t := now()
	if phase == "dns":
		var st := IP.get_resolve_item_status(q_dns)
		if st == IP.RESOLVER_STATUS_DONE:
			var ip := IP.get_resolve_item_address(q_dns); IP.erase_resolve_item(q_dns); tcp = StreamPeerTCP.new()
			if ip == "" or tcp.connect_to_host(ip, serv[essais[ess][0]][1]) != OK: ess += 1; _essaie(); return
			phase = "tcp"
		elif st == IP.RESOLVER_STATUS_ERROR or t - t0 > 5: IP.erase_resolve_item(q_dns); ess += 1; _essaie(); return
		else: return
	var ouvert := false
	if tcp:
		tcp.poll()
		ouvert = tcp.get_status() == StreamPeerTCP.STATUS_CONNECTED
		if tcp.get_status() == StreamPeerTCP.STATUS_ERROR:
			_perdu()
			return
	if ws:
		ws.poll()
		ouvert = ws.get_ready_state() == WebSocketPeer.STATE_OPEN
		if ws.get_ready_state() == WebSocketPeer.STATE_CLOSED:
			_perdu()
			return
	if phase == "tcp":
		if ouvert: _bonjour()
		elif t - t0 > 5: _perdu()
		return
	if not ouvert: _perdu(); return
	if tcp:
		var n := tcp.get_available_bytes()
		if n > 0:
			var r := tcp.get_data(n)
			if r[0] == OK:
				buf.append_array(r[1])
				trx = t
	if ws:
		while ws.get_available_packet_count() > 0: buf.append_array(ws.get_packet()); trx = t
	_lit()
	if phase == "mqtt" and t - t0 > 7: _perdu(); return
	if phase == "ok":
		if t - tping > 15: tping = t; _brut(PackedByteArray([0xC0, 0]))
		if t - trx > 40: _perdu()
func _perdu() -> void:
	if phase == "ok": retour = true; essais = [[int(code[0]) - 1, 0], [int(code[0]) - 1, 1]]; ess = 0
	else: ess += 1
	phase = ""; _essaie.call_deferred()
func _brut(p: PackedByteArray) -> void:
	if tcp: tcp.put_data(p)
	elif ws: ws.send(p, WebSocketPeer.WRITE_MODE_BINARY)
func _txt(s: String) -> PackedByteArray:
	var u := s.to_utf8_buffer(); var p := PackedByteArray([u.size() >> 8, u.size() & 255]); p.append_array(u); return p
func _paquet(h: int, corps: PackedByteArray) -> void:
	var p := PackedByteArray([h]); var n := corps.size()
	while true:
		var d := n % 128; n = n / 128
		if n > 0: d |= 128
		p.append(d)
		if n == 0: break
	p.append_array(corps); _brut(p)
func _bonjour() -> void:
	if tcp: tcp.set_no_delay(true)
	phase = "mqtt"; t0 = now(); trx = t0; var c := _txt("MQTT"); c.append_array([4, 2, 0, 60]); c.append_array(_txt("kvr%x%x" % [id, randi() & 0xffff])); _paquet(0x10, c)
func _sujet() -> String: return "kermessevr1/" + code
func _lit() -> void:
	var i := 0
	while buf.size() - i >= 2:
		var l := 0; var m := 1; var k := i + 1; var ok := false
		while k < buf.size() and k < i + 5:
			l += (buf[k] & 127) * m; m *= 128; k += 1
			if buf[k - 1] & 128 == 0: ok = true; break
		if not ok or buf.size() < k + l: break
		var ty := buf[i] >> 4
		if ty == 2:
			if buf[k + 1] != 0: _perdu(); return
			if hote and code == "": code = str(int(essais[ess][0]) + 1) + "%04d" % (randi() % 10000)
			var c := PackedByteArray([0, 1]); c.append_array(_txt(_sujet())); c.append(0); _paquet(0x82, c)
		elif ty == 9: phase = "ok"; tping = now(); retour = false; _etat("ok")
		elif ty == 3 and l > 2:
			var tl := (buf[k] << 8) | buf[k + 1]; var d := k + 2 + tl
			if (buf[i] >> 1) & 3: d += 2
			if d < k + l:
				var v: Variant = bytes_to_var(buf.slice(d, k + l))
				if v is Array and v.size() == 3 and v[0] is int and v[1] is String and v[0] != id: recu.emit(v[1], v[0], v[2])
		i = k + l
		if phase == "": return
	if i > 0: buf = buf.slice(i)
func envoie(type: String, data: Variant = null) -> void:
	if phase != "ok": return
	var c := _txt(_sujet()); c.append_array(var_to_bytes([id, type, data])); _paquet(0x30, c)
