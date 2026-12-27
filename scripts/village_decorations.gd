extends Node3D
## Procedurally adds Sankranthi festival decorations to the village scene:
## - Central giant Muggu (Rangoli) pattern
## - Overhead marigold & mango-leaf festoon garlands (toranams)
## - Floating colorful kites swaying gently in the sky
## - Subtle warm flicker for the Bhogi bonfire light

const MARIGOLD_ORANGE := Color(0.98, 0.48, 0.06)
const MARIGOLD_YELLOW := Color(0.99, 0.82, 0.12)
const CRIMSON := Color(0.82, 0.14, 0.18)
const TEAL := Color(0.14, 0.62, 0.64)
const WHITE_CHALK := Color(0.97, 0.96, 0.92)
const MAGENTA := Color(0.78, 0.18, 0.56)
const ROYAL_BLUE := Color(0.16, 0.38, 0.84)
const MANGO_LEAF := Color(0.14, 0.46, 0.14)

var _kites: Array[Dictionary] = []
var _time: float = 0.0
var _bonfire_light: OmniLight3D


func _ready() -> void:
	_bonfire_light = get_node_or_null("../CentralPlaza/BhogiBonfire/FireLight") as OmniLight3D
	_build_central_rangoli()
	_build_rangoli_zone_pads()
	_build_plaza_festoons()
	_build_kites()
	_build_bushes()


func _process(delta: float) -> void:
	_time += delta

	# Gently sway kites in the Sankranthi breeze.
	for item in _kites:
		var node: Node3D = item["node"]
		var base_pos: Vector3 = item["base_pos"]
		var phase: float = item["phase"]
		node.position = base_pos + Vector3(
			sin(_time * 0.7 + phase) * 0.9,
			sin(_time * 1.1 + phase * 1.3) * 0.45,
			cos(_time * 0.6 + phase) * 0.7
		)
		node.rotation.z = sin(_time * 1.3 + phase) * 0.14
		node.rotation.x = deg_to_rad(25.0) + cos(_time * 0.9 + phase) * 0.08

	# Gentle warm flicker on the Bhogi bonfire light.
	if _bonfire_light:
		_bonfire_light.light_energy = 2.4 + sin(_time * 9.0) * 0.3 + cos(_time * 15.0) * 0.18


func _make_material(color: Color, roughness: float = 0.75) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	return mat


func _build_central_rangoli() -> void:
	var root := Node3D.new()
	root.name = "CentralMuggu"
	root.position = Vector3(0.0, 0.038, 0.0)
	add_child(root)

	# Concentric base discs.
	var rings := [
		{"r": 4.4, "h": 0.015, "color": CRIMSON},
		{"r": 3.85, "h": 0.018, "color": WHITE_CHALK},
		{"r": 3.25, "h": 0.022, "color": TEAL},
		{"r": 2.45, "h": 0.026, "color": MARIGOLD_YELLOW},
		{"r": 1.65, "h": 0.030, "color": MARIGOLD_ORANGE},
		{"r": 0.95, "h": 0.034, "color": MAGENTA},
		{"r": 0.45, "h": 0.038, "color": WHITE_CHALK},
	]
	for ring in rings:
		var disc := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = ring["r"]
		cyl.bottom_radius = ring["r"]
		cyl.height = ring["h"]
		cyl.radial_segments = 24
		cyl.material = _make_material(ring["color"], 0.88)
		disc.mesh = cyl
		disc.position.y = ring["h"] * 0.5
		root.add_child(disc)

	# 12 lotus petals around the outer ring.
	var petal_count: int = 12
	for i in range(petal_count):
		var angle: float = TAU * float(i) / float(petal_count)
		var petal := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.62
		cyl.bottom_radius = 0.62
		cyl.height = 0.02
		cyl.radial_segments = 10
		cyl.material = _make_material(MARIGOLD_ORANGE if i % 2 == 0 else MARIGOLD_YELLOW, 0.85)
		petal.mesh = cyl
		petal.position = Vector3(cos(angle) * 3.1, 0.028, sin(angle) * 3.1)
		root.add_child(petal)

		# Small white rice-flour dot at outer border.
		var dot := MeshInstance3D.new()
		var dot_mesh := SphereMesh.new()
		dot_mesh.radius = 0.16
		dot_mesh.height = 0.08
		dot_mesh.material = _make_material(WHITE_CHALK, 0.9)
		dot.mesh = dot_mesh
		dot.position = Vector3(cos(angle) * 4.05, 0.028, sin(angle) * 4.05)
		root.add_child(dot)


func _build_rangoli_zone_pads() -> void:
	var root := Node3D.new()
	root.name = "RangoliZoneArt"
	root.position = Vector3(-29.0, 0.04, 0.0)
	add_child(root)

	# 4 small practice Rangoli pads inside the Rangoli Challenge courtyard.
	var pad_offsets := [
		Vector3(-3.8, 0.0, -3.8),
		Vector3(3.8, 0.0, -3.8),
		Vector3(-3.8, 0.0, 3.8),
		Vector3(3.8, 0.0, 3.8),
	]
	var accent_colors := [CRIMSON, TEAL, MAGENTA, ROYAL_BLUE]
	for i in range(pad_offsets.size()):
		var pad := Node3D.new()
		pad.position = pad_offsets[i]
		root.add_child(pad)

		var outer := MeshInstance3D.new()
		var c1 := CylinderMesh.new()
		c1.top_radius = 1.6
		c1.bottom_radius = 1.6
		c1.height = 0.02
		c1.radial_segments = 16
		c1.material = _make_material(WHITE_CHALK, 0.9)
		outer.mesh = c1
		pad.add_child(outer)

		var mid := MeshInstance3D.new()
		var c2 := CylinderMesh.new()
		c2.top_radius = 1.05
		c2.bottom_radius = 1.05
		c2.height = 0.025
		c2.radial_segments = 12
		c2.material = _make_material(accent_colors[i], 0.85)
		mid.mesh = c2
		mid.position.y = 0.008
		pad.add_child(mid)

		var center := MeshInstance3D.new()
		var c3 := CylinderMesh.new()
		c3.top_radius = 0.42
		c3.bottom_radius = 0.42
		c3.height = 0.03
		c3.radial_segments = 8
		c3.material = _make_material(MARIGOLD_YELLOW, 0.85)
		center.mesh = c3
		center.position.y = 0.015
		pad.add_child(center)

	# Colorful powder bowls neatly arranged along the west edge.
	var bowl_colors := [CRIMSON, MARIGOLD_YELLOW, WHITE_CHALK, TEAL, MAGENTA]
	for i in range(bowl_colors.size()):
		var bowl := MeshInstance3D.new()
		var bm := CylinderMesh.new()
		bm.top_radius = 0.36
		bm.bottom_radius = 0.24
		bm.height = 0.22
		bm.material = _make_material(Color(0.68, 0.35, 0.2), 0.82)
		bowl.mesh = bm
		bowl.position = Vector3(-5.8, 0.11, -3.2 + float(i) * 1.6)
		root.add_child(bowl)

		var powder := MeshInstance3D.new()
		var pm := SphereMesh.new()
		pm.radius = 0.28
		pm.height = 0.18
		pm.material = _make_material(bowl_colors[i], 0.9)
		powder.mesh = pm
		powder.position = Vector3(-5.8, 0.21, -3.2 + float(i) * 1.6)
		root.add_child(powder)


func _build_plaza_festoons() -> void:
	var root := Node3D.new()
	root.name = "FestivalFestoons"
	add_child(root)

	var mat_orange := _make_material(MARIGOLD_ORANGE, 0.72)
	var mat_yellow := _make_material(MARIGOLD_YELLOW, 0.72)
	var mat_leaf := _make_material(MANGO_LEAF, 0.65)
	var flag_mats := [
		_make_material(CRIMSON, 0.75),
		_make_material(MARIGOLD_YELLOW, 0.75),
		_make_material(TEAL, 0.75),
		_make_material(MAGENTA, 0.75),
	]

	var flower_mesh := SphereMesh.new()
	flower_mesh.radius = 0.16
	flower_mesh.height = 0.32

	var leaf_mesh := BoxMesh.new()
	leaf_mesh.size = Vector3(0.18, 0.32, 0.05)

	var flag_mesh := BoxMesh.new()
	flag_mesh.size = Vector3(0.45, 0.55, 0.04)

	# 8 pole tops ringing the central festival ground.
	var plaza_pts: Array[Vector3] = []
	for i in range(8):
		var a: float = TAU * float(i) / 8.0 + PI / 8.0
		plaza_pts.append(Vector3(cos(a) * 13.0, 5.2, sin(a) * 13.0))

	# Ring garlands connecting adjacent poles around the plaza.
	for i in range(8):
		var start: Vector3 = plaza_pts[i]
		var finish: Vector3 = plaza_pts[(i + 1) % 8]
		_create_garland(root, start, finish, 12, 0.85, flower_mesh, mat_orange, mat_yellow, flag_mesh, flag_mats)

	# Diagonal overhead canopy garlands crossing above the central Muggu.
	for i in range(4):
		_create_garland(root, plaza_pts[i], plaza_pts[i + 4], 18, 1.35, flower_mesh, mat_orange, mat_yellow, leaf_mesh, [mat_leaf])


func _create_garland(
	parent: Node3D,
	start: Vector3,
	finish: Vector3,
	steps: int,
	sag: float,
	bead_mesh: Mesh,
	mat_a: Material,
	mat_b: Material,
	hang_mesh: Mesh,
	hang_mats: Array
) -> void:
	for s in range(steps + 1):
		var t: float = float(s) / float(steps)
		var pos: Vector3 = start.lerp(finish, t)
		pos.y -= sin(t * PI) * sag

		var bead := MeshInstance3D.new()
		bead.mesh = bead_mesh
		bead.material_override = mat_a if s % 2 == 0 else mat_b
		bead.position = pos
		parent.add_child(bead)

		if s > 0 and s < steps and s % 2 == 0:
			var hang := MeshInstance3D.new()
			hang.mesh = hang_mesh
			hang.material_override = hang_mats[(s / 2) % hang_mats.size()]
			hang.position = pos + Vector3(0.0, -0.36, 0.0)
			var face_dir: Vector3 = (finish - start).cross(Vector3.UP).normalized()
			hang.look_at_from_position(hang.position, hang.position + face_dir, Vector3.UP)
			parent.add_child(hang)


func _build_kites() -> void:
	var root := Node3D.new()
	root.name = "SankranthiKites"
	add_child(root)

	var kite_specs := [
		{"pos": Vector3(-8.0, 15.5, -10.0), "color": CRIMSON, "scale": 1.2, "phase": 0.0},
		{"pos": Vector3(9.5, 17.0, -8.5), "color": MARIGOLD_YELLOW, "scale": 1.0, "phase": 1.2},
		{"pos": Vector3(0.5, 19.5, -18.0), "color": TEAL, "scale": 1.35, "phase": 2.4},
		{"pos": Vector3(-18.0, 16.5, -4.0), "color": MAGENTA, "scale": 1.1, "phase": 3.1},
		{"pos": Vector3(19.0, 18.0, 2.0), "color": ROYAL_BLUE, "scale": 1.25, "phase": 4.2},
		{"pos": Vector3(6.0, 16.0, 12.0), "color": MARIGOLD_ORANGE, "scale": 1.05, "phase": 5.0},
	]

	for spec in kite_specs:
		var kite := Node3D.new()
		kite.position = spec["pos"]
		var s: float = spec["scale"]
		kite.scale = Vector3(s, s, s)
		root.add_child(kite)

		# Diamond body (rotated square).
		var body := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(1.15, 1.15, 0.06)
		bm.material = _make_material(spec["color"], 0.55)
		body.mesh = bm
		body.rotation.z = deg_to_rad(45.0)
		kite.add_child(body)

		# Tail ribbon segments.
		for t in range(3):
			var tail := MeshInstance3D.new()
			var tm := BoxMesh.new()
			tm.size = Vector3(0.18, 0.55, 0.04)
			tm.material = _make_material(WHITE_CHALK if t % 2 == 0 else spec["color"], 0.7)
			tail.mesh = tm
			tail.position = Vector3(sin(float(t)) * 0.14, -1.05 - float(t) * 0.55, 0.0)
			tail.rotation.z = 0.25 if t % 2 == 0 else -0.25
			kite.add_child(tail)

		_kites.append({
			"node": kite,
			"base_pos": spec["pos"],
			"phase": spec["phase"],
		})


func _build_bushes() -> void:
	var root := Node3D.new()
	root.name = "VillageBushes"
	add_child(root)

	var mat_green := _make_material(Color(0.22, 0.52, 0.19), 0.9)
	var mat_dark := _make_material(Color(0.16, 0.42, 0.15), 0.9)
	var mat_flower := _make_material(MARIGOLD_ORANGE, 0.75)

	var bush_positions := [
		Vector3(-12.5, 0.0, 12.5),
		Vector3(12.5, 0.0, 12.5),
		Vector3(-12.5, 0.0, -12.5),
		Vector3(12.5, 0.0, -12.5),
		Vector3(-6.0, 0.0, 22.0),
		Vector3(6.0, 0.0, 22.0),
		Vector3(-6.0, 0.0, 34.0),
		Vector3(6.0, 0.0, 34.0),
		Vector3(-18.5, 0.0, -9.5),
		Vector3(18.5, 0.0, -9.5),
		Vector3(-18.5, 0.0, 9.5),
		Vector3(18.5, 0.0, 9.5),
	]

	for i in range(bush_positions.size()):
		var bush := Node3D.new()
		bush.position = bush_positions[i]
		root.add_child(bush)

		var main := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.72
		sm.height = 0.95
		sm.material = mat_green if i % 2 == 0 else mat_dark
		main.mesh = sm
		main.position.y = 0.42
		bush.add_child(main)

		var side := MeshInstance3D.new()
		var sm2 := SphereMesh.new()
		sm2.radius = 0.48
		sm2.height = 0.7
		sm2.material = mat_dark if i % 2 == 0 else mat_green
		side.mesh = sm2
		side.position = Vector3(0.55, 0.3, 0.25)
		bush.add_child(side)

		# Tiny festive marigold dot on alternating bushes.
		if i % 2 == 0:
			var bloom := MeshInstance3D.new()
			var fm := SphereMesh.new()
			fm.radius = 0.12
			fm.height = 0.22
			fm.material = mat_flower
			bloom.mesh = fm
			bloom.position = Vector3(-0.25, 0.85, 0.35)
			bush.add_child(bloom)
