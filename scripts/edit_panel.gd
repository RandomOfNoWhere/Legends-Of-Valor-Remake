# EditPanel.gd — Final, clean, memory-based
extends Panel

@onready var pos_label: Label = $VBoxContainer/PositionLabel
@onready var spin_type: SpinBox = $VBoxContainer/Type/SpinBox
@onready var spin_sprite: SpinBox = $VBoxContainer/Sprite/SpinBox
@onready var opt_tex: OptionButton = $VBoxContainer/Texture/OptionButton
@onready var chk_north: CheckBox = $VBoxContainer/North/CheckBox
@onready var chk_west: CheckBox = $VBoxContainer/West/CheckBox
@onready var chk_second: CheckBox = $VBoxContainer/Second/CheckBox
@onready var btn_export: Button = $VBoxContainer/ExportButton

var current_pos: Vector2i = Vector2i(-1, -1)
var current_layer: String = "ground"

func _ready() -> void:
	visible = false
	_populate_texture_dropdown()

func _populate_texture_dropdown() -> void:
	opt_tex.clear()
	var keys := Globals.TEXTURE_MAP.keys()
	keys.sort()
	for id in keys:
		var name = Globals.TEXTURE_MAP[id].get_file().get_basename()
		opt_tex.add_item("%d - %s" % [id, name], id)

func update_from_tile(layer: String, pos: Vector2i) -> void:
	current_layer = layer
	current_pos = pos

	var tile = {}
	for t in Globals.map_tiles[layer]:
		if t.x == pos.x and t.y == pos.y:
			tile = t.duplicate()
			break

	if tile.is_empty():
		visible = false
		return

	pos_label.text = "Edit %s — X:%d Y:%d" % [layer.capitalize(), pos.x, pos.y]
	spin_type.value = tile.type_int
	spin_sprite.value = tile.sprite_int

	opt_tex.select(-1)
	for i in opt_tex.get_item_count():
		if opt_tex.get_item_id(i) == tile.texture_int:
			opt_tex.selected = i
			break

	chk_north.button_pressed = tile.north_wall
	chk_west.button_pressed = tile.west_wall
	chk_second.button_pressed = tile.second_floor

	visible = true

func _on_save_pressed() -> void:
	if current_pos == Vector2i(-1, -1): return

	var data := {
		"type_int":     int(spin_type.value),
		"sprite_int":   int(spin_sprite.value),
		"texture_int":  opt_tex.get_selected_id(),
		"north_wall":   chk_north.button_pressed,
		"west_wall":    chk_west.button_pressed,
		"second_floor": chk_second.button_pressed
	}

	if Globals.map_db.save_tile(current_layer, current_pos.x, current_pos.y, data):
		print("Saved %s tile @ %s" % [current_layer, current_pos])
	else:
		push_error("Save failed")

# EXPORT FROM MEMORY — Perfect for custom maps!
func _on_export_pressed() -> void:
	var layers := ["ground", "first_floor", "catacombs"]
	var files  := ["ground.csv", "first_floor.csv", "catacombs.csv"]

	for i in layers.size():
		var layer = layers[i]
		var path = "res://export/" + files[i]
		var file = FileAccess.open(path, FileAccess.WRITE)
		if not file:
			push_error("Cannot write %s" % path)
			continue

		file.store_csv_line([
			"x","y","square_type","sprite_type","texture_id",
			"type_int","sprite_int","texture_int",
			"north_wall","west_wall","second_floor","unknown"
		])

		var tiles = Globals.map_tiles[layer].duplicate()
		tiles.sort_custom(func(a,b): return a.y < b.y or (a.y == b.y and a.x < b.x))

		for t in tiles:
			var tex_name = "empty.btex"
			if Globals.TEXTURE_MAP.has(t.texture_int):
				tex_name = Globals.TEXTURE_MAP[t.texture_int].get_file().get_basename() + ".btex"

			file.store_csv_line([
				t.x, t.y,
				Globals.TYPE_NAMES.get(t.type_int, "unknown"),
				Globals.SPRITE_NAMES.get(t.sprite_int, "none"),
				tex_name,
				t.type_int, t.sprite_int, t.texture_int,
				t.north_wall, t.west_wall, t.second_floor,
				false
			])

		file.close()
		print("Exported %s → %s" % [layer, path])

	OS.shell_open(ProjectSettings.globalize_path("res://export/"))
