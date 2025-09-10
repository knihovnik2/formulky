extends Node2D


var click_position: Vector2 = Vector2()

#vytvori rotaci volantu podle pozice mysi
func create_rotation():
	#rozdeleno na ctyri casti protoze nechci negativni hodnoty delek stran
	#jednoducha trigonometrie: zjistit uhel podle delek stran (atan a/b)
	#605 a 306 je stred volantu
	#"-" a "PI" jsou tam proto, abyse relativni uhly prevedly na uhly relativni ke kruhu
	if click_position.x <= $".".position.x and click_position.y <= $".".position.y:
		return -(atan(($".".position.x-click_position.x)/($".".position.y-click_position.y)))
		
	elif click_position.x >= $".".position.x and click_position.y <= $".".position.y:
		return atan((click_position.x-$".".position.x)/($".".position.y-click_position.y))
		
	elif click_position.x <= $".".position.x and click_position.y >= $".".position.y:
		return -(PI-(atan(($".".position.x-click_position.x)/(click_position.y-$".".position.y))))
	
	elif click_position.x >= $".".position.x and click_position.y >= $".".position.y:
		return PI-(atan((click_position.x-$".".position.x)/(click_position.y-$".".position.y)))

# Called when the node enters the scene tree for the first time.
func _ready():
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
	
func _unhandled_input(event):
	#kdyz se klikne tak to definuje click_position
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		click_position = event.position
	
	#callne vytvoreni rotation kdyz click_position je ve spravny ctvrtce
	if click_position.x > $"../monaco_track".position.x and click_position.y > $"../monaco_track".position.y:
		rotation = create_rotation()
