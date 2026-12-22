extends PanelContainer
class_name SaveSlotsMenu

const GAME_SCENE := "res://main.tscn"

@export var title: Label
@export var slot1: Button
@export var slot2: Button
@export var slot3: Button
@export var close_btn: Button

var is_save_mode: bool = false
var is_in_game: bool = false

# call after? adding to the scene
func prepare(is_save: bool, in_game: bool):
	if is_save:
		title.text = "Save"
		is_save_mode = true
	else:
		title.text = "Load"
		is_save_mode = false
	
	is_in_game = in_game

func _ready() -> void:
	close_btn.pressed.connect(hide)

	slot1.pressed.connect(_on_slot_pressed.bind(1))
	slot2.pressed.connect(_on_slot_pressed.bind(2))
	slot3.pressed.connect(_on_slot_pressed.bind(3))

func _on_slot_pressed(slot: int):
	if is_save_mode:
		if SaveManager.save_game(slot): hide()
		return
	
	if not SaveManager.load_game(slot): return

	if is_in_game:
		get_tree().reload_current_scene()
	else:
		get_tree().change_scene_to_file(GAME_SCENE)
