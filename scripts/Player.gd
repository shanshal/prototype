extends Node2D

# Constants
const GUN_LENGTH = 40.0
const SHOOT_COOLDOWN = 0.2
const MAX_HEALTH = 100
const MAX_OXYGEN = 100.0
const OXYGEN_DRAIN_RATE = 2.0

# Visuals
var player_body: Sprite2D
var gun_line: Line2D

# Stats
var current_health: int = MAX_HEALTH
var current_oxygen: float = MAX_OXYGEN
var is_alive: bool = true
var can_shoot: bool = true

# Signals
signal health_changed(new_health: int, max_health: int)
signal oxygen_changed(new_oxygen: float, max_oxygen: float)
signal player_died

func _ready():
	create_player_visuals()
	emit_initial_stats()

func emit_initial_stats():
	health_changed.emit(current_health, MAX_HEALTH)
	oxygen_changed.emit(current_oxygen, MAX_OXYGEN)

func create_player_visuals():
	# Player body
	player_body = Sprite2D.new()
	player_body.texture = load("res://resources/images/sub.png")  # Assign image
	player_body.centered = true
	player_body.position = Vector2.ZERO
	player_body.scale = Vector2(0.5, 0.5)  # Adjust size if needed
	player_body.flip_h = true               # Mirror horizontally
	add_child(player_body)
	
	# Gun line
	gun_line = Line2D.new()
	gun_line.width = 3.0
	gun_line.default_color = Color.BLACK
	gun_line.add_point(Vector2.ZERO)
	gun_line.add_point(Vector2(GUN_LENGTH, 0))
	add_child(gun_line)


func _process(delta):
	if not is_alive:
		return
		
	update_gun_rotation()
	handle_shooting()
	update_oxygen(delta)

func update_gun_rotation():
	var direction = (get_global_mouse_position() - global_position).normalized()
	gun_line.set_point_position(1, direction * GUN_LENGTH)

func handle_shooting():
	if (Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or Input.is_action_pressed("ui_accept")) and can_shoot:
		shoot()
		start_shoot_cooldown()

func start_shoot_cooldown():
	can_shoot = false
	var timer = Timer.new()
	timer.wait_time = SHOOT_COOLDOWN
	timer.one_shot = true
	timer.timeout.connect(func(): can_shoot = true)
	add_child(timer)
	timer.start()

func update_oxygen(delta):
	current_oxygen = max(0.0, current_oxygen - OXYGEN_DRAIN_RATE * delta)
	oxygen_changed.emit(current_oxygen, MAX_OXYGEN)
	
	if current_oxygen <= 0.0:
		take_damage(1)

func take_damage(amount: int):
	if not is_alive:
		return
		
	current_health = max(0, current_health - amount)
	health_changed.emit(current_health, MAX_HEALTH)
	flash_color(Color.RED)
	
	if current_health <= 0:
		die()

func flash_color(color: Color):
	player_body.modulate = color
	await get_tree().create_timer(0.1).timeout
	

func use_oxygen_tank():
	restore_oxygen(25.0)

func use_kelp():
	restore_oxygen(20.0)

func restore_oxygen(amount: float):
	current_oxygen = min(MAX_OXYGEN, current_oxygen + amount)
	oxygen_changed.emit(current_oxygen, MAX_OXYGEN)

func heal(amount: int):
	if not is_alive:
		return
		
	var old_health = current_health
	current_health = min(MAX_HEALTH, current_health + amount)
	health_changed.emit(current_health, MAX_HEALTH)
	
	if current_health > old_health:
		flash_color(Color.GREEN)

func die():
	is_alive = false
	player_body.modulate = Color.DARK_GRAY
	gun_line.visible = false
	player_died.emit()
	print("Player died!")

func shoot():
	var direction = (get_global_mouse_position() - global_position).normalized()
	var bullet_start = global_position + direction * GUN_LENGTH
	
	var bullet = Bullet.new()
	bullet.position = bullet_start
	bullet.direction = direction
	bullet.speed = 500.0
	get_parent().add_child(bullet)
