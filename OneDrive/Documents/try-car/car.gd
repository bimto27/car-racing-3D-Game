extends VehicleBody3D

# --- CONFIGURABLE SETTINGS ---
@export var MAX_RPM: float = 600.0
@export var MAX_TORQUE: float = 1200.0
@export var TURN_SPEED: float = 3.0
@export var TURN_RATE: float = 0.4
@export var BRAKE_FORCE: float = 50.0
@export var DOWN_FORCE: float = 80.0
@export var CUSTOM_GRAVITY: float = -9.8

var current_steer: float = 0.0

func _physics_process(delta: float) -> void:
	# --- INPUTS ---
	var accel_input = Input.get_action_strength("Gas") - Input.get_action_strength("Brake")
	var steer_input = Input.get_action_strength("Left") - Input.get_action_strength("Right")

	# --- RESTART WHEN ESC IS PRESSED ---
	if Input.is_action_just_pressed("ui_cancel"):  # 'ui_cancel' is mapped to ESC by default
		restart_game()

	# --- ENGINE / RPM ---
	var rpm_left = abs($wheel_back_left.get_rpm())
	var rpm_right = abs($wheel_back_right.get_rpm())
	var rpm = (rpm_left + rpm_right) * 0.5

	if accel_input != 0:
		var torque = accel_input * MAX_TORQUE * (1.0 - rpm / MAX_RPM)
		$wheel_back_left.engine_force = torque
		$wheel_back_right.engine_force = torque
	else:
		$wheel_back_left.engine_force = 0.0
		$wheel_back_right.engine_force = 0.0

	# --- STEERING ---
	current_steer = lerp(current_steer, steer_input * TURN_RATE, TURN_SPEED * delta)
	$wheel_front_left.steering = current_steer
	$wheel_front_right.steering = current_steer

	# --- BRAKES ---
	if accel_input == 0 and linear_velocity.length() > 0.5:
		$wheel_back_left.brake = BRAKE_FORCE
		$wheel_back_right.brake = BRAKE_FORCE
	else:
		$wheel_back_left.brake = 0.0
		$wheel_back_right.brake = 0.0

	# --- DOWNFORCE & GRAVITY ---
	apply_central_force(-transform.basis.y * DOWN_FORCE * linear_velocity.length())
	apply_central_force(Vector3(0, CUSTOM_GRAVITY * mass, 0))

# --- RESTART FUNCTION ---
func restart_game() -> void:
	get_tree().reload_current_scene()
