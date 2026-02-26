extends Control

var homeTown = ""

func _ready() -> void:
	update_background_nodes()

func update_background_nodes() -> void:
	# Hide all background nodes first
	$Huts.visible = false
	$Seaside.visible = false
	$Cave.visible = false
	$NewCave.visible = false
	$Teepee.visible = false
	$Trees.visible = false
	# Define node pairs for each race with string keys
	var node_options: Dictionary = {
		"human": [{"node": $Huts, "name": "Huts"}, {"node": $Seaside, "name": "Seaside"}],
		"dwarf": [{"node": $Cave, "name": "Cave"}, {"node": $NewCave, "name": "NewCave"}],
		"elf": [{"node": $Teepee, "name": "Teepee"}, {"node": $Trees, "name": "Trees"}]
	}
	# Get the two possible nodes for the selected race
	var options: Array = node_options.get(Globals.selected_race, [])
	if options.size() == 2:
		# Randomly select one of the two nodes
		var selectedTown = randi_range(0, 1)
		var selected_option: Dictionary = options[selectedTown]
		selected_option["node"].visible = true
		homeTown = selected_option["name"]  # Store the string name (e.g., "Huts")

func _on_btn_blacksmith_pressed() -> void:
	updateBlackSmithArmour()
	$BlackSmith.show()


func _on_btn_general_store_pressed() -> void:
	updateGeneralStoreCostume()
	$GeneralStore.show()


func _on_btn_leave_village_pressed() -> void:
	$".".hide()
	$"../MainMenu".hide()
	$"../MainGame".show()


func _on_btn_blacksmith_mouse_entered() -> void:
	$LblGoWhere.text = "Blacksmith"
	$LblGoWhere.show()


func _on_btn_general_store_mouse_entered() -> void:
	$LblGoWhere.text = "General Store"
	$LblGoWhere.show()


func _on_btn_leave_village_mouse_entered() -> void:
	$LblGoWhere.text = "Leave Village"
	$LblGoWhere.show()

func updateBlackSmithArmour() -> void:
	var gender = Globals.selected_gender
	var race = Globals.selected_race
	$BlackSmith/BtnArmourB1.icon = null
	$BlackSmith/BtnArmourB2.icon = null
	$BlackSmith/BtnArmourB3.icon = null
	var genderRes = "Male"
	match gender:
		"male":
			genderRes = "Male"
		"female":
			genderRes = "Female"
	var raceRes = "Human"
	match race:
		"human":
			raceRes = "Human"
		"dwarf":
			raceRes = "Dwarf"
		"elf":
			raceRes = "Elf"
	var texture1 = load("res://textures/clothing/"+genderRes+raceRes+"ArmourB1.png")
	var texture2 = load("res://textures/clothing/"+genderRes+raceRes+"ArmourB2.png")
	var texture3 = load("res://textures/clothing/"+genderRes+raceRes+"ArmourB3.png")
	$BlackSmith/BtnArmourB1.icon = texture1
	$BlackSmith/BtnArmourB2.icon = texture2
	$BlackSmith/BtnArmourB3.icon = texture3

func updateGeneralStoreCostume() -> void:
	var gender = Globals.selected_gender
	var race = Globals.selected_race
	$GeneralStore/BtnCostumeB1.icon = null
	$GeneralStore/BtnCostumeB2.icon = null
	$GeneralStore/BtnCostumeB3.icon = null
	var genderRes = "Male"
	var endingTac = "A"
	var raceRes = "Human"
	match race:
		"human":
			raceRes = "Human"
			match gender:
				"male":
					genderRes = "Male"
				"female":
					genderRes = "Female"
		"dwarf":
			raceRes = "Dwarf"
			match gender:
				"male":
					genderRes = "Male"
					endingTac = "B"
				"female":
					genderRes = "Female"
		"elf":
			raceRes = "Elf"
			match gender:
				"male":
					genderRes = "Male"
					endingTac = "B"
				"female":
					genderRes = "Female"
	var texture1 = load("res://textures/clothing/"+genderRes+raceRes+"Costume"+endingTac+"1.png")
	var texture2 = load("res://textures/clothing/"+genderRes+raceRes+"Costume"+endingTac+"2.png")
	var texture3 = load("res://textures/clothing/"+genderRes+raceRes+"Costume"+endingTac+"3.png")
	$GeneralStore/BtnCostumeB1.icon = texture1
	$GeneralStore/BtnCostumeB2.icon = texture2
	$GeneralStore/BtnCostumeB3.icon = texture3
		
func _on_btn_mouse_exited() -> void:
	$LblGoWhere.hide()


func _on_btn_exit_shop_pressed() -> void:
	$GeneralStore.hide()
	$BlackSmith.hide()
	

func _on_btn_costume_b_1_pressed() -> void:
	$GeneralStore/LblItemName.text = "costume"
	match homeTown:
		"Huts":
			$GeneralStore/LblPriceBuy.text = "70"
		"Seaside":
			$GeneralStore/LblPriceBuy.text = "92"
		"Cave":
			$GeneralStore/LblPriceBuy.text = "80"
		"NewCave":
			$GeneralStore/LblPriceBuy.text = "80"
		"Teepee":
			$GeneralStore/LblPriceBuy.text = "82"
		"Trees":
			$GeneralStore/LblPriceBuy.text = "75"

func _on_btn_costume_b_2_pressed() -> void:
	$GeneralStore/LblItemName.text = "costume"
	match homeTown:
		"Huts":
			$GeneralStore/LblPriceBuy.text = "80"
		"Seaside":
			$GeneralStore/LblPriceBuy.text = "94"
		"Cave":
			$GeneralStore/LblPriceBuy.text = "90"
		"NewCave":
			$GeneralStore/LblPriceBuy.text = "70"
		"Teepee":
			$GeneralStore/LblPriceBuy.text = "84"
		"Trees":
			$GeneralStore/LblPriceBuy.text = "85"

func _on_btn_costume_b_3_pressed() -> void:
	$GeneralStore/LblItemName.text = "costume"
	match homeTown:
		"Huts":
			$GeneralStore/LblPriceBuy.text = "95"
		"Seaside":
			$GeneralStore/LblPriceBuy.text = "98"
		"Cave":
			$GeneralStore/LblPriceBuy.text = "88"
		"NewCave":
			$GeneralStore/LblPriceBuy.text = "88"
		"Teepee":
			$GeneralStore/LblPriceBuy.text = "86"
		"Trees":
			$GeneralStore/LblPriceBuy.text = "93"


func _on_btn_armour_b_1_pressed() -> void:
	$GeneralStore/LblItemName.text = "armour"
	match homeTown:
		"Huts":
			$GeneralStore/LblPriceBuy.text = "210"
		"Seaside":
			$GeneralStore/LblPriceBuy.text = "200"
		"Cave":
			$GeneralStore/LblPriceBuy.text = "190"
		"NewCave":
			$GeneralStore/LblPriceBuy.text = "210"
		"Teepee":
			$GeneralStore/LblPriceBuy.text = "195"
		"Trees":
			$GeneralStore/LblPriceBuy.text = "180"


func _on_btn_armour_b_2_pressed() -> void:
	$GeneralStore/LblItemName.text = "armour"
	match homeTown:
		"Huts":
			$GeneralStore/LblPriceBuy.text = "230"
		"Seaside":
			$GeneralStore/LblPriceBuy.text = "205"
		"Cave":
			$GeneralStore/LblPriceBuy.text = "200"
		"NewCave":
			$GeneralStore/LblPriceBuy.text = "298"
		"Teepee":
			$GeneralStore/LblPriceBuy.text = "230"
		"Trees":
			$GeneralStore/LblPriceBuy.text = "188"


func _on_btn_armour_b_3_pressed() -> void:
	$GeneralStore/LblItemName.text = "armour"
	match homeTown:
		"Huts":
			$GeneralStore/LblPriceBuy.text = "240"
			#throwing knife - 12
			#sword 12
			#sheild (cooper with knob upper middle)
			#GS - ore 12
		"Seaside":
			$GeneralStore/LblPriceBuy.text = "180"
			#Sheild (Black and grey) 32
			#Sheild (Blue and red) 32
			#Sword (30)
			#GS - Spices
		"Cave":
			$GeneralStore/LblPriceBuy.text = "195"
			#sheild (cooper with knob upper middle) 28
			#sheild (cooper with knob upper middle) 35
			#sword (Yellow sword pomell) 30
			#sword (Red sword Pomell) 30
			#GS - pigments 15
		"NewCave":
			$GeneralStore/LblPriceBuy.text = "186"
			#throwing knife 14
			#sword 14
			#sheild (copper top grey middle) 38
			#sheild (cooper with knob upper middle) 28
			#GS - gems 60 
		"Teepee":
			$GeneralStore/LblPriceBuy.text = "205"
			#sheild (copper top grey middle) 38
			#sheild (Round blue whiteish) 38
			#throwing knife 14 (Same type as new cave)
			#sword 14 (Same type as new cave)
			#GS - tar 30
		"Trees":
			$GeneralStore/LblPriceBuy.text = "196"
			#sheild (Copper veins with grey steel backing) 30
			#sheild (copper top grey middle) 38
			#throwing knife 12
			#sword 12
			#GS - hide 30
