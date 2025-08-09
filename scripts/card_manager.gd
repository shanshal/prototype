extends Node2D

# Constants
const CARD_COL_MASK = 1
const SNAP_DISTANCE = 60.0
const MAX_HAND_SIZE = 5
const MAX_SCATTERED_CARDS = 12

# Core game objects
var screen_size: Vector2
var player: Node2D
var hand_container: Node2D

# Card management
var cards_in_hand: Array[Node2D] = []
var scattered_cards: Array[Node2D] = []
var discarded_cards: Array[Node2D] = []
var play_slots: Array[Node2D] = []
var crafting_recipes: Array[CraftingRecipe] = []

# Dragging system
var card_being_dragged: Node2D = null
var hovered_card: Node2D = null

# UI elements
var player_ui: Control
var health_bar: ProgressBar
var oxygen_bar: ProgressBar
var discard_pile: Node2D
var discard_pile_visual: ColorRect

# Game systems
var enemies: Array[Node2D] = []
var enemy_spawn_timer: Timer
var scattered_card_spawn_timer: Timer

# Background system
var background_layers: Array[Node2D] = []
var scroll_speed: float = 50.0  # Simple scroll speed for sand bottom
var sand_bottom_height: float = 0  # Track max sand height for spawn avoidance

func _ready() -> void:
	initialize_game()
	setup_spawners()
	create_ui_elements()
	spawn_initial_scattered_cards()



func initialize_game():
	screen_size = get_viewport_rect().size
	crafting_recipes = CraftingRecipe.get_all_recipes()
	create_background_system()
	create_game_layout()
	create_player()

func setup_spawners():
	# Enemy spawner
	enemy_spawn_timer = create_timer(2.0, _on_spawn_enemy)
	
	# Scattered card spawner  
	scattered_card_spawn_timer = create_timer(5.0, _on_spawn_scattered_card)

func create_timer(interval: float, callback: Callable) -> Timer:
	var timer = Timer.new()
	timer.wait_time = interval
	timer.autostart = true
	timer.timeout.connect(callback)
	add_child(timer)
	return timer

func create_ui_elements():
	create_discard_pile()
	create_player_ui()

func create_game_layout():
	# Hand container at bottom
	hand_container = Node2D.new()
	hand_container.name = "HandContainer"
	hand_container.position = Vector2(screen_size.x / 2, screen_size.y - 100)
	add_child(hand_container)
	
	# Create 3 crafting slots on the left
	create_crafting_slots()

func create_crafting_slots():
	for i in range(3):
		var slot = Node2D.new()
		slot.name = "PlaySlot" + str(i)
		slot.set_script(load("res://scripts/CardSlot.gd"))
		slot.position = Vector2(120, screen_size.y / 2 + (i - 1) * 90)
		slot.slot_index = i
		add_child(slot)
		play_slots.append(slot)

func create_discard_pile():
	discard_pile = Node2D.new()
	discard_pile.name = "DiscardPile"
	discard_pile.position = Vector2(screen_size.x - 100, screen_size.y - 100)
	add_child(discard_pile)
	
	# Background and border
	create_colored_rect(discard_pile, Vector2(84, 84), Vector2(-42, -42), Color(0.6, 0.6, 0.6, 0.9), -1)
	discard_pile_visual = create_colored_rect(discard_pile, Vector2(80, 80), Vector2(-40, -40), Color(0.3, 0.3, 0.3, 0.7))
	
	# Labels
	create_label(discard_pile, "DISCARD", Vector2(-25, -55), 10, Color.WHITE)
	create_label(discard_pile, "0", Vector2(-5, 25), 12, Color.YELLOW, "CountLabel")

func create_colored_rect(parent: Node, size: Vector2, pos: Vector2, color: Color, z_idx: int = 0) -> ColorRect:
	var rect = ColorRect.new()
	rect.size = size
	rect.position = pos
	rect.color = color
	rect.z_index = z_idx
	parent.add_child(rect)
	return rect

func create_label(parent: Node, text: String, pos: Vector2, font_size: int, color: Color, node_name: String = "") -> Label:
	var label = Label.new()
	if node_name != "":
		label.name = node_name
	label.text = text
	label.position = pos
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label

func create_player():
	# Create player in the center of the screen
	player = Node2D.new()
	player.name = "Player"
	var player_script = load("res://scripts/Player.gd")
	player.set_script(player_script)
	player.position = Vector2(screen_size.x / 2, screen_size.y / 2)
	add_child(player)

func create_player_ui():
	# Create UI container
	player_ui = Control.new()
	player_ui.name = "PlayerUI"
	player_ui.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	player_ui.position = Vector2(10, 10)
	player_ui.size = Vector2(300, 80)
	add_child(player_ui)
	
	# Health bar label
	var health_label = Label.new()
	health_label.text = "HEALTH"
	health_label.position = Vector2(0, 0)
	health_label.add_theme_font_size_override("font_size", 12)
	health_label.add_theme_color_override("font_color", Color.WHITE)
	player_ui.add_child(health_label)
	
	# Health bar
	health_bar = ProgressBar.new()
	health_bar.position = Vector2(0, 20)
	health_bar.size = Vector2(200, 15)
	health_bar.min_value = 0
	health_bar.max_value = 100
	health_bar.value = 100
	health_bar.add_theme_color_override("fill", Color.RED)
	health_bar.add_theme_color_override("background", Color.DARK_RED)
	player_ui.add_child(health_bar)
	
	# Oxygen bar label
	var oxygen_label = Label.new()
	oxygen_label.text = "OXYGEN"
	oxygen_label.position = Vector2(0, 40)
	oxygen_label.add_theme_font_size_override("font_size", 12)
	oxygen_label.add_theme_color_override("font_color", Color.WHITE)
	player_ui.add_child(oxygen_label)
	
	# Oxygen bar
	oxygen_bar = ProgressBar.new()
	oxygen_bar.position = Vector2(0, 60)
	oxygen_bar.size = Vector2(200, 15)
	oxygen_bar.min_value = 0
	oxygen_bar.max_value = 100
	oxygen_bar.value = 100
	oxygen_bar.add_theme_color_override("fill", Color.CYAN)
	oxygen_bar.add_theme_color_override("background", Color.DARK_BLUE)
	player_ui.add_child(oxygen_bar)
	
	# Connect to player signals
	if player:
		player.health_changed.connect(_on_player_health_changed)
		player.oxygen_changed.connect(_on_player_oxygen_changed)
		player.player_died.connect(_on_player_died)

func _on_spawn_enemy():
	spawn_enemy()

func spawn_enemy():
	var enemy = Enemy.new()
	enemy.position = get_random_edge_position()
	enemy.enemy_destroyed.connect(_on_enemy_destroyed)
	add_child(enemy)
	enemies.append(enemy)

func get_random_edge_position() -> Vector2:
	var side = randi() % 4
	match side:
		0: return Vector2(randf() * screen_size.x, -20)  # Top
		1: return Vector2(screen_size.x + 20, randf_range(0, screen_size.y - sand_bottom_height))  # Right (avoid sand)
		2: return Vector2(randf() * screen_size.x, screen_size.y + 20)  # Bottom (still outside screen)
		_: return Vector2(-20, randf_range(0, screen_size.y - sand_bottom_height))  # Left (avoid sand)

func _on_enemy_destroyed(enemy):
	enemies.erase(enemy)



func spawn_initial_scattered_cards():
	for i in range(8):
		spawn_scattered_card()

func _on_spawn_scattered_card():
	if scattered_cards.size() < MAX_SCATTERED_CARDS:
		spawn_scattered_card()

func spawn_scattered_card():
	var card = ScatteredCard.new()
	var card_types = CardType.get_all_card_types()
	var card_type = card_types[randi() % card_types.size()]
	
	card.set_card_type(card_type)
	card.position = get_random_card_position()
	card.card_picked_up.connect(_on_card_picked_up)
	
	add_child(card)
	scattered_cards.append(card)

func get_random_card_position() -> Vector2:
	var attempts = 0
	var pos: Vector2
	
	while attempts < 10:  # Try up to 10 times to find a good position
		pos = Vector2(
			randf_range(100, screen_size.x - 100),
			randf_range(100, screen_size.y - sand_bottom_height - 50)  # Avoid sand + buffer
		)
		
		# Avoid player area (center of screen)
		var distance_to_player = pos.distance_to(Vector2(screen_size.x / 2, screen_size.y / 2))
		if distance_to_player > 80:
			break
		
		attempts += 1
	
	return pos

func _on_card_picked_up(card_type: CardType, scattered_card: ScatteredCard):
	scattered_cards.erase(scattered_card)
	
	if cards_in_hand.size() >= MAX_HAND_SIZE:
		return
	
	add_card_to_hand(card_type)

func add_card_to_hand(card_type: CardType):
	var card = load("res://card.tscn").instantiate()
	card.position = Vector2(-160 + cards_in_hand.size() * 80, 0)
	hand_container.add_child(card)
	card.set_card_type(card_type)
	cards_in_hand.append(card)

func _process(delta: float) -> void:
	# Handle card dragging
	if card_being_dragged: 
		var mouse_pos = get_global_mouse_position()
		# Convert global mouse position to local position relative to card's parent
		var local_mouse_pos = card_being_dragged.get_parent().to_local(mouse_pos)
		card_being_dragged.position = local_mouse_pos
	
	# Update background scrolling
	update_background_scroll(delta)
	
	# Check for slot highlighting
	if card_being_dragged:
		update_slot_highlights()

func _input(event: InputEvent):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var card = ray_cast_check_card()
			if card:
				start_dragging_card(card)
		else:
			if card_being_dragged:
				stop_dragging_card()

func start_dragging_card(card):
	card_being_dragged = card
	
	# Remove from slot if it was in one
	if card.is_in_slot and card.current_slot:
		card.current_slot.remove_card()
	
	# Reset hover effect when starting to drag
	if hovered_card == card:
		_animate_card_scale(card, Vector2.ONE, 0.1)
		hovered_card = null
	
	# Bring card to front
	card.z_index = 20

func stop_dragging_card():
	var card = card_being_dragged
	var handled = false
	
	# Try discard pile first
	if card.global_position.distance_to(discard_pile.global_position) < 60:
		discard_card(card)
		handled = true
	else:
		# Try crafting slots
		var nearest_slot = find_nearest_available_slot(card.global_position)
		if nearest_slot and get_distance_to_slot(card.global_position, nearest_slot) < SNAP_DISTANCE:
			card.get_parent().remove_child(card)
			add_child(card)
			nearest_slot.place_card(card)
			card.position = nearest_slot.position
			handled = true
	
	if not handled:
		return_card_to_hand(card)
	
	card.z_index = 0
	clear_all_highlights()
	card_being_dragged = null

func clear_all_highlights():
	clear_all_slot_highlights()
	clear_discard_highlight()

func return_card_to_hand(card):
	# Find available position in hand
	var hand_index = cards_in_hand.find(card)
	if hand_index != -1:
		var target_position = Vector2(-160 + hand_index * 80, 0)
		card.get_parent().remove_child(card)
		hand_container.add_child(card)
		
		# Animate back to hand
		var tween = create_tween()
		tween.tween_property(card, "position", target_position, 0.3)
		
		card.is_in_hand = true
		card.is_in_slot = false
		card.current_slot = null

func find_nearest_available_slot(pos: Vector2) -> Node2D:
	var nearest_slot = null
	var min_distance = INF
	
	for slot in play_slots:
		if slot.can_accept_card():
			var distance = get_distance_to_slot(pos, slot)
			if distance < min_distance:
				min_distance = distance
				nearest_slot = slot
	
	return nearest_slot

func get_distance_to_slot(pos: Vector2, slot: Node2D) -> float:
	return pos.distance_to(slot.global_position)

func update_slot_highlights():
	if not card_being_dragged:
		return
		
	clear_all_slot_highlights()
	clear_discard_highlight()
	
	var card_global_pos = card_being_dragged.global_position
	
	# Check discard pile highlighting
	var distance_to_discard = card_global_pos.distance_to(discard_pile.global_position)
	if distance_to_discard < 60:
		highlight_discard_pile(true)
	
	# Check slot highlighting
	var nearest_slot = find_nearest_available_slot(card_global_pos)
	if nearest_slot and get_distance_to_slot(card_global_pos, nearest_slot) < SNAP_DISTANCE:
		nearest_slot.highlight_slot(true)

func clear_all_slot_highlights():
	for slot in play_slots:
		slot.highlight_slot(false)

func highlight_discard_pile(highlight: bool):
	if highlight:
		discard_pile_visual.color = Color(1.0, 1.0, 0.0, 0.8)  # Yellow highlight
	else:
		discard_pile_visual.color = Color(0.3, 0.3, 0.3, 0.7)  # Normal gray

func clear_discard_highlight():
	highlight_discard_pile(false)

func discard_card(card):
	# Remove card from hand if it was in hand
	if cards_in_hand.has(card):
		cards_in_hand.erase(card)
	
	# Add to discard pile
	discarded_cards.append(card)
	card.visible = false  # Hide the card
	card.queue_free()  # Remove it from the scene
	
	# Update discard pile count
	update_discard_count()


func update_discard_count():
	var count_label = discard_pile.get_node("CountLabel")
	if count_label:
		count_label.text = str(discarded_cards.size())

func connect_card_signals(card):
	var area2d = card.get_node("Area2D")
	if area2d:
		area2d.mouse_entered.connect(_on_card_mouse_entered.bind(card))
		area2d.mouse_exited.connect(_on_card_mouse_exited.bind(card))

func _on_card_mouse_entered(card):
	if card_being_dragged:
		return
		
	if hovered_card != card:
		if hovered_card:
			_animate_card_scale(hovered_card, Vector2.ONE, 0.15)
			hovered_card.z_index = 0
		hovered_card = card
		_animate_card_scale(card, Vector2(1.2, 1.2), 0.15)
		card.z_index = 10

func _on_card_mouse_exited(card):
	if card_being_dragged:
		return
		
	if hovered_card == card:
		_animate_card_scale(card, Vector2.ONE, 0.15)
		card.z_index = 0
		hovered_card = null

func _animate_card_scale(card, target_scale: Vector2, duration: float):
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_BACK)
	tween.tween_property(card, "scale", target_scale, duration)

func can_craft_with_card(card_type: CardType.Type) -> bool:
	# Check all recipes
	for recipe in crafting_recipes:
		if recipe.required_cards.has(card_type):
			if can_fulfill_recipe(recipe):
				return true
	return false



func can_fulfill_recipe(recipe: CraftingRecipe) -> bool:
	var available_cards = {}
	
	# Count cards in slots
	for slot in play_slots:
		if slot.occupied_card:
			var card_type = slot.occupied_card.card_type.type
			if not available_cards.has(card_type):
				available_cards[card_type] = 0
			available_cards[card_type] += 1
	
	# Check if we have enough of each required card
	for required_type in recipe.required_cards:
		var required_count = recipe.required_cards[required_type]
		var available_count = available_cards.get(required_type, 0)
		if available_count < required_count:
			return false
	
	return true

func attempt_craft_at_slot(slot: Node2D):
	# Try all recipes
	for recipe in crafting_recipes:
		if can_fulfill_recipe(recipe):
			craft_from_recipe(recipe)
			return
	
	# Check if player is trying to use an oxygen tank
	if slot.occupied_card and slot.occupied_card.card_type.type == CardType.Type.OXYGEN_TANK:
		use_oxygen_tank(slot)
		return
	
	# Check if player is trying to use scrap metal for healing
	if slot.occupied_card and slot.occupied_card.card_type.type == CardType.Type.SCRAP_METAL:
		use_scrap_for_healing(slot)
		return
	
	# Check if player is trying to use kelp for oxygen
	if slot.occupied_card and slot.occupied_card.card_type.type == CardType.Type.KELP:
		use_kelp_for_oxygen(slot)
		return



func craft_from_recipe(recipe: CraftingRecipe):
	# Remove required cards from slots
	var cards_to_remove = recipe.required_cards.duplicate()
	
	for slot in play_slots:
		if slot.occupied_card:
			var card_type = slot.occupied_card.card_type.type
			if cards_to_remove.has(card_type) and cards_to_remove[card_type] > 0:
				var card = slot.occupied_card
				# Remove from hand array
				if cards_in_hand.has(card):
					cards_in_hand.erase(card)
				card.queue_free()
				slot.remove_card()
				cards_to_remove[card_type] -= 1
	
	# Create result card
	create_new_card_in_hand(recipe.result_card_type)


func create_new_card_in_hand(card_type: CardType.Type):
	if cards_in_hand.size() >= MAX_HAND_SIZE:
		return
	
	var card = load("res://card.tscn").instantiate()
	card.position = Vector2(-160 + cards_in_hand.size() * 80, 0)
	hand_container.add_child(card)
	
	var card_type_obj = get_card_type_object(card_type)
	card.set_card_type(card_type_obj)
	cards_in_hand.append(card)

func get_card_type_object(type: CardType.Type) -> CardType:
	match type:
		CardType.Type.SCRAP_METAL: return CardType.create_scrap_metal()
		CardType.Type.KELP: return CardType.create_kelp()
		CardType.Type.OXYGEN_TANK: return CardType.create_oxygen_tank()
		CardType.Type.ARMOR: return CardType.create_armor()
		_: return CardType.create_scrap_metal()  # Default fallback

func use_oxygen_tank(slot):
	# Use oxygen tank to restore oxygen
	if player and player.has_method("use_oxygen_tank"):
		player.use_oxygen_tank()
		# Remove the oxygen tank card from hand array
		var card = slot.occupied_card
		if cards_in_hand.has(card):
			cards_in_hand.erase(card)
		card.queue_free()
		slot.remove_card()


func use_scrap_for_healing(slot):
	# Use scrap metal to heal player
	if player and player.has_method("heal"):
		player.heal(15)
		# Remove the scrap metal card from hand array
		var card = slot.occupied_card
		if cards_in_hand.has(card):
			cards_in_hand.erase(card)
		card.queue_free()
		slot.remove_card()


func use_kelp_for_oxygen(slot):
	# Use kelp to restore oxygen
	if player and player.has_method("use_kelp"):
		player.use_kelp()
		# Remove the kelp card from hand array
		var card = slot.occupied_card
		if cards_in_hand.has(card):
			cards_in_hand.erase(card)
		card.queue_free()
		slot.remove_card()




# Player UI signal handlers
func _on_player_health_changed(new_health: int, max_health: int):
	if health_bar:
		health_bar.max_value = max_health
		health_bar.value = new_health

func _on_player_oxygen_changed(new_oxygen: float, max_oxygen: float):
	if oxygen_bar:
		oxygen_bar.max_value = max_oxygen
		oxygen_bar.value = new_oxygen

func _on_player_died():

	# Stop enemy spawning
	if enemy_spawn_timer:
		enemy_spawn_timer.stop()
	
	# Show game over message
	var game_over_label = Label.new()
	game_over_label.text = "GAME OVER"
	game_over_label.position = Vector2(screen_size.x / 2 - 50, screen_size.y / 2 - 50)
	game_over_label.add_theme_font_size_override("font_size", 24)
	game_over_label.add_theme_color_override("font_color", Color.RED)
	add_child(game_over_label)

func ray_cast_check_card():
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collision_mask = CARD_COL_MASK	
	var result = space_state.intersect_point(parameters)
	if result.size() > 0:
		return result[0].collider.get_parent()
	return null

# Background system functions
func create_background_system():
	# Create sand bottom layer only
	var sand_layer = create_sand_bottom_layer()
	background_layers.append(sand_layer)
	add_child(sand_layer)
	
	# Add underwater overlay and sunlight effects
	create_underwater_overlay()
	create_sunlight_rays()

func create_sand_bottom_layer() -> Node2D:
	var layer = Node2D.new()
	layer.name = "SandBottomLayer"
	layer.z_index = -5  # Behind everything else
	
	create_sand_bottom_tiles(layer)
	return layer

func create_sand_bottom_tiles(layer: Node2D):
	# Load sand textures
	var sand_fill_texture = load("res://resources/images/sand_fill_tile.png")
	var sand_outline_texture = load("res://resources/images/sand_outline_tile.png")
	
	if not sand_fill_texture:
		return
	
	# Get actual tile size from the texture
	var tile_size = sand_fill_texture.get_size()
	var tile_width = tile_size.x
	var tile_height = tile_size.y
	
	var tiles_needed = int(screen_size.x / tile_width) + 3
	var base_bottom_height = tile_height * 4  # 2 blocks higher (was ~2 blocks, now 4)
	var bottom_rows = 4  # Fixed number of base rows
	
	# Track the maximum sand height for spawn avoidance
	sand_bottom_height = base_bottom_height + (tile_height * 2)  # Max possible height
	
	# Create two sets of tiles for seamless scrolling
	for set_index in range(2):
		for col in range(tiles_needed):
			# Calculate random terrain height for this column (0-2 extra blocks)
			var terrain_height = randi() % 3  # 0, 1, or 2 extra blocks
			var total_rows = bottom_rows + terrain_height
			
			# Create collision body for this column
			var collision_body = StaticBody2D.new()
			collision_body.name = "SandCollision_" + str(set_index) + "_" + str(col)
			var collision_shape = CollisionShape2D.new()
			var rect_shape = RectangleShape2D.new()
			rect_shape.size = Vector2(tile_width, total_rows * tile_height)
			collision_shape.shape = rect_shape
			collision_shape.position = Vector2(
				col * tile_width + (set_index * tiles_needed * tile_width) + tile_width/2,
				screen_size.y - (total_rows * tile_height / 2)
			)
			collision_body.add_child(collision_shape)
			layer.add_child(collision_body)
			
			# Create visual tiles for this column
			for row in range(total_rows):
				# Sand fill layer
				var fill_tile = Sprite2D.new()
				fill_tile.texture = sand_fill_texture
				fill_tile.position = Vector2(
					col * tile_width + (set_index * tiles_needed * tile_width),
					screen_size.y - (total_rows * tile_height) + (row * tile_height)
				)
				layer.add_child(fill_tile)
				
				# Sand outline layer on top (30% chance, more likely on top rows)
				var outline_chance = 0.2 if row < total_rows - 1 else 0.6  # Higher chance on surface
				if sand_outline_texture and randf() < outline_chance:
					var outline_tile = Sprite2D.new()
					outline_tile.texture = sand_outline_texture
					outline_tile.position = Vector2(
						col * tile_width + (set_index * tiles_needed * tile_width),
						screen_size.y - (total_rows * tile_height) + (row * tile_height)
					)
					layer.add_child(outline_tile)

func update_background_scroll(delta: float):
	# Only scroll the sand bottom layer
	if background_layers.size() > 0:
		var sand_layer = background_layers[0]
		
		# Move layer to the left
		sand_layer.position.x -= scroll_speed * delta
		
		# Reset position when layer has scrolled one screen width
		var reset_distance = screen_size.x + 200  # Add buffer
		if sand_layer.position.x <= -reset_distance:
			sand_layer.position.x = 0

func create_underwater_overlay():
	var overlay = ColorRect.new()
	overlay.name = "UnderwaterOverlay"
	overlay.size = screen_size
	overlay.position = Vector2.ZERO
	overlay.z_index = -3  # In front of background but behind game elements
	overlay.color = Color(0.05, 0.2, 0.8, 0.25)  # More blue underwater tint
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE  # Don't block mouse input
	add_child(overlay)
	
	# Add floating particles
	create_underwater_particles(overlay)

func create_underwater_particles(parent: Node):
	# Create floating particles for underwater effect
	for i in range(20):
		var particle = ColorRect.new()
		particle.size = Vector2(2, 2)
		particle.color = Color(0.7, 0.9, 1.0, 0.3)
		particle.position = Vector2(
			randf() * screen_size.x,
			randf() * screen_size.y
		)
		parent.add_child(particle)
		animate_particle(particle)

func animate_particle(particle: ColorRect):
	var tween = create_tween()
	tween.set_loops()
	
	# Float upward with slight horizontal drift
	var target_pos = Vector2(
		particle.position.x + randf_range(-20, 20),
		particle.position.y - screen_size.y - 50
	)
	
	var duration = randf_range(8.0, 12.0)
	tween.tween_property(particle, "position", target_pos, duration)
	tween.tween_callback(func(): reset_particle_position(particle))

func reset_particle_position(particle: ColorRect):
	# Reset particle to bottom when it floats off screen
	particle.position = Vector2(
		randf() * screen_size.x,
		screen_size.y + 10
	)

func create_sunlight_rays():
	var rays_container = Node2D.new()
	rays_container.name = "SunlightRays"
	rays_container.z_index = -4  # Behind overlay but in front of background
	add_child(rays_container)
	
	# Create fewer, more subtle rays
	for i in range(4):  # Reduced from 8
		create_sunlight_ray(rays_container, i)

func create_sunlight_ray(parent: Node2D, index: int):
	var ray = ColorRect.new()
	ray.name = "SunlightRay" + str(index)
	
	# Ray dimensions
	var ray_width = randf_range(15, 40)
	var ray_height = screen_size.y + 100
	ray.size = Vector2(ray_width, ray_height)
	
	# Position across the top with more randomness
	var spacing = screen_size.x / 4.0  # Fewer rays so more spacing
	var base_x = index * spacing + randf_range(-spacing * 0.3, spacing * 0.3)
	ray.position = Vector2(base_x, -50)
	
	# Slight rotation for natural look
	ray.rotation_degrees = randf_range(-3, 3)
	
	# Very subtle color
	ray.color = Color(1.0, 0.95, 0.8, 0.03)  # Much more subtle
	
	parent.add_child(ray)
	
	# Add gradient effect
	create_ray_gradient(ray)
	
	# Add subtle animation
	animate_sunlight_ray(ray)

func create_ray_gradient(ray: ColorRect):
	# Add inner gradient for more realistic light ray
	var inner_ray = ColorRect.new()
	inner_ray.size = Vector2(ray.size.x * 0.6, ray.size.y)
	inner_ray.position = Vector2(ray.size.x * 0.2, 0)
	inner_ray.color = Color(1.0, 0.95, 0.8, 0.04)  # Slightly brighter center
	ray.add_child(inner_ray)
	
	# Add core
	var core_ray = ColorRect.new()
	core_ray.size = Vector2(ray.size.x * 0.3, ray.size.y)
	core_ray.position = Vector2(ray.size.x * 0.35, 0)
	core_ray.color = Color(1.0, 0.95, 0.8, 0.05)  # Brightest core
	ray.add_child(core_ray)

func animate_sunlight_ray(ray: ColorRect):
	# Subtle swaying motion
	var sway_tween = create_tween()
	sway_tween.set_loops()
	var sway_amount = randf_range(1.0, 2.0)
	var sway_duration = randf_range(4.0, 8.0)
	
	sway_tween.tween_property(ray, "rotation_degrees", ray.rotation_degrees + sway_amount, sway_duration)
	sway_tween.tween_property(ray, "rotation_degrees", ray.rotation_degrees - sway_amount, sway_duration)
	
	# Flickering opacity
	animate_ray_opacity(ray)

func animate_ray_opacity(ray: ColorRect):
	var opacity_tween = create_tween()
	opacity_tween.set_loops()
	
	var flicker_duration = randf_range(3.0, 6.0)  # Slower, dreamier
	var min_opacity = 0.02
	var max_opacity = 0.04  # Much more subtle
	
	opacity_tween.tween_method(func(opacity): set_ray_opacity(ray, opacity), max_opacity, min_opacity, flicker_duration)
	opacity_tween.tween_method(func(opacity): set_ray_opacity(ray, opacity), min_opacity, max_opacity, flicker_duration)

func set_ray_opacity(ray: ColorRect, opacity: float):
	# Update ray and its children opacity for dreamy effect
	var base_color = Color(1.0, 0.95, 0.8, opacity)
	ray.color = base_color
	
	# Update children with proportional opacity
	for child in ray.get_children():
		if child is ColorRect:
			var child_rect = child as ColorRect
			var child_base = Color(1.0, 0.95, 0.8, opacity * 1.3)  # Slightly brighter
			child_rect.color = child_base
