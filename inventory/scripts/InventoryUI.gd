extends Control

@onready var grid_container: GridContainer = $NinePatchRect/MarginContainer/GridContainer
var inventory_slot_scene = preload("res://inventory/scenes/InventorySlot.tscn")

func _ready():
    populate_grid()

func populate_grid():
    # Clear existing children first
    for child in grid_container.get_children():
        child.queue_free()

    for i in range(InventoryManager.inventory_size):
        var slot_instance = inventory_slot_scene.instantiate()
        slot_instance.slot_index = i
        grid_container.add_child(slot_instance)
