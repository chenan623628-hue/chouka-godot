class_name InputHandler
extends Node

var is_input_enabled: bool = true
var current_cursor_position: Vector2 = Vector2.ZERO
var last_click_position: Vector2 = Vector2.ZERO
var is_dragging: bool = false
var drag_start_position: Vector2 = Vector2.ZERO

signal move_left_pressed()
signal move_right_pressed()
signal move_up_pressed()
signal move_down_pressed()
signal move_direction(direction: Vector2)

signal left_click_pressed(position: Vector2)
signal left_click_released(position: Vector2)
signal right_click_pressed(position: Vector2)
signal right_click_released(position: Vector2)
signal double_click(position: Vector2)

signal drag_start(position: Vector2)
signal drag_update(position: Vector2, delta: Vector2)
signal drag_end(position: Vector2)

signal pause_pressed()
signal speed_up_pressed()
signal speed_down_pressed()
signal speed_reset_pressed()

signal escape_pressed()
signal confirm_pressed()
signal cancel_pressed()

var _last_click_time: float = 0.0
const DOUBLE_CLICK_THRESHOLD: float = 0.3

func _ready() -> void:
	print("[InputHandler] Ready")
	_connect_internal_signals()

func _connect_internal_signals() -> void:
	pass

func _input(event: InputEvent) -> void:
	if not is_input_enabled:
		return
	
	if event is InputEventMouseMotion:
		_handle_mouse_motion(event)
	elif event is InputEventMouseButton:
		_handle_mouse_button(event)
	elif event is InputEventKey:
		_handle_key(event)

func _handle_mouse_motion(event: InputEventMouseMotion) -> void:
	current_cursor_position = event.global_position
	
	if is_dragging:
		var drag_delta: Vector2 = event.relative
		drag_update.emit(current_cursor_position, drag_delta)

func _handle_mouse_button(event: InputEventMouseButton) -> void:
	var position: Vector2 = event.global_position
	
	match event.button_index:
		MOUSE_BUTTON_LEFT:
			if event.pressed:
				_handle_left_click_press(position)
			else:
				_handle_left_click_release(position)
		
		MOUSE_BUTTON_RIGHT:
			if event.pressed:
				right_click_pressed.emit(position)
			else:
				right_click_released.emit(position)
		
		MOUSE_BUTTON_WHEEL_UP:
			speed_up_pressed.emit()
		
		MOUSE_BUTTON_WHEEL_DOWN:
			speed_down_pressed.emit()

func _handle_left_click_press(position: Vector2) -> void:
	last_click_position = position
	
	var current_time: float = Time.get_ticks_msec() / 1000.0
	
	if current_time - _last_click_time < DOUBLE_CLICK_THRESHOLD:
		double_click.emit(position)
		_last_click_time = 0.0
	else:
		_last_click_time = current_time
		left_click_pressed.emit(position)
	
	is_dragging = true
	drag_start_position = position
	drag_start.emit(position)

func _handle_left_click_release(position: Vector2) -> void:
	left_click_released.emit(position)
	
	if is_dragging:
		is_dragging = false
		drag_end.emit(position)

func _handle_key(event: InputEventKey) -> void:
	if event.echo:
		return
	
	if event.pressed:
		_handle_key_press(event.keycode)
	else:
		_handle_key_release(event.keycode)

func _handle_key_press(keycode: int) -> void:
	match keycode:
		KEY_A, KEY_LEFT:
			move_left_pressed.emit()
		
		KEY_D, KEY_RIGHT:
			move_right_pressed.emit()
		
		KEY_W, KEY_UP:
			move_up_pressed.emit()
		
		KEY_S, KEY_DOWN:
			move_down_pressed.emit()
		
		KEY_ESCAPE:
			escape_pressed.emit()
		
		KEY_ENTER, KEY_SPACE:
			confirm_pressed.emit()
		
		KEY_BACKSPACE, KEY_DELETE:
			cancel_pressed.emit()
		
		KEY_P:
			pause_pressed.emit()
		
		KEY_1:
			speed_reset_pressed.emit()
		
		KEY_2:
			speed_up_pressed.emit()
		
		KEY_3:
			speed_down_pressed.emit()

func _handle_key_release(keycode: int) -> void:
	pass

func get_move_direction() -> Vector2:
	var direction: Vector2 = Vector2.ZERO
	
	if Input.is_action_pressed("left"):
		direction.x -= 1
	if Input.is_action_pressed("right"):
		direction.x += 1
	if Input.is_action_pressed("up"):
		direction.y -= 1
	if Input.is_action_pressed("down"):
		direction.y += 1
	
	if direction.length_squared() > 0:
		direction = direction.normalized()
	
	return direction

func enable_input() -> void:
	is_input_enabled = true
	print("[InputHandler] Input enabled")

func disable_input() -> void:
	is_input_enabled = false
	is_dragging = false
	print("[InputHandler] Input disabled")

func is_input_active() -> bool:
	return is_input_enabled

func get_cursor_position() -> Vector2:
	return current_cursor_position

func _process(delta: float) -> void:
	if not is_input_enabled:
		return
	
	var move_dir: Vector2 = get_move_direction()
	if move_dir.length_squared() > 0:
		move_direction.emit(move_dir)
