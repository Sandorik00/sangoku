extends Node

const SAVE_DIR := "user://saves"
const SAVE_EXT := "tres"

# func _ready() -> void:
# 	start_new_game()

func start_new_game(player_faction: FactionsState.FACTIONS = WorldState.DEFAULT_PLAYER_FACTION) -> void:
	WorldState.new_game(player_faction)
	FactionsState.new_game()
	HireLogic.new_game()
	WorldTurnLogic.new_game()
	Grng.new_game()
	BattleMaps.new_game()
	DialogueTriggers.new_game()

func save_game(slot: int = 0) -> bool:
	var save := _create_save()
	save.version = SaveGame.CURRENT_VERSION

	_ensure_save_dir()
	var path := _slot_path(slot)
	var err := ResourceSaver.save(save, path)
	if err != OK:
		push_error("SaveManager: failed to save slot %d (error %d)" % [slot, err])
		return false

	return true

func load_game(slot: int = 0) -> bool:
	var save := _read_slot(slot)
	if save == null: return false

	_apply_save(save)
	return true

func has_save(slot: int = 0) -> bool:
	return FileAccess.file_exists(_slot_path(slot))

func delete_save(slot: int = 0) -> bool:
	var path := _slot_path(slot)
	if not FileAccess.file_exists(path): return false
	return DirAccess.remove_absolute(path) == OK

func _create_save() -> SaveGame:
	var save := SaveGame.new()
	WorldState.save_state(save)
	FactionsState.save_state(save)
	HireLogic.save_state(save)
	WorldTurnLogic.save_state(save)
	Grng.save_state(save)
	BattleMaps.save_state(save)
	DialogueTriggers.save_state(save)
	return save

func _apply_save(save: SaveGame) -> void:
	WorldState.load_state(save)
	FactionsState.load_state(save)
	HireLogic.load_state(save)
	WorldTurnLogic.load_state(save)
	Grng.load_state(save)
	BattleMaps.load_state(save)
	DialogueTriggers.load_state(save)

func _read_slot(slot: int) -> SaveGame:
	var path := _slot_path(slot)
	if not FileAccess.file_exists(path):
		push_warning("SaveManager: save slot %d not found" % slot)
		return null

	var resource := ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
	if not (resource is SaveGame):
		push_error("SaveManager: file for slot %d is not a valid save" % slot)
		return null

	var save := resource as SaveGame
	if save.version != SaveGame.CURRENT_VERSION:
		push_error("SaveManager: unsupported save version %d in slot %d" % [save.version, slot])
		return null

	return save

func _ensure_save_dir() -> void:
	if not DirAccess.dir_exists_absolute(SAVE_DIR):
		DirAccess.make_dir_recursive_absolute(SAVE_DIR)

func _slot_path(slot: int) -> String:
	return "%s/slot_%d.%s" % [SAVE_DIR, slot, SAVE_EXT]
