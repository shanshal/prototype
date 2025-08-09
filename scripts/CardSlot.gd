extends Node2D

var occupied_card = null
var slot_index: int = 0
var is_highlighted: bool = false
var craft_button: Button
var slot_label: Label

func _ready():
	# Create visual representation of the slot
	create_slot_visual()
	create_craft_button()
	create_slot_label()

func create_slot_visual():
	# Create a visual indicator for the slot
	var slot_bg = ColorRect.new()
	slot_bg.name = "SlotBackground"
	slot_bg.size = Vector2(50, 70)
	slot_bg.position = Vector2(-25, -35)  # Center the rectangle
	slot_bg.color = Color(0.3, 0.3, 0.3, 0.5)  # Semi-transparent gray
	slot_bg.z_index = -1
	add_child(slot_bg)
	
	# Add border
	var border = ColorRect.new()
	border.name = "SlotBorder"
	border.size = Vector2(54, 74)
	border.position = Vector2(-27, -37)
	border.color = Color(0.6, 0.6, 0.6, 0.8)
	border.z_index = -2
	add_child(border)

func can_accept_card() -> bool:
	return occupied_card == null

func place_card(card):
	if can_accept_card():
		occupied_card = card
		card.current_slot = self
		card.is_in_slot = true
		card.is_in_hand = false
		update_craft_availability()
		return true
	return false

func remove_card():
	if occupied_card:
		var card = occupied_card
		occupied_card = null
		card.current_slot = null
		card.is_in_slot = false
		update_craft_availability()
		return card
	return null

func create_craft_button():
	craft_button = Button.new()
	craft_button.name = "CraftButton"
	craft_button.text = "Craft"
	craft_button.size = Vector2(60, 20)
	craft_button.position = Vector2(-30, 45)  # Below the slot
	craft_button.visible = false  # Hidden until we can craft
	craft_button.pressed.connect(_on_craft_button_pressed)
	add_child(craft_button)

func create_slot_label():
	slot_label = Label.new()
	slot_label.name = "SlotLabel"
	slot_label.text = "Crafting Slot " + str(slot_index + 1)
	slot_label.position = Vector2(-35, -50)  # Above the slot
	slot_label.add_theme_font_size_override("font_size", 8)
	slot_label.add_theme_color_override("font_color", Color.WHITE)
	add_child(slot_label)

func _on_craft_button_pressed():
	# Get the CardManager to handle crafting
	var card_manager = get_parent()
	if card_manager and card_manager.has_method("attempt_craft_at_slot"):
		card_manager.attempt_craft_at_slot(self)

func update_craft_availability():
	# Check if we can craft something with the current card
	if occupied_card:
		var card_manager = get_parent()
		if card_manager and card_manager.has_method("can_craft_with_card"):
			var can_craft = card_manager.can_craft_with_card(occupied_card.card_type.type)
			var can_use_oxygen = occupied_card.card_type.type == CardType.Type.OXYGEN_TANK
			var can_use_scrap = occupied_card.card_type.type == CardType.Type.SCRAP_METAL
			var can_use_kelp = occupied_card.card_type.type == CardType.Type.KELP
			
			craft_button.visible = can_craft or can_use_oxygen or can_use_scrap or can_use_kelp
			if can_use_oxygen:
				craft_button.text = "Use O2!"
			elif can_use_scrap:
				craft_button.text = "Heal +15"
			elif can_use_kelp:
				craft_button.text = "O2 +20"
			elif can_craft:
				craft_button.text = "Craft!"
	else:
		craft_button.visible = false

func highlight_slot(highlight: bool):
	is_highlighted = highlight
	var border = get_node("SlotBorder")
	if highlight:
		border.color = Color(1.0, 1.0, 0.0, 1.0)  # Yellow highlight
	else:
		border.color = Color(0.6, 0.6, 0.6, 0.8)  # Normal gray 
