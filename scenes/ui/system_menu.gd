extends CanvasLayer
class_name SystemMenu

@export var save_menu_ps: PackedScene

@onready var menu_root: Control = $Root
@onready var start_btn: Button = $Root/CenterContainer/Panel/MarginContainer/VBoxContainer/Start
@onready var save_btn: Button = $Root/CenterContainer/Panel/MarginContainer/VBoxContainer/Save
@onready var load_btn: Button = $Root/CenterContainer/Panel/MarginContainer/VBoxContainer/Load
@onready var settings_btn: Button = $Root/CenterContainer/Panel/MarginContainer/VBoxContainer/Settings
@onready var quit_btn: Button = $Root/CenterContainer/Panel/MarginContainer/VBoxContainer/Quit
@onready var settings_menu: SettingsMenu = $Root/SettingsMenu
@onready var buttons_panel: PanelContainer = $Root/CenterContainer/Panel

var save_menu: SaveSlotsMenu = null

func _ready() -> void:
	start_btn.pressed.connect(_on_start_pressed)
	save_btn.pressed.connect(_on_save_pressed)
	load_btn.pressed.connect(_on_load_pressed)
	settings_btn.pressed.connect(_on_settings_pressed)
	quit_btn.pressed.connect(_on_quit_pressed)
	settings_menu.visibility_changed.connect(_on_settings_visibility_changed)

	save_menu = save_menu_ps.instantiate() as SaveSlotsMenu
	save_menu.hide()
	add_child(save_menu)

func show_menu() -> void:
	menu_root.show()
	start_btn.grab_focus()

func hide_menu() -> void:
	settings_menu.hide()
	save_menu.hide()
	menu_root.hide()

func _on_start_pressed() -> void:
	hide_menu()

func _on_save_pressed() -> void:
	save_menu.prepare(true, true)
	save_menu.show()

func _on_load_pressed() -> void:
	save_menu.prepare(false, true)
	save_menu.show()

func _on_settings_pressed() -> void:
	settings_menu.visible = not settings_menu.visible

func _on_settings_visibility_changed() -> void:
	buttons_panel.visible = not settings_menu.visible

func _on_quit_pressed() -> void:
	get_tree().quit()

func _unhandled_input(event: InputEvent) -> void:
	if not menu_root.visible or not event.is_action_pressed("ui_cancel"):
		return

	if settings_menu.visible || save_menu.visible:
		settings_menu.hide()
		save_menu.hide()
	else:
		hide_menu()
	get_viewport().set_input_as_handled()
