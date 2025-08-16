extends Resource
class_name InventoryItem

@export var item_id: String
@export var name: String
@export_multiline var description: String
@export var icon: Texture2D
@export var stackable: bool = false
@export var max_stack_size: int = 1
@export var metadata: Dictionary = {}
