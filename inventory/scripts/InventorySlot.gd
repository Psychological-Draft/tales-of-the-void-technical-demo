extends Control

@export var slot_index: int = -1

@onready var icon: TextureRect = $Icon
@onready var stack_count_label: Label = $StackCount

func _ready():
    # Await the manager to be ready before connecting
    await get_tree().create_timer(0.1).timeout
    if InventoryManager:
        InventoryManager.inventory_changed.connect(_on_inventory_changed)
    update_slot_display()

func update_slot_display():
    if slot_index == -1 or not InventoryManager:
        return

    var slot_data = InventoryManager.get_item_in_slot(slot_index)
    if slot_data != null and slot_data.item != null:
        icon.texture = slot_data.item.icon
        if slot_data.item.stackable and slot_data.quantity > 1:
            stack_count_label.text = str(slot_data.quantity)
            stack_count_label.show()
        else:
            stack_count_label.hide()
        icon.show()
    else:
        icon.texture = null
        icon.hide()
        stack_count_label.hide()

func _on_inventory_changed(p_slot_index: int):
    if p_slot_index == slot_index:
        update_slot_display()

# --- Drag and Drop ---

func _get_drag_data(at_position):
    var slot_data = InventoryManager.get_item_in_slot(slot_index)
    if slot_data != null and slot_data.item != null:
        var preview = TextureRect.new()
        preview.texture = slot_data.item.icon
        preview.size = Vector2(64, 64)
        set_drag_preview(preview)

        var drag_data = {
            "source_slot_index": slot_index
        }
        return drag_data
    return null

func _can_drop_data(at_position, data):
    return typeof(data) == TYPE_DICTIONARY and data.has("source_slot_index")

func _drop_data(at_position, data):
    var source_slot_index = data["source_slot_index"]
    var target_slot_index = slot_index

    InventoryManager.swap_items(source_slot_index, target_slot_index)
