extends Node
## Sucht im Hintergrund nach Updates (nur Testversion). Fehler bleiben fuer das Kind unsichtbar.

const Boot := preload("res://boot.gd")
const SOURCES := [
	"https://raw.githubusercontent.com/TappinoApps/Puppyino/main/update/",
]
const PAUSE_SEC := 1800.0

var base_build := 0
var build := 0
var version := ""
var status := ""
var _busy := false
var _last := -PAUSE_SEC
var _label: Label


func _ready() -> void:
	var v: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://version.json"))
	build = int(v.build)
	version = v.name
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	_label = Label.new()
	_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 4)
	_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.add_theme_font_size_override("font_size", 17)
	_label.add_theme_color_override("font_color", Color(0.25, 0.13, 0.08, 0.75))
	layer.add_child(_label)
	_show("")
	await get_tree().create_timer(3.0).timeout
	_alive()
	check()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_alive()
	elif what == NOTIFICATION_APPLICATION_RESUMED and is_inside_tree():
		check()


## Das Spiel laeuft: dieses Update gilt als gut.
func _alive() -> void:
	var c := Boot.state()
	if int(c.get_value("run", "tries", 0)) > 0:
		c.set_value("run", "tries", 0)
		Boot.save_state(c)


func _show(text: String) -> void:
	status = text
	if Boot.test_url() != "":
		print("UPDATER build=%d status=[%s]" % [build, text])
	_label.text = "Testversion " + version + (" · " + text if text else "")


func check() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if _busy or now - _last < PAUSE_SEC:
		return
	_busy = true
	_last = now
	var sources: Array = SOURCES if Boot.test_url() == "" else [Boot.test_url()]
	for url in sources:
		if await _try(url):
			break
	_busy = false


func _try(url: String) -> bool:
	var text := await _get_text(url + "version.json?t=%d" % int(Time.get_unix_time_from_system()))
	var m := Boot.verify(text)
	if m.is_empty():
		return false
	var next := int(m.build)
	if next <= build or next == int(Boot.state().get_value("run", "bad", 0)):
		return true
	if int(m.min_base) > base_build:
		_show("Neue App-Datei nötig: " + m.name)
		return true
	var part := Boot.DIR + "part"
	DirAccess.make_dir_recursive_absolute(Boot.DIR)
	if not await _get_file(url + "%d.pck" % next, part) or FileAccess.get_sha256(part) != m.sha256:
		DirAccess.remove_absolute(part)
		return false
	DirAccess.rename_absolute(part, Boot.pack_path(next))
	# Die Beschreibung kommt zuletzt, so ist ein halb geladenes Update nie aktiv.
	var f := FileAccess.open(Boot.DIR + "ready.json", FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(text)
	f.close()
	var c := Boot.state()
	c.set_value("run", "tries", 0)
	Boot.save_state(c)
	_show("Update %s bereit, App ganz schließen und neu öffnen" % m.name)
	return true


func _request(url: String, to_file: String, limit: float) -> Array:
	var h := HTTPRequest.new()
	h.timeout = limit
	h.download_file = to_file
	add_child(h)
	var r: Array = [HTTPRequest.RESULT_CANT_CONNECT, 0, [], PackedByteArray()]
	if h.request(url) == OK:
		r = await h.request_completed
	h.queue_free()
	return r


func _get_text(url: String) -> String:
	var r := await _request(url, "", 15.0)
	return r[3].get_string_from_utf8() if r[0] == HTTPRequest.RESULT_SUCCESS and r[1] == 200 else ""


func _get_file(url: String, to: String) -> bool:
	var r := await _request(url, to, 300.0)
	return r[0] == HTTPRequest.RESULT_SUCCESS and r[1] == 200
