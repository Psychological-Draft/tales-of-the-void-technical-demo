extends Node2D

@onready var inventory_ui = $InventoryUI
@onready var craft_button = $CraftingPanel/VBoxContainer/CraftButton

func _ready():
    # Wait for singletons to be ready
    await get_tree().create_timer(0.1).timeout

    # Add some starting items to the inventory
    if InventoryManager:
        InventoryManager.add_item("wood", 10)
        InventoryManager.add_item("stone", 5)

    # Connect the craft button's signal
    craft_button.pressed.connect(_on_craft_button_pressed)

    # Hide the inventory UI by default
    inventory_ui.hide()

func _unhandled_input(event):
    if event.is_action_pressed("inventory"):
        inventory_ui.visible = not inventory_ui.visible

func _on_craft_button_pressed():
    if CraftingManager:
        CraftingManager.craft_item("stone_sword")
