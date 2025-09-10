extends CharacterBody2D

#options
var dynamic_breaking = true

#variables
var speed: int = 0
var brake_difference: float = 0
#rotation co ma auto na zacatku
var last_rotation: float = 0.7173303
var cur_rotation: float = 0.7173303
const MAX_SPEED: int = 600
const DRS_SPEED: int = 800
#arbitrary cislo pro zrychleni
const ACCELERATION: int = 400

#zjistit kam vlastne jet
func direction() -> Vector2:
	
	#protoze godot neresetuje po 360 na nulu, musim to delat sam
	var rot_degrees: float = abs(int(rotation_degrees) % 360)
	
	if rot_degrees < 90:
		#basically rozdeli 1 pomerove k tomu kam je auto otoceny ve ctvrtkruhu
		return Vector2(rot_degrees/90, -((90-rot_degrees)/90))
		
	elif rot_degrees < 180:
		#basically rozdeli 1 pomerove k tomu kam je auto otoceny ve ctvrtkruhu
		var new_degrees: float = rot_degrees - 90
		return Vector2((90-new_degrees)/90, new_degrees/90)
		
	elif rot_degrees < 270:
		#basically rozdeli 1 pomerove k tomu kam je auto otoceny ve ctvrtkruhu
		var new_degrees: float = rot_degrees - 180
		return Vector2(-(new_degrees/90), (90-new_degrees)/90)
		
	else:
		#basically rozdeli 1 pomerove k tomu kam je auto otoceny ve ctvrtkruhu
		var new_degrees: float = rot_degrees - 270
		return Vector2(-((90-new_degrees)/90), -(new_degrees/90))

#pocita o kolik zabrzdit
func brake():
	#spocita rozdil rotace mezi "ted" a "pred x sekundama"
	var rozdil_rotaci = brake_difference
	#kdyz se skoro nezatoci
	if rozdil_rotaci < PI/4:
		pass
	#vazany na acceleration protoze vpodstate jediny co chci je, aby to nebrzdilo ale aby se nedalo zrychlovat
	elif rozdil_rotaci < 3*(PI/8):
		speed -= ACCELERATION*0.015
	#ostatni proste zpomalej podle prudkosti zatacky
	elif rozdil_rotaci < 4*(PI/8):
		speed = MAX_SPEED*0.9
	elif rozdil_rotaci < 3*(PI/4):
		speed = MAX_SPEED*0.7
	else:
		speed = MAX_SPEED*0.5


func _ready():
	pass # Replace with function body.


func _process(delta):
	if rotation < 0:
		cur_rotation = 2*PI+(2*PI-rotation)
	else:
		cur_rotation = rotation 
	brake_difference += abs(cur_rotation-last_rotation)
	if rotation < 0:
		last_rotation = 2*PI+(2*PI-rotation)
	else:
		last_rotation = rotation
	
	#kdyz je rychlost mensi kvuli brzdeni
	if speed < MAX_SPEED:
		speed += ACCELERATION * delta
		#kdyby to nahodou preteklo pres maximalni rychlost
		if speed > MAX_SPEED:
			speed = MAX_SPEED
	#prvni cast basic movement setupu
	velocity = direction() * speed
	#netusim co to dela ale nejspis to je dulezity (dela to neco s tim aby auto opravdu jelo doleva kdyz ma)
	if rotation_degrees < 0:
		velocity.x -= 2*velocity.x
	#druha cat basic movement setupu
	move_and_slide()
	
	#keyboard controls pro debugging
	if Input.is_action_pressed("yellow_left"):
		rotation_degrees -= 5
	elif Input.is_action_pressed("yellow_right"):
		rotation_degrees += 5
	
	#checkuje jestli je natoceni auta stejny jako natoceni volantu (a otoci auto kdyz neni)
	if rotation != $"../volant_zlutej".rotation:
		rotation = $"../volant_zlutej".rotation

#kazdejch x sekund brzdi
func _on_timer_timeout():
	if dynamic_breaking:
		brake()
	#print(brake_difference)
	brake_difference = 0
	$Timer.start()
