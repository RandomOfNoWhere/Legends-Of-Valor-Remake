# TexturePaintMenu.gd
extends Panel

@onready var opt_tex: OptionButton = $OptionButton

var world_node: Node3D = null
var visible_when_painting: bool = false

func _ready() -> void:
	visible = false
	_populate_dropdown()
	# Find World node safely – it has the lookup and is always loaded
	world_node = get_tree().get_first_node_in_group("world")
	if not world_node:
		push_error("TexturePaintMenu: Could not find World node! Add it to 'world' group or adjust path.")
	
func _populate_dropdown() -> void:
	opt_tex.clear()
	var keys := Globals.TEXTURE_MAP.keys()
	keys.sort()
	for id in keys:
		var path: String = Globals.TEXTURE_MAP[id]
		var name = path.get_file().get_basename()
		opt_tex.add_item("%d - %s" % [id, name], id)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("paint_mode"): # F6 or whatever you bind
		visible_when_painting = !visible_when_painting
		visible = visible_when_painting
		if visible:
			opt_tex.select(0)
		get_viewport().set_input_as_handled()
		return
	
	if not visible_when_painting:
		return
	
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_paint_tile_under_mouse()
		get_viewport().set_input_as_handled()

func _paint_tile_under_mouse() -> void:
	if not world_node:
		return
	
	var cam = get_viewport().get_camera_3d()
	if not cam:
		return
	
	var mouse_pos = get_viewport().get_mouse_position()
	var from = cam.project_ray_origin(mouse_pos)
	var to = from + cam.project_ray_normal(mouse_pos) * 1000
	
	var space_state = world_node.get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [] # don't exclude player/walls – we want to hit floor
	query.collide_with_areas = false
	query.collide_with_bodies = true
	
	var result = space_state.intersect_ray(query)
	if result.is_empty():
		return
	
	var hit_pos: Vector3 = result.position
	var tile_x := int(floor(hit_pos.x / 2.0))
	var tile_y := int(floor(hit_pos.z / 2.0))
	var tile_pos := Vector2i(tile_x, tile_y)
	
	# Safety: make sure tile exists in lookup
	var current_row = world_node.lookup.get(tile_pos)
	if not current_row:
		print("Paint: Tile %s not found in lookup!" % tile_pos)
		return
	
	var selected_tex_id: int = opt_tex.get_selected_id()
	
	# CRITICAL FIX: Pass FULL row data (like EditMenu) – only override texture_int
	# This ensures DB update preserves walls/sprites/type/second_floor
	var full_data: Dictionary = current_row.duplicate()
	full_data.texture_int = selected_tex_id
	
	if Globals.map_db and Globals.map_db.has_method("save_tile_to_ground"):
		if Globals.map_db.save_tile_to_ground(tile_pos.x, tile_pos.y, full_data):
			print("Painted texture %d → [%d,%d] (walls preserved)" % [selected_tex_id, tile_pos.x, tile_pos.y])
			# NO MANUAL REBUILD NEEDED: DB emits 'tile_saved' signal → World auto-rebuilds instantly
		else:
			print("Failed to paint tile at %s" % tile_pos)
