extends Node2D

var original_position: Vector2
var is_in_hand: bool = true
var is_in_slot: bool = false
var current_slot = null
var card_type: CardType
var card_icon: Sprite2D

func _ready() -> void:
	# Find the CardManager in the scene tree
	var card_manager = find_card_manager()
	if card_manager:
		card_manager.connect_card_signals(self)
	original_position = position
	create_card_icon()

func set_card_type(new_card_type: CardType):
	card_type = new_card_type
	if card_icon:
		update_card_display()

func create_card_icon():
	card_icon = Sprite2D.new()
	card_icon.name = "CardIcon"
	card_icon.position = Vector2(0, 0)  # Center on the card
	add_child(card_icon)
	update_card_display()

func update_card_display():
	if card_type and card_icon:
		var image_path = get_card_image_path(card_type.type)
		if ResourceLoader.exists(image_path):
			var texture = load(image_path)
			if texture:
				card_icon.texture = texture
				card_icon.scale = Vector2(0.25, 0.25)  # Smaller scale for cards
			else:
				create_fallback_texture()
		else:
			# Create a fallback texture
			create_fallback_texture()

func create_fallback_texture():
	# Create a small colored square with the card name initial
	var color = get_card_type_color()
	var image = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	image.fill(color)
	
	# Add border
	for x in range(64):
		for y in range(64):
			if x < 3 or x >= 61 or y < 3 or y >= 61:
				image.set_pixel(x, y, Color.WHITE)
	
	var texture = ImageTexture.new()
	texture.set_image(image)
	card_icon.texture = texture
	card_icon.scale = Vector2(0.4, 0.4)

func get_card_type_color() -> Color:
	if not card_type:
		return Color.GRAY
	
	match card_type.type:
		CardType.Type.SCRAP_METAL: return Color(0.7, 0.7, 0.7, 1.0)  # Gray
		CardType.Type.KELP: return Color(0.2, 0.8, 0.3, 1.0)  # Green  
		CardType.Type.OXYGEN_TANK: return Color(0.3, 0.6, 1.0, 1.0)  # Blue
		CardType.Type.ARMOR: return Color(0.8, 0.6, 0.2, 1.0)  # Orange
		_: return Color.MAGENTA  # Obvious color for unknown types

func get_card_image_path(card_type: CardType.Type) -> String:
	match card_type:
		CardType.Type.SCRAP_METAL:
			return "res://resources/images/scrap.png"
		CardType.Type.KELP:
			return "res://resources/images/kelp.png"
		CardType.Type.OXYGEN_TANK:
			return "res://resources/images/bubble.png"
		CardType.Type.ARMOR:
			return "res://resources/images/armor.png"  # This won't exist, will use fallback
		_:
			return ""



func find_card_manager():
	# Look for CardManager starting from the current node
	var current = self
	while current:
		if current.name == "CardManager":
			return current
		current = current.get_parent()
	return null
