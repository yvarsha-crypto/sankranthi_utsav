extends Node3D

const OUTFITS = [["Pattu Langa","7b1fa2","ff9800"],["Panche Kattu","f5f5f5","f5f5f5"],["Half Saree","2e7d32","e91e63"],["Blue Kurta","1565c0","eeeeee"]]
# name, colour, top speed, speed gain per tap, steering
const CARTS = [["Marigold (balanced)","c62828",26.0,3.0,9.0],["Peacock (fast)","00838f",29.0,2.6,8.0],["Parrot (quick turns)","558b2f",25.0,3.2,12.0]]
const NAMES = ["Village Street","Paddy Road","River Bund","Temple Road","Mango Grove","Jathara Final"]

var state := "tour"
var outfit := 0
var cart := 0
var level := 0
var unlocked := 0
var total := 0
var coins := 0
var speed := 0.0
var t := 0.0
var stun := 0.0
var length := 300.0
var world: Node3D
var player: Node3D
var rivals := []
var obstacles := []
var coin_nodes := []
var cam: Camera3D
var ui: CanvasLayer
var panel: PanelContainer
var hud: Label
var map: Control
var mats := {}
var stars := {}
var px := 0.0
var hits := 0
var music: AudioStreamPlayer
var popup: Label
var sfx: AudioStreamPlayer
var coin_sound: AudioStreamWAV
var crash_sound: AudioStreamWAV
var amp := 8.0
var wave := 55.0
const SAVE = "user://save.cfg"

func _ready():
	var env = WorldEnvironment.new()
	var e = Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("6ec6f5")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("fff1de")
	e.ambient_light_energy = 0.45
	env.environment = e
	add_child(env)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -35, 0)
	sun.light_energy = 0.85
	sun.shadow_enabled = true
	add_child(sun)
	cam = Camera3D.new()
	add_child(cam)
	ui = CanvasLayer.new()
	add_child(ui)
	hud = Label.new()
	hud.position = Vector2(20, 12)
	hud.add_theme_font_size_override("font_size", 28)
	hud.add_theme_constant_override("outline_size", 8)
	hud.add_theme_color_override("font_outline_color", Color("4a2c17"))
	ui.add_child(hud)
	popup = Label.new()
	popup.position = Vector2(0, 200)
	popup.size = Vector2(1280, 80)
	popup.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	popup.add_theme_font_size_override("font_size", 60)
	popup.add_theme_color_override("font_color", Color("ff1744"))
	popup.add_theme_color_override("font_outline_color", Color.WHITE)
	popup.add_theme_constant_override("outline_size", 12)
	popup.modulate.a = 0.0
	ui.add_child(popup)
	map = Control.new()
	map.position = Vector2(1180, 90)
	map.draw.connect(draw_map)
	ui.add_child(map)
	var cf = ConfigFile.new()
	if cf.load(SAVE) == OK:
		unlocked = cf.get_value("p", "unlocked", 0)
		total = cf.get_value("p", "total", 0)
		stars = cf.get_value("p", "stars", {})
	var song = load("res://music.mp3")
	song.loop = true
	music = player_for(song, -6.0)
	sfx = player_for(null, -4.0)
	coin_sound = wav(tone(1320.0, 0.12, 0.5))
	crash_sound = wav(tone(90.0, 0.35, 0.9))
	build()
	tour(0)

func player_for(stream: AudioStream, db: float) -> AudioStreamPlayer:
	var p = AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = db
	add_child(p)
	return p

# all sound is generated here, so no audio files are needed
func tone(freq: float, secs: float, vol: float) -> PackedFloat32Array:
	var out = PackedFloat32Array()
	out.resize(int(secs * 22050))
	for i in out.size():
		var x = i / 22050.0
		var fade = minf(x * 60.0, 1.0) * (1.0 - float(i) / out.size())
		out[i] = (sin(TAU * freq * x) + 0.3 * sin(TAU * freq * 2.0 * x)) * fade * vol * 0.7
	return out

func wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var bytes = PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32000))
	var w = AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = 22050
	w.data = bytes
	return w

func play(sound: AudioStreamWAV):
	sfx.stream = sound
	sfx.play()

func curve(z: float) -> float:
	return amp * sin((-z - 20.0) / wave) * smoothstep(20.0, 80.0, -z)

func heading(z: float) -> float:
	return atan((curve(z + 0.5) - curve(z - 0.5)))

func screen(title: String, text: String, buttons: Array):
	if panel:
		panel.queue_free()
	panel = PanelContainer.new()
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.29, 0.15, 0.07, 0.9)
	style.set_corner_radius_all(16)
	style.set_content_margin_all(18)
	panel.add_theme_stylebox_override("panel", style)
	panel.position = Vector2(30, 90)
	panel.custom_minimum_size = Vector2(430, 0)
	ui.add_child(panel)
	var v = VBoxContainer.new()
	panel.add_child(v)
	for s in [[title, 34], [text, 20]]:
		var l = Label.new()
		l.text = s[0]
		l.add_theme_font_size_override("font_size", s[1])
		v.add_child(l)
	for b in buttons:
		var btn = Button.new()
		btn.text = b[0]
		btn.add_theme_font_size_override("font_size", 22)
		btn.pressed.connect(b[1])
		v.add_child(btn)

func tour(page: int):
	state = "tour"
	var pages = ["Welcome to the Sankranthi Utsav!\nRace your bullock cart to the village arch.", "Tap UP again and again to urge your bulls.\nLEFT / RIGHT to steer.  P to pause.", "Collect gold coins. Each hit on a rock, pot or hay costs 50 points.\nThree hits and you are out. M mutes the music.\nFinish in the top 3 to unlock the next level."]
	var next = func():
		if page < 2:
			tour(page + 1)
		else:
			pick_outfit()
	screen("How to play %d/3" % (page + 1), pages[page], [["Next", next], ["Skip tour", pick_outfit]])

func pick_outfit():
	state = "menu"
	var b = []
	for i in OUTFITS.size():
		b.append([OUTFITS[i][0], func(): outfit = i; build(); pick_cart()])
	screen("Choose your outfit", "", b)

func pick_cart():
	var b = []
	for i in CARTS.size():
		b.append([CARTS[i][0], func(): cart = i; build(); pick_level()])
	b.append(["Back", pick_outfit])
	screen("Choose your cart", "", b)

func pick_level():
	state = "menu"
	screen("Level map", "Points: %d" % total, [["Change outfit / cart", pick_outfit]])
	var scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(430, 440)
	panel.get_child(0).add_child(scroll)
	var area = Control.new()
	area.custom_minimum_size = Vector2(400, 50 * 90 + 40)
	scroll.add_child(area)
	var path = Line2D.new()
	path.width = 10
	path.default_color = Color("c98d55")
	area.add_child(path)
	for i in 50:
		var p = Vector2(200 + sin(i * 0.9) * 130, 50 * 90 - 40 - i * 90)
		path.add_point(p)
		var btn = Button.new()
		btn.text = "%d\n%s" % [i + 1, "*".repeat(stars.get(i, 0))]
		btn.disabled = i > unlocked
		btn.position = p - Vector2(34, 34)
		btn.size = Vector2(68, 68)
		var st = StyleBoxFlat.new()
		st.bg_color = Color("e91e63") if i == unlocked else Color("ff9800")
		st.set_corner_radius_all(34)
		if not btn.disabled:
			btn.add_theme_stylebox_override("normal", st)
		btn.pressed.connect(func(): level = i; build(); start())
		area.add_child(btn)
	await get_tree().process_frame
	if is_instance_valid(scroll):
		scroll.scroll_vertical = 50 * 90 - unlocked * 90 - 300

func start():
	panel.queue_free()
	panel = null
	state = "race"
	t = -3.0
	popup.modulate.a = 0.0
	music.stream_paused = false
	music.play()

func mat(c: String) -> StandardMaterial3D:
	if not mats.has(c):
		var m = StandardMaterial3D.new()
		m.albedo_color = Color(c)
		mats[c] = m
	return mats[c]

func part(p: Node3D, mesh: Mesh, c: String, pos: Vector3, rot := Vector3.ZERO) -> MeshInstance3D:
	var m = MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat(c)
	m.position = pos
	m.rotation_degrees = rot
	p.add_child(m)
	return m

func box(x, y, z) -> BoxMesh:
	var b = BoxMesh.new()
	b.size = Vector3(x, y, z)
	return b

func cyl(top, bottom, h, sides := 16) -> CylinderMesh:
	var c = CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = h
	c.radial_segments = sides
	return c

func ball(r) -> SphereMesh:
	var s = SphereMesh.new()
	s.radius = r
	s.height = r * 2
	return s

func person(p: Node3D, pos: Vector3, top: String, bottom: String):
	part(p, cyl(0.22, 0.45, 0.9), bottom, pos + Vector3(0, 0.45, 0))
	part(p, cyl(0.2, 0.25, 0.65), top, pos + Vector3(0, 1.2, 0))
	part(p, ball(0.25), "b9825a", pos + Vector3(0, 1.75, 0))
	part(p, ball(0.23), "1b1008", pos + Vector3(0, 1.85, 0.07))

func team(cloth: String, top: String, bottom: String) -> Node3D:
	var n = Node3D.new()
	for x in [-0.65, 0.65]:
		part(n, box(0.75, 0.75, 1.6), "f4efe4", Vector3(x, 1.15, -1.6))
		part(n, ball(0.34), "f4efe4", Vector3(x, 1.6, -2.1))
		part(n, box(0.45, 0.5, 0.65), "e6dccb", Vector3(x, 1.5, -2.65))
		part(n, box(0.78, 0.15, 0.7), cloth, Vector3(x, 1.55, -1.4))
		for s in [-1, 1]:
			part(n, cyl(0.0, 0.07, 0.55), "d4a017", Vector3(x + s * 0.2, 1.95, -2.7), Vector3(0, 0, -s * 30))
			for z in [-2.15, -1.05]:
				part(n, cyl(0.11, 0.08, 0.8), "d8cebb", Vector3(x + s * 0.22, 0.4, z))
	part(n, box(0.12, 0.12, 2.4), "6b4226", Vector3(0, 1.0, 0.0))
	part(n, box(1.9, 0.2, 1.5), "8b5a2b", Vector3(0, 0.95, 1.4))
	part(n, box(1.9, 0.55, 0.1), cloth, Vector3(0, 1.3, 2.15))
	for k in 11:
		part(n, ball(0.11), "ff9800" if k % 2 else "ffd600", Vector3(-0.9 + k * 0.18, 1.55 - sin(k / 10.0 * PI) * 0.35, 2.23))
	for x in [-1.15, 1.15]:
		var w = TorusMesh.new()
		w.inner_radius = 0.6
		w.outer_radius = 0.8
		part(n, w, "4a2c17", Vector3(x, 0.8, 1.4), Vector3(0, 0, 90))
		for a in 4:
			part(n, box(0.08, 1.3, 0.08), "6b4226", Vector3(x, 0.8, 1.4), Vector3(a * 45, 0, 0))
	person(n, Vector3(0, 1.0, 1.2), top, bottom)
	return n

func build():
	if world:
		world.free()
	world = Node3D.new()
	add_child(world)
	rivals.clear()
	obstacles.clear()
	coin_nodes.clear()
	seed(50 + level)
	length = 300.0 + level * 12
	amp = 7.0 + min(level, 30) * 0.35
	wave = max(32.0, 55.0 - level * 0.6)
	px = 0
	coins = 0
	hits = 0
	speed = 0
	stun = 0
	var mid = -length / 2
	part(world, box(160, 0.2, length + 160), "6fa83c", Vector3(0, -0.2, mid))
	var flags = ["e53935", "1e88e5", "ffb300", "8e24aa", "43a047"]
	var i := 0
	var z := 0.0
	while z > -length - 30:
		for s in [-1, 1]:
			# thatched house
			part(world, box(5, 2.6, 5), "f3dcb4", Vector3(s * 19, 1.3, z))
			part(world, cyl(0.3, 4.6, 2.4, 4), "b08a45", Vector3(s * 19, 3.8, z), Vector3(0, 45, 0))
			# fence and spectators
			part(world, box(0.15, 0.15, 12), "7a5230", Vector3(s * 12, 0.9, z))
			part(world, box(0.25, 1.2, 0.25), "7a5230", Vector3(s * 12, 0.6, z))
			for p in 3:
				person(world, Vector3(s * 13.5, 0, z + p * 3 - 4), flags[(i + p) % 5], flags[(i + p + 2) % 5])
			# palm tree
			var tx = s * randf_range(24, 32)
			part(world, cyl(0.2, 0.4, 8), "8d6e4a", Vector3(tx, 4, z - 6))
			for a in 6:
				var leaf = part(world, box(0.7, 0.08, 3.6), "2e7d32", Vector3(tx, 8, z - 6), Vector3(-20, a * 60, 0))
				leaf.translate_object_local(Vector3(0, 0, 1.7))
		if i % 3 == 0:
			for k in 24:
				part(world, cyl(0.45, 0.0, 0.8, 3), flags[k % 5], Vector3(-11.5 + k, 11.0 - sin(k / 23.0 * PI), z))
		part(world, box(1.1, 1.1, 0.05), flags[i % 5], Vector3(randf_range(-15, 15), randf_range(9, 14), z), Vector3(0, 0, 45))
		z -= 12
		i += 1
	for az in [-8.0, -length]:
		for x in [-11.0, 11.0]:
			part(world, box(1, 8, 1), "ffb300", Vector3(x, 4, az))
		part(world, box(23, 1.2, 0.6), "e65100", Vector3(0, 8, az))
		for k in 23:
			part(world, ball(0.35), "ffd600" if k % 2 else "ff6f00", Vector3(-11 + k, 7.2, az))
	for k in int(18 + level * 1.5):
		var o = Node3D.new()
		o.position = Vector3(randf_range(-9, 9), 0, randf_range(-length + 20, -40))
		world.add_child(o)
		match k % 3:
			0: part(o, ball(0.7), "757575", Vector3(0, 0.3, 0))
			1:
				part(o, ball(0.6), "a0522d", Vector3(0, 0.6, 0))
				part(o, cyl(0.3, 0.25, 0.4), "8d4220", Vector3(0, 1.2, 0))
			2: part(o, cyl(0.1, 1.0, 1.4), "e3b23c", Vector3(0, 0.7, 0))
		obstacles.append(o)
	for k in int(length / 15):
		for j in 3:
			coin_nodes.append(part(world, cyl(0.45, 0.45, 0.1), "ffd700", Vector3([-8, -4, 0, 4, 8][k % 5], 1.0, -35 - k * 14 - j * 2), Vector3(90, 0, 0)))
	for n in world.get_children().slice(1):
		var bend = curve(n.position.z)
		n.position.x += bend
		if n is MeshInstance3D and n.mesh is BoxMesh and n.mesh.size.z == 12:
			n.rotation.y = heading(n.position.z)
	var rz := 40.0
	while rz > -length - 40:
		var seg = part(world, box(22, 0.2, 4.6), "c98d55", Vector3(curve(rz), -0.1, rz))
		seg.rotation.y = heading(rz)
		for x in [-6.0, -2.0, 2.0, 6.0]:
			part(seg, box(0.12, 0.02, 4.6), "fff8e1", Vector3(x, 0.11, 0))
		rz -= 4.0
	player = team(CARTS[cart][1], OUTFITS[outfit][1], OUTFITS[outfit][2])
	world.add_child(player)
	for r in mini(4 + int(level / 10.0), 8):
		var n = team(flags[r % 5], flags[(r + 1) % 5], "f5f5f5")
		n.position = Vector3([-8, -4, 4, 8][r % 4], 0, -floorf(r / 4.0) * 7.0)
		n.set_meta("lane", n.position.x)
		world.add_child(n)
		rivals.append(n)
	cam.position = Vector3(-2.5, 5, 9)
	cam.look_at(Vector3(-2.5, 1.5, -2))

func place() -> int:
	var p = 1
	for r in rivals:
		if r.position.z < player.position.z:
			p += 1
	return p

func draw_map():
	if state != "race" and state != "pause":
		return
	map.draw_rect(Rect2(0, 0, 70, 520), Color(0.29, 0.15, 0.07, 0.85))
	var pts = PackedVector2Array()
	for k in 47:
		pts.append(Vector2(35 + curve(-length * k / 46.0) / amp * 18, 490 - k * 10))
	map.draw_polyline(pts, Color("c98d55"), 10)
	map.draw_rect(Rect2(15, 18, 40, 10), Color("ffb300"))
	for n in rivals + [player]:
		var f = clamp(-n.position.z / length, 0.0, 1.0)
		var y = 490 - 460 * f
		map.draw_circle(Vector2(35 + curve(-length * f) / amp * 18, y), 9 if n == player else 6, Color.YELLOW if n == player else Color.WHITE)

func finish(won: bool, why: String):
	music.stop()
	state = "end"
	var p = place()
	var pts = coins * 10 - hits * 50
	if won:
		pts += [500, 300, 200][p - 1] + level * 100
	pts = maxi(pts, 0)
	total += pts
	if won:
		unlocked = maxi(unlocked, mini(level + 1, 49))
		stars[level] = maxi(stars.get(level, 0), 4 - p)
	var cf = ConfigFile.new()
	cf.set_value("p", "unlocked", unlocked)
	cf.set_value("p", "total", total)
	cf.set_value("p", "stars", stars)
	cf.save(SAVE)
	hud.text = ""
	screen("YOU WIN!" if won else "Try again", "%s\nHits: %d (-%d points)\nCoins: %d\nPoints earned: %d\nTotal: %d" % [why, hits, hits * 50, coins, pts, total], ([["Next level", func(): level += 1; build(); start()]] if won and level < 49 else []) + [["Race again", func(): build(); start()], ["Level map", func(): build(); pick_level()]])

func _unhandled_input(e):
	if not (e is InputEventKey and e.pressed and not e.echo):
		return
	if e.keycode == KEY_M:
		music.volume_db = -80.0 if music.volume_db > -80.0 else -6.0
	elif e.keycode == KEY_P and state in ["race", "pause"]:
		state = "pause" if state == "race" else "race"
		music.stream_paused = state == "pause"
	elif e.keycode == KEY_UP and state == "race" and t > 0 and stun <= 0:
		speed = min(speed + CARTS[cart][3], CARTS[cart][2])

func _process(d):
	map.queue_redraw()
	if state != "race":
		if state == "pause":
			hud.text = "PAUSED - press P"
		return
	t += d
	if t < 0:
		hud.text = "Get ready... %d" % ceil(-t)
		return
	stun -= d
	speed = max(speed - 7.0 * d, 5.0)
	var pos = player.position
	px = clamp(px + Input.get_axis("ui_left", "ui_right") * CARTS[cart][4] * d, -9.5, 9.5)
	pos.z -= speed * d
	pos.x = px + curve(pos.z)
	player.rotation.y = heading(pos.z)
	pos.y = abs(sin(t * speed)) * 0.07
	player.position = pos
	for o in obstacles:
		if o.visible and abs(o.position.x - curve(o.position.z) - px) < 1.8 and abs(o.position.z - pos.z + 1.0) < 2.2:
			o.visible = false
			speed = 5.0
			stun = 0.8
			hits += 1
			play(crash_sound)
			popup.text = "-50 points!"
			popup.position.y = 240
			popup.modulate.a = 1.0
			var tw = create_tween().set_parallel()
			tw.tween_property(popup, "position:y", 130.0, 1.2)
			tw.tween_property(popup, "modulate:a", 0.0, 1.2).set_delay(0.3)
	for c in coin_nodes:
		c.rotate_y(d * 4)
		if c.visible and abs(c.position.x - curve(c.position.z) - px) < 1.6 and abs(c.position.z - pos.z + 1.0) < 2.5:
			c.visible = false
			coins += 1
			play(coin_sound)
	for i in rivals.size():
		var r = rivals[i]
		var pace = 14.5 + level * 0.13 - (i % 4) * 0.8 + sin(t * 1.1 + i * 2) * 2.5
		r.position.z -= pace * min(t / 2.0, 1.0) * d
		var lane: float = r.get_meta("lane")
		r.position.x = lane + curve(r.position.z)
		r.rotation.y = heading(r.position.z)
		if abs(lane - px) < 2.2 and abs(r.position.z - pos.z) < 3.0:
			speed = min(speed, 10.0)
			px = clamp(px + sign(px - lane) * 4.0 * d, -9.5, 9.5)
	cam.position = Vector3(curve(pos.z + 10) + px * 0.7, 6.5, pos.z + 10)
	cam.look_at(Vector3(curve(pos.z - 8) + px * 0.7, 1.5, pos.z - 8))
	var limit = length / 12.0 + 5
	hud.text = "%s    Time left %d    Place %d/%d    Coins %d    %d m to go    Lives %d    Points %d" % ["Level %d - %s" % [level + 1, NAMES[level % 6]], max(0, ceil(limit - t)), place(), rivals.size() + 1, coins, max(0, length + pos.z), 3 - hits, coins * 10 - hits * 50]
	if hits >= 3:
		finish(false, "You are out! Your cart hit 3 obstacles.")
	elif pos.z <= -length:
		finish(place() <= 3, "You finished at place %d." % place())
	elif t > limit:
		finish(false, "Time is up.")
