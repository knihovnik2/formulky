extends Node2D

#options
var laps_to_win: int = 3

#variables
#pozice v kole
var red_position: int = 0
var blue_position: int = 0
var green_position: int = 0
var yellow_position: int = 0
#pocet kol
var red_laps: int = 0
var blue_laps: int = 0
var green_laps: int = 0
var yellow_laps: int = 0
#jestli dokonciliget_pos
var red_fin: bool = false
var blue_fin: bool = false
var green_fin: bool = false
var yellow_fin: bool = false
#trackovani casu
var cas: float = 0
var red_times = [0]
var blue_times = [0]
var green_times = [0]
var yellow_times = [0]

var standings = []

var storage = []

var odpocet: String = "2"

# Called when the node enters the scene tree for the first time.
func _ready():
	#ziska info ze storage
	storage = Storage.decompile_storage()
	laps_to_win = int(storage[0])
	
	## PROZATIM KOD - SMAZAT!!! ##
	if storage[3] == "2":
		$zelena_formulka.position = Vector2(1520,110)
		$zluta_formulka.position = Vector2(1580,110)
		$zelena_formulka.rotation = 0
		$zluta_formulka.rotation = 0
	elif storage[3] == "3":
		$zluta_formulka.position = Vector2(1580,110)
		$zluta_formulka.rotation = 0
	
	$volant.rotation = $cervena_formulka.rotation
	$volant_modrej.rotation = $modra_formulka.rotation
	$volant_zelenej.rotation = $zelena_formulka.rotation
	$volant_zlutej.rotation = $zluta_formulka.rotation
	
	#vytvori prazdnou scoreboardu
	get_standings()
	
	#freezne obrazovku pro odpocet
	get_tree().paused = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	# proste meri cas
	cas += delta
	#po sekunde snizuje odpocet
	if cas >= 1 and odpocet == "2":
		$odpocet.text = "2"
		$screen_fade_in.color = Color(0,0,0,0.6)
		odpocet = "1"
	if cas >= 2 and odpocet == "1":
		$odpocet.text = "1"
		$screen_fade_in.color = Color(0,0,0,0.4)
		odpocet = "0"
	if cas >= 3 and odpocet == "0":
		$odpocet.text = ""
		$odpocet.size = Vector2(0,0)
		$screen_fade_in.color = Color(0,0,0,0)
		$screen_fade_in.size = Vector2(0,0)
		get_tree().paused = false
		odpocet = "-1"
	#nuti auticka neotacet se v cilovy krabici
	if red_fin:
		$cervena_formulka.rotation = 0
		$volant.rotation = 0
	if blue_fin:
		$modra_formulka.rotation = 0
		$volant_modrej.rotation = 0
	if green_fin:
		$zelena_formulka.rotation = 0
		$volant.rotation = 0
	if yellow_fin:
		$zluta_formulka.rotation = 0
		$volant.rotation = 0

func get_standings():
	#array s casama vsech aut kterej muzu menit
	var temp_standings = [red_times.duplicate(),blue_times.duplicate(),green_times.duplicate(),yellow_times.duplicate()]
	#trackuje zmeny v listu
	var changes = []
	#barvicky abych je pak mohl menit
	var barvicky = ["[color=red]RED[/color]    ","[color=blue]BLUE[/color]   ","[color=green]GREEN[/color]  ","[color=yellow]YELLOW[/color] "]
	#seradi podle dylky (aka toho jak to je daleko na trati)
	for i in range(6):
		for j in range(3):
			if temp_standings[j].size() < temp_standings[j+1].size():
				temp_standings.insert(j+2,temp_standings[j+1])
				temp_standings.insert(j+3,temp_standings[j])
				temp_standings.remove_at(j)
				temp_standings.remove_at(j)
				changes.append(j)
	#seradi stejny dylky podle posledniho casu
	for i in range(6):
		for j in range(3):
			if temp_standings[j].size() == temp_standings[j+1].size():
				if temp_standings[j][-1] > temp_standings[j+1][-1]:
					temp_standings.insert(j+2,temp_standings[j+1])
					temp_standings.insert(j+3,temp_standings[j])
					temp_standings.remove_at(j)
					temp_standings.remove_at(j)
					changes.append(j)
	#aplikuje changes na list barev
	for i in changes:
		barvicky.insert(i+2,barvicky[i+1])
		barvicky.insert(i+3,barvicky[i])
		barvicky.remove_at(i)
		barvicky.remove_at(i)
	changes = []
	
	#zobrazuje text na scoreboardu
	#barvicky[x] je zobrazeni barvy
	#str(floor((temp_standings[x].size()-1)/5)) je kolikaty kolo jede auto
	# "/" prida lomitko (jakoze kolikaty kolo z kolika)
	#str(laps_to_win) je kolik kol na vyhru
	#"Leader" je race leader; str(abs(snapped(temp_standings[1][-1]-temp_standings[0][temp_standings[1].size()-1],0.001))) je spocteni ztraty na dalsi auto, coz basically vezme posledni casovej udaj  tohohle auta a casovej udaj na tom samym miste z auta predtim a odecte je, snapped(x,y) zaokrouhluje, abs je tam protoze pri predjizdeni to ma do dalsiho checkpointu divnej behavior a tohle ho seeminly odstrani (ale je to jenom pro efekt)
	# "\n" je novej radek
	$scoreboard.text = barvicky[0] + str(floor((temp_standings[0].size()-1)/5)) + "/" + str(laps_to_win) + " Leader" + "\n" + barvicky[1] + str(floor((temp_standings[1].size()-1)/5)) + "/" + str(laps_to_win) + " -" + str(abs(snapped(temp_standings[1][-1]-temp_standings[0][temp_standings[1].size()-1],0.001))) + "\n" + barvicky[2] + str(floor((temp_standings[2].size()-1)/5)) + "/" + str(laps_to_win) + " -" + str(abs(snapped(temp_standings[2][-1]-temp_standings[1][temp_standings[2].size()-1],0.001))) + "\n" + barvicky[3] + str(floor((temp_standings[3].size()-1)/5)) + "/" + str(laps_to_win) + " -" + str(abs(snapped(temp_standings[3][-1]-temp_standings[2][temp_standings[3].size()-1],0.001)))

func append_time(color):
	if color == "red":
		red_times.append(cas)
	if color == "blue":
		blue_times.append(cas)
	if color == "green":
		green_times.append(cas)
	if color == "yellow":
		yellow_times.append(cas)

#zjisti kdo mel nejrychlejsi kolo a returnuje jeho barvu
#ENABLENOUT OSTATNI BARVICKY
func fastest_lap() -> String:
	#vytvori lap times vsech barev a seradi je od nejmensi po nejvetsi
	var red_lap_times = []
	var blue_lap_times = []
	var green_lap_times = []
	var yellow_lap_times = []
	#je tam +1 aby to slo 1,2,3 misto 0,1,2; v append je +1 protoze leading nula v xxx_times
	for i in range(1,laps_to_win+1):
		red_lap_times.append(red_times[i*4+1])
		blue_lap_times.append(blue_times[i*4+1])
		## ODENDAT TUHLE DEBILNI VEC ##
		if int(storage[3]) > 2:
			green_lap_times.append(green_times[i*4+1])
		else:
			green_lap_times.append(314159265358979)
		if int(storage[3]) > 3:
			yellow_lap_times.append(yellow_times[i*4+1])
		else:
			yellow_lap_times.append(314159265358979)
	
	#sortuje aby na zacatek vyplavalo nejrychlejsi kolo kazdyho hrace
	red_lap_times.sort()
	blue_lap_times.sort()
	green_lap_times.sort()
	yellow_lap_times.sort()
	#vezme nejrychlejsi kola vsech a seradi je a zapamatuje si poradi a to pak aplikuje na barvicky 2 ano je to needlessly complicated ne neumim to jednodusejc
	#vlastne je to to samy jako pri vytvareni scoreboardy
	var fastest_lap_times = [red_lap_times[0], blue_lap_times[0]]
	var barvicky_2 = ["red", "blue", "green", "yellow"]
	var changes_2 = []
	for i in range(6):
		for j in range(1):
			if fastest_lap_times[j] > fastest_lap_times[j+1]:
				fastest_lap_times.insert(j+2,fastest_lap_times[j+1])
				fastest_lap_times.insert(j+3,fastest_lap_times[j])
				fastest_lap_times.remove_at(j)
				fastest_lap_times.remove_at(j)
				changes_2.append(j)
	for i in changes_2:
		barvicky_2.insert(i+2,barvicky_2[i+1])
		barvicky_2.insert(i+3,barvicky_2[i])
		barvicky_2.remove_at(i)
		barvicky_2.remove_at(i)
	changes_2 = []
	return barvicky_2[0]+str(snapped(fastest_lap_times[0],0.001))


#zabarvi scoreboardu kdyz nekdo dokonci race
#ZMENIT TO ZE HRA KONCI PO toM CO DOHRAJOU DVE AUTICKA
func color_scoreboard():
	#zjisti ktery misto dokoncilo a to zabarvi
	if standings.size() == 1:
		$"scoreboard/1_place".color = Color(1,0.84,0,1)
	if standings.size() == 2:
		$"scoreboard/2_place".color = Color(0.753,0.753,0.753,1)
	if standings.size() == 3:
		$"scoreboard/3_place".color = Color(0.804,0.498,0.196,1)
	#tohle sice nic nezabarvuje ale zato to nahrava vysledky do storage
	#pridava do storage vsechny informace o zavode a zvysuje udaj o odehranejch kolech
	
	## SPRAVNEJ KOD JE TO V UVOZOVKACH - ZMENIT ZPATKY ##
	"""if standings.size() == 4:
		storage[1] = str(int(storage[1])+1)
		storage.append(standings[0])
		storage.append(standings[1])
		storage.append(standings[2])
		storage.append(standings[3])
		storage.append(fastest_lap())
		Storage.compile_storage(storage)
		get_tree().change_scene_to_file("res://scenes/evaluation.tscn")"""
	
	if standings.size() == int(storage[3]):
		storage[1] = str(int(storage[1])+1)
		if storage[3] == "2":
			standings.append("green")
			standings.append("yellow")
		if storage[3] == "3":
			standings.append("yellow")
		storage.append(standings[0])
		storage.append(standings[1])
		storage.append(standings[2])
		storage.append(standings[3])
		storage.append(fastest_lap())
		Storage.compile_storage(storage)
		get_tree().change_scene_to_file("res://scenes/evaluation.tscn")

#DODELAT PRO OSTATNI BARVY (I TO V _process!)
#ZMENIT TO ZE HRA KONCI PO toM CO DOHRAJOU DVE AUTICKA
func make_standings():
	if red_laps == laps_to_win:
		red_fin = true
		standings.append("red")
		red_laps = 0
		$cervena_formulka.rotation = 0
		$volant.rotation = 0
		color_scoreboard()
		if standings.find("red") == 0:
			$cervena_formulka.position = Vector2(1400,110)
		elif standings.find("red") == 1:
			$cervena_formulka.position = Vector2(1460,110)
		elif standings.find("red") == 2:
			$cervena_formulka.position = Vector2(1520,110)
		elif standings.find("red") == 3:
			$cervena_formulka.position = Vector2(1580,110)
	if blue_laps == laps_to_win:
		blue_fin = true
		standings.append("blue")
		blue_laps = 0
		$modra_formulka.rotation = 0
		$volant_modrej.rotation = 0
		color_scoreboard()
		if standings.find("blue") == 0:
			$modra_formulka.position = Vector2(1400,110)
		elif standings.find("blue") == 1:
			$modra_formulka.position = Vector2(1460,110)
		elif standings.find("blue") == 2:
			$modra_formulka.position = Vector2(1520,110)
		elif standings.find("blue") == 3:
			$modra_formulka.position = Vector2(1580,110)
	if green_laps == laps_to_win:
		green_fin = true
		standings.append("green")
		green_laps = 0
		$zelena_formulka.rotation = 0
		$volant_zelenej.rotation = 0
		color_scoreboard()
		if standings.find("green") == 0:
			$zelena_formulka.position = Vector2(1400,110)
		elif standings.find("green") == 1:
			$zelena_formulka.position = Vector2(1460,110)
		elif standings.find("green") == 2:
			$zelena_formulka.position = Vector2(1520,110)
		elif standings.find("green") == 3:
			$zelena_formulka.position = Vector2(1580,110)
	if yellow_laps == laps_to_win:
		yellow_fin = true
		standings.append("yellow")
		yellow_laps = 0
		$zluta_formulka.rotation = 0
		$volant_zlutej.rotation = 0
		color_scoreboard()
		if standings.find("yellow") == 0:
			$zluta_formulka.position = Vector2(1400,110)
		elif standings.find("yellow") == 1:
			$zluta_formulka.position = Vector2(1460,110)
		elif standings.find("yellow") == 2:
			$zluta_formulka.position = Vector2(1520,110)
		elif standings.find("yellow") == 3:
			$zluta_formulka.position = Vector2(1580,110)

#MOBIL MA 2340x1080

#kontroluje projizdeni checkpointem 1
func _on_checkpoint_1_body_entered(body):
	if "cervena_formulka" in body.get_groups() and red_position == 0:
		red_position = 1
		append_time("red")
		get_standings()
	if "zelena_formulka" in body.get_groups() and green_position == 0:
		green_position = 1
		append_time("green")
		get_standings()
	if "modra_formulka" in body.get_groups() and blue_position == 0:
		blue_position= 1
		append_time("blue")
		get_standings()
	if "zluta_formulka" in body.get_groups() and yellow_position == 0:
		yellow_position = 1
		append_time("yellow")
		get_standings()

#kontroluje projizdeni checkpointem 2
func _on_checkpoint_2_body_entered(body):
	if "cervena_formulka" in body.get_groups() and red_position == 1:
		red_position = 2
		append_time("red")
		get_standings()
	if "zelena_formulka" in body.get_groups() and green_position == 1:
		green_position = 2
		append_time("green")
		get_standings()
	if "modra_formulka" in body.get_groups() and blue_position == 1:
		blue_position= 2
		append_time("blue")
		get_standings()
	if "zluta_formulka" in body.get_groups() and yellow_position == 1:
		yellow_position = 2
		append_time("yellow")
		get_standings()

#kontroluje projizdeni checkpointem 3
func _on_checkpoint_3_body_entered(body):
	if "cervena_formulka" in body.get_groups() and red_position == 2:
		red_position = 3
		append_time("red")
		get_standings()
	if "zelena_formulka" in body.get_groups() and green_position == 2:
		green_position = 3
		append_time("green")
		get_standings()
	if "modra_formulka" in body.get_groups() and blue_position == 2:
		blue_position= 3
		append_time("blue")
		get_standings()
	if "zluta_formulka" in body.get_groups() and yellow_position == 2:
		yellow_position = 3
		append_time("yellow")
		get_standings()

#kontroluje projizdeni checkpointem 4
func _on_checkpoint_4drs_body_entered(body):
	if "cervena_formulka" in body.get_groups() and red_position == 3:
		red_position = 4
		append_time("red")
		get_standings()
	if "zelena_formulka" in body.get_groups() and green_position == 3:
		green_position = 4
		append_time("green")
		get_standings()
	if "modra_formulka" in body.get_groups() and blue_position == 3:
		blue_position= 4
		append_time("blue")
		get_standings()
	if "zluta_formulka" in body.get_groups() and yellow_position == 3:
		yellow_position = 4
		append_time("yellow")
		get_standings()

#kontroluje projizdeni cilem
func _on_finish_line_body_entered(body):
	if "cervena_formulka" in body.get_groups() and red_position == 4:
		red_position = 0
		red_laps += 1
		append_time("red")
		make_standings()
		get_standings()
	if "zelena_formulka" in body.get_groups() and green_position == 4:
		green_position = 0
		green_laps += 1
		append_time("green")
		make_standings()
		get_standings()
	if "modra_formulka" in body.get_groups() and blue_position == 4:
		blue_position= 0
		blue_laps += 1
		append_time("blue")
		make_standings()
		get_standings()
	if "zluta_formulka" in body.get_groups() and yellow_position == 4:
		yellow_position = 0
		yellow_laps += 1
		append_time("yellow")
		make_standings()
		get_standings()
