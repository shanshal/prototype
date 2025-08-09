class_name Enemy
extends Node2D

var speed: float = 80.0
var target_position: Vector2
var player_ref: Node2D
var slime_sprite: Sprite2D
var health: int = 1

# Slime animation system
var slime_type: String = ""
var animation_frames: Array[Texture2D] = []
var current_frame: int = 0
var animation_timer: Timer
var is_near_player: bool = false
var animation_speed: float = 0.15

signal enemy_destroyed(enemy)

func _ready():
	# Create slime visual
	create_slime_visual()
	
	# Setup animation timer
	setup_animation_timer()
	
	# Find the player
	find_player()

func find_player():
	# Look for player in the scene
	var parent = get_parent()
	if parent:
		player_ref = parent.get_node_or_null("Player")

func _process(delta):
	if player_ref:
		# Move toward player
		var direction = (player_ref.global_position - global_position).normalized()
		position += direction * speed * delta
		
		# Update slime rotation to face movement direction
		if slime_sprite and direction.length() > 0:
			var angle = atan2(direction.y, direction.x)
			slime_sprite.rotation = angle
		
		# Check distance to player for animation trigger
		var distance_to_player = global_position.distance_to(player_ref.global_position)
		
		# Start animation when close to player (increased distance)
		if distance_to_player < 100 and not is_near_player:
			start_animation()
		elif distance_to_player >= 100 and is_near_player:
			stop_animation()
		
		# Check if we've reached the player (collision)
		if distance_to_player < 20:
			hit_player()

func hit_player():
	print("Enemy hit player!")
	if player_ref and player_ref.has_method("take_damage"):
		player_ref.take_damage(10)  # Deal 10 damage to player
	queue_free()

func take_damage():
	health -= 1
	if health <= 0:
		destroy()

func destroy():
	# Visual effect (flash white briefly)
	if slime_sprite:
		slime_sprite.modulate = Color.WHITE
		await get_tree().create_timer(0.1).timeout
	
	enemy_destroyed.emit(self)
	queue_free()

func check_bullet_collision(bullet_position: Vector2) -> bool:
	# Simple distance-based collision
	return global_position.distance_to(bullet_position) < 10

func create_slime_visual():
	# Randomly choose slime type
	var slime_types = ["green", "orange", "pink"]
	slime_type = slime_types[randi() % slime_types.size()]
	
	# Create sprite
	slime_sprite = Sprite2D.new()
	slime_sprite.name = "SlimeSprite"
	add_child(slime_sprite)
	
	# Load animation frames
	load_slime_frames()
	
	# Set initial frame
	if animation_frames.size() > 0:
		slime_sprite.texture = animation_frames[0]
		slime_sprite.scale = Vector2(0.4, 0.4)  # Much smaller size

func load_slime_frames():
	animation_frames.clear()
	
	match slime_type:
		"green":
			for i in range(1, 6):  # 1.png to 5.png
				var texture = load("res://resources/images/green_slime_vari/" + str(i) + ".png")
				if texture:
					animation_frames.append(texture)
		"orange":
			var frame_names = ["11", "22", "33", "44", "55"]
			for frame_name in frame_names:
				var texture = load("res://resources/images/orange_slime_vari/" + frame_name + ".png")
				if texture:
					animation_frames.append(texture)
		"pink":
			for i in range(1, 6):  # 1 (1).png to 5 (1).png
				var texture = load("res://resources/images/pink_slime_vari/" + str(i) + " (1).png")
				if texture:
					animation_frames.append(texture)

func setup_animation_timer():
	animation_timer = Timer.new()
	animation_timer.wait_time = animation_speed
	animation_timer.timeout.connect(_on_animation_frame)
	add_child(animation_timer)

func start_animation():
	if not is_near_player:
		is_near_player = true
		animation_timer.start()

func stop_animation():
	if is_near_player:
		is_near_player = false
		animation_timer.stop()
		# Reset to first frame
		current_frame = 0
		if animation_frames.size() > 0:
			slime_sprite.texture = animation_frames[0]

func _on_animation_frame():
	if animation_frames.size() > 0:
		current_frame = (current_frame + 1) % animation_frames.size()
		slime_sprite.texture = animation_frames[current_frame] 