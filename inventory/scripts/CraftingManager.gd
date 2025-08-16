extends Node

var recipes: Dictionary = {}

func _ready():
    _load_recipes()

func _load_recipes():
    var file = FileAccess.open("res://inventory/data/recipes.json", FileAccess.READ)
    if file == null:
        printerr("Error: Could not open recipes.json")
        return

    var content = file.get_as_text()
    file.close()

    var json = JSON.parse_string(content)
    if typeof(json) != TYPE_DICTIONARY:
        printerr("Error: Invalid JSON in recipes.json")
        return

    recipes = json

func craft_item(recipe_id: String) -> bool:
    if not recipes.has(recipe_id):
        printerr("Error: Recipe not found: ", recipe_id)
        return false

    var recipe = recipes[recipe_id]

    # Check if the player has all the ingredients
    for ingredient in recipe["ingredients"]:
        if not InventoryManager.has_item(ingredient["item_id"], ingredient["quantity"]):
            print("Not enough ingredients to craft ", recipe["output"]["item_id"])
            return false

    # If we are here, the player has all ingredients. Remove them.
    for ingredient in recipe["ingredients"]:
        InventoryManager.remove_item(ingredient["item_id"], ingredient["quantity"])

    # Add the crafted item
    var output = recipe["output"]
    InventoryManager.add_item(output["item_id"], output["quantity"])

    print("Crafted ", output["quantity"], "x ", output["item_id"])
    return true
