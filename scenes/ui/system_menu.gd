extends CanvasLayer
class_name SystemMenu

@onready var menu_root: Control = $Root
@onready var start_btn: Button = $Root/CenterContainer/Panel/MarginContainer/VBoxContainer/Start
@onready var settings_btn: Button = $Root/CenterContainer/Panel/MarginContainer/VBoxContainer/Settings
@onready var quit_btn: Button = $Root/CenterContainer/Panel/MarginContainer/VBoxContainer/Quit
@onready var settings_menu: SettingsMenu = $Root/SettingsMenu
@onready var buttons_panel: PanelContainer = $Root/CenterContainer/Panel

func _ready() -> void:
	start_btn.pressed.connect(_on_start_pressed)
	settings_btn.pressed.connect(_on_settings_pressed)
	quit_btn.pressed.connect(_on_quit_pressed)
	settings_menu.visibility_changed.connect(_on_settings_visibility_changed)

func show_menu() -> void:
	menu_root.show()
	start_btn.grab_focus()

func hide_menu() -> void:
	settings_menu.hide()
	menu_root.hide()

func _on_start_pressed() -> void:
	hide_menu()

func _on_settings_pressed() -> void:
	settings_menu.visible = not settings_menu.visible

func _on_settings_visibility_changed() -> void:
	buttons_panel.visible = not settings_menu.visible

func _on_quit_pressed() -> void:
	get_tree().quit()

func _unhandled_input(event: InputEvent) -> void:
	if not menu_root.visible or not event.is_action_pressed("ui_cancel"):
		return

	if settings_menu.visible:
		settings_menu.hide()
	else:
		hide_menu()
	get_viewport().set_input_as_handled()
