extends CanvasLayer
## Festival HUD for Sankranthi Utsav (Milestone 2).
## Shows title badge, control hints, zone banner, interaction prompt,
## and the competition information panel with Play and Back buttons.

signal play_pressed
signal back_pressed

@onready var zone_banner: PanelContainer = $ZoneBanner
@onready var zone_title_label: Label = $ZoneBanner/MarginContainer/VBoxContainer/ZoneTitle
@onready var zone_subtitle_label: Label = $ZoneBanner/MarginContainer/VBoxContainer/ZoneSubtitle

@onready var interact_prompt: PanelContainer = $InteractPrompt
@onready var interact_label: Label = $InteractPrompt/MarginContainer/PromptLabel

@onready var info_panel: PanelContainer = $InfoPanel
@onready var info_title_label: Label = $InfoPanel/MarginContainer/VBoxContainer/InfoTitle
@onready var info_desc_label: Label = $InfoPanel/MarginContainer/VBoxContainer/InfoDescription
@onready var info_status_label: Label = $InfoPanel/MarginContainer/VBoxContainer/StatusLabel
@onready var play_button: Button = $InfoPanel/MarginContainer/VBoxContainer/ButtonRow/PlayButton
@onready var back_button: Button = $InfoPanel/MarginContainer/VBoxContainer/ButtonRow/BackButton


func _ready() -> void:
	zone_banner.visible = false
	interact_prompt.visible = false
	info_panel.visible = false
	info_status_label.visible = false

	play_button.pressed.connect(func() -> void: play_pressed.emit())
	back_button.pressed.connect(func() -> void: back_pressed.emit())


func show_zone(title: String, subtitle: String) -> void:
	zone_title_label.text = title
	zone_subtitle_label.text = subtitle
	zone_banner.visible = true


func hide_zone() -> void:
	zone_banner.visible = false


func show_interact_prompt(message: String = "Press E to enter") -> void:
	interact_label.text = message
	interact_prompt.visible = true


func hide_interact_prompt() -> void:
	interact_prompt.visible = false


func show_info_panel(title: String, description: String) -> void:
	info_title_label.text = title
	info_desc_label.text = description
	info_status_label.text = ""
	info_status_label.visible = false
	info_panel.visible = true
	back_button.grab_focus()


func hide_info_panel() -> void:
	info_panel.visible = false
	info_status_label.visible = false


func show_panel_status(message: String) -> void:
	info_status_label.text = message
	info_status_label.visible = true
