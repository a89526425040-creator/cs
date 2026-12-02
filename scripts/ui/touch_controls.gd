extends Control

const JOY_CENTER := Vector2(0.18, 0.78)
const JOY_RADIUS := 78.0
const FIRE_CENTER := Vector2(0.86, 0.83)
const RELOAD_CENTER := Vector2(0.66, 0.83)
const JUMP_CENTER := Vector2(0.84, 0.61)
const BUTTON_RADIUS := 43.0

var joystick_finger := -1
var look_finger := -1
var fire_finger := -1
var reload_finger := -1
var jump_finger := -1
var pause_finger := -1
var joystick_value := Vector2.ZERO
var player: CharacterBody3D

func _ready() -> void:
	player = get_parent().get_parent() as CharacterBody3D
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()

func _draw() -> void:
	var size := get_viewport_rect().size
	var center := Vector2(size.x * JOY_CENTER.x, size.y * JOY_CENTER.y)
	draw_circle(center, JOY_RADIUS, Color(0.08, 0.10, 0.13, 0.34))
	draw_arc(center, JOY_RADIUS, 0.0, TAU, 48, Color(0.85, 0.9, 1.0, 0.58), 3.0)
	draw_circle(center + joystick_value * JOY_RADIUS, 27.0, Color(0.8, 0.88, 1.0, 0.55))
	_draw_button(Vector2(size.x * FIRE_CENTER.x, size.y * FIRE_CENTER.y), "FIRE", fire_finger >= 0, Color(0.85, 0.2, 0.16, 0.58))
	_draw_button(Vector2(size.x * RELOAD_CENTER.x, size.y * RELOAD_CENTER.y), "RELOAD", reload_finger >= 0, Color(0.2, 0.45, 0.32, 0.58))
	_draw_button(Vector2(size.x * JUMP_CENTER.x, size.y * JUMP_CENTER.y), "JUMP", jump_finger >= 0, Color(0.15, 0.45, 0.85, 0.58))
	_draw_button(Vector2(size.x * 0.93, size.y * 0.12), "Ⅱ", false, Color(0.12, 0.14, 0.18, 0.6))
	if is_instance_valid(player):
		var ammo := "%d / %d" % [player.ammo_in_mag, player.reserve_ammo]
		draw_string(ThemeDB.fallback_font, Vector2(size.x * 0.78, size.y * 0.19), ammo, HORIZONTAL_ALIGNMENT_CENTER, -1, 20, Color.WHITE)

func _draw_button(center: Vector2, caption: String, pressed: bool, color: Color) -> void:
	draw_circle(center, BUTTON_RADIUS, color if not pressed else Color(1.0, 1.0, 1.0, 0.72))
	draw_arc(center, BUTTON_RADIUS, 0.0, TAU, 40, Color(1, 1, 1, 0.75), 2.0)
	var font := ThemeDB.fallback_font
	var font_size := 17
	var text_size := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
	draw_string(font, center + Vector2(-text_size.x / 2.0, 6.0), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color.WHITE)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_handle_touch(event)
	elif event is InputEventScreenDrag:
		_handle_drag(event)

func _handle_touch(event: InputEventScreenTouch) -> void:
	var size := get_viewport_rect().size
	var p := event.position
	if event.pressed:
		if p.x < size.x * 0.48 and p.y > size.y * 0.43 and joystick_finger == -1:
			joystick_finger = event.index
			_update_joystick(p)
		elif p.x > size.x * 0.76 and p.y > size.y * 0.72 and fire_finger == -1:
			fire_finger = event.index
			Input.action_press("shoot")
		elif p.x > size.x * 0.75 and p.y > size.y * 0.46 and p.y <= size.y * 0.72 and jump_finger == -1:
			jump_finger = event.index
			Input.action_press("ui_accept")
		elif p.x > size.x * 0.56 and p.x <= size.x * 0.75 and p.y > size.y * 0.72 and reload_finger == -1:
			reload_finger = event.index
			if is_instance_valid(player):
				player.request_reload()
		elif p.x > size.x * 0.86 and p.y < size.y * 0.23 and pause_finger == -1:
			pause_finger = event.index
			if is_instance_valid(player):
				player.get_parent().toggle_pause()
		elif p.x >= size.x * 0.48 and look_finger == -1:
			look_finger = event.index
	else:
		if event.index == joystick_finger:
			joystick_finger = -1
			joystick_value = Vector2.ZERO
			_set_move_actions(Vector2.ZERO)
		elif event.index == fire_finger:
			fire_finger = -1
			Input.action_release("shoot")
		elif event.index == jump_finger:
			jump_finger = -1
			Input.action_release("ui_accept")
		elif event.index == reload_finger:
			reload_finger = -1
		elif event.index == look_finger:
			look_finger = -1
		elif event.index == pause_finger:
			pause_finger = -1
		queue_redraw()

func _handle_drag(event: InputEventScreenDrag) -> void:
	if event.index == joystick_finger:
		_update_joystick(event.position)
	elif event.index == look_finger and is_instance_valid(player):
		player.apply_touch_look(event.relative)

func _update_joystick(position: Vector2) -> void:
	var size := get_viewport_rect().size
	var center := Vector2(size.x * JOY_CENTER.x, size.y * JOY_CENTER.y)
	joystick_value = (position - center) / JOY_RADIUS
	if joystick_value.length() > 1.0:
		joystick_value = joystick_value.normalized()
	_set_move_actions(joystick_value)
	queue_redraw()

func _set_move_actions(value: Vector2) -> void:
	Input.action_press("left", maxf(-value.x, 0.0))
	Input.action_press("right", maxf(value.x, 0.0))
	Input.action_press("up", maxf(-value.y, 0.0))
	Input.action_press("down", maxf(value.y, 0.0))
	if absf(value.x) < 0.05:
		Input.action_release("left")
		Input.action_release("right")
	if absf(value.y) < 0.05:
		Input.action_release("up")
		Input.action_release("down")
