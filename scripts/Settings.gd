extends Node

#settings
var settings: Dictionary = {"trate": ["monaco", "vegas", "china"], "pocet_hracu": 4, "pocet_zavodu": 3, "pocet_kol": 3}

#posle settings
func get_settings() -> Dictionary:
	return settings

#upravi settings
#called only from settings screens
func set_settings(input: Dictionary) -> void:
	settings = input
