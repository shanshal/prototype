class_name CraftingRecipe
extends Resource

@export var required_cards: Dictionary  # CardType.Type -> int (count needed)
@export var result_card_type: CardType.Type
@export var recipe_name: String

static func create_oxygen_tank_recipe() -> CraftingRecipe:
	var recipe = CraftingRecipe.new()
	recipe.recipe_name = "Oxygen Tank"
	recipe.required_cards = {
		CardType.Type.SCRAP_METAL: 2,
		CardType.Type.KELP: 1
	}
	recipe.result_card_type = CardType.Type.OXYGEN_TANK
	return recipe

static func create_armor_recipe() -> CraftingRecipe:
	var recipe = CraftingRecipe.new()
	recipe.recipe_name = "Armor"
	recipe.required_cards = {
		CardType.Type.SCRAP_METAL: 3
	}
	recipe.result_card_type = CardType.Type.ARMOR
	return recipe

static func get_all_recipes() -> Array[CraftingRecipe]:
	return [
		create_oxygen_tank_recipe(),
		create_armor_recipe()
	] 