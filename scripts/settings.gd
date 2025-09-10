extends Node2D

var storage: Array = []

# Called when the node enters the scene tree for the first time.
func _ready():
	storage = Storage.decompile_storage()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass


func _on_touch_screen_button_pressed():
	storage[3] = "2"


func _on_touch_screen_button_2_pressed():
	storage[3] = "3"


func _on_touch_screen_button_3_pressed():
	storage[3] = "4"


func _on_proceed_pressed():
	Storage.compile_storage(storage)
	get_tree().change_scene_to_file("res://scenes/level.tscn")


func _on_kolo_1_pressed():
	storage[0] = "1"


func _on_kolo_2_pressed():
	storage[0] = "2"


func _on_kolo_3_pressed():
	storage[0] = "3"


func _on_kolo_4_pressed():
	storage[0] = "4"


func _on_kolo_5_pressed():
	storage[0] = "5"




func _on_zavod_1_pressed():
	storage[2] = "1"


func _on_zavod_2_pressed():
	storage[2] = "3"


func _on_zavod_3_pressed():
	storage[2] = "5"


func _on_zavod_4_pressed():
	storage[2] = "7"


func _on_zavod_5_pressed():
	storage[2] = "10"
