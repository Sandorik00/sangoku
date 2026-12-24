extends Node

const FIRST_ATTACK_SCENES: Dictionary[FactionsState.FACTIONS, String] = {
	FactionsState.FACTIONS.FOREST_DWARFS: "faction_forest_dwarfs_first_attack",
	FactionsState.FACTIONS.CASTLE_HUMANS: "faction_castle_humans_first_attack",
	FactionsState.FACTIONS.DESERT_EMPIRE: "faction_desert_empire_first_attack",
	FactionsState.FACTIONS.NORD_ELVES: "faction_nord_elves_first_attack",
}

const DEFEATED_SCENES: Dictionary[FactionsState.FACTIONS, String] = {
	FactionsState.FACTIONS.FOREST_DWARFS: "faction_forest_dwarfs_defeated",
	FactionsState.FACTIONS.CASTLE_HUMANS: "faction_castle_humans_defeated",
	FactionsState.FACTIONS.DESERT_EMPIRE: "faction_desert_empire_defeated",
	FactionsState.FACTIONS.NORD_ELVES: "faction_nord_elves_defeated",
}

var _seen: Dictionary = {}

func new_game() -> void:
	_seen.clear()

func save_state(save: SaveGame) -> void:
	save.dialogue_flags = _seen.duplicate(true)

func load_state(save: SaveGame) -> void:
	_seen = save.dialogue_flags.duplicate(true)

# Player started attacking a region of target_faction
func on_player_attack_started(target_faction: FactionsState.FACTIONS) -> void:
	if not FIRST_ATTACK_SCENES.has(target_faction):
		return
	_play_once(_flag_key(target_faction, "first_attack"), FIRST_ATTACK_SCENES[target_faction])

# Call after the player captured a region, once ownership has changed
func on_player_captured_region(captured_faction: FactionsState.FACTIONS) -> void:
	if not DEFEATED_SCENES.has(captured_faction):
		return
	if _has_regions(captured_faction):
		return
	_play_once(_flag_key(captured_faction, "defeated"), DEFEATED_SCENES[captured_faction])

func _has_regions(faction: FactionsState.FACTIONS) -> bool:
	for region: Region in WorldState.ALL_REGIONS.values():
		if region.faction == faction:
			return true
	return false

func _play_once(flag: String, scene_id: String) -> void:
	if _seen.get(flag, false):
		return
	_seen[flag] = true
	Dialogue.play(scene_id)

func _flag_key(faction: FactionsState.FACTIONS, event: String) -> String:
	return "%s:%s" % [FactionsState.FACTIONS_TEXT.get(faction, str(faction)), event]
