extends Control

const DIALOGUE_PANEL_NAME := "DialoguePanel"

@onready var start_btn: Button = $CenterContainer/VBoxContainer/Start
@onready var settings_btn: Button = $CenterContainer/VBoxContainer/Settings
@onready var quit_btn: Button = $CenterContainer/VBoxContainer/Quit
@onready var settings_menu: SettingsMenu = $SettingsMenu
@onready var music: AudioStreamPlayer = get_node_or_null("../../AudioStreamPlayer")

func _ready() -> void:
	start_btn.pressed.connect(_on_start_pressed)
	settings_btn.pressed.connect(_on_settings_pressed)
	quit_btn.pressed.connect(_on_quit_pressed)
	start_btn.grab_focus()

	Dialogue.started.connect(_on_dialogue_started)
	_hide_dialogue_panel()

func _on_dialogue_started(_scene_id: String) -> void:
	if visible:
		_hide_dialogue_panel()

func _on_start_pressed() -> void:
	hide()
	_show_dialogue_panel()

	if music and not music.playing:
		music.play()

func _on_settings_pressed() -> void:
	settings_menu.visible = not settings_menu.visible

func _on_quit_pressed() -> void:
	get_tree().quit()

# Dialogue panel eats all input while visible, so it must stay hidden under the menu
func _hide_dialogue_panel() -> void:
	var panel := get_tree().root.get_node_or_null(DIALOGUE_PANEL_NAME)
	if panel:
		panel.visible = false

func _show_dialogue_panel() -> void:
	var panel := get_tree().root.get_node_or_null(DIALOGUE_PANEL_NAME)
	if panel and Dialogue.is_playing():
		panel.visible = true
