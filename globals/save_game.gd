extends Resource
class_name SaveGame

const CURRENT_VERSION: int = 1

# Default 0 so the version is always written to disk
@export var version: int = 0

@export_group("WorldState")
@export var player_faction: FactionsState.FACTIONS = FactionsState.FACTIONS.RAVINE_HUMANS
@export var regions: Array[Region] = []
@export var provinces: Array[Province] = []
@export var factions: Array[FactionData] = []

@export_group("FactionsState")
@export var relations: Dictionary = {}

@export_group("DialogueTriggers")
@export var dialogue_flags: Dictionary = {}

@export_group("HireLogic")
@export var units_for_hire: Dictionary = {}
@export var hire_pool_left: Array[Unit] = []

@export_group("WorldTurnLogic")
@export var campaign_factions: Array[int] = []
@export var month: int = 0
@export var week: int = 1
@export var turn_index: int = 0
@export var current_faction: FactionsState.FACTIONS = FactionsState.FACTIONS.RAVINE_HUMANS

@export_group("Grng")
@export var rng_seed: int = 0
@export var rng_state: int = 0

@export_group("BattleMaps")
@export var battle_walls: Dictionary = {}
