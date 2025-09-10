extends Node

#furt to saveuju jako string protoze to je proste vic versatile
var storage: String = "1;0;2;4;"

#z arraye kterej pouzivaj skripty udela storage string
func compile_storage(input):
	storage = ""
	for i in input:
		if i == "endline":
			storage += "\n"
		else:
			storage += i
			storage += ";"

#ze storage stringu udela array kterej pouzivaj skripty
func decompile_storage() -> Array:
	var local: String = ""
	var ret = []
	for i in storage:
		if i == ";":
			ret.append(local)
			local = ""
		elif i == "\n":
			ret.append("endline")
		else:
			local += i
	return ret


func _process(delta):
	pass
