class_name Bullet
extends Node2D

var direction: Vector2 = Vector2.RIGHT
var speed: float = 500.0
var lifetime: float = 3.0
var bullet_visual: ColorRect

func _ready():
	# Create bullet visual
	bullet_visual = ColorRect.new()
	bullet_visual.size = Vector2(4, 2)
	bullet_visual.position = Vector2(-2, -1)
	bullet_visual.color = Color.YELLOW
	add_child(bullet_visual)
	
	# Auto-destroy after lifetime
	var timer = Timer.new()
	timer.wait_time = lifetime
	timer.one_shot = true
	timer.timeout.connect(_on_lifetime_expired)
	add_child(timer)
	timer.start()

func _process(delta):
	position += direction * speed * delta
	check_enemy_collisions()

func check_enemy_collisions():
	# Find all enemies and scattered cards in the scene and check collision
	var parent = get_parent()
	if parent:
		for child in parent.get_children():
			if child is Enemy:
				if child.check_bullet_collision(global_position):
					child.take_damage()
					queue_free()  # Destroy bullet on hit
					return
			elif child is ScatteredCard:
				if child.check_bullet_collision(global_position):
					child.pickup()
					queue_free()  # Destroy bullet on hit
					return

func _on_lifetime_expired():
	queue_free() 
