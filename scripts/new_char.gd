extends Control

var selected_race: String = "human"
var selected_gender: String = "male"
var current_hair_style: int = 1  # Track current hair style (1-6)
var character_stats: Dictionary = {
	"str": 0,
	"int": 0,
	"health": 0,
	"speed": 0,
	"inheritance": 0
}

func _ready() -> void:
	$TexturePickRace.texture = load("res://textures/newChar/RacePickHuman.png")
	$TexturePickGender.texture = load("res://textures/newChar/GenderPickMale.png")
	updateTextureBody()
	roll_stats()

func _on_btn_human_pressed() -> void:
	selected_race = "human"
	$TexturePickRace.texture = load("res://textures/newChar/RacePickHuman.png")
	updateTextureBody()
	#roll_stats()  # Commented out as per your version

func _on_btn_dwarf_pressed() -> void:
	selected_race = "dwarf"
	$TexturePickRace.texture = load("res://textures/newChar/RacePickDwarf.png")
	updateTextureBody()
	#roll_stats()

func _on_btn_elf_pressed() -> void:
	selected_race = "elf"
	$TexturePickRace.texture = load("res://textures/newChar/RacePickElf.png")
	updateTextureBody()
	#roll_stats()

func _on_btn_male_pressed() -> void:
	selected_gender = "male"
	$TexturePickGender.texture = load("res://textures/newChar/GenderPickMale.png")
	updateTextureBody()
	updateTextureHair()

func _on_btn_female_pressed() -> void:
	selected_gender = "female"
	$TexturePickGender.texture = load("res://textures/newChar/GenderPickFemale.png")
	updateTextureBody()
	updateTextureHair()

func roll_stats() -> void:
	var stats_list: Array[String] = ["str", "int", "health", "speed", "inheritance"]
	for stat in stats_list:
		var range_data = Globals.STAT_RANGES[stat]
		var min_val: int = range_data["min"]
		var max_val: int = range_data["max"]
		var bonus: int = Globals.RACIAL_BONUSES[selected_race][stat]
		var base_roll: int = randi_range(min_val, max_val)
		character_stats[stat] = clamp(base_roll + bonus, min_val, max_val)
	update_stat_textures()

func update_stat_textures() -> void:
	var digit_path: String = "res://textures/newChar/newChar%d.png"
	
	# Str (2 digits)
	var str_val: int = character_stats["str"]
	$TextureStr1.texture = load(digit_path % (str_val / 10))
	$TextureStr2.texture = load(digit_path % (str_val % 10))
	
	# Int (2 digits)
	var int_val: int = character_stats["int"]
	$TextureInt1.texture = load(digit_path % (int_val / 10))
	$TextureInt2.texture = load(digit_path % (int_val % 10))
	
	# Health (2 digits)
	var health_val: int = character_stats["health"]
	$TextureHealth1.texture = load(digit_path % (health_val / 10))
	$TextureHealth2.texture = load(digit_path % (health_val % 10))
	
	# Speed (2 digits)
	var speed_val: int = character_stats["speed"]
	$TextureSpeed1.texture = load(digit_path % (speed_val / 10))
	$TextureSpeed2.texture = load(digit_path % (speed_val % 10))
	
	# Inheritance (3 digits)
	var inh_val: int = character_stats["inheritance"]
	$TextureInherit1.texture = load(digit_path % (inh_val / 100))
	$TextureInherit2.texture = load(digit_path % ((inh_val / 10) % 10))
	$TextureInherit3.texture = load(digit_path % (inh_val % 10))

func updateTextureBody() -> void:
	var key: String = "%s_%s" % [selected_gender, selected_race]
	var texture_path: String = Globals.BODY_TEXTURES.get(key, Globals.BODY_TEXTURES["default"])
	$TextureBody.texture = load(texture_path)
	
func updateTextureHair() -> void:
	var hair_texture_path: String = "res://textures/newChar/%sHair%d.png" % [selected_gender.capitalize(), current_hair_style]
	$TextureHair.texture = load(hair_texture_path)

func _on_btn_done_no_pressed() -> void:
	$Finished.hide()

func _on_btn_done_yes_pressed() -> void:
	$Finished.hide()
	$".".hide()
	$"../NewCharTown"._ready()
	$"../NewCharTown".show()

func _on_btn_finish_char_pressed() -> void:
	# Save character data to globals
	Globals.character_stats = character_stats.duplicate()  # Use duplicate to avoid reference issues
	Globals.selected_race = selected_race
	Globals.selected_gender = selected_gender
	$Finished.show()

func _on_btn_re_roll_pressed() -> void:
	roll_stats()


func _on_btn_hair_pressed() -> void:
	current_hair_style = current_hair_style + 1 if current_hair_style < 6 else 1  # Cycle through 1-6
	updateTextureHair()
