extends Control

func _on_back_pressed() -> void:
	hide()

#TODO add volume sliders
func _on_master_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(value))
