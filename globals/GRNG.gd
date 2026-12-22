extends Node

var RNG = RandomNumberGenerator.new()

func new_game() -> void:
	RNG.randomize()

func save_state(save: SaveGame) -> void:
	save.rng_seed = RNG.seed
	save.rng_state = RNG.state

func load_state(save: SaveGame) -> void:
	RNG.seed = save.rng_seed
	RNG.state = save.rng_state
