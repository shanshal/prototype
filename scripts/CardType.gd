class_name CardType
extends Resource

enum Type {
	SCRAP_METAL,
	KELP,
	OXYGEN_TANK,
	ARMOR
}

@export var card_name: String
@export var type: Type
@export var description: String
@export var cost: int = 0
@export var effect_value: int = 0

static func create_scrap_metal() -> CardType:
	var card = CardType.new()
	card.card_name = "Scrap Metal"
	card.type = Type.SCRAP_METAL
	card.description = "Useful crafting material"
	card.cost = 1
	card.effect_value = 0
	return card

static func create_kelp() -> CardType:
	var card = CardType.new()
	card.card_name = "Kelp"
	card.type = Type.KELP
	card.description = "Underwater plant life"
	card.cost = 1
	card.effect_value = 0
	return card

static func create_oxygen_tank() -> CardType:
	var card = CardType.new()
	card.card_name = "Oxygen Tank"
	card.type = Type.OXYGEN_TANK
	card.description = "Essential for breathing underwater"
	card.cost = 2
	card.effect_value = 0
	return card

static func create_armor() -> CardType:
	var card = CardType.new()
	card.card_name = "Armor"
	card.type = Type.ARMOR
	card.description = "Protective gear"
	card.cost = 3
	card.effect_value = 0
	return card

static func get_all_card_types() -> Array[CardType]:
	return [
		create_scrap_metal(),
		create_kelp(),
		create_oxygen_tank(),
		create_armor()
	] 
