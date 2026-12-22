extends Node

signal player_data_changed()

const DEFAULT_PLAYER_FACTION: FactionsState.FACTIONS = FactionsState.FACTIONS.RAVINE_HUMANS

var player_faction: FactionsState.FACTIONS = DEFAULT_PLAYER_FACTION

var region_icon_ps: PackedScene = preload("uid://si1chjm11vou")

# player
## { commander_id: [Unit] }
var DEFAULT_ENEMY_UNITS: UnitsStateDictionary = UnitsStateDictionary.new({
	0: preload("uid://cb8vsyda8rl5e"),
	1: preload("uid://c4fqm3lvds4y8"),
})

# regions
## Dictionary[FactionsState.FACTIONS, Array[RegionIcon]]
var DEFAULT_REGIONS: Dictionary[FactionsState.FACTIONS, Array] = {}

var ALL_PROVINCES: Dictionary[int, Province] = {}
var ALL_REGIONS: Dictionary[int, Region] = {}

var ALL_REGION_ICONS: Dictionary[int, RegionIcon] = {}

var PLAYER_DATA: FactionData = null
var PLAYER_UNITS: UnitsStateDictionary = null
var FACTIONS_TO_DATA: Dictionary[FactionsState.FACTIONS, FactionData] = {}

func new_game(faction: FactionsState.FACTIONS = DEFAULT_PLAYER_FACTION) -> void:
	player_faction = faction
	ALL_REGIONS.clear()
	ALL_PROVINCES.clear()
	FACTIONS_TO_DATA.clear()

	for path in Utils.collect_resources("res://regions/resources/region_res/free_mode/regions"):
		var template: Region = ResourceLoader.load(path, "Region") as Region
		var res := _copy_region(template)
		ALL_REGIONS.set(res.id, res)

	for path in Utils.collect_resources("res://regions/resources/region_res/free_mode/provinces"):
		var template: Province = ResourceLoader.load(path, "Province") as Province
		var res := _copy_province(template)
		ALL_PROVINCES.set(res.id, res)

	for path in Utils.collect_resources("res://campaigns/free_mode"):
		var template: FactionData = ResourceLoader.load(path, "FactionData") as FactionData
		var res := _copy_faction_data(template)
		FACTIONS_TO_DATA.set(res.faction, res)

	_link_provinces()
	_bind_player_data()
	player_data_changed.emit()

func save_state(save: SaveGame) -> void:
	save.player_faction = player_faction
	save.regions.assign(ALL_REGIONS.values())
	save.provinces.assign(ALL_PROVINCES.values())
	save.factions.assign(FACTIONS_TO_DATA.values())

func load_state(save: SaveGame) -> void:
	player_faction = save.player_faction

	ALL_REGIONS.clear()
	for region in save.regions:
		ALL_REGIONS.set(region.id, region)

	ALL_PROVINCES.clear()
	for province in save.provinces:
		ALL_PROVINCES.set(province.id, province)

	FACTIONS_TO_DATA.clear()
	for faction_data in save.factions:
		FACTIONS_TO_DATA.set(faction_data.faction, faction_data)

	_link_provinces()
	_bind_player_data()

	for region_icon in ALL_REGION_ICONS.values():
		var region: Region = ALL_REGIONS.get(region_icon.res.id)
		if region: region_icon.res = region

	player_data_changed.emit()

func register_region_icons(nodes: Array[Node]) -> void:
	ALL_REGION_ICONS.clear()
	for rin: RegionIcon in nodes:
		var region: Region = ALL_REGIONS.get(rin.res.id)
		if region: rin.res = region
		ALL_REGION_ICONS.set(rin.res.id, rin)

func _copy_region(template: Region) -> Region:
	var res := Region.new()
	res.id = template.id
	res.name = template.name
	res.rank = template.rank
	res.faction = template.faction
	return res

func _copy_province(template: Province) -> Province:
	var res := Province.new()
	res.id = template.id
	res.faction = template.faction
	res.regions = template.regions.duplicate()
	res.neighbors = template.neighbors.duplicate()
	return res

func _copy_faction_data(template: FactionData) -> FactionData:
	var res := FactionData.new()
	res.faction = template.faction
	res.money = template.money
	res.army_power = template.army_power
	res.hired_this_month = template.hired_this_month
	res.evilness = template.evilness
	res.units = UnitsStateDictionary.new({})
	return res

func _link_provinces() -> void:
	for province in ALL_PROVINCES.values():
		for region_id in province.regions:
			var region: Region = ALL_REGIONS.get(region_id)
			if region: region.province = province

func _bind_player_data() -> void:
	PLAYER_DATA = FACTIONS_TO_DATA.get(player_faction)
	PLAYER_UNITS = PLAYER_DATA.units if PLAYER_DATA else null
