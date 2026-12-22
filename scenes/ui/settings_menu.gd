extends PanelContainer
class_name SettingsMenu

const MASTER_BUS := &"Master"
const MIN_LINEAR := 0.0001

@export var volume_slider: HSlider
@export var volume_value_l: Label
@export var close_btn: Button

@onready var config = ConfigFile.new()

func _ready() -> void:
	var err = config.load("user://settings.cfg")

	if err == OK:
		volume_slider.value = config.get_value("Audio", "master")
	else:
		volume_slider.value = db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(MASTER_BUS)))

	_on_volume_changed(volume_slider.value)
	
	volume_slider.value_changed.connect(_on_volume_changed)
	close_btn.pressed.connect(hide)
	close_btn.visibility_changed.connect(_on_visibility_changed)

func _on_volume_changed(value: float) -> void:
	config.set_value("Audio", "master", value)

	var bus := AudioServer.get_bus_index(MASTER_BUS)
	AudioServer.set_bus_mute(bus, value <= 0.0)
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(value, MIN_LINEAR)))
	volume_value_l.text = "%d%%" % roundi(value * 100.0)

func _on_visibility_changed():
	if not visible:
		config.save("user://settings.cfg")
