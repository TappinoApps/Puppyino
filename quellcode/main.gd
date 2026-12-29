extends Node2D
## Puppyino: ein Tag mit dem Welpen oder einem Baby.
## Regeln: ein Finger genuegt, nichts kann misslingen, kein Text.

enum Mode { HOME, FEED, BATH, BRUSH, PLAY, SLEEP, MEET, MILK, BUBBLES, DOCTOR, DENTIST, DRESS, TEASE, CARROT, PARK, PEEK, MUSIC, SWING, POTTY }

## Reihenfolge des Tages; das Kind darf trotzdem alles jederzeit tun.
const DOG_DAY := ["feed", "bath", "brush", "dress", "park", "doctor", "dentist", "sleep"]
const CAT_DAY := ["feed", "bath", "brush", "dress", "park", "doctor", "dentist", "sleep"]
const BUNNY_DAY := ["feed", "bath", "brush", "dress", "park", "doctor", "dentist", "sleep"]
const DONKEY_DAY := ["feed", "bath", "brush", "dress", "park", "doctor", "dentist", "sleep"]
const LAMB_DAY := ["feed", "bath", "brush", "dress", "park", "doctor", "dentist", "sleep"]
const BABY_DAY := ["milk", "bath", "dress", "park", "doctor", "dentist", "sleep"]
## Auf dem Spielplatz darf jede Figur alles spielen.
const GAMES := ["play", "bubbles", "tease", "swing", "carrot", "peek", "music"]
const PARK_SLOTS := [
	Vector2(170, 335), Vector2(170, 565), Vector2(390, 450), Vector2(640, 125),
	Vector2(890, 450), Vector2(1110, 335), Vector2(1110, 565),
]
const FIGURES := ["dog", "mia", "ben", "lin", "cat", "bunny", "donkey", "lamb"]
const DAYS := { dog = DOG_DAY, cat = CAT_DAY, bunny = BUNNY_DAY, donkey = DONKEY_DAY, lamb = LAMB_DAY }
const CRUMBS := { cat = Color("f0a088"), bunny = Color("ff9a3c"), donkey = Color("e8c55a"), lamb = Color("7cc460") }
const VOICES := { dog = "yip", cat = "meow", bunny = "hase", donkey = "esel", lamb = "schaf" }
const YAWNS := { dog = "yawn_dog", cat = "yawn_cat", bunny = "yawn_bunny", donkey = "yawn_donkey", lamb = "yawn_lamb" }
const MODE_OF := {
	feed = Mode.FEED, bath = Mode.BATH, brush = Mode.BRUSH, play = Mode.PLAY, sleep = Mode.SLEEP,
	milk = Mode.MILK, bubbles = Mode.BUBBLES, doctor = Mode.DOCTOR, dentist = Mode.DENTIST, dress = Mode.DRESS, tease = Mode.TEASE, carrot = Mode.CARROT,
	park = Mode.PARK, peek = Mode.PEEK, music = Mode.MUSIC, swing = Mode.SWING, potty = Mode.POTTY,
	home = Mode.HOME, sun = Mode.HOME, friends = Mode.MEET,
}
const SCENES := {
	Mode.HOME: "room", Mode.FEED: "room", Mode.BATH: "bathroom", Mode.BRUSH: "room",
	Mode.PLAY: "garden", Mode.SLEEP: "bedroom", Mode.MEET: "garden", Mode.MILK: "room",
	Mode.BUBBLES: "garden", Mode.DOCTOR: "hospital", Mode.DENTIST: "dentist", Mode.DRESS: "room",
	Mode.TEASE: "room", Mode.CARROT: "garden",
	Mode.PARK: "garden", Mode.PEEK: "garden", Mode.MUSIC: "room", Mode.SWING: "garden", Mode.POTTY: "bathroom",
}
const DOCTOR_POS := Vector2(640, 588)
const DOCTOR_START := Vector2(1060, 440)
const POPS := 10
# Zahnmonsterchen, gemessen ab der Mundmitte
const TOOTH_ZOOM := 2.5           ## so nah geht es beim Zahnarzt heran
const HOME_POS := Vector2(640, 640)
const BATH_POS := Vector2(640, 598)
const BOWL_START := Vector2(1065, 575)
const BOWL_GOAL := Vector2(640, 634)
const TUB_POS := Vector2(640, 472)
const TOOL_START := Vector2(1080, 300)
const BED_POS := Vector2(640, 612)
const BLANKET_LOW := 520.0
const BLANKET_UP := 412.0
const LAMP_POS := Vector2(1080, 318)
const BALL_REST := Vector2(955, 625)
const THROWS := 3
const PAW := Vector2(35, -46)
const SLOTS := [
	Vector2(130, 148), Vector2(130, 362), Vector2(130, 576),
	Vector2(1150, 148), Vector2(1150, 362), Vector2(1150, 576), Vector2(345, 586), Vector2(948, 586),
]
const HOME_BTN := Vector2(120, 110)
const BOTTLE_START := Vector2(1065, 400)
## Am Bett steht rechts die Lampe, darum kommt der Schoppen von links.
const BOTTLE_BED := Vector2(205, 430)
## Geraeusche und wie viele Varianten es davon gibt.
const SOUNDS := {
	pop = 3, plop = 3, munch = 3, gulp = 3, yip = 4, giggle = 4, yawn = 1, yawn_dog = 1, yawn_cat = 1, yawn_bunny = 1, yawn_donkey = 1, yawn_lamb = 1, meow = 4, hase = 3, esel = 3, schaf = 3, purr = 1, mmh = 1, snore = 1,
	scrub = 3, splash = 3, brush = 3, shake = 1, chime = 1, boing = 2, heart = 1, lamp = 1, decke = 1,
	ton1 = 1, ton2 = 1, ton3 = 1, ton4 = 1, ton5 = 1, ton6 = 1, ton7 = 1, ton8 = 1, wusch = 1, busch = 1,
}
const BITES := 6
## Kleiderkiste: Platz an der Figur, Name, Ort am Bildschirm
const WARDROBE := [
	["hut", "krone", Vector2(95, 300)], ["hut", "muetze", Vector2(95, 455)], ["hut", "sonne", Vector2(95, 610)],
	["hut", "party", Vector2(240, 300)], ["hut", "feuer", Vector2(240, 455)], ["brille", "stern", Vector2(240, 610)],
	["kleid", "pulli", Vector2(1040, 300)], ["kleid", "pyjama", Vector2(1040, 455)], ["brille", "rund", Vector2(385, 610)],
	["kleid", "tutu", Vector2(1185, 300)], ["kleid", "held", Vector2(1185, 455)], ["kleid", "regen", Vector2(1185, 610)],
	["hose", "jeans", Vector2(1040, 610)], ["hose", "latz", Vector2(895, 610)], ["hose", "ringel", Vector2(895, 455)],
	["hose", "punkte", Vector2(895, 300)],
]
const DONE_BTN := Vector2(1160, 110)
const BEDS := [Vector2(170, 470), Vector2(330, 560), Vector2(150, 655), Vector2(1110, 470), Vector2(950, 560), Vector2(1130, 655)]
const FEATHER_START := Vector2(985, 330)
const CATCHES := 4
const BUSHES := [Vector2(290, 578), Vector2(640, 578), Vector2(990, 578)]
const HIDDEN_Y := 700.0           ## nur Haare oder Ohren schauen heraus
const FOUND_Y := 610.0
const FINDS := 4
const POTTY_START := Vector2(1010, 575)
const SOAP_START := Vector2(1040, 480)
const SEAT_Y := 618.0             ## Baby auf dem Toepfchen
const PUSHES := 4
const SWING_AT := Vector2(640, 62)
const ROPE := 540.0
const PULL := 110.0               ## so weit muss eine Karotte nach oben
const SAVE := "user://kleider.cfg"
# Schaumstellen; true = am Kopf, false = am Koerper. Augen bleiben frei.
const SPOTS := [
	[Vector2(-105, -385), true], [Vector2(-40, -405), true], [Vector2(40, -405), true],
	[Vector2(105, -385), true], [Vector2(-145, -315), true], [Vector2(145, -315), true],
	[Vector2(-125, -250), true], [Vector2(125, -250), true], [Vector2(0, -360), true],
	[Vector2(-55, -185), false], [Vector2(10, -170), false], [Vector2(65, -185), false],
	[Vector2(-75, -130), false], [Vector2(75, -130), false],
]
const MUD := [1, 3, 6, 11, 12]
const TUFTS := [0, 1, 2, 3, 4, 5, 6, 7, 12, 13]

var mode := Mode.MEET
var actors: Array[Dictionary] = []
var who := 0
var need: String:
	get: return actors[who].need
	set(v): actors[who].need = v
var day: Array:
	get: return DAYS.get(FIGURES[who], BABY_DAY)
## Knoepfe zuhause: der Tag und bei Babys dazu das Toepfchen.
var shown: Array:
	get: return day + ["potty"] if day == BABY_DAY else day
var bottle: Node2D
var milk: Node2D
var cup: Node2D
var toothbrush: Node2D
var tools := {}
var mercury: Node2D
var step := 0
var germs: Array[Dictionary] = []
var bubbles: Array[Dictionary] = []
var pops := 0
var greet := 0.0
var meet_shadows: Array[Sprite2D] = []
var busy := false
var stage: Node2D
var bg: Sprite2D
var back_layer: Node2D
var front_layer: Node2D
var fx: Node2D
var puppy: Puppy
var shadow: Sprite2D
var buttons := {}
var thought: Node2D
var hand: Sprite2D
var bowl: Node2D
var food: Sprite2D
var sponge: Sprite2D
var shower: Sprite2D
var tub: Array[Sprite2D] = []
var spots: Array[Dictionary] = []
var rinsing := false
var brush: Sprite2D
var plaster: Sprite2D
var scratch: Sprite2D
var worn_plaster: Sprite2D
var ring: Sprite2D
var ball: Sprite2D
var ball_shadow: Sprite2D
var ball_free := true
var throws := 0
var bed: Array[Sprite2D] = []
var blanket: Sprite2D
var lamp: Sprite2D
var glow: Sprite2D
var night: Polygon2D
var tucked := false
var asleep := false
var drunk := false               ## Schoppen am Bett ist leer
var on_blanket := false
var breaths := 0
var potty: Sprite2D
var potty_back: Sprite2D
var soap: Sprite2D
var cheers := 0                   ## so oft hat das Kind auf dem Toepfchen angefeuert
var potty_time := 0.0
var potty_in := 2                 ## nach so vielen Aufgaben meldet sich das Toepfchen
var bushes: Array[Sprite2D] = []
var hidden_in := 1
var bars: Array[Sprite2D] = []
var last_bar := {}                ## Finger -> zuletzt angeschlagener Stab
var frame: Sprite2D
var seat: Sprite2D
var ropes: Array[Line2D] = []
var swing := 0.0
var swing_speed := 0.0
var foods: Array[Sprite2D] = []
var feather: Node2D
var string: Line2D
var teased := 0.0                 ## wie weit die Feder seit dem letzten Sprung gewedelt wurde
var beds: Array[Dictionary] = []  ## Karottenbeet
var wardrobe: Array[Node2D] = []
var dress_index := -1             ## welches Teil der Finger gerade haelt
var dressed := 0                  ## wie viele Teile bei diesem Besuch angezogen wurden
var snore := 0.0
var music: AudioStreamPlayer
var fade: ColorRect
var fingers := {}
var held := -1
var grab := Vector2.ZERO
var moved := 0.0
var idle := 0.0
var clock := 0.0
var drip := 0.0
var scrub_sound := 0.0
var sounds := {}
var water: AudioStreamPlayer
var _hint: Tween
var last_touch := Vector2.ZERO    ## wo zuletzt ein Finger war; die Figuren schauen dorthin
var curious := 0.0                ## so lange schauen sie noch hin
var glance := Vector2.ZERO        ## Blick ins Zimmer, wenn niemand tippt
var glance_in := 2.0
var idea_in := 8.0                ## bis zur naechsten kleinen Idee der Figur
var petting := -1                 ## Finger, der die Figur gerade streichelt
var pet_way := 0.0
var pet_sound := 0.0
var tickles := 0                  ## so oft wurde schnell nacheinander gekitzelt
var tickled := 0.0


func _ready() -> void:
	randomize()
	stage = _node(self)
	bg = Sprite2D.new()
	bg.position = Vector2(640, 360)
	stage.add_child(bg)
	back_layer = _node(stage)
	shadow = _sprite("shadow", back_layer, HOME_POS + Vector2(0, -6))
	for i in FIGURES.size():
		var rig := Puppy.new(FIGURES[i])
		stage.add_child(rig)
		actors.append({ rig = rig, need = "milk" if rig.is_baby() else "feed", later = "milk", spots = [], scratch = null, worn = null })
		meet_shadows.append(_sprite("shadow", back_layer, _meet_pos(i) + Vector2(0, -6)))
		meet_shadows[i].scale *= 0.52
	# In der Auswahl sitzen die Tiere vorne, also werden sie zuletzt gezeichnet.
	for i in [0, 4, 7, 5, 6]:
		stage.move_child(actors[i].rig, -1)
	front_layer = _node(stage)
	fx = _node(stage)

	tub = [_sprite("tub_back", back_layer, TUB_POS), _sprite("tub_front", front_layer, TUB_POS + Vector2(0, 115))]
	bowl = _node(front_layer)
	_sprite("bowl", bowl)
	food = _sprite("food", bowl)
	foods.append(food)
	sponge = _sprite("sponge", front_layer, TOOL_START)
	shower = _sprite("shower", front_layer, TOOL_START)

	brush = _sprite("brush", front_layer, TOOL_START)
	plaster = _sprite("plaster", front_layer, BOWL_START)
	bottle = _tool("bottle", Vector2(0, 100))
	milk = _node(bottle)
	milk.position = Vector2(0, 204)
	_sprite("milk", milk, Vector2(0, -104))
	cup = _tool("cup", Vector2.ZERO)
	toothbrush = _tool("toothbrush", Vector2(75, 5))
	tools = { stetho = _tool("stetho", Vector2(0, -35)), thermo = _tool("thermo", Vector2(0, -82)), spoon = _tool("spoon", Vector2(55, 0)) }
	tools.thermo.rotation = 0.75
	mercury = _node(tools.thermo)
	mercury.position = Vector2(0, -52)
	_sprite("mercury", mercury, Vector2(0, -60))
	ring = _sprite("ring", front_layer)

	ball_shadow = _sprite("shadow", back_layer)
	ball_shadow.scale *= 0.35
	ball = _sprite("ball", front_layer, BALL_REST)

	bed = [_sprite("bed_back", back_layer, Vector2(640, 560)), _sprite("bed_front", front_layer, Vector2(640, 600))]
	blanket = _sprite("blanket", front_layer)
	blanket.centered = false
	blanket.offset = Vector2(-215, -20) * 1.6
	blanket.region_enabled = true
	front_layer.move_child(blanket, bed[1].get_index())
	front_layer.move_child(bottle, bed[1].get_index())
	glow = _sprite("glow", back_layer, LAMP_POS + Vector2(0, -50))
	lamp = _sprite("lamp", back_layer, LAMP_POS)
	night = Polygon2D.new()
	night.polygon = PackedVector2Array([Vector2(-2000, -2000), Vector2(3300, -2000), Vector2(3300, 2800), Vector2(-2000, 2800)])
	night.color = Color(0.07, 0.08, 0.26)
	front_layer.add_child(night)

	thought = _node(front_layer)
	thought.position = Vector2(905, 185)
	_sprite("thought", thought, Vector2(0, 20))
	for id in MODE_OF:
		if id in ["home", "sun", "friends"]:
			continue
		var t := _node(thought)
		t.name = id
		t.scale = Vector2.ONE * 0.9
		_icon(id, t)
		_button(id, SLOTS[0], 1.0)
		_icon(id, buttons[id])
	_button("friends", Vector2(365, 126), 0.8)
	_sprite("icon_friends", buttons.friends)
	_button("home", HOME_BTN, 0.8)
	_sprite("icon_home", buttons.home, Vector2(0, -4))
	_button("sun", HOME_BTN, 0.9)
	_sprite("icon_sun", buttons.sun)

	for at in BUSHES:
		bushes.append(_sprite("busch", front_layer, at))
	for i in 8:
		bars.append(_sprite("klang%d" % i, front_layer, Vector2(150 + i * 140, 580)))
	frame = _sprite("schaukel", back_layer, SWING_AT + Vector2(0, 310))
	for i in 2:
		var l := _rope(15.0)
		back_layer.add_child(l)
		ropes.append(l)
	seat = _sprite("sitz", back_layer)
	potty_back = _sprite("topf", back_layer)
	potty = _sprite("topf", front_layer)
	soap = _sprite("seife", front_layer, SOAP_START)
	string = _rope(8.0)
	front_layer.add_child(string)
	feather = _tool("feder", Vector2(0, 28))
	for at in BEDS:
		var b := { at = at, back = _sprite("beet", back_layer, at), carrot = _sprite("karotte", front_layer), front = null, out = 0.0, done = false }
		b.front = _sprite("beet_vorn", front_layer, at)
		b.carrot.centered = false
		b.carrot.region_enabled = true
		beds.append(b)
	_button("done", DONE_BTN, 0.95)
	_sprite("icon_fertig", buttons.done)
	_build_wardrobe()

	hand = _sprite("hand", fx)
	hand.visible = false
	hand.z_index = 5

	for a in actors:
		_dress(a)
	_load_clothes()

	var layer := CanvasLayer.new()
	add_child(layer)
	fade = ColorRect.new()
	fade.color = Color("fff6ea")
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(fade)

	for s in SOUNDS:
		var p := AudioStreamPlayer.new()
		p.stream = _sound(s, SOUNDS[s])
		p.max_polyphony = 3
		add_child(p)
		sounds[s] = p
	water = AudioStreamPlayer.new()
	var ws: AudioStreamWAV = load("res://audio/shower.wav")
	ws.loop_mode = AudioStreamWAV.LOOP_FORWARD
	ws.loop_end = int(ws.get_length() * ws.mix_rate)
	water.stream = ws
	add_child(water)
	music = AudioStreamPlayer.new()
	var ms: AudioStreamOggVorbis = load("res://audio/music.ogg")
	ms.loop = true
	music.stream = ms
	music.volume_db = -9.0
	add_child(music)
	music.play()

	get_viewport().size_changed.connect(_layout)
	_layout()
	_choose(0)
	_enter(Mode.MEET)
	create_tween().tween_property(fade, "color:a", 0.0, 0.5)


# --- Aufbau ---------------------------------------------------------------

func _node(parent: Node) -> Node2D:
	var n := Node2D.new()
	parent.add_child(n)
	return n


## Gedrehtes Seil; das Bild wiederholt sich der Laenge nach.
func _rope(width: float) -> Line2D:
	var l := Line2D.new()
	l.width = width
	l.texture = load("res://bild/seil.webp")
	l.texture_mode = Line2D.LINE_TEXTURE_TILE
	l.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	return l


## Gegenstand, dessen Ursprung nicht in der Bildmitte liegt (Sauger, Loeffelspitze ...).
func _tool(art: String, center: Vector2) -> Node2D:
	var n := _node(front_layer)
	_sprite(art, n, center)
	return n


## Matsch, Schaum, Fellbueschel und Pflaster fuer eine Figur.
func _dress(a: Dictionary) -> void:
	var rig: Puppy = a.rig
	var dog: bool = not rig.is_baby()
	a.scratch = _sprite("scratch", rig.body, PAW)
	a.scratch.visible = false
	a.worn = _sprite("plaster", rig.body, PAW)
	a.worn.scale *= 0.52
	a.worn.visible = false
	for i in SPOTS.size():
		var on_head: bool = SPOTS[i][1]
		var parent: Node2D = rig.head if on_head else rig.body
		var at: Vector2 = SPOTS[i][0] - (Vector2(0, -215) if on_head else Vector2.ZERO)
		var mud: Sprite2D = null
		if i in MUD:
			mud = _sprite("mud%d" % (i % 2), parent, at)
			mud.rotation = i * 1.3
			if not dog:
				mud.texture = _art("brei%d" % (i % 2))  # Babys sind mit Karottenbrei bekleckert
			mud.visible = false
		var tuft: Sprite2D = null
		if dog and i in TUFTS:
			tuft = _sprite("tuft" + _suffix(FIGURES[actors.find(a)]), parent, at)
			var out: Vector2 = (SPOTS[i][0] - Vector2(0, -300 if on_head else -130)).normalized()
			tuft.position += out * 14.0
			tuft.rotation = out.angle() + PI / 2.0
			tuft.visible = false
		var foam := _sprite("foam", parent, at)
		foam.rotation = i * 0.9
		foam.visible = false
		a.spots.append({ mud = mud, tuft = tuft, tuft_size = tuft.scale if tuft else Vector2.ONE, foam = foam, soap = 0.0, base = foam.scale * 1.15 })


func is_animal() -> bool:
	return not puppy.is_baby()


## Endung der Bilder, die es fuer Kaetzchen, Haeschen, Esel und Schaf eigens gibt.
func _suffix(kind: String) -> String:
	return "_" + kind if kind in ["cat", "bunny", "donkey", "lamb"] else ""


func _yawn_sound() -> void:
	sounds[YAWNS.get(FIGURES[who], "yawn")].play()


func _choose(i: int) -> void:
	who = i
	puppy = actors[i].rig
	scratch = actors[i].scratch
	worn_plaster = actors[i].worn
	spots.assign(actors[i].spots)


func _meet_pos(i: int) -> Vector2:
	var row: Vector2 = [Vector2(140, 705), Vector2(255, 508), Vector2(630, 508), Vector2(1005, 508), Vector2(385, 705), Vector2(875, 705), Vector2(1120, 705), Vector2(630, 705)][i]
	return row


func _voice() -> void:
	var player: AudioStreamPlayer = sounds[VOICES.get(FIGURES[who], "giggle")]
	player.pitch_scale = 1.0
	player.play()


## Neues Bild, wenn es eines gibt, sonst die bisherige Zeichnung. Beide haben dieselben Masse.
func _art(art: String) -> Texture2D:
	var neu := "res://bild/%s.webp" % art
	return load(neu if ResourceLoader.exists(neu) else "res://art/%s.svg" % art)


func _sprite(art: String, parent: Node, at := Vector2.ZERO) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = _art(art)
	s.scale = Vector2.ONE / 1.6
	s.position = at
	parent.add_child(s)
	return s


func _icon(id: String, parent: Node) -> void:
	match id:
		"feed":
			_sprite("bowl", parent).scale *= 0.62
			foods.append(_sprite("food", parent))
			foods[-1].scale *= 0.62
		"bath":
			_sprite("icon_tub", parent, Vector2(0, 6)).scale *= 0.82
		"brush":
			_sprite("brush", parent, Vector2(0, 4)).scale *= 0.78
		"play":
			_sprite("ball", parent).scale *= 1.0
		"milk":
			var b := _node(parent)
			b.rotation = 0.5
			b.scale = Vector2.ONE * 0.68
			_sprite("bottle", b, Vector2(0, 0))
			_sprite("milk", b, Vector2(0, 0))
		"bubbles":
			_sprite("bubble_big", parent, Vector2(-14, 10)).scale *= 0.75
			_sprite("bubble_big", parent, Vector2(38, -34)).scale *= 0.36
		"doctor":
			_sprite("stetho", parent).scale *= 0.72
		"dentist":
			_sprite("icon_tooth", parent)
		"tease":
			_sprite("icon_feder", parent)
		"carrot":
			_sprite("karotte", parent, Vector2(4, 2)).rotation = 0.35
		"park", "peek", "music", "swing":
			_sprite("icon_" + id, parent).scale *= 1.05
		"potty":
			_sprite("topf", parent, Vector2(0, 2)).scale *= 0.49
		"dress":
			_sprite("icon_kleid", parent)
		"sleep":
			_sprite("icon_sleep", parent).scale *= 0.95


func _button(id: String, at: Vector2, size: float) -> void:
	var b := _node(front_layer)
	b.position = at
	b.scale = Vector2.ONE * size
	b.set_meta("size", size)
	_sprite("button", b)
	buttons[id] = b


func _layout() -> void:
	stage.position = (get_viewport_rect().size - Vector2(1280, 720)) / 2.0
	# Auf breiten Bildschirmen ruecken die Knoepfe nach aussen, weg vom Welpen.
	var out := clampf(stage.position.x - 40.0, 0.0, 130.0)
	for i in wardrobe.size():
		wardrobe[i].position = WARDROBE[i][2] + Vector2(_wardrobe_shift(i), 0.0)
	if mode == Mode.PARK:
		for i in GAMES.size():
			buttons[GAMES[i]].position = PARK_SLOTS[i] + Vector2(signf(PARK_SLOTS[i].x - 640.0) * out, 0.0)
		return
	for i in shown.size():
		var at: Vector2 = SLOTS[i]
		buttons[shown[i]].position = at + Vector2(0.0 if i >= 6 else -out if i < 3 else out, 0.0)


func _wardrobe_shift(i: int) -> float:
	return clampf(stage.position.x - 40.0, 0.0, 110.0) * signf(WARDROBE[i][2].x - 640.0)


func _visible_rect() -> Rect2:
	return Rect2(-stage.position, get_viewport_rect().size)


# --- Ablauf ---------------------------------------------------------------

func _switch(to: Mode) -> void:
	if busy:
		return
	busy = true
	_stop_hint()
	var t := create_tween()
	t.tween_property(fade, "color:a", 1.0, 0.22)
	t.tween_callback(_enter.bind(to))
	t.tween_property(fade, "color:a", 0.0, 0.3)


func _enter(to: Mode) -> void:
	mode = to
	busy = false
	held = -1
	idle = 0.0
	step = 0
	pops = 0
	greet = 1.5
	rinsing = false
	tucked = false
	asleep = false
	drunk = false
	dress_index = -1
	dressed = 0
	on_blanket = false
	petting = -1
	curious = 0.0
	idea_in = 8.0
	ball_free = true
	throws = 0
	for b in bubbles:
		b.node.queue_free()
	bubbles.clear()
	for g in germs:
		if is_instance_valid(g.node):
			g.node.queue_free()
	germs.clear()
	for i in actors.size():
		var a: Dictionary = actors[i]
		a.rig.settle()
		a.rig.visible = mode == Mode.MEET or i == who
		a.rig.asleep = false
		a.rig.rotation = 0.0
		a.rig.drowsy = false
		a.rig.sad = false
		a.rig.wide = false
		a.rig.look = Vector2.ZERO
		a.rig.position = _meet_pos(i)
		a.rig.scale = Vector2.ONE * 0.57
		a.scratch.visible = false
		meet_shadows[i].visible = mode == Mode.MEET
		for s in a.spots:
			s.foam.visible = false
			if s.mud:
				s.mud.visible = false
			if s.tuft:
				s.tuft.visible = false
	for c in fx.get_children():
		if c != hand:
			c.queue_free()
	water.stop()
	music.volume_db = -9.0
	DisplayServer.screen_set_keep_on(true)
	bg.texture = _art(SCENES[mode])
	bg.scale = Vector2.ONE * (2040.0 / bg.texture.get_width())
	bg.position.x = 520.0 if SCENES[mode] == "garden" else 640.0   # der Apfelbaum macht Platz fuer das Beet
	var home := mode == Mode.HOME
	var bath := mode == Mode.BATH
	var bedtime := mode == Mode.SLEEP
	if mode != Mode.MEET:
		puppy.position = HOME_POS
		# Der Partyhut braucht oben Platz.
		puppy.scale = Vector2.ONE * (1.02 if puppy.worn.hut == "party" or mode == Mode.DRESS else 1.08 if FIGURES[who] in ["bunny", "donkey"] else 1.18)
	match mode:
		Mode.BATH:
			puppy.position = BATH_POS
			puppy.scale = Vector2.ONE * 1.05
		Mode.SLEEP:
			puppy.position = BED_POS
			puppy.scale = Vector2.ONE
		Mode.PLAY, Mode.BUBBLES, Mode.TEASE:
			puppy.scale = Vector2.ONE * 0.95
		Mode.POTTY:
			puppy.scale = Vector2.ONE
			puppy.position = Vector2(640, 660)
		Mode.PARK:
			puppy.position = Vector2(640, 685)
			puppy.scale = Vector2.ONE * 0.72
		Mode.PEEK:
			puppy.scale = Vector2.ONE * 0.72
			puppy.position = Vector2(BUSHES[1].x, FOUND_Y)
		Mode.MUSIC:
			puppy.scale = Vector2.ONE * 0.7
			puppy.position = Vector2(640, 500)
		Mode.SWING:
			puppy.scale = Vector2.ONE * 0.8
		Mode.DOCTOR:
			puppy.position = DOCTOR_POS
			puppy.scale = Vector2.ONE * 1.1
		Mode.DENTIST:
			# Ganz nah heran, der Mund ist in der Bildmitte.
			puppy.scale = Vector2.ONE * TOOTH_ZOOM
			puppy.position = Vector2(640, 430 - _mouth().y * TOOTH_ZOOM)
			puppy.wide = true
	var ill := mode == Mode.DOCTOR or home and need == "doctor"
	puppy.sad = ill
	scratch.visible = ill and is_animal()
	if scratch.visible:
		worn_plaster.visible = false
	for a in actors:
		a.rig.show_clothes(_visible_clothes())
	for i in wardrobe.size():
		wardrobe[i].visible = mode == Mode.DRESS
		wardrobe[i].scale = Vector2.ONE
	_show_worn()
	for f in foods:
		f.texture = _art("food" + _suffix(FIGURES[who]))
	potty.visible = mode == Mode.POTTY
	potty.position = POTTY_START
	potty.scale = Vector2.ONE / 1.6 * 1.1
	potty_back.scale = potty.scale
	potty_back.visible = false        # nur waehrend das Baby darauf sitzt
	potty.self_modulate.a = 1.0
	potty_back.position = POTTY_START
	soap.visible = false
	puppy.rotation = 0.0
	for b in bushes:
		b.visible = mode == Mode.PEEK
	for b in bars:
		b.visible = mode == Mode.MUSIC
	last_bar.clear()
	for n in [frame, seat, ropes[0], ropes[1]]:
		n.visible = mode == Mode.SWING
	swing = 0.0
	swing_speed = 0.0
	if mode == Mode.MUSIC:
		music.volume_db = -40.0
	feather.visible = mode == Mode.TEASE
	string.visible = feather.visible
	feather.position = FEATHER_START
	teased = 0.0
	for b in beds:
		b.out = 0.0
		b.done = false
		b.carrot.rotation = 0.0
		b.carrot.scale = Vector2.ONE / 1.6 * 1.1
		for n in [b.back, b.carrot, b.front]:
			n.visible = mode == Mode.CARROT
		_place_carrot(b)
	shadow.position.y = puppy.position.y - 6.0
	shadow.visible = mode in [Mode.POTTY, Mode.TEASE, Mode.CARROT, Mode.PARK, Mode.HOME, Mode.DRESS, Mode.FEED, Mode.BRUSH, Mode.PLAY, Mode.MILK, Mode.BUBBLES]
	for s in tub:
		s.visible = bath
	bowl.visible = mode == Mode.FEED
	bowl.position = BOWL_START
	bowl.scale = Vector2.ONE * 1.25
	food.visible = true
	food.scale = Vector2.ONE / 1.6
	food.position = Vector2.ZERO
	sponge.visible = bath
	sponge.position = TOOL_START
	shower.visible = false
	brush.visible = mode == Mode.BRUSH
	brush.position = TOOL_START + Vector2(0, 60)
	plaster.visible = false
	plaster.scale = Vector2.ONE * 1.25 / 1.6
	ring.visible = false
	bottle.visible = mode == Mode.MILK or bedtime and not is_animal()
	bottle.position = BOTTLE_BED if bedtime else BOTTLE_START
	bottle.rotation = 0.0
	bottle.scale = Vector2.ONE * 1.15
	milk.scale = Vector2.ONE
	cup.visible = false
	toothbrush.visible = mode == Mode.DENTIST
	toothbrush.position = Vector2(1000, 480)
	for id in tools:
		tools[id].visible = false
	ball.visible = mode == Mode.PLAY
	ball_shadow.visible = ball.visible
	ball.position = BALL_REST
	for s in bed:
		s.visible = bedtime
	blanket.visible = bedtime
	blanket.position = Vector2(640, BLANKET_LOW)
	_trim_blanket()
	lamp.visible = bedtime
	lamp.modulate = Color.WHITE
	glow.visible = bedtime
	glow.modulate.a = 1.0
	night.visible = bedtime
	night.modulate.a = 0.0
	for id in buttons:
		var b: Node2D = buttons[id]
		b.visible = home if id in shown or id == "friends" else mode == Mode.PARK if id in GAMES else (id == "home" and not home and mode != Mode.MEET)
		b.scale = Vector2.ONE * float(b.get_meta("size"))
	thought.visible = home
	for t in thought.get_children():
		if t is not Sprite2D:
			t.visible = str(t.name) == need
	_layout()
	for s in spots:
		s.soap = 0.0
		s.foam.visible = false
		if s.mud:
			s.mud.visible = home and need == "bath" or bath
			s.mud.modulate.a = 1.0
		if s.tuft:
			s.tuft.visible = home and need == "brush" or mode == Mode.BRUSH
			s.tuft.scale = s.tuft_size
	match mode:
		Mode.FEED, Mode.PLAY, Mode.MILK, Mode.BUBBLES, Mode.DRESS, Mode.TEASE, Mode.CARROT, Mode.PARK, Mode.MUSIC, Mode.SWING, Mode.POTTY:
			puppy.be_happy(0.8)
		Mode.DOCTOR:
			_bring(_step_tool())
		Mode.PEEK:
			_hide()
		Mode.DENTIST:
			for at in puppy.teeth():
				var g := _sprite("germ", puppy.face, at - Vector2(0, -215))
				g.scale *= 0.36
				germs.append({ node = g, left = 1.0, base = g.scale })
		Mode.BATH:
			sounds.splash.play()
			worn_plaster.visible = false
		Mode.SLEEP:
			puppy.yawn(1.5)
			_yawn_sound()


func _is_game() -> bool:
	return GAMES.any(func(id): return MODE_OF[id] == mode)


func _next() -> String:
	if mode == Mode.POTTY:
		return actors[who].later if need == "potty" else need
	if _is_game():
		return day[(day.find("park") + 1) % day.size()] if need == "park" else need
	for id in day:
		if MODE_OF[id] == mode:
			return day[(day.find(id) + 1) % day.size()]
	return need


func _finish() -> void:
	busy = true
	need = _next()
	if mode == Mode.POTTY:
		potty_in = randi_range(4, 6)
	elif not is_animal():
		# Ab und zu meldet sich zwischendurch das Toepfchen, die naechste Aufgabe wartet so lange.
		potty_in -= 1
		if potty_in <= 0 and need != "potty":
			actors[who].later = need
			need = "potty"
	var where := mode
	sounds.chime.play()
	_voice()
	puppy.be_happy(2.6)
	puppy.jump_for_joy(4)
	for i in 14:
		_burst("heart" if i % 2 else "star", Vector2(640 + randf_range(-210, 210), randf_range(130, 420)), i * 0.06)
	await get_tree().create_timer(2.8).timeout
	if mode == where:
		busy = false
		_switch(Mode.PARK if _is_game() else Mode.HOME)


func _eat() -> void:
	busy = true
	held = -1
	_stop_hint()
	var t := create_tween()
	t.tween_property(bowl, "position", BOWL_GOAL, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(0.15)
	t.tween_callback(puppy.munch.bind(BITES * 0.48 + 0.1))
	for i in BITES:
		var left := 1.0 - float(i + 1) / BITES
		t.tween_callback(sounds.munch.play)
		t.tween_callback(_crumbs)
		t.tween_property(food, "scale", Vector2(0.7 + 0.3 * left, left) / 1.6, 0.16)
		# Der Futterberg schrumpft zum Boden des Napfes hin.
		t.parallel().tween_property(food, "position:y", -10.0 * (1.0 - left), 0.16)
		t.tween_interval(0.32)
	t.tween_callback(func(): food.visible = false)
	t.tween_interval(0.2)
	t.tween_callback(_finish)


func _start_rinse() -> void:
	rinsing = true
	held = -1
	idle = 0.0
	_stop_hint()
	sounds.pop.play()
	for s in spots:
		s.soap = 1.0
	var t := create_tween()
	t.tween_property(sponge, "position", Vector2(1500, 200), 0.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	t.tween_callback(func():
		sponge.visible = false
		shower.visible = true
		shower.position = Vector2(1080, -200))
	t.tween_property(shower, "position", TOOL_START, 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)


func _dry() -> void:
	busy = true
	held = -1
	water.stop()
	_stop_hint()
	var t := create_tween()
	t.tween_property(shower, "position:y", -250.0, 0.35)
	t.tween_callback(func():
		shower.visible = false
		if is_animal():
			puppy.shake(1.1)
			sounds.shake.play()
		else:
			puppy.be_happy(1.4)
			sounds.splash.play()
		for i in 34:
			_fling(i * 0.028))
	t.tween_interval(1.25)
	t.tween_callback(_finish)


## Welches Instrument beim aktuellen Schritt im Spital dran ist.
func _step_tool() -> Node2D:
	var list: Array = [plaster, tools.stetho, tools.spoon] if is_animal() else [tools.stetho, tools.thermo, tools.spoon]
	return list[mini(step, 2)]


func _bring(t: Node2D) -> void:
	t.visible = true
	t.position = DOCTOR_START + Vector2(480, 0)
	if t == tools.thermo:
		mercury.scale = Vector2(1, 0.12)
	busy = true
	var tw := create_tween()
	tw.tween_property(t, "position", DOCTOR_START, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func():
		busy = false
		idle = 1.0
		ring.visible = mode == Mode.DOCTOR)


func _treat() -> void:
	busy = true
	held = -1
	_stop_hint()
	ring.visible = false
	var t: Node2D = _step_tool()
	var tw := create_tween()
	tw.tween_property(t, "position", _goal(), 0.2)
	if t == plaster:
		tw.parallel().tween_property(t, "scale", Vector2.ONE * 0.52 * puppy.scale.x / 1.6, 0.2)
		tw.tween_callback(func():
			scratch.visible = false
			worn_plaster.visible = true
			plaster.visible = false
			sounds.pop.play())
		tw.tween_interval(0.3)
	elif t == tools.stetho:
		for i in 4:
			tw.tween_callback(func():
				sounds.heart.play()
				_burst("heart", _goal() + Vector2(0, -20)))
			tw.tween_property(t, "scale", Vector2.ONE * 1.12, 0.12)
			tw.tween_property(t, "scale", Vector2.ONE, 0.5)
	elif t == tools.thermo:
		tw.tween_property(mercury, "scale:y", 1.0, 1.7).set_trans(Tween.TRANS_SINE)
		tw.tween_callback(sounds.pop.play)
		tw.tween_interval(0.5)
	else:
		tw.tween_callback(func():
			puppy.gape(0.6)
			sounds.gulp.play())
		tw.tween_interval(0.5)
	tw.tween_callback(func():
		t.visible = false
		puppy.be_happy(1.0)
		_voice()
		for i in 3:
			_burst("heart", _goal() + Vector2(randf_range(-70, 70), 0), i * 0.1))
	tw.tween_interval(1.0)
	tw.tween_callback(func():
		step += 1
		if step < 3:
			_bring(_step_tool())
		else:
			puppy.sad = false
			_finish())


func _drink() -> void:
	busy = true
	held = -1
	_stop_hint()
	var bedtime := mode == Mode.SLEEP
	var side := -1.0 if bedtime else 1.0
	var tw := create_tween()
	tw.tween_property(bottle, "position", _goal(), 0.2)
	tw.parallel().tween_property(bottle, "rotation", -0.35 * side, 0.2)
	for i in 6:
		tw.tween_callback(sounds.gulp.play)
		tw.tween_property(milk, "scale:y", 1.0 - (i + 1) / 6.0, 0.45 if bedtime else 0.3)
		tw.parallel().tween_property(bottle, "scale", Vector2.ONE * 1.19, 0.12)
		tw.tween_property(bottle, "scale", Vector2.ONE * 1.15, 0.16)
		if bedtime and i == 2:
			tw.tween_callback(func(): puppy.drowsy = true)
	tw.tween_property(bottle, "position", Vector2(640 + 860 * side, 500), 0.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	tw.tween_callback(_sleepy if bedtime else _finish)


## Satt und muede: jetzt fehlen nur noch Decke und Licht.
func _sleepy() -> void:
	if mode != Mode.SLEEP:
		return
	drunk = true
	bottle.visible = false
	busy = false
	idle = 1.5
	sounds.mmh.play()
	for i in 3:
		_burst("heart", Vector2(640 + (i - 1) * 90, 230), i * 0.12)


func _scrub_germs(amount: float) -> void:
	for g in germs:
		if g.left <= 0.0:
			continue
		if stage.to_local(g.node.global_position).distance_to(toothbrush.position) > 78.0:
			continue
		g.left -= amount
		g.node.scale = g.base * (0.55 + 0.45 * maxf(0.0, g.left))
		g.node.rotation = randf_range(-0.4, 0.4)
		if scrub_sound <= 0.0:
			scrub_sound = 0.28
			sounds.scrub.play()
			_bubble(toothbrush.position)
		if g.left <= 0.0:
			_burst("star", stage.to_local(g.node.global_position))
			sounds.plop.play()
			g.node.visible = false
	if germs.all(func(g): return g.left <= 0.0) and not cup.visible:
		# Zaehne sauber: jetzt ausspuelen.
		held = -1
		busy = true
		_stop_hint()
		cup.visible = true
		cup.position = Vector2(1500, 440)
		cup.rotation = 0.0
		cup.scale = Vector2.ONE * 1.25
		var tw := create_tween()
		tw.tween_property(toothbrush, "position", Vector2(1550, 300), 0.35)
		tw.tween_callback(toothbrush.hide)
		tw.tween_property(cup, "position", Vector2(1060, 440), 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func():
			busy = false
			idle = 1.0)


func _rinse_mouth() -> void:
	busy = true
	held = -1
	_stop_hint()
	var tw := create_tween()
	tw.tween_property(cup, "position", _goal() + Vector2(90, 20), 0.2)
	tw.parallel().tween_property(cup, "rotation", -0.7, 0.3)
	for i in 3:
		tw.tween_callback(sounds.gulp.play)
		tw.tween_interval(0.32)
	tw.tween_callback(func():
		cup.visible = false
		sounds.splash.play()
		for i in 9:
			_bubble(_goal() + Vector2(randf_range(-70, 70), 0)))
	tw.tween_interval(0.9)
	tw.tween_callback(func():
		for i in 5:
			_burst("star", _goal() + (puppy.teeth()[i] - _mouth()) * TOOTH_ZOOM, i * 0.12))
	tw.tween_interval(0.9)
	tw.tween_callback(func():
		puppy.wide = false
		_finish())


func _greet(i: int) -> void:
	busy = true
	_choose(i)
	_voice()
	puppy.be_happy(1.2)
	puppy.jump_for_joy(2)
	for a in actors:
		if a.rig != puppy:   # die anderen freuen sich mit
			a.rig.be_happy(0.8)
			a.rig.squash(0.8)
	for k in 4:
		_burst("heart", puppy.position + Vector2(randf_range(-80, 80), -300), k * 0.08)
	await get_tree().create_timer(0.8).timeout
	busy = false
	_switch(Mode.HOME)


func _pop_at(at: Vector2) -> bool:
	if busy:
		return false
	for b in bubbles:
		if at.distance_to(b.node.position) < 60.0 + 50.0 * b.size:
			bubbles.erase(b)
			sounds.plop.play()
			for i in 6:
				_spray(b.node.position)
			b.node.queue_free()
			pops += 1
			idle = 0.0
			puppy.be_happy(0.9)
			if pops % 3 == 0:
				_voice()
			if pops >= POPS:
				_finish()
			return true
	return false


func _throw(at: Vector2) -> void:
	ball_free = false
	_stop_hint()
	var side := signf(at.x - puppy.position.x)
	if at.distance_to(ball.position) < 130.0 or side == 0.0:
		side = -1.0 if throws % 2 == 0 else 1.0
		at = Vector2(640.0 + side * randf_range(330, 450), 600)
	var r := _visible_rect().grow(-150)
	at.x = clampf(at.x, r.position.x, r.end.x)
	if absf(at.x - 640.0) < 270.0:
		at.x = 640.0 + side * 270.0
	at.y = clampf(at.y, 575.0, 650.0)
	var from := ball.position
	sounds.boing.play()
	var t := create_tween()
	t.tween_method(func(k: float):
		ball.position = from.lerp(at, k) + Vector2(0, -sin(k * PI) * 330.0)
		ball.rotation += 0.12 * side, 0.0, 1.0, 0.75)
	t.tween_callback(sounds.boing.play)
	t.tween_method(func(k: float):
		ball.position = at + Vector2(side * 30.0 * k, -sin(k * PI) * 60.0), 0.0, 1.0, 0.3)
	await t.finished
	if mode != Mode.PLAY:
		return
	at = ball.position
	_voice()
	await puppy.travel(Vector2(at.x - side * 95.0, HOME_POS.y), 3, 0.95).finished
	if mode != Mode.PLAY:
		return
	ball.set_meta("carried", true)
	sounds.pop.play()
	puppy.be_happy(1.6)
	await puppy.travel(HOME_POS, 3, 1.05).finished
	ball.remove_meta("carried")
	if mode != Mode.PLAY:
		return
	throws += 1
	for i in 3:
		_burst("heart", puppy.position + Vector2(randf_range(-120, 120), -330), i * 0.1)
	var down := create_tween()
	down.tween_property(ball, "position", BALL_REST, 0.35).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await down.finished
	if mode != Mode.PLAY:
		return
	idle = 0.0
	if throws >= THROWS:
		_finish()
	else:
		ball_free = true


func _tuck() -> void:
	tucked = true
	held = -1
	idle = 1.5
	_stop_hint()
	sounds.decke.play()
	puppy.be_happy(0.9)
	create_tween().tween_property(blanket, "position:y", BLANKET_UP, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for i in 3:
		_burst("heart", Vector2(640 + (i - 1) * 90, 300), i * 0.12)


## Licht aus: ein ruhiges Ende. Der Welpe schlaeft, bis das Kind die Sonne antippt.
func _lights_out() -> void:
	busy = true
	asleep = true
	held = -1
	_stop_hint()
	sounds.lamp.play()
	bottle.visible = false
	puppy.yawn(1.3)
	_yawn_sound()
	buttons.home.visible = false
	var t := create_tween()
	t.tween_property(glow, "modulate:a", 0.0, 0.5)
	t.parallel().tween_property(lamp, "modulate", Color(0.62, 0.6, 0.78), 0.5)
	t.parallel().tween_property(night, "modulate:a", 0.62, 1.4)
	t.parallel().tween_property(music, "volume_db", -16.0, 3.0)
	t.tween_callback(func():
		puppy.asleep = true
		need = day[0]
		# Jetzt darf das Geraet seinen Bildschirm selbst ausschalten.
		DisplayServer.screen_set_keep_on(false))
	t.tween_interval(5.0)
	t.tween_callback(func():
		buttons.sun.visible = true
		buttons.sun.scale = Vector2.ZERO
		busy = false)
	t.tween_property(buttons.sun, "scale", Vector2.ONE * 0.9, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# --- Verkleiden -----------------------------------------------------------

func _build_wardrobe() -> void:
	for w in WARDROBE:
		var n := _node(front_layer)
		n.position = w[2]
		_sprite("button", n).scale *= 0.76
		var icon := _sprite("k_%s_%s" % [w[0], w[1]], n)
		icon.name = "icon"
		icon.scale = Vector2.ONE * 112.0 / maxf(icon.texture.get_width(), icon.texture.get_height())
		wardrobe.append(n)


func _visible_clothes() -> Array:
	match mode:
		Mode.BATH, Mode.BRUSH, Mode.DENTIST: return []
		Mode.DOCTOR: return ["hut"]
		Mode.SLEEP: return ["kleid", "hose"]
		Mode.MILK, Mode.FEED: return ["hut", "kleid", "brille"]
	return ["hut", "brille", "kleid", "hose"]


## Was die Figur schon traegt, ist in der Kiste blass.
func _show_worn() -> void:
	for i in wardrobe.size():
		var w: Array = WARDROBE[i]
		wardrobe[i].get_node("icon").modulate.a = 0.28 if puppy.worn[w[0]] == w[1] or i == dress_index else 1.0
	buttons.done.visible = mode in [Mode.DRESS, Mode.MUSIC, Mode.SWING] and dressed > (0 if mode == Mode.DRESS else 5)


func _grab_cloth(i: int, index: int, at: Vector2) -> void:
	var w: Array = WARDROBE[i]
	if puppy.worn[w[0]] == w[1]:
		# Noch einmal antippen zieht das Teil wieder aus.
		puppy.wear(w[0], "")
		sounds.decke.play()
		_burst("star", wardrobe[i].position)
		_show_worn()
		_save_clothes()
		return
	held = index
	moved = 0.0
	dress_index = i
	sounds.pop.play()
	var icon: Sprite2D = wardrobe[i].get_node("icon")
	var ghost: Sprite2D = icon.duplicate()
	ghost.name = "ghost"
	ghost.position = wardrobe[i].position
	fx.add_child(ghost)
	ghost.create_tween().tween_property(ghost, "scale", icon.scale * 1.7, 0.15)
	wardrobe[i].set_meta("ghost", ghost)
	_show_worn()


func _tick_dress(delta: float) -> void:
	if dress_index < 0 or held < 0 or not fingers.has(held) or moved < 12.0:
		return
	var ghost: Sprite2D = wardrobe[dress_index].get_meta("ghost")
	ghost.position = ghost.position.lerp(fingers[held], 1.0 - exp(-delta * 26.0))


## Loslassen genuegt, egal wo: das Kleidungsstueck findet selbst zur Figur.
func _drop_cloth() -> void:
	if dress_index < 0:
		return
	var i := dress_index
	var w: Array = WARDROBE[i]
	var ghost: Sprite2D = wardrobe[i].get_meta("ghost")
	busy = true
	var goal := puppy.position + Vector2(0, { hut = -430.0, brille = -315.0, kleid = -120.0, hose = -70.0 }[w[0]] * puppy.scale.y)
	var t := create_tween()
	t.tween_property(ghost, "position", goal, 0.28).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func():
		ghost.queue_free()
		dress_index = -1
		busy = false
		idle = 0.0
		if mode != Mode.DRESS:
			return
		dressed += 1
		puppy.wear(w[0], w[1])
		sounds.decke.play()
		puppy.be_happy(1.3)
		puppy.hop()
		if dressed % 2:
			_voice()
		for k in 5:
			_burst("star", goal + Vector2(randf_range(-110, 110), randf_range(-70, 70)), k * 0.05)
		_show_worn()
		_save_clothes())


## Fertig angezogen: einmal stolz zeigen.
func _show_off() -> void:
	buttons.done.visible = false
	busy = true
	if mode != Mode.DRESS:
		_finish()
		return
	var t := puppy.create_tween()
	var size := puppy.scale.x
	for i in 2:
		t.tween_callback(puppy.hop)
		t.tween_property(puppy, "scale:x", -size, 0.2)
		t.tween_property(puppy, "scale:x", size, 0.2)
	t.tween_callback(func():
		puppy.scale.x = size)
	_finish()


func _save_clothes() -> void:
	var c := ConfigFile.new()
	for i in actors.size():
		for slot in actors[i].rig.worn:
			c.set_value(FIGURES[i], slot, actors[i].rig.worn[slot])
	c.save(SAVE)


func _load_clothes() -> void:
	var c := ConfigFile.new()
	if c.load(SAVE) != OK:
		return
	for i in actors.size():
		for w in WARDROBE:
			if str(c.get_value(FIGURES[i], w[0], "")) == w[1]:
				actors[i].rig.wear(w[0], w[1])


# --- Federangel und Karottenbeet ------------------------------------------

func _tick_tease(delta: float) -> void:
	if held >= 0 and fingers.has(held) and not busy:
		var before := feather.position
		var r := _visible_rect().grow(-90)
		var to: Vector2 = fingers[held].clamp(r.position, Vector2(r.end.x, 600.0))
		feather.position = before.lerp(to, 1.0 - exp(-delta * 16.0))
		feather.rotation = lerp_angle(feather.rotation, clampf((feather.position.x - before.x) * 0.04, -0.9, 0.9), 0.3)
		teased += before.distance_to(feather.position)
	else:
		feather.rotation = sin(clock * 2.6) * 0.22
	var top := Vector2(feather.position.x * 0.8 + 180.0, -stage.position.y - 20.0)
	string.points = PackedVector2Array([top, top.lerp(feather.position, 0.55) + Vector2(24, 0), feather.position + Vector2(0, -18)])
	if teased > 420.0 and ball_free and not busy:
		_pounce()


## Das Kaetzchen springt nach der Feder und erwischt sie immer.
func _pounce() -> void:
	ball_free = false
	var from := puppy.position
	var to := Vector2(clampf(feather.position.x, 260.0, 1020.0), HOME_POS.y)
	var high := clampf(HOME_POS.y - 330.0 - feather.position.y, 60.0, 230.0)
	var t := create_tween()
	t.tween_property(puppy, "scale:y", 0.84, 0.16)
	t.tween_property(puppy, "scale:y", 0.95, 0.08)
	t.tween_method(func(k: float): puppy.position = from.lerp(to, k) + Vector2(0, -sin(k * PI) * high), 0.0, 1.0, 0.55)
	t.parallel().tween_callback(func():
		_voice()
		puppy.be_happy(1.2)
		throws += 1
		for i in 5:
			_burst("star", feather.position + Vector2(randf_range(-60, 60), randf_range(-50, 50)), i * 0.05)).set_delay(0.3)
	t.tween_callback(sounds.boing.play)
	t.tween_interval(0.35)
	t.tween_callback(func():
		if mode != Mode.TEASE:
			return
		teased = 0.0
		if throws < CATCHES:
			ball_free = true
			return
		busy = true
		held = -1
		_stop_hint()
		puppy.travel(HOME_POS, 2, 0.6).finished.connect(func():
			if mode == Mode.TEASE:
				sounds.purr.play()
				_finish()))


## Nur was ueber der Erde liegt, ist zu sehen.
func _place_carrot(b: Dictionary) -> void:
	var seen := lerpf(52.0, 146.0, b.out)
	b.carrot.region_rect = Rect2(0, 0, 90 * 1.6, seen * 1.6)
	b.carrot.position = b.at + Vector2(-45.0 * 1.1, 6.0 - seen * 1.1)


func _pull(b: Dictionary, to: float) -> void:
	b.out = clampf(maxf(b.out, to), 0.0, 1.0)
	_place_carrot(b)
	if b.out < 1.0 or b.done:
		return
	b.done = true
	held = -1
	dress_index = -1
	pops += 1
	_stop_hint()
	sounds.plop.play()
	for i in 5:
		_burst("star", b.at + Vector2(randf_range(-50, 50), -60), i * 0.04)
	b.carrot.region_rect = Rect2(0, 0, 90 * 1.6, 160 * 1.6)
	var last := pops >= beds.size()
	busy = last
	var goal: Vector2 = stage.to_local(puppy.face.to_global(_mouth() - Vector2(0, -215))) + Vector2(-32, -10)
	var t := create_tween()
	t.tween_property(b.carrot, "position", goal, 0.45).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(b.carrot, "scale", Vector2.ONE / 1.6 * 0.72, 0.45)
	t.tween_callback(puppy.nibble.bind(1.0))
	for i in 3:
		t.tween_callback(sounds.munch.play)
		t.tween_property(b.carrot, "scale:y", (0.72 - 0.24 * (i + 1)) / 1.6, 0.12)
		t.tween_interval(0.18)
	t.tween_callback(func():
		b.carrot.visible = false
		if mode != Mode.CARROT:
			return
		puppy.be_happy(0.9)
		if last:
			_finish()
		elif pops % 2:
			_voice())


func _tick_carrot() -> void:
	for b in beds:
		if not b.done and b.out == 0.0:
			b.carrot.rotation = sin(clock * 2.0 + b.at.x) * 0.03
	if busy or dress_index < 0 or held < 0 or not fingers.has(held):
		return
	var b: Dictionary = beds[dress_index]
	_pull(b, (grab.y - fingers[held].y) / PULL)


# --- Guck-guck, Klangspiel, Schaukel --------------------------------------

## Die Figur huepft hinter einen Busch; das Kind darf ruhig zusehen, wohin.
func _hide() -> void:
	ball_free = false
	var to := randi_range(0, 2)
	if to == hidden_in:
		to = (to + 1) % 3
	hidden_in = to
	var t := create_tween()
	t.tween_interval(0.6)
	t.tween_callback(func(): puppy.travel(Vector2(BUSHES[to].x, FOUND_Y), 3, 0.9))
	t.tween_interval(1.0)
	t.tween_callback(sounds.busch.play)
	t.tween_property(puppy, "position:y", HIDDEN_Y, 0.3)
	t.tween_callback(func():
		ball_free = mode == Mode.PEEK
		idle = 0.0)


func _tick_peek() -> void:
	if not ball_free or busy:
		return
	# Ab und zu lugt sie hervor und der Busch raschelt.
	puppy.position.y = HIDDEN_Y - maxf(0.0, sin(clock * 2.2)) * (22.0 if idle < 3.0 else 60.0)
	bushes[hidden_in].rotation = sin(clock * 18.0) * 0.012 * maxf(0.0, sin(clock * 2.2))


func _search(i: int) -> void:
	var b := bushes[i]
	var w := b.create_tween()
	for k in 4:
		w.tween_property(b, "rotation", 0.05 if k % 2 == 0 else -0.05, 0.06)
	w.tween_property(b, "rotation", 0.0, 0.06)
	sounds.busch.play()
	if not ball_free:
		return
	if i != hidden_in:
		_burst("star", BUSHES[i] + Vector2(0, -90))
		return
	ball_free = false
	pops += 1
	var last := pops >= FINDS
	busy = last
	_voice()
	puppy.be_happy(1.6)
	for k in 5:
		_burst("heart", Vector2(BUSHES[i].x + randf_range(-110, 110), 330), k * 0.07)
	var t := create_tween()
	t.tween_property(puppy, "position:y", FOUND_Y - 25.0, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(1.3)
	t.tween_callback(func():
		if mode != Mode.PEEK:
			return
		if last:
			_finish()
		else:
			_hide())


## Schlaegt den Stab unter dem Finger an, beim Wischen jeden neuen Stab einmal.
func _strike(index: int, at: Vector2) -> bool:
	for i in bars.size():
		if absf(at.x - bars[i].position.x) < 70.0 and absf(at.y - bars[i].position.y) < 150.0:
			if last_bar.get(index, -1) == i:
				return true
			last_bar[index] = i
			sounds["ton%d" % (i + 1)].play()
			idle = 0.0
			dressed += 1
			var b := bars[i]
			var size := Vector2.ONE / 1.6
			var t := b.create_tween()
			t.tween_property(b, "scale", size * Vector2(1.06, 0.93), 0.05)
			t.tween_property(b, "scale", size, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_burst("note", Vector2(b.position.x, 420))
			puppy.be_happy(0.7)
			if dressed % 2:
				puppy.hop()
			puppy.create_tween().tween_property(puppy, "rotation", 0.09 if dressed % 2 else -0.09, 0.12)
			if dressed % 12 == 0:
				_voice()
			_show_worn()
			return true
	last_bar.erase(index)
	return false


## Jeder Tipp gibt Schwung in die Richtung, in die es gerade geht.
func _push() -> void:
	dressed += 1
	var way := signf(swing_speed) if absf(swing_speed) > 0.05 else (1.0 if swing <= 0.0 else -1.0)
	swing_speed += way * 0.75
	sounds.wusch.play()
	puppy.be_happy(1.4)
	if dressed % 3 == 1:
		_voice()
	_burst("heart", puppy.position + Vector2(0, -330 * puppy.scale.y))
	_show_worn()


func _tick_swing(delta: float) -> void:
	var d := minf(delta, 0.05)
	swing_speed += (-5.2 * sin(swing) - 0.32 * swing_speed) * d
	swing += swing_speed * d
	if absf(swing) > 0.62:
		# Sanfter Anschlag: hoeher als so geht es nie.
		swing = signf(swing) * 0.62
		swing_speed = 0.0
	var arm := Vector2(0, ROPE).rotated(swing)
	puppy.position = SWING_AT + arm
	puppy.rotation = swing
	seat.position = puppy.position + Vector2(0, 6).rotated(swing)
	seat.rotation = swing
	for i in 2:
		var x := -110.0 if i == 0 else 110.0
		ropes[i].points = PackedVector2Array([SWING_AT + Vector2(x, 6), seat.position + Vector2(x, 0).rotated(swing)])


# --- Toepfchen ------------------------------------------------------------
# Das Baby bleibt angezogen, und es gibt weder Eile noch Missgeschicke.

func _tick_potty(delta: float) -> void:
	potty_back.position = potty.position
	if step != 1:
		_tick_item(delta)
	elif not busy:
		potty_time += delta
		puppy.rotation = sin(clock * 3.0) * 0.02
		if potty_time > 10.0:
			_potty_done()


func _sit_down() -> void:
	busy = true
	held = -1
	_stop_hint()
	shadow.visible = false
	var t := create_tween()
	t.tween_property(puppy, "position:y", 520.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(potty, "position", Vector2(640, 596), 0.25)
	t.tween_callback(func():           # ab jetzt steht es hinter dem Baby, die Beine sind davor
		potty_back.visible = true
		potty.self_modulate.a = 0.0)
	t.tween_property(puppy, "position:y", SEAT_Y, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(func():
		sounds.plop.play()
		puppy.be_happy(0.8)
		step = 1
		potty_time = 0.0
		cheers = 0
		idle = 1.5
		busy = false)


## Das Kind feuert mit Tippen an; ohne Tippen klappt es von selbst.
func _cheer() -> void:
	cheers += 1
	sounds["ton%d" % [1, 3, 5, 8][mini(cheers, 4) - 1]].play()
	_burst("note", puppy.position + Vector2(-150 if cheers % 2 else 150, -230))
	puppy.gape(0.25)
	if cheers >= PUSHES:
		_potty_done()


func _potty_done() -> void:
	busy = true
	_stop_hint()
	puppy.rotation = 0.0
	var t := create_tween()
	t.tween_interval(0.5)
	t.tween_callback(func():
		sounds.plop.play()
		_voice()
		puppy.be_happy(1.8)
		for i in 7:
			_burst("star", Vector2(640 + randf_range(-170, 170), randf_range(330, 560)), i * 0.05))
	t.tween_interval(1.2)
	t.tween_property(puppy, "position:y", 500.0, 0.2)
	t.tween_property(potty, "position", Vector2(1500, 640), 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(puppy, "position:y", 660.0, 0.25)
	t.tween_callback(func():
		shadow.visible = true
		step = 2
		soap.position = Vector2(1500, SOAP_START.y)
		soap.visible = true
		sounds.pop.play())
	t.tween_property(soap, "position", SOAP_START, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_callback(func():
		idle = 1.0
		busy = false)


func _wash_hands() -> void:
	busy = true
	held = -1
	_stop_hint()
	var t := create_tween()
	t.tween_property(soap, "position", puppy.position + Vector2(190, -210), 0.25)
	for i in 5:
		t.tween_callback(func():
			sounds.scrub.play()
			for side in [-1.0, 1.0]:
				var f := _sprite("foam", fx, puppy.position + Vector2(side * 95.0 + randf_range(-16, 16), -102.0 + randf_range(-12, 12)))
				f.scale *= randf_range(0.7, 1.0)
				var fade := f.create_tween()
				fade.tween_property(f, "modulate:a", 0.0, 0.5).set_delay(1.7)
				fade.tween_callback(f.queue_free)
				_bubble(f.position))
		t.tween_interval(0.26)
	t.tween_callback(sounds.splash.play)
	t.tween_property(soap, "position", Vector2(1500, 400), 0.35)
	t.tween_callback(_finish)


# --- Eingabe --------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var at: Vector2 = stage.get_global_transform().affine_inverse() * event.position
		if event.pressed:
			fingers[event.index] = at
			last_touch = at
			curious = 1.6
			_press(event.index, at)
		else:
			fingers.erase(event.index)
			if event.index == petting:
				petting = -1
			_release(event.index)
	elif event is InputEventScreenDrag:
		var at: Vector2 = stage.get_global_transform().affine_inverse() * event.position
		fingers[event.index] = at
		last_touch = at
		curious = 1.6
		if event.index == petting:
			_stroke(at, event.relative.length())
		# Eine aufliegende Hand soll nicht stoeren: der Finger, der sich bewegt, uebernimmt.
		if mode in [Mode.BATH, Mode.BRUSH, Mode.DENTIST] and not busy and not _item() and held != event.index:
			held = event.index
		if mode == Mode.MUSIC and not busy:
			_strike(event.index, at)
		if mode == Mode.BUBBLES:
			_pop_at(at)
		if event.index == held:
			moved += event.relative.length()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and mode != Mode.MEET:
		_switch(Mode.MEET if mode == Mode.HOME else Mode.HOME)
	elif what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		fingers.clear()
		held = -1
		petting = -1


func _hit(id: String, at: Vector2) -> bool:
	var b: Node2D = buttons[id]
	return b.visible and at.distance_to(b.position) < 106.0 * float(b.get_meta("size"))


func _press(index: int, at: Vector2) -> void:
	idle = 0.0
	_stop_hint()
	if busy:
		return
	for id in buttons:
		if _hit(id, at):
			sounds.pop.play()
			var b: Node2D = buttons[id]
			var size: float = b.get_meta("size")
			var t := b.create_tween()
			t.tween_property(b, "scale", Vector2.ONE * size * 0.85, 0.07)
			t.tween_property(b, "scale", Vector2.ONE * size, 0.12)
			if id == "done":
				_show_off()
				return
			if id == "sun":
				worn_plaster.visible = false
			_switch(MODE_OF[id])
			return
	if mode == Mode.MEET:
		var best := -1
		for i in actors.size():
			var d := at.distance_to(_meet_pos(i) + Vector2(0, -120))
			if d < 165.0 and (best < 0 or d < at.distance_to(_meet_pos(best) + Vector2(0, -120))):
				best = i
		if best >= 0:
			_greet(best)
			return
		_burst("star", at)
		return
	if mode == Mode.POTTY and step == 1:
		_cheer()
		return
	if mode == Mode.PEEK:
		for i in bushes.size():
			if at.distance_to(bushes[i].position) < 175.0:
				_search(i)
				return
	if mode == Mode.MUSIC:
		last_bar.erase(index)
		if _strike(index, at):
			return
	if mode == Mode.SWING:
		_push()
		return
	if mode == Mode.TEASE:
		held = index
		moved = 0.0
		return
	if mode == Mode.CARROT:
		for i in beds.size():
			if not beds[i].done and at.distance_to(beds[i].at + Vector2(0, -30)) < 105.0:
				held = index
				moved = 0.0
				dress_index = i
				grab = Vector2(0, at.y + beds[i].out * PULL)
				sounds.pop.play()
				return
	if mode == Mode.DRESS:
		for i in wardrobe.size():
			if at.distance_to(wardrobe[i].position) < 72.0:
				_grab_cloth(i, index, at)
				return
	if mode == Mode.BUBBLES:
		if not _pop_at(at):
			_burst("star", at)
		return
	var item := _item()
	if item and at.distance_to(item.position) < 170.0:
		held = index
		on_blanket = false
		grab = item.position - at
		moved = 0.0
		sounds.pop.play()
	elif mode == Mode.BATH or mode == Mode.BRUSH:
		held = index
		moved = 0.0
	elif mode == Mode.DENTIST and not item:
		held = index
		moved = 0.0
		toothbrush.position = at
		scrub_sound = 0.0
		_scrub_germs(0.35)
	elif mode == Mode.PLAY:
		if ball_free:
			_throw(at)
		else:
			_burst("star", at)
	elif mode == Mode.SLEEP:
		if asleep:
			return
		if tucked:
			if at.distance_to(LAMP_POS + Vector2(0, -20)) < 200.0:
				_lights_out()
			else:
				_burst("star", at)
		elif absf(at.x - 640.0) < 330.0 and at.y > 330.0:
			held = index
			on_blanket = true
			grab = Vector2(0, blanket.position.y - at.y)
			moved = 0.0
	elif at.distance_to(puppy.position + Vector2(0, -250)) < 260.0:
		petting = index
		pet_way = 0.0
		_touch_puppy(at)
	else:
		_burst("star", at)
		sounds.pop.play()


## Jede Stelle antwortet anders: Ohren zucken, die Nase stupst zurueck, der Bauch ist kitzlig.
func _touch_puppy(at: Vector2) -> void:
	var p := (at - puppy.position) / puppy.scale
	tickles = tickles + 1 if tickled > 0.0 else 1
	tickled = 1.4
	var player: AudioStreamPlayer = sounds[VOICES.get(FIGURES[who], "giggle")]
	if tickles >= 4:
		# Lachanfall
		tickles = 0
		player.pitch_scale = 1.16
		player.play()
		puppy.tickle(1.8)
		puppy.jump_for_joy(3)
		for i in 7:
			_burst("heart" if i % 2 else "star", at + Vector2(randf_range(-120, 120), randf_range(-90, 20)), i * 0.07)
		return
	if absf(p.x) < 52.0 and absf(p.y - puppy.mouth_y() + 26.0) < 48.0:   # Nase und Mund, fuer kleine Finger grosszuegig
		sounds.boing.play()
		puppy.squash(3.2)
		puppy.be_happy(0.8)
		_burst("heart", at)
	elif p.y < -330.0:
		player.pitch_scale = 1.0
		player.play()
		puppy.twitch(p.x)
		puppy.be_happy(1.0)
		_burst("heart", at)
	elif p.y > -200.0:
		player.pitch_scale = 1.08 + tickles * 0.03
		player.play()
		puppy.tickle(1.1)
		for i in 2:
			_burst("star", at + Vector2(randf_range(-50, 50), randf_range(-40, 0)), i * 0.09)
	else:
		player.pitch_scale = 1.0
		player.play()
		puppy.be_happy(1.3)
		puppy.hop()
		for i in 3:
			_burst("heart", at + Vector2(randf_range(-50, 50), randf_range(-60, 0)), i * 0.09)


## Streicheln: die Figur geniesst es mit geschlossenen Augen, ab und zu steigt ein Herz auf.
func _stroke(at: Vector2, way: float) -> void:
	if busy or mode != Mode.HOME or at.distance_to(puppy.position + Vector2(0, -250)) > 290.0:
		return
	idle = 0.0
	pet_way += way
	if pet_way < 60.0:
		return
	puppy.pet()
	if pet_sound <= 0.0:
		pet_sound = 2.4
		(sounds.purr if FIGURES[who] == "cat" else sounds.mmh).play()
	if pet_way > 330.0:
		pet_way = 60.0
		_burst("heart", at + Vector2(randf_range(-40, 40), -40))


func _release(index: int) -> void:
	if index != held:
		return
	held = -1
	if mode == Mode.DRESS:
		_drop_cloth()
		return
	if mode == Mode.TEASE:
		teased += 200.0  # Antippen genuegt auch
		return
	if mode == Mode.CARROT:
		if dress_index >= 0 and moved < 24.0:
			_pull(beds[dress_index], beds[dress_index].out + 0.4)
		dress_index = -1
		return
	if busy or moved >= 24.0:
		return
	# Nur angetippt: der Gegenstand bewegt sich ein Stueck von selbst weiter.
	var item := null if on_blanket else _item()
	if item:
		var t := create_tween()
		t.tween_property(item, "position", item.position.lerp(_goal(), 0.45), 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_callback(func(): if item == _item() and not busy: _check_item())
	elif mode == Mode.SLEEP and not tucked:
		var t := create_tween()
		t.tween_property(blanket, "position:y", blanket.position.y - 45.0, 0.25)
		t.tween_callback(func(): if mode == Mode.SLEEP and not tucked: _check_blanket())


## Gegenstand, der gerade zur Figur gezogen wird.
func _item() -> Node2D:
	match mode:
		Mode.FEED: return bowl
		Mode.MILK: return bottle
		Mode.SLEEP: return bottle if bottle.visible and not drunk and not asleep else null
		Mode.DOCTOR: return _step_tool()
		Mode.POTTY: return potty if step == 0 else soap if step == 2 else null
		Mode.DENTIST: return cup if cup.visible else null
	return null


func _goal() -> Vector2:
	match mode:
		Mode.POTTY: return Vector2(640, 610) if step == 0 else puppy.position + Vector2(0, -110)
		Mode.FEED: return BOWL_GOAL
		Mode.DOCTOR:
			var t := _step_tool()
			if t == plaster:
				return _paw_pos()
			if t == tools.stetho:
				return stage.to_local(puppy.body.to_global(Vector2(0, -120)))
			if t == tools.thermo:
				return stage.to_local(puppy.head.to_global(Vector2(86, -152)))
	return stage.to_local(puppy.face.to_global(_mouth() - Vector2(0, -215)))


## Mundmitte in Figurenmassen.
func _mouth() -> Vector2:
	return Vector2(0, puppy.mouth_y(mode == Mode.DENTIST))


func _paw_pos() -> Vector2:
	return stage.to_local(scratch.global_position)


func _check_item() -> void:
	if _item().position.distance_to(_goal()) < (215.0 if mode == Mode.FEED else 165.0):
		match mode:
			Mode.FEED: _eat()
			Mode.MILK, Mode.SLEEP: _drink()
			Mode.DOCTOR: _treat()
			Mode.POTTY:
				if step == 0:
					_sit_down()
				else:
					_wash_hands()
			Mode.DENTIST: _rinse_mouth()


func _check_blanket() -> void:
	if blanket.position.y < BLANKET_UP + 30.0:
		_tuck()


# --- Jedes Bild -----------------------------------------------------------

func _process(delta: float) -> void:
	clock += delta
	idle += delta
	var focus := puppy.position + Vector2(0, -300)
	var aim := Vector2.ZERO
	if held >= 0 and fingers.has(held):
		idle = 0.0
		aim = (fingers[held] - focus) / 320.0
	elif mode == Mode.PLAY and not ball.has_meta("carried"):
		aim = (ball.position - focus) / 420.0
	elif mode == Mode.TEASE:
		aim = (feather.position - focus) / 320.0
	elif _item() and not busy:
		aim = (_item().position - focus) / 420.0
	elif mode == Mode.SLEEP:
		aim = Vector2(0, 0.4)
	if mode == Mode.DENTIST:
		aim = Vector2.ZERO
	curious -= delta
	pet_sound -= delta
	tickled -= delta
	glance_in -= delta
	if glance_in <= 0.0:
		glance_in = randf_range(1.4, 3.6)
		glance = Vector2.ZERO if randf() < 0.4 else Vector2(randf_range(-0.9, 0.9), randf_range(-0.5, 0.4))
	if not fingers.is_empty():
		curious = maxf(curious, 0.4)
	if mode == Mode.MEET:
		# Alle schauen dem Finger nach.
		for i in actors.size():
			var to := (last_touch - _meet_pos(i) - Vector2(0, -170)) / 260.0
			actors[i].rig.look = to if curious > 0.0 else glance * (1.0 if i % 2 else -0.6)
	else:
		if aim == Vector2.ZERO and mode != Mode.DENTIST and not asleep:
			aim = (last_touch - focus) / 320.0 if curious > 0.0 else glance
		puppy.look = aim

	shadow.position.x = puppy.position.x
	match mode:
		Mode.HOME: _tick_home()
		Mode.MEET: _tick_meet(delta)
		Mode.FEED, Mode.MILK, Mode.DOCTOR: _tick_item(delta)
		Mode.DENTIST: _tick_dentist(delta)
		Mode.BUBBLES: _tick_bubbles(delta)
		Mode.BATH: _tick_bath(delta)
		Mode.BRUSH: _tick_brush(delta)
		Mode.PLAY: _tick_play()
		Mode.SLEEP: _tick_sleep(delta)
		Mode.DRESS: _tick_dress(delta)
		Mode.TEASE: _tick_tease(delta)
		Mode.CARROT: _tick_carrot()
		Mode.PEEK: _tick_peek()
		Mode.POTTY: _tick_potty(delta)
		Mode.SWING: _tick_swing(delta)
	if idle > 4.0 and not busy and not hand.visible and mode != Mode.HOME and mode != Mode.MEET and ball_free and not asleep:
		_show_hint()


func _tick_home() -> void:
	thought.scale = Vector2.ONE * (1.0 + sin(clock * 2.4) * 0.035)
	# Wer aufs Toepfchen muss, zappelt ein wenig.
	puppy.rotation = sin(clock * 9.0) * 0.022 if need == "potty" else 0.0
	if busy:
		return
	_idea()
	var b: Node2D = buttons[need]
	b.scale = Vector2.ONE * float(b.get_meta("size")) * (1.0 + sin(clock * 4.0) * 0.05)


## Zu Hause faellt der Figur zwischendurch selbst etwas ein, solange niemand tippt.
func _idea() -> void:
	idea_in -= get_process_delta_time()
	if idle < 4.0 or petting >= 0:
		idea_in = maxf(idea_in, 2.0)
	if idea_in > 0.0:
		return
	idea_in = randf_range(5.0, 9.0)
	match randi() % 5:
		0:
			puppy.hop()
			puppy.be_happy(0.9)
		1:
			puppy.twitch(-1.0)
			puppy.twitch(1.0)
		2:
			puppy.look = Vector2(0.9, -0.7)   # schaut zur Denkblase
			glance = Vector2(0.9, -0.7)
			glance_in = 2.0
		3:
			if need == "sleep":
				puppy.yawn()
			else:
				puppy.squash(0.9)
		4:
			puppy.tickle(0.7)


func _tick_item(delta: float) -> void:
	if ring.visible:
		ring.position = _goal()
		ring.scale = Vector2.ONE / 1.6 * (1.0 + sin(clock * 5.0) * 0.12)
	if busy or held < 0 or not fingers.has(held):
		return
	var item := _item()
	var r := _visible_rect().grow(-110)
	var to: Vector2 = (fingers[held] + grab).clamp(r.position, r.end)
	item.position = item.position.lerp(to, 1.0 - exp(-delta * 26.0))
	_check_item()


func _tick_meet(delta: float) -> void:
	greet -= delta
	if greet <= 0.0 and not busy:
		greet = 2.2
		var rig: Puppy = actors.pick_random().rig
		rig.hop()
		rig.be_happy(1.0)


func _tick_dentist(delta: float) -> void:
	scrub_sound -= delta
	if _item():
		_tick_item(delta)
		return
	if busy or held < 0 or not fingers.has(held):
		return
	toothbrush.position = toothbrush.position.lerp(fingers[held], 1.0 - exp(-delta * 26.0))
	toothbrush.rotation = sin(clock * 10.0) * 0.08
	var stroke := minf(moved, 60.0)
	moved = 0.0
	if stroke >= 1.0:
		_scrub_germs(stroke / 300.0)


func _tick_bubbles(delta: float) -> void:
	var r := _visible_rect()
	if bubbles.size() < 7 and not busy:
		var size := randf_range(0.75, 1.25)
		var s := _sprite("bubble_big", front_layer)
		s.scale *= size
		# Die ersten Blasen sind sofort im Bild.
		var y := randf_range(180, 560) if pops == 0 and clock > 0.0 and bubbles.size() < 7 and greet > 0.0 else r.end.y + 80.0
		s.position = Vector2(randf_range(r.position.x + 230, r.end.x - 90), y)
		bubbles.append({ node = s, size = size, speed = randf_range(45, 85), sway = randf() * TAU })
		if bubbles.size() == 7:
			greet = 0.0
	for b in bubbles.duplicate():
		b.node.position += Vector2(sin(clock * 1.3 + b.sway) * 26.0, -b.speed) * delta
		if b.node.position.y < r.position.y - 90.0:
			b.node.position = Vector2(randf_range(r.position.x + 230, r.end.x - 90), r.end.y + 80.0)


func _tick_play() -> void:
	if ball.has_meta("carried"):
		ball.position = puppy.position + puppy.head.position * puppy.scale + Vector2(0, 8)
	ball_shadow.position = Vector2(ball.position.x, maxf(ball.position.y, 600.0) + 44.0)
	ball_shadow.visible = not ball.has_meta("carried")
	if ball_free and not busy:
		ball.scale = Vector2.ONE / 1.6 * (1.15 + sin(clock * 5.0) * 0.06)


## Der untere Teil der Decke steckt im Koerbchen.
func _trim_blanket() -> void:
	blanket.region_rect = Rect2(0, 0, 430 * 1.6, clampf(625.0 - blanket.position.y, 60.0, 320.0) * 1.6)


func _tick_sleep(delta: float) -> void:
	_trim_blanket()
	if puppy.asleep:
		snore -= delta
		if snore <= 0.0:
			snore = 1.7
			_zz()
			breaths += 1
			if breaths % 2:
				(sounds.purr if FIGURES[who] == "cat" else sounds.snore).play()
		return
	if held >= 0 and not on_blanket:
		_tick_item(delta)
		return
	if tucked:
		lamp.scale = Vector2.ONE / 1.6 * (1.0 + sin(clock * 4.0) * 0.04)
		return
	if busy or held < 0 or not fingers.has(held):
		return
	# Die Decke geht nur nach oben und rutscht nie zurueck.
	var y := clampf(fingers[held].y + grab.y, BLANKET_UP, blanket.position.y)
	blanket.position.y = lerpf(blanket.position.y, y, 1.0 - exp(-delta * 24.0))
	_check_blanket()


func _tick_brush(delta: float) -> void:
	if held < 0 or not fingers.has(held) or busy:
		return
	brush.position = brush.position.lerp(fingers[held], 1.0 - exp(-delta * 26.0))
	brush.rotation = sin(clock * 8.0) * 0.1
	scrub_sound -= delta
	var stroke := minf(moved, 60.0)
	moved = 0.0
	if stroke < 1.0:
		return
	var hit := false
	var left := 0
	for s in spots:
		if s.tuft == null:
			continue
		if _spot_pos(s).distance_to(brush.position) < 110.0:
			hit = true
			if s.soap < 1.0:
				s.soap = minf(1.0, s.soap + stroke / 260.0)
				s.tuft.scale = s.tuft_size * (1.0 - s.soap * 0.7)
				if s.soap >= 1.0:
					s.tuft.visible = false
					_burst("star", _spot_pos(s))
		if s.soap < 1.0:
			left += 1
	if hit:
		puppy.be_happy(0.4)
		if scrub_sound <= 0.0:
			scrub_sound = 0.32
			sounds.brush.pitch_scale = randf_range(0.92, 1.1)
			sounds.brush.play()
	if left <= 1:
		for s in spots:
			if s.tuft:
				s.tuft.visible = false
		held = -1
		_stop_hint()
		_finish()


func _tick_bath(delta: float) -> void:
	var active: bool = held >= 0 and fingers.has(held) and not busy
	if active:
		var to: Vector2 = fingers[held]
		if rinsing:
			if not shower.visible:
				return
			shower.position = shower.position.lerp(to + Vector2(0, -120), 1.0 - exp(-delta * 20.0))
		else:
			sponge.position = sponge.position.lerp(to, 1.0 - exp(-delta * 26.0))
			sponge.rotation = sin(clock * 9.0) * 0.12
	if rinsing:
		_rinse(delta, active)
	elif active:
		_scrub(delta)


func _spot_pos(s: Dictionary) -> Vector2:
	return stage.to_local(s.foam.global_position)


func _scrub(delta: float) -> void:
	scrub_sound -= delta
	var stroke := minf(moved, 60.0)
	moved = 0.0
	if stroke < 1.0:
		return
	var hit := false
	var done := 0
	for s in spots:
		if _spot_pos(s).distance_to(sponge.position) < 105.0:
			hit = true
			s.soap = minf(1.0, s.soap + stroke / 230.0)
		if s.soap > 0.0:
			s.foam.visible = true
			s.foam.scale = s.base * (0.25 + 0.75 * s.soap)
			if s.mud:
				s.mud.modulate.a = 1.0 - s.soap
		if s.soap >= 0.99:
			done += 1
	if hit:
		puppy.be_happy(0.35)
		if scrub_sound <= 0.0:
			scrub_sound = 0.28
			sounds.scrub.pitch_scale = randf_range(0.9, 1.15)
			sounds.scrub.play()
			_bubble(sponge.position)
	if done >= SPOTS.size() - 3:
		for s in spots:
			s.foam.visible = true
			s.foam.scale = s.base
			if s.mud:
				s.mud.visible = false
		_start_rinse()


func _rinse(delta: float, active: bool) -> void:
	if not active:
		if water.playing:
			water.stop()
		return
	if not water.playing:
		water.play()
	drip -= delta
	while drip <= 0.0:
		drip += 0.022
		_rain()
	var left := 0
	for s in spots:
		var p := _spot_pos(s)
		if absf(p.x - shower.position.x) < 95.0 and p.y > shower.position.y - 20.0:
			s.soap = maxf(0.0, s.soap - delta * 1.7)
			s.foam.scale = s.base * maxf(0.05, s.soap)
			s.foam.visible = s.soap > 0.05
			puppy.be_happy(0.25)
		if s.soap > 0.05:
			left += 1
	if left <= 1:
		for s in spots:
			s.foam.visible = false
		_dry()


# --- Zeigehand ------------------------------------------------------------

func _show_hint() -> void:
	hand.visible = true
	hand.modulate.a = 0.0
	var path: Array[Vector2] = []
	match mode:
		Mode.BUBBLES:
			for b in bubbles:
				if _visible_rect().grow(-120).has_point(b.node.position):
					path = [b.node.position + Vector2(30, 60), b.node.position + Vector2(10, 0)]
					break
		Mode.FEED, Mode.MILK, Mode.DOCTOR:
			path = [_item().position + Vector2(10, 20), _goal() + Vector2(20, -10)]
		Mode.POTTY:
			if _item():
				path = [_item().position + Vector2(10, 20), _goal() + Vector2(20, -10)]
			else:
				path = [puppy.position + Vector2(40, -90), puppy.position + Vector2(20, -130), puppy.position + Vector2(40, -90), puppy.position + Vector2(20, -130)]
		Mode.PARK:
			path = [PARK_SLOTS[2] + Vector2(20, 50), PARK_SLOTS[2] + Vector2(5, 10), PARK_SLOTS[2] + Vector2(20, 50), PARK_SLOTS[2] + Vector2(5, 10)]
		Mode.PEEK:
			path = [BUSHES[hidden_in] + Vector2(30, 40), BUSHES[hidden_in], BUSHES[hidden_in] + Vector2(30, 40), BUSHES[hidden_in]]
		Mode.MUSIC:
			path = [Vector2(165, 600), Vector2(1140, 600)] if dressed < 6 else [DONE_BTN + Vector2(20, 50), DONE_BTN + Vector2(5, 10)]
		Mode.SWING:
			path = [Vector2(720, 520), Vector2(690, 470), Vector2(720, 520), Vector2(690, 470)] if dressed < 6 else [DONE_BTN + Vector2(20, 50), DONE_BTN + Vector2(5, 10)]
		Mode.TEASE:
			path = [feather.position + Vector2(20, 30), Vector2(420, 400), Vector2(860, 430)]
		Mode.CARROT:
			for b in beds:
				if not b.done:
					path = [b.at + Vector2(15, -20), b.at + Vector2(15, -150)]
					break
		Mode.DRESS:
			if dressed >= 2:
				path = [DONE_BTN + Vector2(20, 50), DONE_BTN + Vector2(5, 10), DONE_BTN + Vector2(20, 50), DONE_BTN + Vector2(5, 10)]
			else:
				path = [wardrobe[7].position + Vector2(10, 20), puppy.position + Vector2(30, -110)]
		Mode.PLAY:
			path = [ball.position + Vector2(20, 40), ball.position + Vector2(8, 8), ball.position + Vector2(20, 40), ball.position + Vector2(8, 8)]
		Mode.SLEEP:
			if _item():
				path = [bottle.position + Vector2(10, 20), _goal() + Vector2(-20, -10)]
			elif tucked:
				path = [LAMP_POS + Vector2(50, 60), LAMP_POS + Vector2(20, 0), LAMP_POS + Vector2(50, 60), LAMP_POS + Vector2(20, 0)]
			else:
				path = [Vector2(660, blanket.position.y + 20), Vector2(660, BLANKET_UP - 20)]
		Mode.DENTIST:
			if _item():
				path = [cup.position + Vector2(10, 20), _goal()]
			else:
				for g in germs:
					if g.left > 0.0:
						path.append(stage.to_local(g.node.global_position) + Vector2(15, 25))
		_:
			for s in spots:
				if (s.soap > 0.05 if rinsing else s.soap < 0.99) and (mode == Mode.BATH or s.tuft):
					path.append(_spot_pos(s) + Vector2(20, 45))
				if path.size() == 5:
					break
	if path.is_empty():
		hand.visible = false
		return
	hand.position = path[0]
	_hint = create_tween()
	_hint.tween_property(hand, "modulate:a", 1.0, 0.3)
	if path.size() == 1:
		path.append(path[0] + Vector2(70, 0))
	for p in path.slice(1):
		_hint.tween_property(hand, "position", p, 1.1 if _item() or mode in [Mode.TEASE, Mode.CARROT, Mode.MUSIC] or mode == Mode.DRESS and dressed < 2 or mode == Mode.SLEEP and not tucked else 0.45).set_trans(Tween.TRANS_SINE)
	_hint.tween_property(hand, "modulate:a", 0.0, 0.3)
	_hint.tween_callback(func():
		hand.visible = false
		idle = 1.5)


func _stop_hint() -> void:
	if _hint:
		_hint.kill()
	hand.visible = false


# --- Effekte --------------------------------------------------------------

func _burst(art: String, at: Vector2, delay := 0.0) -> void:
	var s := _sprite(art, fx, at)
	var size := s.scale * randf_range(0.8, 1.3)
	s.scale = Vector2.ZERO
	var t := s.create_tween()
	t.tween_interval(delay + 0.001)
	t.tween_property(s, "scale", size, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(s, "position", at + Vector2(randf_range(-40, 40), -110), 1.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	t.tween_property(s, "modulate:a", 0.0, 0.3)
	t.tween_callback(s.queue_free)


func _zz() -> void:
	var s := _sprite("zz", fx, puppy.position + Vector2(130, -370))
	var size := s.scale * randf_range(0.7, 1.0)
	s.scale = size * 0.3
	s.modulate.a = 0.9
	var t := s.create_tween()
	t.tween_property(s, "position", s.position + Vector2(90, -150), 2.6)
	t.parallel().tween_property(s, "scale", size, 2.0)
	t.parallel().tween_property(s, "modulate:a", 0.0, 0.9).set_delay(1.7)
	t.tween_callback(s.queue_free)


func _bubble(at: Vector2) -> void:
	var s := _sprite("bubble", fx, at + Vector2(randf_range(-50, 50), -30))
	s.scale *= randf_range(0.5, 1.3)
	var t := s.create_tween()
	t.tween_property(s, "position", s.position + Vector2(randf_range(-90, 90), randf_range(-320, -180)), 1.8)
	t.parallel().tween_property(s, "modulate:a", 0.0, 0.5).set_delay(1.3)
	t.tween_callback(s.queue_free)


func _rain() -> void:
	var from := shower.position + Vector2(randf_range(-62, 62), 32)
	var s := _sprite("drop", fx, from)
	s.scale *= randf_range(0.6, 1.0)
	var t := s.create_tween()
	t.tween_property(s, "position:y", minf(from.y + 330.0, 520.0) if from.y < 480.0 else from.y + 40.0, 0.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(s.queue_free)


func _spray(at: Vector2) -> void:
	var s := _sprite("drop", fx, at)
	s.scale *= 0.6
	var dir := Vector2.from_angle(randf() * TAU)
	s.rotation = dir.angle() - PI / 2.0
	var t := s.create_tween()
	t.tween_property(s, "position", at + dir * randf_range(60, 120), 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	t.parallel().tween_property(s, "modulate:a", 0.0, 0.35)
	t.tween_callback(s.queue_free)


func _fling(delay: float) -> void:
	var from := puppy.position + Vector2(randf_range(-130, 130), randf_range(-400, -180))
	var s := _sprite("drop", fx, from)
	s.visible = false
	var dir := (from - (puppy.position + Vector2(0, -260))).normalized()
	s.rotation = dir.angle() - PI / 2.0
	var t := s.create_tween()
	t.tween_interval(delay + 0.001)
	t.tween_callback(s.show)
	t.tween_property(s, "position", from + dir * randf_range(220, 420), 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	t.parallel().tween_property(s, "modulate:a", 0.0, 0.5)
	t.tween_callback(s.queue_free)


func _crumbs() -> void:
	for i in 4:
		var s := _sprite("kruemel", fx, BOWL_GOAL + Vector2(randf_range(-60, 60), -45))
		s.scale *= randf_range(0.6, 1.1)
		s.modulate = CRUMBS.get(FIGURES[who], Color("d08a4e"))
		var t := s.create_tween()
		t.tween_property(s, "position", s.position + Vector2(randf_range(-110, 110), randf_range(-70, -25)), 0.18).set_ease(Tween.EASE_OUT)
		t.tween_property(s, "position:y", BOWL_GOAL.y + 40, 0.22).set_ease(Tween.EASE_IN)
		t.tween_property(s, "modulate:a", 0.0, 0.2)
		t.tween_callback(s.queue_free)


## Ein Geraeusch laden. Mehrere Varianten wechseln sich zufaellig ab, damit nichts leiert.
func _sound(id: String, variants: int) -> AudioStream:
	if variants == 1:
		return load("res://audio/%s.wav" % id)
	var mix := AudioStreamRandomizer.new()
	mix.random_pitch = 1.05
	for i in variants:
		mix.add_stream(-1, load("res://audio/%s_%d.wav" % [id, i + 1]))
	return mix
