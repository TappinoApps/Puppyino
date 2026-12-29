extends Node
## Spielt einmal alles durch wie ein Kind und legt Bilder ab.
## godot --path . test/autotest.tscn -- <Bildordner>
var m: Node2D
var out := ""
var fails := 0
func _ready() -> void:
	out = OS.get_cmdline_user_args()[0]
	DirAccess.remove_absolute("user://kleider.cfg")
	m = load("res://main.tscn").instantiate()
	add_child(m)
	m.potty_in = 99
	run.call_deferred()
func wait(s: float) -> void: await get_tree().create_timer(s).timeout
func scr(p: Vector2) -> Vector2: return get_viewport().get_final_transform() * (m.stage.get_global_transform() * p)
func touch(p: Vector2, down: bool, i := 0) -> void:
	var e := InputEventScreenTouch.new(); e.position = scr(p); e.pressed = down; e.index = i; Input.parse_input_event(e)
func drag(a: Vector2, b: Vector2, sec: float, i := 0) -> void:
	var n := maxi(2, int(sec * 40)); var last := a
	for k in n:
		var p := a.lerp(b, float(k + 1) / n)
		var e := InputEventScreenDrag.new(); e.position = scr(p); e.relative = scr(p) - scr(last); e.index = i; Input.parse_input_event(e)
		last = p; await wait(sec / n)
func tap(p: Vector2) -> void: touch(p, true); await wait(0.08); touch(p, false)
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(out + "/" + n + ".jpg", 0.9)
func check(ok: bool, what: String) -> void:
	print(("OK    " if ok else "FEHLER ") + what)
	if not ok: fails += 1
func until(f: Callable, sec: float) -> bool:
	var t := 0.0
	while t < sec:
		if f.call(): return true
		await wait(0.1); t += 0.1
	return false
func home_again(next: String) -> void:
	if m._is_game():
		check(await until(func(): return m.mode == m.Mode.PARK and not m.busy, 9.0), "Zurueck auf dem Spielplatz"); await wait(0.5)
		await tap(m.HOME_BTN); await wait(0.8)
	check(await until(func(): return m.mode == 0 and not m.busy and m.need == next, 9.0), "Zurueck zuhause, als Naechstes: " + next)
	await wait(0.4)
func open(id: String) -> void:
	if id in m.GAMES and m.mode != m.Mode.PARK: await tap(m.buttons.park.position); await wait(0.9); check(m.mode == m.Mode.PARK, "Spielplatz offen")
	await tap(m.buttons[id].position); await wait(0.8)
	check(m.mode == m.MODE_OF[id], "Knopf oeffnet: " + id)
func rub(done: Callable, y0: float, step: float) -> void:
	touch(Vector2(470, y0), true)
	for row in 21:
		var y := y0 + (row % 7) * step
		var l := row % 2 == 0
		await drag(Vector2(460 if l else 820, y), Vector2(820 if l else 460, y), 0.4)
		if done.call(): break
	touch(Vector2(640, y0), false)
func choose(i: int) -> void:
	if m.mode != m.Mode.MEET: await tap(m.buttons.friends.position); await wait(0.8)
	check(m.mode == m.Mode.MEET, "Auswahl ist offen")
	await tap(m._meet_pos(i) + Vector2(0, -120)); await wait(1.7)
	check(m.mode == 0 and m.who == i, "Figur gewaehlt: " + m.FIGURES[i])
func item_by_taps(what: String, max_taps := 6) -> void:
	for k in max_taps:
		if m.busy: break
		await tap(m._item().position); await wait(0.45)
	check(m.busy, what)
func doctor(name: String, next: String) -> void:
	await open("doctor"); await wait(0.6)
	for s in 3:
		check(await until(func(): return not m.busy and m.step == s, 6.0), name + " Spital, Schritt %d bereit" % (s + 1))
		if s == 1:  # einmal ziehen statt tippen
			var p: Vector2 = m._item().position
			touch(p, true); await drag(p, m._goal(), 0.5); touch(m._goal(), false); check(m.busy, name + " Ziehen klappt")
		else: await item_by_taps(name + " Antippen klappt")
		await wait(1.1); await shot("spital_%s_%d" % [name, s + 1])
	await home_again(next)
func dentist(name: String, next: String) -> void:
	await open("dentist"); await shot("zahn_%s_1" % name)
	var c: Vector2 = m._goal()
	touch(c + Vector2(-130, -50), true)
	for row in 12:
		var y := -55.0 if row % 4 < 2 else 48.0
		await drag(c + Vector2(-120 if row % 2 == 0 else 120, y), c + Vector2(120 if row % 2 == 0 else -120, y), 0.5)
		if row == 1: await shot("zahn_%s_2" % name)
		if m.busy: break
	touch(c, false); check(m.cup.visible, name + " Zahnmonster weg, Becher kommt"); await wait(1.1)
	await item_by_taps(name + " Ausspuelen"); await wait(1.6); await shot("zahn_%s_3" % name); await home_again(next)
func run() -> void:
	var part: String = OS.get_cmdline_user_args()[1]
	await wait(0.8); await shot("00_auswahl")
	if part == "c": await choose(1)
	elif part == "d": await choose(2)
	else: await choose(0)
	await shot("01_zuhause")
	if part == "formate":
		for w in [0, 3, 4, 5]:
			m._choose(w)
			for id in (["doctor", "dentist", "dress"] if w == 0 else ["tease", "swing"] if w == 4 else ["carrot", "music", "peek"] if w == 5 else ["milk", "bubbles", "doctor", "dentist", "dress", "potty"]):
				m.busy = false; m.need = ("park" if id in m.GAMES else id); m._enter(0); await wait(0.25)
				if id == "doctor": await shot("02_zuhause_%d" % w)
				await open(id); await wait(0.6); await shot("1_%d_%s" % [w, id])
	elif part == "c":
		await open("milk"); await item_by_taps("Flaeschchen nur durch Antippen"); await wait(1.0); await shot("02_trinken"); await home_again("bath"); await shot("03_schmutzig")
		await open("bath"); await rub(func(): return m.rinsing, 190, 48); check(m.rinsing, "Baby eingeseift"); await shot("04_schaum"); await wait(1.0)
		touch(Vector2(480, 240), true)
		for k in 6:
			await drag(Vector2(460 if k % 2 == 0 else 820, 240), Vector2(820 if k % 2 == 0 else 460, 240), 1.3)
			if m.busy: break
		touch(Vector2(640, 240), false); check(m.busy, "Baby abgeduscht"); await home_again("dress"); m.need = "park"; m._enter(0); await wait(0.3)
		await open("bubbles"); await wait(0.4); await shot("05_blasen")
		for k in 40:
			if m.busy or m.bubbles.is_empty(): break
			await tap(m.bubbles[0].node.position); await wait(0.25)
		check(m.pops >= 10, "Zehn Seifenblasen geplatzt"); await home_again("doctor"); await shot("06_krank")
	elif part == "e":
		await choose(3); m.need = "sleep"; m._enter(0); await wait(0.3); await open("sleep")
		check(m.bottle.visible, "Schoppen steht am Bett"); check(await until(func(): return m.hand.visible, 5.5), "Zeigehand am Schoppen"); await shot("schoppen_1")
		touch(m.bottle.position, true); await drag(m.bottle.position, Vector2(380, 420), 0.3); touch(Vector2(380, 420), false); await wait(0.2)
		check(not m.busy and not m.tucked, "Schoppen unterwegs losgelassen")
		await item_by_taps("Schoppen durch Antippen"); await wait(1.2); await shot("schoppen_2")
		check(await until(func(): return m.drunk and not m.busy, 6.0), "Baby hat getrunken und ist muede"); await wait(0.3); await shot("muede")
		touch(Vector2(600, 560), true); await drag(Vector2(600, 560), Vector2(600, 330), 0.5); touch(Vector2(600, 330), false)
		check(m.tucked, "Baby zugedeckt"); await wait(0.5); await shot("bett"); await tap(m.LAMP_POS); await wait(3.0); check(m.puppy.asleep, "Baby schlaeft"); await shot("schlaeft")
		check(await until(func(): return m.buttons.sun.visible and not m.busy, 6.0), "Sonne"); await wait(0.5); await tap(m.buttons.sun.position); await home_again("milk")
		# Zuerst zudecken und erst danach trinken geht auch, ganz ohne Schoppen ebenso.
		m.need = "sleep"; m._enter(0); await wait(0.3); await open("sleep")
		touch(Vector2(600, 560), true); await drag(Vector2(600, 560), Vector2(600, 330), 0.5); touch(Vector2(600, 330), false)
		check(m.tucked and m.bottle.visible, "Zuerst zugedeckt"); await wait(0.4)
		touch(m.bottle.position, true); await drag(m.bottle.position, m._goal(), 0.5); touch(m._goal(), false); check(m.busy, "Schoppen unter der Decke"); await wait(1.0); await shot("schoppen_3")
		check(await until(func(): return m.drunk and not m.busy, 6.0), "Ausgetrunken"); await tap(m.HOME_BTN); await wait(1.0)
		await open("sleep"); touch(Vector2(600, 560), true); await drag(Vector2(600, 560), Vector2(600, 330), 0.5); touch(Vector2(600, 330), false); await wait(0.4)
		await tap(m.LAMP_POS); await wait(3.0); check(m.puppy.asleep and not m.bottle.visible, "Schlaeft auch ohne Schoppen")
	elif part == "w":
		for w in [1, 2, 3]:
			await choose(w)
			if w == 1:
				m.potty_in = 1; await open("milk"); await item_by_taps("Schoppen"); await home_again("potty"); await shot("w1_0_meldet"); check(m.actors[1].later == "bath", "Baden wartet")
				await open("potty"); await tap(m.HOME_BTN); await wait(1.0); check(m.mode == 0 and m.need == "potty", "Verlassen geht, Wunsch bleibt")
			elif w == 2: m.puppy.wear("hose", "latz"); m.puppy.wear("kleid", "pulli"); m.need = "dress"; m._enter(0); await wait(0.4)
			else: m.puppy.wear("kleid", "tutu"); m.puppy.wear("hose", "ringel")
			await open("potty"); await shot("w%d_1" % w)
			if w == 1: check(await until(func(): return m.hand.visible, 5.5), "Zeigehand am Toepfchen")
			if w == 2: touch(m.potty.position, true); await drag(m.potty.position, Vector2(660, 600), 0.4); touch(Vector2(660, 600), false)
			else: await item_by_taps("Toepfchen antippen")
			check(await until(func(): return m.step == 1 and not m.busy, 3.0), "Baby sitzt"); await wait(0.3); await shot("w%d_2" % w)
			if w == 3: check(await until(func(): return m.busy, 12.0), "Klappt auch ohne Tippen")
			else:
				for k in 4: await tap(Vector2(640, 450)); await wait(0.3)
				check(m.busy, "Geschafft")
			await wait(0.8); await shot("w%d_3" % w); check(await until(func(): return m.step == 2 and not m.busy, 5.0), "Haende waschen"); await shot("w%d_4" % w)
			await item_by_taps("Seife"); await wait(1.0); await shot("w%d_5" % w); await home_again(["", "bath", "dress", "milk"][w])
		await tap(m.buttons.friends.position); await wait(0.8); await choose(4); check(not m.buttons.potty.visible, "Tiere haben kein Toepfchen")
	elif part == "p":
		for w in [1, 0]:
			await choose(w); m.need = "park"; m._enter(0); await wait(0.3); await shot("p%d_0" % w)
			await open("peek"); await wait(0.6); await shot("p%d_1" % w)
			for k in 4:
				check(await until(func(): return m.ball_free, 6.0), "Versteckt"); await wait(0.4)
				if k == 0: await shot("p%d_2" % w); await tap(m.BUSHES[(m.hidden_in + 1) % 3]); await wait(0.4); check(m.pops == 0, "Falscher Busch schadet nicht")
				await tap(m.BUSHES[m.hidden_in]); await wait(0.5); check(m.pops == k + 1, "Gefunden")
				if k == 1: await shot("p%d_3" % w)
			check(await until(func(): return m.mode == m.Mode.PARK and not m.busy, 9.0), "Zurueck auf dem Spielplatz"); await wait(0.5); await shot("p%d_park" % w)
			await open("music"); touch(Vector2(120, 580), true); await drag(Vector2(120, 580), Vector2(1160, 580), 1.2); touch(Vector2(1160, 580), false)
			check(m.dressed == 8, "Acht Toene beim Wischen: %d" % m.dressed); await tap(Vector2(265, 560)); await tap(Vector2(265, 560)); await wait(0.1); check(m.dressed == 10, "Gleicher Ton zweimal"); await shot("p%d_4" % w)
			await tap(m.DONE_BTN); check(m.busy, "Fertig mit Musik"); check(await until(func(): return m.mode == m.Mode.PARK and not m.busy, 9.0), "Zurueck"); await wait(0.5)
			await open("swing"); await shot("p%d_5" % w)
			for k in 9: await tap(Vector2(640, 420)); await wait(0.45)
			check(absf(m.swing) <= 0.63 and m.buttons.done.visible, "Schaukelt"); await until(func(): return absf(m.swing) > 0.4, 4.0); await shot("p%d_6" % w)
			await tap(m.DONE_BTN); await wait(0.3); await shot("p%d_7" % w); await home_again("doctor"); check(m.puppy.rotation == 0.0, "Steht wieder gerade")
	elif part == "g":
		for w in [4, 5, 6, 7]:
			await choose(w); await shot("%d_zuhause" % w)
			await open("feed"); await wait(0.3); await shot("%d_napf" % w); await item_by_taps("Napf"); await wait(1.0); await home_again("bath")
			m.need = "brush"; m._enter(0); await wait(0.3); await open("brush"); await shot("%d_buersten" % w); await rub(func(): return m.busy, 170, 55); check(m.busy, "Gebuerstet"); await home_again("dress")
			var id := "tease" if w == 4 else "carrot"
			m.need = ("park" if id in m.GAMES else id); m._enter(0); await wait(0.3); await open(id); await shot("%d_spiel1" % w)
			if w == 4:
				touch(Vector2(900, 300), true)
				for k in 16:
					await drag(Vector2(900 if k % 2 == 0 else 350, 330), Vector2(350 if k % 2 == 0 else 900, 330), 0.45)
					if k == 2: await shot("4_spiel2")
					if m.throws >= 3: break
				touch(Vector2(350, 330), false)
				check(m.throws >= 3, "Kaetzchen faengt die Feder")
				for k in 12:
					if m.busy: break
					await tap(Vector2(300 + 90 * k, 350)); await wait(0.5)
			else:
				for i in 6:
					var p: Vector2 = m.beds[i].at + Vector2(0, -30)
					if i % 2: touch(p, true); await drag(p, p + Vector2(0, -130), 0.4); touch(p + Vector2(0, -130), false)
					else:
						for k in 3: await tap(p); await wait(0.15)
						if i == 2: await shot("%d_spiel2" % w)
					check(m.beds[i].done, "Karotte %d ist draussen" % (i + 1)); await wait(0.5)
				await shot("%d_spiel3" % w)
			check(await until(func(): return m.busy, 5.0), "Spiel geschafft"); await home_again("doctor")
			await doctor("tier%d" % w, "dentist"); await dentist("tier%d" % w, "sleep")
			await open("sleep"); check(not m.bottle.visible, "Tier ohne Schoppen"); touch(Vector2(600, 560), true); await drag(Vector2(600, 560), Vector2(600, 330), 0.5); touch(Vector2(600, 330), false); await wait(0.4)
			await tap(m.LAMP_POS); await wait(3.6); check(m.puppy.asleep, "Schlaeft"); await shot("%d_schlaeft" % w)
			check(await until(func(): return m.buttons.sun.visible and not m.busy, 7.0), "Sonne"); await wait(0.5); await tap(m.buttons.sun.position); await home_again("feed")
	elif part == "l" or part == "m":
		# Die Figuren leben: sie schauen dem Finger nach, lachen und lassen sich streicheln.
		for w in ([0, 1, 2, 3] if part == "l" else [4, 5, 6, 7]):
			await choose(w); var n: String = m.FIGURES[w]; var c: Vector2 = m.puppy.position
			touch(Vector2(275, 250), true); await wait(0.4); check(m.puppy._look_now.x < -0.5, n + " schaut nach links zum Finger"); touch(Vector2(275, 250), false)
			touch(Vector2(1005, 250), true); await wait(0.5); check(m.puppy._look_now.x > 0.5, n + " schaut nach rechts zum Finger"); touch(Vector2(1005, 250), false)
			await wait(1.5)
			await tap(c + Vector2(0, -100)); check(m.puppy._tickle > 0.0, n + " ist am Bauch kitzlig"); await wait(0.2); await shot("l%d_bauch" % w); await wait(1.5)
			await tap(c + Vector2(60, -400)); check(m.puppy._happy > 0.0 and m.puppy._twitch.y > 0.0, n + " zuckt mit dem Ohr"); await wait(1.6)
			await tap(c + Vector2(0, m.puppy.mouth_y() - 26.0) * m.puppy.scale); 
			var stups := 0.0; var foto := false
			for k in 40:
				await m.get_tree().process_frame
				stups = maxf(stups, absf(m.puppy._bounce))
				if not foto and stups > 0.08: foto = true; await shot("l%d_nase" % w)
			print("      Stups ", snappedf(stups, 0.001)); check(stups > 0.08, n + " stupst zurueck"); await wait(1.6)
			for k in 4: await tap(c + Vector2(0, -100)); await wait(0.15)
			check(m.puppy._tickle > 1.0 and m.tickles == 0, n + " hat einen Lachanfall"); await wait(0.3); await shot("l%d_lachen" % w); await wait(2.0)
			check(absf(m.puppy.position.y - m.HOME_POS.y) < 0.5 and absf(m.puppy._bounce) < 0.01, n + " sitzt wieder ruhig")
			touch(c + Vector2(-120, -330), true)
			for k in 4: await drag(c + Vector2(-120 if k % 2 == 0 else 120, -330), c + Vector2(120 if k % 2 == 0 else -120, -330), 0.35)
			check(m.puppy.petted(), n + " geniesst das Streicheln"); await shot("l%d_streicheln" % w)
			touch(c + Vector2(-120, -330), false); await wait(0.7); check(not m.puppy.petted(), n + " Streicheln vorbei")
			check(m.mode == 0 and not m.busy, n + " ist noch zuhause")
		# Mitten im Freudensprung weiter: danach sitzt die Figur richtig.
		for k in 4: await tap(m.puppy.position + Vector2(0, -100))
		await tap(m.buttons.friends.position); await wait(1.2); check(m.puppy.position.distance_to(m._meet_pos(m.who)) < 60.0, "Sitzt in der Auswahl richtig")
		touch(Vector2(20, 300), true); await wait(0.5)
		var alle := true
		for i in 8: alle = alle and m.actors[i].rig._look_now.x < -0.05
		check(alle, "Alle schauen zum Finger"); touch(Vector2(20, 300), false); await shot("l_alle")
	elif part == "f":
		for w in [0, 2]:
			await choose(w); m.need = "dress"; m._enter(0); await wait(0.3); await open("dress"); await shot("kiste_%d" % w)
			if w == 0: check(await until(func(): return m.hand.visible, 5.5), "Zeigehand zur Kleiderkiste")
			check(not m.buttons.done.visible, "Fertig-Knopf erst nach dem ersten Teil")
			for i in 16:
				var p: Vector2 = m.wardrobe[i].position; var teil: Array = m.WARDROBE[i]
				if i % 3 == 0: touch(p, true); await drag(p, Vector2(640, 300 + i * 20), 0.25); touch(Vector2(640, 300), false)
				elif i % 3 == 1: touch(p, true); await drag(p, Vector2(560, 90), 0.2); touch(Vector2(560, 90), false)
				else: await tap(p)
				await wait(0.55); check(m.puppy.worn[teil[0]] == teil[1], "Traegt " + teil[1])
				if i in [3, 7, 10, 13, 15]: await wait(0.8); await shot("an_%d_%d" % [w, i])
			await tap(m.wardrobe[11].position); await wait(0.2); check(m.puppy.worn.kleid == "" and m.puppy.worn.hose == "punkte", "Wieder ausgezogen, Hose bleibt")
			await tap(m.wardrobe[10].position); await wait(0.6)
			await tap(m.buttons.done.position); await wait(0.5); check(m.busy, "Zeigt sich"); await home_again("park"); await shot("zuhause_%d" % w)
			for id in ["bath", "sleep", "doctor", "dentist"]:
				await open(id); await wait(0.7); await shot("m_%d_%s" % [w, id]); await tap(m.HOME_BTN); await wait(1.0)
		await tap(m.buttons.friends.position); await wait(1.0); await shot("alle")
		m._load_clothes(); var c := ConfigFile.new(); c.load("user://kleider.cfg"); check(c.get_value("dog", "kleid") == "held", "Kleider sind gespeichert")
	elif part == "d":
		m.need = "doctor"; m._enter(0); await wait(0.3)
		await doctor("ben", "dentist"); await dentist("ben", "sleep")
		await choose(0); m.need = "dentist"; m._enter(0); await wait(0.3); await dentist("hund", "sleep")
		await choose(2); check(m.need == "sleep", "Jede Figur merkt sich ihren Tag")
	elif part == "a":
		await tap(Vector2(640, 380)); await wait(0.3)
		await open("feed")
		check(await until(func(): return m.hand.visible, 5.0), "Zeigehand nach Pause")
		touch(m.bowl.position, true); await drag(m.bowl.position, Vector2(930, 560), 0.4); touch(Vector2(930, 560), false); await wait(0.2)
		check(m.bowl.position.x < 1000 and not m.busy, "Loslassen unterwegs schadet nicht")
		touch(m.bowl.position, true); await drag(m.bowl.position, Vector2(760, 620), 0.4); touch(Vector2(760, 620), false)
		check(m.busy, "Napf rastet ein"); await home_again("bath")
		await open("bath"); touch(Vector2(200, 600), true, 3)
		await rub(func(): return m.rinsing, 190, 48)
		check(m.rinsing, "Eingeseift, trotz aufliegender Hand"); await wait(1.0)
		touch(Vector2(480, 240), true)
		for k in 6:
			await drag(Vector2(460 if k % 2 == 0 else 820, 240), Vector2(820 if k % 2 == 0 else 460, 240), 1.3)
			if m.busy: break
		touch(Vector2(640, 240), false); touch(Vector2(200, 600), false, 3)
		check(m.busy, "Abgeduscht"); await home_again("brush"); await shot("02_zerzaust")
		await open("brush"); check(await until(func(): return m.hand.visible, 5.0), "Zeigehand beim Buersten"); await shot("03_buersten")
		await rub(func(): return m.busy, 170, 55); check(m.busy, "Fell gebuerstet"); await wait(0.5); await shot("04_gebuerstet"); await home_again("dress"); await shot("05_zuhause")
	else:
		m.need = "park"; m._enter(0); await wait(0.2)
		await open("play")
		await tap(m.ball.position); await wait(0.4); await shot("05_wurf"); await wait(1.0); await shot("06_laufen")
		await tap(Vector2(300, 300))  # Tippen waehrenddessen schadet nicht
		await wait(0.9); await shot("07_bringen")
		for p in [Vector2(200, 560), Vector2(1100, 300)]:
			check(await until(func(): return m.ball_free, 5.0), "Ball ist wieder da"); await tap(p)
		await home_again("doctor"); await shot("08_aua")
		await doctor("hund", "dentist"); await shot("10_pflaster"); m.need = "sleep"; m._enter(0); await wait(0.3)
		# mitten im Spiel nach Hause
		await open("play"); await tap(Vector2(1100, 500)); await wait(0.5); await tap(m.HOME_BTN); await wait(4.0)
		check(m.mode == 0 and not m.busy and m.need == "sleep", "Abbruch mitten im Ballspiel"); await shot("11_nach_abbruch")
		await open("sleep"); check(not m.bottle.visible, "Karamell braucht keinen Schoppen"); await shot("12_bett")
		check(await until(func(): return m.hand.visible, 5.0), "Zeigehand an der Decke")
		touch(Vector2(600, 560), true); await drag(Vector2(600, 560), Vector2(600, 520), 0.3); await drag(Vector2(600, 520), Vector2(600, 600), 0.3)
		check(not m.tucked and m.blanket.position.y < 515.0, "Decke rutscht nicht zurueck"); touch(Vector2(600, 600), false)
		touch(Vector2(600, 560), true); await drag(Vector2(600, 560), Vector2(600, 330), 0.5); touch(Vector2(600, 330), false)
		check(m.tucked, "Zugedeckt"); await wait(0.6); await shot("13_zugedeckt")
		await tap(m.LAMP_POS); await wait(4.0); check(m.puppy.asleep, "Licht aus, Welpe schlaeft"); await shot("14_schlaeft")
		check(await until(func(): return m.buttons.sun.visible and not m.busy, 6.0), "Sonne erscheint"); await wait(0.5); await shot("15_sonne")
		await tap(m.buttons.sun.position); await home_again("feed"); await shot("16_neuer_tag")
	print("Fehler: ", fails); get_tree().quit(fails)
