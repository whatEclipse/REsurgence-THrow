extends Node

const SPAWN_POINT_SCENE = preload("res://scenes/entities/spawn_point.tscn")
const MIN_SPEED = 150.0      
const MAX_SPEED = 550.0     
const MAX_CHARGE_DISTANCE = 75

var starting_mouse_pos : Vector2;
var current_flag: RigidBody2D
var _charging := false
var using_gamepad = false



#func _input(event: InputEvent) -> void:
	#if event is InputEventKey and using_gamepad == true:
		#using_gamepad = false
		#print("using_keyboard")
	#elif event is InputEventJoypadMotion and using_gamepad == false:
		#if abs(event.axis_value) < 0.25:
			#return
		#using_gamepad = true
		#print("using_gamepad")
	#elif  InputEventJoypadButton and using_gamepad == false:
		#using_gamepad = true
		#print("using_gamepad")

		

func _unhandled_input(event: InputEvent) -> void:


		
	var player := get_tree().get_first_node_in_group("player") as Node2D
	
	if !using_gamepad:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if player:
				if event.pressed:
					if !player.isDying:
						_charging = true
					starting_mouse_pos = player.get_global_mouse_position()
				elif _charging:
					player.can_aim = true
					_charging = false
					_launch_flag()
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and _charging == true:
			_charging = false
	else:
		if event is InputEventJoypadMotion and (event.axis == JOY_AXIS_RIGHT_X or event.axis == JOY_AXIS_RIGHT_Y) and _charging == false:
			_charging = true
		elif _charging:
				_launch_flag()
				_charging = false
		


func _launch_flag() -> void:
	var scene := get_tree().current_scene
	if scene == null or scene.scene_file_path == "res://scenes/entities/spawn_point.tscn":
		print("blocked: wrong scene")
		return

	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		print("blocked: no node in 'player' group")
		return

	if is_instance_valid(current_flag):
		if current_flag.freeze == false:
			player.can_aim = false
			player.aim_pivot.visible = false
			return
		current_flag.queue_free()


	var flag := SPAWN_POINT_SCENE.instantiate()
	if not flag is RigidBody2D:
		push_error("spawn_point.tscn root is not a RigidBody2D")
		flag.queue_free()
		return
	
	if using_gamepad == false:
		var to_mouse := player.get_global_mouse_position() - starting_mouse_pos
		if to_mouse.is_zero_approx():
			return

		current_flag = flag
		scene.add_child(current_flag)
		current_flag.global_position = player.global_position + Vector2(0, -4)
		current_flag.add_collision_exception_with(player)
		
		var charge := (player.get_global_mouse_position().distance_to(starting_mouse_pos))  / MAX_CHARGE_DISTANCE
		if charge > 1:
			charge = 1
		var speed := lerpf(MIN_SPEED, MAX_SPEED, charge)
		current_flag.linear_velocity = to_mouse.normalized() * -speed
		SFXManager.play_launch()

	elif using_gamepad == true:
		var stick := Vector2(
			Input.get_joy_axis(0,JOY_AXIS_RIGHT_X),
			Input.get_joy_axis(0,JOY_AXIS_RIGHT_Y)
			)
		current_flag = flag
		scene.add_child(current_flag)
		current_flag.global_position = player.global_position + Vector2(0, -4)
		current_flag.add_collision_exception_with(player)
		
		var charge := (stick.distance_to(Vector2.ZERO))
		if charge > 1:
			charge = 1
		var speed := lerpf(MIN_SPEED, MAX_SPEED, charge)
		current_flag.linear_velocity = stick * -speed



func respawn_player() -> bool:
	if not is_instance_valid(current_flag):
		return false

	var player := get_tree().get_first_node_in_group("player") as CharacterBody2D
	if player == null:
		return false

	player.global_position = current_flag.global_position + Vector2(0, -8)
	player.velocity = Vector2.ZERO
	return true
