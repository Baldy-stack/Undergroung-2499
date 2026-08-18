extends Node3D

@export var garage_camera: Camera3D
@export var target_robot: Robot # Riferimento diretto al tuo Robot nella scena

var dragged_object: DraggablePart3D = null

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			try_pick_object()
		else:
			if dragged_object:
				try_drop_object()

func try_pick_object() -> void:
	# Logica di Raycast per prendere l'oggetto dallo scaffale (come visto prima)
	var space_state = get_world_3d().direct_space_state
	var mouse_pos = get_viewport().get_mouse_position()
	var ray_origin = garage_camera.project_ray_origin(mouse_pos)
	var ray_end = ray_origin + garage_camera.project_ray_normal(mouse_pos) * 1000
	
	var query = PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	var result = space_state.intersect_ray(query)
	
	if result and result.collider is DraggablePart3D:
		dragged_object = result.collider
		dragged_object.start_drag()

func _process(_delta: float) -> void:
	if dragged_object:
		# Fa seguire l'oggetto al mouse nello spazio 3D
		var mouse_pos = get_viewport().get_mouse_position()
		var world_pos = garage_camera.project_position(mouse_pos, 2.0)
		dragged_object.global_position = world_pos

func try_drop_object() -> void:
	# Controlla se il mouse è sopra la zona del robot (DropZone)
	# Per semplicità, verifichiamo se interseca il robot o una sua area
	var space_state = get_world_3d().direct_space_state
	var mouse_pos = get_viewport().get_mouse_position()
	var ray_origin = garage_camera.project_ray_origin(mouse_pos)
	var ray_end = ray_origin + garage_camera.project_ray_normal(mouse_pos) * 1000
	
	var query = PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	var result = space_state.intersect_ray(query)
	
	var dropped_on_robot = false
	if result and target_robot:
		# Se colpiamo il robot o il suo slot
		dropped_on_robot = true
		target_robot.equip_part(dragged_object.part_data)
	
	# Termina il trascinamento passando l'esito (true se messo sul robot, false se torna indietro)
	dragged_object.stop_drag(dropped_on_robot)
	dragged_object = null
