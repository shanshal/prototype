class_name ScatteredCard
extends Node2D

const PICKUP_RADIUS = 15.0
const BUBBLE_SIZE = Vector2(40, 40)

var card_type: CardType
var bubble_sprite: Sprite2D
var is_bursting: bool = false

signal card_picked_up(card_type: CardType, scattered_card: ScatteredCard)

func _ready():
	create_visual()

func create_visual():
	# Create bubble sprite
	bubble_sprite = Sprite2D.new()
	bubble_sprite.name = "BubbleSprite"
	bubble_sprite.position = Vector2(0, 0)
	
	# Load bubble texture
	var bubble_texture = load("res://resources/images/bubble.png")
	if bubble_texture:
		bubble_sprite.texture = bubble_texture
		bubble_sprite.scale = Vector2(0.8, 0.8)
	else:
		# Fallback: create a simple circle
		create_fallback_bubble()
	
	add_child(bubble_sprite)
	
	# Add gentle floating animation
	start_floating_animation()

func set_card_type(new_card_type: CardType):
	card_type = new_card_type
	update_visual()

func update_visual():
	if not card_type or not bubble_sprite:
		return
	
	# Tint the bubble based on card type to give a hint of what's inside
	var tint = get_card_type_tint()
	bubble_sprite.modulate = tint

func create_fallback_bubble():
	# Create a simple circular bubble if image doesn't load
	var image = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Draw a circle
	var center = Vector2(32, 32)
	var radius = 28
	for x in range(64):
		for y in range(64):
			var pos = Vector2(x, y)
			var distance = center.distance_to(pos)
			if distance <= radius:
				var alpha = 1.0 - (distance / radius) * 0.3
				image.set_pixel(x, y, Color(0.7, 0.9, 1.0, alpha))
	
	var texture = ImageTexture.new()
	texture.set_image(image)
	bubble_sprite.texture = texture

func get_card_type_tint() -> Color:
	if not card_type:
		return Color.WHITE
	
	match card_type.type:
		CardType.Type.SCRAP_METAL: return Color(0.9, 0.9, 0.9, 1.0)  # Slightly gray tint
		CardType.Type.KELP: return Color(0.8, 1.0, 0.8, 1.0)  # Slight green tint
		CardType.Type.OXYGEN_TANK: return Color(0.8, 0.9, 1.0, 1.0)  # Slight blue tint
		CardType.Type.ARMOR: return Color(1.0, 0.9, 0.7, 1.0)  # Slight orange tint
		_: return Color.WHITE  # Default

func start_floating_animation():
	# Create gentle floating motion
	var tween = create_tween()
	tween.set_loops()
	tween.tween_property(self, "position:y", position.y - 5, 2.0)
	tween.tween_property(self, "position:y", position.y + 5, 2.0)
	




func check_bullet_collision(bullet_position: Vector2) -> bool:
	return global_position.distance_to(bullet_position) < PICKUP_RADIUS

func pickup():
	if is_bursting:
		return
	
	is_bursting = true
	card_picked_up.emit(card_type, self)
	
	# Create burst effect
	create_burst_effect()
	
	# Animate bubble bursting
	var tween = create_tween()
	tween.parallel().tween_property(bubble_sprite, "scale", Vector2(1.5, 1.5), 0.15)
	tween.parallel().tween_property(bubble_sprite, "modulate", Color.TRANSPARENT, 0.15)
	tween.tween_callback(queue_free)

func create_burst_effect():
	# Try to load burst texture
	var burst_texture = load("res://resources/images/bubbleBurst.png")
	if burst_texture:
		var burst_sprite = Sprite2D.new()
		burst_sprite.texture = burst_texture
		burst_sprite.position = Vector2(0, 0)
		burst_sprite.scale = Vector2(0.8, 0.8)
		add_child(burst_sprite)
		
		# Animate burst effect
		var tween = create_tween()
		tween.parallel().tween_property(burst_sprite, "scale", Vector2(1.2, 1.2), 0.3)
		tween.parallel().tween_property(burst_sprite, "modulate", Color.TRANSPARENT, 0.3)
		tween.tween_callback(burst_sprite.queue_free)
	else:
		# Fallback: create particle-like burst effect
		create_fallback_burst_effect()

func create_fallback_burst_effect():
	# Create several small particles that spread out
	for i in range(6):
		var particle = ColorRect.new()
		particle.size = Vector2(4, 4)
		particle.position = Vector2(-2, -2)
		particle.color = get_card_type_tint()
		add_child(particle)
		
		# Random direction for each particle
		var angle = i * PI / 3 + randf_range(-0.5, 0.5)
		var direction = Vector2(cos(angle), sin(angle)) * 30
		
		var tween = create_tween()
		tween.parallel().tween_property(particle, "position", direction, 0.3)
		tween.parallel().tween_property(particle, "modulate", Color.TRANSPARENT, 0.3)
		tween.tween_callback(particle.queue_free) 
