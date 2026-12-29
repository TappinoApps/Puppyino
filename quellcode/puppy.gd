class_name Puppy
extends Node2D
## Eine Figur (Welpe oder Baby): ein Bild aus mehreren Lagen, das sich von selbst bewegt.
## Alle Figuren haben dieselbe Massform, darum passt jede Aufgabe zu jeder Figur.

var body: Node2D
var head: Node2D
var face: Node2D
var pic: Sprite2D                ## das ganze Bild der Figur
var _mat: ShaderMaterial
var _k := 1.9                   ## Bildpunkte der Vorlage je Figurenmass
var _tex := {}
var _shown := {}
const NECK := Vector2(0, -215)

var look := Vector2.ZERO        ## Blickrichtung, -1..1
var sad := false                ## braucht Trost
var asleep := false
var drowsy := false             ## die Augen fallen immer wieder zu
var wide := false               ## Mund weit offen beim Zahnarzt
var wag := 1.0                  ## Tempo des Schwanzwedelns
var _look_now := Vector2.ZERO
var _time := 0.0
var _phase := 0.0
var _blink := 2.0
var _happy := 0.0
var _munch := 0.0
var _nibble := 0.0
var _shake := 0.0
var _kind := "dog"
var _gape := 0.0
var _yawn := 0.0
var _tickle := 0.0              ## wird gekitzelt: zappelt und lacht
var _pet := 0.0                 ## wird gestreichelt: geniesst mit geschlossenen Augen
var _twitch := Vector2.ZERO     ## Zucken der Ohren, links und rechts
var _bounce := 0.0              ## Stauchen und Strecken, schwingt aus
var _bounce_speed := 0.0
var _jump: Tween
var _lean := 0.0                ## 1 = Kopf ueber dem Napf
var _meta: Dictionary
var worn := { hut = "", brille = "", kleid = "", hose = "" }   ## was die Figur traegt
var _on := ["hut", "brille", "kleid", "hose"]   ## welche Plaetze gerade zu sehen sind
const OVER_TROUSERS := ["tutu", "regen"]   ## nur diese Oberteile fallen auch ueber die Latzhose


func _init(kind := "dog") -> void:
	_kind = kind
	_meta = JSON.parse_string(FileAccess.get_file_as_string("res://bild/figuren.json"))[kind]
	_k = _meta.k
	pic = Sprite2D.new()
	pic.texture = _blank()
	pic.centered = false
	pic.scale = Vector2.ONE * (1200.0 / _k)
	pic.position = Vector2(-600.0, -1105.0) / _k
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://figur.gdshader")
	pic.material = _mat
	add_child(pic)
	# Unsichtbare Gelenke: daran haengen Schaum, Matsch, Pflaster und Zahnmonster.
	body = _joint(self, Vector2.ZERO)
	head = _joint(self, NECK)
	face = _joint(head, Vector2.ZERO)
	_layer("base", "base")
	for p in _meta.shader:
		var v = _meta.shader[p]
		_mat.set_shader_parameter(p, int(v) if v is float else Vector2(v[0], v[1]) if v.size() == 2 else Vector4(v[0], v[1], v[2], v[3]))
	_mat.set_shader_parameter("neck", Vector2(512.0, 975.0 + NECK.y * _k))


static var _white: Texture2D
static func _blank() -> Texture2D:
	if _white == null:
		var im := Image.create(1, 1, false, Image.FORMAT_RGBA8)
		im.fill(Color.WHITE)
		_white = ImageTexture.create_from_image(im)
	return _white


func _joint(parent: Node2D, at: Vector2) -> Node2D:
	var n := Node2D.new()
	n.position = at
	parent.add_child(n)
	return n


## Legt ein Teilbild in eine Lage; ein leerer Name macht die Lage frei.
func _layer(slot: String, art: String, rect: Variant = null) -> void:
	if _shown.get(slot, "") == art:
		return
	_shown[slot] = art
	if slot != "base":
		_mat.set_shader_parameter("on_" + slot, art != "")
	if art == "":
		return
	if not _tex.has(art):
		_tex[art] = load("res://bild/%s_%s.webp" % [_kind, art])
	var r: Array = rect if rect != null else _meta.r[art]
	_mat.set_shader_parameter("t_" + slot, _tex[art])
	_mat.set_shader_parameter("r_" + slot, Vector4(r[0], r[1], r[2], r[3]))


## Zaehne, auf denen beim Zahnarzt die Bakterien sitzen, in Figurenmassen.
func teeth() -> Array[Vector2]:
	var r: Array[Vector2] = []
	for p in _meta.zahn:
		r.append(Vector2(p[0], p[1]))
	return r


## Mundmitte in Figurenmassen, normal oder weit offen beim Zahnarzt.
func mouth_y(open_wide := false) -> float:
	return _meta.wide_y if open_wide else _meta.mouth_y


func be_happy(seconds := 1.5) -> void:
	_happy = maxf(_happy, seconds)


func munch(seconds: float) -> void:
	_munch = seconds


## Knabbern, ohne den Kopf zum Napf zu senken.
func nibble(seconds: float) -> void:
	_nibble = seconds


func shake(seconds := 1.0) -> void:
	_shake = seconds


## Mund kurz oeffnen, zum Beispiel fuer den Loeffel.
func gape(seconds: float) -> void:
	_gape = seconds


func yawn(seconds := 1.4) -> void:
	_yawn = seconds


## Wird gekitzelt: zappelt und lacht.
func tickle(seconds := 0.9) -> void:
	_tickle = maxf(_tickle, seconds)
	be_happy(seconds)


## Wird gestreichelt, solange das immer wieder aufgerufen wird.
func pet(seconds := 0.45) -> void:
	_pet = maxf(_pet, seconds)


func petted() -> bool:
	return _pet > 0.0


## Ein Ohr zuckt; -1 links, 1 rechts.
func twitch(side: float) -> void:
	if side < 0.0:
		_twitch.x = 1.0
	else:
		_twitch.y = 1.0


## Stupst den Koerper federnd zusammen.
func squash(strength := 1.0) -> void:
	_bounce_speed -= 1.5 * strength


## Grosse Freude: mehrere Spruenge, jeder federt nach.
func jump_for_joy(hops := 3) -> void:
	if has_meta("hop") or _shake > 0.0:
		return
	set_meta("hop", true)
	var y := position.y
	var t := create_tween()
	_jump = t
	for i in hops:
		var high := 62.0 if i % 2 == 0 else 40.0
		t.tween_callback(squash.bind(-0.7))
		t.tween_property(self, "position:y", y - high, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.tween_property(self, "position:y", y, 0.17).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_callback(squash.bind(1.0))
		t.tween_interval(0.07)
	t.tween_callback(func(): remove_meta("hop"))


## Beendet angefangene Spruenge, bevor die Figur woanders hingesetzt wird.
func settle() -> void:
	if _jump:
		_jump.kill()
	remove_meta("hop")
	_tickle = 0.0
	_pet = 0.0


## Huepft in kleinen Spruengen zu einem Punkt.
func travel(to: Vector2, hops: int, seconds: float) -> Tween:
	var from := position
	var t := create_tween()
	t.tween_method(func(k: float):
		position = from.lerp(to, k) + Vector2(0, -absf(sin(k * PI * hops)) * 46.0), 0.0, 1.0, seconds)
	return t


func hop() -> void:
	var y := position.y
	if has_meta("hop") or _shake > 0.0:
		return
	set_meta("hop", true)
	squash(-0.6)
	var t := create_tween()
	_jump = t
	t.tween_property(self, "position:y", y - 45, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "position:y", y, 0.2).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	t.tween_callback(func(): remove_meta("hop"))


func _process(delta: float) -> void:
	_time += delta
	_happy = maxf(0.0, _happy - delta)
	_munch = maxf(0.0, _munch - delta)
	_nibble = maxf(0.0, _nibble - delta)
	_shake = maxf(0.0, _shake - delta)
	_yawn = maxf(0.0, _yawn - delta)
	_gape = maxf(0.0, _gape - delta)
	_tickle = maxf(0.0, _tickle - delta)
	_pet = maxf(0.0, _pet - delta)
	_twitch = _twitch.move_toward(Vector2.ZERO, delta * 2.2)
	# Feder: gleicht sich auch bei wenigen Bildern pro Sekunde sicher aus.
	var part := minf(delta, 0.1) / 4.0
	for i in 4:
		_bounce_speed += (-260.0 * _bounce - 13.0 * _bounce_speed) * part
		_bounce = clampf(_bounce + _bounce_speed * part, -0.14, 0.14)
	_blink -= delta
	if _blink < -0.13:
		_blink = randf_range(2.0, 4.5)

	var excited := wag * (2.2 if _happy > 0.0 or _munch > 0.0 else 1.0)
	if asleep:
		excited = 0.12
	elif sad:
		excited *= 0.45
	_phase += delta * 5.5 * excited
	var wagging := sin(_phase) * 0.2 + 0.04

	var breath := sin(_time * (1.3 if asleep else 2.2)) * (1.8 if asleep else 1.0)
	var stretch := Vector2(1.0 - _bounce * 0.8, 1.0 + _bounce)
	body.scale = Vector2(1.0 - breath * 0.006, 1.0 + breath * 0.012) * stretch

	_look_now = _look_now.lerp(look.limit_length(1.0), 1.0 - exp(-delta * 7.0))
	var rot := _look_now.x * 0.07 + sin(_time * 1.1) * 0.02
	var pos := NECK + Vector2(_look_now.x * 7.0, _look_now.y * 6.0 - breath * 2.5)
	if _munch > 0.0:
		_lean = minf(1.0, _lean + delta * 6.0)
		rot *= 0.4
	else:
		_lean = maxf(0.0, _lean - delta * 5.0)
	pos.y += _lean * (78.0 + absf(sin(_time * 11.0)) * 14.0)
	if asleep:
		rot = 0.09
		pos.y += 10.0
	if _yawn > 0.0:
		rot -= 0.06
		pos.y -= 8.0
	if _shake > 0.0:
		rot = sin(_time * 34.0) * 0.16
		body.rotation = sin(_time * 34.0 + 1.2) * 0.05
	else:
		body.rotation = 0.0
	if _tickle > 0.0 and _shake <= 0.0:
		var k := minf(1.0, _tickle * 3.0)
		body.rotation = sin(_time * 25.0) * 0.032 * k
		rot += sin(_time * 25.0 + 1.0) * 0.05 * k
		pos.y += absf(sin(_time * 25.0)) * 5.0 * k
	elif _pet > 0.0:
		rot += signf(_look_now.x) * 0.05 + sin(_time * 2.4) * 0.03
		pos.y += 5.0
	head.position = pos * stretch
	head.rotation = rot
	head.scale = stretch
	face.position = _look_now * Vector2(9.0, 6.0)
	var flap := sin(_time * 34.0 - 0.8) * 0.4 if _shake > 0.0 else sin(_phase * 0.5) * 0.03
	var joy := 0.1 if _happy > 0.0 else 0.0
	pic.rotation = body.rotation
	pic.scale = stretch * (1200.0 / _k)
	pic.position = (Vector2(-600.0, -1105.0) / _k * stretch).rotated(body.rotation)
	_mat.set_shader_parameter("hpos", (pos - NECK) * _k)
	_mat.set_shader_parameter("hrot", rot)
	_mat.set_shader_parameter("look", face.position * _k)
	_mat.set_shader_parameter("breath", breath)
	var ears := Vector2(sin(_twitch.x * 19.0) * _twitch.x, sin(_twitch.y * 19.0) * _twitch.y) * 0.32
	_mat.set_shader_parameter("ears", (Vector2(flap - rot * 0.6 + joy, flap - rot * 0.6 - joy) + ears) * float(_meta.flap))
	_mat.set_shader_parameter("tail", wagging * float(_meta.wag))
	_mat.set_shader_parameter("lean", _lean > 0.05)

	var opened := _happy > 0.0 or ((_munch > 0.0 or _nibble > 0.0) and sin(_time * 22.0) > 0.0)
	if asleep:
		opened = false
	elif _yawn > 0.0 or _gape > 0.0:
		opened = true
	var worried := sad and not opened and not wide and _happy <= 0.0
	var e := "e_sad" if worried else ""
	if _shake > 0.0 or _blink < 0.0:
		e = "e_closed"
	if _happy > 0.0 and _shake <= 0.0:
		e = "e_happy"
	if _pet > 0.0 and _shake <= 0.0:
		e = "e_happy"
	if asleep or _yawn > 0.0 or drowsy and sin(_time * 2.6) > -0.45:
		e = "e_closed"
	_layer("eye", e)
	_layer("mouth", "m_wide" if wide else "m_sad" if worried else "" if not opened else "m_happy" if _happy > 0.0 else "m_open")


func is_baby() -> bool:
	return _kind in ["mia", "ben", "lin"]


## Zieht etwas an; ein leerer Name zieht es wieder aus.
func wear(slot: String, id: String) -> void:
	worn[slot] = id
	_order()


## Reihenfolge am Koerper: Hose, dann Oberteil; nur die Latzhose kommt ueber das Oberteil.
func _order() -> void:
	var on := {}
	for slot in worn:
		on[slot] = worn[slot] if slot in _on else ""
	var bib: bool = on.hose == "latz" and not on.kleid in OVER_TROUSERS
	_layer("low", on.kleid if bib else on.hose)
	_layer("top", on.hose if bib else on.kleid)
	_layer("hat", on.hut)
	_layer("glass", on.brille)
	_layer("cut", on.hut + "_weg" if on.hut != "" and _meta.r.has(on.hut + "_weg") else "")
	# Nur was gerade getragen wird, bleibt im Speicher.
	for art in _tex.keys():
		if not art in _shown.values() and not art.begins_with("e_") and not art.begins_with("m_"):
			_tex.erase(art)


## Beim Baden, Buersten und bei Arztbesuchen liegen die Sachen kurz auf der Seite.
func show_clothes(slots: Array) -> void:
	_on = slots
	_order()
