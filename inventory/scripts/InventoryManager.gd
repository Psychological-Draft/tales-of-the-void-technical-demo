extends Node

# Helper class to store item data in a slot
class InventorySlotData:
    var item: InventoryItem
    var quantity: int

    func _init(p_item: InventoryItem = null, p_quantity: int = 0):
        item = p_item
        quantity = p_quantity

# The player's inventory slots
var inventory: Array[InventorySlotData] = []
var inventory_size: int = 20

# A dictionary to hold the loaded item definitions
var item_definitions: Dictionary = {}

# Signal to notify the UI when the inventory changes
signal inventory_changed(slot_index)

func _ready():
    _load_item_definitions()
    inventory.resize(inventory_size)
    for i in range(inventory_size):
        inventory[i] = InventorySlotData.new()

func _load_item_definitions():
    var file = FileAccess.open("res://inventory/data/items.json", FileAccess.READ)
    if file == null:
        printerr("Error: Could not open items.json")
        return

    var content = file.get_as_text()
    file.close()

    var json = JSON.parse_string(content)
    if typeof(json) != TYPE_DICTIONARY:
        printerr("Error: Invalid JSON in items.json")
        return

    for item_id in json:
        var item_data = json[item_id]
        var item_resource = InventoryItem.new()
        item_resource.item_id = item_id
        item_resource.name = item_data["name"]
        item_resource.description = item_data["description"]
        # In Godot 4, load is synchronous and returns the resource.
        item_resource.icon = load(item_data["icon_path"])
        item_resource.stackable = item_data["stackable"]
        item_resource.max_stack_size = item_data["max_stack_size"]
        item_definitions[item_id] = item_resource

func add_item(item_id: String, p_quantity: int) -> bool:
    if not item_definitions.has(item_id):
        printerr("Error: Item ID not found: ", item_id)
        return false

    var item_to_add = item_definitions[item_id]
    var remaining_quantity = p_quantity

    # First, try to stack with existing items
    if item_to_add.stackable:
        for i in range(inventory_size):
            var slot = inventory[i]
            if slot.item != null and slot.item.item_id == item_id and slot.quantity < slot.item.max_stack_size:
                var can_add = slot.item.max_stack_size - slot.quantity
                var to_add = min(remaining_quantity, can_add)
                slot.quantity += to_add
                remaining_quantity -= to_add
                inventory_changed.emit(i)
                if remaining_quantity <= 0:
                    return true

    # Then, find empty slots for the rest
    while remaining_quantity > 0:
        var empty_slot_index = -1
        for i in range(inventory_size):
            if inventory[i].item == null:
                empty_slot_index = i
                break

        if empty_slot_index == -1:
            printerr("Error: Inventory is full!")
            return false

        var slot = inventory[empty_slot_index]
        slot.item = item_to_add
        var to_add = min(remaining_quantity, item_to_add.max_stack_size)
        slot.quantity = to_add
        remaining_quantity -= to_add
        inventory_changed.emit(empty_slot_index)

    return true

func remove_item(item_id: String, p_quantity: int) -> bool:
    if not has_item(item_id, p_quantity):
        printerr("Error: Not enough ", item_id, " to remove.")
        return false

    var remaining_quantity_to_remove = p_quantity

    # Iterate backwards to remove from the last stacks first
    for i in range(inventory_size - 1, -1, -1):
        var slot = inventory[i]
        if slot.item != null and slot.item.item_id == item_id:
            var to_remove = min(remaining_quantity_to_remove, slot.quantity)
            slot.quantity -= to_remove
            remaining_quantity_to_remove -= to_remove

            if slot.quantity <= 0:
                slot.item = null
                slot.quantity = 0

            inventory_changed.emit(i)

            if remaining_quantity_to_remove <= 0:
                return true
    return true

func has_item(item_id: String, p_quantity: int) -> bool:
    var count = 0
    for slot in inventory:
        if slot.item != null and slot.item.item_id == item_id:
            count += slot.quantity
    return count >= p_quantity

func get_item_in_slot(slot_index: int) -> InventorySlotData:
    if slot_index >= 0 and slot_index < inventory_size:
        return inventory[slot_index]
    return null

func swap_items(slot_index1: int, slot_index2: int):
    if slot_index1 >= 0 and slot_index1 < inventory_size and \
       slot_index2 >= 0 and slot_index2 < inventory_size and \
       slot_index1 != slot_index2:
        inventory.swap(slot_index1, slot_index2)
        inventory_changed.emit(slot_index1)
        inventory_changed.emit(slot_index2)
