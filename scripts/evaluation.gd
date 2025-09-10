extends Node2D


var storage = []

var cas: float = 0

#selectly faces
var selected_red_face = ""
var selected_blue_face = ""
var selected_green_face = ""
var selected_yellow_face = ""

var counter = 0

var new_leaderboard: bool = false
var next_level: bool = false
var end_screen: bool = false

# Called when the node enters the scene tree for the first time.
func _ready():
	#ziska info ze storage
	storage = Storage.decompile_storage()
	storage.append("endline")
	
	#AKTIVOVAT
	#assignout happy face prvnimu
	if storage[-6] == "red":
		selected_red_face = $red_faces/FaceRedSmile
	if storage[-6] == "blue":
		selected_blue_face = $blue_faces/FaceBlueSmile
	if storage[-6] == "green":
		selected_green_face = $green_faces/FaceGreenSmile
	if storage[-6] == "yellow":
		selected_yellow_face = $yellow_faces/FaceYellowSmile
	
	#assignout face druhymu - jestlize v predchozim zavode skoncil ctvrtej tak surprise, jestli prvni tak eh, jinak happy
	if storage[-5] == "red":
		if storage.size() > 12:
			if int(storage[1]) > 1 and storage[-8] == "red":
				selected_red_face = $red_faces/FaceRedSurprise
			elif int(storage[1]) > 1 and storage[-11] == "red":
				selected_red_face = $red_faces/FaceRedEh
			else:
				selected_red_face = $red_faces/FaceRedSmile
		else:
				selected_red_face = $red_faces/FaceRedSmile
	if storage[-5] == "blue":
		if storage.size() > 12:
			if int(storage[1]) > 1 and storage[-8] == "blue":
				selected_blue_face = $blue_faces/FaceBlueSurprise
			elif int(storage[1]) > 1 and storage[-11] == "blue":
				selected_blue_face = $blue_faces/FaceBlueEh
			else:
				selected_blue_face = $blue_faces/FaceBlueSmile
		else:
				selected_blue_face = $blue_faces/FaceBlueSmile
	if storage[-5] == "green":
		if storage.size() > 12:
			if int(storage[1]) > 1 and storage[-8] == "red":
				selected_green_face = $green_faces/FaceGreenSurprise
			elif int(storage[1]) > 1 and storage[-11] == "green":
				selected_green_face = $green_faces/FaceGreenEh
			else:
				selected_green_face = $green_faces/FaceGreenSmile
		else:
				selected_green_face = $green_faces/FaceGreenSmile
	if storage[-5] == "yellow":
		if storage.size() > 12:
			if int(storage[1]) > 1 and storage[-8] == "yellow":
				selected_yellow_face = $yellow_faces/FaceYellowSurprise
			elif int(storage[1]) > 1 and storage[-11] == "red":
				selected_yellow_face = $yellow_faces/FaceYellowEh
			else:
				selected_yellow_face = $yellow_faces/FaceYellowSmile
		else:
				selected_yellow_face = $yellow_faces/FaceYellowSmile
	#assignout face tretimu mistu - eh, ledazeby skoncil v predchozim zavode prvni, to pak sad
	if storage[-4] == "red":
		if storage.size() > 12:
			if int(storage[1]) > 1 and storage[-11] == "red":
				selected_red_face = $red_faces/FaceRedSad
			else:
				selected_red_face = $red_faces/FaceRedEh
		else:
				selected_red_face = $red_faces/FaceRedEh
	if storage[-4] == "blue":
		if storage.size() > 12:
			if int(storage[1]) > 1 and storage[-11] == "blue":
				selected_blue_face = $blue_faces/FaceBlueSad
			else:
				selected_blue_face = $blue_faces/FaceBlueEh
		else:
				selected_blue_face = $blue_faces/FaceBlueEh
	if storage[-4] == "green":
		if storage.size() > 12:
			if int(storage[1]) > 1 and storage[-11] == "green":
				selected_green_face = $green_faces/FaceGreenSad
			else:
				selected_green_face = $green_faces/FaceGreenEh
		else:
				selected_green_face = $green_faces/FaceGreenEh
	if storage[-4] == "yellow":
		if storage.size() > 12:
			if int(storage[1]) > 1 and storage[-11] == "yellow":
				selected_yellow_face = $yellow_faces/FaceYellowSad
			else:
				selected_yellow_face = $yellow_faces/FaceYellowEh
		else:
				selected_yellow_face = $yellow_faces/FaceYellowEh
	
	#sad face ctvrtymu
	if storage[-3] == "red":
		selected_red_face = $red_faces/FaceRedSad
	if storage[-3] == "blue":
		selected_blue_face = $blue_faces/FaceBlueSad
	if storage[-3] == "green":
		selected_green_face = $green_faces/FaceGreenSad
	if storage[-3] == "yellow":
		selected_yellow_face = $yellow_faces/FaceYellowSad
	
	create_old_leaderboard()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	cas += delta
	if new_leaderboard and cas > 3:
		create_new_leaderboard()
	if next_level and cas > 8:
		Storage.compile_storage(storage)
		get_tree().change_scene_to_file("res://scenes/level.tscn")
	if end_screen and cas > 8:
		get_tree().change_scene_to_file("res://scenes/winner_scene_" + create_new_leaderboard() + ".tscn")

#objevi faces zpoza obrazovky
func _on_spravny_objevovani_faces_timeout():
	if selected_yellow_face.position.y < 250 and counter > 30:
		selected_red_face.position.y -= 7.1
		selected_green_face.position.y -= 7.1
		selected_blue_face.position.y += 7.1
		selected_yellow_face.position.y += 7.1
	counter += 1

#vytvori bbcode beggining z barvy, zda se jako analita ale usetri celkem dost frustrace
func bbcode(color: String) -> String:
	return "[color=" + color + "]"

#udela z lowercase uppercase, taky usetri dost mista a zlepsi readibility (hodne)
func caps(str: String) -> String:
	var lowercase: String = "qwertyuiopasdfghjklzxcvbnm"
	var uppercase: String = "QWERTYUIOPASDFGHJKLZXCVBNM"
	var ret: String = ""
	for i in str:
		ret += uppercase[lowercase.find(i)]
	return ret

func fill_space(str: String, length: int) -> String:
	while str.length() < length:
		str += " "
	return str

#vytvori starou leaderboardu
func create_old_leaderboard():
	#barvicky
	var barvicky: Array[String] = ["[color=red]RED[/color]    ","[color=blue]BLUE[/color]   ","[color=green]GREEN[/color]  ","[color=yellow]YELLOW[/color] "]
	#kdyz se odehrala jenom jedna race vytvori prazdnou leaderboardu
	if storage[1] == "1":
		$leaderboard.text = barvicky[0] + "0" + "\n" + barvicky[1] + "0" + "\n" + barvicky[2] + "0" + "\n" + barvicky[3] + "0"
		new_leaderboard = true
	#kdyz se odehrala vic nez jedna vytvori starou leaderboardu
	else:
		var body: Dictionary = {"red":0,"blue":0,"green":0,"yellow":0}
		#zacina od 7 abysme vynechali posledni kolo
		for i in range(7,len(storage)):
			#kdyz je prvni pismeno r tak to checkuje na jaky pozici jsme a podle toho prida body cervenymu
			## ODENDAT TEN AND U IF I%6 == 2 ##
			if storage[-i][0] == "r":
				if i%6 == 2 and storage[0] != "1":
					body["red"] += 1
				if i%6 == 4:
					body["red"] += 1
				if i%6 == 5:
					body["red"] += 2
				if i%6 == 0:
					body["red"] += 4
			#kdyz je prvni pismeno b tak to checkuje na jaky pozici jsme a podle toho prida body modrymy
			if storage[-i][0] == "b":
				if i%6 == 2 and storage[0] != "1":
					body["blue"] += 1
				if i%6 == 4:
					body["blue"] += 1
				if i%6 == 5:
					body["blue"] += 2
				if i%6 == 0:
					body["blue"] += 4
			#kdyz je prvni pismeno g tak to checkuje na jaky pozici jsme a podle toho prida body zelenymu
			if storage[-i][0] == "g":
				if i%6 == 2 and storage[0] != "1":
					body["green"] += 1
				if i%6 == 4:
					body["green"] += 1
				if i%6 == 5:
					body["green"] += 2
				if i%6 == 0:
					body["green"] += 4
			#kdyz je prvni pismeno y tak to checkuje na jaky pozici jsme a podle toho prida body zlutymu
			if storage[-i][0] == "y":
				if i%6 == 2 and storage[0] != "1":
					body["yellow"] += 1
				if i%6 == 4:
					body["yellow"] += 1
				if i%6 == 5:
					body["yellow"] += 2
				if i%6 == 0:
					body["yellow"] += 4
		
		#vezme body jako list
		var body_list: Array = body.values()
		var barvy: Array = body.keys()
		var changes: Array[int] = []
		
		#seradi body a zapise zmeny
		for i in range(len(body_list)):
			for j in range(3):
					if body_list[j] < body_list[j+1]:
						body_list.insert(j+2,body_list[j+1])
						body_list.insert(j+3,body_list[j])
						body_list.remove_at(j)
						body_list.remove_at(j)
						changes.append(j)
		#aplikuje changes na listy barev
		for i in changes:
			barvy.insert(i+2,barvy[i+1])
			barvy.insert(i+3,barvy[i])
			barvy.remove_at(i)
			barvy.remove_at(i)
		
		#napise leaderboard
		#bbcode(barvy[x]) vytvori bbcode opener spravny barvy
		#fillspace(caps(barvy[x]),7) vytvori caps verzi spravny barvy a doplni ji mezerama do sedmi znaku
		# "[/color]" ukonci barvu
		#str(body_list[x]) napise body
		# "\n" dela novej radek
		$leaderboard.text = bbcode(barvy[0]) + fill_space(caps(barvy[0]),7) + "[/color]" + str(body_list[0]) + "\n" + bbcode(barvy[1]) + fill_space(caps(barvy[1]),7) + "[/color]" + str(body_list[1]) + "\n" + bbcode(barvy[2]) + fill_space(caps(barvy[2]),7) + "[/color]" + str(body_list[2]) + "\n" + bbcode(barvy[3]) + fill_space(caps(barvy[3]),7) + "[/color]" + str(body_list[3])
		new_leaderboard = true

#vytvori aktualni leaderboard
func create_new_leaderboard() -> String:
	new_leaderboard = false
	var body: Dictionary = {"red":0,"blue":0,"green":0,"yellow":0}
	#zacina od 2 abysme vynechali posledni endline
	for i in range(2,len(storage)):
		#kdyz je prvni pismeno r tak to checkuje na jaky pozici jsme a podle toho prida body cervenymu
		## ODENDAT TEN AND U IF I%6 == 2 ##
		if storage[-i][0] == "r":
			if i%6 == 2 and storage[0] != "1":
				body["red"] += 1
			if i%6 == 4:
				body["red"] += 1
			if i%6 == 5:
				body["red"] += 2
			if i%6 == 0:
				body["red"] += 4
		#kdyz je prvni pismeno b tak to checkuje na jaky pozici jsme a podle toho prida body modrymy
		if storage[-i][0] == "b":
			if i%6 == 2 and storage[0] != "1":
				body["blue"] += 1
			if i%6 == 4:
				body["blue"] += 1
			if i%6 == 5:
				body["blue"] += 2
			if i%6 == 0:
				body["blue"] += 4
		#kdyz je prvni pismeno g tak to checkuje na jaky pozici jsme a podle toho prida body zelenymu
		if storage[-i][0] == "g":
			if i%6 == 2 and storage[0] != "1":
				body["green"] += 1
			if i%6 == 4:
				body["green"] += 1
			if i%6 == 5:
				body["green"] += 2
			if i%6 == 0:
				body["green"] += 4
		#kdyz je prvni pismeno y tak to checkuje na jaky pozici jsme a podle toho prida body zlutymu
		if storage[-i][0] == "y":
			if i%6 == 2 and storage[0] != "1":
				body["yellow"] += 1
			if i%6 == 4:
				body["yellow"] += 1
			if i%6 == 5:
				body["yellow"] += 2
			if i%6 == 0:
				body["yellow"] += 4
	
	#vezme body jako list
	var body_list: Array = body.values()
	var barvy: Array = body.keys()
	var changes: Array[int] = []
	
	#seradi body a zapise zmeny
	for i in range(len(body_list)):
		for j in range(3):
				if body_list[j] < body_list[j+1]:
					body_list.insert(j+2,body_list[j+1])
					body_list.insert(j+3,body_list[j])
					body_list.remove_at(j)
					body_list.remove_at(j)
					changes.append(j)
	#aplikuje changes na listy barev
	for i in changes:
		barvy.insert(i+2,barvy[i+1])
		barvy.insert(i+3,barvy[i])
		barvy.remove_at(i)
		barvy.remove_at(i)
	
	#napise leaderboard
	#bbcode(barvy[x]) vytvori bbcode opener spravny barvy
	#fillspace(caps(barvy[x]),7) vytvori caps verzi spravny barvy a doplni ji mezerama do sedmi znaku
	# "[/color]" ukonci barvu
	#str(body_list[x]) napise body
	# "\n" dela novej radek
	$leaderboard.text = bbcode(barvy[0]) + fill_space(caps(barvy[0]),7) + "[/color]" + str(body_list[0]) + "\n" + bbcode(barvy[1]) + fill_space(caps(barvy[1]),7) + "[/color]" + str(body_list[1]) + "\n" + bbcode(barvy[2]) + fill_space(caps(barvy[2]),7) + "[/color]" + str(body_list[2]) + "\n" + bbcode(barvy[3]) + fill_space(caps(barvy[3]),7) + "[/color]" + str(body_list[3])
	fastest_lap()
	plusy_vpravo()
	
	if storage[1] < storage[2]:
		next_level = true
	else:
		end_screen = true
	
	return barvy[0]


#vytvori zobrazeni nejrychlejsiho kola
func fastest_lap():
	var nums: String = "1234567890"
	var color: String = ""
	var time: String = ""
	for i in storage[-2]:
		if i in nums or i == ".":
			time += i
		else:
			color += i
	$fastest_lap.text = bbcode(color) + caps(color) + ":[/color]" + time

func plusy_vpravo():
	var body: Dictionary = {"red":0,"blue":0,"green":0,"yellow":0}
	#zacina od 2 abysme vynechali posledni endline
	for i in range(2,7):
		#kdyz je prvni pismeno r tak to checkuje na jaky pozici jsme a podle toho prida body cervenymu
		## ODENDAT AND U IF I%6 == 2 ##
		if storage[-i][0] == "r":
			if i%6 == 2 and storage[0] != "1":
				body["red"] += 1
			if i%6 == 4:
				body["red"] += 1
			if i%6 == 5:
				body["red"] += 2
			if i%6 == 0:
				body["red"] += 4
		#kdyz je prvni pismeno b tak to checkuje na jaky pozici jsme a podle toho prida body modrymy
		if storage[-i][0] == "b":
			if i%6 == 2 and storage[0] != "1":
				body["blue"] += 1
			if i%6 == 4:
				body["blue"] += 1
			if i%6 == 5:
				body["blue"] += 2
			if i%6 == 0:
				body["blue"] += 4
		#kdyz je prvni pismeno g tak to checkuje na jaky pozici jsme a podle toho prida body zelenymu
		if storage[-i][0] == "g":
			if i%6 == 2 and storage[0] != "1":
				body["green"] += 1
			if i%6 == 4:
				body["green"] += 1
			if i%6 == 5:
				body["green"] += 2
			if i%6 == 0:
				body["green"] += 4
		#kdyz je prvni pismeno y tak to checkuje na jaky pozici jsme a podle toho prida body zlutymu
		if storage[-i][0] == "y":
			if i%6 == 2 and storage[0] != "1":
				body["yellow"] += 1
			if i%6 == 4:
				body["yellow"] += 1
			if i%6 == 5:
				body["yellow"] += 2
			if i%6 == 0:
				body["yellow"] += 4
	
	#vezme body jako list
	var body_list: Array = body.values()
	var barvy: Array = body.keys()
	var changes: Array[int] = []
	
	#seradi body a zapise zmeny
	for i in range(len(body_list)):
		for j in range(3):
				if body_list[j] < body_list[j+1]:
					body_list.insert(j+2,body_list[j+1])
					body_list.insert(j+3,body_list[j])
					body_list.remove_at(j)
					body_list.remove_at(j)
					changes.append(j)
	#aplikuje changes na listy barev
	for i in changes:
		barvy.insert(i+2,barvy[i+1])
		barvy.insert(i+3,barvy[i])
		barvy.remove_at(i)
		barvy.remove_at(i)
	
	#napise leaderboard
	#bbcode(barvy[x]) vytvori bbcode opener spravny barvy
	# "+" napise plus :)
	#str(body_list[x]) napise body
	# "[/color]" ukonci barvu
	# "\n" dela novej radek
	$napis_ziskanejch_bodu.text = bbcode(barvy[0]) + "+" + str(body_list[0]) + "[/color]" + "\n" + bbcode(barvy[1]) + "+" + str(body_list[1]) + "[/color]" + "\n" + bbcode(barvy[2]) + "+" + str(body_list[2]) + "[/color]" + "\n" + bbcode(barvy[3]) + "+" + str(body_list[3]) + "[/color]" + "\n"
