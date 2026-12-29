extends Node
## Startet das Spiel. In der Testversion wird vorher ein geladenes, echtes Update aktiviert.
## Diese Datei steckt fest in der installierten App und laesst sich nicht per Update aendern.

const DIR := "user://update/"
const MAX_TRIES := 3
const PUBLIC_KEY := """-----BEGIN PUBLIC KEY-----
MIIBojANBgkqhkiG9w0BAQEFAAOCAY8AMIIBigKCAYEAmlRJ4KEQWif3i0ZEMhom
NUs3SO0QVu9ttBLnJc9zFn77Tpm5e77dIj/xYcyPS0hQZRGBXWGXEak15d/KELHj
TzaGn8bc5vmV1Pix+xWYGDxNSnkdjoJ+J8Bu7kuqvX1CS6sgEW8TXiDJqioYgrPh
QJ6z/RZtyITCqKPgtsINk95G2T97Wsv0eIKs7Vs7cgOc3zRxsxL6gDLVcrBfEEoL
Gw9uR28F69A5MT4RagE99KxhryjHwlmvAwZ88LDZMxPBMYf5Ce0jGREcw75oPsZD
05h6soXUPt0E+4482DMeZlA2iFZPBEDUGulYUPpj4JSilszfmpjCnMw4N/nJHbXz
FDNmjg2sN/EEP2jaRD5HsYuam9fbkimp9mtXsl/NNKwGFP0KoiPcMRZJSWTZuyl7
mbJfk0iCS78vXCUH9a5zU+ujMh9njbXZgCNgm0pFhKynrM6SewhrlWf4OETTM2BQ
kl9qldU2vgqXsKXD+Rv7z3CvoaU0zu18OM/8kSyacqvRAgMBAAE=
-----END PUBLIC KEY-----"""


func _ready() -> void:
	if enabled():
		var base: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://version.json"))
		_apply(int(base.build))
		# Erst nach dem Aktivieren laden, damit auch der Updater selbst neu sein kann.
		var updater: Node = load("res://updater.gd").new()
		updater.name = "Updater"
		updater.base_build = int(base.build)
		get_tree().root.add_child.call_deferred(updater)
	get_tree().change_scene_to_file.call_deferred("res://main.tscn")


## Nur in der Testversion; die Store-Version hat das Merkmal "autoupdate" nicht.
static func enabled() -> bool:
	return OS.has_feature("autoupdate") or test_url() != ""


## Nur zum Testen am Rechner: -- --update-url=http://...
static func test_url() -> String:
	if OS.is_debug_build():
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--update-url="):
				return a.trim_prefix("--update-url=")
	return ""


## Prueft die Unterschrift und gibt die Beschreibung des Updates zurueck, sonst {}.
static func verify(text: String) -> Dictionary:
	var json := JSON.new()
	if json.parse(text) != OK or not json.data is Dictionary:
		return {}
	var payload = json.data.get("payload")
	var sig = json.data.get("signature")
	if not payload is String or not sig is String:
		return {}
	var key := CryptoKey.new()
	if key.load_from_string(PUBLIC_KEY, true) != OK:
		return {}
	var raw := Marshalls.base64_to_raw(sig)
	if raw.is_empty() or not Crypto.new().verify(HashingContext.HASH_SHA256, payload.sha256_buffer(), raw, key):
		return {}
	if json.parse(payload) != OK or not json.data is Dictionary:
		return {}
	var m: Dictionary = json.data
	return m if m.has_all(["build", "name", "min_base", "sha256"]) else {}


static func pack_path(build: int) -> String:
	return DIR + "%d.pck" % build


static func state() -> ConfigFile:
	var c := ConfigFile.new()
	c.load(DIR + "state.cfg")
	return c


static func save_state(c: ConfigFile) -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	c.save(DIR + "state.cfg")


func _apply(base_build: int) -> void:
	var keep := ""
	if FileAccess.file_exists(DIR + "ready.json"):
		var m := verify(FileAccess.get_file_as_string(DIR + "ready.json"))
		if not m.is_empty() and int(m.build) > base_build and int(m.min_base) <= base_build:
			var build := int(m.build)
			var c := state()
			var tries := int(c.get_value("run", "tries", 0)) + 1
			if tries > MAX_TRIES:
				# Dieses Update ist mehrfach nicht gestartet: zurueck zur letzten guten Version.
				c.set_value("run", "bad", build)
				c.set_value("run", "tries", 0)
				save_state(c)
			elif FileAccess.get_sha256(pack_path(build)) == m.sha256:
				c.set_value("run", "tries", tries)
				save_state(c)
				if ProjectSettings.load_resource_pack(pack_path(build), true):
					keep = "%d.pck" % build
	for f in DirAccess.get_files_at(DIR) if DirAccess.dir_exists_absolute(DIR) else PackedStringArray():
		if f != keep and f != "state.cfg" and not (f == "ready.json" and keep != ""):
			DirAccess.remove_absolute(DIR + f)
