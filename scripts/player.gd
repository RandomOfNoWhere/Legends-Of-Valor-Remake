extends CharacterBody3D

@export var moveSpeed := 5.0
@export var runMultiplier := 10.0  # 10x speed for running
@export var jumpOrFallSpeed := 4.5
@export var mouseSensitivity := 0.005
@export var keyboardTurnSpeed := 2.0  # radians per second when using keys
@onready var head: Node3D = $Head
var _mouse_captured := false  # true = hidden + mouse look, false = visible + key look
var _god_mode := false  # God mode: fly + noclip
var _vertical_velocity := 0.0  # For god mode flying

func _ready() -> void:
	add_to_group("player")
	# Start in visible-keyboard mode
	_set_mouse_mode(false)

func _unhandled_input(event: InputEvent) -> void:
	# Toggle mode with Esc
	if event.is_action_pressed("ui_cancel"):
		_set_mouse_mode(!_mouse_captured)
		get_viewport().set_input_as_handled()
	
	# Toggle god mode with F9
	if event.is_action_pressed("god_mode"):  # Add "god_mode" action in Input Map bound to F9
		_god_mode = !_god_mode
		# Toggle collision for noclip
		set_collision_layer_value(1, !_god_mode)
		set_collision_mask_value(1, !_god_mode)
		_vertical_velocity = 0.0  # Reset vertical velocity when toggling
		get_viewport().set_input_as_handled()
	
	# Toggle edit mode with F5 (catches it here for reliable menu show/hide)
	if event.is_action_pressed("edit_mode"):
		Globals.edit_mode = !Globals.edit_mode
		if Globals.edit_mode:
			$"../../EditMenu".show()
		else:
			$"../../EditMenu".hide()
		get_viewport().set_input_as_handled()
	
	# Mouse look – only when captured
	if _mouse_captured and event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouseSensitivity)
		var new_x_rotation = head.rotation.x - event.relative.y * mouseSensitivity
		# Clamp to prevent upside-down (between -89 and 89 degrees)
		head.rotation.x = clamp(new_x_rotation, deg_to_rad(-89), deg_to_rad(89))
		get_viewport().set_input_as_handled()

func _physics_process(delta: float) -> void:
	# Keyboard-only rotation when mouse is visible
	if not _mouse_captured:
		var turn := Input.get_action_strength("rotate_right") - Input.get_action_strength("rotate_left")
		if turn != 0:
			rotate_y(turn * keyboardTurnSpeed * delta)
	
	if _god_mode:
		process_god_mode(delta)
	else:
		process_normal_mode(delta)

func process_normal_mode(delta: float) -> void:
	### Gravity and jump ###
	if not is_on_floor():
		velocity += get_gravity() * delta
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jumpOrFallSpeed
	
	### Handle movement ###
	var current_speed = moveSpeed
	if Input.is_action_pressed("run"):  # Add "run" action in Input Map bound to Shift
		current_speed *= runMultiplier
	
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)
	
	move_and_slide()

func process_god_mode(_delta: float) -> void:
	### Flying movement in god mode ###
	var current_speed = moveSpeed
	if Input.is_action_pressed("run"):
		current_speed *= runMultiplier
	
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	# Vertical movement with jump/crouch keys
	if Input.is_action_pressed("jump"):
		_vertical_velocity = current_speed
	elif Input.is_action_pressed("crouch"):  # Add "crouch" action in Input Map if needed
		_vertical_velocity = -current_speed
	else:
		_vertical_velocity = 0.0
	
	# Apply movement
	velocity = direction * current_speed + Vector3(0, _vertical_velocity, 0)
	move_and_slide()

# Helper: switch between captured (mouse-look) and visible (key-look)
func _set_mouse_mode(capture: bool) -> void:
	_mouse_captured = capture
	if capture:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
