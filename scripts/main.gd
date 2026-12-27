extends Node3D
## Main entry script for Sankranthi Utsav (Milestone 2).
## Connects the three competition area interaction zones to the HUD.
## Ensures only one competition zone can be active at any time.

@onready var village: Node3D = $Village
@onready var hud: CanvasLayer = $HUD

var _overlapping_zones: Array[Area3D] = []
var _active_zone: Area3D = null
var _panel_open: bool = false


func _ready() -> void:
	hud.play_pressed.connect(_on_play_pressed)
	hud.back_pressed.connect(_on_back_pressed)

	var zones_root: Node = village.get_node_or_null("ChallengeAreas")
	if zones_root == null:
		return

	for area in zones_root.find_children("*", "Area3D", true, false):
		if area.has_signal("zone_entered"):
			area.connect("zone_entered", Callable(self, "_on_zone_entered"))
		if area.has_signal("zone_exited"):
			area.connect("zone_exited", Callable(self, "_on_zone_exited"))


func _unhandled_input(event: InputEvent) -> void:
	# Allow Esc to close the info panel cleanly without toggling the camera state twice.
	if _panel_open and event.is_action_pressed("ui_cancel"):
		_close_info_panel()
		get_viewport().set_input_as_handled()
		return

	# Press E to open the currently active competition info panel.
	if event.is_action_pressed("interact") and _active_zone != null and not _panel_open:
		_open_info_panel(_active_zone)
		get_viewport().set_input_as_handled()


func _on_zone_entered(zone: Area3D) -> void:
	if not _overlapping_zones.has(zone):
		_overlapping_zones.append(zone)

	# Only activate this zone if no other zone is currently active.
	if _active_zone == null:
		_set_active_zone(zone)


func _on_zone_exited(zone: Area3D) -> void:
	_overlapping_zones.erase(zone)

	if zone != _active_zone:
		return

	# Close the panel if the player walks out of the active competition zone.
	if _panel_open:
		_close_info_panel()

	_active_zone = null

	# If the player is somehow still inside another zone, switch to it cleanly.
	if not _overlapping_zones.is_empty():
		_set_active_zone(_overlapping_zones[0])
	else:
		hud.hide_zone()
		hud.hide_interact_prompt()


func _set_active_zone(zone: Area3D) -> void:
	_active_zone = zone
	hud.show_zone(zone.zone_title, zone.zone_subtitle)
	if not _panel_open:
		hud.show_interact_prompt("Press E to enter")


func _open_info_panel(zone: Area3D) -> void:
	_panel_open = true
	hud.hide_interact_prompt()
	hud.show_info_panel(zone.zone_title, zone.zone_description)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _close_info_panel() -> void:
	_panel_open = false
	hud.hide_info_panel()
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	if _active_zone != null:
		hud.show_interact_prompt("Press E to enter")


func _on_play_pressed() -> void:
	if _active_zone == null:
		return
	hud.show_panel_status("Coming soon — %s mini-game will be added in a future milestone." % _active_zone.zone_title)


func _on_back_pressed() -> void:
	_close_info_panel()
