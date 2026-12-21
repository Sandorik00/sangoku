extends Node

signal unit_data_changed(unit: Unit)

var combat_ui: Control:
	get:
		if not is_instance_valid(combat_ui):
			combat_ui = Utils.get_game_node("CanvasLayer/CombatUI") as Control
		return combat_ui
var army_count_label: PackedScene = preload("res://scenes/ui/army_count.tscn")

var panel_unit_data: Unit :
	set(new_value):
		panel_unit_data = new_value
		unit_data_changed.emit(new_value)

var unitsInCombat: Dictionary[int, Unit] = {}

var moving_unit: SanGrid.GridEntity = null
var moving_label: Label = null
var units_by_labels: Dictionary[int, Label]

func add_units_ui(unit_entities_in_combat: Array[SanGrid.GridEntity]):
	for ue in unit_entities_in_combat:
		var acl = army_count_label.instantiate() as Label

		acl.position = (ue.unitNode.global_position * 6) + (Vector2(-16, 8) * 3)
		acl.text = str(unitsInCombat[ue.id].troops)
		units_by_labels.set(ue.id, acl)
		combat_ui.add_child(acl)
	
	combat_ui.show()

func move_unit_label(unit: SanGrid.GridEntity):
	moving_unit = unit
	moving_label = units_by_labels[unit.id]

func reset_moving_label():
	moving_unit = null
	moving_label = null

func update_labels_for_units(units: Array[SanGrid.GridEntity]):
	for ue in units:
		var label = units_by_labels[ue.id]
		if ue.unitNode.unit_data.troops == 0:
			units_by_labels.erase(ue.id)
			label.queue_free()
		else:
			label.text = str(ue.unitNode.unit_data.troops)

func clear_units_ui():
	for ubl in units_by_labels.values():
		ubl.queue_free()

	units_by_labels.clear()
	unitsInCombat.clear()

	combat_ui.hide()
