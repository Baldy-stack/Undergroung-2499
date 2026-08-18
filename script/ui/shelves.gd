extends Node3D

@export var shelf_item_scene: PackedScene # Trascina qui la scena "ShelfItem3D.tscn"
@export var all_parts: Array[PartData] # Trascina qui tutte le tue 20 risorse .tres delle teste!

@export var start_position: Vector3 = Vector3(0, 0, 0)
@export var spacing: Vector3 = Vector3(1.5, 1.5, 0) # Distanza tra un pezzo e l'altro nello scaffale
@export var max_columns: int = 5 # Quante teste mettere per riga prima di andare a capo

func _ready() -> void:
	spawn_shelf_items()

func spawn_shelf_items() -> void:
	var index = 0
	for part in all_parts:
		if not shelf_item_scene:
			break
		if not part.is_unlocked:
			continue
			
		var item_instance = shelf_item_scene.instantiate() as DraggablePart3D
		item_instance.part_data = part
		
		var mesh_node = item_instance.get_node("MeshInstance3D") as MeshInstance3D
		if mesh_node and part.mesh_model:
			mesh_node.mesh = part.mesh_model
		
		# Calcola la posizione a griglia
		var row = index / max_columns
		var col = index % max_columns
		var pos_offset = Vector3(col * spacing.x, row * spacing.y, row * spacing.z)
		
		# Aggiunge alla scena
		add_child(item_instance)
		item_instance.global_position = global_position + pos_offset
		
		# ---> MEMORIZZA LA POSIZIONE CORRETTA A RUN-TIME <---
		item_instance.original_position = item_instance.global_position
		
		index += 1
