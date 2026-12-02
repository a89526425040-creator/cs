extends CharacterBody3D

@onready var camera: Camera3D = $Camera3D
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var muzzle_flash: GPUParticles3D = $Camera3D/pistol/GPUParticles3D
@onready var raycast: RayCast3D = $Camera3D/RayCast3D
@onready var gunshot_sound: AudioStreamPlayer3D = %GunshotSound
@onready var touch_layer: CanvasLayer = $TouchLayer
@onready var touch_surface: Control = $TouchLayer/TouchSurface

@export var health: int = 2
@export var spawns: PackedVector3Array = [
	Vector3(-18, 0.2, 0), Vector3(18, 0.2, 0),
	Vector3(-2.8, 0.2, -6), Vector3(-17, 0, 17),
	Vector3(17, 0, 17), Vector3(17, 0, -17), Vector3(-17, 0, -17)
]

var sensitivity: float = 0.005
var shoot_cooldown: float = 0.0
var reload_time: float = 0.0
var ammo_in_mag: int = 12
var reserve_ammo: int = 48
const SPEED := 5.5
const JUMP_VELOCITY := 4.5
const FIRE_INTERVAL := 0.32
const RELOAD_DURATION := 1.35
const TOUCH_LOOK_SENSITIVITY := 0.004

func _enter_tree() -> void:
	set_multiplayer_authority(1)

func _ready() -> void:
	camera.current = true
	position = spawns[randi() % spawns.size()]
	touch_layer.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _process(delta: float) -> void:
	shoot_cooldown = maxf(shoot_cooldown - delta, 0.0)
	if reload_time > 0.0:
		reload_time = maxf(reload_time - delta, 0.0)
		if reload_time == 0.0:
			var needed := 12 - ammo_in_mag
			var loaded := mini(needed, reserve_ammo)
			ammo_in_mag += loaded
			reserve_ammo -= loaded
			touch_surface.queue_redraw()
	if Input.is_action_pressed("shoot") and shoot_cooldown <= 0.0:
		_try_shoot()

func request_reload() -> void:
	if reload_time > 0.0 or ammo_in_mag >= 12 or reserve_ammo <= 0:
		return
	reload_time = RELOAD_DURATION
	anim_player.stop()
	anim_player.play("idle")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		rotate_y(-event.relative.x * sensitivity)
		camera.rotate_x(-event.relative.y * sensitivity)
		camera.rotation.x = clampf(camera.rotation.x, -PI / 2.0, PI / 2.0)

func apply_touch_look(relative: Vector2) -> void:
	rotate_y(-relative.x * TOUCH_LOOK_SENSITIVITY)
	camera.rotate_x(-relative.y * TOUCH_LOOK_SENSITIVITY)
	camera.rotation.x = clampf(camera.rotation.x, -PI / 2.0, PI / 2.0)

func _try_shoot() -> void:
	if reload_time > 0.0 or anim_player.current_animation == "shoot":
		return
	if ammo_in_mag <= 0:
		request_reload()
		return
	shoot_cooldown = FIRE_INTERVAL
	ammo_in_mag -= 1
	touch_surface.queue_redraw()
	anim_player.stop()
	anim_player.play("shoot")
	muzzle_flash.restart()
	muzzle_flash.emitting = true
	gunshot_sound.play()
	raycast.force_raycast_update()
	if raycast.is_colliding():
		var target := raycast.get_collider()
		if target is Node and target.has_method("recieve_damage"):
			target.recieve_damage(1)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var input_dir := Input.get_vector("left", "right", "up", "down")
	var direction := transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)
	if direction.length_squared() > 0.001:
		direction = direction.normalized()
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)
		velocity.z = move_toward(velocity.z, 0.0, SPEED)

	if anim_player.current_animation != "shoot":
		if input_dir != Vector2.ZERO and is_on_floor():
			anim_player.play("move")
		else:
			anim_player.play("idle")
	move_and_slide()

func recieve_damage(damage: int = 1) -> void:
	health -= damage
	if health <= 0:
		health = 2
		position = spawns[randi() % spawns.size()]

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "shoot":
		anim_player.play("idle")
