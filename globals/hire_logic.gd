extends Node

var all_units_data: Array[Unit] = []
var units_for_hire: Dictionary[FactionsState.FACTIONS, Dictionary] = {}

var _unit_template_paths: Array[String] = []

func _ready() -> void:
	_unit_template_paths = Utils.collect_resources_recursive("res://units/factions")

func new_game() -> void:
	all_units_data.clear()
	units_for_hire.clear()

	for path in _unit_template_paths:
		var template: Unit = ResourceLoader.load(path, "Unit") as Unit
		var unit := _copy_unit_template(template)
		all_units_data.push_back(unit)

func save_state(save: SaveGame) -> void:
	save.units_for_hire = {}
	for faction in units_for_hire:
		var slots: Dictionary = {}
		var source: Dictionary = units_for_hire[faction]
		for index in source:
			slots[index] = source[index]
		save.units_for_hire[faction] = slots

	save.hire_pool_left.clear()
	save.hire_pool_left.assign(all_units_data)

func load_state(save: SaveGame) -> void:
	units_for_hire.clear()
	for faction in save.units_for_hire:
		var source: Dictionary = save.units_for_hire[faction]
		var slots: Dictionary = {}
		for index in source:
			slots[index] = source[index]
		units_for_hire[faction] = slots

	all_units_data.clear()
	all_units_data.assign(save.hire_pool_left)

func get_units_for_faction(faction: FactionsState.FACTIONS) -> Dictionary:
	var has_faction: bool = false
	var units_dict: Dictionary = units_for_hire.get(faction, {})

	if units_for_hire.has(faction): has_faction = true
	else: has_faction = false

	if not has_faction:
		if all_units_data.is_empty(): return {}

		for i in 3:
			if all_units_data.is_empty(): break

			var random_index := int(Grng.RNG.randi() % all_units_data.size())
			units_dict.set(i, all_units_data.pop_at(random_index))

		units_for_hire.set(faction, units_dict)
	
	return units_dict

func hire_unit(faction: FactionsState.FACTIONS, index: int) -> bool:
	var units_dict: Dictionary = units_for_hire.get(faction, {})
	if units_dict.is_empty(): return false

	var faction_data: FactionData = WorldState.FACTIONS_TO_DATA.get(faction)

	var unit: Unit = units_dict.get(index)
	var cost: int = unit.troops * unit.level

	if faction_data.money >= cost:
		faction_data.money -= cost
		faction_data.units.set_last(unit)
		units_dict.erase(index)
		units_for_hire.set(faction, units_dict)

		return true
	else: return false

func _copy_unit_template(template: Unit) -> Unit:
	var unit := Unit.new()
	for prop in template.get_property_list():
		if not (prop.usage & PROPERTY_USAGE_STORAGE): continue
		if prop.name == "script": continue

		var value: Variant = template.get(prop.name)
		if value is Array:
			value = value.duplicate()
		elif value is Dictionary:
			value = value.duplicate(true)
		unit.set(prop.name, value)

	unit.recalc_final_stats()
	return unit
