extends Node

func get_game_node(path: String) -> Node:
	var scene := get_tree().current_scene
	if scene == null: return null
	return scene.get_node_or_null(path)

func nextEnumMember(enumz: Dictionary, current: int):
	return wrapi(current + 1, 0, enumz.size() - 1)

func prevEnumMember(enumz: Dictionary, current: int):
	if current - 1 < 0:
		return 0
	return wrapi(current - 1, 0, enumz.size() - 1)

class TurnOrderArray extends RefCounted:
	var _data: Array[SanGrid.GridEntity]
	var _index: int = -1
	var _offset: int = 0

	func _init(__data: Array[SanGrid.GridEntity] = []) -> void:
		_data = __data

	func _sort_initiative(a: SanGrid.GridEntity, b: SanGrid.GridEntity):
		var unit_data_a: Unit = CombatData.unitsInCombat[a.id]
		var unit_data_b: Unit = CombatData.unitsInCombat[b.id]

		return unit_data_a.initiative > unit_data_b.initiative

	func sort_by_initiative():
		_data.sort_custom(_sort_initiative)

	func get_array_copy():
		return _data.duplicate()

	func get_next() -> SanGrid.GridEntity:
		if _data.is_empty(): return null

		_index = wrapi(_index + 1 + _offset, 0, _data.size())
		_offset = 0
		var result = _data[_index]

		return result

	func remove_unit(unit: SanGrid.GridEntity):
		var unit_index = _data.find(unit)
		_data.remove_at(unit_index)
		
		# if unit_index < _index:
		# 	_index = wrapi(_index - 1, 0, _data.size())
		# elif unit_index == _index:
		# 	_index = wrapi(_index, 0, _data.size())
		if unit_index <= _index:
			_offset = -1

		# _index = wrapi(_index, 0, _data.size())

func get_actions_for_relation(relation: int):
	# if relation > Types.FACTION_RELATIONS_MAP.ALLY:
	# 	return Types.ACTIONS_FOR_RELATIONS.get(Types.FACTION_RELATIONS_MAP.ALLY)
	# elif relation > Types.FACTION_RELATIONS_MAP.FRIENDLY:
	# 	return Types.ACTIONS_FOR_RELATIONS.get(Types.FACTION_RELATIONS_MAP.FRIENDLY)
	# elif relation > Types.FACTION_RELATIONS_MAP.WARY:
	# 	return Types.ACTIONS_FOR_RELATIONS.get(Types.FACTION_RELATIONS_MAP.WARY)
	# else:
	return Types.ACTIONS_FOR_RELATIONS.get(Types.FACTION_RELATIONS_MAP.ENEMY)

func get_actions_for_property(region: Region, faction: FactionsState.FACTIONS):
	var property_type: Types.REGION_PROPERTY_TYPE = Types.REGION_PROPERTY_TYPE.NONE
	# if region.province.faction == faction:
	# 	property_type = Types.REGION_PROPERTY_TYPE.CASTLE
	if region.faction == faction:
		# property_type = Types.REGION_PROPERTY_TYPE.REINFORCEMENTS
		property_type = Types.REGION_PROPERTY_TYPE.CASTLE

	return Types.ACTIONS_FOR_PROPERTY.get(property_type, [])

func determine_if_rechable(faction: FactionsState.FACTIONS, region: Region) -> bool:
	var target_province: Province = region.province

	if target_province.faction == faction || region.faction == faction:
		return true

	var valid_neighbors := target_province.neighbors

	for province: Province in WorldState.ALL_PROVINCES.values():
		if province.faction == faction && valid_neighbors.has(province.id):
			return true

	return false

func collect_resources(dir_path: String) -> Array[String]:
	var file_paths: Array[String] = []
	
	var files = ResourceLoader.list_directory(dir_path)
	
	var base_path = dir_path if dir_path.ends_with("/") else dir_path + "/"
	
	for file_name in files:
		if file_name.ends_with("/"):
			continue
			
		file_paths.append(base_path + file_name)
		
	return file_paths

func collect_resources_recursive(start_path: String) -> Array[String]:
	var dirs = [start_path]
	var file_paths: Array[String] = []

	while not dirs.is_empty():
		var dir_path = dirs.pop_back()
		
		var files = ResourceLoader.list_directory(dir_path)
		var base_path = dir_path if dir_path.ends_with("/") else dir_path + "/"

		for full_name in files:
			var path = base_path + full_name

			if full_name.ends_with("/"):
				dirs.append(path.trim_suffix("/"))
				continue

			file_paths.append(path)
	
	return file_paths

# Dictionary
func get_factions_with_max_regions(dict: Dictionary[FactionsState.FACTIONS, int]) -> Array[FactionsState.FACTIONS]:
	if dict.is_empty():
		return []

	var max_keys: Array[FactionsState.FACTIONS] = []
	var max_value: int = -1

	for key in dict.keys():
		var current_value: int = dict.get(key)
		
		if current_value > max_value:
			max_value = current_value
			max_keys = [key]
		elif current_value == max_value:
			max_keys.push_back(key)

	return max_keys
