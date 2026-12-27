extends Area3D
## Interaction zone for Sankranthi Utsav competition areas (Milestone 2).
## Emits references to itself when the player enters or exits so Main can
## track a single active zone and prevent accidental multi-zone activation.

signal zone_entered(zone: Area3D)
signal zone_exited(zone: Area3D)

@export var zone_title: String = "Challenge Area"
@export var zone_subtitle: String = "Mini-game coming soon"
@export_multiline var zone_description: String = "Step inside this festive area to learn about the challenge."


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		zone_entered.emit(self)


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		zone_exited.emit(self)
