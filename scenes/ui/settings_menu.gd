extends PanelContainer
class_name SettingsMenu

const MASTER_BUS := &"Master"
const MIN_LINEAR := 0.0001

@export var volume_slider: HSlider
@export var volume_value_l: Label
@export var close_btn: Button

func _ready() -> void:
	volume_slider.value = db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(MASTER_BUS)))
	_on_volume_changed(volume_slider.value)
	volume_slider.value_changed.connect(_on_volume_changed)
	close_btn.pressed.connect(hide)

func _on_volume_changed(value: float) -> void:
	var bus := AudioServer.get_bus_index(MASTER_BUS)
	AudioServer.set_bus_mute(bus, value <= 0.0)
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(value, MIN_LINEAR)))
	volume_value_l.text = "%d%%" % roundi(value * 100.0)
